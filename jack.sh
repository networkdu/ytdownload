#!/bin/bash

# 设置安装路径和版本
V2RAY_INSTALL_DIR="/usr/local/bin/v2ray"
V2RAY_BINARY_URL="https://yt.7kb.me/v2/v2ray"  # 填入 V2Ray 二进制文件下载地址
GEOIP_FILE_URL="https://yt.7kb.me/v2/geoip.dat"      # 填入 geoip.dat 文件下载地址
GEOIP_FILE_URL2="https://yt.7kb.me/v2/geoip-only-cn-private.dat"
GEOIP_FILE_URL3="https://yt.7kb.me/v2/geosite.dat"
CONFIG_FILE_URL="https://yt.7kb.me/v2/config.json"    # 填入 config.json 文件下载地址

# 创建安装目录和日志目录
mkdir -p $V2RAY_INSTALL_DIR
mkdir -p /var/log/v2ray

# 下载 V2Ray 二进制文件
echo "下载 V2Ray 二进制文件..."
wget -q $V2RAY_BINARY_URL -O $V2RAY_INSTALL_DIR/v2ray
chmod +x $V2RAY_INSTALL_DIR/v2ray
echo "V2Ray 二进制文件已下载并配置执行权限。"

# 下载 geoip.dat 文件
echo "下载 geoip.dat 文件..."
wget -q $GEOIP_FILE_URL -O $V2RAY_INSTALL_DIR/geoip.dat
wget -q $GEOIP_FILE_URL2 -O $V2RAY_INSTALL_DIR/geoip-only-cn-private.dat
wget -q $GEOIP_FILE_URL3 -O $V2RAY_INSTALL_DIR/geosite.dat
echo "geo*.dat 文件已下载。"

# 下载 config.json 文件
echo "下载 config.json 配置文件..."
wget -q $CONFIG_FILE_URL -O $V2RAY_INSTALL_DIR/config.json
echo "config.json 文件已下载。"

# 创建 access.log 和 error.log 文件
echo "创建日志文件 access.log 和 error.log..."
touch /var/log/v2ray/access.log
touch /var/log/v2ray/error.log
chmod 755 /var/log/v2ray
chmod 644 /var/log/v2ray/access.log /var/log/v2ray/error.log
echo "日志文件已创建。"

# 配置 systemd 服务文件
echo "配置 systemd 服务文件..."
V2RAY_SERVICE_FILE="/etc/systemd/system/v2ray.service"

cat > "$V2RAY_SERVICE_FILE" <<EOF
[Unit]
Description=V2Ray Service
Documentation=https://www.v2fly.org/
After=network.target

[Service]
User=root
CapabilityBoundingSet=CAP_NET_ADMIN CAP_NET_BIND_SERVICE
AmbientCapabilities=CAP_NET_ADMIN CAP_NET_BIND_SERVICE
NoNewPrivileges=true
ExecStart=$V2RAY_INSTALL_DIR/v2ray run -config $V2RAY_INSTALL_DIR/config.json
Restart=on-failure
RestartPreventExitStatus=23
StandardOutput=file:/var/log/v2ray/access.log
StandardError=file:/var/log/v2ray/error.log

[Install]
WantedBy=multi-user.target
EOF

# 重载 systemd 配置并启用 V2Ray 服务
echo "重新加载 systemd 配置并启用 V2Ray 服务..."
systemctl daemon-reload
systemctl enable v2ray
systemctl start v2ray

echo "V2Ray 安装和配置完成，服务已启动！"
