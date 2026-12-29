#!/bin/bash
# 统一站点服务器 (端口80) 管理脚本
# 同时提供: AI资讯静态站 + 早餐点单(/breakfast)
DIR="/root/.openclaw/workspace/breakfast-order"
PID_FILE="$DIR/site-server.pid"
LOG="$DIR/site-server.log"

running() { [ -f "$PID_FILE" ] && kill -0 "$(cat "$PID_FILE")" 2>/dev/null; }

case "$1" in
  start)
    if running; then echo "已在运行 (PID $(cat "$PID_FILE"))"; exit 0; fi
    cd "$DIR"
    setsid /usr/bin/python3 "$DIR/site-server.py" >> "$LOG" 2>&1 < /dev/null &
    echo $! > "$PID_FILE"
    sleep 2
    if running; then echo "已启动 PID $(cat "$PID_FILE")，端口 80";
    else echo "启动失败"; tail -8 "$LOG"; exit 1; fi
    ;;
  stop)
    [ -f "$PID_FILE" ] && kill "$(cat "$PID_FILE")" 2>/dev/null
    # PID 文件可能过期：兜底按脚本名清理
    pkill -f "python3 $DIR/site-server.py" 2>/dev/null
    for i in 1 2 3 4 5; do
      pgrep -f "python3 $DIR/site-server.py" >/dev/null 2>&1 || break
      sleep 1
    done
    pkill -9 -f "python3 $DIR/site-server.py" 2>/dev/null
    rm -f "$PID_FILE"; echo "已停止";;
  restart)
    bash "$DIR/manage-site.sh" stop; sleep 2; bash "$DIR/manage-site.sh" start;;
  status)
    if running; then echo "运行中 PID $(cat "$PID_FILE")  http://43.159.52.61/  http://43.159.52.61/breakfast/";
    else echo "未运行"; fi;;
  *) echo "用法: $0 {start|stop|restart|status}";;
esac
