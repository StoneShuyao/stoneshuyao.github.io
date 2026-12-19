const menu=document.querySelector('#menu');
menu.addEventListener('click',()=>menu.setAttribute('aria-expanded',String(menu.getAttribute('aria-expanded')!=='true')));
document.querySelector('#tabs').addEventListener('click',()=>menu.setAttribute('aria-expanded','false'));
document.addEventListener('keydown',e=>{if(e.key==='Escape'){menu.setAttribute('aria-expanded','false');}});
for(const a of document.querySelectorAll('a[href^="https://"]')){a.target='_blank';a.rel='noopener noreferrer'}

// File viewers do not resolve directory indexes automatically.
if (location.protocol === 'file:') {
  for (const link of document.querySelectorAll('a[href]')) {
    if (link.protocol === 'file:' && link.pathname.endsWith('/')) link.pathname += 'index.html';
  }
}
