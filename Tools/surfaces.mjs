import fs from 'node:fs';
// Tileable 256-square material maps. RGB stores diffuse reflectance, roughness and height.
const N=256, {sin,cos,abs,PI,floor,min,max}=Math;
const clamp=x=>min(1,max(0,x)),mix=(a,b,t)=>a+(b-a)*t;
function hash(x,y){
 let a=Math.imul(x+1239,3526471)^Math.imul(y+1461,4311271);
 a=Math.imul(a^(a>>>13),193223321);
 return ((a^(a>>>16))>>>0)/4294967296;
}
function noise(x,y,n,m=n){
 x*=n;y*=m;
 let a=floor(x),b=floor(y),u=x-a,v=y-b;
 u=u*u*(3-2*u);v=v*v*(3-2*v);
 const p=(i,j)=>hash((i+n*20)%n,(j+m*20)%m);
 return mix(mix(p(a,b),p(a+1,b),u),mix(p(a,b+1),p(a+1,b+1),u),v);
}
const maps=['plaster','bark','water','stone','laminate','wood','fabric','asphalt','steel','leather','hair','siding','needles'];
for(const name of maps){
 const map=Buffer.alloc(N*N*3);
 for(let y=0;y<N;y++)for(let x=0;x<N;x++){
  const u=x/N,v=y/N,rand=hash(x,y),mid=noise(u,v,32),fine=noise(u,v,101),low=noise(u,v,5);
  const texture=.37*low+.24*mid+.21*fine+.18*rand;
  let d=.63+.37*texture,r=.62+.24*mid,h=.5+.16*(texture-.5);
  if(name==='wood'||name==='bark'||name==='hair'){
   let a=name==='wood'?v:u,b=name==='wood'?u:v;
   let wobble=a+.073*(noise(a,b,5,3)-.5)+.011*sin(PI*6*b);
   let fiber=noise(wobble,b,85,5),bands=abs(sin(PI*(wobble*27+fiber*.55)));
   let pit=clamp((.36-fiber)*4);
   d=.47+.23*bands+.26*fiber+.14*texture-.17*pit;
   if(name==='wood'){
    const seam=(y%64<2||((x+floor(y/64)*103)%256===0));
    if(seam)d*=.43;
    r=.32+.34*texture;h=d*.62;
   } else {h=.26+.56*fiber+.18*fine-.11*pit;r=.86;}
  } else if(name==='fabric'){
   const weave=sin(PI*x)*.1+cos(PI*y)*cos(PI*x);
   const fold=sin(PI*(u*11+.45*noise(u,v,5,3)));
   d=.68+.24*texture+.081*weave+.065*fold;
   h=.41+.092*weave+.22*fold+.16*rand;
   r=.83+.15*mid;
  } else if(name==='asphalt'){
   const wet=clamp((noise(u,v,6)+.27*mid+.08*rand-.53)*6);
   d=(.48+.38*rand+.2*mid+.1*low)*(1-.32*wet);
   r=mix(.52+.28*rand,.082+.076*mid,wet);
   h=mix(.14+.24*rand+.44*fine+.18*mid,.54+.018*mid,wet);
  } else if(name==='stone'||name==='needles'){
   d=.27+.9*texture;
   h=.3*rand+.27*mid+.24*fine+.19*low;
   if(name==='needles'&&noise(u+v,v,111,12)>.82){d+=.22;h+=.12}
  } else if(name==='siding'){
   const f=y%24;
   d=(.66+.23*texture+.12*noise(u,v,7,73))*(f<2?.37:f<5?.77:1.);
   h=.16+.64*f/24+.055*fine;r=.61+.23*mid;
  } else if(name==='water'){h=.67*noise(u,v,5,53)+.33*noise(u,v,13,91);r=.115;}
  else if(name==='steel'){r=.149+.144*texture;h=.5+rand*.018;d=.86+.14*fine}
  else if(name==='leather'){r=.42+.24*mid;d=.77+.25*texture;h=.42+.115*fine}
  else if(name==='laminate'){d=.69+.27*texture;r=.24+.21*texture;h=.49+.038*rand}
  let j=(y*N+x)*3;
  for(const a of [d,r,h])map[j++]=Math.round(255*clamp(a));
 }
 fs.writeFileSync('Godot/generated/'+name+'.texbin',map);
}
console.log('Wrote '+maps.length+' 256x256 PBR tiles');
// A frond silhouette with paired, tapered leaflets. Blue stores the cutout mask.
const fern=Buffer.alloc(N*N*3);
function stroke(x,y,dx,dy,w,tone){
 for(let i=0;i<180;i++){
  const u=i/180,cx=x+u*dx,cy=y+u*dy-6*sin(PI*u);
  const r=w*(.24+.84*sin(PI*u))+.4;
  for(let a=floor(cx-r);a<=cx+r;a++)for(let b=floor(cy-r);b<=cy+r;b++){
   if(a<0||b<0||a>=N||b>=N||(a-cx)**2+(b-cy)**2>r*r)continue;
   const j=(b*N+a)*3;
   fern[j]=min(255,tone+47*u+hash(a,b)*47);
   fern[j+1]=230;
   fern[j+2]=255;
  }
 }
}
stroke(128,260,0,-253,1.5,160);
for(let j=0;j<20;j++)for(const side of [-1,1]){
 const u=(j+1)/21,y=239-u*224;
 stroke(128,y+side*2,side*(99+23*hash(j,side))*sin(PI*(u*.79+.21))**.81,
  -min(y-2,24+29*u+6*hash(side,j)),7-u*3,87+37*hash(j,side));
}
fs.writeFileSync('Godot/generated/fern.texbin',fern);
