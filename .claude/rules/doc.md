---
alwaysApply: false
description: 手表软件常用文档
---
## 搜索结果汇总：`d:\SUPER PROJECT` 中与手表UI设计/穿戴设备UI/圆形屏幕/圆形表盘相关的文件和内容

经过多维度搜索（关键词：watch、wearable、wear、circle/circular/round、dial/表盘/手表、ArcList/ArcSwiper/ArcButton等），在项目目录中找到了大量相关文件。以下按类别整理：

---

### 一、穿戴设备完整示例项目（Wearable Product）

这是项目中最重要的穿戴设备UI代码，位于 `d:\SUPER PROJECT\文档与示例\sample_in_harmonyos\products\wearable\` 目录下，是一个完整的 HarmonyOS 穿戴设备应用示例项目。

#### 核心页面与组件

1. **[MainPage.ets](file:///d:/SUPER%20PROJECT/文档与示例/sample_in_harmonyos/products/wearable/src/main/ets/pages/MainPage.ets)** -- 穿戴设备主页面，使用了 **ArcSwiper**（弧形轮播组件，圆形屏幕专用）和 **onDigitalCrown**（表冠事件），是圆形屏幕UI的核心实现：

```typescript
ArcSwiper(this.wearableSwiperController) {
  HomePageComponent()
    .onClick(() => {
      this.wearableSwiperController.showNext();
    })
  SampleListView()
}
.indicator(false)
.onDigitalCrown((event: CrownEvent) => {
  event.stopPropagation();
})
```

2. **[SampleListView.ets](file:///d:/SUPER%20PROJECT/文档与示例/sample_in_harmonyos/products/wearable/src/main/ets/view/SampleListView.ets)** -- 穿戴设备列表视图，使用了 **ArcList** 和 **ArcListItem**（弧形列表，圆形屏幕专用组件），包含圆形按钮 `ButtonType.Circle`：

```typescript
ArcList({ header: this.sampleListHeader }) {
  ForEach(this.sampleListState.wearableSampleList, (item: WearableSampleData) => {
    ArcListItem() {
      this.SampleListItem(item)
    }
  }, (item: WearableSampleData) => item.id.toString())
}
```

3. **[HomepageComponent.ets](file:///d:/SUPER%20PROJECT/文档与示例/sample_in_harmonyos/products/wearable/src/main/ets/component/HomepageComponent.ets)** -- 穿戴设备首页组件

4. **[SplashPage.ets](file:///d:/SUPER%20PROJECT/文档与示例/sample_in_harmonyos/products/wearable/src/main/ets/pages/SplashPage.ets)** -- 穿戴设备启动页

#### 数据模型与服务

5. **[WearableSampleData.ets](file:///d:/SUPER%20PROJECT/文档与示例/sample_in_harmonyos/products/wearable/src/main/ets/model/WearableSampleData.ets)** -- 穿戴设备示例数据模型
6. **[WearableSampleModel.ets](file:///d:/SUPER%20PROJECT/文档与示例/sample_in_harmonyos/products/wearable/src/main/ets/model/WearableSampleModel.ets)** -- 穿戴设备示例数据管理
7. **[WearableSampleService.ets](file:///d:/SUPER%20PROJECT/文档与示例/sample_in_harmonyos/products/wearable/src/main/ets/service/WearableSampleService.ets)** -- 穿戴设备数据服务
8. **[SampleListState.ets](file:///d:/SUPER%20PROJECT/文档与示例/sample_in_harmonyos/products/wearable/src/main/ets/viewmodel/SampleListState.ets)** -- 列表状态管理
9. **[SampleListViewModel.ets](file:///d:/SUPER%20PROJECT/文档与示例/sample_in_harmonyos/products/wearable/src/main/ets/viewmodel/SampleListViewModel.ets)** -- 列表视图模型

#### Ability 与配置

10. **[WearableAbility.ets](file:///d:/SUPER%20PROJECT/文档与示例/sample_in_harmonyos/products/wearable/src/main/ets/wearableability/WearableAbility.ets)** -- 穿戴设备 Ability 入口
11. **[module.json5](file:///d:/SUPER%20PROJECT/文档与示例/sample_in_harmonyos/products/wearable/src/main/module.json5)** -- 模块配置，`deviceTypes` 设为 `["wearable"]`

#### Mock 数据

12. **[wearable-sample-list.json](file:///d:/SUPER%20PROJECT/文档与示例/sample_in_harmonyos/common/src/main/resources/rawfile/mockdata/wearable-sample-list.json)** -- 穿戴设备示例列表的 Mock 数据，包含音乐播放、视频播放、远程控车三个样例

#### 资源文件

13. 穿戴设备相关图片资源：
    - `d:\SUPER PROJECT\文档与示例\sample_in_harmonyos\products\wearable\src\main\resources\base\media\ic_foreground_wearable.png`
    - `d:\SUPER PROJECT\文档与示例\sample_in_harmonyos\products\wearable\src\main\resources\base\media\ic_background_wearable.png`
    - `d:\SUPER PROJECT\文档与示例\sample_in_harmonyos\products\wearable\src\main\resources\base\media\wearable_sample_music.png`
    - `d:\SUPER PROJECT\文档与示例\sample_in_harmonyos\products\wearable\src\main\resources\base\media\wearable_sample_map.png`

---

### 二、圆形屏幕专用组件文档（Arc* 系列）

这些是专为圆形屏幕/手表设计的 UI 组件开发指南：

14. **[arkts-layout-development-arcswiper.md](file:///d:/SUPER%20PROJECT/文档与示例/markdown_documents/arkts-layout-development-arcswiper.md)** -- **弧形轮播 ArcSwiper（圆形屏幕推荐使用）**，涵盖导航点样式、页面切换、表冠翻页、自定义切换动画、侧滑返回等
15. **[arkts-layout-development-create-arclist.md](file:///d:/SUPER%20PROJECT/文档与示例/markdown_documents/arkts-layout-development-create-arclist.md)** -- **弧形列表 ArcList（圆形屏幕推荐使用）**，涵盖弧形列表创建、数据展示、自定义标题、间距设置、自动缩放、滚动条、弧形索引条联动、侧滑删除、懒加载、表冠响应等
16. **[arkts-advanced-components-arcbutton.md](file:///d:/SUPER%20PROJECT/文档与示例/markdown_documents/arkts-advanced-components-arcbutton.md)** -- **弧形按钮 ArcButton**，专为圆形屏幕设计，支持上弧形/下弧形按钮、自定义样式、事件绑定
17. **[arkts-common-events-crown-event.md](file:///d:/SUPER%20PROJECT/文档与示例/markdown_documents/arkts-common-events-crown-event.md)** -- **表冠输入事件**，介绍如何通过 `onDigitalCrown` 接口感知手表表冠旋转事件

---

### 三、Wear Engine Kit（穿戴服务）文档

完整的 Wear Engine 穿戴设备服务开发文档系列：

18. **[wearengine_introduction.md](file:///d:/SUPER%20PROJECT/文档与示例/markdown_documents/wearengine_introduction.md)** -- Wear Engine Kit 简介
19. **[wear-engine-kit-guide.md](file:///d:/SUPER%20PROJECT/文档与示例/markdown_documents/wear-engine-kit-guide.md)** -- Wear Engine Kit 总指南
20. **[wear-engine-app-development.md](file:///d:/SUPER%20PROJECT/文档与示例/markdown_documents/wear-engine-app-development.md)** -- 手机侧应用开发指南
21. **[wearengine_watchdev.md](file:///d:/SUPER%20PROJECT/文档与示例/markdown_documents/wearengine_watchdev.md)** -- 穿戴侧应用开发
22. **[wearengine_phonedev.md](file:///d:/SUPER%20PROJECT/文档与示例/markdown_documents/wearengine_phonedev.md)** -- 手机侧应用开发
23. **[wearengine_preparation.md](file:///d:/SUPER%20PROJECT/文档与示例/markdown_documents/wearengine_preparation.md)** -- 接入准备
24. **[wearengine_apply.md](file:///d:/SUPER%20PROJECT/文档与示例/markdown_documents/wearengine_apply.md)** -- 申请接入 Wear Engine 服务（含权限说明）
25. **[wearengine_verification.md](file:///d:/SUPER%20PROJECT/文档与示例/markdown_documents/wearengine_verification.md)** -- 调测验证
26. **[wearengine_service_status.md](file:///d:/SUPER%20PROJECT/文档与示例/markdown_documents/wearengine_service_status.md)** -- 服务状态管理
27. **[wearengine_personal_data.md](file:///d:/SUPER%20PROJECT/文档与示例/markdown_documents/wearengine_personal_data.md)** -- 个人数据处理说明
28. **[wearengine_faq.md](file:///d:/SUPER%20PROJECT/文档与示例/markdown_documents/wearengine_faq.md)** -- 常见问题
29. **[wearengine_faq-1.md](file:///d:/SUPER%20PROJECT/文档与示例/markdown_documents/wearengine_faq-1.md)** ~ **[wearengine_faq-9.md](file:///d:/SUPER%20PROJECT/文档与示例/markdown_documents/wearengine_faq-9.md)** -- 常见问题详细条目

#### 手表通信与设备查询

30. **[watch_p2p_communication.md](file:///d:/SUPER%20PROJECT/文档与示例/markdown_documents/watch_p2p_communication.md)** -- 穿戴侧应用间消息通信（P2P消息、文件传输、接收订阅）
31. **[watch_query_connected_devices.md](file:///d:/SUPER%20PROJECT/文档与示例/markdown_documents/watch_query_connected_devices.md)** -- 已连接对端设备查询
32. **[we-device-selection.md](file:///d:/SUPER%20PROJECT/文档与示例/markdown_documents/we-device-selection.md)** -- 目标设备选择（按设备类型如 WATCH、按能力集筛选）

---

### 四、运动健康穿戴设备文档

33. **[health-wearable-app-dev.md](file:///d:/SUPER%20PROJECT/文档与示例/markdown_documents/health-wearable-app-dev.md)** -- Wearable 应用开发总览
34. **[health-wearable-three-ring-read.md](file:///d:/SUPER%20PROJECT/文档与示例/markdown_documents/health-wearable-three-ring-read.md)** -- 实时三环数据读取（步数、活动热量、锻炼时长等，典型的手表表盘数据）
35. **[health-wearable-data-manage.md](file:///d:/SUPER%20PROJECT/文档与示例/markdown_documents/health-wearable-data-manage.md)** -- 管理运动健康数据
36. **[health-wearable-add-permissions.md](file:///d:/SUPER%20PROJECT/文档与示例/markdown_documents/health-wearable-add-permissions.md)** -- 穿戴设备权限管理
37. **[health-wearable-samplepoint-manage.md](file:///d:/SUPER%20PROJECT/文档与示例/markdown_documents/health-wearable-samplepoint-manage.md)** -- 采样数据管理
38. **[health-wearable-healthsequence-manage.md](file:///d:/SUPER%20PROJECT/文档与示例/markdown_documents/health-wearable-healthsequence-manage.md)** -- 健康记录管理
39. **[health-wearable-exercisesequence-manage.md](file:///d:/SUPER%20PROJECT/文档与示例/markdown_documents/health-wearable-exercisesequence-manage.md)** -- 锻炼记录管理

---

### 五、圆形/弧形绘制与裁剪相关文档

40. **[arkts-geometric-shape-drawing.md](file:///d:/SUPER%20PROJECT/文档与示例/markdown_documents/arkts-geometric-shape-drawing.md)** -- 绘制几何图形（Circle圆形、Ellipse椭圆等，可用于表盘绘制）
41. **[arkts-clip-shape.md](file:///d:/SUPER%20PROJECT/文档与示例/markdown_documents/arkts-clip-shape.md)** -- 形状裁剪 clipShape（CircleShape 裁剪为圆形，适用于圆形屏幕适配）
42. **[arkts-list-grid-development-overview.md](file:///d:/SUPER%20PROJECT/文档与示例/markdown_documents/arkts-list-grid-development-overview.md)** -- 列表与网格概述，明确提到"在圆形屏幕推荐使用 ArcList"
43. **[map-circle.md](file:///d:/SUPER%20PROJECT/文档与示例/markdown_documents/map-circle.md)** -- 地图圆形绘制

---

### 六、UI 设计相关文档

44. **[ui-design-introduction.md](file:///d:/SUPER%20PROJECT/文档与示例/markdown_documents/ui-design-introduction.md)** -- UI Design Kit 简介，其中列表组件支持 Wearable 设备
45. **[i18n-ui-design.md](file:///d:/SUPER%20PROJECT/文档与示例/markdown_documents/i18n-ui-design.md)** -- 国际化 UI 设计

---

### 七、其他相关文件

46. **[arkts-watch.md](file:///d:/SUPER%20PROJECT/文档与示例/markdown_documents/arkts-watch.md)** -- 注意：此文件是关于 `@Watch` 装饰器（状态变量监听），与手表UI无关，仅文件名含"watch"
47. **[hmosworld_watch.png](file:///d:/SUPER%20PROJECT/文档与示例/sample_in_harmonyos/products/phone/src/main/resources/rawfile/image/sample/hdc/hmosworld_watch.png)** -- 手表相关图片资源
48. **[CircleProgress.ets](file:///d:/SUPER%20PROJECT/文档与示例/HarmonyOSComponentUXExamples/entry/src/main/ets/components/presentation/progress/components/CircleProgress.ets)** -- 圆形进度条组件（可用于表盘UI）

---

### 关键发现总结

1. **圆形屏幕专用组件体系**：项目中包含完整的 HarmonyOS 圆形屏幕 UI 组件文档，核心组件包括：
   - **ArcSwiper** -- 弧形轮播（圆形屏幕页面切换）
   - **ArcList / ArcListItem** -- 弧形列表（圆形屏幕滚动列表）
   - **ArcButton** -- 弧形按钮（适配圆形屏幕边缘的上下弧形按钮）
   - **ArcScrollBar** -- 弧形滚动条
   - **ArcDotIndicator** -- 弧形导航点
   - **ArcAlphabetIndexer** -- 弧形索引条
   - **onDigitalCrown** -- 表冠事件响应

2. **完整穿戴设备示例项目**：`sample_in_harmonyos/products/wearable/` 是一个可运行的穿戴设备应用项目，`deviceTypes` 配置为 `wearable`，使用了 ArcSwiper + ArcList 的圆形屏幕布局方案。

3. **Wear Engine 服务**：提供了手机与穿戴设备之间的完整通信能力（P2P消息、文件传输、设备查询、状态订阅等），以及穿戴设备传感器数据获取能力。

4. **运动健康三环数据**：典型的手表表盘数据（步数、活动热量、锻炼时长），可通过 Health Service Kit 读取。
        
         