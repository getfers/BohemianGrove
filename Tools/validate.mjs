import fs from 'node:fs';
import assert from 'node:assert/strict';
const load = lang => JSON.parse(fs.readFileSync('Assets/Resources/Story/'+lang+'.json','utf8'));
const paths = (id, map, stack = []) => {
  if(!id) return [[]];
  assert(!stack.includes(id), 'cycle: '+id);
  const n = map.get(id);
  assert(n,'missing node '+id);
  const children=n.choices.length ? n.choices.map(c=>c.next) : [n.next];
  return children.flatMap(k=>paths(k,map,[...stack,id]).map(rest=>[n,...rest]));
};
const roots='diner week map letter print lamp cloth out arrival passed inside hollow ridge worn caughtWord caughtShoe night car waited'.split(' ');
const en=load('en'),ru=load('ru');
const shape=b=>b.nodes.map(n=>[n.id,n.who,n.next,n.action,...n.choices.map(c=>c.next)]);
assert.deepEqual(shape(en),shape(ru));
assert.deepEqual(en.labels.map(l=>l.id),ru.labels.map(l=>l.id));
const allCode=fs.readdirSync('Assets/Scripts').filter(f=>f.endsWith('.cs')).map(f=>fs.readFileSync('Assets/Scripts/'+f,'utf8')).join('\n');
for(const [lang,book] of Object.entries({en,ru})){
  const map=new Map(book.nodes.map(n=>[n.id,n]));
  const labels=new Map(book.labels.map(l=>[l.id,l.text]));
  assert.equal(labels.size,book.labels.length);
  assert.equal(map.size,book.nodes.length);
  for(const [,value] of labels) assert(value.trim().length);
  for(const match of allCode.matchAll(/(?:\bT\(|objective=|Card\()"([^"]+)"(?!\+)/g)) assert(labels.has(match[1]),match[1]);
  for(let i=0;i<7;i++) assert(labels.has('board'+i));
  for (const id of 'first second third fourth fifth sixth seventh shout later tonight missing names last end street dinerboard pole quit'.split(' '))
    assert(labels.has(id), 'Missing cinematic or menu label: '+id);
  assert.match(labels.get('missing'),lang==='en'?/MISSING TEENAGERS/:/ПРОПАЛИ ПОДРОСТКИ/);
  const script=book.nodes.map(n=>n.text).join(' ');
  assert.match(script,lang==='en'?/Reddit/:/Реддит/);
  assert.match(script,lang==='en'?/Bohemian Grove/:/Богемской роще/);
  for(const n of map.values()){
    assert(labels.has(n.who));
    assert(n.text.trim().length && n.choices.length<=2);
    if(n.choices.length) assert(!n.next && !n.action);
    for(const c of n.choices) assert(c.text && c.next);
    if(n.action) assert(n.next && labels.has(n.action));
  }
  const seen=new Set();
  for(const key of roots){
    const routes=paths(key,map);
    for(const route of routes) {
      route.forEach(n=>seen.add(n.id));
      const actions=route.map(n=>n.action).filter(Boolean);
      assert.deepEqual(actions,key==='diner'?['bite','sip','bite','sip','bite']:[]);
    }
    if(key==='diner'){
      assert.equal(routes.length,32);
      const counts=routes.map(path=>path.reduce((sum,n,i)=>{
        const choice=n.choices.find(c=>c.next===path[i+1]?.id);
        return sum+n.text.split(/\s+/).length+(choice?choice.text.split(/\s+/).length:0);
      },0));
      console.log(lang, routes.length,'diner paths',Math.min(...counts),'-',Math.max(...counts),'words');
    }
  }
  assert.deepEqual([...map.keys()].filter(k=>!seen.has(k)),[]);
  console.log(lang,seen.size,'reachable nodes,',labels.size,'labels');
}
const yaml=fs.readFileSync('Assets/Scenes/MonteRio.unity','utf8');
const guid=path=>fs.readFileSync(path+'.meta','utf8').match(/guid: (\w+)/)[1];
assert(yaml.includes(guid('Assets/Scripts/NightStory.cs')));
assert(fs.readFileSync('ProjectSettings/EditorBuildSettings.asset','utf8').includes(guid('Assets/Scenes/MonteRio.unity')));
for (const name of ['Tape','Surface']) assert(fs.existsSync('Assets/Resources/'+name+'.shader'));
console.log('Story graphs and scene bindings OK');
