(() => {
  const box = document.querySelector('#visitors .visitor-map');
  const fallback = box.querySelector('a');
  const frame = box.querySelector('template').content.querySelector('iframe');

  // Install the listener before the sandbox can start loading the widget.
  function ready(event) {
    if (event.source !== frame.contentWindow || event.data !== 'visitor-globe-ready') return;
    clearTimeout(timeout);
    window.removeEventListener('message', ready);
    observer.disconnect();
    cancelAnimationFrame(animation);
    frame.removeAttribute('aria-hidden');
    frame.removeAttribute('tabindex');
    if (document.activeElement === fallback) frame.focus({ preventScroll: true });
    fallback.remove();
  }
  const timeout = setTimeout(() => {
    window.removeEventListener('message', ready);
    frame.remove();
  }, 30000);
  window.addEventListener('message', ready);
  box.append(frame);

  // The local globe has no tracking or markers. Prepare it only if it comes into view.
  const canvas = fallback.querySelector('canvas');
  const motion = matchMedia('(prefers-reduced-motion: reduce)');
  let draw, animation, last = 0, angle = 0;
  const observer = new IntersectionObserver(([entry]) => {
    cancelAnimationFrame(animation);
    if (!entry.isIntersecting || !fallback.isConnected) return;
    if (!draw) draw = project(canvas, texture);
    draw(angle);
    last = performance.now();
    if (!motion.matches) animation = requestAnimationFrame(rotate);
  });
  const texture = new Image();
  texture.onload = () => {
    if (fallback.isConnected) observer.observe(canvas);
  };
  texture.src = new URL('../img/land.png', document.currentScript.src);

  function rotate(now) {
    if (!fallback.isConnected || motion.matches) return;
    if (now - last >= 50) {
      angle = (angle + (now - last) / 32000) % 1;
      draw(angle);
      last = now;
    }
    animation = requestAnimationFrame(rotate);
  }

  // Precompute an orthographic projection centered at 25° N. For each new
  // frame only the longitude changes, wrapping around the texture seam.
  function project(canvas, texture) {
    const {width, height} = texture;
    const source = document.createElement('canvas');
    source.width = width;
    source.height = height;
    const src = source.getContext('2d');
    src.drawImage(texture, 0, 0);
    const pixels = new Uint32Array(src.getImageData(0, 0, width, height).data.buffer);
    const ctx = canvas.getContext('2d');
    const size = canvas.width;
    const image = ctx.createImageData(size, size);
    const output = new Uint32Array(image.data.buffer);
    const coords = new Int32Array(output.length).fill(-1);
    const tilt = 25 * Math.PI / 180;
    const cos = Math.cos(tilt), sin = Math.sin(tilt);
    for (let i = 0; i < coords.length; i++) {
      const x = 2 * ((i % size) + .5) / size - 1;
      const y = 1 - 2 * (Math.floor(i / size) + .5) / size;
      if (x*x + y*y >= 1) continue;
      const z = Math.sqrt(1 - x*x - y*y);
      const lat = Math.asin(y*cos + z*sin);
      const lon = Math.atan2(x, z*cos - y*sin);
      const row = Math.floor(height * (.5 - lat / Math.PI));
      coords[i] = row * width + Math.floor(width * (.5 + lon / (2 * Math.PI)));
    }
    canvas.classList.add('rendered');
    return turns => {
      const shift = Math.floor(width * (turns + .75));
      for (let i = 0; i < coords.length; i++) {
        const pos = coords[i];
        if (pos >= 0) output[i] = pixels[pos - pos % width + (pos % width + shift) % width];
      }
      ctx.putImageData(image, 0, 0);
    };
  }
})();
