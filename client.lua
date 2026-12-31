--[[ /dgswiki 完整手册窗口：四语言切换、目录/搜索、函数页、下载与加载状态。
正文在 document.lua，函数页文本在 functionpage.lua，左侧目录/虚拟列表在 catalog.lua。 ]]

loadstring(exports.lfd_lib:getDgs())()
loadstring(exports.lfd_lib:getLib("ui"))()

local floor = math.floor
local WIDTH, HEIGHT = 980, 604
local SIDEBAR = 280
local HEADER_H = 64
local CONTENT_X, CONTENT_X_RTL = 312, 32
local CONTENT_Y, CONTENT_WIDTH, CONTENT_HEIGHT = 84, 636, 498
local PATH_X, PATH_W, PATH_Y, PATH_H = 312, 280, 24, 32
local PATH_RTL_X = WIDTH - PATH_X - PATH_W
local CLOSE_X, CLOSE_W, CLOSE_Y, CLOSE_H = 920, 36, 17, 32
local CLOSE_RTL_X = WIDTH - CLOSE_X - CLOSE_W
local LANG_W, LANG_H, LANG_Y, LANG_GAP = 70, 30, 17, 2
local LANG_COUNT = 4
local LANG_TOTAL = LANG_COUNT * LANG_W + (LANG_COUNT - 1) * LANG_GAP
local LANG_X = 896 - LANG_TOTAL
local LANG_RTL_X = WIDTH - LANG_X - LANG_TOTAL
local MINT = tocolor(115, 226, 201)

local TEXT = {
	handbook = { "开发手册", "Handbook", "الدليل", "Справочник" },
	placeholder = { "搜索函数、参数或说明", "Search functions or descriptions", "ابحث في الدوال أو الأوصاف", "Поиск функций или описаний" },
	loading = { "正在载入…", "Loading…", "جارٍ التحميل…", "Загрузка…" },
	failed = { "手册数据载入失败", "Could not load the manual data", "تعذّر تحميل بيانات الدليل", "Не удалось загрузить данные справочника" },
	retry = { "重试", "Retry", "إعادة المحاولة", "Повторить" },
	retryRow = { "载入失败，点击重试", "Loading failed, click to retry", "تعذّر التحميل، انقر لإعادة المحاولة", "Ошибка загрузки, нажмите, чтобы повторить" },
	noResults = { "没有匹配的结果", "No matches", "لا توجد نتائج", "Ничего не найдено" },
	notFound = { "找不到这个函数：", "Function not found: ", "لم يتم العثور على الدالة: ", "Функция не найдена: " },
	copy = { "复制", "Copy", "نسخ", "Копировать" },
	copied = { "已复制", "Copied", "تم النسخ", "Скопировано" },
	needDgs4 = { "手册要用 dgs4 才能显示，你现在用的是旧的 dgs", "The manual needs dgs4; you are using the old dgs", "يحتاج الدليل إلى dgs4، وأنت تستخدم dgs القديم", "Справочнику нужен dgs4, а у вас включён старый dgs" },
}
local LANGUAGE_LABELS = { "中文", "English", "العربية", "Русский" }
local LANGUAGE_CODES = { "zh", "en", "ar", "ru" }
local LANGUAGE_FILE = "dgswiki-language.txt"

local FONT_DEFAULT = ":lfd_login/files/fzht.ttf"
local FONT_ARABIC = ":lfd_lang/fonts/ar.ttf"
local FONT_RUSSIAN = ":lfd_lang/fonts/ru.ttf"
local FONT_FILES = { FONT_DEFAULT, FONT_DEFAULT, FONT_ARABIC, FONT_RUSSIAN }

local articleById, articleByIdLower = {}, {}
for i = 1, #WIKI do
	local article = WIKI[i]
	articleById[article.id] = article
	articleByIdLower[article.id:lower()] = article
end

local function readFile(name)
	local handle = fileOpen(name, true)
	if not handle then return nil end
	local size = fileGetSize(handle)
	local text = size > 0 and fileRead(handle, size) or ""
	fileClose(handle)
	return text
end

local function loadManualLanguage()
	if not fileExists(LANGUAGE_FILE) then return nil end
	local text = readFile(LANGUAGE_FILE)
	if not text then return nil end
	text = text:gsub("%s+", "")
	for i = 1, #LANGUAGE_CODES do
		if LANGUAGE_CODES[i] == text then return i end
	end
	return nil
end

local function saveManualLanguage(index)
	local handle = fileCreate(LANGUAGE_FILE)
	if not handle then return false end
	fileWrite(handle, LANGUAGE_CODES[index] or "en")
	fileClose(handle)
	return true
end

local locale = getElementData(localPlayer, "LFD.Language") or "en_us"
local manualLanguage = loadManualLanguage()

local function languageFromLocale(name)
	if name == "zh_chs" or name == "zh_cht" then return 1 end
	if name == "ar_ae" then return 3 end
	if name == "ru_ru" then return 4 end
	return 2
end

local function activeLanguage()
	return manualLanguage or languageFromLocale(locale)
end

-- 每个手册语言用自己的一份字体。中文、英文用默认的 fzht；阿拉伯语、俄语用 lfd_lang 的 ar.ttf / ru.ttf
-- （fzht 虽然也有西里尔字母，但模拟器里字距很难看）。不用 lfd_lib 的当前字体，因为那是
-- “游戏语言”的字体，和手册语言可能不同；lfd_lang 的字体文件会按需 downloadFile。
local fontCache = {}
local fontStates = { [FONT_ARABIC] = "idle", [FONT_RUSSIAN] = "idle" }

local function fontForFile(file, designSize)
	local pixels = math.floor(designSize * UI.scale)
	if pixels < 5 then pixels = 5 end
	local bySize = fontCache[file]
	if not bySize then bySize = {}; fontCache[file] = bySize end
	local font = bySize[pixels]
	if not font then
		font = dxCreateFont(file, pixels)
		if not font then
			local state = fontStates[file]
			if state and state ~= "loading" then
				fontStates[file] = "loading"
				if not downloadFile(file) then fontStates[file] = "failed" end
			end
			font = "default-bold"
		end
		bySize[pixels] = font
	end
	return font
end

local function fontFileReady(file)
	local state = fontStates[file]
	return state == nil or state == "ready"
end

local function fontForLanguage(language, designSize)
	local file = FONT_FILES[language] or FONT_DEFAULT
	if not fontFileReady(file) then file = FONT_DEFAULT end
	return fontForFile(file, designSize)
end

local function requestFont(file)
	local state = fontStates[file]
	if state ~= "idle" and state ~= "failed" then return end		-- 上次下载失败的，换语言时再试一次
	if fileExists(file) then
		fontStates[file] = "ready"
	else
		fontStates[file] = "loading"
		if not downloadFile(file) then fontStates[file] = "failed" end
	end
end

local function requestExtraFonts()
	requestFont(FONT_ARABIC)
	requestFont(FONT_RUSSIAN)
end

local view
local pendingName
local previousInput
local articleSearch
local trackedFonts = {}
local state = { kind = "article", id = "start" }

local data = {
	state = "idle",
	functionsParsed = false, groupsParsed = false,
	functions = nil, groups = nil,
	functionByName = nil, groupInfos = nil, functionSearch = nil,
	functionsReadMs = 0, functionsJsonMs = 0, groupsReadMs = 0, groupsJsonMs = 0, indexMs = 0,
	failed = false, logged = false,
}

local paintContent, navigate, navigateTarget, retryData, applyLanguage, applyFontsOnly, layoutChrome
local updateCatalogState, updateLanguageButtons, repaintContentIfFunction, requestData, finishData
local resolvePendingName, close, create, selectLanguage, openCommandName

local function trackFont(element, size, language)
	trackedFonts[#trackedFonts + 1] = { element = element, size = size, language = language }
	return element
end

local function applyTrackedFonts()
	local current = (view and view.language) or activeLanguage()
	for i = 1, #trackedFonts do
		local item = trackedFonts[i]
		if isElement(item.element) then
			dgsSetFont(item.element, fontForLanguage(item.language or current, item.size))
		end
	end
end

local function buildArticleSearch()
	articleSearch = { {}, {}, {}, {} }
	for language = 1, 4 do
		local rows = articleSearch[language]
		for i = 1, #WIKI do
			local article = WIKI[i]
			local text = article.id .. " " .. article.title[language] .. " " .. article.text[language]
			rows[i] = language == 4 and WikiCatalog.foldCase(text) or text:lower()
		end
	end
end

local function parseFunctionsFile()
	local t0 = os.clock()
	local raw = readFile("functions.json")
	if not raw or raw == "" then return false end
	local t1 = os.clock()
	local ok, list = pcall(fromJSON, raw)
	local t2 = os.clock()
	if not ok or type(list) ~= "table" or type(list[1]) ~= "table" or type(list[1].name) ~= "string" then return false end
	data.functions = list
	data.functionsReadMs = (t1 - t0) * 1000
	data.functionsJsonMs = (t2 - t1) * 1000
	data.functionsParsed = true
	return true
end

local function parseGroupsFile()
	local t0 = os.clock()
	local raw = readFile("groups.json")
	if not raw or raw == "" then return false end
	local t1 = os.clock()
	local ok, list = pcall(fromJSON, raw)
	local t2 = os.clock()
	if not ok or type(list) ~= "table" or type(list[1]) ~= "table" or type(list[1].group) ~= "string" then return false end
	data.groups = list
	data.groupsReadMs = (t1 - t0) * 1000
	data.groupsJsonMs = (t2 - t1) * 1000
	data.groupsParsed = true
	return true
end

local function buildIndices()
	local t0 = os.clock()
	local functions, groups = data.functions, data.groups
	local byName = {}
	for i = 1, #functions do byName[functions[i].name:lower()] = functions[i] end
	local groupInfos, byGroup = {}, {}
	for i = 1, #groups do
		local group = groups[i]
		local info = { key = group.group, title = group.title, functions = {}, count = 0 }
		groupInfos[i], byGroup[group.group] = info, info
	end
	for i = 1, #functions do
		local info = byGroup[functions[i].group]
		if info then
			info.count = info.count + 1
			info.functions[info.count] = i
		end
	end
	data.functionByName, data.groupInfos = byName, groupInfos
	data.functionSearch = data.functionSearch or { {}, {}, {}, {} }
	data.indexMs = (os.clock() - t0) * 1000
end

-- 每种语言的搜索字符串按需建：第一次打开只建当前语言，切到别的语言时再建那一份。
local function ensureFunctionSearch(language)
	local functions = data.functions
	if not functions then return end
	local search = data.functionSearch
	if not search then search = { {}, {}, {}, {} }; data.functionSearch = search end
	local rows = search[language]
	if not rows then rows = {}; search[language] = rows end
	if rows[1] then return end
	local t0 = os.clock()
	for i = 1, #functions do
		local entry = functions[i]
		local parts = { entry.name, entry.text[language] or "" }
		local args = entry.args
		for j = 1, #args do
			local arg = args[j]
			parts[#parts + 1] = arg[1]
			parts[#parts + 1] = arg[4][language] or ""
		end
		local text = table.concat(parts, " ")
		rows[i] = language == 4 and WikiCatalog.foldCase(text) or text:lower()
	end
	data.indexMs = data.indexMs + (os.clock() - t0) * 1000
end

finishData = function()
	if data.state == "ready" then return end
	buildIndices()
	ensureFunctionSearch((view and view.language) or activeLanguage())
	data.state = "ready"
	data.failed = false
	updateCatalogState()
	if not data.logged then
		data.logged = true
		local total = data.functionsReadMs + data.functionsJsonMs + data.indexMs + data.groupsReadMs + data.groupsJsonMs
		exports.lfd_logger:log("info", "dgswiki.load", "手册数据载入用时", {
			ms = floor(total + 0.5), json_ms = floor(data.functionsJsonMs + data.groupsJsonMs + 0.5), index_ms = floor(data.indexMs + 0.5),
		})
	end
	resolvePendingName()
	repaintContentIfFunction()
end

requestData = function()
	if data.state == "ready" or data.state == "loading" then return end
	data.state = "loading"
	data.failed = false
	updateCatalogState()
	repaintContentIfFunction()
	local failed = false
	if not data.functionsParsed then
		local ok = fileExists("functions.json") and parseFunctionsFile()
		if not ok and not downloadFile("functions.json") then failed = true end
	end
	if not data.groupsParsed then
		local ok = fileExists("groups.json") and parseGroupsFile()
		if not ok and not downloadFile("groups.json") then failed = true end
	end
	if data.functionsParsed and data.groupsParsed then
		finishData()
		return
	end
	if failed then
		data.failed = true
		data.state = "failed"
	end
	updateCatalogState()
	repaintContentIfFunction()
end

retryData = function()
	if data.state == "loading" or data.state == "ready" then return end
	requestData()
end

updateCatalogState = function()
	if not view then return end
	if data.state == "ready" then
		if not view.catalogReady then
			view.catalogReady = true
			view.catalog:setFunctions(data.functions, data.functionSearch, data.groupInfos)
		end
	end
	view.catalog:setState(data.state == "idle" and "loading" or data.state)
end

repaintContentIfFunction = function()
	if view and state.kind == "function" then paintContent() end
end

local function afterDataFile()
	if data.state == "ready" then return end
	if data.functionsParsed and data.groupsParsed then
		finishData()
		return
	end
	data.state = data.failed and "failed" or "loading"
	updateCatalogState()
	repaintContentIfFunction()
end

resolvePendingName = function()
	if not pendingName then return end
	local name = pendingName
	pendingName = nil
	local lower = name:lower()
	if data.functionByName and data.functionByName[lower] and view then
		view.catalog:setSearch("")
		navigate("function", lower)
	end
end

paintContent = function()
	if not view then return end
	local language = view.language or activeLanguage()
	local markdown
	if state.kind == "article" then
		local article = articleById[state.id] or articleByIdLower[state.id]
		markdown = article and article.text[language] or ""
	else
		local entry = data.functionByName and data.functionByName[state.name]
		if data.state == "ready" and entry then
			markdown = WikiFunctionPage.markdown(entry, language, function(target)
				local article = articleById[target] or articleByIdLower[tostring(target):lower()]
				return article and article.title[language] or nil
			end)
		elseif data.state == "failed" then
			markdown = TEXT.failed[language] .. "\n\n[" .. TEXT.retry[language] .. "](wiki:retry)"
		elseif data.state == "ready" then
			markdown = TEXT.notFound[language] .. state.name
		else
			markdown = TEXT.loading[language]
		end
	end
	view.doc:setCopyLabels(TEXT.copy[language], TEXT.copied[language])
	view.doc:render(markdown or "", view.direction)
end

navigate = function(kind, value)
	pendingName = nil
	local activeValue
	if kind == "article" then
		local article = articleById[value] or articleByIdLower[tostring(value):lower()]
		if not article then return end
		state = { kind = "article", id = article.id }
		activeValue = article.id
	elseif kind == "function" then
		activeValue = tostring(value):lower()
		state = { kind = "function", name = activeValue }
	else
		return
	end
	if view then
		view.catalog:setActive(state.kind, activeValue)
		paintContent()
	end
end

navigateTarget = function(target)
	target = tostring(target)
	if target == "wiki:retry" then retryData(); return end
	local article = articleById[target] or articleByIdLower[target:lower()]
	if article then navigate("article", article.id); return end
	if data.state == "ready" and data.functionByName then
		local lower = target:lower()
		if data.functionByName[lower] then navigate("function", lower) end
	end
end

openCommandName = function(name)
	local lower = name:lower()
	local article = articleById[lower] or articleByIdLower[lower]
	if article then
		if view then view.catalog:setSearch("") end
		pendingName = nil
		navigate("article", article.id)
		return
	end
	if data.state == "ready" and data.functionByName then
		if data.functionByName[lower] then
			if view then view.catalog:setSearch("") end
			pendingName = nil
			navigate("function", lower)
		else
			pendingName = nil
			if view then view.catalog:setSearch(name) end
		end
		return
	end
	if view then view.catalog:setSearch(name) end
	pendingName = name
end

layoutChrome = function()
	if not view then return end
	local rtl = view.direction == "rtl"
	local align = rtl and "right" or "left"
	UI.place(view.nav, rtl and (WIDTH - SIDEBAR) or 0, 0, SIDEBAR, HEIGHT)
	dgsSetVisible(view.navLeft, not rtl)
	dgsSetVisible(view.navRight, rtl)
	UI.place(view.path, rtl and PATH_RTL_X or PATH_X, PATH_Y, PATH_W, PATH_H)
	dgsSetProperty(view.path, "alignment", { align, "center" })
	UI.place(view.close, rtl and CLOSE_RTL_X or CLOSE_X, CLOSE_Y, CLOSE_W, CLOSE_H)
	local langX = rtl and LANG_RTL_X or LANG_X
	for i = 1, LANG_COUNT do
		UI.place(view.languageButtons[i], langX + (i - 1) * (LANG_W + LANG_GAP), LANG_Y, LANG_W, LANG_H)
	end
	UI.place(view.headerLine, rtl and 0 or SIDEBAR, HEADER_H, WIDTH - SIDEBAR, 1)
	dgsSetProperty(view.title, "alignment", { align, "center" })
	view.doc:setPosition(rtl and CONTENT_X_RTL or CONTENT_X, CONTENT_Y)
end

updateLanguageButtons = function()
	if not view then return end
	for i = 1, LANG_COUNT do
		UI.paint(view.languageButtons[i], i == view.language and "active" or "ghost")
	end
end

applyFontsOnly = function()
	if not view then return end
	applyTrackedFonts()
	updateLanguageButtons()
	view.catalog:refreshFonts()
end

applyLanguage = function()
	if not view then return end
	local language = activeLanguage()
	view.language = language
	view.direction = language == 3 and "rtl" or "ltr"
	if data.state == "ready" then ensureFunctionSearch(language) end
	requestExtraFonts()
	layoutChrome()
	applyTrackedFonts()
	updateLanguageButtons()
	dgsSetText(view.path, "DGS 4    /    " .. TEXT.handbook[language])
	view.catalog:setLanguage(language, view.direction)
	paintContent()
end

close = function()
	if not view or not view.open then return end
	view.open = false
	pendingName = nil
	if isElement(view.root) then dgsSetVisible(view.root, false) end
	showCursor(false)
	if guiGetInputMode() == "no_binds_when_editing" then guiSetInputMode(previousInput) end
end

create = function()
	local sw, sh = guiGetScreenSize()
	UI.scale = math.min(math.max(1, sh / 1080), sw / 1024, sh / 660)
	trackedFonts = {}
	requestExtraFonts()
	if not articleSearch then buildArticleSearch() end
	local language = activeLanguage()
	local direction = language == 3 and "rtl" or "ltr"

	local frame = UI.box((sw / UI.scale - WIDTH) / 2, (sh / UI.scale - HEIGHT) / 2, WIDTH, HEIGHT, nil, UI.color.panel, 12)
	dgsSetVisible(frame, false)
	dgsAddMoveHandler(frame, 0, 0, 1, 60 * UI.scale, true, true, true, false)
	local nav = UI.box(0, 0, SIDEBAR, HEIGHT, frame, UI.color.none, 0)
	local navLeft = UI.box(0, 0, SIDEBAR, HEIGHT, nav, tocolor(0, 0, 0, 68), { 12, 0, 0, 12 })
	local navRight = UI.box(0, 0, SIDEBAR, HEIGHT, nav, tocolor(0, 0, 0, 68), { 0, 12, 12, 0 })
	local title = trackFont(UI.label(20, 18, 240, 32, "DGS  /  WIKI", nav, 15, MINT), 15)

	view = {
		root = frame, nav = nav, navLeft = navLeft, navRight = navRight, title = title,
		open = false, language = language, direction = direction, languageButtons = {},
	}

	view.path = trackFont(UI.label(PATH_X, PATH_Y, PATH_W, PATH_H, "", frame, 10, UI.color.subtle), 10)
	view.close = trackFont(UI.button(CLOSE_X, CLOSE_Y, CLOSE_W, CLOSE_H, "×", frame, close, "ghost"), 12)
	dgsSetProperty(view.close, "alignment", { "center", "center" })
	for i = 1, LANG_COUNT do
		local index = i
		local button = UI.button(0, LANG_Y, LANG_W, LANG_H, LANGUAGE_LABELS[i], frame, function() selectLanguage(index) end, "ghost")
		dgsSetProperties(button, { alignment = { "center", "center" }, textPadding = { 0, 0, false } })
		trackFont(button, 9, i)
		view.languageButtons[i] = button
	end
	view.headerLine = UI.box(SIDEBAR, HEADER_H, WIDTH - SIDEBAR, 1, frame, UI.color.line, 0)

	view.catalog = WikiCatalog.create(nav, {
		font = function(lang, size) return fontForLanguage(lang, size) end,
		articles = WIKI,
		articleSearch = articleSearch,
		language = language,
		direction = direction,
		texts = { placeholder = TEXT.placeholder, loading = TEXT.loading, retryRow = TEXT.retryRow, noResults = TEXT.noResults },
		onOpen = function(kind, value) navigate(kind, value) end,
		onRetry = function() retryData() end,
		onSearchInput = function() pendingName = nil end,
	})
	view.doc = WikiDocument.create(frame, CONTENT_X, CONTENT_Y, CONTENT_WIDTH, CONTENT_HEIGHT, {
		onLink = function(target) navigateTarget(target) end,
		font = function(size) return fontForLanguage((view and view.language) or activeLanguage(), size) end,
	})
	view.catalogReady = false
	view.catalog:setActive(state.kind, state.kind == "article" and state.id or state.name)

	addEventHandler("onClientElementDestroy", frame, function()
		if source == frame and view and view.root == frame then
			close()
			view = nil
			trackedFonts = {}
		end
	end)

	applyLanguage()
	updateCatalogState()
end

selectLanguage = function(index)
	if index < 1 or index > LANG_COUNT then return end
	manualLanguage = index
	saveManualLanguage(index)
	if not view then return end
	requestExtraFonts()
	if view.language ~= index then
		applyLanguage()
	else
		applyFontsOnly()
	end
end

local function showWindow()
	if not view or view.open then return end
	previousInput = guiGetInputMode()
	guiSetInputMode("no_binds_when_editing")
	view.open = true
	showCursor(true)
	dgsSetVisible(view.root, true)
	dgsBringToFront(view.root)
end

addCommandHandler("dgswiki", function(_, ...)
	local name
	if select("#", ...) > 0 then
		name = table.concat({ ... }, " ")
		if name == "" then name = nil end
	end
	if view and view.open and not name then return close() end
	if not dgsImportHead then return end
	locale = getElementData(localPlayer, "LFD.Language") or locale
	if dgsImportHead.dgsName ~= "dgs" then return outputChatBox(TEXT.needDgs4[activeLanguage()], 255, 200, 0) end
	if not view then create() end
	if not view.open then showWindow() end
	if not manualLanguage then
		local language = activeLanguage()
		if view.language ~= language then applyLanguage() end
	end
	if name then openCommandName(name) end
	if data.state == "idle" then requestData() end
end)

addEventHandler("onClientKey", root, function(key, down)
	if key == "escape" and down and view and view.open then
		cancelEvent()
		close()
	end
end)

-- downloadFile 跨资源时，事件发在拥有文件的那个资源的根元素上（自己的 json 发在本资源根元素，
-- lfd_lang 的字体发在 lfd_lang 根元素）。事件会向父元素冒泡，所以统一在 root 上听；
-- json 只认自己资源发的，字体不限制（lfd_lang 自己下的字体也能直接用）。
local function onFileDownloadComplete(file, success)
	if type(file) ~= "string" then return end
	if file == "functions.json" then
		if source ~= resourceRoot then return end
		if data.functionsParsed or data.state == "ready" then return end
		if success then
			if not parseFunctionsFile() then data.failed = true end
		else
			data.failed = true
		end
		afterDataFile()
	elseif file == "groups.json" then
		if source ~= resourceRoot then return end
		if data.groupsParsed or data.state == "ready" then return end
		if success then
			if not parseGroupsFile() then data.failed = true end
		else
			data.failed = true
		end
		afterDataFile()
	else
		local fontFile
		if file:match("ar%.ttf$") then fontFile = FONT_ARABIC elseif file:match("ru%.ttf$") then fontFile = FONT_RUSSIAN end
		if not fontFile then return end
		if success then
			fontStates[fontFile] = "ready"
			fontCache[fontFile] = nil
		else
			fontStates[fontFile] = "failed"
		end
		if view then
			applyFontsOnly()
			if FONT_FILES[view.language] == fontFile then paintContent() end
		end
	end
end
addEventHandler("onClientFileDownloadComplete", root, onFileDownloadComplete)

-- lfd_lang 先发切换事件，再写 LFD.Language，当前帧以事件给出的语言为准。
addEventHandler("onClientLFDLanguageChange", root, function(name)
	locale = name
	if not view then return end
	if not manualLanguage and view.language ~= languageFromLocale(name) then
		applyLanguage()
	else
		applyFontsOnly()
	end
end)

addEventHandler("onClientResourceStop", resourceRoot, close)
