-- {"id":771100201,"ver":"1.0.0","libVer":"1.0.0","author":"wael-reader-build"}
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

local function getPassage(id)
	local doc = GETDocument(bookURL(id))
	local body = doc:selectFirst("body")
	pcall(function() body:select("#pg-header, #pg-footer, section.pg-boilerplate, .pgheader, .pgfooter"):remove() end)
	pcall(function() body:select("script, style"):remove() end)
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
