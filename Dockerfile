FROM alpine:latest

# 安裝 tor 與 nginx
RUN apk add --no-cache tor nginx

# 設定 Tor 開啟本地 8118 埠作為 HTTP 隧道，並指定暫存目錄
RUN echo "HTTPTunnelPort 127.0.0.1:8118" > /etc/tor/torrc && \
    echo "DataDirectory /tmp/tor" >> /etc/tor/torrc

# 複製 Nginx 設定檔到容器內
COPY nginx.conf /etc/nginx/nginx.conf

# 建立啟動腳本：先在背景啟動 Tor，等待 3 秒確保隧道就緒後，在前台啟動 Nginx
RUN printf '#!/bin/sh\ntor -f /etc/tor/torrc &\nsleep 3\nnginx -g "daemon off;"\n' > /start.sh && \
    chmod +x /start.sh

# 開放 7860 埠供外部轉發存取
EXPOSE 7860

CMD ["/start.sh"]
