import tempfile, os, sys, unittest, time
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
temp=tempfile.TemporaryDirectory()
os.environ["LOCAL_DATA"]=temp.name
from app import app
class Validation(unittest.TestCase):
    def setUp(self):
        self.client=app.test_client()
    def save(self,values):
        old=self.client.get("/state").json["items"]
        return self.client.post("/state",json=dict(action="save",before=old,values=values))
    def test_reject(self):
        for values in [[" "],["a","A"],["x"*25],["a\nb"],list(map(str,range(17))),[None]]:
            self.assertEqual(self.save(values).status_code,400)
    def test_sql_and_html(self):
        values=["'; DROP TABLE wheel;--","<b>demo</b>"]
        self.assertEqual(self.save(values).json["items"],values)
        self.assertTrue(self.client.get("/health").json["ok"])
    def test_stale(self):
        self.assertEqual(self.client.post("/state",json=dict(action="reset",before=["stale"])).status_code,409)
    def test_clear(self):
        self.assertEqual(self.save([]).json["items"],[])
        self.assertEqual(self.client.post("/state",json=dict(action="spin",before=[])).status_code,400)
    def test_export_reset(self):
        values=["=1+2","+2"]
        self.save(values)
        self.assertEqual(self.client.post("/state",json=dict(action="spin",before=values)).status_code,200)
        self.assertIn(b",'",self.client.get("/export").data)
        time.sleep(3.6)
        self.assertEqual(self.client.post("/state",json=dict(action="reset",before=values)).json["history"],[])
if __name__=="__main__":
    unittest.main()
