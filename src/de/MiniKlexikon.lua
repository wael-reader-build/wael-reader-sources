-- {"id":771100202,"ver":"1.0.1","libVer":"1.0.0","author":"wael-reader-build"}
-- MiniKlexikon: kostenlose Lesetexte in einfachem Deutsch. Lizenz: CC BY-SA 3.0 DE (Namensnennung, Weitergabe unter gleichen Bedingungen).

local baseURL = "https://miniklexikon.zum.de"
local LETTER_FILTER = 2
local LETTERS = { "A","B","C","D","E","F","G","H","I","J","K","L","M","N","O","P","Q","R","S","T","U","V","W","Z" }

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
	local letter = LETTERS[(data[LETTER_FILTER] or 0) + 1]
	local doc = GETDocument(baseURL .. "/index.php?title=Spezial:Alle_Seiten&from=" .. enc(letter))
	local out = fromAnchors(doc, ".mw-allpages-body li a, ul.mw-allpages-chunk li a")
	if #out == 0 then
		out = fromAnchors(GETDocument(baseURL .. "/index.php?search=" .. enc(letter) .. "&fulltext=1&ns0=1&limit=100"), ".mw-search-result-heading a")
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
		authors = { "MiniKlexikon" },
		description = "Lesetext in einfachem Deutsch aus MiniKlexikon. Lizenz CC BY-SA 3.0 DE, Quelle: " .. baseURL .. "/wiki/" .. link,
		language = "de",
		status = NovelStatus.COMPLETED,
		genres = { "A2" },
		chapters = AsList({ NovelChapter { order = 1, title = title, link = link } }),
	}
end

local function getPassage(link)
	local doc = GETDocument(baseURL .. "/wiki/" .. link)
	local body = doc:selectFirst("#mw-content-text")
	pcall(function() body:select(".mw-editsection, .toc, #toc, .noprint, script, style, .navbox, img, figure"):remove() end)
	local html = "<h1>" .. link:gsub("_", " ") .. "</h1>" .. body:html() ..
		"<hr><p><small>Quelle: " .. baseURL .. "/wiki/" .. link .. " , Lizenz CC BY-SA 3.0 DE, Autoren siehe Versionsgeschichte.</small></p>"
	return html
end

return {
	id = 771100202,
	name = "MiniKlexikon",
	baseURL = baseURL,
	imageURL = "",
	hasSearch = true,
	chapterType = ChapterType.HTML,
	listings = { Listing("Artikel A-Z", false, list) },
	searchFilters = { DropdownFilter(LETTER_FILTER, "Anfangsbuchstabe", LETTERS) },
	parseNovel = parseNovel,
	getPassage = getPassage,
	search = search,
	shrinkURL = function(url) return url:gsub(baseURL, "") end,
	expandURL = function(url) return baseURL .. url end,
}
