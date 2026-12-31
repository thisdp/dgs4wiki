--四语言 Markdown 文章：每条只有 id、title[4]、text[4]。目录使用 title，正文按 Markdown 渲染。
--页面编号是 id；正文里的 [文字](id) 会在手册内跳转。
WIKI = {
	{
		id = "start",
		title = {"快速上手","Getting started","بدء سريع","Быстрый старт"},
		text = {
			[[# 快速上手

在大世界输入 `/dgswiki` 打开或关闭手册。点左侧目录，或搜索函数名。

```lua
loadstring(exports.lfd_lib:getDgs())()
local title = dgsCreateLabel(32, 40, 260, 32,
    "Hello, DGS!", false)
dgsSetText(title, "Welcome to LFD")
```

LFD 客户端脚本先导入一次界面库。右上角显示手册实际使用的版本。

继续阅读：

- [富文本标签](rich)
- [切换与排查](switch)]],
			[[# Getting started

Type `/dgswiki` to toggle this guide. Browse the index or search for a function.

```lua
loadstring(exports.lfd_lib:getDgs())()
local title = dgsCreateLabel(32, 40, 260, 32,
    "Hello, DGS!", false)
dgsSetText(title, "Welcome to LFD")
```

Import the UI library once per LFD client resource. The header shows the active library.

Read more:

- [Rich text](rich)
- [Switch & diagnose](switch)]],
			[[# بدء سريع

اكتب الأمر `/dgswiki` في العالم لفتح الدليل أو إغلاقه. تصفّح الفهرس أو ابحث عن اسم دالة.

```lua
loadstring(exports.lfd_lib:getDgs())()
local title = dgsCreateLabel(32, 40, 260, 32,
    "Hello, DGS!", false)
dgsSetText(title, "Welcome to LFD")
```

استورد مكتبة الواجهة مرة واحدة في كل مورد عميل تابع لـ LFD. يعرض العنوان إصدار المكتبة المستخدم فعليًا.

اقرأ المزيد:

- [النص الغني](rich)
- [التبديل والتشخيص](switch)]],
			[[# Быстрый старт

Введите `/dgswiki` в игровом мире, чтобы открыть или закрыть руководство. Просматривайте оглавление или ищите функцию по имени.

```lua
loadstring(exports.lfd_lib:getDgs())()
local title = dgsCreateLabel(32, 40, 260, 32,
    "Hello, DGS!", false)
dgsSetText(title, "Welcome to LFD")
```

Импортируйте библиотеку интерфейса один раз в каждом клиентском ресурсе LFD. В заголовке показана фактически используемая библиотека.

Читайте также:

- [Форматированный текст](rich)
- [Переключение и диагностика](switch)]],
		},
	},
	{
		id = "switch",
		title = {"切换与排查","Switch & diagnose","التبديل والتشخيص","Переключение и диагностика"},
		text = {
			[[# 切换与排查

LFD 的界面默认使用 dgs4。下面的代码能看出当前用的是哪一版。

```lua
-- After importing the library in LFD:
local name = dgsImportHead and dgsImportHead.dgsName
if name then
    outputConsole("UI resource: " .. name)
end
```

遇到异常，在 F8 输入 `dgs3` 后重新连接。两版共存时不要只看调试层版本。

继续阅读：

- [快速上手](start)
- [显示与清理](lifecycle)]],
			[[# Switch & diagnose

LFD uses dgs4 by default. The code below shows which version is active.

```lua
-- After importing the library in LFD:
local name = dgsImportHead and dgsImportHead.dgsName
if name then
    outputConsole("UI resource: " .. name)
end
```

To revert, enter `dgs3` in F8, then reconnect. A debug overlay can belong to the other library.

Read more:

- [Getting started](start)
- [Visibility & cleanup](lifecycle)]],
			[[# التبديل والتشخيص

تستخدم واجهات LFD مكتبة dgs4 افتراضيًا. يوضّح الكود التالي الإصدار المستخدم حاليًا.

```lua
-- After importing the library in LFD:
local name = dgsImportHead and dgsImportHead.dgsName
if name then
    outputConsole("UI resource: " .. name)
end
```

للعودة عند حدوث مشكلة، اكتب `dgs3` في F8 ثم أعد الاتصال. عند وجود الإصدارين معًا لا تكتفِ بإصدار طبقة التصحيح المعروض.

اقرأ المزيد:

- [بدء سريع](start)
- [الإظهار والتنظيف](lifecycle)]],
			[[# Переключение и диагностика

Интерфейс LFD по умолчанию использует dgs4. Код ниже показывает, какая версия сейчас активна.

```lua
-- After importing the library in LFD:
local name = dgsImportHead and dgsImportHead.dgsName
if name then
    outputConsole("UI resource: " .. name)
end
```

Чтобы вернуться к старой версии, введите `dgs3` в F8 и переподключитесь. При сосуществовании двух версий не ориентируйтесь только на версию отладочного слоя.

Читайте также:

- [Быстрый старт](start)
- [Видимость и очистка](lifecycle)]],
		},
	},
	{
		id = "layout",
		title = {"坐标与布局","Layout","الإحداثيات والتخطيط","Координаты и компоновка"},
		text = {
			[[# 坐标与布局

坐标从父控件的左上角开始。`false` 使用像素，`true` 使用父控件宽高的比例。

```lua
local title = dgsCreateLabel(0, 0, 1, 1, "LFD", true)
dgsSetSize(title, 0.50, 0.08, true)
dgsSetPosition(title, 0.25, 0.10, true)
dgsSetProperty(title, "alignment", {"center", "center"})
```

没有父控件时以屏幕为准。示例中的标签占屏幕宽度的一半，水平居中。

继续阅读：

- [富文本标签](rich)
- [按钮与点击](buttons)]],
			[[# Layout

Positions start at the top left of the parent. Use `false` for pixels or `true` for fractions.

```lua
local title = dgsCreateLabel(0, 0, 1, 1, "LFD", true)
dgsSetSize(title, 0.50, 0.08, true)
dgsSetPosition(title, 0.25, 0.10, true)
dgsSetProperty(title, "alignment", {"center", "center"})
```

Without a parent, sizes refer to the screen. This label spans half its width and is centered.

Read more:

- [Rich text](rich)
- [Buttons & clicks](buttons)]],
			[[# الإحداثيات والتخطيط

تبدأ الإحداثيات من الزاوية العلوية اليسرى للعنصر الأب. استخدم `false` للبكسل و`true` للنسب من عرض العنصر الأب وارتفاعه.

```lua
local title = dgsCreateLabel(0, 0, 1, 1, "LFD", true)
dgsSetSize(title, 0.50, 0.08, true)
dgsSetPosition(title, 0.25, 0.10, true)
dgsSetProperty(title, "alignment", {"center", "center"})
```

عند عدم وجود عنصر أب تُحسب القياسات نسبة إلى الشاشة. التسمية في المثال تشغل نصف عرض الشاشة وتكون في المنتصف أفقيًا.

اقرأ المزيد:

- [النص الغني](rich)
- [الأزرار والنقر](buttons)]],
			[[# Координаты и компоновка

Координаты начинаются от верхнего левого угла родителя. `false` означает пиксели, `true` — доли ширины и высоты родителя.

```lua
local title = dgsCreateLabel(0, 0, 1, 1, "LFD", true)
dgsSetSize(title, 0.50, 0.08, true)
dgsSetPosition(title, 0.25, 0.10, true)
dgsSetProperty(title, "alignment", {"center", "center"})
```

Без родителя размеры считаются от экрана. Метка в примере занимает половину ширины экрана и выровнена по центру.

Читайте также:

- [Форматированный текст](rich)
- [Кнопки и нажатия](buttons)]],
		},
	},
	{
		id = "rich",
		title = {"富文本标签","Rich text","النص الغني","Форматированный текст"},
		text = {
			[[# 富文本标签

在 `DGS4` 中，把多个文字段组成列表传给 `dgsSetText`，每段可指定颜色和字体。

```lua
local label = dgsCreateLabel(30, 30, 300, 40, "", false)
dgsSetText(label, {
    {text = "DGS ", font = "default-bold"},
    {text = "4", color = tocolor(80, 220, 180)}
})
```

用 `text` 填写每段内容。旧版请改用普通字符串，不要直接传入分段表。

## 可点击的链接

富文本的一段文字可以带 `link = "目标"`。鼠标移到链接上会变成手形并显示下划线；点击会在该元素上触发 `onDgsTextLinkClick(target, mouseButton)`。按下和松开都在同一个链接上时触发一次。

```lua
local label = dgsCreateLabel(30, 30, 320, 40, "", false)
dgsSetText(label, {
    {text = "打开 "},
    {text = "手册", link = "manual:start"},
    {text = " 查看详情。"}
})
dgsSetProperty(label, "linkColor", "#73E2C9") -- CSS 里写 link-color
addEventHandler("onDgsTextLinkClick", label, function(target, mouseButton)
    outputChatBox(target .. " " .. mouseButton)
end, false)
```

链接换行后每一行都能点；在滚动面板里只有露出的部分能点；从右到左和混排文字按与绘制相同的排版计算位置。链接自带 `color` 时用它，否则用元素的 `linkColor`（样式表里写 `link-color`，见[样式表](css)），再否则用普通文字颜色。`:link` 不是样式表选择器；`mouseButton` 可以是 `"left"`、`"right"` 或 `"middle"`。

继续阅读：

- [坐标与布局](layout)
- [按钮与点击](buttons)]],
			[[# Rich text

In `DGS4`, pass a list of runs to `dgsSetText`. Each run can have its own font and color.

```lua
local label = dgsCreateLabel(30, 30, 300, 40, "", false)
dgsSetText(label, {
    {text = "DGS ", font = "default-bold"},
    {text = "4", color = tocolor(80, 220, 180)}
})
```

Set `text` on each run. For DGS3, pass a string instead of a table of runs.

## Clickable links

A rich-text segment can carry a target with `link`. Hovering a link shows the hand cursor and an underline; clicking it fires `onDgsTextLinkClick(target, mouseButton)` on the element. It fires once per click when the press and release are on the same link.

```lua
local label = dgsCreateLabel(30, 30, 320, 40, "", false)
dgsSetText(label, {
    {text = "Open "},
    {text = "the manual", link = "manual:start"},
    {text = " for details."}
})
dgsSetProperty(label, "linkColor", "#73E2C9") -- CSS: link-color
addEventHandler("onDgsTextLinkClick", label, function(target, mouseButton)
    outputChatBox(target .. " " .. mouseButton)
end, false)
```

Links wrapped onto several lines work on every line; in a scroll pane only the visible part can be clicked; right-to-left and mixed text use the same layout as drawing. A link keeps its own `color` if set, otherwise the element's `linkColor` (CSS `link-color`; see [Style sheets](css)), otherwise the normal text color. `:link` is not a style-sheet selector. `mouseButton` is `"left"`, `"right"` or `"middle"`.

Read more:

- [Layout](layout)
- [Buttons & clicks](buttons)]],
			[[# النص الغني

في `DGS4` مرِّر قائمة من مقاطع النص إلى `dgsSetText`، ويمكن لكل مقطع تحديد خطه ولونه.

```lua
local label = dgsCreateLabel(30, 30, 300, 40, "", false)
dgsSetText(label, {
    {text = "DGS ", font = "default-bold"},
    {text = "4", color = tocolor(80, 220, 180)}
})
```

حدِّد `text` في كل مقطع. في DGS3 مرِّر سلسلة نصية بدل جدول المقاطع.

## روابط قابلة للنقر

يمكن أن يحمل جزء من النص هدفًا عبر الحقل `link`. عند وضع المؤشر فوق الرابط يتحول المؤشر إلى يد ويظهر خط تحت الرابط؛ والنقر يُطلق `onDgsTextLinkClick(target, mouseButton)` على العنصر نفسه. يُطلق مرة واحدة لكل نقرة عندما يكون الضغط والإفلات على الرابط نفسه.

```lua
local label = dgsCreateLabel(30, 30, 320, 40, "", false)
dgsSetText(label, {
    {text = "افتح "},
    {text = "الدليل", link = "manual:start"},
    {text = " للتفاصيل."}
})
dgsSetProperty(label, "linkColor", "#73E2C9") -- في CSS: link-color
addEventHandler("onDgsTextLinkClick", label, function(target, mouseButton)
    outputChatBox(target .. " " .. mouseButton)
end, false)
```

الرابط الذي يلتف على عدة أسطر يعمل على كل سطر؛ وفي لوحة التمرير لا يُقبل النقر إلا على الجزء الظاهر؛ ويستخدم النص من اليمين إلى اليسار والنص المختلط نفس تخطيط الرسم. يحتفظ الرابط بلون `color` الخاص به إن وُجد، وإلا يستخدم `linkColor` للعنصر (في CSS: `link-color`، انظر [أوراق الأنماط](css))، ثم لون النص العادي. `:link` ليس محدِّدًا في أوراق الأنماط؛ و`mouseButton` هو `"left"` أو `"right"` أو `"middle"`.

اقرأ المزيد:

- [الإحداثيات والتخطيط](layout)
- [الأزرار والنقر](buttons)]],
			[[# Форматированный текст

В `DGS4` передайте в `dgsSetText` список фрагментов; у каждого фрагмента могут быть свой шрифт и цвет.

```lua
local label = dgsCreateLabel(30, 30, 300, 40, "", false)
dgsSetText(label, {
    {text = "DGS ", font = "default-bold"},
    {text = "4", color = tocolor(80, 220, 180)}
})
```

Задайте `text` для каждого фрагмента. В DGS3 передавайте строку вместо таблицы фрагментов.

## Ссылки в тексте

Фрагмент текста может задавать цель полем `link`. При наведении на ссылку курсор становится рукой и появляется подчёркивание; щелчок вызывает `onDgsTextLinkClick(target, mouseButton)` на элементе. Событие срабатывает один раз за щелчок, если нажатие и отпускание пришлись на одну ссылку.

```lua
local label = dgsCreateLabel(30, 30, 320, 40, "", false)
dgsSetText(label, {
    {text = "Открыть "},
    {text = "руководство", link = "manual:start"},
    {text = " для подробностей."}
})
dgsSetProperty(label, "linkColor", "#73E2C9") -- в CSS: link-color
addEventHandler("onDgsTextLinkClick", label, function(target, mouseButton)
    outputChatBox(target .. " " .. mouseButton)
end, false)
```

Ссылка, перенесённая на несколько строк, работает на каждой строке; в панели прокрутки щёлкается только видимая часть; для текста справа налево и смешанного текста используется та же раскладка, что и при отрисовке. Ссылка сохраняет свой `color`, если он задан; иначе используется `linkColor` элемента (CSS `link-color`, см. [Таблицы стилей](css)), затем обычный цвет текста. `:link` не является селектором таблицы стилей; `mouseButton` — `"left"`, `"right"` или `"middle"`.

Читайте также:

- [Координаты и компоновка](layout)
- [Кнопки и нажатия](buttons)]],
		},
	},
	{
		id = "buttons",
		title = {"按钮与点击","Buttons & clicks","الأزرار والنقر","Кнопки и нажатия"},
		text = {
			[[# 按钮与点击

把 `onDgsMouseClickUp` 绑定到按钮，在用户松开左键时处理点击。

```lua
local b = dgsCreateButton(24, 24, 150, 36, "Go", false)
addEventHandler("onDgsMouseClickUp", b, function(key)
    if source == b and key == "left" then
        dgsSetText(b, "Done")
    end
end)
```

检查 `source` 和按键名，避免子控件的事件或右键点击触发同一操作。

继续阅读：

- [输入与搜索](edit)
- [显示与清理](lifecycle)]],
			[[# Buttons & clicks

Bind `onDgsMouseClickUp` to a button to handle a click when the mouse is released.

```lua
local b = dgsCreateButton(24, 24, 150, 36, "Go", false)
addEventHandler("onDgsMouseClickUp", b, function(key)
    if source == b and key == "left" then
        dgsSetText(b, "Done")
    end
end)
```

Check `source` and the mouse button to ignore child events and right clicks.

Read more:

- [Text input](edit)
- [Visibility & cleanup](lifecycle)]],
			[[# الأزرار والنقر

اربط الحدث `onDgsMouseClickUp` بالزر لمعالجة النقر عند إفلات زر الفأرة الأيسر.

```lua
local b = dgsCreateButton(24, 24, 150, 36, "Go", false)
addEventHandler("onDgsMouseClickUp", b, function(key)
    if source == b and key == "left" then
        dgsSetText(b, "Done")
    end
end)
```

تحقّق من `source` واسم زر الفأرة لتجاهل أحداث العناصر الابنة والنقر بزر الفأرة الأيمن.

اقرأ المزيد:

- [الإدخال والبحث](edit)
- [الإظهار والتنظيف](lifecycle)]],
			[[# Кнопки и нажатия

Привяжите `onDgsMouseClickUp` к кнопке, чтобы обрабатывать нажатие при отпускании левой кнопки мыши.

```lua
local b = dgsCreateButton(24, 24, 150, 36, "Go", false)
addEventHandler("onDgsMouseClickUp", b, function(key)
    if source == b and key == "left" then
        dgsSetText(b, "Done")
    end
end)
```

Проверяйте `source` и кнопку мыши, чтобы не реагировать на события дочерних элементов и правые нажатия.

Читайте также:

- [Ввод и поиск](edit)
- [Видимость и очистка](lifecycle)]],
		},
	},
	{
		id = "edit",
		title = {"输入与搜索","Text input","الإدخال والبحث","Ввод и поиск"},
		text = {
			[[# 输入与搜索

用 `dgsCreateEdit` 接收单行输入，监听 `onDgsTextChange` 更新搜索结果。

```lua
local box = dgsCreateEdit(32, 80, 220, 32, "", false)
local row = dgsCreateLabel(32, 120, 220, 24, "Label", false)
addEventHandler("onDgsTextChange", box, function()
    local q = dgsGetText(box):lower()
    dgsSetVisible(row, ("label"):find(q, 1, true) ~= nil)
end)
```

读取 `dgsGetText`，用普通字符串匹配。搜索框为空时显示完整目录。

继续阅读：

- [按钮与点击](buttons)
- [坐标与布局](layout)]],
			[[# Text input

Create a field with `dgsCreateEdit` and update search results on `onDgsTextChange`.

```lua
local box = dgsCreateEdit(32, 80, 220, 32, "", false)
local row = dgsCreateLabel(32, 120, 220, 24, "Label", false)
addEventHandler("onDgsTextChange", box, function()
    local q = dgsGetText(box):lower()
    dgsSetVisible(row, ("label"):find(q, 1, true) ~= nil)
end)
```

Read `dgsGetText` and match literal text. An empty filter should restore every entry.

Read more:

- [Buttons & clicks](buttons)
- [Layout](layout)]],
			[[# الإدخال والبحث

أنشئ حقلًا بواسطة `dgsCreateEdit` وحدِّث نتائج البحث عند الحدث `onDgsTextChange`.

```lua
local box = dgsCreateEdit(32, 80, 220, 32, "", false)
local row = dgsCreateLabel(32, 120, 220, 24, "Label", false)
addEventHandler("onDgsTextChange", box, function()
    local q = dgsGetText(box):lower()
    dgsSetVisible(row, ("label"):find(q, 1, true) ~= nil)
end)
```

اقرأ `dgsGetText` وطابِق النص حرفيًا. عندما يكون حقل البحث فارغًا اعرض الفهرس كاملًا.

اقرأ المزيد:

- [الأزرار والنقر](buttons)
- [الإحداثيات والتخطيط](layout)]],
			[[# Ввод и поиск

Создайте поле с помощью `dgsCreateEdit` и обновляйте результаты поиска по событию `onDgsTextChange`.

```lua
local box = dgsCreateEdit(32, 80, 220, 32, "", false)
local row = dgsCreateLabel(32, 120, 220, 24, "Label", false)
addEventHandler("onDgsTextChange", box, function()
    local q = dgsGetText(box):lower()
    dgsSetVisible(row, ("label"):find(q, 1, true) ~= nil)
end)
```

Читайте `dgsGetText` и сравнивайте текст буквально. Пустой фильтр должен возвращать все записи.

Читайте также:

- [Кнопки и нажатия](buttons)
- [Координаты и компоновка](layout)]],
		},
	},
	{
		id = "progress",
		title = {"进度条","Progress bars","أشرطة التقدم","Индикаторы выполнения"},
		text = {
			[[# 进度条

进度值使用 `0` 到 `100` 的百分比。先算比例，再传给进度条。

```lua
local bar = dgsCreateProgressBar(32, 120, 280, 16, false)
local done, total = 3, 4
local value = total > 0 and done / total * 100 or 0
dgsProgressBarSetProgress(bar, math.min(100, value))
```

总数为零时单独处理。只在进度变化时调用更新函数，不必每帧重建控件。

继续阅读：

- [坐标与布局](layout)
- [显示与清理](lifecycle)]],
			[[# Progress bars

Progress uses a percentage between `0` and `100`. Convert the fraction before setting it.

```lua
local bar = dgsCreateProgressBar(32, 120, 280, 16, false)
local done, total = 3, 4
local value = total > 0 and done / total * 100 or 0
dgsProgressBarSetProgress(bar, math.min(100, value))
```

Guard against a zero total. Update the existing bar when progress changes, not every frame.

Read more:

- [Layout](layout)
- [Visibility & cleanup](lifecycle)]],
			[[# أشرطة التقدم

تستخدم قيمة التقدم نسبة مئوية بين `0` و`100`. احسب النسبة أولًا ثم مرِّرها إلى شريط التقدم.

```lua
local bar = dgsCreateProgressBar(32, 120, 280, 16, false)
local done, total = 3, 4
local value = total > 0 and done / total * 100 or 0
dgsProgressBarSetProgress(bar, math.min(100, value))
```

تعامل مع المجموع الصفري بشكل منفصل. حدِّث الشريط الموجود عند تغيّر التقدم فقط، لا في كل إطار.

اقرأ المزيد:

- [الإحداثيات والتخطيط](layout)
- [الإظهار والتنظيف](lifecycle)]],
			[[# Индикаторы выполнения

Прогресс задаётся в процентах от `0` до `100`. Сначала вычислите долю, затем передайте её индикатору.

```lua
local bar = dgsCreateProgressBar(32, 120, 280, 16, false)
local done, total = 3, 4
local value = total > 0 and done / total * 100 or 0
dgsProgressBarSetProgress(bar, math.min(100, value))
```

Отдельно обрабатывайте нулевое общее количество. Обновляйте существующий индикатор при изменении прогресса, а не каждый кадр.

Читайте также:

- [Координаты и компоновка](layout)
- [Видимость и очистка](lifecycle)]],
		},
	},
	{
		id = "lifecycle",
		title = {"显示与清理","Visibility & cleanup","الإظهار والتنظيف","Видимость и очистка"},
		text = {
			[[# 显示与清理

短暂关闭时用 `dgsSetVisible` 隐藏整个容器，重新打开就能保留输入内容。

```lua
local box = dgsCreateLabel(20, 20, 200, 32, "Note", false)
dgsSetVisible(box, false)
if isElement(box) then
    destroyElement(box)
end
```

不再使用时销毁根控件。库重启后先用 `isElement` 检查旧引用是否仍有效。

继续阅读：

- [切换与排查](switch)
- [快速上手](start)]],
			[[# Visibility & cleanup

Hide a container with `dgsSetVisible` to preserve its contents until the next visit.

```lua
local box = dgsCreateLabel(20, 20, 200, 32, "Note", false)
dgsSetVisible(box, false)
if isElement(box) then
    destroyElement(box)
end
```

Destroy the root widget when finished. After a restart, check old handles with `isElement`.

Read more:

- [Switch & diagnose](switch)
- [Getting started](start)]],
			[[# الإظهار والتنظيف

أخفِ الحاوية كلها بواسطة `dgsSetVisible` عند الإغلاق المؤقت، فتبقى محتويات الإدخال حتى الفتح التالي.

```lua
local box = dgsCreateLabel(20, 20, 200, 32, "Note", false)
dgsSetVisible(box, false)
if isElement(box) then
    destroyElement(box)
end
```

دَمِّر العنصر الجذر عند عدم الحاجة إليه. بعد إعادة تشغيل المكتبة تحقّق من صلاحية المراجع القديمة بواسطة `isElement`.

اقرأ المزيد:

- [التبديل والتشخيص](switch)
- [بدء سريع](start)]],
			[[# Видимость и очистка

Скрывайте весь контейнер с помощью `dgsSetVisible` при временном закрытии — введённые данные сохранятся до следующего открытия.

```lua
local box = dgsCreateLabel(20, 20, 200, 32, "Note", false)
dgsSetVisible(box, false)
if isElement(box) then
    destroyElement(box)
end
```

Уничтожайте корневой элемент, когда он больше не нужен. После перезапуска библиотеки проверяйте старые ссылки через `isElement`.

Читайте также:

- [Переключение и диагностика](switch)
- [Быстрый старт](start)]],
		},
	},
	{
		id = "create",
		title = {"创建控件","Creating controls","إنشاء عناصر التحكم","Создание элементов управления"},
		text = {
			[[# 创建控件

dgs4 的控件创建函数可以用一张表代替位置参数，例如 `dgsCreateButton({x = 20, y = 40, width = 160, height = 32, text = "OK"})`。表的键用函数页上的参数名，或别名（如 `width` 和 `w`）；两种写法等价，检查与返回值相同，但一次调用只能选一种。

```lua
local window = dgsCreateWindow(40, 40, 300, 160, "Menu", false)
local button = dgsCreateButton({
    x = 20, y = 40, width = 160, height = 32,
    text = "OK", parent = window
})
dgsCreateButton(20, 40, 160, 32, "OK", false, window)
```

支持表参数的是：`dgsCreate3DImage`、`dgsCreate3DInterface`、`dgsCreate3DLine`、`dgsCreate3DText`、`dgsCreateBrowser`、`dgsCreateButton`、`dgsCreateCheckBox`、`dgsCreateComboBox`、`dgsCreateDetectArea`、`dgsCreateEdit`、`dgsCreateEffectView`、`dgsCreateGridList`、`dgsCreateImage`、`dgsCreateLabel`、`dgsCreateLayout`、`dgsCreateLine`、`dgsCreateMemo`、`dgsCreateMenu`、`dgsCreateProgressBar`、`dgsCreateRadioButton`、`dgsCreateScalePane`、`dgsCreateScrollBar`、`dgsCreateScrollPane`、`dgsCreateSelector`、`dgsCreateSwitchButton`、`dgsCreateTab`、`dgsCreateTabPanel`、`dgsCreateWindow`。插件和工具的创建函数（如 `dgsCreateCircle`、`dgsCreateChart`、`dgsCreateCustomRenderer`）仍用位置参数。表里没写的参数可按该函数的参数顺序用数字下标补上；`dgs3` 不支持表参数。

继续阅读：

- [坐标与布局](layout)
- [颜色](color)]],
			[[# Creating controls

In dgs4, control creation functions can take one table instead of positional arguments, for example `dgsCreateButton({x = 20, y = 40, width = 160, height = 32, text = "OK"})`. Use the parameter names from the function page or aliases (such as `width` and `w`); both forms are equivalent, with the same checks and return value, but one call can use only one form.

```lua
local window = dgsCreateWindow(40, 40, 300, 160, "Menu", false)
local button = dgsCreateButton({
    x = 20, y = 40, width = 160, height = 32,
    text = "OK", parent = window
})
dgsCreateButton(20, 40, 160, 32, "OK", false, window)
```

These functions accept a table: `dgsCreate3DImage`, `dgsCreate3DInterface`, `dgsCreate3DLine`, `dgsCreate3DText`, `dgsCreateBrowser`, `dgsCreateButton`, `dgsCreateCheckBox`, `dgsCreateComboBox`, `dgsCreateDetectArea`, `dgsCreateEdit`, `dgsCreateEffectView`, `dgsCreateGridList`, `dgsCreateImage`, `dgsCreateLabel`, `dgsCreateLayout`, `dgsCreateLine`, `dgsCreateMemo`, `dgsCreateMenu`, `dgsCreateProgressBar`, `dgsCreateRadioButton`, `dgsCreateScalePane`, `dgsCreateScrollBar`, `dgsCreateScrollPane`, `dgsCreateSelector`, `dgsCreateSwitchButton`, `dgsCreateTab`, `dgsCreateTabPanel`, `dgsCreateWindow`. Plugin and tool creation functions (such as `dgsCreateCircle`, `dgsCreateChart` and `dgsCreateCustomRenderer`) still use positional arguments. Parameters not given by name in the table can be supplied by numeric index in the function's argument order; `dgs3` does not support the table form.

Read more:

- [Layout](layout)
- [Colors](color)]],
			[[# إنشاء عناصر التحكم

في dgs4 يمكن لدوال إنشاء عناصر التحكم أخذ جدول واحد بدل المعاملات الموضعية، مثل `dgsCreateButton({x = 20, y = 40, width = 160, height = 32, text = "OK"})`. استخدم أسماء المعاملات الظاهرة في صفحة الدالة أو الأسماء البديلة (مثل `width` و`w`)؛ الصيغتان متكافئتان ولديهما الفحص والقيمة المُرجعة نفساهما، لكن الاستدعاء الواحد يختار صيغة واحدة فقط.

```lua
local window = dgsCreateWindow(40, 40, 300, 160, "Menu", false)
local button = dgsCreateButton({
    x = 20, y = 40, width = 160, height = 32,
    text = "OK", parent = window
})
dgsCreateButton(20, 40, 160, 32, "OK", false, window)
```

الدوال التي تقبل وسيط الجدول هي: `dgsCreate3DImage` و`dgsCreate3DInterface` و`dgsCreate3DLine` و`dgsCreate3DText` و`dgsCreateBrowser` و`dgsCreateButton` و`dgsCreateCheckBox` و`dgsCreateComboBox` و`dgsCreateDetectArea` و`dgsCreateEdit` و`dgsCreateEffectView` و`dgsCreateGridList` و`dgsCreateImage` و`dgsCreateLabel` و`dgsCreateLayout` و`dgsCreateLine` و`dgsCreateMemo` و`dgsCreateMenu` و`dgsCreateProgressBar` و`dgsCreateRadioButton` و`dgsCreateScalePane` و`dgsCreateScrollBar` و`dgsCreateScrollPane` و`dgsCreateSelector` و`dgsCreateSwitchButton` و`dgsCreateTab` و`dgsCreateTabPanel` و`dgsCreateWindow`. دوال إنشاء الإضافات والأدوات (مثل `dgsCreateCircle` و`dgsCreateChart` و`dgsCreateCustomRenderer`) ما زالت تستخدم المعاملات الموضعية. يمكن تعويض ما لم يُكتب في الجدول بفهرس رقمي حسب ترتيب معاملات الدالة؛ ولا يدعم `dgs3` وسيط الجدول.

اقرأ المزيد:

- [الإحداثيات والتخطيط](layout)
- [الألوان](color)]],
			[[# Создание элементов управления

В dgs4 функции создания элементов управления могут принимать одну таблицу вместо позиционных аргументов, например `dgsCreateButton({x = 20, y = 40, width = 160, height = 32, text = "OK"})`. Используйте имена параметров со страницы функции или псевдонимы (например, `width` и `w`); обе формы равнозначны, имеют одинаковую проверку и возвращаемое значение, но в одном вызове можно выбрать только одну.

```lua
local window = dgsCreateWindow(40, 40, 300, 160, "Menu", false)
local button = dgsCreateButton({
    x = 20, y = 40, width = 160, height = 32,
    text = "OK", parent = window
})
dgsCreateButton(20, 40, 160, 32, "OK", false, window)
```

Таблицу принимают следующие функции: `dgsCreate3DImage`, `dgsCreate3DInterface`, `dgsCreate3DLine`, `dgsCreate3DText`, `dgsCreateBrowser`, `dgsCreateButton`, `dgsCreateCheckBox`, `dgsCreateComboBox`, `dgsCreateDetectArea`, `dgsCreateEdit`, `dgsCreateEffectView`, `dgsCreateGridList`, `dgsCreateImage`, `dgsCreateLabel`, `dgsCreateLayout`, `dgsCreateLine`, `dgsCreateMemo`, `dgsCreateMenu`, `dgsCreateProgressBar`, `dgsCreateRadioButton`, `dgsCreateScalePane`, `dgsCreateScrollBar`, `dgsCreateScrollPane`, `dgsCreateSelector`, `dgsCreateSwitchButton`, `dgsCreateTab`, `dgsCreateTabPanel`, `dgsCreateWindow`. Функции создания плагинов и инструментов (например, `dgsCreateCircle`, `dgsCreateChart` и `dgsCreateCustomRenderer`) по-прежнему используют позиционные аргументы. Пропущенные в таблице параметры можно задать числовым индексом в порядке аргументов функции; `dgs3` таблицу не поддерживает.

Читайте также:

- [Координаты и компоновка](layout)
- [Цвета](color)]],
		},
	},
	{
		id = "color",
		title = {"颜色","Colors","الألوان","Цвета"},
		text = {
			[[# 颜色

本手册里类型为 `color` 的参数既可传整数（`tocolor` 的结果），也可传 CSS 颜色字符串（如 `#73E2C9`、`rgba(0, 0, 0, 0.5)`）或 CSS 颜色名（如 `gold`）。

```lua
local label = dgsCreateLabel(40, 40, 240, 32, "Teal", false)
dgsSetProperty(label, "textColor", "#73E2C9")
dgsLabelSetColor(label, "gold")
local button = dgsCreateButton(40, 90, 160, 32, "OK", false,
    nil, "rgba(115, 226, 201, 1)")
```

`dgs4` 的函数颜色参数、颜色属性和富文本分段都支持这两种写法；`dgs3` 只接受数字。

继续阅读：

- [富文本标签](rich)
- [按钮与点击](buttons)]],
			[[# Colors

Arguments of type `color` accept an integer (a `tocolor` result), a CSS color string (such as `#73E2C9` or `rgba(0, 0, 0, 0.5)`) or a CSS color name (such as `gold`).

```lua
local label = dgsCreateLabel(40, 40, 240, 32, "Teal", false)
dgsSetProperty(label, "textColor", "#73E2C9")
dgsLabelSetColor(label, "gold")
local button = dgsCreateButton(40, 90, 160, 32, "OK", false,
    nil, "rgba(115, 226, 201, 1)")
```

In `dgs4`, function color arguments, color properties and rich-text runs accept both forms; `dgs3` accepts numbers only.

Read more:

- [Rich text](rich)
- [Buttons & clicks](buttons)]],
			[[# الألوان

تقبل الوسائط من النوع `color` عددًا صحيحًا (ناتج `tocolor`) أو سلسلة لون CSS (مثل `#73E2C9` أو `rgba(0, 0, 0, 0.5)`) أو اسم لون CSS (مثل `gold`).

```lua
local label = dgsCreateLabel(40, 40, 240, 32, "Teal", false)
dgsSetProperty(label, "textColor", "#73E2C9")
dgsLabelSetColor(label, "gold")
local button = dgsCreateButton(40, 90, 160, 32, "OK", false,
    nil, "rgba(115, 226, 201, 1)")
```

يدعم `dgs4` الصيغتين في وسائط الألوان للدوال وخصائص الألوان ومقاطع النص الغني؛ أما `dgs3` فيقبل الأرقام فقط.

اقرأ المزيد:

- [النص الغني](rich)
- [الأزرار والنقر](buttons)]],
			[[# Цвета

Аргументы типа `color` принимают целое число (результат `tocolor`), CSS-строку цвета (например, `#73E2C9` или `rgba(0, 0, 0, 0.5)`) или CSS-имя цвета (например, `gold`).

```lua
local label = dgsCreateLabel(40, 40, 240, 32, "Teal", false)
dgsSetProperty(label, "textColor", "#73E2C9")
dgsLabelSetColor(label, "gold")
local button = dgsCreateButton(40, 90, 160, 32, "OK", false,
    nil, "rgba(115, 226, 201, 1)")
```

В `dgs4` оба варианта принимают аргументы цвета функций, цветовые свойства и фрагменты форматированного текста; `dgs3` принимает только числа.

Читайте также:

- [Форматированный текст](rich)
- [Кнопки и нажатия](buttons)]],
		},
	},
	-- 示例代码里有 ]]，所以这篇的外层长字符串用 [=[ ]=]。
	{
		id = "css",
		title = {"样式表","Style sheets","أوراق الأنماط","Таблицы стилей"},
		text = {
			[=[# 样式表

用 `dgsAddStyleSheet` 添加 CSS 规则，参数可以是规则字符串或 `.css` 文件路径。规则只作用于本资源创建的控件；第二个参数传 `true` 时作用于所有资源的控件。用 `dgsAddClass` 给控件加类名。

```lua
dgsAddStyleSheet([[
    :root { --accent: #73E2C9; --panel: #1B2030 }
    .card { background-color: var(--panel); border: 1px solid #3A4152;
            border-radius: 14px; padding: 14px; gap: 10px;
            box-shadow: 0 8px 22px 2px rgba(0, 0, 0, .6) }
    .card button { background-color: #2B303D; border-radius: 8px; transition: background-color 150ms }
    .card button:hover { background-color: var(--accent) }
    .card button.primary { background: linear-gradient(90deg, #73E2C9, #3BA7FF) }
    button:disabled { opacity: .4 }
]])
local card = dgsCreateLayout(40, 40, 260, 160, "column", false)
dgsAddClass(card, "card")
local join = dgsCreateButton(0, 0, 0, 0, "Join", false, card)
dgsAddClass(join, "primary")
local leave = dgsCreateButton(0, 0, 0, 0, "Leave", false, card)
dgsSetEnabled(leave, false)
```

选择器可以写类型名（如 `button`）、`.类名`、`#id`（控件的 `id` 属性）、`[name=value]`；组合用空格（后代）、`>`、`+`、`~`。状态和伪类有 `:hover`、`:active`、`:focus`、`:checked`、`:disabled`、`:nth-child()`、`:not()`。

在 `:root` 里用 `--name` 定义变量，再用 `var(--name)` 引用；找不到时可用 `var(--name, 默认值)`。`transition` 让属性在状态切换时平滑变化，例如 `transition: background-color 150ms`。

每条声明设置同名的 DGS 属性，连字符改成驼峰写法：`row-height` 是 `rowHeight`，`background-color` 是 `backgroundColor`。规则不再适用时，属性恢复成原来的值。

圆角用 `border-radius`（`borderRadius`），边框用 `border`，背景用 `backgroundColor`、`backgroundImage` 或 `background`，`background` 支持 `linear-gradient(...)`；阴影用 `box-shadow`（`boxShadow`），例如 `box-shadow: 0 8px 22px 2px rgba(0, 0, 0, .6)`。布局间距用 `gap`、`padding`，透明度用 `opacity`。以上属性（`borderRadius`、`border`、`borderWidth`、`borderColor`、`backgroundColor`、`backgroundImage`、`boxShadow`）也可以直接在 `dgsSetProperty` 里设置，例如 `dgsSetProperty(card, "boxShadow", "0 8px 22px 2px rgba(0, 0, 0, .6)")`。`dgsSetCSS` 只给单个控件加样式，`dgsGetComputedStyle` 读取当前算出的样式。

继续阅读：

- [颜色](color)
- [坐标与布局](layout)]=],
			[=[# Style sheets

Add CSS rules with `dgsAddStyleSheet`. It accepts a rule string or the path of a `.css` file. By default the rules apply only to controls created by your resource; pass `true` as the second argument to apply them to controls from all resources. Add classes to a control with `dgsAddClass`.

```lua
dgsAddStyleSheet([[
    :root { --accent: #73E2C9; --panel: #1B2030 }
    .card { background-color: var(--panel); border: 1px solid #3A4152;
            border-radius: 14px; padding: 14px; gap: 10px;
            box-shadow: 0 8px 22px 2px rgba(0, 0, 0, .6) }
    .card button { background-color: #2B303D; border-radius: 8px; transition: background-color 150ms }
    .card button:hover { background-color: var(--accent) }
    .card button.primary { background: linear-gradient(90deg, #73E2C9, #3BA7FF) }
    button:disabled { opacity: .4 }
]])
local card = dgsCreateLayout(40, 40, 260, 160, "column", false)
dgsAddClass(card, "card")
local join = dgsCreateButton(0, 0, 0, 0, "Join", false, card)
dgsAddClass(join, "primary")
local leave = dgsCreateButton(0, 0, 0, 0, "Leave", false, card)
dgsSetEnabled(leave, false)
```

Selectors can use a type name (such as `button`), `.class`, `#id` (the control's `id` property) or `[name=value]`; combine them with a space for a descendant, or with `>`, `+` and `~`. States and pseudo-classes include `:hover`, `:active`, `:focus`, `:checked`, `:disabled`, `:nth-child()` and `:not()`.

Define `--name` variables in `:root` and refer to them with `var(--name)`; a fallback such as `var(--name, fallback)` works too. `transition` makes a property change smoothly between states, for example `transition: background-color 150ms`.

Each declaration sets the DGS property of the same name, with hyphens written in camelCase: `row-height` is `rowHeight`, and `background-color` is `backgroundColor`. When a rule no longer applies, the property gets its previous value back.

Use `border-radius` (`borderRadius`) for rounded corners, `border` for borders, `backgroundColor`, `backgroundImage` or `background` for backgrounds, and `box-shadow` (`boxShadow`) for shadows, for example `box-shadow: 0 8px 22px 2px rgba(0, 0, 0, .6)`; `background` accepts `linear-gradient(...)`. Layout spacing uses `gap` and `padding`; transparency uses `opacity`. These properties (`borderRadius`, `border`, `borderWidth`, `borderColor`, `backgroundColor`, `backgroundImage`, `boxShadow`) can also be set directly with `dgsSetProperty`, for example `dgsSetProperty(card, "boxShadow", "0 8px 22px 2px rgba(0, 0, 0, .6)")`. Use `dgsSetCSS` to style one control and `dgsGetComputedStyle` to read the styles currently computed for it.

Read more:

- [Colors](color)
- [Layout](layout)]=],
			[=[# أوراق الأنماط

أضِف قواعد CSS بواسطة `dgsAddStyleSheet`، فهو يقبل نص القواعد أو مسار ملف `.css`. تنطبق القواعد افتراضيًا على العناصر التي ينشئها موردك فقط، وعند تمرير `true` وسيطًا ثانيًا تنطبق على عناصر جميع الموارد. أضِف أسماء الأصناف إلى العنصر بواسطة `dgsAddClass`.

```lua
dgsAddStyleSheet([[
    :root { --accent: #73E2C9; --panel: #1B2030 }
    .card { background-color: var(--panel); border: 1px solid #3A4152;
            border-radius: 14px; padding: 14px; gap: 10px;
            box-shadow: 0 8px 22px 2px rgba(0, 0, 0, .6) }
    .card button { background-color: #2B303D; border-radius: 8px; transition: background-color 150ms }
    .card button:hover { background-color: var(--accent) }
    .card button.primary { background: linear-gradient(90deg, #73E2C9, #3BA7FF) }
    button:disabled { opacity: .4 }
]])
local card = dgsCreateLayout(40, 40, 260, 160, "column", false)
dgsAddClass(card, "card")
local join = dgsCreateButton(0, 0, 0, 0, "Join", false, card)
dgsAddClass(join, "primary")
local leave = dgsCreateButton(0, 0, 0, 0, "Leave", false, card)
dgsSetEnabled(leave, false)
```

يمكن للمحدّدات استخدام اسم النوع (مثل `button`) أو `.class` أو `#id` (الخاصية `id` للعنصر) أو `[name=value]`، وتُجمع بمسافة للعنصر التابع أو بـ `>` و`+` و`~`. وتشمل الحالات والفئات الزائفة `:hover` و`:active` و`:focus` و`:checked` و`:disabled` و`:nth-child()` و`:not()`.

عرّف متغيرات `--name` داخل `:root` واستخدمها عبر `var(--name)`؛ ويمكن كتابة قيمة احتياطية مثل `var(--name, fallback)`. تجعل `transition` الخاصية تتغيّر بسلاسة بين الحالات، مثل `transition: background-color 150ms`.

كل تصريح يضبط خاصية DGS التي تحمل الاسم نفسه، مع كتابة الشرطات بصيغة camelCase: `row-height` هي `rowHeight`، و`background-color` هي `backgroundColor`. وعندما تتوقف القاعدة عن الانطباق تعود الخاصية إلى قيمتها السابقة.

استخدم `border-radius` (`borderRadius`) للزوايا المستديرة، و`border` للحدود، و`backgroundColor` أو `backgroundImage` أو `background` للخلفية، و`box-shadow` (`boxShadow`) للظل، مثل `box-shadow: 0 8px 22px 2px rgba(0, 0, 0, .6)`؛ ويقبل `background` التدرّج `linear-gradient(...)`. تُستخدم `gap` و`padding` لمسافات التخطيط، و`opacity` للشفافية. ويمكن أيضًا ضبط هذه الخصائص (`borderRadius` و`border` و`borderWidth` و`borderColor` و`backgroundColor` و`backgroundImage` و`boxShadow`) مباشرة بواسطة `dgsSetProperty`، مثل `dgsSetProperty(card, "boxShadow", "0 8px 22px 2px rgba(0, 0, 0, .6)")`. استخدم `dgsSetCSS` لتعيين نمط عنصر واحد، و`dgsGetComputedStyle` لقراءة الأنماط المحسوبة حاليًا له.

اقرأ المزيد:

- [الألوان](color)
- [الإحداثيات والتخطيط](layout)]=],
			[=[# Таблицы стилей

Добавляйте правила CSS через `dgsAddStyleSheet`. Функция принимает строку с правилами или путь к файлу `.css`. По умолчанию правила действуют только на элементы, созданные вашим ресурсом; если передать `true` вторым аргументом, они действуют на элементы всех ресурсов. Имена классов элементу задаёт `dgsAddClass`.

```lua
dgsAddStyleSheet([[
    :root { --accent: #73E2C9; --panel: #1B2030 }
    .card { background-color: var(--panel); border: 1px solid #3A4152;
            border-radius: 14px; padding: 14px; gap: 10px;
            box-shadow: 0 8px 22px 2px rgba(0, 0, 0, .6) }
    .card button { background-color: #2B303D; border-radius: 8px; transition: background-color 150ms }
    .card button:hover { background-color: var(--accent) }
    .card button.primary { background: linear-gradient(90deg, #73E2C9, #3BA7FF) }
    button:disabled { opacity: .4 }
]])
local card = dgsCreateLayout(40, 40, 260, 160, "column", false)
dgsAddClass(card, "card")
local join = dgsCreateButton(0, 0, 0, 0, "Join", false, card)
dgsAddClass(join, "primary")
local leave = dgsCreateButton(0, 0, 0, 0, "Leave", false, card)
dgsSetEnabled(leave, false)
```

Селекторы могут указывать тип (например, `button`), `.class`, `#id` (свойство элемента `id`) или `[name=value]`; их сочетают пробелом для потомка, а также `>`, `+` и `~`. Доступны состояния и псевдоклассы `:hover`, `:active`, `:focus`, `:checked`, `:disabled`, `:nth-child()` и `:not()`.

Определите переменные `--name` в `:root` и используйте их через `var(--name)`; можно указать запасное значение, например `var(--name, fallback)`. `transition` делает изменение свойства плавным при смене состояния, например `transition: background-color 150ms`.

Каждое объявление задаёт свойство DGS с тем же именем в camelCase: `row-height` — это `rowHeight`, а `background-color` — `backgroundColor`. Когда правило перестаёт действовать, свойство возвращается к прежнему значению.

Для скругления углов используйте `border-radius` (`borderRadius`), для рамки — `border`, для фона — `backgroundColor`, `backgroundImage` или `background`, для тени — `box-shadow` (`boxShadow`), например `box-shadow: 0 8px 22px 2px rgba(0, 0, 0, .6)`; `background` принимает `linear-gradient(...)`. Отступы компоновки задают через `gap` и `padding`, прозрачность — через `opacity`. Эти свойства (`borderRadius`, `border`, `borderWidth`, `borderColor`, `backgroundColor`, `backgroundImage`, `boxShadow`) можно также задать напрямую через `dgsSetProperty`, например `dgsSetProperty(card, "boxShadow", "0 8px 22px 2px rgba(0, 0, 0, .6)")`. `dgsSetCSS` задаёт стиль одному элементу, а `dgsGetComputedStyle` читает вычисленные для него значения.

Читайте также:

- [Цвета](color)
- [Координаты и компоновка](layout)]=],
		},
	},
}
