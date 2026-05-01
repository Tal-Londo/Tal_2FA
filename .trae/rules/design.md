# 设计手表 UI 完整指南

以下是手表 UI 设计的核心知识体系。

---

## 一、核心设计原则：圆形屏幕专用组件体系

手表 UI 与手机 UI 最大的区别在于**圆形屏幕**。HarmonyOS 提供了一套 `Arc*` 系列弧形组件，专门为圆形屏幕设计，替代手机端的矩形组件：

| 手机组件 | 手表圆形屏幕替代组件 | 用途 |
|---------|-------------------|------|
| `Swiper` | **`ArcSwiper`** | 弧形轮播页面切换 |
| `List / ListItem` | **`ArcList / ArcListItem`** | 弧形滚动列表 |
| `Button` | **`ArcButton`** | 弧形按钮（上弧/下弧） |
| `ScrollBar` | **`ArcScrollBar`** | 弧形滚动条 |
| `AlphabetIndexer` | **`ArcAlphabetIndexer`** | 弧形索引条 |
| — | **`ArcDotIndicator`** | 弧形导航点指示器 |

---

## 二、项目配置：声明穿戴设备类型

在 [module.json5](file:///d:/SUPER%20PROJECT/文档与示例/sample_in_harmonyos/products/wearable/src/main/module.json5) 中，必须将 `deviceTypes` 设为 `wearable`：

```json
{
  "module": {
    "name": "wearable",
    "type": "entry",
    "deviceTypes": [
      "wearable"
    ]
  }
}
```

---

## 三、页面结构设计：ArcSwiper + ArcList 经典模式

项目中的穿戴设备示例 [MainPage.ets](file:///d:/SUPER%20PROJECT/文档与示例/sample_in_harmonyos/products/wearable/src/main/ets/pages/MainPage.ets) 展示了手表 UI 的经典页面结构：

```typescript
import { ArcSwiper, ArcSwiperAttribute, ArcSwiperController } from '@kit.ArkUI';

@Component
struct MainPage {
  private wearableSwiperController: ArcSwiperController = new ArcSwiperController();
  private currentIndex: number = 0;

  build() {
    NavDestination() {
      ArcSwiper(this.wearableSwiperController) {
        HomePageComponent()          // 第1页：首页（表盘/欢迎页）
          .onClick(() => {
            this.wearableSwiperController.showNext();
          })
        SampleListView()             // 第2页：功能列表
      }
      .indicator(false)              // 隐藏导航点
      .onDigitalCrown((event: CrownEvent) => {  // 响应表冠旋转
        event.stopPropagation();
      })
      .onChange((index: number) => {
        this.currentIndex = index;
      })
    }
    .onBackPressed(() => {           // 返回键处理
      if (this.currentIndex === 0) {
        // 首页按返回 → 退到后台
        ProcessUtil.moveAbilityToBackground(context);
      } else {
        this.wearableSwiperController.showPrevious();
      }
      return true;
    })
  }
}
```

**设计要点：**
- 使用 `ArcSwiper` 作为顶层容器，实现页面间的左右/上下滑动切换
- 首页通常为表盘或欢迎界面，点击后滑入功能列表
- 表冠旋转事件 `onDigitalCrown` 用于翻页
- 返回键逻辑：首页退后台，子页回上一页

---

## 四、ArcList：圆形屏幕滚动列表

[SampleListView.ets](file:///d:/SUPER%20PROJECT/文档与示例/sample_in_harmonyos/products/wearable/src/main/ets/view/SampleListView.ets) 展示了弧形列表的标准用法：

```typescript
import { ArcList, ArcListAttribute, ArcListItem, LengthMetrics, ComponentContent } from '@kit.ArkUI';

@Component
export struct SampleListView {
  context: UIContext = this.getUIContext();
  sampleListHeader: ComponentContent<[]> = new ComponentContent(
    this.context, wrapBuilder(SampleListHeader)
  );

  build() {
    ArcList({ header: this.sampleListHeader }) {
      ForEach(this.sampleListState.wearableSampleList, (item: WearableSampleData) => {
        ArcListItem() {
          Row() {
            Button({ type: ButtonType.Circle }) { /* 圆形图标按钮 */ }
            Column() {
              Text(item.title)
              Text(item.desc)
            }
            SymbolGlyph($r('sys.symbol.chevron_forward'))  // 箭头
          }
          .width('88%')
          .borderRadius($r('app.float.item_border_radius'))
        }
      }, (item: WearableSampleData) => item.id.toString())
    }
    .space(LengthMetrics.vp(6))     // 列表项间距
    .focusable(true)                 // 支持获焦（表冠交互前提）
    .focusOnTouch(true)
    .defaultFocus(true)              // 默认焦点
  }
}
```

**关键特性：**

### 1. 自动缩放效果
ArcListItem 默认在接近圆形屏幕上下边缘时**自动缩小**，适配圆形显示区域。可通过 `.autoScale(false)` 关闭：

```typescript
ArcListItem() { /* ... */ }
  .autoScale(false)
```

### 2. 弧形滚动条
```typescript
private arcListScroller: Scroller = new Scroller();

ArcList({ scroller: this.arcListScroller }) { /* ... */ }
  .scrollBar(BarState.Auto)
  .scrollBarWidth(LengthMetrics.px(10))
  .scrollBarColor(ColorMetrics.resourceColor(Color.White))

// 外置弧形滚动条
ArcScrollBar({ scroller: this.arcListScroller })
```

### 3. 弧形索引条联动
```typescript
ArcAlphabetIndexer({ arrayValue: alphabets, selected: this.indexerIndex })
  .onSelect((index: number) => {
    this.indexerIndex = index;
    this.arcListScroller.scrollToIndex(index - 1);
  })
```

### 4. 侧滑删除
```typescript
ArcListItem() { /* ... */ }
  .swipeAction({
    end: {
      builder: () => { this.itemEnd(item); },
    }
  })
```

### 5. 长列表懒加载
```typescript
ArcList() { /* ... */ }
  .cachedCount(3)  // 缓存3个列表项，减少白块
```

---

## 五、ArcButton：弧形按钮

ArcButton 分为**上弧形**和**下弧形**两种，贴合圆形屏幕边缘：

```typescript
import { ArcButton, ArcButtonOptions, ArcButtonStyleMode, ArcButtonPosition } from '@kit.ArkUI';

// 下弧形按钮（底部弧线）
ArcButton({
  options: new ArcButtonOptions({
    label: 'OK',
    position: ArcButtonPosition.BOTTOM_EDGE,
    styleMode: ArcButtonStyleMode.EMPHASIZED_LIGHT,
    onClick: () => { /* 点击处理 */ }
  })
})

// 上弧形按钮（顶部弧线）
ArcButton({
  options: new ArcButtonOptions({
    label: 'Cancel',
    position: ArcButtonPosition.TOP_EDGE,
    styleMode: ArcButtonStyleMode.NORMAL,
  })
})

// 自定义样式
ArcButton({
  options: new ArcButtonOptions({
    label: 'Reset',
    styleMode: ArcButtonStyleMode.CUSTOM,
    backgroundColor: ColorMetrics.resourceColor('#707070'),
    fontColor: ColorMetrics.resourceColor('#FFFFFF'),
    shadowEnabled: true,
    shadowColor: ColorMetrics.resourceColor('#ffec1022'),
  })
})
```

**样式模式：**
- `EMPHASIZED_LIGHT` — 强调样式（浅色）
- `NORMAL` — 普通样式
- `CUSTOM` — 自定义样式（需手动设置 backgroundColor/fontColor）

---

## 六、表冠事件处理

表冠是手表最核心的交互方式，[arkts-common-events-crown-event.md](file:///d:/SUPER%20PROJECT/文档与示例/markdown_documents/arkts-common-events-crown-event.md) 详细说明了其用法：

```typescript
Text(this.message)
  .focusable(true)          // 必须获焦才能接收表冠事件
  .focusOnTouch(true)
  .defaultFocus(true)
  .onDigitalCrown((event: CrownEvent) => {
    event.stopPropagation();
    // event.action       — 表冠动作 (BEGIN/UPDATE/END)
    // event.degree       — 旋转角度
    // event.angularVelocity — 旋转角速度
    // event.timestamp    — 时间戳
  })
```

**默认支持表冠的组件：** Slider、DatePicker、TextPicker、TimePicker、Scroll、List、Grid、WaterFlow、**ArcList**、Refresh、Swiper

**灵敏度调节：**
```typescript
ArcList({ /* ... */ })
  .digitalCrownSensitivity(CrownSensitivity.MEDIUM)
```

---

## 七、ArcSwiper 导航点样式

```typescript
import { ArcSwiper, ArcDotIndicator, ArcDirection } from '@kit.ArkUI';

ArcSwiper() { /* ... */ }
  .indicator(
    new ArcDotIndicator()
      .arcDirection(ArcDirection.SIX_CLOCK_DIRECTION)  // 6点钟方向
      .itemColor(Color.Red)                             // 未选中颜色
      .selectedItemColor(Color.Blue)                    // 选中颜色
  )
  .vertical(true)  // 垂直轮播
```

**导航点方向：**
- `ArcDirection.THREE_CLOCK_DIRECTION` — 3点钟（右侧）
- `ArcDirection.SIX_CLOCK_DIRECTION` — 6点钟（底部）
- `ArcDirection.NINE_CLOCK_DIRECTION` — 9点钟（左侧）
- `ArcDirection.TWELVE_CLOCK_DIRECTION` — 12点钟（顶部）

---

## 八、圆形屏幕裁剪与几何绘制

对于自定义表盘等场景，可使用几何图形和裁剪：

```typescript
// 绘制圆形
Circle({ width: 200, height: 200 })

// 将组件裁剪为圆形
Column() { /* 表盘内容 */ }
  .clipShape(new CircleShape())
```

---

## 九、完整架构总结

```
手表应用架构
├── module.json5          → deviceTypes: ["wearable"]
├── WearableAbility.ets   → 入口 Ability
├── pages/
│   ├── SplashPage.ets    → 启动页
│   └── MainPage.ets      → 主页 (ArcSwiper 容器)
│       ├── HomePageComponent   → 首页/表盘
│       └── SampleListView      → 功能列表 (ArcList)
├── component/            → 可复用组件
├── model/                → 数据模型
├── viewmodel/            → 视图模型 (MVVM)
└── service/              → 数据服务
```

**交互方式优先级：**
1. **表冠旋转** — 最核心的交互，用于列表滚动和页面切换
2. **触摸滑动** — 辅助交互
3. **点击** — 确认/进入操作

**设计注意事项：**
- 所有列表项宽度建议设为 `88%` 左右，避免内容触及圆形屏幕边缘
- 利用 `ArcListItem` 的 `autoScale` 自动缩放，让列表项在圆形边缘自然缩小
- 表冠事件依赖焦点机制，务必设置 `focusable(true)` + `defaultFocus(true)`
- 长列表使用 `LazyForEach` + `cachedCount` 避免白块和性能问题