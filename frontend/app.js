const $=s=>document.querySelector(s)
function node(tag,text,cls){
 const el=document.createElement(tag)
 el.textContent=text
 if(cls)el.className=cls
 return el
}
function menu(open){
 $('#links').classList.toggle('show',open)
 $('#menu').setAttribute('aria-expanded',open)
 $('#menu').setAttribute('aria-label',open?'메뉴 닫기':'메뉴 열기')
 $('#menu').textContent=open?'×':'☰'
}
$('#menu').onclick=()=>menu(!$('#links').classList.contains('show'))
$('#links').onclick=()=>menu(false)
document.addEventListener('keydown',e=>{if(e.key==='Escape')menu(false)})
const api='/api/cms/v1/'
const first=JSON.parse($('#first-load')?.textContent||'{}')
async function read(path){
 if(Object.hasOwn(first,path))return first[path]
 const res=await fetch(api+path)
 if(!res.ok)throw Error(path)
 return (await res.json()).data
}
const load=key=>read(key==='consultation'?'forms/consultation':'boards/'+key+'/posts?pageSize=24')
const media=k=>'/media/'+k.split('/').map(encodeURIComponent).join('/')
function picture(item,fallback){
 if(!item.imageKey)return fallback||null
 const image=node('img','')
 image.src=media(item.imageKey)
 image.alt=item.imageAlt||item.title
 image.loading='lazy'
 return image
}
const lines=text=>String(text||'').split(/\r?\n/).map(x=>x.trim()).filter(Boolean)
function serviceBlock(box,item,image){
 const copy=node('div','','copy')
 copy.append(node('small',item.category),node('h3',item.title),node('p',item.excerpt))
 const checks=lines(item.fields&&item.fields.checklist)
 if(checks.length){
  const ul=node('ul','','checks')
  ul.setAttribute('aria-label',item.title+' 포함 작업')
  for(const text of checks)ul.append(node('li',text))
  copy.append(ul)
 }
 box.append(copy)
 if(image){
  const panel=node('div','','panel')
  panel.append(image)
  box.append(panel)
 }
 return box
}
function faqItem(item){
 const box=node('details','')
 box.append(node('summary',item.title),node('p',item.excerpt))
 return box
}
function renderPricing(list,items){
 const groups=new Map()
 for(const item of items){
  const name=item.category||'요금'
  if(!groups.has(name))groups.set(name,[])
  groups.get(name).push(item)
 }
 for(const [name,rows] of groups){
  const group=node('div','','group')
  group.append(node('h3',name))
  const dl=node('dl','')
  for(const item of rows){
   const row=node('div','')
   const term=node('dt',item.title)
   if(item.excerpt)term.append(node('span',item.excerpt))
   row.append(term,node('dd',(item.fields&&item.fields.price)||'상담 후 안내'))
   dl.append(row)
  }
  group.append(dl)
  list.append(group)
 }
}
function unavailable(target){$(target).textContent='지금은 정보를 불러올 수 없습니다. 잠시 후 다시 확인해 주세요.'}
for(const list of document.querySelectorAll('[data-board]')){
 const key=list.dataset.board
 load(key).then(items=>{
  const photos=[...list.querySelectorAll('img')]
  list.replaceChildren()
  
  list.parentElement.hidden=!items.length
  const link=document.querySelector('nav a[href="#'+key+'"]')
  if(link)link.hidden=!items.length
  if(key==='stories'&&items.length){
   $('h1').textContent=items[0].title
   $('.hero p').textContent=items[0].excerpt
   if(items[0].imageKey)$('.hero img').src=media(items[0].imageKey)
   for(const tag of new Set(['전체',...items.map(x=>x.category).filter(Boolean)])){
    const b=node('button',tag)
    b.setAttribute('aria-pressed',tag==='전체')
    b.onclick=()=>{
     for(const btn of $('#filter').children)btn.setAttribute('aria-pressed',btn===b)
     Array.from(list.children).forEach((el,j)=>el.hidden=tag!=='전체'&&tag!==items[j].category)
    }
    $('#filter').append(b)
   }
  }
  if(key==='pricing'){renderPricing(list,items);return}
  items.forEach((item,index)=>{
   if(key==='questions'){list.append(faqItem(item));return}
   const box=node('article','')
   const image=picture(item,photos[index])
   if(key==='service'){list.append(serviceBlock(box,item,image));return}
   if(image)box.append(image)
   box.append(node('small',item.category))

   if(['stories','popular','work','news','notice','log','archive','press'].includes(key)){
    const open=node('button',item.title+' ↗')
    open.onclick=async()=>{
     const dialog=$('dialog'), body=$('dialog div')
     $('dialog h2').textContent=item.title
     $('dialog button').onclick=()=>dialog.close()
     body.textContent='불러오는 중…'
     dialog.showModal()
     try{
      const r=await fetch(api+'boards/'+key+'/posts/'+encodeURIComponent(item.slug))
      const data=(await r.json()).data
      if($('dialog h2').textContent!==item.title)return
      const doc=new DOMParser().parseFromString(data.bodyHtml,'text/html')
      body.textContent=doc.body.innerText||item.excerpt
      if(box.querySelector('img'))body.prepend(box.querySelector('img').cloneNode())
     }catch{body.textContent=item.excerpt}
    }
    if(key==='stories'&&!index)$('#read').onclick=e=>{e.preventDefault();open.click()}
    box.append(open,node('p',item.excerpt))
   }else box.append(node('h3',item.title),node('p',item.excerpt))
   list.append(box)
  })
 }).catch(()=>{list.parentElement.hidden=true})
}

load('consultation').then(data=>{
 if(data.state!=='open')throw Error()
 const form=$('form')
 $('#formNotice').textContent=data.description
 for(const field of data.fields){
  const label=node('label',field.label)
  const el=node(field.type==='select'?'select':field.type==='textarea'?'textarea':'input','')
  if(field.type==='select'){
   el.add(new Option('선택해 주세요',''))
   field.options.forEach(value=>el.add(new Option(value,value)))
  }else if(el.tagName==='INPUT')el.type=field.type
  el.name=field.key
  el.required=field.required
  label.append(el)
  $('#fields').append(label)
 }
 $('#consent+span').textContent=data.consentText
 form.hidden=false
 let key=crypto.randomUUID()
 form.oninput=()=>{key=crypto.randomUUID();$('#result').textContent=''}
 form.onsubmit=async e=>{
  e.preventDefault()
  const btn=$('form button')
  btn.disabled=true
  $('#result').textContent='접수 중입니다.'
  try{
   const res=await fetch(api+'forms/consultation/submissions',{method:'POST',headers:{'Content-Type':'application/json','Idempotency-Key':key},body:JSON.stringify({version:data.version,consent:$('#consent').checked,values:Object.fromEntries(new FormData(form))})})
   if(!res.ok||!(await res.json()).ok)throw Error()
   form.reset()
   key=crypto.randomUUID()
   $('#result').textContent='청소 문의가 접수되었습니다.'
  }catch{$('#result').textContent='접수 여부를 확인하지 못했습니다. 입력 내용을 확인하고 다시 시도해 주세요.'}
  finally{btn.disabled=false}
 }
}).catch(()=>$('#formNotice').textContent='현재 온라인 신청을 받지 않습니다.')
