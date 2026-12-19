// Each publication has independent abstract and BibTeX disclosures.
for (const paper of document.querySelectorAll('.paper')) {
 const buttons=paper.querySelectorAll('.links button[aria-controls]');
 function show(active) {
   for (const button of buttons) {
     const open=button===active;
     button.setAttribute('aria-expanded',String(open));
     document.getElementById(button.getAttribute('aria-controls')).hidden=!open;
   }
 }
 for (const button of buttons) {
   button.addEventListener('click',()=>{
     button.focus({preventScroll:true});
     show(button.getAttribute('aria-expanded')==='true' ? null : button);
   });
 }
 paper.addEventListener('keydown',e=>{
   if(e.key!=='Escape') return;
   const active=paper.querySelector('.links button[aria-expanded="true"]');
   if(active) {show(null);active.focus();}
 });
}

for (const button of document.querySelectorAll('.show-bib')) {
 const panel=document.getElementById(button.getAttribute('aria-controls'));
 const copy=panel.querySelector('button');
 const code=panel.querySelector('code');
 const download=panel.querySelector('a');
 // Local file previews cannot always download from another file:// URL.
 if(location.protocol==='file:') {
   download.download=download.getAttribute('href').split('/').pop();
   download.href=URL.createObjectURL(new Blob([code.textContent],{type:'application/x-bibtex;charset=utf-8'}));
 }
 let timer;
 copy.addEventListener('click',async()=>{
   let done=false;
   try {
     await navigator.clipboard.writeText(code.textContent);
     done=true;
   } catch {
     const selection=window.getSelection();
     const range=document.createRange();
     range.selectNodeContents(code);
     selection.removeAllRanges();
     selection.addRange(range);
     try {done=document.execCommand('copy');} catch {}
     if (done) selection.removeAllRanges();
   }
   copy.textContent=done?'Copied':'Select & copy';
   clearTimeout(timer);
   timer=setTimeout(()=>{copy.textContent='Copy'},2200);
 });
}
