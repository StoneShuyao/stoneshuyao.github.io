const detail=document.getElementById('figure-full');
const figures=Array.from(document.querySelectorAll('.picture.expand'));
const zoom=detail.querySelector('.zoom');
let current=0;
function showFigure(i){
 current=(i+figures.length)%figures.length;
 const thumb=figures[current];
 detail.querySelector('#figure-caption').textContent=thumb.dataset.paper;
 detail.querySelector('#figure-note').textContent=thumb.dataset.description;
 detail.querySelector('#counter').textContent=(current+1)+' / '+figures.length;
 zoom.setAttribute('aria-pressed','false');
 const preview=thumb.querySelector('img');
 // Do not copy the thumbnail's srcset or deferred loading into the dialog.
 const full=new Image();
 full.alt=preview.alt;
 full.src=preview.src;
 zoom.replaceChildren(full);
 if(!detail.open)detail.showModal();
 zoom.scrollTo(0,0);
}
figures.forEach((thumb,i)=>{
 if(typeof detail.showModal==='function'){
   thumb.addEventListener('click',()=>showFigure(i));
 }else{
   thumb.removeAttribute('aria-haspopup');
   thumb.addEventListener('click',()=>window.open(thumb.querySelector('img').src,'_blank','noopener'));
 }
});
zoom.addEventListener('click',e=>{
 const rect=zoom.getBoundingClientRect();
 const x=e.detail?(e.clientX-rect.left)/rect.width:0.5;
 const y=e.detail?(e.clientY-rect.top)/rect.height:0.5;
 const flag=zoom.getAttribute('aria-pressed')!=='true';
 zoom.setAttribute('aria-pressed',String(flag));
 zoom.scrollTo(flag?x*zoom.scrollWidth-zoom.clientWidth/2:0,flag?y*zoom.scrollHeight-zoom.clientHeight/2:0);
});
detail.querySelector('#close').onclick=()=>detail.close();
detail.querySelector('#previous').onclick=()=>showFigure(current-1);
detail.querySelector('#next').onclick=()=>showFigure(current+1);
detail.addEventListener('keydown',e=>{
 if(e.key==='ArrowRight'||e.key==='ArrowLeft'){e.preventDefault();showFigure(current+(e.key==='ArrowRight'?1:-1));}
});
detail.addEventListener('click',e=>{if(e.target===detail)detail.close()});
