// Deterministic mono PCM generation. No recordings or network requests.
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
  let bass=0,mid=0,air=0;
  for(let i=0;i<n;i++){
   const j=first+i;if(j>=size&&!loop)break;
   const noise=rand()*2-1;
   bass+=.021*(noise-bass);mid+=.19*(noise-mid);air+=.6*(noise-air);
   wave[j%size]+=fn(i/sr,i/n,bass*8,(mid-bass)*3,noise-air)*min(1,i/26,(n-i)/110)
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
track('diner',13,.27,(add,ping,plate)=>{
 add(0,13,(t,u,b,m)=>.16*b+.045*m+.05*sin(120*tau*t));
 for(let j=0;j<20;j++){
  const hz=95+rand()*173,rate=2+rand()*2;
  for(let k=0;k<8;k++){
   const formant=4+rand()*4;
   add(rand()*13,.56+rand()*1.1,(t,u,b,m)=>{
    const a=hz*tau*t+3*sin(t*9);
    return .117*sin(PI*u)*(.58+.42*sin(tau*t*rate))*(.42*sin(a)+.21*sin(2*a)+.14*sin(a*formant)+.15*m+.24*b)
   })
  }
 }
 for(const t of [1.2,2.1,5.9,6.35,10.45])plate(t);
},true);
track('room',8,.135,(add)=>add(0,8,(t,u,b,m)=>b*.52+m*.114+.15*sin(tau*60*t)+.079*sin(tau*120*t)),true);
track('wind',15,.34,(add,ping)=>{
 add(0,15,(t,u,b,m,h)=>(.6+.23*sin(tau*u*3)+.125*sin(tau*u*7))*(b+.27*m+.083*h));
 for(let i=0;i<32;i++)add(rand()*15,.16+rand()*.45,(t,u,b,m,h)=>sin(PI*u)*(.19*m+.3*h));
 for(let i=0;i<7;i++)ping(4+i*.12,3830+rand()*120,.114,23)
},true);
track('fire',7,.46,add=>{
 add(0,7,(t,u,b,m,h)=>(.17*b+.09*m+.055*h)*(.77+.21*sin(28*t)));
 for(let j=0;j<310;j++){
  let volume=rand()**3;
  add(rand()*7,.1,(t,u,b,m,h)=>volume*(.6*m+1.6*h)*exp(-125*t))
 }
},true);
track('engine',6,.44,add=>add(0,6,(t,u,b,m)=>{
 const a=tau*27*t+.46*sin(tau*2*u)+.2*b;
 return .45*sin(a)+.83*sin(2*a)+.34*sin(4*a)+.17*sin(8*a)+.13*m+.28*b
}),true);
track('chant',16,.42,add=>{
 for(let j=0;j<14;j++)for(let k=0;k<4;k++){
  const hz=[82.4,82.4,98,73.42][k]*(j%4===0?1.5:1)*(.986+.028*rand());
  const phase=rand()*tau;
  add(k*4+rand()*.36,4.24,(t,u,b,m)=>{
   const a=tau*hz*t+.22*sin(t*27+phase)+.95*sin(3*t+phase);
   const vowel=sin(a)+.59*sin(2*a)+.39*sin(3*a)+(.32+.19*sin(4*t))*sin(5*a)+.24*sin(6*a)+.081*sin(11*a);
   return (vowel+.097*m)*pow(sin(PI*u),.58)
  })
 }
},true);
track('horn',7,.68,add=>{
 for(let j=0;j<4;j++)add(j*.32,5.8,(t,u,b,m)=>{
  const a=2*PI*61.7*t+2.9*exp(-6*t)+.25*sin(16*t);
  return min(1,t*3)*min(1,(1-u)*2)*(sin(a)+.59*sin(2*a)+.382*sin(3*a)+.18*sin(5*a)+.061*m)*pow(.46,j)
 })
});
for(const surface of ['wood','needles'])for(let i=0;i<4;i++)track(surface+i,.46,.39,(add,ping)=>{
 const forest=surface==='needles';
 for(const at of [0,.084+rand()*.034]){
  add(at,.31,(t,u,b,m,h)=>exp(-20*t)*(b+(.13+(forest?.34:0))*m+.18*h));
  ping(at,78+rand()*28,.9,24)
 }
 if(forest)for(let j=0;j<45;j++)add(rand()*.24,.054,(t,u,b,m,h)=>.75*(m+h)*exp(-125*t));
 else ping(.03,214,.26,16);
});
track('bite',.77,.35,(add,ping,plate)=>{
 plate(.01);
 for(let i=0;i<3;i++)add(.21+i*.13,.167,(t,u,b,m,h)=>sin(PI*u)*(.34*m+.19*h+.17*b))
});
track('sip',1,.29,(add,ping,plate)=>{
 add(.014,.56,(t,u,b,m,h)=>sin(PI*u)*(b*.14+m*.214+h*.41+.14*sin(2410*t+12*sin(30*t))));
 for(let i=0;i<24;i++)ping(.11+rand()*.38,276+rand()*646,.19,80);
 plate(.74)
});
track('click',.17,.37,(add,ping)=>{ping(.009,538,.45,42);add(.02,.11,(t,u,b,m)=>m*exp(-60*t))});
track('paper',.69,.36,add=>add(0,.69,(t,u,b,m,h)=>sin(PI*u)*(.57+.36*cos(18*t))*(.44*h+.22*m)));
track('door',1.64,.45,(add,ping)=>{
 ping(.03,139,.66,15);ping(.1,719,.25,30);
 add(.13,1.45,(t,u,b,m)=>sin(PI*u)*(.19*sin(1290*t+25*sin(9*t))+.19*m+.37*b)*(.6+.4*sin(29*t)))
});
track('twig',.52,.62,(add,ping)=>{for(let i=0;i<6;i++)add(rand()*.18,.22,(t,u,b,m,h)=>exp(-50*t)*(h+.5*m+.32*b));ping(.11,340,.39,25)});
track('tick',.027,.1,(add,ping)=>ping(0,772,1,190));
track('sting',3,.87,add=>add(0,3,(t,u,b,m)=>exp(-2.2*t)*(sin(tau*43*t+68*(1-exp(-16*t)))+.45*sin(tau*87*t)+.54*m*exp(-7*t))));
track('pulse',.65,.53,(add,ping)=>{ping(0,58,1,14);ping(.22,72,.72,18)});
track('outro',32,.63,add=>{
 const notes=[0,7,10,14,3,10,15,19,-4,3,7,10,-2,5,8,12];
 for(let i=0;i<32;i++){
  const f=110*pow(2,notes[i%16]/12);
  add((i>>2)*4+(i%4)*.36,6.8,(t,u)=>{
   const a=t*tau*f+.21*sin(t*15);
   return min(1,t*2)*exp(-.51*t)*(sin(a)+.53*sin(a*1.004)+.17*sin(a*2)+.087*sin(a*3.003))*min(1,(1-u)*4)
  })
 }
 add(0,32,(t,u,b,m,h)=>.02*h+.011*b)
});
console.log('Prepared both stories and '+fs.readdirSync(dir).filter(x=>x.endsWith('.pcm')).length+' sound clips');
