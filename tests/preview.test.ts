import test from 'node:test'
import assert from 'node:assert/strict'
import app from '../cms/extensions/preview.ts'
import { memoryD1 } from './support/sqlite.ts'
import { midnight } from '../cms/extensions/preview-config.ts'

test('체험판 접수, 조회 권한, 자정 초기화', async () => {
 const {db,sqlite,close}=memoryD1(true)
 const env={DB:db,SESSION_HASH_SALT:crypto.randomUUID(),DATA_ENCRYPTION_KEY:crypto.randomUUID()}
 const ctx={waitUntil(){}}
 const origin='https://example.test'
 let cookie=''
 const call=(path,body)=>app.request(origin+path,{method:body?'POST':'GET',headers:{Origin:origin,Cookie:cookie,'Content-Type':'application/json','Idempotency-Key':crypto.randomUUID()},body:body&&JSON.stringify(body)},env,ctx)
 const q=s=>sqlite.prepare(s).get()
 try{
 const login=await call('/admin',{})
 assert.equal(login.status,303)
 cookie=login.headers.get('set-cookie').split(';')[0]
 assert.equal(q('SELECT role FROM admin_accounts').role,'viewer')
 assert.equal((await call('/api/admin/modules')).status,404)

  const {data}=await (await call('/api/cms/v1/forms/consultation')).json()
  const r=await call('/api/cms/v1/forms/consultation/submissions',{version:data.version,consent:true,values:Object.fromEntries(data.fields.map(f=>[f.key,f.options[0]]))})
  assert.equal(r.status,201)
  const {id}=await r.json()
  assert.equal((await call('/admin/forms/submissions/'+id)).status,200)
  for(const key of ["metrics","service","how","reviews","news","press","pricing","prepare","questions"]){
    const url='/api/cms/v1/boards/'+key+'/posts'
    const list=await call(url)
    assert.equal(list.status,200,key)
    const posts=(await list.json()).data
    if(posts.length)assert.ok((await (await call(url+'/'+posts[0].slug)).json()).data.bodyHtml)
  }
  
  sqlite.exec('UPDATE form_submissions SET created_at=1')
 const reset=await app.request('https://joripspace-cron.internal/jobs/cleanup',{method:'POST'},env,ctx)
 assert.equal(reset.status,200)
 assert.equal(q('SELECT count(*) n FROM form_submissions').n,0)
 assert.equal(midnight(Date.parse('2026-12-14T15:00:00Z')),Date.parse('2026-12-14T15:00:00Z'))
 }finally{close()}
})
