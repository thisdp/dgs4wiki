--[[ /dgswiki 左侧目录：搜索框 + 虚拟列表。
只创建看得见的几行；滚动、搜索、展开、换页都复用这些行控件，不销毁重建。
行的内容：文章、函数组（可折叠，组名后是数量）、函数、载入/失败/无结果提示。]]

WikiCatalog = {}
local Catalog = {}
Catalog.__index = Catalog

local floor = math.floor

local LAYOUT = {
	searchX = 12, searchY = 60, searchW = 256, searchH = 36,
	listX = 0, listY = 104, listW = 280, listH = 476,
	rowX = 8, rowW = 250, rowStep = 34, rowH = 30, indent = 12, textPad = 8,
	scrollbar = 6, buffer = 2,
}
WikiCatalog.LAYOUT = LAYOUT
local ROW_SIZES = { 9, 8, 7 }
local SEARCH_SIZE = 9

local function px(value) return floor(value * UI.scale + 0.5) end
local function trim(text) return (text:gsub("^%s+", ""):gsub("%s+$", "")) end

-- 俄语大写不会受 Lua 5.1 的 string.lower 影响，搜索时单独折一次。
local CYR_UPPER = "АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯ"
local CYR_LOWER = "абвгдеёжзийклмнопрстуфхцчшщъыьэюя"
local Cyrillic
do
	Cyrillic = {}
	for i = 1, #CYR_UPPER, 2 do Cyrillic[CYR_UPPER:sub(i, i + 1)] = CYR_LOWER:sub(i, i + 1) end
end

function WikiCatalog.foldCase(text)
	local lower = text:lower()
	if not lower:find("[\208\209]") then return lower end
	return (lower:gsub("[\208\209].", Cyrillic))
end

function WikiCatalog.create(parent, config)
	local self = setmetatable({}, Catalog)
	self.parent = parent
	self.font = config.font
	self.onOpen = config.onOpen
	self.onRetry = config.onRetry
	self.onSearchInput = config.onSearchInput
	self.texts = config.texts
	self.language = config.language or 2
	self.direction = config.direction or "ltr"
	self.articles = config.articles or {}
	self.articleSearch = config.articleSearch or { {}, {}, {}, {} }
	self.functionSearch = nil
	self.groupInfos = nil
	self.functions = nil
	self.articleRows = {}
	for i = 1, #self.articles do
		local article = self.articles[i]
		self.articleRows[i] = { kind = "article", index = i, id = article.id, article = article }
	end
	self.loadingRow, self.retryRow, self.noResultsRow = { kind = "loading" }, { kind = "retry" }, { kind = "noResults" }
	self.state = "loading"
	self.expanded = {}
	self.rows = {}
	self.rowButtons = {}
	self.rowAction = {}
	self.queryFold = ""
	self.programmatic = false

	self.search = UI.edit(LAYOUT.searchX, LAYOUT.searchY, LAYOUT.searchW, LAYOUT.searchH, "", parent,
		self.texts.placeholder[self.language] or "")
	dgsEditSetMaxLength(self.search, 64)
	addEventHandler("onDgsTextChange", self.search, function()
		if self.programmatic then return end
		if self.onSearchInput then self.onSearchInput() end
		self:readSearch()
	end, false)

	-- 滚轮/拖动时内容立刻跟到目标位置（1 = 立即），虚拟列表按目标位置算可见行，不需要每帧回调。
	self.pane = dgsCreateScrollPane(px(LAYOUT.listX), px(LAYOUT.listY), px(LAYOUT.listW), px(LAYOUT.listH), false, parent)
	dgsSetProperties(self.pane, {
		scrollBarThick = math.max(3, px(LAYOUT.scrollbar)),
		scrollBarState = { nil, false },
		scrollBarAlignment = { self.direction == "rtl" and "left" or "right", "bottom" },
		moveHardness = { 1, 1 },
	})
	self.spacer = UI.box(0, 0, 1, 1, self.pane, UI.color.none, 0)
	addEventHandler("onDgsElementScroll", self.pane, function() self:refreshVisible() end, false)

	self:applySearchStyle()
	self:rebuild(true)
	return self
end

function Catalog:applySearchStyle()
	if self.texts.placeholder[self.language] then dgsEditSetPlaceHolder(self.search, self.texts.placeholder[self.language]) end
	dgsSetFont(self.search, self.font(self.language, SEARCH_SIZE))
	dgsSetProperty(self.search, "alignment", { self.direction == "rtl" and "right" or "left", "center" })
end

function Catalog:readSearch()
	local folded = WikiCatalog.foldCase(trim(dgsGetText(self.search) or ""))
	if folded == self.queryFold then return end
	self.queryFold = folded
	self:rebuild(true)
end

-- 给 /dgswiki 名字不完整时用：把查询写进搜索框并刷新结果。
function Catalog:setSearch(text)
	text = tostring(text or "")
	if (dgsGetText(self.search) or "") ~= text then
		self.programmatic = true
		dgsSetText(self.search, text)
		self.programmatic = false
	end
	self:readSearch()
end

function Catalog:setFunctions(functions, functionSearch, groupInfos)
	self.functions, self.functionSearch, self.groupInfos = functions, functionSearch, groupInfos
	self.functionRows = {}
	for i = 1, #functions do
		local entry = functions[i]
		self.functionRows[i] = { kind = "function", index = i, name = entry.name, lower = entry.name:lower(), entry = entry }
	end
	self.groupRows = {}
	for i = 1, #groupInfos do
		local info = groupInfos[i]
		self.groupRows[i] = { kind = "group", index = i, info = info, key = info.key }
	end
	self:rebuild(true)
end

function Catalog:setState(state)
	if self.state == state then return end
	self.state = state
	self:rebuild(true)
end

function Catalog:setLanguage(language, direction)
	self.language = language
	self.direction = direction or self.direction
	dgsSetProperty(self.pane, "scrollBarAlignment", { self.direction == "rtl" and "left" or "right", "bottom" })
	self:applySearchStyle()
	if self.queryFold ~= "" then
		self:rebuild(true)
	else
		self:refreshVisible()
	end
end

-- 游戏语言变化时 UI 库会重置字体（但手册语言可能没变）；字体只在事件里重设，不每帧查。
function Catalog:refreshFonts()
	self:applySearchStyle()
	self:refreshVisible()
end

function Catalog:setActive(kind, value)
	if self.activeKind == kind and self.activeValue == value then return end
	self.activeKind, self.activeValue = kind, value
	self:refreshVisible()
end

function Catalog:rebuild(reset)
	local rows = {}
	local query = self.queryFold
	local language = self.language
	if query == "" then
		for i = 1, #self.articleRows do rows[#rows + 1] = self.articleRows[i] end
		if self.state == "ready" and self.functionRows then
			for i = 1, #self.groupRows do
				local group = self.groupRows[i]
				rows[#rows + 1] = group
				if self.expanded[group.key] then
					local functions = group.info.functions
					for j = 1, #functions do rows[#rows + 1] = self.functionRows[functions[j]] end
				end
			end
		else
			rows[#rows + 1] = self.state == "failed" and self.retryRow or self.loadingRow
		end
	else
		local articleSearch = self.articleSearch[language]
		for i = 1, #self.articleRows do
			if articleSearch and (articleSearch[i] or ""):find(query, 1, true) then rows[#rows + 1] = self.articleRows[i] end
		end
		if self.state == "ready" and self.functionRows then
			local functionSearch = self.functionSearch[language]
			for i = 1, #self.functionRows do
				if functionSearch and (functionSearch[i] or ""):find(query, 1, true) then rows[#rows + 1] = self.functionRows[i] end
			end
		else
			rows[#rows + 1] = self.state == "failed" and self.retryRow or self.loadingRow
		end
		if self.state == "ready" and #rows == 0 then rows[1] = self.noResultsRow end
	end
	self.rows = rows

	local offset
	if not reset then
		local _, y = dgsScrollPaneGetViewOffset(self.pane)
		offset = y
	end
	dgsSetSize(self.spacer, px(LAYOUT.rowW), #rows * px(LAYOUT.rowStep), false)
	if reset then
		dgsScrollPaneSetScrollPosition(self.pane, 0, 0)
	elseif offset then
		dgsScrollPaneSetViewOffset(self.pane, nil, offset)		-- 内容变短时 dgs4 会自己夹到下面
	end
	self:refreshVisible()
end

function Catalog:refreshVisible()
	local rows, count = self.rows, #self.rows
	local step, viewHeight = px(LAYOUT.rowStep), px(LAYOUT.listH)
	local _, offset = dgsScrollPaneGetViewOffset(self.pane)
	offset = offset or 0
	local first = floor(offset / step) + 1 - LAYOUT.buffer
	if first < 1 then first = 1 end
	local last = floor((offset + viewHeight) / step) + 1 + LAYOUT.buffer
	if last > count then last = count end
	local slot = 0
	if first <= last then
		for index = first, last do
			slot = slot + 1
			local button = self.rowButtons[slot]
			if not button then
				button = self:newRowButton()
				self.rowButtons[slot] = button
			end
			self:bindRow(button, rows[index], index)
		end
	end
	for i = slot + 1, #self.rowButtons do
		local button = self.rowButtons[i]
		self.rowAction[button] = nil
		dgsSetVisible(button, false)
		dgsSetPosition(button, 0, 0, false)
		dgsSetSize(button, 0, 0, false)
	end
end

function Catalog:newRowButton()
	local button
	button = UI.button(0, 0, 1, 1, "", self.pane, function() self:rowClicked(button) end, "ghost")
	return button
end

function Catalog:fitFont(text, width)
	for i = 1, #ROW_SIZES do
		local font = self.font(self.language, ROW_SIZES[i])
		if font and dxGetTextWidth(text, 1, font) <= width then return font end
	end
	return self.font(self.language, ROW_SIZES[#ROW_SIZES])
end

function Catalog:bindRow(button, row, index)
	local language = self.language
	local rtl = self.direction == "rtl"
	local align = rtl and "right" or "left"
	local text, style, isFunction, isGroup = "", "ghost", false, false
	local kind = row.kind
	if kind == "article" then
		text = row.article.title[language] or ""
		if self.activeKind == "article" and self.activeValue == row.id then style = "active" end
	elseif kind == "function" then
		text, isFunction = row.name, true
		if self.activeKind == "function" and self.activeValue == row.lower then style = "active" end
	elseif kind == "group" then
		local info = row.info
		text = (self.expanded[row.key] and "[-] " or "[+] ") .. (info.title[language] or info.key) .. "  " .. info.count
		isGroup = true
	elseif kind == "loading" then
		text = self.texts.loading[language] or ""
	elseif kind == "retry" then
		text, style = self.texts.retryRow[language] or "", "retry"
	else
		text = self.texts.noResults[language] or ""
	end

	local baseX, rowW, indent, pad = px(LAYOUT.rowX), px(LAYOUT.rowW), px(LAYOUT.indent), px(LAYOUT.textPad)
	local width, x = rowW, baseX
	if isFunction then
		width = rowW - indent
		if not rtl then x = baseX + indent end
	end
	local textWidth = width - pad * 2
	local font = self:fitFont(text, textWidth)

	dgsSetVisible(button, true)
	dgsSetPosition(button, x, (index - 1) * px(LAYOUT.rowStep), false)
	dgsSetSize(button, width, px(LAYOUT.rowH), false)
	UI.paint(button, style == "active" and "active" or "ghost")
	dgsSetText(button, text)
	dgsSetFont(button, font)
	dgsSetProperties(button, {
		alignment = { align, "center" },
		textPadding = { pad, 0, false },
		clip = true, wordBreak = false,
	})
	if isGroup then
		dgsSetProperty(button, "textColor", { UI.color.text, UI.color.text, UI.color.text })
	elseif style == "retry" then
		dgsSetProperty(button, "textColor", { UI.color.accent, UI.color.accent, UI.color.accent })
	end
	self.rowAction[button] = row
end

function Catalog:rowClicked(button)
	local row = self.rowAction[button]
	if not row then return end
	local kind = row.kind
	if kind == "article" then
		if self.onOpen then self.onOpen("article", row.id) end
	elseif kind == "function" then
		if self.onOpen then self.onOpen("function", row.name) end
	elseif kind == "group" then
		self.expanded[row.key] = not self.expanded[row.key]
		self:rebuild(false)
	elseif kind == "retry" then
		if self.onRetry then self.onRetry() end
	end
end
