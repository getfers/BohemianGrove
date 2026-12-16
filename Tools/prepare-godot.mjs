// Resonant effects only. Field recordings and speech live in Godot/audio.
import fs from 'node:fs';
const dir='Godot/generated/';
fs.mkdirSync(dir,{recursive:true});
await import('./surfaces.mjs');
fs.mkdirSync('Builds/Godot/',{recursive:true});
for (const lang of ['en','ru']) fs.copyFileSync('Assets/Resources/Story/'+lang+'.json',dir+lang+'.json');
const sr=22050,{PI,sin,cos,exp,min,max,pow}=Math,tau=2*PI;
let seed=88917;
const rand=()=>((seed=Math.imul(seed,1664525)+1013904223>>>0)/4294967296);
function track(key,length,amp,compose,loop=false){
 const size=Math.round(length*sr),wave=new Float32Array(size);
 function layer(at,duration,fn){
  const first=Math.round(sr*at),n=Math.ceil(sr*duration);
  for(let i=0;i<n;i++){
   const j=first+i;if(j>=size&&!loop)break;
   wave[j%size]+=fn(i/sr,i/n)*min(1,i/26,(n-i)/110)
  }
 }
 const ping=(at,hz,vol,decay)=>layer(at,6/decay,t=>vol*exp(-decay*t)*sin(tau*hz*t));
 const plate=at=>[924,1853,2905,4096].forEach((f,i)=>ping(at+rand()*.015,f,1/(i+2),9+i*5));
 compose(layer,ping,plate);
 let peak=.001;
 for(const x of wave)peak=max(peak,Math.abs(x));
 const buf=Buffer.alloc(size*2);
 for(let i=0;i<size;i++)buf.writeInt16LE(Math.round(32767*amp*wave[i]/peak),i*2);
 fs.writeFileSync(dir+key+'.pcm',buf)
}
track('diner',27,.17,(add,ping,plate)=>{
 for(const t of [1.2,1.44,6.1,10.45,17.1,17.24,17.63,24.5])plate(t);
 add(0,27,t=>.055*sin(tau*60*t)+.014*sin(tau*120*t));
 for(const t of [4,21])add(t,.58,(s,u)=>.13*sin(PI*u)*sin(tau*171*s+12*sin(15*s)))
},true);
track('room',12,.036,(add,ping)=>{
 for(let j=0;j<12;j++)ping(j+.22,j%2?854:717,.31,94);
 add(0,12,t=>.057*sin(tau*60*t)+.019*sin(tau*120*t));
},true);
track('fire',13,.25,(add,ping)=>{
 for(let j=0;j<113;j++){
  const t=rand()*13, f=115+rand()**3*1690;
  ping(t,f,rand()**2,45+rand()*140);ping(t+.012,f*.61,.22,67)
 }
},true);
track('engine',6,.35,add=>add(0,6,(t,u)=>{
 const a=tau*27*t+.46*sin(tau*2*u)+.2*sin(22*t);
 return .45*sin(a)+.83*sin(2*a)+.34*sin(4*a)+.17*sin(8*a)
}),true);
track('chant',16,.42,add=>{
 for(let j=0;j<14;j++)for(let k=0;k<4;k++){
  const hz=[82.4,82.4,98,73.42][k]*(j%4===0?1.5:1)*(.986+.028*rand());
  const phase=rand()*tau;
  add(k*4+rand()*.36,4.24,(t,u)=>{
   const a=tau*hz*t+.22*sin(t*27+phase)+.95*sin(3*t+phase);
   const vowel=sin(a)+.59*sin(2*a)+.39*sin(3*a)+(.32+.19*sin(4*t))*sin(5*a)+.24*sin(6*a)+.081*sin(11*a);
   return vowel*pow(sin(PI*u),.58)
  })
 }
},true);
track('horn',7,.68,add=>{
 for(let j=0;j<4;j++)add(j*.32,5.8,(t,u)=>{
  const a=2*PI*61.7*t+2.9*exp(-6*t)+.25*sin(16*t);
  return min(1,t*3)*min(1,(1-u)*2)*(sin(a)+.59*sin(2*a)+.382*sin(3*a)+.18*sin(5*a))*pow(.46,j)
 })
});
track('bite',.77,.25,(add,ping,plate)=>{plate(.01);ping(.25,384,.22,40);ping(.43,308,.19,43)});
track('sip',1,.21,(add,ping,plate)=>{
 for(let i=0;i<24;i++)ping(.11+rand()*.38,276+rand()*646,.19,80);
 plate(.74)
});
track('click',.17,.23,(add,ping)=>{ping(.009,538,.45,42);ping(.035,297,.78,48)});
track('paper',.69,.13,(add,ping)=>{
 for(let j=0;j<39;j++)ping(rand()*.5,440+rand()*1440,.15,88)
});
track('door',1.64,.42,(add,ping)=>{
 ping(.03,139,.66,15);ping(.1,719,.25,30);
 add(.13,1.45,(t,u)=>sin(PI*u)*.17*sin(1290*t+25*sin(9*t))*(.6+.4*sin(29*t)))
});
track('twig',.52,.47,(add,ping)=>{for(let i=0;i<6;i++)ping(rand()*.18,650+rand()*970,.52,79);ping(.11,340,.39,25)});
track('tick',.04,.052,(add,ping)=>{ping(0,441,.8,149);ping(.005,1180,.37,174)});
track('sting',3,.67,add=>add(0,3,t=>exp(-2.2*t)*(sin(tau*43*t+68*(1-exp(-16*t)))+.45*sin(tau*87*t))));
track('pulse',.65,.53,(add,ping)=>{ping(0,58,1,14);ping(.22,72,.72,18)});
track('outro',32,.31,add=>{
 const notes=[0,7,10,14,3,10,15,19,-4,3,7,10,-2,5,8,12];
 for(let i=0;i<32;i++){
  const f=110*pow(2,notes[i%16]/12);
  add((i>>2)*4+(i%4)*.36,6.8,(t,u)=>{
   const a=t*tau*f+.21*sin(t*15);
   return min(1,t*2)*exp(-.51*t)*(sin(a)+.53*sin(a*1.004)+.17*sin(a*2)+.087*sin(a*3.003))*min(1,(1-u)*4)
  })
 }
});
console.log('Prepared both stories and '+fs.readdirSync(dir).filter(x=>x.endsWith('.pcm')).length+' sound clips');
