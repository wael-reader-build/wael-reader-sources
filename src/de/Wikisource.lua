-- {"id":771100204,"ver":"1.0.1","libVer":"1.0.0","author":"wael-reader-build"}
-- Wikisource: gemeinfreie deutsche Texte. Lizenz: gemeinfreie Texte, Wikisource-Inhalte CC BY-SA 4.0.

local baseURL = "https://de.wikisource.org"
local LETTER_FILTER = 2
local LETTERS = { "Märchen", "Sagen", "Fabeln", "Novellen", "Erzählungen", "Gedichte", "Dramen", "Romane" }

local function enc(s)
	return (s:gsub("[^%w%-_%.~]", function(c) return string.format("%%%02X", string.byte(c)) end))
end

local function wikiLink(a)
	local href = a:attr("href") or ""
	local t = href:match("/wiki/(.+)$")
	return t
end

local function titleOf(a)
	return a:attr("title") or a:text()
end

local function fromAnchors(doc, sel)
	local out = {}
	local items = doc:select(sel)
	for i = 0, items:size() - 1 do
		local a = items:get(i)
		local l = wikiLink(a)
		if l ~= nil and not l:find(":") then
			out[#out + 1] = Novel { title = titleOf(a), link = l, imageURL = "" }
		end
	end
	return out
end

local function list(data)
	local cat = LETTERS[(data[LETTER_FILTER] or 0) + 1]
	local doc = GETDocument(baseURL .. "/wiki/Kategorie:" .. enc(cat))
	local out = fromAnchors(doc, "#mw-pages li a")
	if #out == 0 then
		out = fromAnchors(GETDocument(baseURL .. "/index.php?search=" .. enc(cat) .. "&fulltext=1&ns0=1&limit=50"), ".mw-search-result-heading a")
	end
	return out
end

local function search(data)
	local doc = GETDocument(baseURL .. "/index.php?search=" .. enc(data[QUERY]) .. "&fulltext=1&ns0=1")
	return fromAnchors(doc, ".mw-search-result-heading a")
end

local function parseNovel(link)
	local title = link:gsub("_", " ")
	return NovelInfo {
		title = title,
		authors = { "Wikisource" },
		description = "Lesetext in einfachem Deutsch aus Wikisource. Lizenz CC BY-SA 4.0 / gemeinfrei, Quelle: " .. baseURL .. "/wiki/" .. link,
		language = "de",
		status = NovelStatus.COMPLETED,
		genres = { "Wikisource" },
		chapters = AsList({ NovelChapter { order = 1, title = title, link = link } }),
	}
end

local function getPassage(link)
	local doc = GETDocument(baseURL .. "/wiki/" .. link)
	local body = doc:selectFirst("#mw-content-text .mw-parser-output")
	pcall(function() body:select(".mw-editsection, .toc, #toc, .noprint, script, style, .navbox, img, figure, .ws-noexport, .mw-empty-elt"):remove() end)
	local html = "<h1>" .. link:gsub("_", " ") .. "</h1>" .. body:html() ..
		"<hr><p><small>Quelle: " .. baseURL .. "/wiki/" .. link .. " , Lizenz CC BY-SA 4.0 / gemeinfrei, Autoren siehe Versionsgeschichte.</small></p>"
	return html
end

return {
	id = 771100204,
	name = "Wikisource",
	baseURL = baseURL,
	imageURL = "",
	hasSearch = true,
	chapterType = ChapterType.HTML,
	listings = { Listing("Kategorien", false, list) },
	searchFilters = { DropdownFilter(LETTER_FILTER, "Kategorie", LETTERS) },
	parseNovel = parseNovel,
	getPassage = getPassage,
	search = search,
	shrinkURL = function(url) return url:gsub(baseURL, "") end,
	expandURL = function(url) return baseURL .. url end,
}
