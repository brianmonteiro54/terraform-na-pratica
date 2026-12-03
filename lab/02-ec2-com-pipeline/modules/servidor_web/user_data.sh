#!/bin/bash
# Roda uma vez, no primeiro boot da instância.
# O ${titulo} é interpolado pelo templatefile() no main.tf, não pelo bash.
set -euxo pipefail

dnf install -y nginx

cat > /usr/share/nginx/html/index.html <<HTML
<!doctype html>
<html lang="pt-BR">
<head><meta charset="utf-8"><title>${titulo}</title>
<style>
  body{background:#0A0A0F;color:#fff;font-family:system-ui,sans-serif;
       display:grid;place-items:center;height:100vh;margin:0}
  .c{text-align:center}
  h1{font-size:44px;margin:0 0 10px}
  .r{width:180px;height:8px;background:#ED145B;margin:18px auto}
  p{color:#8E97AD;font-size:18px}
  b{color:#00D9D1}
</style></head>
<body><div class="c">
  <h1>${titulo}</h1>
  <div class="r"></div>
  <p>Esta máquina foi criada por <b>Terraform</b>.</p>
  <p>Ninguém clicou em nada no console.</p>
</div></body>
</html>
HTML

systemctl enable --now nginx
