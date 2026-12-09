/* SAPERROR Live Environment V2.4 — clock-driven, independent from game scene lifecycle. */
(function(root){
'use strict';
function createEnvironment(cfg,random=Math.random){
 const range=(a,b)=>a+(b-a)*random(); const clamp=(n,a,b)=>Math.max(a,Math.min(b,n));
 let t=0,mode='POWER_OFF',modeSince=0,level=0,target=0,nextStep=Infinity,episode=null,episodeId=0,nextLamp=range(...cfg.lamp.interval);
 const meters=cfg.meters.map(m=>({angle:m.min,velocity:0,target:m.min,base:0,jitter:0,next:Infinity,nextJitter:Infinity,start:0,end:0,sweepUntil:0,nextSweep:Infinity,direction:1,phase:'off'}));
 const powered=()=>mode!=='POWER_OFF'&&mode!=='POWERING_OFF';
 const lampAt=ms=>{let on=true;for(const [at,value] of cfg.lamp.cues){if(ms<at)break;on=value;}return on;};
 function setMode(m){mode=m;modeSince=t;}
 function startPower(){if(mode!=='POWER_OFF')return false;setMode('BOOTING');target=1+Math.floor(random()*5);nextStep=t+range(...cfg.indicator.step);meters.forEach((m,i)=>{const c=cfg.meters[i];m.angle=c.min;m.velocity=0;m.base=range(...c.baseRange);m.jitter=0;m.start=t;m.end=t+range(...c.startup.duration);m.sweepUntil=m.end-c.startup.settle;m.direction=1;m.target=c.max*range(...c.startup.amplitude);m.nextSweep=t+range(...c.startup.step);m.phase='startup';m.next=Infinity;m.nextJitter=Infinity;});return true;}
 function bootComplete(){if(mode!=='BOOTING')return false;setMode('MAIN_MENU');return true;}
 function powerOff(){if(!powered())return false;setMode('POWERING_OFF');level=0;target=0;nextStep=Infinity;meters.forEach((m,i)=>{m.angle=cfg.meters[i].min;m.velocity=0;m.target=m.angle;m.next=Infinity;m.nextJitter=Infinity;m.nextSweep=Infinity;m.phase='off';});return true;}
 function finishOff(){if(mode!=='POWERING_OFF')return false;setMode('POWER_OFF');return true;}
 function event(e){switch(e){case 'power':return startPower();case 'boot_complete':return bootComplete();case 'power_off':return powerOff();case 'off_complete':return finishOff();case 'menu':if(!['MAIN_MENU','MATCH_ACTIVE','ROUND_LOST','LEVEL_COMPLETE'].includes(mode))return false;setMode('MAIN_MENU');return true;case 'match':if(!['MAIN_MENU','ROUND_LOST','LEVEL_COMPLETE'].includes(mode))return false;setMode('MATCH_ACTIVE');return true;case 'lost':case 'win':if(mode!=='MATCH_ACTIVE')return false;setMode(e==='lost'?'ROUND_LOST':'LEVEL_COMPLETE');return true;default:return false;}}
 function tick(now){if(!Number.isFinite(now)||now<t)throw Error('Non-monotonic clock');let dt=(now-t)/1000;t=now;
  if(t>=nextLamp){do{episode={id:++episodeId,start:nextLamp};nextLamp+=range(...cfg.lamp.interval);}while(t>=nextLamp);}
  if(episode&&t-episode.start>=cfg.lamp.duration)episode=null;
  if(powered()){
   if(t>=nextStep){if(level===target){let choice=Math.floor(random()*5);target=choice>=level?choice+1:choice;}level+=Math.sign(target-level);nextStep=t+range(...(level===target?cfg.indicator.hold:cfg.indicator.step));}
   for(let i=0;i<meters.length;i++){
    const m=meters[i],c=cfg.meters[i],boot=c.startup;
    let spring=110,damping=18;
    if(t<m.sweepUntil){
     // Pleasant analog startup: lively and unstable, but never full windshield-wiper swings.
     // The pointer jitters around the mid area with a few stronger nudges, then calms down.
     m.phase='startup';spring=boot.spring*.78;damping=boot.damping+8;
     if(t>=m.nextSweep){
      const total=Math.max(1,m.sweepUntil-m.start);
      const progress=clamp((t-m.start)/total,0,1);
      const fade=1-progress;
      const baseEnvelope=.14+.30*fade;            // broad at the start, tight near settle
      const nudge=random()<(.28*fade+.08)?(.10+.16*fade):0; // occasional stronger kick
      const drift=range(-.06,.06)*fade;          // slight bias drift while powering up
      const kick=range(-(baseEnvelope+nudge),(baseEnvelope+nudge));
      m.target=clamp(m.base+drift+kick,-0.72,0.72);
      m.nextSweep=t+range(Math.max(90,boot.step[0]*.65),Math.max(160,boot.step[1]*.78));
     }
    }else if(t<m.end){
     m.phase='settling';m.target=m.base;
    }else{
     if(m.phase!=='idle'){
      m.phase='idle';m.next=t+range(...c.hold);m.nextJitter=t+range(...c.jitterInterval);m.jitter=0;
     }
     if(t>=m.next){m.base=clamp(m.base+range(-c.baseStepMax,c.baseStepMax),...c.baseRange);m.next=t+range(...c.hold);}
     if(t>=m.nextJitter){m.jitter=range(-c.jitterMax,c.jitterMax);m.nextJitter=t+range(...c.jitterInterval);}
     m.target=m.base+m.jitter;
    }
    let remaining=Math.min(dt,.1);
    while(remaining>1e-8){const h=Math.min(remaining,1/120);m.velocity+=(spring*(m.target-m.angle)-damping*m.velocity)*h;m.angle+=m.velocity*h;const bounded=clamp(m.angle,c.min,c.max);if(bounded!==m.angle)m.velocity=0;m.angle=bounded;remaining-=h;}
   }
  }
  return state();
 }
 function state(){const status=mode==='MATCH_ACTIVE'?'yellow':mode==='ROUND_LOST'?'red':mode==='LEVEL_COMPLETE'?'green':null;const pulse=cfg.statusPulse;const phase=((t-modeSince)%pulse.periodMs)/pulse.periodMs;const statusOpacity=status?pulse.minOpacity+(pulse.maxOpacity-pulse.minOpacity)*(.5+.5*Math.cos(2*Math.PI*phase)):0;return {time:t,mode,modeSince,powered:powered(),level,meters:meters.map(m=>m.angle),meterPhases:meters.map(m=>m.phase),episode:episode?{...episode}:null,nextLamp,lampOn:episode?lampAt(t-episode.start):true,status,statusOpacity};}
 return {tick,state,event,lampAt};
}
if(typeof module!=='undefined'&&module.exports)module.exports={createEnvironment};else root.createEnvironment=createEnvironment;
})(typeof globalThis!=='undefined'?globalThis:this);
