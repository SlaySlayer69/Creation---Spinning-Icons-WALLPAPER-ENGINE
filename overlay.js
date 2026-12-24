// Clock, date and "now playing" overlay
(function(){
const O={clockshow:true,clockpos:"center",musicshow:true,musicpos:"center",textfont:"wElegant",demo:false};
const style=document.createElement("style");
style.textContent=`
#ov{position:fixed;inset:0;z-index:9;pointer-events:none;color:#eee;font-size:1vh;text-shadow:0 0 2em rgba(0,0,0,.9)}
#ov [hidden]{display:none!important}
#ovc,#ovm{position:absolute;display:flex;flex-direction:column}
#ovc{top:6em}#ovm{bottom:7em;max-width:60vw}
#ov .left{left:8em;align-items:flex-start;text-align:left}
#ov .center{left:50%;transform:translateX(-50%);align-items:center;text-align:center}
#ov .right{right:8em;align-items:flex-end;text-align:right}
#ovt{font-weight:300;font-size:12em;line-height:1;letter-spacing:.04em;white-space:nowrap}
#ovd{font-family:wModern;font-weight:300;font-size:1.7em;letter-spacing:.45em;text-transform:uppercase;opacity:.65;margin-top:.9em;white-space:nowrap}
#ov.wMono #ovt{font-size:10em}
#ovrow{display:flex;align-items:center;gap:2.4em}
#ovm.right #ovrow{flex-direction:row-reverse}
#ovm.center #ovrow{flex-direction:column;gap:1.6em}
#ovm.center #ovcv,#ovm.center #ovline{display:none}
#ovm.center #ovw{order:-1;width:37em}
#ovcv{position:static;width:8em;height:8em;border-radius:50%;object-fit:cover;border:1px solid #777}
#ovs{font-weight:500;font-size:3.3em;max-width:16em;overflow:hidden;white-space:nowrap;text-overflow:ellipsis}
#ova{font-family:wModern;font-weight:300;font-size:1.35em;letter-spacing:.32em;text-transform:uppercase;opacity:.55;margin-top:.5em;max-width:36em;overflow:hidden;white-space:nowrap;text-overflow:ellipsis}
#ovline{height:1px;background:#fff5;margin-top:1.1em;width:29em}
#ovline i{display:block;height:1px;background:#fff;width:0}
#ovw{position:static;width:13em;height:4em}
#ovm.paused{opacity:.5}`;
document.head.appendChild(style);
const root=document.createElement("div"); root.id="ov";
root.innerHTML='<div id="ovc"><div id="ovt"></div><div id="ovd"></div></div><div id="ovm" hidden><div id="ovrow"><img id="ovcv" hidden><div><div id="ovs"></div><div id="ova"></div><div id="ovline"><i></i></div></div><canvas id="ovw"></canvas></div></div>';
document.body.appendChild(root);
const $=id=>document.getElementById(id);
const media={title:"",artist:"",cover:"",state:null,pos:0,dur:0,enabled:true};
let audio=new Array(128).fill(0);

function clock(){
  const d=new Date();
  $("ovt").textContent=d.toLocaleTimeString("en-GB",{hour:"2-digit",minute:"2-digit"});
  $("ovd").textContent=d.toLocaleDateString("en-GB",{weekday:"long"})+" \u00b7 "+d.toLocaleDateString("en-GB",{day:"numeric",month:"long"});
}
function wave(){
  const c=$("ovw"),w=c.clientWidth,h=c.clientHeight;
  if(!w) return;
  const r=devicePixelRatio||1; c.width=w*r; c.height=h*r;
  const g=c.getContext("2d"); g.scale(r,r); g.fillStyle="rgba(238,238,238,.8)";
  const n=O.musicpos==="center"?56:20, live=media.state!==2;
  for(let i=0;i<n;i++){
    // symmetric: low notes in the middle
    const k=Math.floor(Math.abs(i-(n-1)/2)/(n/2)*40), v=live?Math.min(1,(audio[k]+audio[64+k])/2):0;
    let s=v; if(O.demo&&!media.title) s=Math.sin(Math.PI*(i+1)/(n+1))*(0.3+0.6*Math.abs(Math.sin(i*2.1+Date.now()/300)));
    const bh=Math.max(2,s*h);
    g.fillRect(i*(w-2)/(n-1),(h-bh)/2,2,bh);
  }
}
function render(){
  root.className=O.textfont;
  root.style.fontFamily=O.textfont+",sans-serif";
  $("ovc").hidden=!O.clockshow; $("ovc").className=O.clockpos;
  const sample=O.demo&&!media.title;
  const playing=media.enabled&&!!media.title&&media.state!==0;
  const m=$("ovm");
  m.hidden=!O.musicshow||!(playing||sample);
  m.className=O.musicpos+(playing&&media.state===2?" paused":"");
  $("ovs").textContent=sample?"Midnight Drive":media.title;
  $("ova").textContent=sample?"Sample Artist":media.artist;
  const cv=$("ovcv"); cv.hidden=sample||!media.cover; if(!cv.hidden&&cv.getAttribute("src")!==media.cover) cv.src=media.cover;
  const frac=sample?0.42:(media.dur>0?Math.min(1,media.pos/media.dur):0);
  $("ovline").hidden=!frac; $("ovline").firstChild.style.width=frac*100+"%";
  wave();
}

const reg=(name,fn)=>window[name]&&window[name](e=>{fn(e);render();});
reg("wallpaperRegisterMediaStatusListener",e=>{media.enabled=e.enabled;});
reg("wallpaperRegisterMediaPropertiesListener",e=>{media.title=e.title||"";media.artist=e.artist||e.albumArtist||"";media.pos=0;media.dur=0;});
reg("wallpaperRegisterMediaThumbnailListener",e=>{media.cover=e.thumbnail||"";});
reg("wallpaperRegisterMediaPlaybackListener",e=>{media.state=e.state;});
reg("wallpaperRegisterMediaTimelineListener",e=>{media.pos=e.position;media.dur=e.duration;});
window.wallpaperRegisterAudioListener&&window.wallpaperRegisterAudioListener(a=>{audio=a;if(!$("ovm").hidden)wave();});

const listener=window.wallpaperPropertyListener, apply=listener.applyUserProperties;
listener.applyUserProperties=function(p){ apply.call(this,p); for(const k in p) if(k in O) O[k]=p[k].value; render(); };

window.__ov={O,media,render};
document.fonts&&document.fonts.ready.then(render);
clock(); render();
setInterval(()=>{clock();render();},1000);
})();
