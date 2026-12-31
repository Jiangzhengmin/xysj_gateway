# 信优物联 · 工业物联网边缘网关

一台网关，把**采集、点位、报警、历史、组态、视频、视觉与流程编排**做在同一台机器上：接上设备就能采，采到就能看，看完能报上去。

- 46 种驱动（42 种 PLC 协议 + 4 种物联协议）
- 点位 11 种数据类型、12 个字节序标签、34 列 CSV 批量导入
- 组态 2D + 3D 同画布，媒体网关就地转流，AI 推理与视觉检测本地跑
- Windows / Linux 双版本，单进程组件化，组件可热插拔

---

## 文档

| 内容 | 在线地址 | 仓库内 |
|---|---|---|
| 用户手册（对应网关内 8092） | [help/index.html](https://jiangzhengmin.github.io/xysj_gateway/help/index.html) | `docs/help/index.html` |
| 开发文档（组件、总线、驱动二开） | [help/developer.html](https://jiangzhengmin.github.io/xysj_gateway/help/developer.html) | `docs/help/developer.html` |
| 宣传资料（模块一页纸 9 页 + 合集） | [docs/promo](https://jiangzhengmin.github.io/xysj_gateway/promo/) | `docs/promo/*.pdf` |
| 演示包下载 | [Releases](../../releases) | 不入库，见 `demo/README.md` |

## 目录结构

```
docs/
  index.html            文档导航页（GitHub Pages 入口）
  help/                 用户手册 + 开发文档（静态页，含截图）
  promo/                模块一页纸 PDF（总览 + 8 个模块 + 合集）
demo/
  README.md             演示包说明：启动、端口、首次配置
scripts/
  package-demo.ps1      从部署目录打包 Windows 演示包
  package-demo.sh       从部署目录打包 Linux 演示包
```

## 快速了解产品

- 六个入口：管理终端 `8090`、组态大屏 `8091`、帮助文档 `8092`、流程编排 `1880`、媒体服务 `7001–7009`、事件总线 `5560/5562`
- 管理终端菜单：网关信息 / 网络配置 / 平台配置 / 驱动配置 / 采集点位 / 数据统计 / 报警记录 / 组件管理 / 媒体网关 / 视觉检测 / AI 推理 / 图像采集
- 授权：30 天试用 50 点 1 节点，到期转只读

> 对外口径：「46 种驱动」指支持该协议驱动，未完成真机读写与断线重连证据前不表述为「已适配某型号」；性能数字引自帮助文档口径与单机实测样例，非承诺值。

## 版权与使用

© 信优物联（XYSJ）。文档与宣传资料可原样引用并注明出处；软件、演示包及其中模型与配置仅授权用于评估和演示，商业使用需另行授权。
