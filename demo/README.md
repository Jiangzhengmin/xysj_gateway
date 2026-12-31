# 演示包说明（Windows / Linux）

演示包**不入库**（单文件超过 GitHub 100MB 限制），以 Release 资产形式发布：
<https://github.com/Jiangzhengmin/xysj_gateway/releases>

| 资产 | 内容 | 体积 |
|---|---|---|
| `xysj-gateway-demo-0.1.0-windows-x64.zip` | 网关本体 + 组件 + 演示点位/组态 + 示例模型 | 136 MB |
| `xysj-gateway-demo-0.1.0-linux-x64.tar.gz.part1` ~ `part3` | 网关本体（Linux 二进制）+ 依赖包，分三段上传 | 383 MB（3 × 128 MB） |

Windows 包不含 EMQX / InfluxDB / Node-RED，去官网装即可；Linux 包的 `deps/` 里已放好这三个的安装包。

**校验值（sha256）**

```
windows  142251111 bytes  fc2416bc5b07e50ab481bc8e449841b6c92587c7f0436fcdf6beff64ed8189da
linux    401066344 bytes  29bc321da26ee1e55c8077b47b0b0508805e77bdcdf7838445ca9f2214ae6262
```

**Linux 包需要先合并三段**

```bash
# Linux / macOS
cat xysj-gateway-demo-0.1.0-linux-x64.tar.gz.part1 \
    xysj-gateway-demo-0.1.0-linux-x64.tar.gz.part2 \
    xysj-gateway-demo-0.1.0-linux-x64.tar.gz.part3 \
    > xysj-gateway-demo-0.1.0-linux-x64.tar.gz
sha256sum xysj-gateway-demo-0.1.0-linux-x64.tar.gz   # 应等于上面的 sha256
```

```bat
:: Windows（下载到同一目录）
copy /b xysj-gateway-demo-0.1.0-linux-x64.tar.gz.part1 ^
       + xysj-gateway-demo-0.1.0-linux-x64.tar.gz.part2 ^
       + xysj-gateway-demo-0.1.0-linux-x64.tar.gz.part3 ^
       xysj-gateway-demo-0.1.0-linux-x64.tar.gz
```

---

## 一、包里有什么

```
XYSJ_Task_Center.exe        主程序（Linux 为 ./XYSJ_Task_Center）
XYSJ_Task_Center.dll        容器：加载组件、跑事件总线
XYSJ_Worker.dll             组件基类
XYSJ_Task_Component_*.dll   15 个功能组件
XYSJ_Task_Driver_*.dll      46 种协议驱动
appsettings.json            配置：端口、组件启停、各组件专属配置节
gateway.db                  演示数据：驱动、点位、组态画面、报警规则（Windows 包内置）
license.json                试用授权（30 天 / 50 点 / 1 节点）
AI_Inference/               示例模型 yolov8n-seg.onnx（Windows 包内置）
Vision_Inspect/             视觉检测配方目录
media/                      mediamtx.exe 与默认配置（媒体网关内置）
x64/ x86/                   Tesseract OCR 运行库
deps/                       EMQX / InfluxDB / Node-RED 安装包（仅 Linux 包）
```

演示数据里预置了 Modbus TCP / Modbus RTU 两个示例驱动与若干点位，组态里有一张演示画面，可直接看效果；不接设备时点位是离线状态，属正常。Linux 包不带数据库，首次启动按 `appsettings.json` 自动建库，点位需自己加。

## 二、启动

**Windows**

```powershell
# 解压到不含中文与空格的路径，例如 D:\xysj-demo
cd D:\xysj-demo\gateway
.\XYSJ_Task_Center.exe
```

**Linux**

```bash
# 先合并三段（见上）再解包
tar -xzf xysj-gateway-demo-0.1.0-linux-x64.tar.gz
cd gateway
chmod +x XYSJ_Task_Center
./start.sh          # 前台；需要常驻则用 systemd，见下
```

systemd（可选）：

```ini
[Unit]
Description=XYSJ Gateway Demo
After=network.target

[Service]
WorkingDirectory=/opt/xysj/gateway
ExecStart=/opt/xysj/gateway/XYSJ_Task_Center
Restart=always

[Install]
WantedBy=multi-user.target
```

## 三、端口

| 端口 | 用途 |
|---|---|
| 8090 | 管理终端（左侧菜单：网关信息 … 图像采集） |
| 8091 | 组态大屏（2D + 3D） |
| 8092 | 帮助文档（与仓库 `docs/help/` 同源） |
| 1880 | 流程编排（Node-RED，需先起 Node-RED） |
| 7001 | 媒体网关 HLS |
| 7002 / 7003 / 7004 | WebRTC（WHEP）/ ICE UDP / ICE TCP |
| 7005 | 内部 RTSP |
| 7006 / 7007 | 内部 RTP / RTCP |
| 7008 / 7009 | 媒体网关 API / Prometheus metrics |
| 5560 / 5562 | 事件总线（ZeroMQ 发布 / 订阅） |
| 8086 | InfluxDB（外部依赖） |
| 1883 / 18083 | EMQX MQTT / 控制台（外部依赖） |

浏览器打开 <http://127.0.0.1:8090> 即为管理终端。

## 四、首次运行要改的三处

演示包里的配置已指向本机，但依赖服务需要你自己装好：

1. **InfluxDB**（历史与数据统计）
   「组件管理 → 历史数据持久化」或 `appsettings.json` 的 `XYSJ_Task_Component_History`：
   `ServerUrl` 默认 `http://127.0.0.1:8086/`，`Token` 留空 —— 填入你本地 InfluxDB 的 token，
   `Org`=`xysj`、`Database`=`xysj_gateway` 按你的实例改。没配也能启动，只是「数据统计」页无数据。
2. **MQTT Broker**（数据上报 / 平台对接）
   「平台配置」里填 EMQX 地址，默认 `tcp://127.0.0.1:1883`。
3. **AI 助手（灵犀）**
   `XYSJ_Task_Component_MonitorTerminal.Assistant.BaseUrl` 指向任意 OpenAI 兼容接口，
   `ApiKey` 在演示包里是空的，填上你自己的 key 才能用。

Node-RED 需要单独装（4.1.x），装完 `1880` 端口起来后，管理终端左侧「流程编排」菜单才能打开。

## 五、授权

`license.json` 是 30 天试用授权：50 点、1 个网关节点，到期后网关转只读（拒绝写入类请求），数据采集与查看不受影响。试用期从首次启动算起。

## 六、排错

| 现象 | 排查 |
|---|---|
| 8090 打不开 | 看 `logs/` 下最新日志；确认 8090 未被占用（`netstat -ano | findstr 8090`） |
| 媒体网关起不来 | 7001–7009 有端口被占；日志会写明具体端口 |
| 组态大屏空白 | 8091 未监听，或浏览器拦截 WebGL（3D 组件需要） |
| 历史页一直空 | InfluxDB 地址/Token/Org 不对，或 bucket 不存在 |
| 组件菜单缺项 | 该功能由对应组件提供，去「组件管理」把组件启用 |

## 七、口径

- 「46 种驱动」= 支持该协议驱动；未完成真机读写与断线重连验证前不表述为「已适配某型号」。
- 文档与演示包中的性能数字来自单机实测样例，非承诺值。

---

## 八、遇到问题找我

<img src="../docs/assets/contact-wechat.png" alt="微信二维码" width="180">

微信扫码，备注「网关」。附上系统版本、日志片段与复现步骤，定位会快很多。

---

打包脚本见 `scripts/`：`package-demo.ps1`（Windows）、`package-demo.sh`（Linux）。
