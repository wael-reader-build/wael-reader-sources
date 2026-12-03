-- {"id":771100201,"ver":"1.0.2","libVer":"1.0.0","author":"wael-reader-build"}
-- Deutsche Klassiker (gemeinfrei) von Project Gutenberg. Nur gemeinfreie Texte.

local baseURL = "https://www.gutenberg.org"

-- id, Titel, Autor, Niveau (Leseschwierigkeit), Kurzbeschreibung
local CATALOG = {
	{ "17161", "Max und Moritz", "Wilhelm Busch", "A2", "Bildergeschichte in Versen, kurz und einfach" },
	{ "9375", "Ausgewählte Fabeln", "Gotthold Ephraim Lessing", "B1", "Kurze Fabeln mit Moral" },
	{ "20050", "Märchen der Gebrüder Grimm 1", "Jacob und Wilhelm Grimm", "B1", "Bekannte Volksmärchen" },
	{ "19163", "Märchen für Kinder", "Hans Christian Andersen", "B1", "Kurze Märchen" },
	{ "64522", "Märchen", "Hermann Hesse", "B1", "Kurze Märchen und Erzählungen" },
	{ "7500", "Heidis Lehr- und Wanderjahre", "Johanna Spyri", "B1", "Kinderroman, klare Sprache" },
	{ "35312", "Aus dem Leben eines Taugenichts", "Joseph von Eichendorff", "B2", "Romantische Novelle" },
	{ "21141", "Kleider machen Leute", "Gottfried Keller", "B2", "Novelle mit Humor" },
	{ "22367", "Die Verwandlung", "Franz Kafka", "B2", "Erzählung" },
	{ "23313", "Tonio Kröger", "Thomas Mann", "C1", "Novelle" },
	{ "74008", "Der Schimmelreiter", "Theodor Storm", "C1", "Novelle" },
	{ "2407", "Die Leiden des jungen Werther (Band 1)", "Johann Wolfgang von Goethe", "C1", "Briefroman" },
	{ "2320", "Faust: Der Tragödie erster Teil", "Johann Wolfgang von Goethe", "C1", "Drama" },
	{ "7205", "Also sprach Zarathustra", "Friedrich Nietzsche", "C2", "Philosophische Dichtung" },
	-- Alte deutsche Uebersetzungen gemeinfreier Weltliteratur (laut Project Gutenberg gemeinfrei)
	{ "14221", "Aladdin und die Wunderlampe (Ludwig Fulda)", "Tausendundeine Nacht", "B1", "Uebersetzung, Maerchen" },
	{ "19778", "Alice's Abenteuer im Wunderland (Uebersetzung)", "Lewis Carroll", "B2", "Uebersetzung aus dem Englischen" },
	{ "60344", "Robinson Crusoe's Reisen (Uebersetzung)", "Daniel Defoe", "B2", "Uebersetzung aus dem Englischen" },
	{ "50887", "Ligeia und andere Novellen (Uebersetzung)", "Edgar Allan Poe", "C1", "Uebersetzung aus dem Englischen" },
	{ "44238", "Das Bildnis des Dorian Gray (Uebersetzung)", "Oscar Wilde", "C1", "Uebersetzung aus dem Englischen" },
	{ "7276", "Hamlet, Prinz von Daennemark (Uebersetzung)", "William Shakespeare", "C1", "Drama in deutscher Uebersetzung" },
	{ "53731", "Der persische Orden und andere Grotesken (Uebersetzung)", "Anton Tschechow", "C1", "Uebersetzung aus dem Russischen" },
	{ "58238", "Raskolnikoff (Schuld und Suehne, Uebersetzung)", "Fjodor Dostojewski", "C1", "Uebersetzung aus dem Russischen" },
	{ "44956", "Anna Karenina, 1. Band (Uebersetzung)", "Leo Tolstoi", "C1", "Uebersetzung aus dem Russischen" },
	{ "44957", "Anna Karenina, 2. Band (Uebersetzung)", "Leo Tolstoi", "C1", "Uebersetzung aus dem Russischen" },
}

local LEVEL_FILTER = 2
local LEVEL_VALUES = { "Alle", "A2", "B1", "B2", "C1", "C2" }

local function cover(id)
	return baseURL .. "/cache/epub/" .. id .. "/pg" .. id .. ".cover.medium.jpg"
end

local function bookURL(id)
	return baseURL .. "/cache/epub/" .. id .. "/pg" .. id .. "-images.html"
end

local function toNovel(e)
	return Novel {
		title = e[2] .. " (" .. e[4] .. ")",
		link = e[1],
		imageURL = cover(e[1]),
	}
end

local function list(data)
	local out = {}
	local lv = data[LEVEL_FILTER]
	local want = (lv ~= nil and lv > 0) and LEVEL_VALUES[lv + 1] or nil
	for _, e in ipairs(CATALOG) do
		if want == nil or e[4] == want then
			out[#out + 1] = toNovel(e)
		end
	end
	return out
end

local function search(data)
	local q = string.lower(data[QUERY] or "")
	local out = {}
	for _, e in ipairs(CATALOG) do
		local hay = string.lower(e[2] .. " " .. e[3] .. " " .. e[4])
		if q == "" or string.find(hay, q, 1, true) then
			out[#out + 1] = toNovel(e)
		end
	end
	return out
end

local function parseNovel(id)
	local e
	for _, x in ipairs(CATALOG) do
		if x[1] == id then e = x end
	end
	e = e or { id, "Buch " .. id, "", "", "" }
	return NovelInfo {
		title = e[2],
		authors = { e[3] },
		description = e[5] .. ". Niveau ca. " .. e[4] .. ". Gemeinfreier Text von Project Gutenberg.",
		imageURL = cover(id),
		language = "de",
		status = NovelStatus.COMPLETED,
		genres = { "Klassiker", e[4] },
		chapters = AsList({
			NovelChapter {
				order = 1,
				title = e[2],
				link = id,
			}
		}),
	}
end

local function esc(t)
	t = t:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
	return t
end

local function textToHtml(raw)
	raw = raw:gsub("\r\n", "\n"):gsub("^\239\187\191", "")
	local startPos = raw:find("%*%*%* ?START OF[^\n]*\n")
	if startPos then
		local _, e = raw:find("%*%*%* ?START OF[^\n]*\n", startPos)
		raw = raw:sub(e + 1)
	end
	local endPos = raw:find("%*%*%* ?END OF")
	if endPos then raw = raw:sub(1, endPos - 1) end
	local out = {}
	for para in (raw .. "\n\n"):gmatch("(.-)\n%s*\n") do
		para = para:gsub("^%s+", ""):gsub("%s+$", "")
		if #para > 0 then
			out[#out + 1] = "<p>" .. esc(para):gsub("\n", " ") .. "</p>"
		end
	end
	return table.concat(out, "\n")
end

local function fetchText(url)
	local res = Request(GET(url))
	return res:body():string()
end

local function getPassage(id)
	local urls = {
		baseURL .. "/cache/epub/" .. id .. "/pg" .. id .. ".txt",
		baseURL .. "/ebooks/" .. id .. ".txt.utf-8",
		baseURL .. "/files/" .. id .. "/" .. id .. "-0.txt",
	}
	for _, u in ipairs(urls) do
		local ok, raw = pcall(fetchText, u)
		if ok and raw and #raw > 500 and not raw:find("<html", 1, true) then
			return textToHtml(raw)
		end
	end
	-- last resort: the HTML edition
	local doc = GETDocument(bookURL(id))
	local body = doc:selectFirst("body")
	pcall(function() body:select("#pg-header, #pg-footer, section.pg-boilerplate, script, style, img"):remove() end)
	return pageOfElem(body, true)
end

return {
	id = 771100201,
	name = "Deutsche Klassiker",
	baseURL = baseURL,
	imageURL = baseURL .. "/gutenberg/favicon.ico",
	hasSearch = true,
	chapterType = ChapterType.HTML,
	listings = { Listing("Alle", false, list) },
	searchFilters = { DropdownFilter(LEVEL_FILTER, "Niveau", LEVEL_VALUES) },
	parseNovel = parseNovel,
	getPassage = getPassage,
	search = search,
	shrinkURL = function(url) return url:gsub(baseURL, "") end,
	expandURL = function(url) return baseURL .. url end,
}
