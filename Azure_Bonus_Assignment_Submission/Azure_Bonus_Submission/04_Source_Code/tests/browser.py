from playwright.sync_api import sync_playwright
import datetime,sys,math
url=sys.argv[1]
def check(name,value):
    print(datetime.datetime.now(datetime.UTC).isoformat(),name,"PASS" if value else "FAIL",flush=True)
    assert value
with sync_playwright() as pw:
    b=pw.chromium.launch(channel="msedge")
    p=b.new_page(viewport=dict(width=1440,height=980))
    p.set_default_timeout(7000)
    check("homepage",p.goto(url).ok)
    check("health",p.request.get(url+"/health").json()["ok"])
    p.wait_for_selector(".row")
    names=lambda:p.locator(".row input").evaluate_all("a=>a.map(x=>x.value)")
    check("defaults",names()=="Study Gaming Reading Exercise Movie Break".split())
    def change(selector,action):
        with p.expect_response("**/state") as res: action(p.locator(selector))
        p.wait_for_function("!busy")
        return res.value.status
    change("form input",lambda x:(x.fill("Swim"),x.press("Enter")))
    check("add",names()[-1]=="Swim")
    change(".row:last-child input",lambda x:(x.fill("Run"),x.press("Enter")))
    check("edit",names()[-1]=="Run")
    change(".row:last-child button",lambda x:x.click())
    check("delete",len(names())==6)
    change("input[type=file]",lambda x:x.set_input_files(dict(name="choices.csv",mimeType="text/csv",buffer=b"Coffee,Music")))
    check("import",names()[-2:]==["Coffee","Music"])
    check("blank",p.request.post(url+"/state",data=dict(action="save",before=names(),values=[" "])).status==400)
    for i in range(2):
        p.click("#spin")
        check("lock",p.is_disabled("#spin") and p.request.post(url+"/state",data=dict(action="spin",before=names())).status==409)
        p.wait_for_selector("#spin:enabled")
        angle=p.eval_on_selector("canvas","e=>{let m=new DOMMatrix(getComputedStyle(e).transform);return Math.atan2(m.b,m.a)}")
        winner=names()[round(-angle*len(names())/(2*math.pi))%len(names())]
        check("pointer",p.inner_text("output")=="Winner · "+winner)
        check("history",p.locator("#log b").first.inner_text()==winner)
    check("CSV",winner in p.request.get(url+"/export").text())
    p.screenshot(path="evidence/result.png",full_page=True)
    p.reload()
    p.wait_for_selector("#log b")
    check("refresh",len(names())==8 and p.locator("#log b").count()==2)
    p.set_viewport_size(dict(width=390,height=844))
    check("mobile",p.evaluate("document.documentElement.scrollWidth<=390"))
    p.screenshot(path="evidence/mobile.png",full_page=True)
    b.close()
