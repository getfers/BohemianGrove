// Isolate the offline reader's event logic. No browser, audio device or file URL.
import vm from 'node:vm';
import fs from 'node:fs';
import assert from 'node:assert/strict';
const html=fs.readFileSync('Diner.html','utf8');
const code=html.match(/<script>([\s\S]+?)<\/script>/)[1];
const node=()=>({children:[],style:{},replaceChildren(){this.children=[]},append(b){this.children.push(b)}});
const views=new Map();
const document={documentElement:{},getElementById(id){if(!views.has(id))views.set(id,node());return views.get(id)},createElement:node,addEventListener(){}};
const ctx=vm.createContext({document,window:{},setInterval(){},clearInterval(){}});
vm.runInContext(code,ctx);
const step=s=>vm.runInContext(s,ctx);
for (let lang of ['ru','en']) {
 if(step('lang')!==lang)views.get('lang').onclick();
 for(let mask=0;mask<32;mask++){
  views.get('reset').onclick();
  let actions=0,choices=0,count=0;
  while(step('id')){
   assert(++count<100);
   step('go()');
   const n=step('data[lang].nodes[id]');
   assert.equal(views.get('line').textContent,n.text);
   if(n.action){step('go()');assert.equal(step('id'),n.id);actions++}
   const index=n.choices.length?((mask>>choices++)&1):0;
   views.get('actions').children[index].onclick();
  }
  assert.equal(choices,5);assert.equal(actions,5);
  assert.equal(views.get('line').textContent,step('data[lang].t.later'));
 }
}
console.log('64 full offline dialogue simulations passed.');
