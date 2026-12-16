import fs from 'node:fs';
// Small seamless noise field exclusively for animated water and flame shaders.
const N=256, {floor,min,max}=Math;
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
const map=Buffer.alloc(N*N*3);
for(let y=0;y<N;y++)for(let x=0;x<N;x++){
 const u=x/N,v=y/N,rand=hash(x,y);
 const texture=.37*noise(u,v,5)+.24*noise(u,v,32)+.21*noise(u,v,101)+.18*rand;
 const wave=.67*noise(u,v,5,53)+.33*noise(u,v,13,91);
 let j=(y*N+x)*3;
 for(const a of [.63+.37*texture,.115,wave])map[j++]=Math.round(255*clamp(a));
}
fs.writeFileSync('Godot/generated/water.texbin',map);
