import fs from 'node:fs';
const story={};
for(const lang of ['en','ru']){
 const book=JSON.parse(fs.readFileSync('Assets/Resources/Story/'+lang+'.json','utf8'));
 story[lang]={t:Object.fromEntries(book.labels.map(l=>[l.id,l.text])),nodes:Object.fromEntries(book.nodes.slice(0,book.nodes.findIndex(n=>n.id==='week')).map(n=>[n.id,n]))};
}
const html=fs.readFileSync('Tools/preview.template.html','utf8').replace('__STORY__',()=>JSON.stringify(story).replaceAll('<','\\u003c'));
fs.writeFileSync('Diner.html',html);
const nodes=Object.values(story.en.nodes);
let md='# I   /   Last Refill · До закрытия\n\nНачало — `diner`. Каждая строка указывает следующий узел. Полные тексты и связи берутся из игровых JSON. [Интерактивная версия](../Diner.html) работает без сети.\n\n| ID | Кто | English | Русский | Далее |\n|---|---|---|---|---|\n';
for(const node of nodes) {
 let other=story.ru.nodes[node.id];
 md+='| '+node.id+' | '+story.ru.t[node.who]+' | '+node.text+' | '+other.text+' | '+(node.action?'**E · '+story.ru.t[node.action]+'** → ':'')+(node.next||(node.choices.length?'Выбор':'Акт II'))+' |\n';
 node.choices.forEach((c,i)=>{md+='| ↳ '+(i+1)+' | Лео | '+c.text+' | '+other.choices[i].text+' | '+c.next+' |\n';});
}
fs.mkdirSync('Docs',{recursive:true});
fs.writeFileSync('Docs/Diner.md',md);
