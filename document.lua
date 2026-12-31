--[[ /dgswiki 的正文渲染：Markdown 文本 -> 一个滚动面板里的控件。
输入：Markdown 文本、方向 "ltr"/"rtl"、宽度（设计稿单位，和 LFD 界面一致）。
支持的 Markdown：# 标题、段落、- 列表、| 表格、```lua 代码块、行内代码、**粗体**、[文字](页面编号) 链接。
只负责正文。窗口、目录、搜索和语言切换在 client.lua；函数页也只是把数据拼成同样的文本。
块控件按种类放进池子，换页时复用，不销毁重建；没有每帧回调。阿拉伯语交给 dgs4 的双向文字，
不手工倒序；代码块始终靠左。]]

WikiDocument = {}
local Document = {}
Document.__index = Document

-- 设计稿单位（和 LFD 的 UI.scale 一起换算成屏幕像素）
local SIZE = { heading = 20, heading2 = 14, paragraph = 11, list = 11, copy = 8, code = 10, table = 10 }
local SPACE = {
	headingBefore = 4, headingAfter = 10,
	heading2Before = 10, heading2After = 6,
	paragraphAfter = 8,
	listItemAfter = 3, listAfter = 4,
	listIndent = 18, listBullet = 14, listDot = 4, listDotTop = 7,
	codeAfter = 10, codePadding = 9, codeHeader = 26,
	copyWidth = 80, copyHeight = 18, copyMarginX = 6,
	tableAfter = 10, tableCellX = 6, tableCellY = 4, tableRowGap = 2,
	gutter = 14, scrollbar = 8,
}

local floor, find, sub, concat = math.floor, string.find, string.sub, table.concat

local function px(value) return floor(value * UI.scale + 0.5) end

local function trim(text) return (text:gsub("^%s+", ""):gsub("%s+$", "")) end

-- ==================== Markdown ====================

-- 把行内文字拆成 dgs4 富文本段。**粗体**、`代码`、[文字](目标)。
local function inlineRuns(text, theme, bold)
	local runs = {}
	local function add(value, extra)
		if value == "" then return end
		local run = { text = value }
		if extra then for k, v in pairs(extra) do run[k] = v end end
		runs[#runs + 1] = run
	end
	local pos, length = 1, #text
	while pos <= length do
		local codeAt = find(text, "`", pos, true)
		local boldAt = find(text, "**", pos, true)
		local linkAt = find(text, "[", pos, true)
		local at, kind
		if codeAt then at, kind = codeAt, "code" end
		if boldAt and (not at or boldAt < at) then at, kind = boldAt, "bold" end
		if linkAt and (not at or linkAt < at) then at, kind = linkAt, "link" end
		if not at then
			add(sub(text, pos), bold and { bold = true } or nil)
			break
		end
		if at > pos then add(sub(text, pos, at - 1), bold and { bold = true } or nil) end
		if kind == "code" then
			local close = find(text, "`", at + 1, true)
			if not close then
				add("`", bold and { bold = true } or nil)
				pos = at + 1
			else
				local style = { color = theme.code }
				if bold then style.bold = true end
				add(sub(text, at + 1, close - 1), style)
				pos = close + 1
			end
		elseif kind == "bold" then
			local close = find(text, "**", at + 2, true)
			if not close then
				add("**", bold and { bold = true } or nil)
				pos = at + 2
			else
				local inner = inlineRuns(sub(text, at + 2, close - 1), theme, true)
				for i = 1, #inner do runs[#runs + 1] = inner[i] end
				pos = close + 2
			end
		else
			local closeText = find(text, "]", at + 1, true)
			local closeTarget = closeText and sub(text, closeText + 1, closeText + 1) == "(" and find(text, ")", closeText + 2, true)
			if closeText and closeTarget and closeText > at + 1 and closeTarget > closeText + 2 then
				local run = { text = sub(text, at + 1, closeText - 1), link = sub(text, closeText + 2, closeTarget - 1) }
				if bold then run.bold = true end
				runs[#runs + 1] = run
				pos = closeTarget + 1
			else
				add("[", bold and { bold = true } or nil)
				pos = at + 1
			end
		end
	end
	return runs
end

local function isBlank(line) return line:match("^%s*$") ~= nil end

local function isSeparator(cells)
	if #cells == 0 then return false end
	for i = 1, #cells do
		local cell = cells[i]
		if not cell:match("^:%-+$") and not cell:match("^%-+:$") and not cell:match("^:%-+:$") and not cell:match("^%-+$") then return false end
	end
	return true
end

-- 按 | 拆表格行；反引号里的 | 不算分隔（代码里可能有颜色或竖线）。
local function splitCells(line)
	line = trim(line)
	if sub(line, 1, 1) == "|" then line = sub(line, 2) end
	if sub(line, -1) == "|" then line = sub(line, 1, -2) end
	local cells, buffer, tick, i = {}, {}, false, 1
	while i <= #line do
		local char = sub(line, i, i)
		if char == "\\" and sub(line, i + 1, i + 1) == "|" then
			buffer[#buffer + 1] = "|"
			i = i + 2
		else
			i = i + 1
			if char == "`" then
				tick = not tick
				buffer[#buffer + 1] = char
			elseif char == "|" and not tick then
				cells[#cells + 1] = trim(concat(buffer))
				buffer = {}
			else
				buffer[#buffer + 1] = char
			end
		end
	end
	cells[#cells + 1] = trim(concat(buffer))
	return cells
end

local function parseTable(lines)
	local rows = {}
	for i = 1, #lines do rows[i] = splitCells(lines[i]) end
	local header = rows[1]
	local columns = #header
	local body, start = {}, 2
	if rows[2] and isSeparator(rows[2]) then start = 3 end
	for i = start, #rows do
		local row, cells = rows[i], {}
		for c = 1, columns do cells[c] = row[c] or "" end
		body[#body + 1] = cells
	end
	return header, body, columns
end

local function parseBlocks(text)
	local lines = {}
	for line in (text .. "\n"):gmatch("(.-)\n") do lines[#lines + 1] = (line:gsub("\r$", "")) end
	local blocks, i = {}, 1
	while i <= #lines do
		local line = lines[i]
		if isBlank(line) then
			i = i + 1
		elseif line:match("^```") then
			local body = {}
			i = i + 1
			while i <= #lines and not lines[i]:match("^```") do
				body[#body + 1] = lines[i]
				i = i + 1
			end
			i = i + 1
			blocks[#blocks + 1] = { kind = "code", text = concat(body, "\n") }
		elseif line:match("^#+%s") then
			local level = #(line:match("^#+"))
			blocks[#blocks + 1] = { kind = level >= 2 and "heading2" or "heading", text = trim(line:gsub("^#+%s+", "")) }
			i = i + 1
		elseif line:match("^%s*|") then
			local group = {}
			while i <= #lines and lines[i]:match("^%s*|") do
				group[#group + 1] = lines[i]
				i = i + 1
			end
			local header, body, columns = parseTable(group)
			if columns > 0 then blocks[#blocks + 1] = { kind = "table", header = header, rows = body, columns = columns } end
		elseif line:match("^%s*[-*+]%s+") then
			local items = {}
			while i <= #lines and lines[i]:match("^%s*[-*+]%s+") do
				items[#items + 1] = lines[i]:gsub("^%s*[-*+]%s+", "")
				i = i + 1
			end
			blocks[#blocks + 1] = { kind = "list", items = items }
		else
			local parts = { trim(line) }
			i = i + 1
			while i <= #lines and not isBlank(lines[i]) and not lines[i]:match("^```") and not lines[i]:match("^#+%s")
				and not lines[i]:match("^%s*|") and not lines[i]:match("^%s*[-*+]%s+") do
				parts[#parts + 1] = trim(lines[i])
				i = i + 1
			end
			blocks[#blocks + 1] = { kind = "paragraph", text = concat(parts, " ") }
		end
	end
	return blocks
end

-- ==================== 文档对象 ====================

local function theme()
	return {
		text = UI.color.text,
		accent = UI.color.accent,
		code = tocolor(115, 226, 201),
		codeText = tocolor(235, 238, 243),
		codeBackground = tocolor(7, 11, 17, 230),
		heading = UI.color.text,
		heading2 = UI.color.accent,
		link = UI.color.accent,
		bullet = UI.color.accent,
		header = tocolor(255, 255, 255, 20),
		row = tocolor(255, 255, 255, 8),
		none = tocolor(0, 0, 0, 0),
	}
end

function WikiDocument.create(parent, x, y, width, height, options)
	options = options or {}
	local self = setmetatable({}, Document)
	self.parent = parent
	self.width, self.height = width, height
	self.theme = theme()
	self.font = options.font or function(size) return UI.font(size) end
	self.onLink = options.onLink
	self.labels = { copy = options.copyLabel or "Copy", copied = options.copiedLabel or "Copied" }
	self.codeText, self.copySerial = {}, {}
	self.pools, self.controls, self.stamp = {}, {}, {}
	self.frame = 0
	self.direction = "ltr"
	self.layoutDirection = "ltr"
	self.paneWidth, self.paneHeight = px(width), px(height)
	self.pane = dgsCreateScrollPane(px(x), px(y), self.paneWidth, self.paneHeight, false, parent)
	dgsSetProperty(self.pane, "scrollBarThick", math.max(4, px(SPACE.scrollbar)))
	dgsSetProperty(self.pane, "scrollBarState", { nil, false })	-- 只竖着滚
	return self
end

function Document:setWidth(width)
	self.width = width
	local paneWidth = px(width)
	if paneWidth ~= self.paneWidth then
		self.paneWidth = paneWidth
		dgsSetSize(self.pane, self.paneWidth, self.paneHeight, false)
	end
end

function Document:setPosition(x, y)
	dgsSetPosition(self.pane, px(x), px(y), false)
end

function Document:setCopyLabels(copyText, copiedText)
	self.labels.copy, self.labels.copied = copyText or "Copy", copiedText or "Copied"
end

-- 池子里取一个控件；没有才新建。used 在每次 render 开始时清零。
function Document:take(name, create)
	local pool = self.pools[name]
	if not pool then pool = { items = {}, used = 0 }; self.pools[name] = pool end
	pool.used = pool.used + 1
	local item = pool.items[pool.used]
	if not item then
		item = create()
		pool.items[pool.used] = item
	end
	return item
end

function Document:use(control)
	self.stamp[control] = self.frame
	dgsSetVisible(control, true)
	return control
end

function Document:newLabel(parent, size, color, alignment)
	local label = dgsCreateLabel(0, 0, 1, 1, "", false, parent, color)
	dgsSetProperties(label, {
		colorCoded = false, wordBreak = true, clip = false,
		alignment = { alignment, "top" }, textSize = { 1, 1 },
		linkColor = self.theme.link,
	})
	dgsSetFont(label, self.font(size))
	addEventHandler("onDgsTextLinkClick", label, function(target, mouseButton)
		if mouseButton == "left" and self.onLink and target ~= nil then self.onLink(target) end
	end, false)
	self.controls[#self.controls + 1] = label
	return label
end

function Document:style(label, size, color, alignment)
	dgsSetFont(label, self.font(size))
	dgsSetProperty(label, "textColor", color)
	dgsSetProperty(label, "alignment", { alignment, "top" })
end

function Document:newCopyButton()
	local shape = UI.rounded(4)
	local button = dgsCreateButton(0, 0, 1, 1, "", false, self.pane, UI.color.text, nil, nil, shape, shape, shape)
	dgsSetProperty(button, "colorTransitionPeriod", 100)
	UI.paint(button, "secondary")
	dgsSetProperties(button, { alignment = { "center", "center" }, clip = true, textPadding = { 0, 0, false } })
	dgsSetFont(button, self.font(SIZE.copy))
	addEventHandler("onDgsMouseClickUp", button, function(key)
		if key == "left" and source == button then self:copyCode(button) end
	end, false)
	self.controls[#self.controls + 1] = button
	return button
end

function Document:copyCode(button)
	local text = self.codeText[button]
	if text == nil or not setClipboard(text) then return end
	local serial = (self.copySerial[button] or 0) + 1
	self.copySerial[button] = serial
	dgsSetText(button, self.labels.copied)
	setTimer(function()
		if not isElement(button) or self.copySerial[button] ~= serial then return end
		dgsSetText(button, self.labels.copy)
	end, 1500, 1)
end

-- 行内文字：没有格式时直接给字符串，dgs4 会用更快的单段绘制；有格式才用富文本段。
-- 阿拉伯语句子以英文或代码开头时，dgs4 会按第一个字母当成从左到右；在开头放一个看不见的方向标记（U+200F）。
function Document:markdown(text)
	if self.direction == "rtl" and find(text, "^[^%a\216-\219]*%a.-[\216-\219]") then text = "\226\128\143" .. text end
	local runs = inlineRuns(text, self.theme, false)
	if #runs == 0 then return "" end
	local only = runs[1]
	if #runs == 1 and only.color == nil and only.bold == nil and only.link == nil then return only.text end
	return runs
end

-- 宽度固定后量出高度；返回高度（屏幕像素）。
function Document:measure(label, width, wrap)
	dgsSetProperty(label, "wordBreak", wrap and true or false)
	if wrap then dgsSetSize(label, width, 1, false) end
	local _, height = dgsLabelGetTextSize(label)
	return height or 0
end

function Document:put(label, x, y, width, height)
	dgsSetPosition(label, x, y, false)
	dgsSetSize(label, width, height, false)
end

-- 一个块（标题、段落、列表项等）的垂直位置和高度
function Document:paragraphBlock(kind, size, color, text, y, innerWidth, alignment)
	local label = self:take(kind, function() return self:newLabel(self.pane, size, color, alignment) end)
	self:use(label)
	self:style(label, size, color, alignment)
	local value = self:markdown(text)
	dgsSetText(label, value)
	local height = self:measure(label, innerWidth, true)
	self:put(label, 0, y, innerWidth, height)
	return height
end

function Document:renderTable(block, y, innerWidth, rtl, alignment)
	local columns = block.columns
	local total = #block.rows + 1
	local rows = {}
	for r = 1, total do
		local row = self:take("table" .. columns, function()
			local bg = UI.box(0, 0, 1, 1, self.pane, self.theme.none, 4)
			self.controls[#self.controls + 1] = bg
			local labels = {}
			for c = 1, columns do
				labels[c] = dgsCreateLabel(0, 0, 1, 1, "", false, self.pane, self.theme.text)
				dgsSetProperties(labels[c], {
					colorCoded = false, wordBreak = true, clip = false,
					alignment = { alignment, "top" }, textSize = { 1, 1 },
					linkColor = self.theme.link,
				})
				addEventHandler("onDgsTextLinkClick", labels[c], function(target, mouseButton)
					if mouseButton == "left" and self.onLink and target ~= nil then self.onLink(target) end
				end, false)
				self.controls[#self.controls + 1] = labels[c]
			end
			return { bg = bg, labels = labels }
		end)
		self:use(row.bg)
		for c = 1, columns do self:use(row.labels[c]) end
		rows[r] = row
	end

	local cellPadX, cellPadY = px(SPACE.tableCellX), px(SPACE.tableCellY)
	local natural = {}
	for c = 1, columns do natural[c] = 0 end
	for r = 1, total do
		local row, cells = rows[r], r == 1 and block.header or block.rows[r - 1]
		for c = 1, columns do
			local label = row.labels[c]
			self:style(label, SIZE.table, r == 1 and self.theme.accent or self.theme.text, alignment)
			dgsSetText(label, self:markdown(cells[c] or ""))
			dgsSetProperty(label, "wordBreak", false)		-- 自然宽度：先不折行
			local width = dgsLabelGetTextSize(label)
			if width > natural[c] then natural[c] = width end
		end
	end
	-- 列宽：自然宽度放得下就按自然宽度，放不下的列一起按同一水位收窄（水填法）。
	-- 这样名字、类型、默认值这些短列不会折字，长说明列负责折行；剩下的宽度都给最宽的那列。
	local desired, totalDesired, biggest = {}, 0, 1
	for c = 1, columns do
		desired[c] = natural[c] + cellPadX * 2
		totalDesired = totalDesired + desired[c]
		if desired[c] > desired[biggest] then biggest = c end
	end
	local widths = {}
	if totalDesired <= innerWidth then
		for c = 1, columns do widths[c] = desired[c] end
		widths[biggest] = widths[biggest] + (innerWidth - totalDesired)
	else
		local low, high = 0, 0
		for c = 1, columns do if desired[c] > high then high = desired[c] end end
		for _ = 1, 32 do
			local middle, total = (low + high) / 2, 0
			for c = 1, columns do
				local width = desired[c]
				if width > middle then width = middle end
				total = total + width
			end
			if total > innerWidth then high = middle else low = middle end
		end
		local total = 0
		for c = 1, columns do
			widths[c] = desired[c] > low and low or desired[c]
			total = total + widths[c]
		end
		widths[biggest] = widths[biggest] + (innerWidth - total)
	end
	local sum = 0
	for c = 1, columns do
		widths[c] = math.floor(widths[c])
		sum = sum + widths[c]
	end
	widths[columns] = widths[columns] + (innerWidth - sum)
	local positions = {}
	if rtl then
		local x = innerWidth
		for c = 1, columns do
			x = x - widths[c]
			positions[c] = x
		end
	else
		local x = 0
		for c = 1, columns do
			positions[c], x = x, x + widths[c]
		end
	end

	local rowGap = px(SPACE.tableRowGap)
	for r = 1, total do
		local row, cells = rows[r], r == 1 and block.header or block.rows[r - 1]
		local cellHeights, rowHeight = {}, 0
		for c = 1, columns do
			local label = row.labels[c]
			local height = self:measure(label, widths[c] - cellPadX * 2, true)
			cellHeights[c] = height
			if height > rowHeight then rowHeight = height end
		end
		rowHeight = rowHeight + cellPadY * 2
		local bg = row.bg
		dgsSetPosition(bg, 0, y, false)
		dgsSetSize(bg, innerWidth, math.max(0, rowHeight - rowGap), false)
		dgsSetProperty(bg, "color", r == 1 and self.theme.header or (r % 2 == 0 and self.theme.row or self.theme.none))
		for c = 1, columns do
			self:put(row.labels[c], positions[c] + cellPadX, y + cellPadY, widths[c] - cellPadX * 2, cellHeights[c])
		end
		y = y + rowHeight
	end
	return y + px(SPACE.tableAfter) - rowGap
end

function Document:render(markdown, direction, width)
	if width then self:setWidth(width) end
	local rtl = direction == "rtl"
	self.direction = rtl and "rtl" or "ltr"
	self.frame = self.frame + 1
	local frame = self.frame
	for _, pool in pairs(self.pools) do pool.used = 0 end
	local alignment = rtl and "right" or "left"
	local directionName = rtl and "rtl" or "ltr"
	if self.layoutDirection ~= directionName then
		-- 阿拉伯语时滚动条也换到左边；内容右移让开滚动条，左右都留出空隙。
		self.layoutDirection = directionName
		dgsSetProperty(self.pane, "scrollBarAlignment", { rtl and "left" or "right", "bottom" })
		dgsSetProperty(self.pane, "padding", { rtl and px(SPACE.gutter) or 0, 0, false })
	end
	local innerWidth = math.max(1, px(self.width) - px(SPACE.gutter) * (rtl and 2 or 1))
	local blocks = parseBlocks(markdown or "")
	local y, used = 0, false

	for i = 1, #blocks do
		local block = blocks[i]
		if block.kind == "heading" then
			if used then y = y + px(SPACE.headingBefore) end
			y = y + self:paragraphBlock("heading", SIZE.heading, self.theme.heading, block.text, y, innerWidth, alignment) + px(SPACE.headingAfter)
			used = true
		elseif block.kind == "heading2" then
			if used then y = y + px(SPACE.heading2Before) end
			y = y + self:paragraphBlock("heading2", SIZE.heading2, self.theme.heading2, block.text, y, innerWidth, alignment) + px(SPACE.heading2After)
			used = true
		elseif block.kind == "paragraph" then
			local isCode = find(block.text, "^`[^`]+`$") ~= nil		-- 整段都是代码（函数语法）时始终靠左
			y = y + self:paragraphBlock("paragraph", SIZE.paragraph, self.theme.text, block.text, y, innerWidth, isCode and "left" or alignment) + px(SPACE.paragraphAfter)
			used = true
		elseif block.kind == "code" then
			local headerHeight, padding = px(SPACE.codeHeader), px(SPACE.codePadding)
			local background = self:take("codeBackground", function()
				local element = UI.box(0, 0, 1, 1, self.pane, self.theme.codeBackground, 6)
				self.controls[#self.controls + 1] = element
				return element
			end)
			self:use(background)
			local label = self:take("codeText", function() return self:newLabel(self.pane, SIZE.code, self.theme.codeText, "left") end)
			self:use(label)
			self:style(label, SIZE.code, self.theme.codeText, "left")
			dgsSetText(label, block.text)		-- 代码块始终左对齐，方向交给 dgs4，全文按原样
			local height = self:measure(label, innerWidth - padding * 2, true)
			local copy = self:take("codeCopy", function() return self:newCopyButton() end)
			self:use(copy)
			dgsSetFont(copy, self.font(SIZE.copy))
			dgsSetText(copy, self.labels.copy)
			self.codeText[copy] = block.text
			self.copySerial[copy] = (self.copySerial[copy] or 0) + 1
			local buttonWidth, buttonHeight = px(SPACE.copyWidth), px(SPACE.copyHeight)
			dgsSetPosition(background, 0, y, false)
			dgsSetSize(background, innerWidth, headerHeight + height + padding, false)
			dgsSetPosition(copy, innerWidth - buttonWidth - px(SPACE.copyMarginX), y + floor((headerHeight - buttonHeight) / 2), false)
			dgsSetSize(copy, buttonWidth, buttonHeight, false)
			self:put(label, padding, y + headerHeight, innerWidth - padding * 2, height)
			y = y + headerHeight + height + padding + px(SPACE.codeAfter)
			used = true
		elseif block.kind == "list" then
			local indent, bulletWidth = px(SPACE.listIndent), px(SPACE.listBullet)
			local dotSize = px(SPACE.listDot)
			for item = 1, #block.items do
				local dot = self:take("listDot", function()
					local element = UI.box(0, 0, 1, 1, self.pane, self.theme.bullet, 2)
					self.controls[#self.controls + 1] = element
					return element
				end)
				self:use(dot)
				local label = self:take("listText", function() return self:newLabel(self.pane, SIZE.list, self.theme.text, alignment) end)
				self:use(label)
				self:style(label, SIZE.list, self.theme.text, alignment)
				dgsSetText(label, self:markdown(block.items[item]))
				local labelWidth = innerWidth - indent
				local height = self:measure(label, labelWidth, true)
				local dotX, labelX = floor((bulletWidth - dotSize) / 2), indent
				if rtl then dotX, labelX = innerWidth - bulletWidth + floor((bulletWidth - dotSize) / 2), 0 end
				dgsSetPosition(dot, dotX, y + px(SPACE.listDotTop), false)
				dgsSetSize(dot, dotSize, dotSize, false)
				self:put(label, labelX, y, labelWidth, height)
				y = y + height + px(SPACE.listItemAfter)
			end
			y = y + px(SPACE.listAfter)
			used = true
		elseif block.kind == "table" then
			y = self:renderTable(block, y, innerWidth, rtl, alignment)
			used = true
		end
	end

	-- 这一页没用到的控件藏起来；移到 0,0 并变成 0×0，滚动面板就不会把它们算进内容高度。
	for i = 1, #self.controls do
		local control = self.controls[i]
		if self.stamp[control] ~= frame then
			dgsSetVisible(control, false)
			dgsSetPosition(control, 0, 0, false)
			dgsSetSize(control, 0, 0, false)
		end
	end
	dgsScrollPaneSetScrollPosition(self.pane, 0, 0)
	self.contentHeight = y
	return y
end

function Document:destroy()
	if isElement(self.pane) then destroyElement(self.pane) end
	self.controls, self.pools, self.stamp = {}, {}, {}
end
