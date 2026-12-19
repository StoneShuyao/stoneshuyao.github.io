"""Serve only the generated site on the loopback interface."""
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path


class PreviewServer(ThreadingHTTPServer):
    # Allow a cold browser to request all the images, scripts and fonts at once.
    request_queue_size = 64


if __name__ == "__main__":
    output = Path(__file__).resolve().parents[1] / "_site"
    handler = partial(SimpleHTTPRequestHandler, directory=str(output))
    with PreviewServer(("127.0.0.1", 4000), handler) as server:
        print("Preview at http://127.0.0.1:4000/  (Ctrl+C to stop)", flush=True)
        try:
            server.serve_forever()
        except KeyboardInterrupt:
            pass
