import os
import json
from datetime import datetime
from http.server import ThreadingHTTPServer, SimpleHTTPRequestHandler

PORT = 8001
BASE_DIR = os.path.dirname(os.path.abspath(__file__))
DB_PATH = os.path.join(BASE_DIR, "database_lpu.json")

if not os.path.exists(DB_PATH):
    with open(DB_PATH, "w", encoding="utf-8") as f:
        f.write("[]")

class LPUHandler(SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=BASE_DIR, **kwargs)

    def end_headers(self):
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Methods", "GET, POST, OPTIONS")
        self.send_header("Access-Control-Allow-Headers", "Content-Type")
        self.send_header("Cache-Control", "no-store, no-cache, must-revalidate")
        super().end_headers()

    def do_OPTIONS(self):
        self.send_response(200)
        self.end_headers()

    def do_GET(self):
        if self.path == "/api/data":
            try:
                with open(DB_PATH, "r", encoding="utf-8") as f:
                    content = f.read().strip() or "[]"
            except Exception:
                content = "[]"
            data = content.encode("utf-8")
            self.send_response(200)
            self.send_header("Content-Type", "application/json; charset=utf-8")
            self.send_header("Content-Length", str(len(data)))
            self.end_headers()
            self.wfile.write(data)
        else:
            super().do_GET()

    def do_POST(self):
        length = int(self.headers.get("Content-Length", 0))
        body = self.rfile.read(length).decode("utf-8")

        if self.path == "/api/save":
            with open(DB_PATH, "w", encoding="utf-8") as f:
                f.write(body)
            res = b'{"status":"ok"}'
            self.send_response(200)
            self.send_header("Content-Type", "application/json; charset=utf-8")
            self.send_header("Content-Length", str(len(res)))
            self.end_headers()
            self.wfile.write(res)

        elif self.path == "/api/export":
            stamp = datetime.now().strftime("%Y%m%d_%H%M%S")
            filename = f"Export_Kontrol_Invoice_LPU_{stamp}.csv"
            export_path = os.path.join(BASE_DIR, filename)
            with open(export_path, "w", encoding="utf-8-sig") as f:
                f.write(body)
            print(f"[EXPORT] File tersimpan: {filename}")
            res = json.dumps({"status": "ok", "file": filename}).encode("utf-8")
            self.send_response(200)
            self.send_header("Content-Type", "application/json; charset=utf-8")
            self.send_header("Content-Length", str(len(res)))
            self.end_headers()
            self.wfile.write(res)
        else:
            self.send_response(404)
            self.end_headers()

if __name__ == "__main__":
    print("========================================================")
    print("  SERVER WEB KONTROL INVOICE PT LINDU PUTRA UTAMA AKTIF")
    print(f"  Akses Lokal : http://localhost:{PORT}")
    print(f"  Folder      : {BASE_DIR}")
    print("========================================================")
    server = ThreadingHTTPServer(("0.0.0.0", PORT), LPUHandler)
    server.serve_forever()
