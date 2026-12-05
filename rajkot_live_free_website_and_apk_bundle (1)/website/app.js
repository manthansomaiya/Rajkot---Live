const RSS = 'https://gujaratpost.in/rss/rajkot.xml';
const PROXY = 'https://api.rss2json.com/v1/api.json?rss_url=' + encodeURIComponent(RSS);
const newsEl = document.getElementById('news');
const statusEl = document.getElementById('status');
const refreshBtn = document.getElementById('refreshBtn');
const updatedEl = document.getElementById('updated');
document.getElementById('year').textContent = new Date().getFullYear();
function clean(s=''){const d=document.createElement('div');d.innerHTML=s;return (d.textContent||d.innerText||'').trim();}
function escapeHtml(s=''){return s.replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));}
function dateText(s){const d=new Date(s);return isNaN(d)?'તાજેતરનો અપડેટ':d.toLocaleDateString('gu-IN',{day:'numeric',month:'short',year:'numeric'});}
function render(items){
  newsEl.innerHTML='';
  if(!items.length){statusEl.textContent='હાલમાં સમાચાર ઉપલબ્ધ નથી. થોડા સમય પછી ફરી પ્રયાસ કરો.';return;}
  statusEl.textContent='';
  for(const item of items){
    const title=clean(item.title||'સમાચાર');
    const desc=clean(item.description||item.content||'');
    const link=(item.link||'').startsWith('http')?item.link:'https://gujaratpost.in/';
    const card=document.createElement('article');card.className='story';
    card.innerHTML=`<span class="pill">રાજકોટ</span><h3>${escapeHtml(title)}</h3><p>${escapeHtml(desc.slice(0,220))}${desc.length>220?'…':''}</p><div class="story-foot"><span>${escapeHtml(dateText(item.pubDate))}</span><a href="${escapeHtml(link)}" target="_blank" rel="noopener">વધુ વાંચો ↗</a></div>`;
    newsEl.appendChild(card);
  }
}
async function loadNews(){
  refreshBtn.disabled=true;statusEl.textContent='સમાચાર લોડ થઈ રહ્યા છે…';
  try{
    const r=await fetch(PROXY,{cache:'no-store'});
    if(!r.ok)throw new Error('Feed service unavailable');
    const data=await r.json();
    if(data.status!=='ok'||!Array.isArray(data.items))throw new Error('Feed unavailable');
    render(data.items);
    updatedEl.textContent='અપડેટ: '+new Date().toLocaleTimeString('gu-IN',{hour:'2-digit',minute:'2-digit'});
  }catch(e){
    statusEl.textContent='સમાચાર લોડ થઈ શક્યા નથી. ઇન્ટરનેટ તપાસો અથવા મૂળ સ્ત્રોત ખોલો.';
    newsEl.innerHTML='<article class="story"><span class="pill">સમાચાર સ્ત્રોત</span><h3>Gujarat Post – Rajkot</h3><p>RSS feed અત્યારે ઉપલબ્ધ નથી. મૂળ સમાચાર વેબસાઇટ પરથી તાજા અપડેટ્સ વાંચો.</p><div class="story-foot"><span>બાહ્ય સ્ત્રોત</span><a href="https://gujaratpost.in/" target="_blank" rel="noopener">વેબસાઇટ ખોલો ↗</a></div></article>';
  }finally{refreshBtn.disabled=false;}
}
refreshBtn.addEventListener('click',loadNews);
loadNews();
let deferredPrompt;
const installBtn=document.getElementById('installBtn');
window.addEventListener('beforeinstallprompt',e=>{e.preventDefault();deferredPrompt=e;installBtn.hidden=false;});
installBtn.addEventListener('click',async()=>{if(!deferredPrompt)return;deferredPrompt.prompt();await deferredPrompt.userChoice;deferredPrompt=null;installBtn.hidden=true;});
if('serviceWorker' in navigator)window.addEventListener('load',()=>navigator.serviceWorker.register('./sw.js').catch(()=>{}));
