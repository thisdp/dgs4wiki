--[[ 把 functions.json 的一条记录拼成和文章一样的 Markdown 文本，再交给 document.lua。
没有单独的函数页界面代码；界面只认这段文字。 ]]

WikiFunctionPage = {}

local TEXT = {
	parameters = { "参数", "Parameters", "المعاملات", "Параметры" },
	name = { "名称", "Name", "الاسم", "Имя" },
	type = { "类型", "Type", "النوع", "Тип" },
	default = { "默认值", "Default", "القيمة الافتراضية", "По умолчанию" },
	description = { "说明", "Description", "الوصف", "Описание" },
	returns = { "返回值", "Returns", "القيم المرجعة", "Возвращаемые значения" },
	notes = { "注意", "Notes", "ملاحظات", "Примечания" },
	example = { "示例", "Example", "مثال", "Пример" },
	related = { "相关函数", "Related functions", "الدوال ذات الصلة", "Связанные функции" },
	required = { "必填", "required", "مطلوب", "обязательный" },
}

local function cell(text)
	return (text:gsub("|", "\\|"))
end

-- entry: functions.json 的一条；lang: 1 中文 / 2 英文 / 3 阿拉伯语 / 4 俄语；
-- articleTitle(target): 链接目标是文章编号时返回该语言的文章标题，函数名返回 nil。
function WikiFunctionPage.markdown(entry, lang, articleTitle)
	local out = {}
	local function add(line) out[#out + 1] = line end

	add("# " .. entry.name)
	add("")
	add("`" .. entry.syntax .. "`")
	add("")
	add(entry.text[lang] or "")

	if #entry.args > 0 then
		add("")
		add("## " .. TEXT.parameters[lang])
		add("")
		add("| " .. TEXT.name[lang] .. " | " .. TEXT.type[lang] .. " | " .. TEXT.default[lang] .. " | " .. TEXT.description[lang] .. " |")
		add("| --- | --- | --- | --- |")
		for i = 1, #entry.args do
			local arg = entry.args[i]
			local argType = arg[2]
			local typeText = argType == "color" and "[color](color)" or ("`" .. argType .. "`")
			local default = arg[3]
			local defaultText = default ~= "" and ("`" .. default .. "`") or TEXT.required[lang]
			add("| `" .. arg[1] .. "` | " .. typeText .. " | " .. defaultText .. " | " .. cell(arg[4][lang] or "") .. " |")
		end
	end

	if (entry.returns[lang] or "") ~= "" then
		add("")
		add("## " .. TEXT.returns[lang])
		add("")
		add(entry.returns[lang])
	end

	if (entry.note[lang] or "") ~= "" then
		add("")
		add("## " .. TEXT.notes[lang])
		add("")
		add(entry.note[lang])
	end

	if (entry.code or "") ~= "" then
		add("")
		add("## " .. TEXT.example[lang])
		add("")
		add("```lua")
		add(entry.code)
		add("```")
	end

	if #entry.links > 0 then
		add("")
		add("## " .. TEXT.related[lang])
		add("")
		for i = 1, #entry.links do
			local target = entry.links[i]
			local title = articleTitle and articleTitle(target) or nil
			add("- [" .. (title or target) .. "](" .. target .. ")")
		end
	end

	return table.concat(out, "\n")
end
