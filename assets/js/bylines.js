// Use the full byline whenever it fits. Keep names in publication order.
for (const row of document.querySelectorAll('.authors')) {
 const byline=row.querySelector('.byline');
 const names=Array.from(byline.querySelectorAll('.name'));
 const toggle=row.querySelector('.more');
 const label=toggle.querySelector('.label');
 const join=toggle.querySelector('.join');
 let expanded=false;
 function layout() {
   row.classList.add('measuring');
   for(const name of names) name.hidden=false;
   const fits=byline.getBoundingClientRect().width<=row.getBoundingClientRect().width;
   toggle.hidden=fits;
   if(fits) expanded=false;
   toggle.setAttribute('aria-expanded',String(expanded));
   if(expanded) {
     join.hidden=true;
     label.textContent='Show fewer';
     toggle.setAttribute('aria-label','Show fewer authors');
   } else if(!fits) {
     join.hidden=false;
     // Reserve room for the count before deciding where to fold.
     for(let n=1;n<names.length;n++) {
       names[names.length-n].hidden=true;
       label.textContent=n+(n===1 ? ' more author' : ' more authors');
       if(toggle.getBoundingClientRect().right<=row.getBoundingClientRect().right) break;
     }
     toggle.setAttribute('aria-label','Show '+label.textContent);
   }
   row.classList.remove('measuring');
 }
 toggle.addEventListener('click',()=>{
   // In WebKit a pointer click need not focus the button. Keep Escape on this row.
   toggle.focus({preventScroll:true});
   expanded=!expanded;
   layout();
 });
 toggle.addEventListener('keydown',e=>{
   if(e.key==='Escape' && expanded) {
     e.stopPropagation();
     expanded=false;
     layout();
   }
 });
 // Mutating a row inside ResizeObserver can trigger a new delivery in WebKit.
 // Coalesce font and width changes, then measure in the next frame.
 let frame=null;
 function scheduleLayout(){
   if(frame!==null) return;
   frame=requestAnimationFrame(()=>{
     frame=null;
     layout();
   });
 }
 if('ResizeObserver' in window) {
   let width;
   new ResizeObserver(([entry])=>{
     if(width!==entry.contentRect.width) {
       width=entry.contentRect.width;
       scheduleLayout();
     }
   }).observe(row);
 } else window.addEventListener('resize',scheduleLayout);
 if(document.fonts) document.fonts.ready.then(scheduleLayout);
 layout();
}
