const $=s=>document.querySelector(s), ctx=$('canvas').getContext('2d')
let items=[], angle=0,busy=false
const color=i=>['#7452ed','#ec4979','#ffa633','#13af98','#3480ed','#ba4acc'][i]||('hsl('+i*137+' 65% 45%)')
function draw(){
 ctx.resetTransform();ctx.clearRect(0,0,1100,1100);ctx.translate(550,550)
 const step=2*Math.PI/items.length
 items.forEach((v,i)=>{
  ctx.save();ctx.rotate(i*step-Math.PI/2)
  ctx.beginPath();ctx.moveTo(0,0);ctx.arc(0,0,518,-step/2,step/2);ctx.fillStyle=color(i);ctx.fill()
  ctx.fillStyle='white';ctx.font='bold 42px Segoe UI';ctx.textAlign='center'
  if(Math.sin(i*step)<-0.01){ctx.rotate(Math.PI);ctx.fillText(v,-320,14,340)}
  else ctx.fillText(v,320,14,340)
  ctx.restore()
 })
 for(const r of [518,74,36]){
  ctx.beginPath();ctx.arc(0,0,r,0,Math.PI*2);ctx.strokeStyle='white';ctx.lineWidth=16
  if(r===518)ctx.stroke()
  else{ctx.fillStyle=r===74?'white':'#332675';ctx.fill()}
 }
}
function node(tag,text=''){const n=document.createElement(tag);n.textContent=text;return n}
function render(data){
 items=data.items;draw()
 $('#count').textContent=items.length+'/16'
 $('#list').replaceChildren()
 items.forEach((v,i)=>{
  const row=node('div'),dot=node('i'),edit=node('input'),del=node('button','×')
  row.className='row';dot.style.background=color(i);edit.value=v;edit.maxLength=24
  edit.setAttribute('aria-label','Edit '+v);del.setAttribute('aria-label','Delete '+v)
  edit.onkeydown=e=>{if(e.key==='Enter')edit.blur()}
  edit.onchange=()=>send('save',items.map((x,j)=>j===i?edit.value:x))
  del.onclick=()=>send('save',items.filter((_,j)=>j!==i))
  row.append(dot,edit,del);$('#list').append(row)
 })
 $('#log').replaceChildren()
 for(const [v,t] of data.history){
  const row=node('section');row.append(node('b',v),node('small',t+' UTC'));$('#log').append(row)
 }
 if(!data.history.length)$('#log').append(node('p','Your spins will appear here.'))
}
async function send(action,values){
 if(busy)return
 busy=true;$('#spin').disabled=true;$('main>div').inert=true;$('#error').textContent=''
 try{
  const res=await fetch('/state',action?{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({action,values,before:items})}:{})
  if(!res.ok)throw Error(res.status===409?'Wheel busy or changed. Refresh and try again.':'Use unique names of 1–24 characters, up to 16 options.')
  const data=await res.json();$('#status').textContent='● Online'
  if(action!=="spin")render(data)
  if(action==='spin'){
   $('output').textContent='Spinning…'
   angle+=1800+(720-angle%360-data.index*360/items.length)%360
   $('canvas').style.transform='rotate('+angle+'deg)'
   await $('canvas').getAnimations()[0]?.finished
   render(data)
   $('output').textContent='Winner · '+items[data.index]
  }else{
   $('canvas').style.transition='none';$('canvas').style.transform='rotate(0deg)';angle=0
   void $('canvas').offsetWidth;$('canvas').style.transition=''
   $('output').textContent=items.length<2?'Add at least two options':'Ready to spin?'
  }
  $('form').reset()
 }catch(e){$('#error').textContent=e.message;if(e instanceof TypeError)$('#status').textContent='Offline'
 document.querySelectorAll('.row input').forEach((el,i)=>el.value=items[i])}
 finally{busy=false;$('#spin').disabled=items.length<2;$('main>div').inert=false}
}
$('form').onsubmit=e=>{e.preventDefault();send('save',[...items,$('form input').value])}
$('#spin').onclick=()=>send('spin')
$('#reset').onclick=()=>confirm('Erase all history?')&&send('reset')
$('#clear').onclick=()=>confirm('Remove all options?')&&send('save',[])
$('input[type=file]').onchange=async e=>{
 const f=e.target.files[0];if(!f)return
 if(f.size>12000)$('#error').textContent='File too large'
 else await send('import',await f.text())
 e.target.value=''
}
send()

