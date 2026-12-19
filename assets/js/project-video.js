// Keep normal links available without scripts. Local file previews open YouTube
// directly because file: pages cannot supply a website referrer to its player.
const player=document.getElementById('video-player');
if(player && typeof player.showModal==='function') {
 const media=document.getElementById('media');
 const external=player.querySelector('a');
 const caption=document.getElementById('video-caption');
 function stopVideo(){
   const video=media.querySelector('video');
   if(video) video.pause();
   media.replaceChildren();
 }
 for(const link of document.querySelectorAll('.play')) {
   const youtube=link.dataset.youtube;
   if(youtube && !/^https?:$/.test(location.protocol)) continue;
   link.setAttribute('aria-haspopup','dialog');
   link.addEventListener('click',event=>{
     if(event.ctrlKey||event.metaKey||event.altKey||event.shiftKey||event.button!==0) return;
     event.preventDefault();
     stopVideo();
     caption.textContent=link.dataset.caption;
     external.href=link.href;
     external.textContent=youtube?'Open on YouTube ↗':'Open video ↗';
     if(youtube){
       const embed=document.createElement('iframe');
       embed.title=caption.textContent;
       embed.allow='autoplay; encrypted-media; picture-in-picture; fullscreen';
       embed.referrerPolicy='strict-origin-when-cross-origin';
       embed.src='https://www.youtube-nocookie.com/embed/'+youtube+'?autoplay=1&playsinline=1';
       media.append(embed);
     } else {
       const video=document.createElement('video');
       video.setAttribute('aria-label',caption.textContent);
       video.controls=true;
       video.playsInline=true;
       video.src=link.href;
       media.append(video);
     }
     player.showModal();
     const video=media.querySelector('video');
     if(video) video.play().catch(()=>{ /* The native controls remain available. */ });
   });
 }
 player.querySelector('button').addEventListener('click',()=>player.close());
 player.addEventListener('click',e=>{if(e.target===player)player.close()});
 player.addEventListener('close',stopVideo);
}
