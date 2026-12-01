# PayChat
高仿微信

新增扫一扫支付完整流程

部分代码来自其他开发者

<img src="./Screenshot/1.PNG" width = "375" height = "667" alt="screenshot1" align=center />

<img src="./Screenshot/2.PNG" width = "375" height = "667" alt="screenshot1" align=center />

<img src="./Screenshot/3.PNG" width = "375" height = "667" alt="screenshot1" align=center />

## 已实现的功能
1. 消息界面
	* 消息列表（新会话加入，DB）
	* 消息侧滑删除
	* 好友搜索（支持模糊查询）
	* 更多菜单（可动态定制items）
2. 通讯录界面 
	* 好友列表（分组算法、DB）
	* 好友搜索
	* 好友资料（UI抽象模板），资料设置UI（使用设置类UI模板）
	* 新的朋友（读取手机联系人信息）
	* 群聊（UI，DB）
	* 标签（UI，逻辑）
3. 发现界面（使用菜单类UI模板）
	* 好友圈（整体架构，部分UI）
	* 扫一扫（UI，二维码扫描，条形码扫描）
	* 摇一摇UI
	* 漂流瓶UI
	* 购物、游戏（封装WebView）
4. 我界面（使用菜单类UI模板）
	* 个人信息（使用设置类UI模板）
	* 表情（UI、网络请求、下载、管理）
	* 设置（抽象设置类UI通用模板）
		* 字体大小
		* 聊天背景
		* 我的表情
		* 清空聊天记录
5. 聊天界面
	* 聊天输入框
	* 消息展示视图
		* 文字消息
		* 图片消息
		* 表情消息
		* 语音消息
	* 聊天键盘
		* 表情键盘（动态增删表情包）
		* 更多键盘
	* 聊天记录存储（DB）
	
## 计划中的功能
1. 聊天界面：视频消息
2. 聊天界面：地理位置消息
3. 好友圈：CoreText实现好友点赞、回复功能
4. 聊天模块抽离
		
## 项目主要使用的第三方库
* [Masonry](https://github.com/SnapKit/Masonry)：自动布局框架，简洁高效
* [FMDB](https://github.com/ccgus/fmdb)：sqlite数据库管理框架
* [AFNetworking](https://github.com/AFNetworking/AFNetworking)：网络请求
* [SDWebImage](https://github.com/rs/SDWebImage)：网络图片下载、缓存
* [MJExtension](https://github.com/CoderMJLee/MJExtension)：JSON - Model互转框架，高效低耦合
* [MJRefresh](https://github.com/CoderMJLee/MJRefresh)：下拉刷新，上拉加载更多，继承简单
* [CocoaLumberjack](https://github.com/CocoaLumberjack/CocoaLumberjack)：日志分级、本地化
* [MWPhotoBrowser](https://github.com/mwaterfall/MWPhotoBrowser)：图片选择器
* [SVProgressHUD](https://github.com/SVProgressHUD/SVProgressHUD)：进度提示框

## 打包成巨魔（TrollStore）可安装的 IPA

工程已适配为**未签名归档**，产物可直接交给 TrollStore 安装，安装后永久有效、不会掉签。

### 方式一：Mac 本地打包

需要 macOS + Xcode + CocoaPods：

```bash
cd PayWechat-master
bash scripts/build-trollstore-ipa.sh
```

产物：`build/trollstore/PayChat-TrollStore.ipa`。

可选环境变量：`BUNDLE_ID`、`IPA_NAME`、`MIN_IOS`、`CONFIGURATION`，例如：

```bash
BUNDLE_ID=com.my.paychat MIN_IOS=14.0 bash scripts/build-trollstore-ipa.sh
```

### 方式二：没有 Mac，用 GitHub Actions 云编译

把项目传到 GitHub → 进入 Actions → 手动运行 `Build TrollStore IPA`（或推送代码自动触发）→ 结束后下载 Artifact 中的 `PayChat-TrollStore.ipa`。

### 安装到手机

1. 设备需先装好 TrollStore。支持的系统版本以 [TrollStore 官方说明](https://github.com/opa334/TrollStore)为准（原版为 iOS 14.0 beta 2 – 16.6.1、16.7 RC、17.0；部分第三方分支支持更新系统）。
2. 通过 AirDrop / 文件 App 把 IPA 传到手机，或浏览器打开 `apple-magnifier://install?url=<IPA直链>`。
3. 在 TrollStore 中打开该 IPA，点 Install。

### 已做的适配

* Bundle ID 由 `com.test.a2` 改为 `com.paychat.trollstore`，避免与原作者证书或其他应用冲突。
* 移除写死的开发者证书和 Team ID，归档时不签名（TrollStore 安装时会重签）。
* 最低系统版本提升到 iOS 14.0，符合 TrollStore 的最低要求。
* 提供归档 + Payload 打包脚本，不依赖 Xcode Organizer 导出。

### 提示

* 这是 2017 年的教学演示项目，支付流程是本地模拟界面，不涉及真实交易，请勿冒充官方微信使用。
* 项目使用的第三方库版本较老，若在新版 Xcode 上编译报错，可先在 Mac 上执行 `pod update` 后再打包，或把报错信息发我调整。
