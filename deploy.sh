#!/bin/bash
curl -sL --retry 5 -m 600 -o /usr/local/bin/danmaku.py https://raw.githubusercontent.com/csq66666666/csq66666666.github.io/main/danmaku.py
cat > /etc/systemd/system/danmaku.service <<'EOF'
[Unit]
Description=danmaku
After=network.target
[Service]
ExecStart=/usr/bin/python3 /usr/local/bin/danmaku.py
Restart=always
[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl enable --now danmaku
grep -q api/danmaku /etc/nginx/sites-enabled/site || sed -i 's|location /__deploy/|location /api/danmaku { proxy_pass http://127.0.0.1:8766/; } location /__deploy/|' /etc/nginx/sites-enabled/site
nginx -t && systemctl reload nginx
rm -f /tmp/blog-dist.tgz
curl -sL --retry 5 -m 1200 -o /tmp/blog-dist.tgz https://raw.githubusercontent.com/csq66666666/csq66666666.github.io/main/blog-dist.tgz
mkdir -p /tmp/blognew2
tar xzf /tmp/blog-dist.tgz -C /tmp/blognew2
cp -r /var/www/site/video /tmp/blognew2/ 2>/dev/null
cp -r /tmp/blognew2/. /var/www/site/
chmod -R a+rX /var/www/site
echo done > /tmp/blog-deploy-done2
