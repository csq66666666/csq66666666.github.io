import json,os,time
from http.server import BaseHTTPRequestHandler,HTTPServer
F='/var/www/danmaku.json'; last={}
def load():
    try: return json.load(open(F))
    except: return ['彗星来了！','只要记住你的名字','黄昏好美']
class H(BaseHTTPRequestHandler):
    def log_message(self,*a): pass
    def do_GET(self):
        b=json.dumps(load()[-100:],ensure_ascii=False).encode()
        self.send_response(200);self.send_header('Content-Type','application/json');self.send_header('Content-Length',str(len(b)));self.end_headers();self.wfile.write(b)
    def do_POST(self):
        ip=self.client_address[0]; now=time.time()
        if now-last.get(ip,0)<3: self.send_response(429);self.end_headers();return
        last[ip]=now
        try:
            d=json.loads(self.rfile.read(int(self.headers.get('Content-Length',0))))
            t=str(d.get('text','')).strip()[:60]
        except: t=''
        if t:
            data=load();data.append(t);data=data[-200:]
            json.dump(data,open(F,'w'),ensure_ascii=False)
        self.send_response(200);self.end_headers();self.wfile.write(b'ok')
HTTPServer(('127.0.0.1',8766),H).serve_forever()
