--[[
    SlimeUI 2.0.0
    Roblox UI library with two looks: Slime and Tech.
    https://github.com/SlimexDev/SlimeUI

    local SlimeUI = loadstring(game:HttpGet("<raw link to dist/SlimeUI2.lua>"))()
    local Window = SlimeUI:CreateWindow({ Title = "My Hub", Style = "Slime" })  -- or Style = "Tech"
]]

-- >>> Core.lua
---------------------------------------------------------------------
-- Core: library table, services, fonts, shared colours
---------------------------------------------------------------------
local SlimeUI = {
    Version = "2.0.0",
    Author = "SlimexDev",
    Repository = "https://github.com/SlimexDev/SlimeUI",
    Folder = "SlimeUI",
    Flags = {},
    Options = {},
    KeyInfo = nil,
}

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local Lighting = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer

local env = (typeof(getgenv) == "function" and getgenv()) or _G
local NSK = NumberSequenceKeypoint.new
local CSK = ColorSequenceKeypoint.new
local RGB = Color3.fromRGB

local W_REG, W_MED, W_SEMI, W_BOLD =
    Enum.FontWeight.Regular, Enum.FontWeight.Medium, Enum.FontWeight.SemiBold, Enum.FontWeight.Bold
local FONT_BODY = "rbxasset://fonts/families/BuilderSans.json"
local FONT_ROUND = "rbxasset://fonts/families/FredokaOne.json"
local FONT_MONO = "rbxasset://fonts/families/RobotoMono.json"

-- Font for a kind of text: "body", "round" (Slime titles), "mono" (Tech labels)
local function F(weight, family)
    return Font.new(family or FONT_BODY, weight or W_REG)
end

local WHITE = Color3.new(1, 1, 1)
local BLACK = Color3.new(0, 0, 0)
local RED = RGB(255, 92, 92)
local AMBER = RGB(255, 194, 61)

-- >>> Icons.lua
---------------------------------------------------------------------
-- Icons (Lucide)
---------------------------------------------------------------------
local IconIds = {
    ["accessibility"]=10709751939,["activity"]=10709752035,["air-vent"]=10709752131,["airplay"]=10709752254,["alarm-check"]=10709752405,["alarm-clock"]=10709752630,
    ["alarm-clock-off"]=10709752508,["alarm-minus"]=10709752732,["alarm-plus"]=10709752825,["album"]=10709752906,["alert-circle"]=10709752996,["alert-octagon"]=10709753064,
    ["alert-triangle"]=10709753149,["align-center"]=10709753570,["align-center-horizontal"]=10709753272,["align-center-vertical"]=10709753421,["align-end-horizontal"]=10709753692,["align-end-vertical"]=10709753808,
    ["align-horizontal-distribute-center"]=10747779791,["align-horizontal-distribute-end"]=10747784534,["align-horizontal-distribute-start"]=10709754118,["align-horizontal-justify-center"]=10709754204,["align-horizontal-justify-end"]=10709754317,["align-horizontal-justify-start"]=10709754436,
    ["align-horizontal-space-around"]=10709754590,["align-horizontal-space-between"]=10709754749,["align-justify"]=10709759610,["align-left"]=10709759764,["align-right"]=10709759895,["align-start-horizontal"]=10709760051,
    ["align-start-vertical"]=10709760244,["align-vertical-distribute-center"]=10709760351,["align-vertical-distribute-end"]=10709760434,["align-vertical-distribute-start"]=10709760612,["align-vertical-justify-center"]=10709760814,["align-vertical-justify-end"]=10709761003,
    ["align-vertical-justify-start"]=10709761176,["align-vertical-space-around"]=10709761324,["align-vertical-space-between"]=10709761434,["anchor"]=10709761530,["angry"]=10709761629,["annoyed"]=10709761722,
    ["aperture"]=10709761813,["apple"]=10709761889,["archive"]=10709762233,["archive-restore"]=10709762058,["armchair"]=10709762327,["arrow-big-down"]=10747796644,
    ["arrow-big-left"]=10709762574,["arrow-big-right"]=10709762727,["arrow-big-up"]=10709762879,["arrow-down"]=10709767827,["arrow-down-circle"]=10709763034,["arrow-down-left"]=10709767656,
    ["arrow-down-right"]=10709767750,["arrow-left"]=10709768114,["arrow-left-circle"]=10709767936,["arrow-left-right"]=10709768019,["arrow-right"]=10709768347,["arrow-right-circle"]=10709768226,
    ["arrow-up"]=10709768939,["arrow-up-circle"]=10709768432,["arrow-up-down"]=10709768538,["arrow-up-left"]=10709768661,["arrow-up-right"]=10709768787,["asterisk"]=10709769095,
    ["at-sign"]=10709769286,["award"]=10709769406,["axe"]=10709769508,["axis-3d"]=10709769598,["baby"]=10709769732,["backpack"]=10709769841,
    ["baggage-claim"]=10709769935,["banana"]=10709770005,["banknote"]=10709770178,["bar-chart"]=10709773755,["bar-chart-2"]=10709770317,["bar-chart-3"]=10709770431,
    ["bar-chart-4"]=10709770560,["bar-chart-horizontal"]=10709773669,["barcode"]=10747360675,["baseline"]=10709773863,["bath"]=10709773963,["battery"]=10709774640,
    ["battery-charging"]=10709774068,["battery-full"]=10709774206,["battery-low"]=10709774370,["battery-medium"]=10709774513,["beaker"]=10709774756,["bed"]=10709775036,
    ["bed-double"]=10709774864,["bed-single"]=10709774968,["beer"]=10709775167,["bell"]=10709775704,["bell-minus"]=10709775241,["bell-off"]=10709775320,
    ["bell-plus"]=10709775448,["bell-ring"]=10709775560,["bike"]=10709775894,["binary"]=10709776050,["bitcoin"]=10709776126,["bluetooth"]=10709776655,
    ["bluetooth-connected"]=10709776240,["bluetooth-off"]=10709776344,["bluetooth-searching"]=10709776501,["bold"]=10747813908,["bomb"]=10709781460,["bone"]=10709781605,
    ["book"]=10709781824,["book-open"]=10709781717,["bookmark"]=10709782154,["bookmark-minus"]=10709781919,["bookmark-plus"]=10709782044,["bot"]=10709782230,
    ["box"]=10709782497,["box-select"]=10709782342,["boxes"]=10709782582,["briefcase"]=10709782662,["brush"]=10709782758,["bug"]=10709782845,
    ["building"]=10709783051,["building-2"]=10709782939,["bus"]=10709783137,["cake"]=10709783217,["calculator"]=10709783311,["calendar"]=10709789505,
    ["calendar-check"]=10709783474,["calendar-check-2"]=10709783392,["calendar-clock"]=10709783577,["calendar-days"]=10709783673,["calendar-heart"]=10709783835,["calendar-minus"]=10709783959,
    ["calendar-off"]=10709788784,["calendar-plus"]=10709788937,["calendar-range"]=10709789053,["calendar-search"]=10709789200,["calendar-x"]=10709789407,["calendar-x-2"]=10709789329,
    ["camera"]=10709789686,["camera-off"]=10747822677,["car"]=10709789810,["carrot"]=10709789960,["cast"]=10709790097,["charge"]=10709790202,
    ["check"]=10709790644,["check-circle"]=10709790387,["check-circle-2"]=10709790298,["check-square"]=10709790537,["chef-hat"]=10709790757,["cherry"]=10709790875,
    ["chevron-down"]=10709790948,["chevron-first"]=10709791015,["chevron-last"]=10709791130,["chevron-left"]=10709791281,["chevron-right"]=10709791437,["chevron-up"]=10709791523,
    ["chevrons-down"]=10709796864,["chevrons-down-up"]=10709791632,["chevrons-left"]=10709797151,["chevrons-left-right"]=10709797006,["chevrons-right"]=10709797382,["chevrons-right-left"]=10709797274,
    ["chevrons-up"]=10709797622,["chevrons-up-down"]=10709797508,["chrome"]=10709797725,["circle"]=10709798174,["circle-dot"]=10709797837,["circle-ellipsis"]=10709797985,
    ["circle-slashed"]=10709798100,["citrus"]=10709798276,["clapperboard"]=10709798350,["clipboard"]=10709799288,["clipboard-check"]=10709798443,["clipboard-copy"]=10709798574,
    ["clipboard-edit"]=10709798682,["clipboard-list"]=10709798792,["clipboard-signature"]=10709798890,["clipboard-type"]=10709798999,["clipboard-x"]=10709799124,["clock"]=10709805144,
    ["clock-1"]=10709799535,["clock-10"]=10709799718,["clock-11"]=10709799818,["clock-12"]=10709799962,["clock-2"]=10709803876,["clock-3"]=10709803989,
    ["clock-4"]=10709804164,["clock-5"]=10709804291,["clock-6"]=10709804435,["clock-7"]=10709804599,["clock-8"]=10709804784,["clock-9"]=10709804996,
    ["cloud"]=10709806740,["cloud-cog"]=10709805262,["cloud-drizzle"]=10709805371,["cloud-fog"]=10709805477,["cloud-hail"]=10709805596,["cloud-lightning"]=10709805727,
    ["cloud-moon"]=10709805942,["cloud-moon-rain"]=10709805838,["cloud-off"]=10709806060,["cloud-rain"]=10709806277,["cloud-rain-wind"]=10709806166,["cloud-snow"]=10709806374,
    ["cloud-sun"]=10709806631,["cloud-sun-rain"]=10709806475,["cloudy"]=10709806859,["clover"]=10709806995,["code"]=10709810463,["code-2"]=10709807111,
    ["codepen"]=10709810534,["codesandbox"]=10709810676,["coffee"]=10709810814,["cog"]=10709810948,["coins"]=10709811110,["columns"]=10709811261,
    ["command"]=10709811365,["compass"]=10709811445,["component"]=10709811595,["concierge-bell"]=10709811706,["connection"]=10747361219,["contact"]=10709811834,
    ["contrast"]=10709811939,["cookie"]=10709812067,["copy"]=10709812159,["copyleft"]=10709812251,["copyright"]=10709812311,["corner-down-left"]=10709812396,
    ["corner-down-right"]=10709812485,["corner-left-down"]=10709812632,["corner-left-up"]=10709812784,["corner-right-down"]=10709812939,["corner-right-up"]=10709813094,["corner-up-left"]=10709813185,
    ["corner-up-right"]=10709813281,["cpu"]=10709813383,["croissant"]=10709818125,["crop"]=10709818245,["cross"]=10709818399,["crosshair"]=10709818534,
    ["crown"]=10709818626,["cup-soda"]=10709818763,["curly-braces"]=10709818847,["currency"]=10709818931,["database"]=10709818996,["delete"]=10709819059,
    ["diamond"]=10709819149,["dice-1"]=10709819266,["dice-2"]=10709819361,["dice-3"]=10709819508,["dice-4"]=10709819670,["dice-5"]=10709819801,
    ["dice-6"]=10709819896,["dices"]=10723343321,["diff"]=10723343416,["disc"]=10723343537,["divide"]=10723343805,["divide-circle"]=10723343636,
    ["divide-square"]=10723343737,["dollar-sign"]=10723343958,["download"]=10723344270,["download-cloud"]=10723344088,["droplet"]=10723344432,["droplets"]=10734883356,
    ["drumstick"]=10723344737,["edit"]=10734883598,["edit-2"]=10723344885,["edit-3"]=10723345088,["egg"]=10723345518,["egg-fried"]=10723345347,
    ["electricity"]=10723345749,["electricity-off"]=10723345643,["equal"]=10723345990,["equal-not"]=10723345866,["eraser"]=10723346158,["euro"]=10723346372,
    ["expand"]=10723346553,["external-link"]=10723346684,["eye"]=10723346959,["eye-off"]=10723346871,["factory"]=10723347051,["fan"]=10723354359,
    ["fast-forward"]=10723354521,["feather"]=10723354671,["figma"]=10723354801,["file"]=10723374641,["file-archive"]=10723354921,["file-audio"]=10723355148,
    ["file-audio-2"]=10723355026,["file-axis-3d"]=10723355272,["file-badge"]=10723355622,["file-badge-2"]=10723355451,["file-bar-chart"]=10723355887,["file-bar-chart-2"]=10723355746,
    ["file-box"]=10723355989,["file-check"]=10723356210,["file-check-2"]=10723356100,["file-clock"]=10723356329,["file-code"]=10723356507,["file-cog"]=10723356830,
    ["file-cog-2"]=10723356676,["file-diff"]=10723357039,["file-digit"]=10723357151,["file-down"]=10723357322,["file-edit"]=10723357495,["file-heart"]=10723357637,
    ["file-image"]=10723357790,["file-input"]=10723357933,["file-json"]=10723364435,["file-json-2"]=10723364361,["file-key"]=10723364605,["file-key-2"]=10723364515,
    ["file-line-chart"]=10723364725,["file-lock"]=10723364957,["file-lock-2"]=10723364861,["file-minus"]=10723365254,["file-minus-2"]=10723365086,["file-output"]=10723365457,
    ["file-pie-chart"]=10723365598,["file-plus"]=10723365877,["file-plus-2"]=10723365766,["file-question"]=10723365987,["file-scan"]=10723366167,["file-search"]=10723366550,
    ["file-search-2"]=10723366340,["file-signature"]=10723366741,["file-spreadsheet"]=10723366962,["file-symlink"]=10723367098,["file-terminal"]=10723367244,["file-text"]=10723367380,
    ["file-type"]=10723367606,["file-type-2"]=10723367509,["file-up"]=10723367734,["file-video"]=10723373884,["file-video-2"]=10723367834,["file-volume"]=10723374172,
    ["file-volume-2"]=10723374030,["file-warning"]=10723374276,["file-x"]=10723374544,["file-x-2"]=10723374378,["files"]=10723374759,["film"]=10723374981,
    ["filter"]=10723375128,["fingerprint"]=10723375250,["flag"]=10723375890,["flag-off"]=10723375443,["flag-triangle-left"]=10723375608,["flag-triangle-right"]=10723375727,
    ["flame"]=10723376114,["flashlight"]=10723376471,["flashlight-off"]=10723376365,["flask-conical"]=10734883986,["flask-round"]=10723376614,["flip-horizontal"]=10723376884,
    ["flip-horizontal-2"]=10723376745,["flip-vertical"]=10723377138,["flip-vertical-2"]=10723377026,["flower"]=10747830374,["flower-2"]=10723377305,["focus"]=10723377537,
    ["folder"]=10723387563,["folder-archive"]=10723384478,["folder-check"]=10723384605,["folder-clock"]=10723384731,["folder-closed"]=10723384893,["folder-cog"]=10723385213,
    ["folder-cog-2"]=10723385036,["folder-down"]=10723385338,["folder-edit"]=10723385445,["folder-heart"]=10723385545,["folder-input"]=10723385721,["folder-key"]=10723385848,
    ["folder-lock"]=10723386005,["folder-minus"]=10723386127,["folder-open"]=10723386277,["folder-output"]=10723386386,["folder-plus"]=10723386531,["folder-search"]=10723386787,
    ["folder-search-2"]=10723386674,["folder-symlink"]=10723386930,["folder-tree"]=10723387085,["folder-up"]=10723387265,["folder-x"]=10723387448,["folders"]=10723387721,
    ["form-input"]=10723387841,["forward"]=10723388016,["frame"]=10723394389,["framer"]=10723394565,["frown"]=10723394681,["fuel"]=10723394846,
    ["function-square"]=10723395041,["gamepad"]=10723395457,["gamepad-2"]=10723395215,["gauge"]=10723395708,["gavel"]=10723395896,["gem"]=10723396000,
    ["ghost"]=10723396107,["gift"]=10723396402,["gift-card"]=10723396225,["git-branch"]=10723396676,["git-branch-plus"]=10723396542,["git-commit"]=10723396812,
    ["git-compare"]=10723396954,["git-fork"]=10723397049,["git-merge"]=10723397165,["git-pull-request"]=10723397431,["git-pull-request-closed"]=10723397268,["git-pull-request-draft"]=10734884302,
    ["glass"]=10723397788,["glass-2"]=10723397529,["glass-water"]=10723397678,["glasses"]=10723397895,["globe"]=10723404337,["globe-2"]=10723398002,
    ["grab"]=10723404472,["graduation-cap"]=10723404691,["grape"]=10723404822,["grid"]=10723404936,["grip-horizontal"]=10723405089,["grip-vertical"]=10723405236,
    ["hammer"]=10723405360,["hand"]=10723405649,["hand-metal"]=10723405508,["hard-drive"]=10723405749,["hard-hat"]=10723405859,["hash"]=10723405975,
    ["haze"]=10723406078,["headphones"]=10723406165,["heart"]=10723406885,["heart-crack"]=10723406299,["heart-handshake"]=10723406480,["heart-off"]=10723406662,
    ["heart-pulse"]=10723406795,["help-circle"]=10723406988,["hexagon"]=10723407092,["highlighter"]=10723407192,["history"]=10723407335,["home"]=10723407389,
    ["hourglass"]=10723407498,["ice-cream"]=10723414308,["image"]=10723415040,["image-minus"]=10723414487,["image-off"]=10723414677,["image-plus"]=10723414827,
    ["import"]=10723415205,["inbox"]=10723415335,["indent"]=10723415494,["indian-rupee"]=10723415642,["infinity"]=10723415766,["info"]=10723415903,
    ["inspect"]=10723416057,["italic"]=10723416195,["japanese-yen"]=10723416363,["joystick"]=10723416527,["key"]=10723416652,["keyboard"]=10723416765,
    ["lamp"]=10723417513,["lamp-ceiling"]=10723416922,["lamp-desk"]=10723417016,["lamp-floor"]=10723417131,["lamp-wall-down"]=10723417240,["lamp-wall-up"]=10723417356,
    ["landmark"]=10723417608,["languages"]=10723417703,["laptop"]=10723423881,["laptop-2"]=10723417797,["lasso"]=10723424235,["lasso-select"]=10723424058,
    ["laugh"]=10723424372,["layers"]=10723424505,["layout"]=10723425376,["layout-dashboard"]=10723424646,["layout-grid"]=10723424838,["layout-list"]=10723424963,
    ["layout-template"]=10723425187,["leaf"]=10723425539,["library"]=10723425615,["life-buoy"]=10723425685,["lightbulb"]=10723425852,["lightbulb-off"]=10723425762,
    ["line-chart"]=10723426393,["link"]=10723426722,["link-2"]=10723426595,["link-2-off"]=10723426513,["list"]=10723433811,["list-checks"]=10734884548,
    ["list-end"]=10723426886,["list-minus"]=10723426986,["list-music"]=10723427081,["list-ordered"]=10723427199,["list-plus"]=10723427334,["list-start"]=10723427494,
    ["list-video"]=10723427619,["list-x"]=10723433655,["loader"]=10723434070,["loader-2"]=10723433935,["locate"]=10723434557,["locate-fixed"]=10723434236,
    ["locate-off"]=10723434379,["lock"]=10723434711,["log-in"]=10723434830,["log-out"]=10723434906,["luggage"]=10723434993,["magnet"]=10723435069,
    ["mail"]=10734885430,["mail-check"]=10723435182,["mail-minus"]=10723435261,["mail-open"]=10723435342,["mail-plus"]=10723435443,["mail-question"]=10723435515,
    ["mail-search"]=10734884739,["mail-warning"]=10734885015,["mail-x"]=10734885247,["mails"]=10734885614,["map"]=10734886202,["map-pin"]=10734886004,
    ["map-pin-off"]=10734885803,["maximize"]=10734886735,["maximize-2"]=10734886496,["medal"]=10734887072,["megaphone"]=10734887454,["megaphone-off"]=10734887311,
    ["meh"]=10734887603,["menu"]=10734887784,["message-circle"]=10734888000,["message-square"]=10734888228,["mic"]=10734888864,["mic-2"]=10734888430,
    ["mic-off"]=10734888646,["microscope"]=10734889106,["microwave"]=10734895076,["milestone"]=10734895310,["minimize"]=10734895698,["minimize-2"]=10734895530,
    ["minus"]=10734896206,["minus-circle"]=10734895856,["minus-square"]=10734896029,["monitor"]=10734896881,["monitor-off"]=10734896360,["monitor-speaker"]=10734896512,
    ["moon"]=10734897102,["more-horizontal"]=10734897250,["more-vertical"]=10734897387,["mountain"]=10734897956,["mountain-snow"]=10734897665,["mouse"]=10734898592,
    ["mouse-pointer"]=10734898476,["mouse-pointer-2"]=10734898194,["mouse-pointer-click"]=10734898355,["move"]=10734900011,["move-3d"]=10734898756,["move-diagonal"]=10734899164,
    ["move-diagonal-2"]=10734898934,["move-horizontal"]=10734899414,["move-vertical"]=10734899821,["music"]=10734905958,["music-2"]=10734900215,["music-3"]=10734905665,
    ["music-4"]=10734905823,["navigation"]=10734906744,["navigation-2"]=10734906332,["navigation-2-off"]=10734906144,["navigation-off"]=10734906580,["network"]=10734906975,
    ["newspaper"]=10734907168,["octagon"]=10734907361,["option"]=10734907649,["outdent"]=10734907933,["package"]=10734909540,["package-2"]=10734908151,
    ["package-check"]=10734908384,["package-minus"]=10734908626,["package-open"]=10734908793,["package-plus"]=10734909016,["package-search"]=10734909196,["package-x"]=10734909375,
    ["paint-bucket"]=10734909847,["paintbrush"]=10734910187,["paintbrush-2"]=10734910030,["palette"]=10734910430,["palmtree"]=10734910680,["paperclip"]=10734910927,
    ["party-popper"]=10734918735,["pause"]=10734919336,["pause-circle"]=10735024209,["pause-octagon"]=10734919143,["pen-tool"]=10734919503,["pencil"]=10734919691,
    ["percent"]=10734919919,["person-standing"]=10734920149,["phone"]=10734921524,["phone-call"]=10734920305,["phone-forwarded"]=10734920508,["phone-incoming"]=10734920694,
    ["phone-missed"]=10734920845,["phone-off"]=10734921077,["phone-outgoing"]=10734921288,["pie-chart"]=10734921727,["piggy-bank"]=10734921935,["pin"]=10734922324,
    ["pin-off"]=10734922180,["pipette"]=10734922497,["pizza"]=10734922774,["plane"]=10734922971,["play"]=10734923549,["play-circle"]=10734923214,
    ["plus"]=10734924532,["plus-circle"]=10734923868,["plus-square"]=10734924219,["podcast"]=10734929553,["pointer"]=10734929723,["pound-sterling"]=10734929981,
    ["power"]=10734930466,["power-off"]=10734930257,["printer"]=10734930632,["puzzle"]=10734930886,["quote"]=10734931234,["radio"]=10734931596,
    ["radio-receiver"]=10734931402,["rectangle-horizontal"]=10734931777,["rectangle-vertical"]=10734932081,["recycle"]=10734932295,["redo"]=10734932822,["redo-2"]=10734932586,
    ["refresh-ccw"]=10734933056,["refresh-cw"]=10734933222,["refrigerator"]=10734933465,["regex"]=10734933655,["repeat"]=10734933966,["repeat-1"]=10734933826,
    ["reply"]=10734934252,["reply-all"]=10734934132,["rewind"]=10734934347,["rocket"]=10734934585,["rocking-chair"]=10734939942,["rotate-3d"]=10734940107,
    ["rotate-ccw"]=10734940376,["rotate-cw"]=10734940654,["rss"]=10734940825,["ruler"]=10734941018,["russian-ruble"]=10734941199,["sailboat"]=10734941354,
    ["save"]=10734941499,["scale"]=10734941912,["scale-3d"]=10734941739,["scaling"]=10734942072,["scan"]=10734942565,["scan-face"]=10734942198,
    ["scan-line"]=10734942351,["scissors"]=10734942778,["screen-share"]=10734943193,["screen-share-off"]=10734942967,["scroll"]=10734943448,["search"]=10734943674,
    ["send"]=10734943902,["separator-horizontal"]=10734944115,["separator-vertical"]=10734944326,["server"]=10734949856,["server-cog"]=10734944444,["server-crash"]=10734944554,
    ["server-off"]=10734944668,["settings"]=10734950309,["settings-2"]=10734950020,["share"]=10734950813,["share-2"]=10734950553,["sheet"]=10734951038,
    ["shield"]=10734951847,["shield-alert"]=10734951173,["shield-check"]=10734951367,["shield-close"]=10734951535,["shield-off"]=10734951684,["shirt"]=10734952036,
    ["shopping-bag"]=10734952273,["shopping-cart"]=10734952479,["shovel"]=10734952773,["shower-head"]=10734952942,["shrink"]=10734953073,["shrub"]=10734953241,
    ["shuffle"]=10734953451,["sidebar"]=10734954301,["sidebar-close"]=10734953715,["sidebar-open"]=10734954000,["sigma"]=10734954538,["signal"]=10734961133,
    ["signal-high"]=10734954807,["signal-low"]=10734955080,["signal-medium"]=10734955336,["signal-zero"]=10734960878,["siren"]=10734961284,["skip-back"]=10734961526,
    ["skip-forward"]=10734961809,["skull"]=10734962068,["slack"]=10734962339,["slash"]=10734962600,["slice"]=10734963024,["sliders"]=10734963400,
    ["sliders-horizontal"]=10734963191,["smartphone"]=10734963940,["smartphone-charging"]=10734963671,["smile"]=10734964441,["smile-plus"]=10734964188,["snowflake"]=10734964600,
    ["sofa"]=10734964852,["sort-asc"]=10734965115,["sort-desc"]=10734965287,["speaker"]=10734965419,["sprout"]=10734965572,["square"]=10734965702,
    ["star"]=10734966248,["star-half"]=10734965897,["star-off"]=10734966097,["stethoscope"]=10734966384,["sticker"]=10734972234,["sticky-note"]=10734972463,
    ["stop-circle"]=10734972621,["stretch-horizontal"]=10734972862,["stretch-vertical"]=10734973130,["strikethrough"]=10734973290,["subscript"]=10734973457,["sun"]=10734974297,
    ["sun-dim"]=10734973645,["sun-medium"]=10734973778,["sun-moon"]=10734973999,["sun-snow"]=10734974130,["sunrise"]=10734974522,["sunset"]=10734974689,
    ["superscript"]=10734974850,["swiss-franc"]=10734975024,["switch-camera"]=10734975214,["sword"]=10734975486,["swords"]=10734975692,["syringe"]=10734975932,
    ["table"]=10734976230,["table-2"]=10734976097,["tablet"]=10734976394,["tag"]=10734976528,["tags"]=10734976739,["target"]=10734977012,
    ["tent"]=10734981750,["terminal"]=10734982144,["terminal-square"]=10734981995,["text-cursor"]=10734982395,["text-cursor-input"]=10734982297,["thermometer"]=10734983134,
    ["thermometer-snowflake"]=10734982571,["thermometer-sun"]=10734982771,["thumbs-down"]=10734983359,["thumbs-up"]=10734983629,["ticket"]=10734983868,["timer"]=10734984606,
    ["timer-off"]=10734984138,["timer-reset"]=10734984355,["toggle-left"]=10734984834,["toggle-right"]=10734985040,["tornado"]=10734985247,["toy-brick"]=10747361919,
    ["train"]=10747362105,["trash"]=10747362393,["trash-2"]=10747362241,["tree-deciduous"]=10747362534,["tree-pine"]=10747362748,["trees"]=10747363016,
    ["trending-down"]=10747363205,["trending-up"]=10747363465,["triangle"]=10747363621,["trophy"]=10747363809,["truck"]=10747364031,["tv"]=10747364593,
    ["tv-2"]=10747364302,["type"]=10747364761,["umbrella"]=10747364971,["underline"]=10747365191,["undo"]=10747365484,["undo-2"]=10747365359,
    ["unlink"]=10747365771,["unlink-2"]=10747397871,["unlock"]=10747366027,["upload"]=10747366434,["upload-cloud"]=10747366266,["usb"]=10747366606,
    ["user"]=10747373176,["user-check"]=10747371901,["user-cog"]=10747372167,["user-minus"]=10747372346,["user-plus"]=10747372702,["user-x"]=10747372992,
    ["users"]=10747373426,["utensils"]=10747373821,["utensils-crossed"]=10747373629,["venetian-mask"]=10747374003,["verified"]=10747374131,["vibrate"]=10747374489,
    ["vibrate-off"]=10747374269,["video"]=10747374938,["video-off"]=10747374721,["view"]=10747375132,["voicemail"]=10747375281,["volume"]=10747376008,
    ["volume-1"]=10747375450,["volume-2"]=10747375679,["volume-x"]=10747375880,["wallet"]=10747376205,["wand"]=10747376565,["wand-2"]=10747376349,
    ["watch"]=10747376722,["waves"]=10747376931,["webcam"]=10747381992,["wifi"]=10747382504,["wifi-off"]=10747382268,["wind"]=10747382750,
    ["wrap-text"]=10747383065,["wrench"]=10747383470,["x"]=10747384394,["x-circle"]=10747383819,["x-octagon"]=10747384037,["x-square"]=10747384217,
    ["zoom-in"]=10747384552,["zoom-out"]=10747384679,
}
SlimeUI.Icons = IconIds

-- Newer Lucide names -> names in this icon set
local IconAliases = {
    ["circle-check"] = "check-circle",
    ["circle-x"] = "x-circle",
    ["triangle-alert"] = "alert-triangle",
    ["key-round"] = "key",
    ["house"] = "home",
    ["gear"] = "settings",
    ["close"] = "x",
}

local function GetIcon(name)
    if name == nil or name == "" then
        return nil
    end
    if type(name) == "number" then
        return "rbxassetid://" .. name
    end
    name = tostring(name)
    if string.find(name, "rbxasset", 1, true) then
        return name
    end
    local key = (string.gsub(string.lower(name), "^lucide%-", ""))
    local id = IconIds[key] or IconIds[IconAliases[key] or ""]
    return id and ("rbxassetid://" .. id) or nil
end

function SlimeUI:GetIcon(name)
    return GetIcon(name)
end

-- >>> Util.lua
---------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------
local function New(class, props, children)
    local obj = Instance.new(class)
    local parent
    for k, v in pairs(props or {}) do
        if k == "Parent" then
            parent = v
        else
            obj[k] = v
        end
    end
    for _, child in ipairs(children or {}) do
        child.Parent = obj
    end
    if parent then
        obj.Parent = parent
    end
    return obj
end

-- Corner(12) = 12 px, Corner("full") = pill / circle, Corner(0.5, true) = 50 % of the short side
local function Corner(r, scale)
    if r == "full" then
        return New("UICorner", { CornerRadius = UDim.new(1, 0) })
    end
    if scale then
        return New("UICorner", { CornerRadius = UDim.new(r, 0) })
    end
    return New("UICorner", { CornerRadius = UDim.new(0, r) })
end

local function Stroke(color, transparency, thickness, parent)
    return New("UIStroke", {
        Color = color or WHITE,
        Transparency = transparency or 0,
        Thickness = thickness or 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = parent,
    })
end

local function Pad(t, r, b, l)
    return New("UIPadding", {
        PaddingTop = UDim.new(0, t or 0),
        PaddingRight = UDim.new(0, r or 0),
        PaddingBottom = UDim.new(0, b or 0),
        PaddingLeft = UDim.new(0, l or 0),
    })
end

local function List(padding, direction, halign, valign)
    return New("UIListLayout", {
        Padding = UDim.new(0, padding or 0),
        FillDirection = direction or Enum.FillDirection.Vertical,
        HorizontalAlignment = halign or Enum.HorizontalAlignment.Left,
        VerticalAlignment = valign or Enum.VerticalAlignment.Top,
        SortOrder = Enum.SortOrder.LayoutOrder,
    })
end

local function Tween(obj, time, props, style, direction)
    local t = TweenService:Create(obj, TweenInfo.new(time, style or Enum.EasingStyle.Quint, direction or Enum.EasingDirection.Out), props)
    t:Play()
    return t
end

-- Back and forth forever (bobbing, pulsing)
local function Loop(obj, time, props, style)
    local t = TweenService:Create(obj, TweenInfo.new(time, style or Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), props)
    t:Play()
    return t
end

-- One way forever (scrolling waves, moving grids)
local function Scroll(obj, time, props)
    local t = TweenService:Create(obj, TweenInfo.new(time, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1, false), props)
    t:Play()
    return t
end

local function Text(props, children)
    props.BackgroundTransparency = 1
    props.FontFace = props.FontFace or F(W_REG)
    props.TextSize = props.TextSize or 14
    props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
    return New("TextLabel", props, children)
end

local function Icon(name, props)
    props.BackgroundTransparency = 1
    props.Image = GetIcon(name) or ""
    props.ScaleType = Enum.ScaleType.Fit
    return New("ImageLabel", props)
end

local function Trim(s)
    s = tostring(s or "")
    s = (string.gsub(s, "^%s+", ""))
    return (string.gsub(s, "%s+$", ""))
end

local function ViewportSize()
    local cam = workspace.CurrentCamera
    return cam and cam.ViewportSize or Vector2.new(1280, 720)
end

local function IsTouch()
    return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

local function IsClick(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function IsMove(input)
    return input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch
end

-- Width of a text in pixels: kind = "round" (Fredoka), "mono", "bold", "semi", else body
local function TextWidth(text, size, kind)
    local font = (kind == "round" and Enum.Font.FredokaOne)
        or (kind == "mono" and Enum.Font.RobotoMono)
        or (kind == "bold" and Enum.Font.BuilderSansBold)
        or (kind == "semi" and Enum.Font.BuilderSansBold)
        or Enum.Font.BuilderSansMedium
    local ok, v = pcall(function()
        return TextService:GetTextSize(tostring(text), size, font, Vector2.new(4000, 400)).X
    end)
    return math.ceil(ok and v or #tostring(text) * size * 0.55)
end

-- 352 -> "352", 12500 -> "12,500"; "short": 2540000 -> "2.54M", 75000 -> "75K"
local function FormatNumber(v, mode)
    v = tonumber(v) or 0
    local a = math.abs(v)
    if mode == "short" or (mode == nil and a >= 100000) then
        if a >= 1e9 then
            return string.format("%.2fB", v / 1e9)
        elseif a >= 1e7 then
            return string.format("%.1fM", v / 1e6)
        elseif a >= 1e6 then
            return string.format("%.2fM", v / 1e6)
        elseif a >= 1e4 then
            return string.format("%.0fK", v / 1e3)
        elseif a >= 1e3 then
            return string.format("%.1fK", v / 1e3)
        end
        return tostring(math.floor(v + 0.5))
    end
    local s = tostring(math.floor(v + 0.5))
    local k
    repeat
        s, k = string.gsub(s, "^(-?%d+)(%d%d%d)", "%1,%2")
    until k == 0
    return s
end

local function GuiParent()
    local ok, hui = pcall(function()
        return gethui and gethui()
    end)
    if ok and typeof(hui) == "Instance" and not hui:IsA("ScreenGui") then
        return hui
    end
    local ok2, core = pcall(function()
        return game:GetService("CoreGui")
    end)
    if ok2 and core then
        local can = pcall(function()
            local probe = Instance.new("Folder")
            probe.Parent = core
            probe:Destroy()
        end)
        if can then
            return core
        end
    end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local function NewScreenGui(name, order)
    local gui = New("ScreenGui", {
        Name = name,
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = order,
    })
    pcall(function()
        if syn and syn.protect_gui then
            syn.protect_gui(gui)
        end
    end)
    gui.Parent = GuiParent()
    return gui
end

local function EnsureFolder(path)
    if typeof(makefolder) ~= "function" or typeof(isfolder) ~= "function" then
        return
    end
    local acc = ""
    for part in string.gmatch(path, "[^/]+") do
        acc = acc == "" and part or (acc .. "/" .. part)
        pcall(function()
            if not isfolder(acc) then
                makefolder(acc)
            end
        end)
    end
end

local function ReadJSON(path)
    local ok, data = pcall(function()
        if typeof(isfile) ~= "function" or not isfile(path) then
            return nil
        end
        return HttpService:JSONDecode(readfile(path))
    end)
    return ok and type(data) == "table" and data or nil
end

local function WriteJSON(path, data)
    return (pcall(function()
        local folder = string.match(path, "^(.*)/[^/]+$")
        if folder then
            EnsureFolder(folder)
        end
        writefile(path, HttpService:JSONEncode(data))
    end))
end

-- Object returned when the key screen is closed: any field is a function that returns it again,
-- so `Window:Tab(...)` and friends never error in scripts that forget to check.
local Null
Null = setmetatable({}, {
    __index = function()
        return function()
            return Null
        end
    end,
})

-- >>> Theme.lua
---------------------------------------------------------------------
-- Styles, palettes and the theme engine
-- Two looks: Slime (round, bubbly, Fredoka titles) and Tech (sharp, hairlines, mono labels).
-- A palette only changes the accent (A -> B gradient, Ink on top of it, AText for accent text).
---------------------------------------------------------------------
local Styles = {
    Slime = {
        Name = "Slime",
        Tech = false,
        Size = Vector2.new(960, 620),
        SideW = 228,
        TabH = 42,
        TabGap = 6,
        R = { Window = 26, Card = 22, Tile = 20, Tab = 21, Search = 19, Button = 17, Field = 12, Menu = 18, Chip = 13 },
        Title = Font.new(FONT_ROUND, W_BOLD),
        Mono = Font.new(FONT_MONO, W_MED),
        C = {
            Window = RGB(24, 27, 34),
            Sidebar = RGB(20, 23, 29),
            SideLine = RGB(37, 41, 50),
            Card = RGB(31, 35, 44),
            CardLine = RGB(45, 50, 61),
            RowLine = RGB(42, 47, 57),
            Field = RGB(35, 39, 48),
            FieldLine = RGB(50, 56, 68),
            Inset = RGB(24, 27, 34),
            Track = RGB(46, 51, 62),
            Off = RGB(58, 64, 77),
            OffLine = RGB(58, 64, 77),
            KnobOff = RGB(201, 206, 214),
            Knob = RGB(238, 240, 243),
            Text = RGB(238, 240, 243),
            Label = RGB(176, 183, 195),
            Sub = RGB(145, 153, 167),
            Faint = RGB(115, 123, 137),
            Border = RGB(60, 66, 79),
            Chip = RGB(45, 50, 61),
            Menu = RGB(32, 36, 45),
            MenuLine = RGB(60, 66, 79),
            MenuSel = RGB(44, 49, 59),
            Island = RGB(24, 27, 34),
            IdleBg = RGB(35, 39, 48),
        },
    },
    Tech = {
        Name = "Tech",
        Tech = true,
        Size = Vector2.new(960, 620),
        SideW = 232,
        TabH = 38,
        TabGap = 4,
        R = { Window = 18, Card = 14, Tile = 14, Tab = 10, Search = 10, Button = 9, Field = 8, Menu = 12, Chip = 6 },
        Title = Font.new(FONT_BODY, W_SEMI),
        Mono = Font.new(FONT_MONO, W_MED),
        C = {
            Window = RGB(20, 22, 27),
            Sidebar = RGB(16, 18, 23),
            SideLine = RGB(37, 40, 47),
            Card = RGB(28, 31, 37),
            CardLine = RGB(44, 48, 56),
            RowLine = RGB(40, 44, 51),
            Field = RGB(30, 33, 39),
            FieldLine = RGB(50, 54, 63),
            Inset = RGB(20, 22, 27),
            Track = RGB(46, 50, 58),
            Off = RGB(40, 44, 51),
            OffLine = RGB(62, 67, 77),
            KnobOff = RGB(139, 145, 156),
            Knob = RGB(242, 244, 247),
            Text = RGB(242, 244, 247),
            Label = RGB(180, 186, 197),
            Sub = RGB(146, 153, 165),
            Faint = RGB(108, 115, 128),
            Border = RGB(58, 63, 73),
            Chip = RGB(42, 46, 54),
            Menu = RGB(28, 31, 37),
            MenuLine = RGB(58, 63, 73),
            MenuSel = RGB(42, 46, 54),
            Island = RGB(20, 22, 27),
            IdleBg = RGB(30, 33, 39),
        },
    },
}
SlimeUI.Styles = Styles

SlimeUI.Palettes = {
    Slime = {
        Order = { "Slime", "Berry", "Honey", "Ocean" },
        Slime = { A = RGB(61, 220, 151), B = RGB(34, 211, 238), Ink = RGB(3, 20, 14), Text = RGB(116, 240, 189) },
        Berry = { A = RGB(255, 111, 177), B = RGB(176, 123, 255), Ink = RGB(42, 6, 24), Text = RGB(255, 163, 207) },
        Honey = { A = RGB(255, 194, 61), B = RGB(255, 138, 61), Ink = RGB(42, 21, 0), Text = RGB(255, 217, 138) },
        Ocean = { A = RGB(79, 184, 255), B = RGB(87, 227, 224), Ink = RGB(3, 24, 42), Text = RGB(154, 214, 255) },
    },
    Tech = {
        Order = { "Matrix", "Ember", "Neon", "Ice" },
        Matrix = { A = RGB(61, 220, 151), B = RGB(34, 211, 238), Ink = RGB(3, 20, 14), Text = RGB(116, 240, 189) },
        Ember = { A = RGB(255, 138, 61), B = RGB(255, 207, 90), Ink = RGB(28, 12, 2), Text = RGB(255, 178, 127) },
        Neon = { A = RGB(255, 95, 176), B = RGB(167, 123, 255), Ink = RGB(29, 6, 19), Text = RGB(255, 159, 208) },
        Ice = { A = RGB(108, 198, 255), B = RGB(165, 243, 252), Ink = RGB(3, 18, 31), Text = RGB(169, 216, 255) },
    },
}

-- Theme.T holds the current colours: the style's tokens plus A, B, Ink, AText from the palette
local Theme = { Style = Styles.Slime, Palette = "Slime", T = {}, Binds = setmetatable({}, { __mode = "k" }), Hooks = {} }

function Theme.Build(style, paletteName)
    local set = SlimeUI.Palettes[style.Name]
    local p = set[paletteName or ""] or set[set.Order[1]]
    local T = table.clone(style.C)
    T.A, T.B, T.Ink, T.AText = p.A, p.B, p.Ink, p.Text
    Theme.Style = style
    Theme.Palette = set[paletteName or ""] and paletteName or set.Order[1]
    Theme.T = T
    return T
end

-- Bind(inst, { BackgroundColor3 = "Card", TextColor3 = function(T) return T.A end })
local function Bind(inst, map)
    Theme.Binds[inst] = map
    local T = Theme.T
    for prop, key in pairs(map) do
        local v
        if type(key) == "function" then
            v = key(T)
        else
            v = T[key]
        end
        if v ~= nil then
            inst[prop] = v
        end
    end
    return inst
end

-- Hook(fn): fn(T, animated) runs now and after every palette change
local function Hook(fn)
    table.insert(Theme.Hooks, fn)
    fn(Theme.T, false)
end

local function Repaint(animated)
    local T = Theme.T
    for inst, map in pairs(Theme.Binds) do
        if inst.Parent then
            local props = {}
            for prop, key in pairs(map) do
                local v
                if type(key) == "function" then
                    v = key(T)
                else
                    v = T[key]
                end
                props[prop] = v
            end
            if animated then
                Tween(inst, 0.35, props)
            else
                for p, v in pairs(props) do
                    inst[p] = v
                end
            end
        end
    end
    for _, fn in ipairs(Theme.Hooks) do
        pcall(fn, T, animated)
    end
end

-- A UIGradient in the accent colours that follows the palette
local function AccentGradient(parent, rotation)
    local g = New("UIGradient", { Rotation = rotation or 0, Parent = parent })
    Hook(function(T)
        g.Color = ColorSequence.new(T.A, T.B)
    end)
    return g
end

-- >>> Controls.lua
---------------------------------------------------------------------
-- Shared building blocks (internal): cards, press feedback, bubbles, the mascot, pop-in
---------------------------------------------------------------------
local UI = {}

-- Card: rounded panel in the card colour with a hairline
function UI.Card(parent, props)
    props = props or {}
    local S = Theme.Style
    local card = New(props.Class or "Frame", {
        Name = props.Name or "Card",
        Position = props.Position,
        Size = props.Size or UDim2.new(1, 0, 0, props.Height or 60),
        AutomaticSize = props.AutomaticSize,
        LayoutOrder = props.LayoutOrder or 0,
        ClipsDescendants = props.Clip == true,
        Parent = parent,
    }, { Corner(props.Radius or S.R.Card) })
    Bind(card, { BackgroundColor3 = props.Fill or "Card" })
    Bind(Stroke(WHITE, 0, 1, card), { Color = props.Line or "CardLine" })
    return card
end

-- Press feedback: shrink on press, spring back on release
function UI.Press(button, amount)
    local sc = button:FindFirstChild("PressScale") or New("UIScale", { Name = "PressScale", Parent = button })
    button.MouseButton1Down:Connect(function()
        Tween(sc, 0.1, { Scale = amount or 0.94 })
    end)
    button.MouseButton1Up:Connect(function()
        Tween(sc, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
    end)
    button.MouseLeave:Connect(function()
        Tween(sc, 0.25, { Scale = 1 })
    end)
    return sc
end

-- Hover tint for an element that has a background
function UI.Hover(button, target, base, over)
    target = target or button
    button.MouseEnter:Connect(function()
        Tween(target, 0.15, { BackgroundTransparency = over })
    end)
    button.MouseLeave:Connect(function()
        Tween(target, 0.25, { BackgroundTransparency = base })
    end)
end

-- Small bubbles that rise inside a frame (slime liquids, charts)
function UI.Bubbles(frame, count, transparency, rise)
    -- turned off: the bubbles spilled out of their frames in game
    if true then
        return
    end
    for i = 1, count do
        local size = 3 + (i % 3)
        local x = (i - 0.5) / count + (i % 2 == 0 and 0.06 or -0.05)
        local b = New("Frame", {
            Name = "Bubble",
            AnchorPoint = Vector2.new(0.5, 1),
            Position = UDim2.new(x, 0, 1, 2),
            Size = UDim2.fromOffset(size, size),
            BackgroundColor3 = WHITE,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = frame.ZIndex + 1,
            Parent = frame,
        }, { Corner("full") })
        task.spawn(function()
            task.wait(i * 0.7)
            while b.Parent do
                b.Position = UDim2.new(x, 0, 1, 2)
                b.BackgroundTransparency = 1
                Tween(b, 0.4, { BackgroundTransparency = transparency or 0.45 })
                Tween(b, 2.2, { Position = UDim2.new(x, 0, 1, -(rise or 38)) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
                task.delay(1.4, function()
                    Tween(b, 0.8, { BackgroundTransparency = 1 })
                end)
                task.wait(2.2 + math.random() * 0.8)
            end
        end)
    end
end

-- Children of a container pop in one after another (intro, tab switch)
function UI.Pop(container)
    local tech = Theme.Style.Tech
    local kids = {}
    for _, ch in ipairs(container:GetChildren()) do
        if ch:IsA("GuiObject") and ch.Visible then
            table.insert(kids, ch)
        end
    end
    table.sort(kids, function(a, b)
        return a.LayoutOrder < b.LayoutOrder
    end)
    for i, ch in ipairs(kids) do
        if i > 12 then
            break
        end
        local sc = ch:FindFirstChild("PopScale") or New("UIScale", { Name = "PopScale", Parent = ch })
        sc.Scale = tech and 0.96 or 0.86
        task.delay((i - 1) * (tech and 0.04 or 0.05), function()
            Tween(sc, tech and 0.4 or 0.65, { Scale = 1 }, tech and Enum.EasingStyle.Quint or Enum.EasingStyle.Back)
        end)
    end
end

---------------------------------------------------------------------
-- The slime mascot, built from frames: a gradient blob with three drips,
-- blinking eyes, a shine and an optional mouth ("happy" or "flat").
-- props: Position, Size (offset), AnchorPoint, ZIndex, LayoutOrder, Shine, Bob, Mouth, Colors = { A, B, Ink }
---------------------------------------------------------------------
function UI.Mascot(parent, props)
    props = props or {}
    local z = props.ZIndex or 1
    local px = props.Size and props.Size.X.Offset or 26
    local root = New("Frame", {
        Name = "Mascot",
        AnchorPoint = props.AnchorPoint or Vector2.new(0, 0),
        Position = props.Position or UDim2.new(),
        Size = props.Size or UDim2.fromOffset(26, 26),
        BackgroundTransparency = 1,
        ZIndex = z,
        LayoutOrder = props.LayoutOrder or 0,
        Parent = parent,
    })
    local body = New("Frame", { Name = "Body", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = z, Parent = root })
    local parts = {}
    local function blob(x, y, w, h)
        local f = New("Frame", {
            Position = UDim2.fromScale(x, y),
            Size = UDim2.fromScale(w, h),
            BackgroundColor3 = WHITE,
            BorderSizePixel = 0,
            ZIndex = z,
            Parent = body,
        }, { Corner(0.5, true) })
        table.insert(parts, { New("UIGradient", { Rotation = 90, Parent = f }), y, math.min(1, y + h) })
    end
    blob(0.125, 0.1, 0.75, 0.7)
    blob(0.16, 0.42, 0.68, 0.4)
    blob(0.19, 0.64, 0.15, 0.2)
    blob(0.41, 0.7, 0.16, 0.22)
    blob(0.69, 0.66, 0.14, 0.24)

    local eyes = {}
    for i, ex in ipairs({ 0.39, 0.61 }) do
        eyes[i] = New("Frame", {
            Name = "Eye",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(ex, 0.44),
            Size = UDim2.fromScale(0.115, 0.13),
            BorderSizePixel = 0,
            ZIndex = z + 1,
            Parent = body,
        }, { Corner(0.5, true) })
    end
    if props.Shine ~= false then
        New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.34, 0.27),
            Size = UDim2.fromScale(0.17, 0.09),
            BackgroundColor3 = WHITE,
            BackgroundTransparency = 0.5,
            BorderSizePixel = 0,
            ZIndex = z + 1,
            Parent = body,
        }, { Corner(0.5, true) })
    end
    -- a clipped ring shows a smile, a short bar shows a flat mouth
    local smile = New("Frame", {
        Name = "Smile",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.585),
        Size = UDim2.fromScale(0.15, 0.06),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Visible = false,
        ZIndex = z + 1,
        Parent = body,
    })
    local ring = New("Frame", {
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.fromScale(0, 1),
        Size = UDim2.fromScale(1, 2.5),
        BackgroundTransparency = 1,
        ZIndex = z + 1,
        Parent = smile,
    }, { Corner(0.5, true) })
    local ringStroke = New("UIStroke", { Thickness = math.max(1, px * 0.035), Parent = ring })
    local flat = New("Frame", {
        Name = "Flat",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.595),
        Size = UDim2.new(0.1, 0, 0, math.max(1, math.floor(px * 0.035 + 0.5))),
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = z + 1,
        Parent = body,
    }, { Corner(0.5, true) })

    local function paint(T)
        local c = props.Colors
        local a, b, ink = c and c.A or T.A, c and c.B or T.B, c and c.Ink or T.Ink
        for _, p in ipairs(parts) do
            p[1].Color = ColorSequence.new(a:Lerp(b, p[2]), a:Lerp(b, p[3]))
        end
        for _, e in ipairs(eyes) do
            e.BackgroundColor3 = ink
        end
        ringStroke.Color = ink
        flat.BackgroundColor3 = ink
    end
    if props.Colors then
        paint(Theme.T)
    else
        Hook(paint)
    end

    local m = { Root = root, Body = body, Eyes = eyes }
    -- SetColors({ A, B, Ink }) paints the slime in other colours; SetColors(nil) goes back to the palette
    function m:SetColors(c)
        props.Colors = c
        paint(Theme.T)
    end
    function m:SetMood(mood)
        smile.Visible = mood == "happy"
        flat.Visible = mood == "flat"
        self.Mood = mood
    end
    function m:Squash()
        local sc = root:FindFirstChild("Squash") or New("UIScale", { Name = "Squash", Parent = root })
        sc.Scale = 1.2
        Tween(sc, 0.6, { Scale = 1 }, Enum.EasingStyle.Elastic)
    end
    m:SetMood(props.Mouth)
    if props.Bob ~= false then
        Loop(body, 1.3, { Position = UDim2.fromOffset(0, -math.max(1, math.floor(px * 0.06 + 0.5))) })
    end
    task.spawn(function()
        while root.Parent do
            task.wait(3 + math.random() * 2.5)
            if not root.Parent then
                break
            end
            for _, e in ipairs(eyes) do
                Tween(e, 0.07, { Size = UDim2.fromScale(0.115, 0.016) })
            end
            task.wait(0.1)
            for _, e in ipairs(eyes) do
                Tween(e, 0.12, { Size = UDim2.fromScale(0.115, 0.13) })
            end
        end
    end)
    return m
end

---------------------------------------------------------------------
-- The hub logo: a still image. opts.Logo = rbxassetid / number / workspace file;
-- by default the Slime Hub logo is downloaded once into <Folder>/logo.png.
---------------------------------------------------------------------
local LOGO_URL = "https://raw.githubusercontent.com/SlimexDev/SlimeUI/main/assets/logo.png"

local function IsImageData(data)
    return type(data) == "string" and #data > 8
        and (string.sub(data, 1, 8) == "\137PNG\r\n\26\n" or string.sub(data, 1, 3) == "\255\216\255")
end

function UI.LogoImage(opts)
    opts = opts or {}
    local src = opts.Logo
    if type(src) == "number" then
        return "rbxassetid://" .. src
    end
    if type(src) == "string" and string.find(src, "rbxasset", 1, true) then
        return src
    end
    local path = type(src) == "string" and src or (SlimeUI.Folder .. "/logo.png")
    if typeof(isfile) ~= "function" or typeof(getcustomasset) ~= "function" then
        return nil
    end
    local ok, data = pcall(function()
        return isfile(path) and readfile(path) or nil
    end)
    if not (ok and IsImageData(data)) and src == nil and typeof(writefile) == "function" then
        local got, body = pcall(function()
            return game:HttpGet(opts.LogoUrl or LOGO_URL)
        end)
        if got and IsImageData(body) then
            EnsureFolder(SlimeUI.Folder)
            pcall(writefile, path, body)
            data = body
        end
    end
    if not IsImageData(data) then
        return nil
    end
    local ok2, asset = pcall(getcustomasset, path)
    return ok2 and asset or nil
end

-- props: Size, Position, AnchorPoint, ZIndex. W can be a window or { Opts = keySystemOptions }
function UI.Logo(parent, W, size, props)
    props = props or {}
    if W._logoImage == nil then
        W._logoImage = UI.LogoImage(W.Opts) or false
    end
    local img = W._logoImage
    if img then
        return New("ImageLabel", {
            Name = "Logo",
            AnchorPoint = props.AnchorPoint,
            Position = props.Position,
            Size = size,
            BackgroundTransparency = 1,
            Image = img,
            ScaleType = Enum.ScaleType.Fit,
            ZIndex = props.ZIndex or 1,
            Parent = parent,
        })
    end
    -- no image available: a rounded tile with the first letter
    local f = New("Frame", {
        Name = "Logo",
        AnchorPoint = props.AnchorPoint,
        Position = props.Position,
        Size = size,
        BackgroundColor3 = WHITE,
        ZIndex = props.ZIndex or 1,
        Parent = parent,
    }, { Corner(0.3, true) })
    AccentGradient(f, 45)
    Bind(Text({
        Size = UDim2.fromScale(1, 1),
        Text = string.upper(string.sub(tostring(W.Opts and W.Opts.Title or "S"), 1, 1)),
        TextScaled = true,
        FontFace = Theme.Style.Title,
        TextXAlignment = Enum.TextXAlignment.Center,
        ZIndex = (props.ZIndex or 1) + 1,
        Parent = f,
    }, { Pad(4, 4, 4, 4) }), { TextColor3 = "Ink" })
    return f
end

-- >>> Window.lua
---------------------------------------------------------------------
-- Window: shell, sidebar, header, pages, dragging, scaling, show / hide
---------------------------------------------------------------------
local Window = {}
Window.__index = Window
local Tab = {}
Tab.__index = Tab
local Section = {}
Section.__index = Section

function SlimeUI:CreateWindow(opts)
    opts = opts or {}
    if env.__SlimeUIWindow then
        pcall(function()
            env.__SlimeUIWindow:Destroy()
        end)
    end
    if opts.Folder then
        SlimeUI.Folder = opts.Folder
    end
    local style = Styles[opts.Style or ""] or Styles.Slime

    if opts.KeySystem then
        local ks = opts.KeySystem == true and {} or opts.KeySystem
        ks.Title = ks.Title or opts.Title
        ks.Style = ks.Style or style.Name
        ks.Palette = ks.Palette or opts.Palette
        if not self:KeySystem(ks) then
            return Null
        end
    end

    local look = (ReadJSON(SlimeUI.Folder .. "/look.json") or {})[style.Name] or {}
    Theme.Binds = setmetatable({}, { __mode = "k" })
    Theme.Hooks = {}
    Theme.Build(style, look.Palette or opts.Palette)
    table.clear(SlimeUI.Flags)
    table.clear(SlimeUI.Options)

    local key = opts.ToggleKey or Enum.KeyCode.RightShift
    if type(key) == "string" then
        key = Enum.KeyCode[key]
    end
    local W = setmetatable({
        Title = opts.Title or "Slime Hub",
        Subtitle = opts.Subtitle or ("by " .. SlimeUI.Author),
        Style = style.Name,
        S = style,
        Opts = opts,
        Tabs = {},
        Flags = SlimeUI.Flags,
        Options = SlimeUI.Options,
        ToggleKey = key,
        Visible = false,
        UserScale = 1,
        BlurEnabled = opts.Blur == true,
        Palette = Theme.Palette,
        BackdropOn = look.Fx ~= false,
        IslandNotify = look.Notify ~= false,
        KeyInfo = opts.KeyInfo or SlimeUI.KeyInfo or (type(rawget(env, "SlimeKey")) == "table" and env.SlimeKey) or nil,
        _conns = {},
        _toggles = {},
        _cmds = {},
        _activity = 0,
    }, Window)
    env.__SlimeUIWindow = W
    W:_build()
    if opts.SettingsTab ~= false then
        W:_buildSettings()
    end
    W:_start()
    return W
end

function Window:_on(signal, fn)
    local c = signal:Connect(fn)
    table.insert(self._conns, c)
    return c
end

-- Base size, scale and whether the sidebar is an icon rail (small screens)
function Window:_metrics()
    local vp = ViewportSize()
    local compact = self.Opts.Compact
    if compact == nil then
        compact = vp.X < 900 or vp.Y < 520 or IsTouch()
    end
    local base = compact and Vector2.new(700, 440) or (self.Opts.Size or self.S.Size)
    if self.Zoomed then
        base = base * 1.12
    end
    local fit = math.min((vp.X - 24) / base.X, (vp.Y - 24) / base.Y)
    local scale = math.clamp(math.min(self.UserScale, fit), 0.45, 1.5)
    return base, scale, compact
end

---------------------------------------------------------------------
-- Build
---------------------------------------------------------------------
function Window:_build()
    local S = self.S
    local base, scale, compact = self:_metrics()
    self.Compact = compact
    self.Base = base

    local Gui = NewScreenGui("SlimeUI2", 9999)
    self.Gui = Gui
    local Holder = New("Frame", {
        Name = "Window",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(base.X, base.Y),
        BackgroundTransparency = 1,
        Visible = false,
        Parent = Gui,
    })
    self.Holder = Holder
    self.Scale = New("UIScale", { Scale = scale, Parent = Holder })

    local Main = New("CanvasGroup", {
        Name = "Main",
        Size = UDim2.fromScale(1, 1),
        GroupTransparency = 1,
        ZIndex = 2,
        Parent = Holder,
    }, { Corner(S.R.Window) })
    Bind(Main, { BackgroundColor3 = "Window" })
    self.Main = Main
    local edge = Stroke(WHITE, S.Tech and 0 or 0.92, 1, Main)
    if S.Tech then
        -- Tech: a frame that is brighter at the top
        New("UIGradient", {
            Rotation = 90,
            Transparency = NumberSequence.new({ NSK(0, 0.84), NSK(0.34, 0.95), NSK(1, 0.93) }),
            Parent = edge,
        })
    end
    self.Edge = edge

    -- Tech: the bright line the window turns into while hiding / showing
    self.Flash = New("Frame", {
        Name = "Flash",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = WHITE,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 4,
        Parent = Holder,
    }, { Corner(2) })
    local fg = New("UIGradient", { Parent = self.Flash })
    Hook(function(T)
        fg.Color = ColorSequence.new({ CSK(0, T.B), CSK(0.5, T.A), CSK(1, T.B) })
    end)

    self:_buildSidebar()
    self:_buildHeader()

    self.Pages = New("Frame", {
        Name = "Pages",
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Parent = Main,
    })

    -- Move bar under the window (drag it to move)
    local bar = New("Frame", {
        Name = "MoveBar",
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 1, 12),
        Size = UDim2.fromOffset(120, S.Tech and 4 or 6),
        BorderSizePixel = 0,
        ZIndex = 3,
        Parent = Holder,
    }, { Corner("full") })
    Bind(bar, { BackgroundColor3 = function(T)
        return S.Tech and RGB(46, 50, 59) or RGB(50, 55, 65)
    end })
    local barHit = New("TextButton", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, 40, 0, 24),
        BackgroundTransparency = 1,
        Text = "",
        Parent = bar,
    })
    self.MoveBar = bar
    self:_on(barHit.MouseEnter, function()
        Tween(bar, 0.25, { Size = UDim2.fromOffset(150, S.Tech and 4 or 6), BackgroundColor3 = Theme.T.Sub })
    end)
    self:_on(barHit.MouseLeave, function()
        Tween(bar, 0.3, { Size = UDim2.fromOffset(120, S.Tech and 4 or 6), BackgroundColor3 = S.Tech and RGB(46, 50, 59) or RGB(50, 55, 65) })
    end)
    self:_on(barHit.InputBegan, function(input)
        self:_dragStart(input)
    end)

    -- Resize corner
    local grip = New("TextButton", {
        Name = "Resize",
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, 6, 1, 6),
        Size = UDim2.fromOffset(26, 26),
        BackgroundTransparency = 1,
        Text = "",
        ZIndex = 5,
        Visible = self.Opts.Resizable ~= false,
        Parent = Holder,
    })
    local arc = New("Frame", {
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -6, 1, -6),
        Size = UDim2.fromOffset(S.R.Window * 2, S.R.Window * 2),
        BackgroundTransparency = 1,
        Parent = grip,
    }, { Corner("full") })
    local arcStroke = Stroke(WHITE, 1, 3, arc)
    local arcClip = New("Frame", {
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, 0, 1, 0),
        Size = UDim2.fromOffset(S.R.Window + 8, S.R.Window + 8),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Parent = grip,
    })
    arc.Parent = arcClip
    arc.Position = UDim2.new(1, -2, 1, -2)
    self:_on(grip.MouseEnter, function()
        Tween(arcStroke, 0.2, { Transparency = 0.5 })
    end)
    self:_on(grip.MouseLeave, function()
        if not self._resizing then
            Tween(arcStroke, 0.3, { Transparency = 1 })
        end
    end)
    self:_on(grip.InputBegan, function(input)
        if not IsClick(input) then
            return
        end
        self._resizing = { start = input.Position, base = self.Base }
        local c
        c = input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                c:Disconnect()
                self._resizing = nil
                Tween(arcStroke, 0.3, { Transparency = 1 })
            end
        end)
    end)
    self.Grip = grip

    -- dragging and resizing follow the pointer
    self:_on(UserInputService.InputChanged, function(input)
        if not IsMove(input) then
            return
        end
        if self._drag then
            local d = input.Position - self._drag.start
            local p = self._drag.pos
            Tween(Holder, 0.1, { Position = UDim2.new(p.X.Scale, p.X.Offset + d.X, p.Y.Scale, p.Y.Offset + d.Y) })
        elseif self._resizing then
            local d = (input.Position - self._resizing.start) / self.Scale.Scale
            local b = self._resizing.base
            local minS = self.Compact and Vector2.new(560, 360) or Vector2.new(760, 480)
            self.Opts.Size = Vector2.new(math.max(minS.X, b.X + d.X * 2), math.max(minS.Y, b.Y + d.Y * 2))
            self:_applyLayout(false)
        end
    end)

    -- Toggle key
    self:_on(UserInputService.InputBegan, function(input, gpe)
        if gpe or self._binding then
            return
        end
        if self.ToggleKey and input.KeyCode == self.ToggleKey then
            self:Toggle()
        end
    end)

    if workspace.CurrentCamera then
        self:_on(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), function()
            self:_applyLayout(false)
        end)
    end
    self:_applyLayout(false)
end

function Window:_dragStart(input)
    if not IsClick(input) then
        return
    end
    self._drag = { start = input.Position, pos = self.Holder.Position }
    self:_closeMenu()
    local c
    c = input.Changed:Connect(function()
        if input.UserInputState == Enum.UserInputState.End then
            c:Disconnect()
            self._drag = nil
            self:_clampPosition()
        end
    end)
end

-- Keep the window on screen
function Window:_clampPosition()
    local vp = self.Gui.AbsoluteSize
    local s = self.Scale.Scale
    local w, h = self.Base.X * s, self.Base.Y * s
    local p = self.Holder.Position
    local x = math.clamp(p.X.Offset, -vp.X / 2 + 60 - w / 2, vp.X / 2 - 60 + w / 2)
    local y = math.clamp(p.Y.Offset, -vp.Y / 2 + h / 2, math.max(-vp.Y / 2 + h / 2, vp.Y / 2 + h / 2 - 60))
    if x ~= p.X.Offset or y ~= p.Y.Offset then
        Tween(self.Holder, 0.3, { Position = UDim2.new(0.5, x, 0.5, y) })
    end
end

---------------------------------------------------------------------
-- Sidebar: logo, title, search, tabs, key card
---------------------------------------------------------------------
function Window:_buildSidebar()
    local S, Main = self.S, self.Main
    local side = New("Frame", {
        Name = "Sidebar",
        Size = UDim2.new(0, S.SideW, 1, 0),
        ClipsDescendants = true,
        Parent = Main,
    })
    Bind(side, { BackgroundColor3 = "Sidebar" })
    Bind(New("Frame", {
        Name = "Line",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.fromScale(1, 0),
        Size = UDim2.new(0, 1, 1, 0),
        BorderSizePixel = 0,
        Parent = side,
    }), { BackgroundColor3 = "SideLine" })
    self.Side = side

    -- brand: mascot (or a custom logo) + title + subtitle; dragging it moves the window
    local brand = New("Frame", {
        Name = "Brand",
        Position = UDim2.fromOffset(18, 18),
        Size = UDim2.new(1, -30, 0, S.Tech and 34 or 42),
        BackgroundTransparency = 1,
        Parent = side,
    })
    local logoSize = S.Tech and 34 or 42
    self.Logo = UI.Logo(brand, self, UDim2.fromOffset(logoSize, logoSize))
    local tx = logoSize + 11
    self.TitleLabel = Bind(Text({
        Name = "Title",
        Position = UDim2.fromOffset(tx, S.Tech and 0 or 1),
        Size = UDim2.new(1, -tx, 0, S.Tech and 19 or 23),
        Text = self.Title,
        TextSize = S.Tech and 16 or 20,
        FontFace = S.Title,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = brand,
    }), { TextColor3 = "Text" })
    self.SubLabel = Bind(Text({
        Name = "Subtitle",
        Position = UDim2.fromOffset(tx, S.Tech and 20 or 24),
        Size = UDim2.new(1, -tx, 0, 15),
        Text = self.Subtitle,
        TextSize = S.Tech and 11 or 12,
        FontFace = S.Tech and S.Mono or F(W_REG),
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = brand,
    }), { TextColor3 = "Sub" })
    self.Brand = brand
    local dragHit = New("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Parent = brand })
    self:_on(dragHit.InputBegan, function(input)
        self:_dragStart(input)
    end)

    -- search pill: opens the command palette (also Ctrl+K)
    local search = New("TextButton", {
        Name = "Search",
        Position = UDim2.fromOffset(14, S.Tech and 70 or 76),
        Size = UDim2.new(1, -28, 0, S.Tech and 36 or 38),
        AutoButtonColor = false,
        Text = "",
        Parent = side,
    }, { Corner(S.R.Search) })
    Bind(search, { BackgroundColor3 = "Field" })
    Bind(Stroke(WHITE, 0, 1, search), { Color = "FieldLine" })
    Bind(Icon("search", {
        Name = "Glass",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 12, 0.5, 0),
        Size = UDim2.fromOffset(16, 16),
        Parent = search,
    }), { ImageColor3 = "Sub" })
    local searchText = Bind(Text({
        Name = "Label",
        Position = UDim2.fromOffset(38, 0),
        Size = UDim2.new(1, -96, 1, 0),
        Text = "Search",
        TextSize = 13,
        Parent = search,
    }), { TextColor3 = "Label" })
    local chip = New("Frame", {
        Name = "Shortcut",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -8, 0.5, 0),
        Size = UDim2.fromOffset(44, 20),
        Parent = search,
    }, { Corner(S.Tech and 5 or 10) })
    Bind(chip, { BackgroundColor3 = "Chip" })
    Bind(Text({
        Size = UDim2.fromScale(1, 1),
        Text = "Ctrl K",
        TextSize = 11,
        FontFace = S.Tech and S.Mono or F(W_MED),
        TextXAlignment = Enum.TextXAlignment.Center,
        Parent = chip,
    }), { TextColor3 = "Label" })
    UI.Hover(search, search, 0, 0)
    UI.Press(search, 0.97)
    self:_on(search.MouseButton1Click, function()
        self:OpenSearch()
    end)
    self.Search, self.SearchText, self.SearchChip = search, searchText, chip

    -- Tech: "MODULES" over the tab list
    if S.Tech then
        self.ModulesLabel = Bind(Text({
            Name = "Modules",
            Position = UDim2.fromOffset(24, 124),
            Size = UDim2.fromOffset(120, 14),
            Text = "MODULES",
            TextSize = 11,
            FontFace = S.Mono,
            Parent = side,
        }), { TextColor3 = "Faint" })
    end

    -- tab list with the selection indicator
    local list = New("ScrollingFrame", {
        Name = "Tabs",
        Position = UDim2.fromOffset(14, S.Tech and 146 or 130),
        Size = UDim2.new(1, -28, 1, -(S.Tech and 146 or 130) - 96),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 0,
        CanvasSize = UDim2.new(),
        ClipsDescendants = not S.Tech,
        Parent = side,
    })
    self.TabList = list
    local ind = New("Frame", {
        Name = "Indicator",
        Size = UDim2.new(1, 0, 0, S.TabH),
        BackgroundColor3 = WHITE,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 1,
        Parent = list,
    }, { Corner(S.R.Tab) })
    self.Indicator = ind
    if S.Tech then
        -- soft accent box, hairline, and a gradient bar at the sidebar's left edge
        local st = Stroke(WHITE, 1, 1, ind)
        local bar = New("Frame", {
            Name = "Bar",
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, -14, 0.5, 0),
            Size = UDim2.fromOffset(3, 16),
            BackgroundColor3 = WHITE,
            BorderSizePixel = 0,
            Parent = ind,
        }, { Corner(2) })
        AccentGradient(bar, 90)
        Hook(function(T)
            ind.BackgroundColor3 = T.A
            st.Color = T.A
        end)
        self._indStroke, self._indBar = st, bar
    else
        AccentGradient(ind, 0)
    end

    -- key card at the bottom
    self.KeyCard = UI.KeyCard(side, self)
end

---------------------------------------------------------------------
-- Header: title, subtitle, running pill, Hide button
---------------------------------------------------------------------
function Window:_buildHeader()
    local S, Main = self.S, self.Main
    local head = New("Frame", {
        Name = "Header",
        BackgroundTransparency = 1,
        Parent = Main,
    })
    self.Head = head
    local dragHit = New("TextButton", { Name = "Drag", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Parent = head })
    self:_on(dragHit.InputBegan, function(input)
        self:_dragStart(input)
    end)
    if S.Tech then
        self.Crumb = Bind(Text({
            Name = "Crumb",
            Position = UDim2.fromOffset(0, 18),
            Size = UDim2.new(1, -280, 0, 14),
            Text = "",
            TextSize = 11,
            FontFace = S.Mono,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = head,
        }), { TextColor3 = "Faint" })
    end
    self.HeadTitle = Bind(Text({
        Name = "Title",
        Position = UDim2.fromOffset(0, S.Tech and 36 or 18),
        Size = UDim2.new(1, -280, 0, S.Tech and 30 or 36),
        Text = "",
        TextSize = S.Tech and 26 or 30,
        FontFace = S.Title,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = head,
    }), { TextColor3 = "Text" })
    New("UIScale", { Name = "Jelly", Parent = self.HeadTitle })
    if not S.Tech then
        self.HeadSub = Bind(Text({
            Name = "Subtitle",
            Position = UDim2.fromOffset(0, 55),
            Size = UDim2.new(1, -280, 0, 17),
            Text = "",
            TextSize = 13,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = head,
        }), { TextColor3 = "Sub" })
    end

    -- Hide button
    local h = S.Tech and 32 or 36
    local hide = New("TextButton", {
        Name = "Hide",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -(S.Tech and 20 or 22), 0, S.Tech and 30 or 22),
        Size = UDim2.fromOffset(S.Tech and 74 or 82, h),
        AutoButtonColor = false,
        BackgroundTransparency = 1,
        Text = "",
        ZIndex = 3,
        Parent = Main,
    }, { Corner(S.Tech and S.R.Button or "full") })
    Bind(hide, { BackgroundColor3 = "Text" })
    Bind(Stroke(WHITE, 0, 1, hide), { Color = "Border" })
    Bind(Icon("chevron-up", {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 11, 0.5, 0),
        Size = UDim2.fromOffset(16, 16),
        Parent = hide,
    }), { ImageColor3 = "Label" })
    Bind(Text({
        Position = UDim2.fromOffset(33, 0),
        Size = UDim2.new(1, -38, 1, 0),
        Text = "Hide",
        TextSize = 13,
        FontFace = F(W_MED),
        Parent = hide,
    }), { TextColor3 = "Label" })
    UI.Hover(hide, hide, 1, 0.955)
    UI.Press(hide)
    self:_on(hide.MouseButton1Click, function()
        self:_hideToIsland()
    end)
    self.HideButton = hide

    -- "4 running" / "Resting"
    self.Pill = UI.RunningPill(Main, self, hide)
end

---------------------------------------------------------------------
-- Layout: sizes everything for the current screen; re-runs when the screen size changes
---------------------------------------------------------------------
function Window:_applyLayout(animated)
    local S = self.S
    local base, scale, compact = self:_metrics()
    local changed = compact ~= self.Compact
    self.Compact, self.Base = compact, base
    local sideW = compact and 68 or S.SideW
    local headH = compact and 70 or (S.Tech and 80 or 86)
    local padL, padR = compact and 18 or (S.Tech and 24 or 26), compact and 16 or (S.Tech and 20 or 22)

    if self.Visible and not self._animating then
        if animated then
            Tween(self.Holder, 0.4, { Size = UDim2.fromOffset(base.X, base.Y) })
            Tween(self.Scale, 0.4, { Scale = scale })
        else
            self.Holder.Size = UDim2.fromOffset(base.X, base.Y)
            self.Scale.Scale = scale
        end
    elseif not self._animating then
        self.Holder.Size = UDim2.fromOffset(base.X, base.Y)
        self.Scale.Scale = scale
    end

    self.Side.Size = UDim2.new(0, sideW, 1, 0)
    self.Head.Position = UDim2.fromOffset(sideW + padL, 0)
    self.Head.Size = UDim2.new(1, -sideW - padL - padR, 0, headH)
    self.Pages.Position = UDim2.fromOffset(sideW + padL - 6, headH)
    self.Pages.Size = UDim2.new(1, -sideW - padL - padR + 12, 1, -headH - 10)

    -- sidebar: full (titles, search pill, key card) or an icon rail
    self.TitleLabel.Visible = not compact
    self.SubLabel.Visible = not compact
    self.Brand.Position = compact and UDim2.fromOffset(17, 16) or UDim2.fromOffset(18, 18)
    self.Search.Position = compact and UDim2.fromOffset(14, 62) or UDim2.fromOffset(14, S.Tech and 70 or 76)
    self.Search.Size = compact and UDim2.fromOffset(40, 40) or UDim2.new(1, -28, 0, S.Tech and 36 or 38)
    self.SearchText.Visible = not compact
    self.SearchChip.Visible = not compact
    if self.ModulesLabel then
        self.ModulesLabel.Visible = not compact
    end
    local listTop = compact and 116 or (S.Tech and 146 or 130)
    self.TabList.Position = UDim2.fromOffset(compact and 10 or 14, listTop)
    self.TabList.Size = UDim2.new(1, compact and -20 or -28, 1, -listTop - (compact and 12 or 96))
    if self.KeyCard then
        self.KeyCard.Visible = not compact
    end
    self.HeadTitle.TextSize = compact and 22 or (S.Tech and 26 or 30)
    if self.HeadSub then
        self.HeadSub.Visible = not compact
    end
    if self.Pill then
        self.Pill.Frame.Visible = not compact
    end
    if changed or self._tabsDirty then
        self._tabsDirty = false
        for _, t in ipairs(self.Tabs) do
            t:_layoutButton()
        end
    end
    self:_relayoutTabs()
    if self.Island then
        self.Island:Refresh()
    end
end

---------------------------------------------------------------------
-- Tabs list
---------------------------------------------------------------------
function Window:_relayoutTabs()
    local S = self.S
    local sorted = table.clone(self.Tabs)
    table.sort(sorted, function(a, b)
        return a.Order < b.Order
    end)
    local h = self.Compact and 44 or S.TabH
    local gap = self.Compact and 6 or S.TabGap
    local y = 0
    for i, t in ipairs(sorted) do
        t.TabButton.Position = UDim2.fromOffset(0, y)
        t.TabButton.Size = UDim2.new(1, 0, 0, h)
        if t.IndexLabel then
            -- Tech numbers the tabs in the order they are shown: 01, 02, ...
            t.IndexLabel.Text = string.format("%02d", i)
        end
        y += h + gap
    end
    self.TabList.CanvasSize = UDim2.fromOffset(0, y)
    self:_moveIndicator(false)
end

function Window:_moveIndicator(animated)
    local S, ind, cur = self.S, self.Indicator, self.Current
    if not cur then
        ind.BackgroundTransparency = 1
        return
    end
    local h = self.Compact and 44 or S.TabH
    local y = cur.TabButton.Position.Y.Offset
    local target = UDim2.fromOffset(0, y)
    local alpha = S.Tech and 0.9 or 0
    if self._indStroke then
        self._indStroke.Transparency = 0.68
    end
    if animated then
        local y0 = ind.Position.Y.Offset
        local top = math.min(y0, y)
        -- stretch over both tabs, then settle on the new one
        Tween(ind, 0.13, { Position = UDim2.fromOffset(0, top), Size = UDim2.new(1, 0, 0, math.abs(y - y0) + h), BackgroundTransparency = alpha }, Enum.EasingStyle.Quad)
        task.delay(0.13, function()
            if self.Current == cur then
                Tween(ind, S.Tech and 0.32 or 0.45, { Position = target, Size = UDim2.new(1, 0, 0, h) }, S.Tech and Enum.EasingStyle.Quint or Enum.EasingStyle.Back)
            end
        end)
    else
        ind.Position = target
        ind.Size = UDim2.new(1, 0, 0, h)
        ind.BackgroundTransparency = alpha
    end
    if self.Drips then
        local d = self.Drips
        local show = not self.Compact
        for _, f in ipairs(d) do
            f.BackgroundTransparency = show and 0 or 1
        end
        if animated then
            Tween(d[1], 0.75, { Position = UDim2.fromOffset(10, y + 4) }, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
            Tween(d[2], 0.95, { Position = UDim2.fromOffset(32, y + h - 12) }, Enum.EasingStyle.Back)
            Tween(d[3], 1.1, { Position = UDim2.fromOffset(148, y + h - 10) }, Enum.EasingStyle.Back)
        else
            d[1].Position = UDim2.fromOffset(10, y + 4)
            d[2].Position = UDim2.fromOffset(32, y + h - 12)
            d[3].Position = UDim2.fromOffset(148, y + h - 10)
        end
    end
end

function Window:SelectTab(tab)
    if type(tab) == "string" then
        for _, t in ipairs(self.Tabs) do
            if t.Name == tab then
                tab = t
                break
            end
        end
    end
    if type(tab) ~= "table" or self.Current == tab then
        return
    end
    local S = self.S
    local prev = self.Current
    self.Current = tab
    self:_closeMenu()
    for _, t in ipairs(self.Tabs) do
        t.Page.Visible = t == tab
        t:_paint()
    end
    self:_moveIndicator(prev ~= nil)

    local dir = (prev and prev.Order > tab.Order) and -1 or 1
    self.HeadTitle.Text = tab.Name
    if self.HeadSub then
        self.HeadSub.Text = tab.Description
    end
    if self.Crumb then
        self.Crumb.Text = string.upper(self.Subtitle .. " / " .. (tab.Description ~= "" and tab.Description or tab.Name))
    end
    if prev then
        if S.Tech then
            UI.Scramble(self.HeadTitle, tab.Name, 0.36)
        else
            local js = self.HeadTitle.Jelly
            js.Scale = 0.8
            Tween(js, 0.6, { Scale = 1 }, Enum.EasingStyle.Elastic)
        end
        tab.Page.Position = UDim2.fromOffset(0, 18 * dir)
        Tween(tab.Page, 0.45, { Position = UDim2.fromOffset(0, 0) })
        UI.Pop(tab.Page)
    end
    tab.IconScale.Scale = 0.7
    Tween(tab.IconScale, 0.5, { Scale = 1 }, Enum.EasingStyle.Back)
end

---------------------------------------------------------------------
-- Show / hide
---------------------------------------------------------------------
function Window:_islandCenter()
    local isl = self.Island
    local h = isl and isl.Root.Size.Y.Offset or 44
    return UDim2.new(0.5, 0, 0, 10 + h / 2)
end

function Window:_blur(on)
    if on then
        if not self.BlurFx or not self.BlurFx.Parent then
            self.BlurFx = New("BlurEffect", { Name = "SlimeUIBlur", Size = 0, Parent = Lighting })
        end
        Tween(self.BlurFx, 0.45, { Size = 10 })
    elseif self.BlurFx then
        Tween(self.BlurFx, 0.3, { Size = 0 })
    end
end

function Window:SetVisible(v)
    v = v and true or false
    if v == self.Visible or self.Destroyed then
        return
    end
    self.Visible = v
    self:_closeMenu()
    if self.Cmd then
        self.Cmd:Close()
    end
    local S, Holder, Main = self.S, self.Holder, self.Main
    local _, s = self:_metrics()
    local useIsland = self.Island ~= nil
    self._animating = true
    local token = {}
    self._visToken = token
    local function done(after)
        task.delay(after, function()
            if self._visToken == token then
                self._animating = false
                if not self.Visible then
                    Holder.Visible = false
                end
                self:_applyLayout(false)
            end
        end)
    end
    if self.Backdrop then
        Tween(self.Backdrop, v and 0.6 or 0.2, { GroupTransparency = (v and self.BackdropOn) and 0 or 1 })
    end
    if v then
        self:_blur(self.BlurEnabled)
        local back = self._restore or UDim2.fromScale(0.5, 0.5)
        Holder.Size = UDim2.fromOffset(self.Base.X, self.Base.Y)
        Holder.Visible = true
        if useIsland and self._collapsed then
            local isl = self.Island
            isl:Gulp()
            Holder.Position = self:_islandCenter()
            if S.Tech then
                -- CRT on: a line leaves the island, widens, then opens up
                local iw = isl.Root.Size.X.Offset
                self.Scale.Scale = s
                Holder.Size = UDim2.fromOffset(iw / s, 3 / s)
                Main.GroupTransparency = 0.5
                self.Flash.BackgroundTransparency = 0
                Tween(Holder, 0.3, { Position = back, Size = UDim2.fromOffset(self.Base.X, 3 / s) }, Enum.EasingStyle.Quint)
                task.delay(0.3, function()
                    if self._visToken == token then
                        Tween(Holder, 0.34, { Size = UDim2.fromOffset(self.Base.X, self.Base.Y) }, Enum.EasingStyle.Quint)
                        Tween(Main, 0.3, { GroupTransparency = 0 })
                        Tween(self.Flash, 0.35, { BackgroundTransparency = 1 })
                    end
                end)
                done(0.7)
            else
                -- Slime spits the window back out of the island
                self.Scale.Scale = s * 0.06
                Main.GroupTransparency = 0.2
                Tween(Holder, 0.7, { Position = back }, Enum.EasingStyle.Back)
                Tween(self.Scale, 0.7, { Scale = s }, Enum.EasingStyle.Back)
                Tween(Main, 0.25, { GroupTransparency = 0 })
                done(0.75)
            end
        else
            Holder.Position = back
            if self._introShow then
                -- the intro already placed and is animating the window
                self._introShow = nil
                Main.GroupTransparency = 0
                done(S.Tech and 0.1 or 1.15)
            else
                self.Scale.Scale = s * (S.Tech and 0.96 or 0.9)
                Tween(self.Scale, S.Tech and 0.45 or 0.8, { Scale = s }, S.Tech and Enum.EasingStyle.Quint or Enum.EasingStyle.Elastic)
                Tween(Main, 0.3, { GroupTransparency = 0 })
                done(0.5)
            end
        end
        self._collapsed = false
        if self.Island then
            self.Island:Refresh()
        end
    else
        self:_blur(false)
        self._restore = Holder.Position
        if useIsland then
            self._collapsed = true
            local isl = self.Island
            local target = self:_islandCenter()
            if S.Tech then
                -- CRT off: squash to a bright line, then the line flies into the island
                self.Flash.BackgroundTransparency = 1
                Tween(self.Flash, 0.16, { BackgroundTransparency = 0 })
                Tween(Holder, 0.22, { Size = UDim2.fromOffset(self.Base.X, 3 / s) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
                Tween(Main, 0.22, { GroupTransparency = 0.5 })
                task.delay(0.22, function()
                    if self._visToken ~= token then
                        return
                    end
                    Tween(Holder, 0.36, { Position = target, Size = UDim2.fromOffset(isl.Root.Size.X.Offset / s, 2 / s) }, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
                    Tween(Main, 0.25, { GroupTransparency = 1 })
                    task.delay(0.26, function()
                        Tween(self.Flash, 0.12, { BackgroundTransparency = 1 })
                    end)
                end)
                task.delay(0.55, function()
                    if self._visToken == token then
                        isl:Gulp()
                        isl:Refresh()
                    end
                end)
                done(0.62)
            else
                -- Slime: a little squash, then the island slurps the window up
                Tween(self.Scale, 0.1, { Scale = s * 1.03 }, Enum.EasingStyle.Quad)
                task.delay(0.1, function()
                    if self._visToken ~= token then
                        return
                    end
                    Tween(Holder, 0.5, { Position = target }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
                    Tween(self.Scale, 0.5, { Scale = s * 0.05 }, Enum.EasingStyle.Back, Enum.EasingDirection.In)
                    task.delay(0.3, function()
                        Tween(Main, 0.2, { GroupTransparency = 1 })
                    end)
                end)
                task.delay(0.55, function()
                    if self._visToken == token then
                        isl:Gulp()
                        isl:Refresh()
                    end
                end)
                done(0.65)
            end
        else
            Tween(self.Scale, 0.22, { Scale = s * 0.93 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            Tween(Main, 0.22, { GroupTransparency = 1 })
            done(0.25)
        end
        if self.Island then
            self.Island:Refresh()
        end
    end
end

function Window:Toggle()
    self:SetVisible(not self.Visible)
end

function Window:_hideToIsland()
    self:SetVisible(false)
    if not self._hintShown then
        self._hintShown = true
        local how = self.Island and "Click the island at the top" or "Use the floating button"
        if self.ToggleKey then
            how = how .. " or press " .. self.ToggleKey.Name
        end
        self:Notify({ Title = self.Title .. " is hidden", Content = how .. " to open it again.", Icon = "eye-off", Duration = 4 })
    end
end

function Window:SetScale(s)
    self.UserScale = math.clamp(tonumber(s) or 1, 0.5, 1.5)
    self:_applyLayout(true)
end

function Window:SetBlur(on)
    self.BlurEnabled = on and true or false
    if self.Visible then
        self:_blur(self.BlurEnabled)
    end
end

function Window:Zoom(on)
    if on == nil then
        on = not self.Zoomed
    end
    self.Zoomed = on
    self:_applyLayout(true)
end

-- Colour palette: Slime / Berry / Honey / Ocean (Slime style), Matrix / Ember / Neon / Ice (Tech)
function Window:SetPalette(name)
    local set = SlimeUI.Palettes[self.Style]
    if not set[name or ""] then
        return false
    end
    Theme.Build(self.S, name)
    self.Palette = name
    Repaint(true)
    self:_saveLook()
    return true
end

function Window:_saveLook()
    local all = ReadJSON(SlimeUI.Folder .. "/look.json") or {}
    all[self.Style] = { Palette = self.Palette, Fx = self.BackdropOn, Notify = self.IslandNotify }
    if typeof(writefile) == "function" then
        WriteJSON(SlimeUI.Folder .. "/look.json", all)
    end
end

-- How many feature toggles are on (Settings toggles do not count)
function Window:_runningCount()
    local n = 0
    for _, t in ipairs(self._toggles) do
        if t.Api.Value and not t.Tab.IsSettings then
            n += 1
        end
    end
    return n
end

function Window:Destroy()
    if self.Destroyed then
        return
    end
    self.Destroyed = true
    self:_closeMenu()
    for _, c in ipairs(self._conns) do
        pcall(function()
            c:Disconnect()
        end)
    end
    table.clear(self._conns)
    if self.BlurFx then
        local fx = self.BlurFx
        Tween(fx, 0.25, { Size = 0 })
        task.delay(0.3, function()
            fx:Destroy()
        end)
    end
    Tween(self.Main, 0.25, { GroupTransparency = 1 })
    Tween(self.Scale, 0.25, { Scale = self.Scale.Scale * 0.92 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
    local gui = self.Gui
    task.delay(0.3, function()
        gui:Destroy()
    end)
    if env.__SlimeUIWindow == self then
        env.__SlimeUIWindow = nil
    end
end

-- >>> Elements.lua
---------------------------------------------------------------------
-- Tabs, sections and elements (sizes and colours follow the Slime / Tech mockups)
---------------------------------------------------------------------
local ElementNames = { "Toggle", "Slider", "Button", "Dropdown", "Segmented", "Keybind", "Input", "Label", "Paragraph", "KeyStatus" }

function Window:Tab(a, b, c)
    local o = type(a) == "table" and a or { Name = a, Icon = b, Description = c }
    local S = self.S
    self._tabN = (self._tabN or 0) + 1
    local t = setmetatable({
        Window = self,
        Name = o.Name or ("Tab " .. self._tabN),
        Icon = o.Icon,
        Description = o.Description or "",
        Order = o.Order or o._order or self._tabN,
        IsSettings = o._settings == true,
        Index = self._tabN,
        Sections = {},
        Elements = {},
    }, Tab)

    local btn = New("TextButton", {
        Name = "Tab",
        Size = UDim2.new(1, 0, 0, S.TabH),
        BackgroundColor3 = WHITE,
        BackgroundTransparency = 1,
        AutoButtonColor = false,
        Text = "",
        ZIndex = 2,
        Parent = self.TabList,
    }, { Corner(S.R.Tab) })
    local iconBox = New("Frame", {
        Name = "Icon",
        AnchorPoint = Vector2.new(0, 0.5),
        Size = UDim2.fromOffset(S.Tech and 17 or 19, S.Tech and 17 or 19),
        BackgroundTransparency = 1,
        ZIndex = 3,
        Parent = btn,
    })
    t.IconScale = New("UIScale", { Parent = iconBox })
    local img = GetIcon(o.Icon)
    if img then
        t.Glyph = New("ImageLabel", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Image = img,
            ScaleType = Enum.ScaleType.Fit,
            ZIndex = 3,
            Parent = iconBox,
        })
    else
        t.Glyph = Text({
            Size = UDim2.fromScale(1, 1),
            Text = string.upper(string.sub(t.Name, 1, 1)),
            TextSize = 15,
            FontFace = F(W_BOLD),
            TextXAlignment = Enum.TextXAlignment.Center,
            ZIndex = 3,
            Parent = iconBox,
        })
    end
    t.NameLabel = Text({
        Name = "Name",
        Size = UDim2.new(1, -(S.Tech and 74 or 56), 1, 0),
        Text = t.Name,
        TextSize = S.Tech and 14 or 16,
        FontFace = S.Tech and F(W_MED) or S.Title,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 3,
        Parent = btn,
    })
    if S.Tech then
        t.IndexLabel = Text({
            Name = "Index",
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -10, 0.5, 0),
            Size = UDim2.fromOffset(26, 14),
            Text = string.format("%02d", t.IsSettings and #self.Tabs + 1 or t.Index),
            TextSize = 11,
            FontFace = S.Mono,
            TextXAlignment = Enum.TextXAlignment.Right,
            ZIndex = 3,
            Parent = btn,
        })
    end
    t.TabButton, t.IconBox = btn, iconBox

    t.Page = New("ScrollingFrame", {
        Name = "Page",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 0,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        Visible = false,
        Parent = self.Pages,
    }, { List(12), Pad(6, 6, 20, 6) })

    self:_on(btn.MouseEnter, function()
        if self.Current ~= t then
            Tween(btn, 0.15, { BackgroundTransparency = 0.955 })
        end
        Tween(t.IconScale, 0.3, { Scale = 1.1 }, Enum.EasingStyle.Back)
    end)
    self:_on(btn.MouseLeave, function()
        Tween(btn, 0.2, { BackgroundTransparency = 1 })
        Tween(t.IconScale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
    end)
    self:_on(btn.MouseButton1Click, function()
        btn.BackgroundTransparency = 1
        self:SelectTab(t)
    end)

    table.insert(self.Tabs, t)
    if not t.IsSettings then
        table.insert(self._cmds, {
            Title = "Open " .. t.Name,
            Group = "Tab",
            Rank = 3,
            Run = function()
                if not self.Visible then
                    self:SetVisible(true)
                end
                self:SelectTab(t)
            end,
        })
    end
    t:_layoutButton()
    Hook(function()
        t:_paint()
    end)
    self:_relayoutTabs()
    if not self.Current and not t.IsSettings then
        self:SelectTab(t)
    end
    return t
end
Window.AddTab = Window.Tab

function Tab:_layoutButton()
    local S, compact = self.Window.S, self.Window.Compact
    if compact then
        self.IconBox.AnchorPoint = Vector2.new(0.5, 0.5)
        self.IconBox.Position = UDim2.fromScale(0.5, 0.5)
    else
        self.IconBox.AnchorPoint = Vector2.new(0, 0.5)
        self.IconBox.Position = UDim2.new(0, S.Tech and 10 or 14, 0.5, 0)
    end
    self.NameLabel.Position = UDim2.fromOffset(S.Tech and 38 or 45, 0)
    self.NameLabel.Visible = not compact
    if self.IndexLabel then
        self.IndexLabel.Visible = not compact
    end
end

function Tab:_paint()
    local W, T = self.Window, Theme.T
    local on = W.Current == self
    local tech = W.S.Tech
    local nameC, iconC
    if tech then
        nameC = on and T.Text or T.KnobOff
        iconC = on and T.AText or T.KnobOff
    else
        nameC = on and T.Ink or T.Label
        iconC = nameC
    end
    Tween(self.NameLabel, 0.25, { TextColor3 = nameC })
    self.NameLabel.FontFace = tech and F(W_MED) or W.S.Title
    if self.Glyph:IsA("ImageLabel") then
        Tween(self.Glyph, 0.25, { ImageColor3 = iconC })
    else
        self.Glyph.TextColor3 = iconC
    end
    if self.IndexLabel then
        self.IndexLabel.TextColor3 = on and T.AText or RGB(61, 66, 75)
    end
end

function Tab:Select()
    self.Window:SelectTab(self)
end

function Tab:_next()
    self._n = (self._n or 0) + 1
    return self._n
end

-- Things added to a tab go into its page, or into a column (see Tab:Columns)
function Tab:_host()
    return self._column or self.Page
end

function Tab:Section(name)
    local S = Theme.Style
    local sec = setmetatable({ Tab = self, Window = self.Window, Rows = {}, Name = name }, Section)
    local holder = New("Frame", {
        Name = "Section",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = self:_next(),
        Parent = self:_host(),
    }, { List(8) })
    if name and name ~= "" then
        Bind(Text({
            Name = "Title",
            Size = UDim2.new(1, 0, 0, S.Tech and 14 or 18),
            Text = S.Tech and string.upper(name) or name,
            TextSize = S.Tech and 11 or 15,
            FontFace = S.Tech and S.Mono or S.Title,
            LayoutOrder = 0,
            Parent = holder,
        }, { Pad(0, 0, 0, S.Tech and 4 or 6) }), { TextColor3 = S.Tech and "Faint" or "Label" })
    end
    local card = UI.Card(holder, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1 })
    List(0).Parent = card
    if not S.Tech then
        Pad(6, 4, 6, 4).Parent = card
    end
    sec.Holder, sec.Card = holder, card
    table.insert(self.Sections, sec)
    self._section = sec
    return sec
end
Tab.AddSection = Tab.Section

function Tab:_current()
    if not self._section then
        self:Section(nil)
    end
    return self._section
end

for _, n in ipairs(ElementNames) do
    Tab[n] = function(self, ...)
        local s = self:_current()
        return s[n](s, ...)
    end
    Tab["Add" .. n] = Tab[n]
end
Tab.Textbox = Tab.Input
Tab.AddTextbox = Tab.Input

---------------------------------------------------------------------
-- Rows
---------------------------------------------------------------------
-- o = { Name, Description, Height, Right (px kept free on the right), Top, Kind, SearchName, Auto }
local function Row(sec, o)
    local S = Theme.Style
    local px = S.Tech and 16 or 14
    local desc = o.Description
    local h = o.Height or (desc and 60 or 48)
    local row = New("Frame", {
        Name = o.Kind or "Row",
        Size = UDim2.new(1, 0, 0, o.Auto and 0 or h),
        AutomaticSize = o.Auto and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
        BackgroundTransparency = 1,
        LayoutOrder = #sec.Rows + 1,
        Parent = sec.Card,
    })
    local sep = New("Frame", {
        Name = "Sep",
        Size = UDim2.new(1, 0, 0, 1),
        BorderSizePixel = 0,
        Visible = #sec.Rows > 0,
        Parent = row,
    })
    Bind(sep, { BackgroundColor3 = "RowLine" })
    local nameL, descL
    if o.Name then
        local top = o.Top or (desc and 11 or 0)
        nameL = Bind(Text({
            Name = "Name",
            Position = UDim2.fromOffset(px, top),
            Size = UDim2.new(1, -px - (o.Right or 120), 0, (desc or o.Top) and 18 or h),
            Text = o.Name,
            TextSize = 14,
            FontFace = F(S.Tech and W_MED or W_SEMI),
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = row,
        }), { TextColor3 = "Text" })
        if desc then
            descL = Bind(Text({
                Name = "Desc",
                Position = UDim2.fromOffset(px, top + 20),
                Size = UDim2.new(1, -px - (o.Right or 120), 0, 16),
                Text = desc,
                TextSize = 12,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = row,
            }), { TextColor3 = "Sub" })
        end
    end
    local entry = { Row = row, Sep = sep, Name = string.lower(o.SearchName or o.Name or "") }
    table.insert(sec.Rows, entry)
    table.insert(sec.Tab.Elements, entry)
    return row, nameL, descL, px
end

local function Flag(o, api, value)
    if o.Flag then
        SlimeUI.Flags[o.Flag] = value
        SlimeUI.Options[o.Flag] = api
    end
end

local function SetFlag(o, value)
    if o.Flag then
        SlimeUI.Flags[o.Flag] = value
    end
end

---------------------------------------------------------------------
-- Toggle: Slime 48x28 pill with a 20 px knob, Tech 40x22 with a square knob
---------------------------------------------------------------------
function Section:Toggle(a, b, c)
    local o = type(a) == "table" and a or { Name = a, Default = b, Callback = c }
    local S, W, sec = Theme.Style, self.Window, self
    local stateLine = S.Tech and not o.Description
    local row, _, descL, px = Row(self, {
        Name = o.Name,
        Description = o.Description or (stateLine and "OFF" or nil),
        Right = 84,
        Kind = "Toggle",
    })
    if stateLine then
        descL.FontFace = S.Mono
        descL.TextSize = 11
    end
    local SW, SH, KS, KI = 48, 28, 20, 4
    if S.Tech then
        SW, SH, KS, KI = 40, 22, 16, 3
    end
    local hit = New("TextButton", { Name = "Hit", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Parent = row })
    local track = New("TextButton", {
        Name = "Switch",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -px, 0.5, 0),
        Size = UDim2.fromOffset(SW, SH),
        AutoButtonColor = false,
        Text = "",
        ZIndex = 2,
        Parent = row,
    }, { Corner(S.Tech and 7 or "full") })
    local grad = New("UIGradient", { Enabled = false, Parent = track })
    local edge = Stroke(WHITE, 1, 1, track)
    local state = o.Default == true
    local knob = New("Frame", {
        Name = "Knob",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, state and (SW - KS - KI) or KI, 0.5, 0),
        Size = UDim2.fromOffset(KS, KS),
        BorderSizePixel = 0,
        ZIndex = 3,
        Parent = track,
    }, { Corner(S.Tech and 5 or "full") })

    local api = { Type = "Toggle", Value = state }
    local function paint(animated)
        local T = Theme.T
        grad.Color = ColorSequence.new(T.A, T.B)
        grad.Enabled = state
        local props = { BackgroundColor3 = state and WHITE or T.Off }
        local kc = state and T.Ink or T.KnobOff
        if animated then
            Tween(track, 0.35, props)
            Tween(knob, 0.3, { BackgroundColor3 = kc })
        else
            track.BackgroundColor3 = props.BackgroundColor3
            knob.BackgroundColor3 = kc
        end
        edge.Color = T.OffLine
        edge.Transparency = (S.Tech and not state) and 0 or 1
        if stateLine then
            descL.Text = state and "RUNNING" or "OFF"
            descL.TextColor3 = state and T.AText or T.Faint
        end
    end
    Hook(function(_, animated)
        paint(animated)
    end)
    local function drops()
        local cx = SW - KI - KS / 2
        for _, d in ipairs({ { -14, -16 }, { 2, -22 }, { 16, -14 } }) do
            local p = New("Frame", {
                Name = "Drop",
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0, cx, 0.5, 0),
                Size = UDim2.fromOffset(8, 8),
                BackgroundColor3 = Theme.T.A,
                BorderSizePixel = 0,
                ZIndex = 4,
                Parent = track,
            }, { Corner("full") })
            Tween(p, 0.55, { Position = UDim2.new(0, cx + d[1], 0.5, d[2]), Size = UDim2.fromOffset(3, 3), BackgroundTransparency = 1 }, Enum.EasingStyle.Quad)
            task.delay(0.6, function()
                p:Destroy()
            end)
        end
    end
    function api:Set(v, silent)
        local was = state
        state = v and true or false
        api.Value = state
        SetFlag(o, state)
        paint(true)
        Tween(knob, S.Tech and 0.42 or 0.5, { Position = UDim2.new(0, state and (SW - KS - KI) or KI, 0.5, 0) }, Enum.EasingStyle.Back)
        if not S.Tech and state ~= was then
            -- slime knob squashes as it lands
            knob.Size = UDim2.fromOffset(KS + 8, KS - 6)
            Tween(knob, 0.6, { Size = UDim2.fromOffset(KS, KS) }, Enum.EasingStyle.Elastic)
            if state then
                drops()
            end
        end
        if not silent and o.Callback then
            task.spawn(o.Callback, state)
        end
    end
    local function flip()
        api:Set(not state)
        W:_feature(sec.Tab, o, state)
    end
    W:_on(track.MouseButton1Click, flip)
    W:_on(hit.MouseButton1Click, flip)
    paint(false)
    Flag(o, api, state)
    table.insert(W._toggles, { Api = api, Tab = self.Tab })
    if not self.Tab.IsSettings then
        table.insert(W._cmds, {
            Title = o.Name or "Toggle",
            Group = "Toggle",
            Rank = 1,
            Right = function()
                return api.Value and "On" or "Off"
            end,
            Hot = function()
                return api.Value
            end,
            Run = flip,
        })
    end
    return api
end

---------------------------------------------------------------------
-- Slider: name + value on top, the track underneath
---------------------------------------------------------------------
function Section:Slider(a, b, c, d, e)
    local o = type(a) == "table" and a or { Name = a, Min = b, Max = c, Default = d, Callback = e }
    local S, W = Theme.Style, self.Window
    local min, max = tonumber(o.Min) or 0, tonumber(o.Max) or 100
    if max < min then
        min, max = max, min
    end
    local inc = tonumber(o.Increment) or 1
    if inc <= 0 then
        inc = 1
    end
    local decimals = 0
    local dot = string.find(tostring(inc), ".", 1, true)
    if dot then
        decimals = #tostring(inc) - dot
    end
    local value = math.clamp(tonumber(o.Default) or min, min, max)
    local suffix = Trim(o.Suffix or "")
    local trackH = S.Tech and 4 or 10
    local h = (o.Description and 18 or 0) + (S.Tech and 68 or 78)
    local row, _, _, px = Row(self, { Name = o.Name, Description = o.Description, Height = h, Top = 15, Right = 130, Kind = "Slider" })

    -- value: Slime "180 studs/s" in Fredoka, Tech a mono pill
    local valueHolder = New("Frame", {
        Name = "Value",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -px, 0, S.Tech and 13 or 12),
        Size = UDim2.fromOffset(0, S.Tech and 22 or 24),
        AutomaticSize = Enum.AutomaticSize.X,
        Parent = row,
    }, { List(4, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center) })
    local box = New("TextBox", {
        Name = "Box",
        Size = UDim2.fromOffset(0, S.Tech and 22 or 24),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        Text = "",
        TextSize = S.Tech and 13 or 18,
        FontFace = S.Tech and S.Mono or S.Title,
        ClearTextOnFocus = false,
        LayoutOrder = 1,
        Parent = valueHolder,
    })
    local unit
    if S.Tech then
        valueHolder.BackgroundTransparency = 0.9
        Corner(6).Parent = valueHolder
        Pad(0, 8, 0, 8).Parent = valueHolder
        Bind(valueHolder, { BackgroundColor3 = "A" })
        Bind(box, { TextColor3 = "AText" })
    else
        valueHolder.BackgroundTransparency = 1
        Bind(box, { TextColor3 = "Text" })
        if suffix ~= "" then
            unit = Bind(Text({
                Name = "Unit",
                Size = UDim2.fromOffset(0, 24),
                AutomaticSize = Enum.AutomaticSize.X,
                Text = suffix,
                TextSize = 12,
                LayoutOrder = 2,
                Parent = valueHolder,
            }), { TextColor3 = "Sub" })
        end
    end

    local track = New("Frame", {
        Name = "Track",
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, px, 1, S.Tech and -15 or -16),
        Size = UDim2.new(1, -px * 2, 0, trackH),
        BorderSizePixel = 0,
        Parent = row,
    }, { Corner(S.Tech and 2 or 5) })
    Bind(track, { BackgroundColor3 = "Track" })
    local fill = New("Frame", {
        Name = "Fill",
        Size = UDim2.fromScale(0, 1),
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
        Parent = track,
    }, { Corner(S.Tech and 2 or 5) })
    AccentGradient(fill, 0)
    local thumb = New("Frame", {
        Name = "Thumb",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0, 0.5),
        Size = S.Tech and UDim2.fromOffset(6, 16) or UDim2.fromOffset(24, 24),
        BorderSizePixel = 0,
        ZIndex = 2,
        Parent = track,
    }, { Corner(S.Tech and 3 or "full") })
    Bind(thumb, { BackgroundColor3 = "Knob" })
    if not S.Tech then
        Bind(New("UIStroke", { Thickness = 4, Parent = thumb }), { Color = "A" })
    end
    local hit = New("TextButton", {
        Name = "Hit",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, -12, 0.5, 0),
        Size = UDim2.new(1, 24, 0, 30),
        BackgroundTransparency = 1,
        Text = "",
        ZIndex = 3,
        Parent = track,
    })

    local api = { Type = "Slider" }
    local function fmt(v)
        return string.format("%." .. decimals .. "f", v)
    end
    local function render(slow)
        local alpha = (max > min) and (value - min) / (max - min) or 0
        local t = slow and 0.45 or 0.08
        Tween(fill, t, { Size = UDim2.fromScale(alpha, 1) }, slow and Enum.EasingStyle.Back or Enum.EasingStyle.Quint)
        Tween(thumb, t, { Position = UDim2.fromScale(alpha, 0.5) }, slow and Enum.EasingStyle.Back or Enum.EasingStyle.Quint)
        box.Text = S.Tech and (fmt(value) .. (suffix ~= "" and (" " .. suffix) or "")) or fmt(value)
    end
    function api:Set(v, silent, slow)
        v = tonumber(v) or value
        v = math.clamp(math.floor((v - min) / inc + 0.5) * inc + min, min, max)
        v = tonumber(fmt(v))
        local changed = v ~= value
        value = v
        api.Value = v
        SetFlag(o, v)
        render(slow)
        if changed and not silent and o.Callback then
            task.spawn(o.Callback, v)
        end
    end
    local sliding = false
    local function fromX(x)
        local alpha = math.clamp((x - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
        api:Set(min + (max - min) * alpha)
    end
    W:_on(hit.InputBegan, function(input)
        if not IsClick(input) then
            return
        end
        sliding = true
        self.Tab.Page.ScrollingEnabled = false
        Tween(thumb, 0.2, { Size = S.Tech and UDim2.fromOffset(8, 20) or UDim2.fromOffset(28, 28) }, Enum.EasingStyle.Back)
        fromX(input.Position.X)
        local cn
        cn = input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                cn:Disconnect()
                sliding = false
                self.Tab.Page.ScrollingEnabled = true
                Tween(thumb, 0.3, { Size = S.Tech and UDim2.fromOffset(6, 16) or UDim2.fromOffset(24, 24) }, Enum.EasingStyle.Back)
            end
        end)
    end)
    W:_on(UserInputService.InputChanged, function(input)
        if sliding and IsMove(input) then
            fromX(input.Position.X)
        end
    end)
    W:_on(box.FocusLost, function()
        local n = tonumber((string.gsub(box.Text, "[^%d%.%-]", "")))
        if n then
            api:Set(n, false, true)
        else
            render(true)
        end
    end)
    api.Value = value
    render(true)
    Flag(o, api, value)
    return api
end

---------------------------------------------------------------------
-- Button: Default = outline, Primary = accent gradient, Danger = red
---------------------------------------------------------------------
function Section:Button(a, b)
    local o = type(a) == "table" and a or { Name = a, Callback = b }
    local S, W = Theme.Style, self.Window
    local kind = o.Style or (o.Primary and "Primary") or (o.Danger and "Danger") or "Default"
    local row, _, _, px = Row(self, { Name = o.Name, Description = o.Description, Right = 150, Kind = "Button" })
    local btn = New("TextButton", {
        Name = "Button",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -px, 0.5, 0),
        Size = UDim2.fromOffset(0, S.Tech and 32 or 34),
        AutomaticSize = Enum.AutomaticSize.X,
        AutoButtonColor = false,
        Text = "",
        ZIndex = 2,
        Parent = row,
    }, { Corner(S.Tech and S.R.Button or "full"), Pad(0, S.Tech and 14 or 16, 0, S.Tech and 14 or 16) })
    local inner = New("Frame", {
        Size = UDim2.fromScale(0, 1),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        Parent = btn,
    }, { List(6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center) })
    local icon = Icon(o.ButtonIcon or "", {
        Size = UDim2.fromOffset(14, 14),
        Visible = o.ButtonIcon ~= nil and GetIcon(o.ButtonIcon) ~= nil,
        LayoutOrder = 1,
        Parent = inner,
    })
    local label = Text({
        Size = UDim2.fromScale(0, 1),
        AutomaticSize = Enum.AutomaticSize.X,
        Text = o.ButtonText or "Run",
        TextSize = (kind == "Primary" and not S.Tech) and 14 or 13,
        FontFace = (kind == "Primary" and not S.Tech) and S.Title or F(S.Tech and W_MED or W_SEMI),
        LayoutOrder = 2,
        Parent = inner,
    })
    local grad = New("UIGradient", { Enabled = kind == "Primary", Parent = btn })
    local edge = Stroke(WHITE, 1, 1, btn)
    local baseT = 0
    Hook(function(T)
        grad.Color = ColorSequence.new(T.A, T.B)
        local fg
        if kind == "Primary" then
            btn.BackgroundColor3, baseT, fg = WHITE, 0, T.Ink
            edge.Transparency = 1
        elseif kind == "Danger" then
            btn.BackgroundColor3, baseT, fg = RED, 0.86, RED
            edge.Color, edge.Transparency = RED, 0.6
        else
            btn.BackgroundColor3, baseT, fg = T.Text, 1, T.Text
            edge.Color, edge.Transparency = T.Border, 0
        end
        btn.BackgroundTransparency = baseT
        label.TextColor3 = fg
        icon.ImageColor3 = fg
    end)
    UI.Press(btn)
    W:_on(btn.MouseEnter, function()
        Tween(btn, 0.15, { BackgroundTransparency = kind == "Default" and 0.955 or math.max(0, baseT - 0.06) })
    end)
    W:_on(btn.MouseLeave, function()
        Tween(btn, 0.2, { BackgroundTransparency = baseT })
    end)
    W:_on(btn.MouseButton1Click, function()
        if o.Callback then
            task.spawn(o.Callback)
        end
    end)
    if not self.Tab.IsSettings then
        table.insert(W._cmds, {
            Title = o.Name or "Button",
            Group = self.Tab.Name,
            Rank = 2,
            Right = function()
                return o.ButtonText or "Run"
            end,
            Run = function()
                if o.Callback then
                    o.Callback()
                end
            end,
        })
    end
    return {
        Type = "Button",
        Button = btn,
        SetText = function(_, t)
            label.Text = tostring(t)
        end,
    }
end

---------------------------------------------------------------------
-- Popup menu (dropdowns)
---------------------------------------------------------------------
function Window:_closeMenu()
    local m = self._menu
    if not m then
        return
    end
    self._menu = nil
    if m.OnClose then
        m.OnClose()
    end
    Tween(m.Scale, 0.12, { Scale = 0.96 })
    Tween(m.Menu, 0.12, { GroupTransparency = 1 })
    m.Overlay.Active = false
    task.delay(0.14, function()
        m.Overlay:Destroy()
    end)
end

function Window:_openMenu(anchor, options, isSelected, onPick, onClose)
    self:_closeMenu()
    local S, T = self.S, Theme.T
    local overlay = New("TextButton", {
        Name = "MenuOverlay",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 60,
        Parent = self.Gui,
    })
    overlay.MouseButton1Click:Connect(function()
        self:_closeMenu()
    end)
    local itemH, pad = 34, 6
    local height = math.min(math.max(#options, 1) * (itemH + 2) + pad * 2, 260)
    local width = math.max(anchor.AbsoluteSize.X, 200)
    local rel = anchor.AbsolutePosition - self.Gui.AbsolutePosition
    local x = math.clamp(rel.X + anchor.AbsoluteSize.X - width, 8, math.max(8, self.Gui.AbsoluteSize.X - width - 8))
    local y = rel.Y + anchor.AbsoluteSize.Y + 6
    local up = y + height > self.Gui.AbsoluteSize.Y - 8
    if up then
        y = rel.Y - 6
    end
    local menu = New("CanvasGroup", {
        Name = "Menu",
        AnchorPoint = up and Vector2.new(0, 1) or Vector2.new(0, 0),
        Position = UDim2.fromOffset(x, y),
        Size = UDim2.fromOffset(width, height),
        BackgroundColor3 = T.Menu,
        GroupTransparency = 1,
        Active = true,
        ZIndex = 61,
        Parent = overlay,
    }, { Corner(S.R.Menu) })
    Stroke(T.MenuLine, 0, 1, menu)
    local sc = New("UIScale", { Scale = 0.94, Parent = menu })
    Tween(sc, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
    Tween(menu, 0.2, { GroupTransparency = 0 })
    self._menu = { Overlay = overlay, Menu = menu, Scale = sc, OnClose = onClose }
    local scroll = New("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = T.Sub,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ZIndex = 62,
        Parent = menu,
    }, { List(2), Pad(pad, pad, pad, pad) })
    if #options == 0 then
        Text({ Size = UDim2.new(1, 0, 0, itemH), Text = "No options", TextColor3 = T.Sub, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 63, Parent = scroll })
    end
    for i, opt in ipairs(options) do
        local item = New("TextButton", {
            Name = "Option",
            Size = UDim2.new(1, 0, 0, itemH),
            BackgroundColor3 = T.MenuSel,
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            Text = "",
            LayoutOrder = i,
            ZIndex = 63,
            Parent = scroll,
        }, { Corner(S.Tech and 7 or 12) })
        local check = Icon("check", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -10, 0.5, 0),
            Size = UDim2.fromOffset(14, 14),
            ImageColor3 = T.AText,
            ImageTransparency = isSelected(opt) and 0 or 1,
            ZIndex = 64,
            Parent = item,
        })
        local label = Text({
            Position = UDim2.fromOffset(12, 0),
            Size = UDim2.new(1, -40, 1, 0),
            Text = tostring(opt),
            TextColor3 = isSelected(opt) and T.Text or T.Label,
            TextSize = 13,
            FontFace = F(W_MED),
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 64,
            Parent = item,
        })
        item.MouseEnter:Connect(function()
            item.BackgroundTransparency = 0
        end)
        item.MouseLeave:Connect(function()
            item.BackgroundTransparency = 1
        end)
        item.MouseButton1Click:Connect(function()
            local close = onPick(opt)
            if close then
                self:_closeMenu()
            else
                local on = isSelected(opt)
                Tween(check, 0.15, { ImageTransparency = on and 0 or 1 })
                label.TextColor3 = on and T.Text or T.Label
            end
        end)
    end
end

---------------------------------------------------------------------
-- Dropdown
---------------------------------------------------------------------
function Section:Dropdown(a, b, c, d)
    local o = type(a) == "table" and a or { Name = a, Options = b, Default = c, Callback = d }
    local S, W = Theme.Style, self.Window
    local options = o.Options or o.Values or {}
    local multi = o.Multi == true
    local value
    if multi then
        value = {}
        for _, v in ipairs(type(o.Default) == "table" and o.Default or {}) do
            value[v] = true
        end
    else
        value = o.Default
    end
    local row, _, _, px = Row(self, { Name = o.Name, Description = o.Description, Right = 200, Kind = "Dropdown" })
    local btn = New("TextButton", {
        Name = "Select",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -px, 0.5, 0),
        Size = UDim2.fromOffset(180, S.Tech and 32 or 34),
        AutoButtonColor = false,
        Text = "",
        ZIndex = 2,
        Parent = row,
    }, { Corner(S.Tech and S.R.Field or "full") })
    Bind(btn, { BackgroundColor3 = "Field" })
    local edge = Bind(Stroke(WHITE, 0, 1, btn), { Color = "FieldLine" })
    local label = Bind(Text({
        Position = UDim2.fromOffset(14, 0),
        Size = UDim2.new(1, -40, 1, 0),
        Text = "",
        TextSize = 13,
        FontFace = S.Tech and S.Mono or F(W_MED),
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 3,
        Parent = btn,
    }), { TextColor3 = "Text" })
    local chev = Bind(Icon("chevron-down", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.fromOffset(14, 14),
        ZIndex = 3,
        Parent = btn,
    }), { ImageColor3 = "Sub" })
    UI.Press(btn, 0.97)

    local api = { Type = "Dropdown" }
    local function output()
        if multi then
            local list = {}
            for _, opt in ipairs(options) do
                if value[opt] then
                    table.insert(list, opt)
                end
            end
            return list
        end
        return value
    end
    local function display()
        if multi then
            local list = output()
            label.Text = #list == 0 and "None" or table.concat(list, ", ")
        else
            label.Text = value ~= nil and tostring(value) or "Select"
        end
    end
    function api:Set(v, silent)
        if multi then
            value = {}
            for _, x in ipairs(type(v) == "table" and v or { v }) do
                value[x] = true
            end
        else
            value = v
        end
        api.Value = output()
        SetFlag(o, api.Value)
        display()
        if not silent and o.Callback then
            task.spawn(o.Callback, api.Value)
        end
    end
    function api:Refresh(newOptions, keep)
        options = newOptions or {}
        if not keep then
            api:Set(multi and {} or nil, true)
        end
        display()
    end
    W:_on(btn.MouseButton1Click, function()
        Tween(chev, 0.25, { Rotation = 180 })
        edge.Color = Theme.T.A
        W:_openMenu(btn, options, function(opt)
            return multi and value[opt] == true or value == opt
        end, function(opt)
            if multi then
                value[opt] = not value[opt] or nil
                api:Set(output())
                return false
            end
            api:Set(opt)
            return true
        end, function()
            Tween(chev, 0.25, { Rotation = 0 })
            edge.Color = Theme.T.FieldLine
        end)
    end)
    api.Value = output()
    display()
    Flag(o, api, api.Value)
    return api
end

---------------------------------------------------------------------
-- Segmented: name on top, a full-width bar with a sliding pill
---------------------------------------------------------------------
function Section:Segmented(a, b, c, d)
    local o = type(a) == "table" and a or { Name = a, Options = b, Default = c, Callback = d }
    local S, W = Theme.Style, self.Window
    local options = o.Options or {}
    local value = table.find(options, o.Default) and o.Default or options[1]
    local barH = S.Tech and 36 or 42
    local h = (o.Description and 18 or 0) + 15 + 18 + (S.Tech and 10 or 11) + barH + 15
    local row, _, _, px = Row(self, { Name = o.Name, Description = o.Description, Height = h, Top = 15, Right = 20, Kind = "Segmented" })
    local bar = New("Frame", {
        Name = "Bar",
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, px, 1, -15),
        Size = UDim2.new(1, -px * 2, 0, barH),
        Parent = row,
    }, { Corner(S.Tech and S.R.Button + 1 or 18) })
    Bind(bar, { BackgroundColor3 = "Inset" })
    Bind(Stroke(WHITE, 0, 1, bar), { Color = S.Tech and "CardLine" or "RowLine" })
    local inset = S.Tech and 3 or 4
    local n = math.max(1, #options)
    local pill = New("Frame", {
        Name = "Pill",
        Position = UDim2.fromOffset(inset, inset),
        Size = UDim2.new(1 / n, -inset * 2 / n, 1, -inset * 2),
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
        Parent = bar,
    }, { Corner(S.Tech and 7 or 15) })
    local pg = New("UIGradient", { Parent = pill })
    local pst = Stroke(WHITE, 1, 1, pill)
    local buttons = {}
    local api = { Type = "Segmented" }
    local function paint()
        local T = Theme.T
        pg.Enabled = true
        pg.Color = ColorSequence.new(T.A, T.B)
        pill.BackgroundTransparency = 0
        pst.Transparency = 1
        for opt, b in pairs(buttons) do
            local on = opt == value
            Tween(b, 0.25, { TextColor3 = on and T.Ink or (S.Tech and T.KnobOff or T.Label) })
        end
    end
    local function place(animated)
        local idx = table.find(options, value) or 1
        local pos = UDim2.new((idx - 1) / n, inset + (idx - 1) * (-inset * 2 / n), 0, inset)
        if animated then
            Tween(pill, 0.5, { Position = pos }, Enum.EasingStyle.Back)
        else
            pill.Position = pos
        end
    end
    for i, opt in ipairs(options) do
        local b = New("TextButton", {
            Name = "Option",
            Position = UDim2.new((i - 1) / n, 0, 0, 0),
            Size = UDim2.new(1 / n, 0, 1, 0),
            BackgroundTransparency = 1,
            Text = tostring(opt),
            TextSize = S.Tech and 13 or 14,
            FontFace = S.Tech and F(W_MED) or S.Title,
            ZIndex = 2,
            Parent = bar,
        })
        buttons[opt] = b
        W:_on(b.MouseButton1Click, function()
            if value ~= opt then
                api:Set(opt)
            end
        end)
    end
    function api:Set(v, silent)
        if not table.find(options, v) then
            return
        end
        value = v
        api.Value = v
        SetFlag(o, v)
        place(true)
        paint()
        if not silent and o.Callback then
            task.spawn(o.Callback, v)
        end
    end
    Hook(function()
        paint()
    end)
    api.Value = value
    place(false)
    paint()
    Flag(o, api, value)
    return api
end

---------------------------------------------------------------------
-- Keybind: a key chip; click it and press a key to change it
---------------------------------------------------------------------
function Section:Keybind(a, b, c)
    local o = type(a) == "table" and a or { Name = a, Default = b, Callback = c }
    local S, W = Theme.Style, self.Window
    local key = o.Default
    if type(key) == "string" then
        key = Enum.KeyCode[key]
    end
    local row, _, _, px = Row(self, { Name = o.Name, Description = o.Description, Right = 140, Kind = "Keybind" })
    local chip = New("TextButton", {
        Name = "Key",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -px, 0.5, 0),
        Size = UDim2.fromOffset(0, S.Tech and 28 or 30),
        AutomaticSize = Enum.AutomaticSize.X,
        AutoButtonColor = false,
        Text = "",
        ZIndex = 2,
        Parent = row,
    }, { Corner(S.Tech and S.R.Chip or "full"), Pad(0, 12, 0, 12) })
    Bind(chip, { BackgroundColor3 = "Chip" })
    local edge = Stroke(WHITE, 1, 1, chip)
    local label = Bind(Text({
        Size = UDim2.fromScale(0, 1),
        AutomaticSize = Enum.AutomaticSize.X,
        Text = "",
        TextSize = 12,
        FontFace = S.Tech and S.Mono or F(W_SEMI),
        ZIndex = 3,
        Parent = chip,
    }), { TextColor3 = "Text" })
    UI.Press(chip)
    local api = { Type = "Keybind" }
    local function display()
        label.Text = key and key.Name or "None"
    end
    function api:Set(k, silent)
        if type(k) == "string" then
            k = Enum.KeyCode[k]
        end
        key = k
        api.Value = k
        SetFlag(o, k)
        display()
        if not silent and o.Changed then
            task.spawn(o.Changed, k)
        end
    end
    W:_on(chip.MouseButton1Click, function()
        if W._binding then
            return
        end
        W._binding = true
        label.Text = "Press a key…"
        edge.Color, edge.Transparency = Theme.T.A, 0.3
        local cn
        cn = UserInputService.InputBegan:Connect(function(input)
            if input.UserInputType ~= Enum.UserInputType.Keyboard then
                return
            end
            cn:Disconnect()
            edge.Transparency = 1
            if input.KeyCode == Enum.KeyCode.Escape then
                display()
            elseif input.KeyCode == Enum.KeyCode.Backspace then
                api:Set(nil)
            else
                api:Set(input.KeyCode)
            end
            task.defer(function()
                W._binding = false
            end)
        end)
    end)
    W:_on(UserInputService.InputBegan, function(input, gpe)
        if gpe or W._binding then
            return
        end
        if key and input.KeyCode == key and o.Callback then
            task.spawn(o.Callback)
        end
    end)
    api.Value = key
    display()
    Flag(o, api, key)
    return api
end

---------------------------------------------------------------------
-- Input: a text field on the right
---------------------------------------------------------------------
function Section:Input(a, b, c)
    local o = type(a) == "table" and a or { Name = a, Placeholder = b, Callback = c }
    local S, W = Theme.Style, self.Window
    local row, _, _, px = Row(self, { Name = o.Name, Description = o.Description, Right = 220, Kind = "Input" })
    local box = New("TextBox", {
        Name = "Box",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -px, 0.5, 0),
        Size = UDim2.fromOffset(190, S.Tech and 32 or 34),
        Text = tostring(o.Default or ""),
        PlaceholderText = o.Placeholder or "",
        TextSize = 13,
        FontFace = S.Tech and S.Mono or F(W_REG),
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = o.ClearOnFocus == true,
        ClipsDescendants = true,
        ZIndex = 2,
        Parent = row,
    }, { Corner(S.Tech and S.R.Field or "full"), Pad(0, 12, 0, 12) })
    Bind(box, { BackgroundColor3 = "Field", TextColor3 = "Text", PlaceholderColor3 = "Faint" })
    local edge = Bind(Stroke(WHITE, 0, 1, box), { Color = "FieldLine" })
    local api = { Type = "Input", Value = box.Text }
    function api:Set(t, silent)
        box.Text = tostring(t or "")
        api.Value = box.Text
        SetFlag(o, api.Value)
        if not silent and o.Callback then
            task.spawn(o.Callback, api.Value)
        end
    end
    W:_on(box.Focused, function()
        Tween(edge, 0.15, { Color = Theme.T.A })
    end)
    W:_on(box.FocusLost, function(enter)
        Tween(edge, 0.25, { Color = Theme.T.FieldLine })
        local t = box.Text
        if o.Numeric then
            t = string.gsub(t, "[^%d%.%-]", "")
            box.Text = t
        end
        api.Value = t
        SetFlag(o, t)
        if o.Callback then
            task.spawn(o.Callback, t, enter)
        end
    end)
    if o.Numeric then
        W:_on(box:GetPropertyChangedSignal("Text"), function()
            local clean = string.gsub(box.Text, "[^%d%.%-]", "")
            if clean ~= box.Text then
                box.Text = clean
            end
        end)
    end
    Flag(o, api, api.Value)
    return api
end

---------------------------------------------------------------------
-- Label and Paragraph
---------------------------------------------------------------------
function Section:Label(a)
    local o = type(a) == "table" and a or { Text = a }
    local S = Theme.Style
    local row, _, _, px = Row(self, { Auto = true, Kind = "Label", SearchName = o.Text })
    local label = Bind(Text({
        Name = "Text",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Text = tostring(o.Text or ""),
        TextSize = 13,
        FontFace = S.Tech and F(W_REG) or F(W_MED),
        TextWrapped = true,
        Parent = row,
    }, { Pad(13, px, 13, px) }), { TextColor3 = "Label" })
    return {
        Type = "Label",
        Label = label,
        Set = function(_, t)
            label.Text = tostring(t)
        end,
    }
end

function Section:Paragraph(a, b)
    local o = type(a) == "table" and a or { Title = a, Content = b }
    local S = Theme.Style
    local row, _, _, px = Row(self, { Auto = true, Kind = "Paragraph", SearchName = o.Title })
    local box = New("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Parent = row,
    }, { List(3), Pad(13, px, 14, px) })
    local title = Bind(Text({
        Name = "Title",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Text = tostring(o.Title or ""),
        TextSize = S.Tech and 14 or 15,
        FontFace = S.Tech and F(W_SEMI) or S.Title,
        TextWrapped = true,
        LayoutOrder = 1,
        Parent = box,
    }), { TextColor3 = "Text" })
    local content = Bind(Text({
        Name = "Content",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        Text = tostring(o.Content or ""),
        TextSize = 13,
        TextWrapped = true,
        Visible = (o.Content or "") ~= "",
        LayoutOrder = 2,
        Parent = box,
    }), { TextColor3 = "Sub" })
    return {
        Type = "Paragraph",
        Set = function(_, t, c)
            if t ~= nil then
                title.Text = tostring(t)
            end
            if c ~= nil then
                content.Text = tostring(c)
                content.Visible = tostring(c) ~= ""
            end
        end,
    }
end

---------------------------------------------------------------------
-- KeyStatus: tier, time left, expiry, masked key and a copy button
---------------------------------------------------------------------
function Section:KeyStatus(o)
    o = o or {}
    local W = self.Window
    local info = o.Info or W.KeyInfo or SlimeUI.KeyInfo
    if type(info) ~= "table" or type(info.Key) ~= "string" then
        local empty = self:Label(o.EmptyText or "No key info: this script was started without the key system.")
        return { Type = "KeyStatus", Refresh = function() end, TimeLeft = function() return nil end, Label = empty }
    end
    local startedAt = os.time()
    local expiresAt = tonumber(info.ExpiresAt) or (tonumber(info.Remaining) and startedAt + tonumber(info.Remaining)) or nil
    local function mask(k)
        if #k <= 8 then
            return string.rep("•", #k)
        end
        return string.sub(k, 1, 4) .. string.rep("•", math.min(10, #k - 8)) .. string.sub(k, -4)
    end
    local function left(s)
        local d, h, m = math.floor(s / 86400), math.floor(s % 86400 / 3600), math.floor(s % 3600 / 60)
        if d > 0 then
            return d .. "d " .. h .. "h"
        elseif h > 0 then
            return h .. "h " .. m .. "m"
        end
        return math.max(1, m) .. "m"
    end
    self:Label("Type: " .. (info.Tier == "premium" and "Premium" or "Free"))
    local status = self:Label("Status: Active")
    local leftL = self:Label("Time left: …")
    self:Label("Expires: " .. (expiresAt and os.date("%Y-%m-%d %H:%M", expiresAt) or "Never (lifetime)"))
    if o.ShowKey ~= false then
        self:Label("Key: " .. mask(info.Key))
    end
    local api = { Type = "KeyStatus" }
    function api:TimeLeft()
        return expiresAt and math.max(0, expiresAt - os.time()) or nil
    end
    function api:Refresh()
        local s = api:TimeLeft()
        if not s then
            leftL:Set("Time left: Lifetime")
        elseif s <= 0 then
            status:Set("Status: Expired")
            leftL:Set("Time left: 0m (get a new key to keep playing)")
        else
            status:Set(s <= 3600 and "Status: Expiring soon" or "Status: Active")
            leftL:Set("Time left: " .. left(s))
        end
    end
    if o.CopyButton ~= false then
        self:Button({
            Name = "Copy Key",
            Description = "Copy your key to the clipboard",
            ButtonText = "Copy",
            ButtonIcon = "copy",
            Callback = function()
                local ok = type(setclipboard) == "function" and pcall(setclipboard, info.Key)
                W:Notify({ Title = o.Title or W.Title, Content = ok and "Key copied to clipboard!" or "Could not copy the key.", Ok = ok == true, Duration = 3 })
            end,
        })
    end
    api:Refresh()
    task.spawn(function()
        while W.Gui and W.Gui.Parent do
            task.wait(30)
            pcall(api.Refresh, api)
        end
    end)
    return api
end

for _, n in ipairs(ElementNames) do
    Section["Add" .. n] = Section[n]
end
Section.Textbox = Section.Input
Section.AddTextbox = Section.Input

-- >>> Island.lua
---------------------------------------------------------------------
-- Dynamic island, notifications, the running pill and the sidebar key card
---------------------------------------------------------------------

-- "23 days left" / "5h 12m left" / "Lifetime" / "Expired", plus how full the meter is (0..1)
function UI.KeyLeft(info)
    local premium = info.Tier == "premium"
    local expiresAt = tonumber(info.ExpiresAt) or (tonumber(info.Remaining) and (info._t0 or os.time()) + tonumber(info.Remaining)) or nil
    if not expiresAt then
        return 1, "Lifetime", premium
    end
    local rem = expiresAt - os.time()
    if rem <= 0 then
        return 0, "Expired", premium
    end
    local d, h, m = math.floor(rem / 86400), math.floor(rem % 86400 / 3600), math.floor(rem % 3600 / 60)
    local text
    if d > 0 then
        text = d .. (d == 1 and " day left" or " days left")
    elseif h > 0 then
        text = string.format("%dh %dm left", h, m)
    else
        text = string.format("%dm left", math.max(1, m))
    end
    return math.clamp(rem / (premium and 30 * 86400 or 72 * 3600), 0.08, 1), text, premium, rem
end

---------------------------------------------------------------------
-- Sidebar key card: Slime = liquid tank, Tech = battery cells.
-- Without key info it shows the player instead.
---------------------------------------------------------------------
function UI.KeyCard(side, W)
    local S = W.S
    local info = W.KeyInfo
    if type(info) == "table" then
        info._t0 = info._t0 or os.time()
    end
    local card = UI.Card(side, {
        Name = "KeyCard",
        Class = "TextButton",
        Size = UDim2.new(1, -28, 0, S.Tech and 66 or 68),
        Radius = S.Tech and 12 or 18,
        Fill = S.Tech and "Field" or "Card",
    })
    card.AnchorPoint = Vector2.new(0, 1)
    card.Position = UDim2.new(0, 14, 1, -14)
    card.AutoButtonColor = false
    card.Text = ""
    local hover = New("UIScale", { Parent = card })
    W:_on(card.MouseEnter, function()
        Tween(hover, 0.35, { Scale = S.Tech and 1 or 1.02 }, Enum.EasingStyle.Back)
    end)
    W:_on(card.MouseLeave, function()
        Tween(hover, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
    end)

    local titleL = Bind(Text({
        Name = "Title",
        Position = UDim2.fromOffset(S.Tech and 54 or 57, S.Tech and 15 or 14),
        Size = UDim2.new(1, -64, 0, 18),
        Text = "",
        TextSize = S.Tech and 14 or 15,
        FontFace = S.Tech and F(W_SEMI) or S.Title,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = card,
    }), { TextColor3 = "Text" })
    local leftL = Text({
        Name = "Left",
        Position = UDim2.fromOffset(S.Tech and 54 or 57, S.Tech and 36 or 35),
        Size = UDim2.new(1, -64, 0, 15),
        Text = "",
        TextSize = S.Tech and 11 or 12,
        FontFace = S.Tech and S.Mono or F(W_REG),
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = card,
    })
    Hook(function(T)
        leftL.TextColor3 = S.Tech and T.AText or T.Sub
    end)

    if type(info) ~= "table" then
        -- no key system: show the player
        titleL.Text = LocalPlayer.DisplayName
        leftL.Text = "@" .. LocalPlayer.Name
        Hook(function(T)
            leftL.TextColor3 = T.Sub
        end)
        local av = New("ImageLabel", {
            Name = "Avatar",
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 12, 0.5, 0),
            Size = UDim2.fromOffset(34, 34),
            Image = "",
            Parent = card,
        }, { Corner("full") })
        Bind(av, { BackgroundColor3 = "Track" })
        titleL.Position = UDim2.fromOffset(56, S.Tech and 15 or 14)
        leftL.Position = UDim2.fromOffset(56, S.Tech and 36 or 35)
        task.spawn(function()
            local ok, img = pcall(function()
                return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
            end)
            if ok and av.Parent then
                av.Image = img
            end
        end)
        return card
    end

    -- key icon on a soft accent tile, and a thin bar for the time left under the text
    local tile = New("Frame", {
        Name = "Icon",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 12, 0.5, 0),
        Size = UDim2.fromOffset(38, 38),
        BackgroundTransparency = 0.86,
        Parent = card,
    }, { Corner(S.Tech and 9 or 12) })
    Bind(tile, { BackgroundColor3 = "A" })
    Bind(Stroke(WHITE, 0.66, 1, tile), { Color = "A" })
    Bind(Icon("key", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(18, 18),
        Parent = tile,
    }), { ImageColor3 = "AText" })
    local x = 62
    titleL.Position = UDim2.fromOffset(x, S.Tech and 11 or 10)
    leftL.Position = UDim2.fromOffset(x, S.Tech and 30 or 29)
    local track = New("Frame", {
        Name = "Time",
        Position = UDim2.fromOffset(x, S.Tech and 49 or 48),
        Size = UDim2.new(1, -x - 14, 0, S.Tech and 3 or 4),
        BorderSizePixel = 0,
        Parent = card,
    }, { Corner(2) })
    Bind(track, { BackgroundColor3 = "Track" })
    local fill = New("Frame", {
        Size = UDim2.fromScale(0, 1),
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
        Parent = track,
    }, { Corner(2) })
    AccentGradient(fill, 0)
    local function update(frac)
        Tween(fill, 0.8, { Size = UDim2.fromScale(frac, 1) }, Enum.EasingStyle.Quint)
    end
    task.spawn(function()
        while card.Parent do
            local frac, text, premium = UI.KeyLeft(info)
            titleL.Text = premium and "Premium key" or "Free key"
            leftL.Text = text
            update(frac)
            task.wait(30)
        end
    end)
    return card
end

---------------------------------------------------------------------
-- "4 running" / "Resting" pill next to Hide
---------------------------------------------------------------------
function UI.RunningPill(parent, W, hide)
    local S = W.S
    local h = S.Tech and 32 or 36
    local right = (S.Tech and 20 or 22) + hide.Size.X.Offset + 12
    local pill = New("Frame", {
        Name = "Running",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -right, 0, S.Tech and 30 or 22),
        Size = UDim2.fromOffset(110, h),
        ZIndex = 3,
        Parent = parent,
    }, { Corner(S.Tech and 9 or "full") })
    local st = Stroke(WHITE, 0, 1, pill)
    local dot = New("Frame", {
        Name = "Dot",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, S.Tech and 12 or 14, 0.5, 0),
        Size = UDim2.fromOffset(S.Tech and 6 or 9, S.Tech and 6 or 9),
        BorderSizePixel = 0,
        ZIndex = 4,
        Parent = pill,
    }, { Corner("full") })
    local txt = Text({
        Name = "Text",
        Position = UDim2.fromOffset(S.Tech and 26 or 31, 0),
        Size = UDim2.new(1, -30, 1, 0),
        Text = "",
        TextSize = S.Tech and 11 or 13,
        FontFace = S.Tech and S.Mono or F(W_SEMI),
        ZIndex = 4,
        Parent = pill,
    })
    if not S.Tech then
        Loop(dot, 1.3, { Position = UDim2.new(0, 14, 0.5, -2) })
    end
    local api = { Frame = pill, Count = -1, Text = txt }
    local function paint()
        local T = Theme.T
        local on = api.Count > 0
        pill.BackgroundColor3 = on and T.A or T.IdleBg
        pill.BackgroundTransparency = on and 0.88 or 0
        st.Color = on and T.A or (S.Tech and RGB(50, 53, 61) or RGB(41, 46, 57))
        st.Transparency = on and 0.66 or 0
        txt.TextColor3 = on and T.AText or T.Label
        dot.BackgroundColor3 = on and T.A or (S.Tech and RGB(79, 85, 96) or RGB(95, 102, 114))
    end
    function api:Set(n)
        n = tonumber(n) or 0
        if n == self.Count then
            return
        end
        self.Count = n
        local text
        if S.Tech then
            text = n > 0 and (n .. " RUNNING") or "IDLE"
        else
            text = n > 0 and (n .. " running") or "Resting"
        end
        txt.Text = text
        local w = (S.Tech and 26 or 31) + TextWidth(text, S.Tech and 11 or 13, S.Tech and "mono" or "semi") + (S.Tech and 14 or 16)
        Tween(pill, 0.45, { Size = UDim2.fromOffset(w, h) }, Enum.EasingStyle.Back)
        paint()
    end
    Hook(function()
        paint()
    end)
    api:Set(0)
    return api
end

---------------------------------------------------------------------
-- Island
---------------------------------------------------------------------
local Island = {}
Island.__index = Island

function UI.Island(W)
    local S = W.S
    local tech = S.Tech
    local H, NH = tech and 42 or 44, 64
    local isl = setmetatable({ W = W, Queue = {}, H = H, NH = NH, Mode = nil, Width = 0, Height = 0 }, Island)

    local root = New("TextButton", {
        Name = "Island",
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 10),
        Size = UDim2.fromOffset(tech and 250 or 240, H),
        AutoButtonColor = false,
        Text = "",
        ClipsDescendants = true,
        Visible = false,
        ZIndex = 45,
        Parent = W.Gui,
    }, { Corner("full") })
    Bind(root, { BackgroundColor3 = "Island" })
    Stroke(WHITE, tech and 0.88 or 0.9, 1, root)
    isl.Root = root
    isl.Scale = New("UIScale", { Parent = root })

    local function layer(name)
        return New("CanvasGroup", {
            Name = name,
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            GroupTransparency = 1,
            ZIndex = 46,
            Parent = root,
        })
    end
    isl.Layers = { idle = layer("Idle"), live = layer("Live"), note = layer("Note") }
    local L = isl.Layers

    -- idle: mascot + title + "4 running"
    UI.Logo(L.idle, W, UDim2.fromOffset(tech and 22 or 26, tech and 22 or 26), {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, tech and 10 or 9, 0.5, 0),
        ZIndex = 47,
    })
    isl.IdleX = tech and 42 or 45
    isl.IdleTitle = Bind(Text({
        Name = "Title",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, isl.IdleX, 0.5, 0),
        Size = UDim2.fromOffset(200, 20),
        Text = W.Title,
        TextSize = tech and 14 or 15,
        FontFace = tech and F(W_SEMI) or S.Title,
        ZIndex = 47,
        Parent = L.idle,
    }), { TextColor3 = "Text" })
    isl.IdleLabel = Bind(Text({
        Name = "Label",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, isl.IdleX + 100, 0.5, 0),
        Size = UDim2.fromOffset(160, 18),
        Text = "",
        TextSize = tech and 11 or 13,
        FontFace = tech and S.Mono or F(W_REG),
        ZIndex = 47,
        Parent = L.idle,
    }), { TextColor3 = "Label" })

    -- live: what the task is doing right now
    if tech then
        isl.LiveDot = New("Frame", {
            Name = "Dot",
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 14, 0.5, 0),
            Size = UDim2.fromOffset(7, 7),
            BorderSizePixel = 0,
            ZIndex = 47,
            Parent = L.live,
        }, { Corner("full") })
        Bind(isl.LiveDot, { BackgroundColor3 = "A" })
        Loop(isl.LiveDot, 0.9, { BackgroundTransparency = 0.6 })
    else
        UI.Logo(L.live, W, UDim2.fromOffset(26, 26), {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 9, 0.5, 0),
            ZIndex = 47,
        })
    end
    isl.LiveTitle = Bind(Text({
        Name = "Title",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, tech and 31 or 45, 0.5, 0),
        Size = UDim2.fromOffset(100, 20),
        Text = "",
        TextSize = tech and 13 or 14,
        FontFace = tech and F(W_SEMI) or S.Title,
        ZIndex = 47,
        Parent = L.live,
    }), { TextColor3 = "Text" })
    isl.LiveStep = Bind(Text({
        Name = "Step",
        AnchorPoint = Vector2.new(0, 0.5),
        Size = UDim2.fromOffset(80, 18),
        Text = "",
        TextSize = tech and 11 or 12,
        FontFace = tech and S.Mono or F(W_REG),
        ZIndex = 47,
        Parent = L.live,
    }), { TextColor3 = tech and "Sub" or "Label" })
    isl.LiveCount = Bind(Text({
        Name = "Count",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -16, 0.5, 0),
        Size = UDim2.fromOffset(60, 18),
        Text = "",
        TextSize = tech and 12 or 14,
        FontFace = tech and S.Mono or S.Title,
        TextXAlignment = Enum.TextXAlignment.Right,
        ZIndex = 47,
        Parent = L.live,
    }), { TextColor3 = "AText" })
    isl.LiveTrack = New("Frame", {
        Name = "Track",
        AnchorPoint = Vector2.new(0, 0.5),
        Size = UDim2.fromOffset(80, tech and 9 or 10),
        BackgroundTransparency = tech and 1 or 0,
        BackgroundColor3 = RGB(43, 49, 60),
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 47,
        Parent = L.live,
    }, { Corner(tech and 0 or 5) })
    if tech then
        isl.LiveBars = {}
        for i = 1, 12 do
            isl.LiveBars[i] = New("Frame", {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -(12 - i) * 6, 0, 0),
                Size = UDim2.new(0, 4, 1, 0),
                BackgroundColor3 = RGB(38, 42, 50),
                BorderSizePixel = 0,
                ZIndex = 48,
                Parent = isl.LiveTrack,
            }, { Corner(2) })
        end
    else
        isl.LiveFill = New("Frame", {
            Name = "Fill",
            Size = UDim2.fromScale(0, 1),
            BackgroundColor3 = WHITE,
            BorderSizePixel = 0,
            ZIndex = 48,
            Parent = isl.LiveTrack,
        }, { Corner(5) })
        AccentGradient(isl.LiveFill, 0)
    end

    -- note: icon, title, text and a draining bar
    isl.NoteScale = New("UIScale", { Parent = L.note })
    isl.NoteIcon = New("Frame", {
        Name = "Icon",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, tech and 12 or 11, 0.5, 0),
        Size = UDim2.fromOffset(tech and 34 or 36, tech and 34 or 36),
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
        ZIndex = 47,
        Parent = L.note,
    }, { Corner(tech and 10 or "full") })
    isl.NoteGrad = AccentGradient(isl.NoteIcon, 45)
    isl.NoteGlyph = Icon("check", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(18, 18),
        ZIndex = 48,
        Parent = isl.NoteIcon,
    })
    isl.NoteX = tech and 60 or 60
    isl.NoteTitle = Bind(Text({
        Name = "Title",
        Position = UDim2.fromOffset(isl.NoteX, tech and 13 or 12),
        Size = UDim2.new(1, -isl.NoteX - 80, 0, 20),
        Text = "",
        TextSize = tech and 14 or 15,
        FontFace = tech and F(W_SEMI) or S.Title,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 47,
        Parent = L.note,
    }), { TextColor3 = "Text" })
    isl.NoteSub = Bind(Text({
        Name = "Content",
        Position = UDim2.fromOffset(isl.NoteX, tech and 35 or 34),
        Size = UDim2.new(1, -isl.NoteX - 80, 0, 16),
        Text = "",
        TextSize = tech and 11 or 12,
        FontFace = tech and S.Mono or F(W_REG),
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 47,
        Parent = L.note,
    }), { TextColor3 = "Label" })
    local drainTrack = New("Frame", {
        Name = "Drain",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -16, 0.5, 0),
        Size = UDim2.fromOffset(tech and 52 or 46, tech and 3 or 5),
        BackgroundColor3 = tech and RGB(38, 42, 50) or RGB(43, 49, 60),
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 47,
        Parent = L.note,
    }, { Corner(3) })
    isl.Drain = New("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
        ZIndex = 48,
        Parent = drainTrack,
    }, { Corner(3) })
    AccentGradient(isl.Drain, 0)
    Hook(function()
        isl:_paintNote()
    end)

    W:_on(root.MouseEnter, function()
        Tween(isl.Scale, 0.35, { Scale = 1.04 }, Enum.EasingStyle.Back)
    end)
    W:_on(root.MouseLeave, function()
        Tween(isl.Scale, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
    end)
    W:_on(root.MouseButton1Click, function()
        if not W.Destroyed and not W._introRunning then
            W:Toggle()
        end
    end)
    task.spawn(function()
        while root.Parent do
            task.wait(0.25)
            if root.Visible then
                pcall(isl.Refresh, isl)
            end
            if W.Pill then
                pcall(W.Pill.Set, W.Pill, W:_runningCount())
            end
        end
    end)
    return isl
end

function Island:_paintNote()
    local T, tech = Theme.T, self.W.S.Tech
    local o = self.Note
    local kind = o and o.Kind
    if kind == "Error" or kind == "Warning" then
        self.NoteGrad.Enabled = false
        self.NoteIcon.BackgroundColor3 = kind == "Error" and RED or AMBER
        self.NoteGlyph.ImageColor3 = WHITE
    elseif o and o.Ok == false then
        self.NoteGrad.Enabled = false
        self.NoteIcon.BackgroundColor3 = tech and RGB(38, 42, 50) or RGB(47, 53, 65)
        self.NoteGlyph.ImageColor3 = tech and RGB(199, 204, 212) or RGB(201, 206, 214)
    else
        self.NoteGrad.Enabled = true
        self.NoteIcon.BackgroundColor3 = WHITE
        self.NoteGlyph.ImageColor3 = T.Ink
    end
end

function Island:_want()
    if self.Note then
        return "note"
    end
    local t = self.W._task
    if self.W.Visible and t and t.Running and not t.Paused then
        return "live"
    end
    return "idle"
end

function Island:Refresh(force)
    local W, tech = self.W, self.W.S.Tech
    local running = W:_runningCount()
    local label
    if not W.Visible then
        label = tech and "TAP TO OPEN" or "Tap to open"
    else
        label = tech and (running .. " RUNNING") or (running .. " running")
    end
    self.IdleLabel.Text = label
    local tw = TextWidth(W.Title, tech and 14 or 15, tech and "semi" or "round")
    self.IdleTitle.Size = UDim2.fromOffset(tw + 4, 20)
    self.IdleLabel.Position = UDim2.new(0, self.IdleX + tw + 10, 0.5, 0)
    local lw = TextWidth(label, tech and 11 or 13, tech and "mono" or nil)
    local idleW = math.max(W.Visible and (tech and 250 or 240) or (tech and 280 or 270), self.IdleX + tw + 10 + lw + 16)

    local liveW = 350
    local t = W._task
    if t then
        local step = t.Paused and "Paused" or (t.Steps and t.Steps[t.Step] or "")
        if tech then
            step = string.upper(step)
        end
        self.LiveTitle.Text = t.Title or "Working"
        self.LiveStep.Text = step
        self.LiveCount.Text = (tech and "x" or "×") .. tostring(t.Cycles or 0)
        local x0 = tech and 31 or 45
        local w1 = TextWidth(self.LiveTitle.Text, tech and 13 or 14, tech and "semi" or "round")
        local w2 = TextWidth(step, tech and 11 or 12, tech and "mono" or nil)
        local w3 = TextWidth(self.LiveCount.Text, tech and 12 or 14, tech and "mono" or "round")
        self.LiveTitle.Size = UDim2.fromOffset(w1 + 4, 20)
        self.LiveStep.Position = UDim2.new(0, x0 + w1 + 10, 0.5, 0)
        local trackX = x0 + w1 + 10 + w2 + 10
        local trackW = math.max(tech and 70 or 60, liveW - trackX - w3 - 26)
        liveW = trackX + trackW + 10 + w3 + 16
        self.LiveTrack.Position = UDim2.new(0, trackX, 0.5, 0)
        self.LiveTrack.Size = UDim2.fromOffset(trackW, tech and 9 or 10)
        local p = math.clamp(t.Progress or 0, 0, 1)
        if self.LiveFill then
            Tween(self.LiveFill, 0.5, { Size = UDim2.fromScale(math.max(p, 0.04), 1) }, Enum.EasingStyle.Back)
        else
            local lit = math.ceil(p * 12)
            for i, b in ipairs(self.LiveBars) do
                b.BackgroundColor3 = i <= lit and Theme.T.A or RGB(38, 42, 50)
            end
        end
    end

    local mode = self:_want()
    if mode ~= self.Mode or force then
        self.Mode = mode
        for name, l in pairs(self.Layers) do
            if name == mode then
                task.delay(0.06, function()
                    if self.Mode == name then
                        Tween(l, 0.3, { GroupTransparency = 0 })
                    end
                end)
            else
                Tween(l, 0.15, { GroupTransparency = 1 })
            end
        end
        if mode == "note" then
            self.NoteScale.Scale = 0.9
            Tween(self.NoteScale, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
        end
    end
    local w, h
    if mode == "note" then
        w, h = self.NoteW or (tech and 392 or 384), self.NH
    elseif mode == "live" then
        w, h = liveW, self.H
    else
        w, h = idleW, self.H
    end
    if w ~= self.Width or h ~= self.Height then
        self.Width, self.Height = w, h
        Tween(self.Root, tech and 0.55 or 0.6, { Size = UDim2.fromOffset(w, h) }, Enum.EasingStyle.Back)
    end
end

function Island:_next()
    local o = table.remove(self.Queue, 1)
    if not o then
        self.Note = nil
        self:Refresh()
        return
    end
    local tech = self.W.S.Tech
    self.Note = o
    local token = {}
    self._tok = token
    self.NoteTitle.Text = o.Title or self.W.Title
    self.NoteSub.Text = o.Content or ""
    local glyph = (o.Icon and GetIcon(o.Icon))
        or (o.Kind == "Error" and GetIcon("x"))
        or (o.Kind == "Warning" and GetIcon("alert-triangle"))
        or (o.Ok == false and GetIcon("minus"))
        or GetIcon("check")
    self.NoteGlyph.Image = glyph or ""
    self:_paintNote()
    local tw = math.max(
        TextWidth(self.NoteTitle.Text, tech and 14 or 15, tech and "semi" or "round"),
        TextWidth(self.NoteSub.Text, tech and 11 or 12, tech and "mono" or nil)
    )
    self.NoteW = math.clamp(self.NoteX + tw + 16 + (tech and 52 or 46) + 16, tech and 392 or 384, 560)
    local dur = math.clamp(tonumber(o.Duration) or 2.6, 1.2, 10)
    if #self.Queue > 0 then
        dur = math.min(dur, 1.6)
    end
    self.Drain.Size = UDim2.fromScale(1, 1)
    Tween(self.Drain, dur, { Size = UDim2.fromScale(0, 1) }, Enum.EasingStyle.Linear)
    self:Refresh()
    task.delay(dur, function()
        if self._tok == token then
            self:_next()
        end
    end)
end

-- o = { Title, Content, Ok, Kind = "Error" | "Warning", Icon, Duration }
function Island:Notify(o)
    table.insert(self.Queue, o)
    while #self.Queue > 4 do
        table.remove(self.Queue, 1)
    end
    if not self.Root.Visible then
        return -- shown once the island appears
    end
    if not self.Note then
        self:_next()
    elseif #self.Queue == 1 then
        local token = {}
        self._tok = token
        task.delay(0.9, function()
            if self._tok == token then
                self:_next()
            end
        end)
    end
end

-- First appearance: Slime buds up from below, Tech extends from a thin line
function Island:Bud()
    local root, tech = self.Root, self.W.S.Tech
    root.Visible = true
    self:Refresh(true)
    if tech then
        root.Size = UDim2.fromOffset(self.Width * 0.06, self.Height * 0.4)
        Tween(root, 0.55, { Size = UDim2.fromOffset(self.Width, self.Height) }, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
    else
        self.Scale.Scale = 0.3
        root.Position = UDim2.new(0.5, 0, 0, 50)
        Tween(root, 0.8, { Position = UDim2.new(0.5, 0, 0, 10) }, Enum.EasingStyle.Back)
        Tween(self.Scale, 0.8, { Scale = 1 }, Enum.EasingStyle.Back)
    end
    if #self.Queue > 0 and not self.Note then
        task.delay(0.6, function()
            if not self.Note then
                self:_next()
            end
        end)
    end
end

-- Swallowing / spitting the window
function Island:Gulp()
    if not self.Root.Visible then
        return
    end
    Tween(self.Scale, 0.14, { Scale = 1.12 }, Enum.EasingStyle.Quad)
    task.delay(0.14, function()
        Tween(self.Scale, 0.6, { Scale = 1 }, Enum.EasingStyle.Elastic)
    end)
end

---------------------------------------------------------------------
-- Notifications: through the island, or a toast when the island is off
---------------------------------------------------------------------
function Window:Notify(a, b, c)
    local o = type(a) == "table" and a or { Title = a, Content = b, Duration = c }
    local n = {
        Title = o.Title or self.Title,
        Content = o.Content or o.Text,
        Ok = o.Ok,
        Kind = (o.Type == "Error" or o.Type == "Warning") and o.Type or nil,
        Icon = o.Icon,
        Duration = o.Duration,
    }
    if self.Island then
        self.Island:Notify(n)
        return
    end
    -- toast in the top right
    local S, T = self.S, Theme.T
    self._toasts = self._toasts or New("Frame", {
        Name = "Toasts",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -16, 0, 16),
        Size = UDim2.new(0, 340, 1, -32),
        BackgroundTransparency = 1,
        Parent = self.Gui,
    }, { List(10) })
    local toast = UI.Card(self._toasts, { Height = 64, Radius = S.Tech and 12 or 22, Fill = "Card" })
    toast.LayoutOrder = -os.clock() * 1000
    local sc = New("UIScale", { Scale = 0.85, Parent = toast })
    Tween(sc, 0.5, { Scale = 1 }, Enum.EasingStyle.Back)
    Text({ Position = UDim2.fromOffset(16, 12), Size = UDim2.new(1, -32, 0, 20), Text = n.Title, TextColor3 = T.Text, TextSize = 14, FontFace = S.Tech and F(W_SEMI) or S.Title, TextTruncate = Enum.TextTruncate.AtEnd, Parent = toast })
    Text({ Position = UDim2.fromOffset(16, 33), Size = UDim2.new(1, -32, 0, 18), Text = n.Content or "", TextColor3 = T.Label, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd, Parent = toast })
    task.delay(math.clamp(tonumber(n.Duration) or 3, 1, 10), function()
        Tween(sc, 0.25, { Scale = 0.9 })
        Tween(toast, 0.25, { BackgroundTransparency = 1 })
        task.delay(0.26, function()
            toast:Destroy()
        end)
    end)
end

-- A feature toggle was flipped by the user: say so in the island
function Window:_feature(tab, o, on)
    if tab.IsSettings then
        return
    end
    if self._log then
        self._log:Log((o.Name or "Feature") .. (on and " enabled" or " disabled"))
    end
    if not self.Island or self.IslandNotify == false then
        return
    end
    self.Island:Notify({
        Title = (o.Name or "Feature") .. (on and " on" or " off"),
        Content = on and (o.Description or "Running") or "Stopped",
        Ok = on,
        Duration = 2.6,
    })
end

-- >>> Widgets.lua
---------------------------------------------------------------------
-- Widgets from the mockups: columns, status tiles, "Now doing", session chart,
-- counters, session goal, activity log and the teleport places.
-- Every widget can go in a tab or in a column: Tab:Columns(2) returns columns
-- that take the same calls as a tab.
---------------------------------------------------------------------

-- local left, right = Tab:Columns(2)
function Tab:Columns(n)
    n = math.max(1, math.floor(tonumber(n) or 2))
    local gap = 12
    local row = New("Frame", {
        Name = "Columns",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = self:_next(),
        Parent = self:_host(),
    })
    local cols = {}
    for i = 1, n do
        local f = New("Frame", {
            Name = "Column" .. i,
            Position = UDim2.new((i - 1) / n, math.floor((i - 1) * gap / n), 0, 0),
            Size = UDim2.new(1 / n, -math.ceil(gap * (n - 1) / n), 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Parent = row,
        }, { List(gap) })
        cols[i] = setmetatable({ Tab = self, Frame = f }, {
            __index = function(_, k)
                local fn = Tab[k]
                if type(fn) ~= "function" then
                    return nil
                end
                return function(col, ...)
                    local tab = col.Tab
                    local oldCol, oldSec = tab._column, tab._section
                    tab._column, tab._section = col.Frame, rawget(col, "_section")
                    local res = table.pack(pcall(fn, tab, ...))
                    rawset(col, "_section", tab._section)
                    tab._column, tab._section = oldCol, oldSec
                    if not res[1] then
                        error(res[2], 2)
                    end
                    return table.unpack(res, 2, res.n)
                end
            end,
        })
    end
    return table.unpack(cols)
end

---------------------------------------------------------------------
-- Status tiles. No items: FPS, Ping, Key and Executor, kept up to date.
-- Tab:Stats({ { Name = "Coins", Value = "1.2M", Unit = "", Sub = "+20K / min", Bar = 0.6 } }) -> api:Set(name, props)
---------------------------------------------------------------------
function Tab:Stats(items)
    local S, W = Theme.Style, self.Window
    local tech = S.Tech
    local auto = items == nil
    if auto then
        items = {
            { Name = "FPS", Value = "60" },
            { Name = "Ping", Value = "0", Unit = "ms" },
            { Name = "Key", Value = "-" },
            { Name = "Executor", Value = "-" },
        }
    end
    local n = #items
    local h = tech and 82 or 92
    local holder = New("Frame", {
        Name = "Stats",
        Size = UDim2.new(1, 0, 0, h),
        BackgroundTransparency = 1,
        LayoutOrder = self:_next(),
        Parent = self:_host(),
    })
    New("UIGridLayout", {
        CellSize = UDim2.new(1 / n, -math.ceil(12 * (n - 1) / n), 1, 0),
        CellPadding = UDim2.fromOffset(12, 0),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = holder,
    })
    local tiles = {}
    for i, it in ipairs(items) do
        local tile = UI.Card(holder, { Name = "Tile", LayoutOrder = i, Radius = S.R.Tile, Clip = true })
        local name = Bind(Text({
            Name = "Label",
            Position = UDim2.fromOffset(14, 13),
            Size = UDim2.new(1, -40, 0, 14),
            Text = tech and string.upper(it.Name or "") or (it.Name or ""),
            TextSize = tech and 11 or 12,
            FontFace = tech and S.Mono or F(W_REG),
            Parent = tile,
        }), { TextColor3 = tech and "Sub" or "Label" })
        local dot = New("Frame", {
            Name = "Dot",
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -14, 0, 20),
            Size = UDim2.fromOffset(tech and 6 or 9, tech and 6 or 9),
            BorderSizePixel = 0,
            Parent = tile,
        }, { Corner("full") })
        local value = Bind(Text({
            Name = "Value",
            Position = UDim2.fromOffset(14, tech and 35 or 33),
            Size = UDim2.new(1, -24, 0, tech and 22 or 26),
            Text = it.Value or "",
            TextSize = tech and 22 or 24,
            FontFace = tech and S.Mono or S.Title,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = tile,
        }), { TextColor3 = "Text" })
        local unit = Bind(Text({
            Name = "Unit",
            Position = UDim2.fromOffset(14, tech and 43 or 43),
            Size = UDim2.fromOffset(60, 14),
            Text = it.Unit or "",
            TextSize = tech and 11 or 12,
            FontFace = tech and S.Mono or F(W_MED),
            Parent = tile,
        }), { TextColor3 = "Sub" })
        local sub = Bind(Text({
            Name = "Sub",
            Position = UDim2.fromOffset(14, 63),
            Size = UDim2.new(1, -24, 0, 14),
            Text = it.Sub or "",
            TextSize = 11,
            Visible = not tech,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = tile,
        }), { TextColor3 = "Sub" })
        local track = New("Frame", {
            Name = "Bar",
            AnchorPoint = Vector2.new(0, 1),
            Position = tech and UDim2.new(0, 14, 1, -13) or UDim2.new(0, 0, 1, 0),
            Size = tech and UDim2.new(1, -28, 0, 3) or UDim2.new(1, 0, 0, 5),
            BackgroundColor3 = tech and RGB(34, 37, 45) or RGB(35, 40, 49),
            BorderSizePixel = 0,
            Parent = tile,
        }, { Corner(tech and 2 or 0) })
        local bar = New("Frame", {
            Name = "Fill",
            Size = UDim2.new(math.clamp(it.Bar or 0, 0, 1), 0, 1, 0),
            BackgroundColor3 = WHITE,
            BorderSizePixel = 0,
            Parent = track,
        }, { Corner(tech and 2 or 3) })
        AccentGradient(bar, 0)
        local t = { Frame = tile, Item = it, Value = value, Unit = unit, Sub = sub, Bar = bar, Dot = dot }
        function t.paint()
            dot.BackgroundColor3 = t.Item.Good == false and AMBER or Theme.T.A
            local w = TextWidth(value.Text, value.TextSize, tech and "mono" or "round")
            unit.Position = UDim2.fromOffset(14 + w + (tech and 4 or 3), tech and 43 or 43)
        end
        Hook(t.paint)
        tiles[i] = t
        tiles[it.Name or i] = t
    end
    local api = { Tiles = tiles }
    function api:Set(which, props)
        local t = tiles[which]
        if not t then
            return
        end
        for k, v in pairs(props) do
            t.Item[k] = v
        end
        if props.Value ~= nil then
            t.Value.Text = tostring(props.Value)
        end
        if props.Unit ~= nil then
            t.Unit.Text = tostring(props.Unit)
        end
        if props.Sub ~= nil then
            t.Sub.Text = tostring(props.Sub)
        end
        if props.Bar ~= nil then
            Tween(t.Bar, 0.5, { Size = UDim2.new(math.clamp(props.Bar, 0, 1), 0, 1, 0) }, Enum.EasingStyle.Back)
        end
        t.paint()
    end
    if auto then
        task.spawn(function()
            local frames, last = 0, os.clock()
            local conn = RunService.Heartbeat:Connect(function()
                frames += 1
            end)
            local exec
            pcall(function()
                if identifyexecutor then
                    exec = tostring((identifyexecutor()))
                end
            end)
            while holder.Parent do
                task.wait(1)
                local now = os.clock()
                local fps = math.floor(frames / math.max(0.001, now - last) + 0.5)
                frames, last = 0, now
                api:Set("FPS", { Value = tostring(fps), Bar = fps / 60, Good = fps >= 55, Sub = fps >= 55 and "Smooth" or "A bit slow" })
                local ping
                pcall(function()
                    ping = math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5)
                end)
                if ping then
                    api:Set("Ping", { Value = tostring(ping), Bar = math.clamp(1 - ping / 100, 0.1, 1), Good = ping < 80, Sub = ping < 120 and "Stable" or "High" })
                end
                local info = W.KeyInfo
                if type(info) == "table" then
                    local frac, _, premium, rem = UI.KeyLeft(info)
                    local val, u = "Lifetime", ""
                    if rem then
                        if rem >= 86400 then
                            val, u = tostring(math.floor(rem / 86400)), "days"
                        elseif rem >= 3600 then
                            val, u = tostring(math.floor(rem / 3600)), "hours"
                        else
                            val, u = tostring(math.floor(rem / 60)), "min"
                        end
                    end
                    api:Set("Key", { Value = val, Unit = u, Bar = frac, Good = premium and frac > 0.1, Sub = premium and "Premium" or "Free" })
                else
                    api:Set("Key", { Value = "None", Unit = "", Bar = 0, Good = false, Sub = "No key system" })
                end
                api:Set("Executor", { Value = exec and "Ready" or "Unknown", Bar = 1, Good = exec ~= nil, Sub = exec or "Unknown" })
            end
            conn:Disconnect()
        end)
    end
    return api
end

---------------------------------------------------------------------
-- "Now doing": what the script is working on.
-- Tab:Task({ Title = "Auto farm", Steps = { "Find", "Move", "Work", "Collect" }, OnPause = fn })
-- api: SetStep(i, text), SetText(t), SetProgress(0..1), SetRunning(bool), Done(), Paused, Running, Cycles
---------------------------------------------------------------------
function Tab:Task(o)
    o = o or {}
    local S, W = Theme.Style, self.Window
    local tech = S.Tech
    local steps = o.Steps or { "Find", "Move", "Work", "Collect" }
    local card = UI.Card(self:_host(), { Name = "Task", Height = tech and 84 or 88, LayoutOrder = self:_next() })
    local api = { Title = o.Title or self.Name, Steps = steps, Step = 1, Progress = 0, Running = true, Paused = false, Cycles = 0, Text = o.Text or "Starting" }

    -- left: Slime mascot / Tech dashed ring with the step number
    local badge = New("Frame", {
        Name = "Badge",
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 18, 0.5, 0),
        Size = UDim2.fromOffset(tech and 52 or 58, tech and 52 or 58),
        BackgroundTransparency = 1,
        Parent = card,
    })
    local mascot, ring, stepNum
    if tech then
        ring = New("Frame", { Name = "Ring", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = badge })
        for i = 0, 7 do
            -- 8 dashes around the circle
            local a = math.rad(i * 45)
            local d = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0.5, math.cos(a) * 24.5, 0.5, math.sin(a) * 24.5),
                Size = UDim2.fromOffset(12, 1.5),
                Rotation = i * 45 + 90,
                BorderSizePixel = 0,
                Parent = ring,
            })
            Bind(d, { BackgroundColor3 = "A" })
            d.BackgroundTransparency = 0.68
        end
        local box = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(36, 36),
            BackgroundTransparency = 0.9,
            Parent = badge,
        }, { Corner(10) })
        Bind(box, { BackgroundColor3 = "A" })
        Bind(Stroke(WHITE, 0.68, 1, box), { Color = "A" })
        stepNum = Bind(Text({
            Size = UDim2.fromScale(1, 1),
            Text = "01",
            TextSize = 13,
            FontFace = S.Mono,
            TextXAlignment = Enum.TextXAlignment.Center,
            Parent = box,
        }), { TextColor3 = "AText" })
    else
        local logo = UI.Logo(badge, W, UDim2.fromOffset(52, 52), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5) })
        local pop = New("UIScale", { Parent = logo })
        mascot = {
            SetMood = function() end,
            Squash = function()
                pop.Scale = 1.2
                Tween(pop, 0.6, { Scale = 1 }, Enum.EasingStyle.Elastic)
            end,
        }
    end
    local plus = Bind(Text({
        Name = "Plus",
        AnchorPoint = Vector2.new(0.5, 1),
        Position = UDim2.new(0.5, 0, 0, 0),
        Size = UDim2.fromOffset(40, 18),
        Text = "+1",
        TextSize = tech and 12 or 16,
        FontFace = tech and S.Mono or S.Title,
        TextTransparency = 1,
        TextXAlignment = Enum.TextXAlignment.Center,
        ZIndex = 5,
        Parent = badge,
    }), { TextColor3 = "AText" })

    local x = tech and 88 or 92
    local head = Bind(Text({
        Name = "Head",
        Position = UDim2.fromOffset(x, 18),
        Size = UDim2.fromOffset(tech and 92 or 66, 18),
        Text = tech and "NOW RUNNING" or "Now doing",
        TextSize = tech and 11 or 12,
        FontFace = tech and S.Mono or F(W_REG),
        Parent = card,
    }), { TextColor3 = "Sub" })
    local text = Bind(Text({
        Name = "Text",
        Position = UDim2.fromOffset(x + (tech and 96 or 72), tech and 15 or 13),
        Size = UDim2.new(1, -x - (tech and 96 or 72) - 190, 0, 22),
        Text = "",
        TextSize = tech and 15 or 19,
        FontFace = tech and F(W_SEMI) or S.Title,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = card,
    }), { TextColor3 = "Text" })
    local timeL = Text({
        Name = "Time",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -124, 0, 17),
        Size = UDim2.fromOffset(70, 18),
        Text = "00:00",
        TextSize = tech and 12 or 14,
        FontFace = tech and S.Mono or S.Title,
        TextColor3 = tech and RGB(161, 167, 179) or RGB(154, 161, 172),
        TextXAlignment = Enum.TextXAlignment.Right,
        Parent = card,
    })

    -- progress: Slime liquid bar with a wave, Tech 24 segments
    local track, fill, segs
    if tech then
        track = New("Frame", {
            Name = "Segments",
            Position = UDim2.fromOffset(x, 45),
            Size = UDim2.new(1, -x - 124, 0, 10),
            BackgroundTransparency = 1,
            Parent = card,
        })
        segs = {}
        for i = 1, 24 do
            segs[i] = New("Frame", {
                Position = UDim2.new((i - 1) / 24, 0, 0, 0),
                Size = UDim2.new(1 / 24, -3, 1, 0),
                BackgroundColor3 = RGB(38, 42, 50),
                BorderSizePixel = 0,
                Parent = track,
            }, { Corner(2) })
        end
    else
        track = New("Frame", {
            Name = "Track",
            Position = UDim2.fromOffset(x, 44),
            Size = UDim2.new(1, -x - 124, 0, 14),
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Parent = card,
        }, { Corner(7) })
        Bind(track, { BackgroundColor3 = "Track" })
        fill = New("Frame", {
            Name = "Fill",
            Size = UDim2.fromScale(0, 1),
            BackgroundColor3 = WHITE,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Parent = track,
        }, { Corner(7) })
        AccentGradient(fill, 0)
        local wave = New("Frame", {
            Name = "Wave",
            Size = UDim2.new(2, 0, 1, 0),
            BackgroundColor3 = WHITE,
            BackgroundTransparency = 0.65,
            BorderSizePixel = 0,
            Parent = fill,
        })
        New("UIGradient", {
            Transparency = NumberSequence.new({
                NSK(0, 1), NSK(0.125, 0.35), NSK(0.25, 1), NSK(0.375, 0.35), NSK(0.5, 1),
                NSK(0.625, 0.35), NSK(0.75, 1), NSK(0.875, 0.35), NSK(1, 1),
            }),
            Parent = wave,
        })
        wave.Visible = false
    end

    track.Visible = false -- the progress bar is gone; progress still shows in the island
    local chips = New("Frame", {
        Name = "Steps",
        Position = UDim2.fromOffset(x, tech and 45 or 46),
        Size = UDim2.new(1, -x - 124, 0, tech and 24 or 26),
        BackgroundTransparency = 1,
        Parent = card,
    }, { List(6, Enum.FillDirection.Horizontal) })
    local chipList = {}
    for i, name in ipairs(steps) do
        local c = New("Frame", {
            Name = "Step",
            Size = UDim2.new(0, 0, 1, 0),
            AutomaticSize = Enum.AutomaticSize.X,
            LayoutOrder = i,
            Parent = chips,
        }, { Corner(tech and 6 or "full"), Pad(0, tech and 9 or 11, 0, tech and 9 or 11) })
        local st = Stroke(WHITE, 0, 1, c)
        local l = Text({
            Size = UDim2.new(0, 0, 1, 0),
            AutomaticSize = Enum.AutomaticSize.X,
            Text = tech and string.format("%02d %s", i, string.upper(name)) or name,
            TextSize = tech and 11 or 13,
            FontFace = tech and S.Mono or S.Title,
            Parent = c,
        })
        chipList[i] = { Frame = c, Stroke = st, Label = l }
    end

    local btn = New("TextButton", {
        Name = "Pause",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -18, 0.5, 0),
        Size = UDim2.fromOffset(tech and 84 or 92, tech and 30 or 36),
        AutoButtonColor = false,
        Text = "",
        Parent = card,
    }, { Corner(tech and 8 or "full") })
    local btnGrad = New("UIGradient", { Parent = btn })
    local btnEdge = Stroke(WHITE, 0, 1, btn)
    local btnLabel = Text({
        Size = UDim2.fromScale(1, 1),
        Text = "Pause",
        TextSize = tech and 11 or 14,
        FontFace = tech and S.Mono or S.Title,
        TextXAlignment = Enum.TextXAlignment.Center,
        Parent = btn,
    })
    UI.Press(btn)

    local elapsed = 0
    local function paint()
        local T = Theme.T
        local active = api.Running and not api.Paused
        btnGrad.Color = ColorSequence.new(T.A, T.B)
        for i, c in ipairs(chipList) do
            local on = active and i == api.Step
            local done = active and i < api.Step
            c.Frame.BackgroundColor3 = T.A
            c.Frame.BackgroundTransparency = on and 0.88 or 1
            c.Stroke.Color = on and T.A or (tech and RGB(38, 41, 47) or RGB(41, 46, 57))
            c.Stroke.Transparency = on and 0.66 or 0
            c.Label.TextColor3 = on and T.AText or (done and (tech and RGB(161, 167, 179) or RGB(154, 161, 172)) or (tech and RGB(79, 85, 96) or RGB(95, 102, 114)))
        end
        if active then
            btnGrad.Enabled = false
            btn.BackgroundColor3 = tech and T.Card or T.Track
            btn.BackgroundTransparency = tech and 1 or 0
            btnEdge.Color = tech and RGB(55, 58, 65) or RGB(54, 60, 71)
            btnEdge.Transparency = 0
            btnLabel.TextColor3 = tech and RGB(199, 204, 212) or T.Text
        else
            btnGrad.Enabled = true
            btn.BackgroundColor3 = WHITE
            btn.BackgroundTransparency = 0
            btnEdge.Transparency = 1
            btnLabel.TextColor3 = T.Ink
        end
        local word = not api.Running and "Start" or (api.Paused and "Resume" or "Pause")
        btnLabel.Text = tech and string.upper(word) or word
        text.Text = not api.Running and "Nothing running" or (api.Paused and "Paused" or api.Text)
        if stepNum then
            stepNum.Text = string.format("%02d", api.Step)
        end
        if mascot then
            mascot:SetMood(active and "happy" or "flat")
        end
        if segs then
            local lit = active and math.ceil(api.Progress * 24) or 0
            for i, s in ipairs(segs) do
                s.BackgroundColor3 = i <= lit and T.A or RGB(38, 42, 50)
            end
        end
    end
    Hook(function()
        paint()
    end)
    local spin
    task.spawn(function()
        while card.Parent do
            local active = api.Running and not api.Paused
            if ring then
                if active and not spin then
                    spin = Scroll(ring, 10, { Rotation = 360 })
                elseif not active and spin then
                    spin:Cancel()
                    spin = nil
                end
            end
            task.wait(1)
            if api.Running and not api.Paused then
                elapsed += 1
                if tech then
                    timeL.Text = string.format("%02d:%02d:%02d", math.floor(elapsed / 3600), math.floor(elapsed / 60) % 60, elapsed % 60)
                else
                    timeL.Text = string.format("%02d:%02d", math.floor(elapsed / 60) % 100, elapsed % 60)
                end
            end
        end
    end)

    function api:SetStep(i, newText)
        self.Step = math.clamp(tonumber(i) or 1, 1, #steps)
        if newText then
            self.Text = newText
        end
        paint()
    end
    function api:SetText(t)
        self.Text = tostring(t)
        paint()
    end
    function api:SetProgress(p)
        self.Progress = math.clamp(tonumber(p) or 0, 0, 1)
        if fill then
            Tween(fill, 0.5, { Size = UDim2.fromScale(self.Running and math.max(0.06, self.Progress) or 0, 1) }, Enum.EasingStyle.Back)
        else
            paint()
        end
    end
    function api:SetRunning(on)
        self.Running = on and true or false
        if not self.Running then
            self.Paused = false
            self:SetProgress(0)
        end
        paint()
    end
    function api:Done()
        self.Cycles += 1
        W._activity += 1
        plus.Position = UDim2.new(0.5, 0, 0, 6)
        plus.TextTransparency = 0
        local ps = plus:FindFirstChild("Pop") or New("UIScale", { Name = "Pop", Parent = plus })
        ps.Scale = 0.5
        Tween(ps, 0.25, { Scale = 1.2 }, Enum.EasingStyle.Back)
        Tween(plus, 0.9, { Position = UDim2.new(0.5, 0, 0, -26), TextTransparency = 1 }, Enum.EasingStyle.Quad)
        if mascot then
            mascot:Squash()
        end
    end
    W:_on(btn.MouseButton1Click, function()
        if not api.Running then
            api.Running, api.Paused = true, false
        else
            api.Paused = not api.Paused
        end
        paint()
        if o.OnPause then
            task.spawn(o.OnPause, api.Paused, api.Running)
        end
    end)
    paint()
    W._task = W._task or api
    return api
end

---------------------------------------------------------------------
-- Session: time in the game + an activity chart. api:Push(0..100), api:SetNote(text)
---------------------------------------------------------------------
function Tab:Session(o)
    o = o or {}
    local S, W = Theme.Style, self.Window
    local tech = S.Tech
    local h = o.Height or (tech and 138 or 150)
    local card = UI.Card(self:_host(), { Name = "Session", Height = h, LayoutOrder = self:_next(), Clip = true })
    Bind(Text({
        Name = "Head",
        Position = UDim2.fromOffset(18, 15),
        Size = UDim2.new(1, -36, 0, 16),
        Text = tech and string.upper(o.Title or "Session") or (o.Title or "Session"),
        TextSize = tech and 11 or 13,
        FontFace = tech and S.Mono or F(W_REG),
        Parent = card,
    }), { TextColor3 = tech and "Sub" or "Label" })
    local note = Bind(Text({
        Name = "Note",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -18, 0, 15),
        Size = UDim2.fromOffset(220, 16),
        Text = o.Note or (tech and (#Players:GetPlayers() .. " / " .. Players.MaxPlayers .. " players") or "since you joined"),
        TextSize = tech and 11 or 12,
        FontFace = tech and S.Mono or F(W_REG),
        TextXAlignment = Enum.TextXAlignment.Right,
        Parent = card,
    }), { TextColor3 = tech and "Faint" or "Sub" })
    local clock = Bind(Text({
        Name = "Clock",
        Position = UDim2.fromOffset(18, tech and 37 or 35),
        Size = UDim2.new(1, -36, 0, 40),
        Text = "00:00:00",
        TextSize = tech and 34 or 38,
        FontFace = tech and S.Mono or S.Title,
        Parent = card,
    }), { TextColor3 = "Text" })
    -- activity as rounded bars (a smooth line can't be drawn cleanly with frames)
    local CH = tech and 52 or 58
    local chart = New("Frame", {
        Name = "Chart",
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 18, 1, -14),
        Size = UDim2.new(1, -36, 0, CH),
        BackgroundTransparency = 1,
        Parent = card,
    })
    local N = 24
    local values = {}
    for i = 1, N do
        values[i] = (o.Values and tonumber(o.Values[i])) or 6
    end
    local bars = {}
    for i = 1, N do
        bars[i] = New("Frame", {
            Name = "Bar",
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new((i - 1) / N, 0, 1, 0),
            Size = UDim2.new(1 / N, -4, 0, 4),
            BackgroundColor3 = WHITE,
            BorderSizePixel = 0,
            Parent = chart,
        }, { Corner(tech and 2 or 3), New("UIGradient", { Rotation = 90 }) })
    end
    local api = { Values = values }
    local function render(animated)
        local T = Theme.T
        for i, b in ipairs(bars) do
            local h = math.max(4, math.clamp(values[i], 0, 100) / 100 * CH)
            local col = T.A:Lerp(T.B, (i - 1) / (N - 1))
            b.UIGradient.Color = ColorSequence.new(col, col:Lerp(T.Card, 0.35))
            b.BackgroundTransparency = i == N and 0 or (0.15 + 0.5 * (1 - i / N))
            local size = UDim2.new(1 / N, -4, 0, h)
            if animated then
                Tween(b, 0.5, { Size = size }, Enum.EasingStyle.Back)
            else
                b.Size = size
            end
        end
    end
    function api:Push(v)
        table.remove(values, 1)
        table.insert(values, math.clamp(tonumber(v) or 0, 0, 100))
        render(true)
    end
    function api:SetNote(t)
        note.Text = tostring(t)
    end
    Hook(function()
        render(false)
    end)
    task.spawn(function()
        local tick = 0
        while card.Parent do
            -- time() is how long this client has been in the game; o.Start = an os.time() to count from instead
            local e = o.Start and math.max(0, math.floor(os.time() - o.Start)) or math.floor(time())
            clock.Text = string.format("%02d:%02d:%02d", math.floor(e / 3600), math.floor(e / 60) % 60, e % 60)
            tick += 1
            if tech and not o.Note and tick % 5 == 0 then
                note.Text = #Players:GetPlayers() .. " / " .. Players.MaxPlayers .. " players"
            end
            if o.Auto ~= false and tick % 3 == 0 then
                local ev = W._activity
                W._activity = 0
                local running = W:_runningCount()
                local level = 8 + running * 9 + ev * 14
                if running > 0 then
                    level += math.random(-4, 4)
                end
                api:Push(math.clamp(level, 3, 96))
            end
            task.wait(1)
        end
    end)
    return api
end

---------------------------------------------------------------------
-- Counters side by side: Tab:Counters({ { Name = "Tasks done" }, { Name = "Money earned", Format = "short" } })
-- returns apis: api:Set(v), api:Add(n), api.Value. The rate line works itself out.
---------------------------------------------------------------------
function Tab:Counters(list)
    list = list or {}
    local S, W = Theme.Style, self.Window
    local tech = S.Tech
    local h = list.Height or (tech and 138 or 150)
    local n = math.max(1, #list)
    local holder = New("Frame", {
        Name = "Counters",
        Size = UDim2.new(1, 0, 0, h),
        BackgroundTransparency = 1,
        LayoutOrder = self:_next(),
        Parent = self:_host(),
    })
    New("UIGridLayout", {
        CellSize = UDim2.new(1 / n, -math.ceil(12 * (n - 1) / n), 1, 0),
        CellPadding = UDim2.fromOffset(12, 0),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = holder,
    })
    local apis = {}
    for i, it in ipairs(list) do
        local card = UI.Card(holder, { Name = "Counter", LayoutOrder = i })
        Bind(Text({
            Name = "Label",
            Position = UDim2.fromOffset(16, 15),
            Size = UDim2.new(1, -32, 0, 16),
            Text = tech and string.upper(it.Name or "") or (it.Name or ""),
            TextSize = tech and 11 or 13,
            FontFace = tech and S.Mono or F(W_REG),
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = card,
        }), { TextColor3 = tech and "Sub" or "Label" })
        local value = Bind(Text({
            Name = "Value",
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 16, 0.5, 4),
            Size = UDim2.new(1, -24, 0, 40),
            Text = "0",
            TextSize = tech and 30 or 36,
            FontFace = tech and S.Mono or S.Title,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = card,
        }), { TextColor3 = "Text" })
        local vs = New("UIScale", { Parent = value })
        local rate = Text({
            Name = "Rate",
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new(0, 16, 1, -15),
            Size = UDim2.new(1, -32, 0, 16),
            Text = "",
            TextSize = tech and 11 or 12,
            FontFace = tech and S.Mono or F(W_SEMI),
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = card,
        })
        local api = { Value = tonumber(it.Value) or 0, Name = it.Name, _hist = {} }
        local function rateText()
            local now = os.clock()
            local hist = api._hist
            while #hist > 1 and now - hist[1][1] > 60 do
                table.remove(hist, 1)
            end
            local first = hist[1]
            if not first or now - first[1] < 4 then
                return it.Hint or (tech and "WAITING" or "Counting…"), false
            end
            local per = (api.Value - first[2]) / (now - first[1]) * 60
            if per <= 0 then
                return tech and "PAUSED" or "Paused", false
            end
            return "+" .. FormatNumber(per, "short") .. (tech and " / min" or " per minute"), true
        end
        local function paintRate()
            local text, good = rateText()
            rate.Text = text
            rate.TextColor3 = good and Theme.T.AText or (tech and Theme.T.Faint or Theme.T.Sub)
        end
        local function show(pop)
            if type(it.Format) == "function" then
                value.Text = tostring(it.Format(api.Value))
            else
                value.Text = FormatNumber(api.Value, it.Format)
            end
            if pop then
                vs.Scale = 1.16
                Tween(vs, 0.5, { Scale = 1 }, Enum.EasingStyle.Back)
            end
        end
        function api:Set(v)
            v = tonumber(v) or 0
            local changed = v ~= self.Value
            self.Value = v
            table.insert(self._hist, { os.clock(), v })
            show(changed)
            paintRate()
            if changed then
                W._activity += 1
            end
        end
        function api:Add(d)
            self:Set(self.Value + (tonumber(d) or 1))
        end
        table.insert(api._hist, { os.clock(), api.Value })
        Hook(function()
            paintRate()
        end)
        show(false)
        task.spawn(function()
            while card.Parent do
                task.wait(2)
                pcall(paintRate)
            end
        end)
        apis[i] = api
        apis[it.Name or i] = api
    end
    return apis
end

function Tab:Counter(o)
    return self:Counters({ o or {} })[1]
end

---------------------------------------------------------------------
-- Session goal: Slime = liquid bar, Tech = ring of 40 ticks.
-- Tab:Goal({ Title = "Finish 10 tasks", Max = 10, Repeat = true }) -> api:Add(1), api:Set(n)
---------------------------------------------------------------------
function Tab:Goal(o)
    o = o or {}
    local S, W = Theme.Style, self.Window
    local tech = S.Tech
    local card = UI.Card(self:_host(), { Name = "Goal", Height = o.Height or (tech and 108 or 128), LayoutOrder = self:_next() })
    local x = tech and 116 or 18
    local head = Bind(Text({
        Name = "Head",
        Position = UDim2.fromOffset(x, tech and 24 or 15),
        Size = UDim2.new(1, -x - 110, 0, 16),
        Text = tech and string.upper(o.Label or "Session goal") or (o.Label or "Session goal"),
        TextSize = tech and 11 or 13,
        FontFace = tech and S.Mono or F(W_REG),
        Parent = card,
    }), { TextColor3 = tech and "Sub" or "Label" })
    local title = Bind(Text({
        Name = "Title",
        Position = UDim2.fromOffset(x, tech and 46 or 33),
        Size = UDim2.new(1, -x - (tech and 18 or 110), 0, 22),
        Text = o.Title or "Finish 10 tasks",
        TextSize = tech and 15 or 18,
        FontFace = tech and F(W_SEMI) or S.Title,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = card,
    }), { TextColor3 = "Text" })
    local noteL = Bind(Text({
        Name = "Note",
        AnchorPoint = Vector2.new(0, tech and 0 or 1),
        Position = tech and UDim2.fromOffset(x, 72) or UDim2.new(0, 18, 1, -14),
        Size = UDim2.new(1, -x - 18, 0, 16),
        Text = o.Note or "Each game decides what a task is",
        TextSize = tech and 11 or 12,
        FontFace = tech and S.Mono or F(W_REG),
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = card,
    }), { TextColor3 = "Sub" })
    local api = { Value = 0, Max = math.max(1, tonumber(o.Max) or 10), Done = 0 }
    local count, cs, fill, ticks
    if tech then
        local ring = New("Frame", {
            Name = "Ring",
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 18, 0.5, 0),
            Size = UDim2.fromOffset(80, 80),
            BackgroundTransparency = 1,
            Parent = card,
        })
        ticks = {}
        for i = 0, 39 do
            local a = i / 40 * math.pi * 2 - math.pi / 2
            local r = 35 / 88 * 80
            ticks[i + 1] = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0.5, math.cos(a) * r, 0.5, math.sin(a) * r),
                Size = UDim2.fromOffset(7, 2),
                Rotation = math.deg(a),
                BackgroundColor3 = RGB(42, 46, 55),
                BorderSizePixel = 0,
                Parent = ring,
            }, { Corner(1) })
        end
        count = Bind(Text({
            Name = "Count",
            Size = UDim2.fromScale(1, 1),
            Text = "0/10",
            TextSize = 15,
            FontFace = S.Mono,
            TextXAlignment = Enum.TextXAlignment.Center,
            Parent = ring,
        }), { TextColor3 = "Text" })
    else
        count = Bind(Text({
            Name = "Count",
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -18, 0, 20),
            Size = UDim2.fromOffset(100, 30),
            Text = "0/10",
            TextSize = 24,
            FontFace = S.Title,
            TextXAlignment = Enum.TextXAlignment.Right,
            Parent = card,
        }), { TextColor3 = "AText" })
        local track = New("Frame", {
            Name = "Track",
            Position = UDim2.fromOffset(18, 64),
            Size = UDim2.new(1, -36, 0, 28),
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Parent = card,
        }, { Corner(14) })
        Bind(track, { BackgroundColor3 = "Track" })
        fill = New("Frame", {
            Name = "Fill",
            Size = UDim2.fromScale(0.08, 1),
            BackgroundColor3 = WHITE,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Parent = track,
        }, { Corner(14) })
        AccentGradient(fill, 0)
        UI.Bubbles(fill, 3, 0.45, 32)
    end
    cs = New("UIScale", { Parent = count })
    local function show(pop)
        local shown = api.Value
        if o.Repeat ~= false then
            shown = api.Value % api.Max
        end
        count.Text = shown .. "/" .. api.Max
        if fill then
            Tween(fill, 0.7, { Size = UDim2.fromScale(math.max(0.08, shown / api.Max), 1) }, Enum.EasingStyle.Back)
        end
        if ticks then
            local lit = math.floor(shown / api.Max * 40 + 0.5)
            for i, t in ipairs(ticks) do
                Tween(t, 0.3, { BackgroundColor3 = i <= lit and Theme.T.A or RGB(42, 46, 55) })
            end
        end
        if pop then
            cs.Scale = 1.2
            Tween(cs, 0.5, { Scale = 1 }, Enum.EasingStyle.Back)
        end
    end
    function api:Set(v)
        local before = math.floor(self.Value / self.Max)
        self.Value = math.max(0, tonumber(v) or 0)
        local after = math.floor(self.Value / self.Max)
        show(true)
        W._activity += 1
        if after > before then
            self.Done += after - before
            if W.Island and W.IslandNotify ~= false then
                W.Island:Notify({ Title = "Goal reached", Content = title.Text, Ok = true, Duration = 2.6 })
            end
            if o.Reached then
                task.spawn(o.Reached, self.Done)
            end
        end
    end
    function api:Add(d)
        self:Set(self.Value + (tonumber(d) or 1))
    end
    function api:SetMax(m)
        self.Max = math.max(1, tonumber(m) or self.Max)
        show(false)
    end
    function api:SetTitle(t)
        title.Text = tostring(t)
    end
    Hook(function()
        show(false)
    end)
    return api
end

---------------------------------------------------------------------
-- Activity log (Tech Home): newest line at the bottom, older lines fade out at the top.
-- api:Log(text). Toggles flipped by the user are logged too.
---------------------------------------------------------------------
function Tab:Activity(o)
    o = o or {}
    local S, W = Theme.Style, self.Window
    local tech = S.Tech
    local card = UI.Card(self:_host(), { Name = "Activity", Height = o.Height or 128, LayoutOrder = self:_next() })
    Bind(Text({
        Name = "Head",
        Position = UDim2.fromOffset(16, 14),
        Size = UDim2.new(1, -32, 0, 14),
        Text = tech and "ACTIVITY" or (o.Title or "Activity"),
        TextSize = tech and 11 or 13,
        FontFace = tech and S.Mono or F(W_REG),
        Parent = card,
    }), { TextColor3 = tech and "Sub" or "Label" })
    local box = New("CanvasGroup", {
        Name = "Lines",
        Position = UDim2.fromOffset(16, 36),
        Size = UDim2.new(1, -32, 1, -48),
        BackgroundTransparency = 1,
        Parent = card,
    })
    New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NSK(0, 1), NSK(0.45, 0), NSK(1, 0) }), Parent = box })
    local list = New("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Parent = box,
    }, { List(5, Enum.FillDirection.Vertical, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Bottom) })
    local api = { Lines = {} }
    local n = 0
    function api:Log(text)
        n += 1
        local e = math.floor(time())
        local line = New("Frame", {
            Size = UDim2.new(1, 0, 0, 15),
            BackgroundTransparency = 1,
            LayoutOrder = n,
            Parent = list,
        })
        Text({
            Size = UDim2.fromOffset(62, 15),
            Text = string.format("%02d:%02d:%02d", math.floor(e / 3600), math.floor(e / 60) % 60, e % 60),
            TextSize = 11,
            FontFace = S.Mono,
            TextColor3 = RGB(79, 85, 96),
            Parent = line,
        })
        local t = Text({
            Position = UDim2.fromOffset(68, 0),
            Size = UDim2.new(1, -68, 1, 0),
            Text = tostring(text),
            TextSize = 11,
            FontFace = tech and S.Mono or F(W_REG),
            TextColor3 = RGB(199, 204, 212),
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = line,
        })
        t.TextTransparency = 1
        t.Position = UDim2.fromOffset(68, 8)
        Tween(t, 0.35, { TextTransparency = 0, Position = UDim2.fromOffset(68, 0) })
        table.insert(self.Lines, line)
        while #self.Lines > 8 do
            table.remove(self.Lines, 1):Destroy()
        end
    end
    W._log = W._log or api
    if o.Welcome ~= false then
        api:Log("Session started")
    end
    return api
end

---------------------------------------------------------------------
-- Places (teleport list): Slime = picture cards, Tech = sea chart + cards.
-- Tab:Places({ Items = { { Name = "Starter Island", Sub = "Lv 1" }, ... }, Current = 1, Callback = function(item, i) end })
---------------------------------------------------------------------
local PLACE_COLORS = {
    { RGB(143, 211, 255), RGB(58, 143, 209), RGB(241, 215, 155) },
    { RGB(255, 179, 138), RGB(46, 110, 168), RGB(201, 154, 91) },
    { RGB(255, 211, 138), RGB(47, 127, 184), RGB(232, 184, 106) },
    { RGB(207, 233, 255), RGB(74, 135, 196), RGB(238, 246, 255) },
    { RGB(201, 184, 255), RGB(91, 111, 209), RGB(243, 231, 194) },
    { RGB(255, 138, 106), RGB(90, 58, 110), RGB(58, 42, 46) },
}
local MAP_SPOTS = { { 12, 72 }, { 28, 42 }, { 47, 66 }, { 63, 26 }, { 79, 52 }, { 90, 80 }, { 20, 22 }, { 55, 85 }, { 38, 18 } }

function Tab:Places(o)
    o = o or {}
    local S, W = Theme.Style, self.Window
    local tech = S.Tech
    local items = o.Items or {}
    local api = { Current = o.Current or 1, Items = items }
    local cards, mapDots = {}, {}
    local host = self:_host()

    local marker
    if tech then
        -- sea chart: faint grid, dashed route, diamond dots, a pulsing marker
        local chart = UI.Card(host, { Name = "Chart", Height = 176, LayoutOrder = self:_next(), Fill = "Sidebar", Clip = true })
        for i = 1, 40 do
            New("Frame", { Position = UDim2.fromOffset(i * 24, 0), Size = UDim2.new(0, 1, 1, 0), BackgroundColor3 = WHITE, BackgroundTransparency = 0.965, BorderSizePixel = 0, Parent = chart })
            if i < 8 then
                New("Frame", { Position = UDim2.fromOffset(0, i * 24), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 0.965, BorderSizePixel = 0, Parent = chart })
            end
        end
        Bind(Text({ Position = UDim2.fromOffset(14, 12), Size = UDim2.fromOffset(120, 14), Text = string.upper(o.Title or "Sea chart"), TextSize = 11, FontFace = S.Mono, Parent = chart }), { TextColor3 = "Sub" })
        local spots = {}
        for i, it in ipairs(items) do
            local m = it.Map or MAP_SPOTS[(i - 1) % #MAP_SPOTS + 1]
            spots[i] = m
        end
        -- dashed route between the places, drawn as short dashes
        local route = New("Frame", { Name = "Route", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = chart })
        local function drawRoute()
            route:ClearAllChildren()
            local size = chart.AbsoluteSize / math.max(0.01, W.Scale.Scale)
            for i = 2, #spots do
                local a = Vector2.new(spots[i - 1][1] / 100 * size.X, spots[i - 1][2] / 100 * size.Y)
                local b = Vector2.new(spots[i][1] / 100 * size.X, spots[i][2] / 100 * size.Y)
                local d = b - a
                local len = d.Magnitude
                local steps = math.floor(len / 7)
                for k = 0, steps - 1 do
                    local p = a + d * ((k * 7 + 1.5) / len)
                    local dash = New("Frame", {
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.fromOffset(p.X, p.Y),
                        Size = UDim2.fromOffset(3, 1.2),
                        Rotation = math.deg(math.atan2(d.Y, d.X)),
                        BackgroundTransparency = 0.68,
                        BorderSizePixel = 0,
                        Parent = route,
                    })
                    Bind(dash, { BackgroundColor3 = "A" })
                end
            end
        end
        task.defer(drawRoute)
        for i, it in ipairs(items) do
            local m = spots[i]
            local holder = New("Frame", {
                Position = UDim2.new(m[1] / 100, -4, m[2] / 100, -4),
                Size = UDim2.fromOffset(160, 8),
                BackgroundTransparency = 1,
                Parent = chart,
            })
            local dot = New("Frame", { Size = UDim2.fromOffset(8, 8), Rotation = 45, BorderSizePixel = 0, Parent = holder }, { Corner(2) })
            Text({ Position = UDim2.fromOffset(14, -4), Size = UDim2.fromOffset(140, 16), Text = it.Name, TextSize = 11, FontFace = S.Mono, TextColor3 = RGB(161, 167, 179), Parent = holder })
            mapDots[i] = dot
        end
        marker = New("Frame", {
            Name = "Marker",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Size = UDim2.fromOffset(22, 22),
            BackgroundTransparency = 1,
            Parent = chart,
        }, { Corner("full") })
        local ms = Bind(Stroke(WHITE, 0.3, 1.5, marker), { Color = "A" })
        Loop(marker, 1.2, { Size = UDim2.fromOffset(28, 28) })
        Loop(ms, 1.2, { Transparency = 0.8 })
        api._spots = spots
    end

    local grid = New("Frame", {
        Name = "Places",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = self:_next(),
        Parent = host,
    })
    New("UIGridLayout", {
        CellSize = UDim2.new(1 / 3, -(tech and 7 or 8), 0, tech and 58 or 144),
        CellPadding = UDim2.fromOffset(tech and 10 or 12, tech and 10 or 12),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = grid,
    })
    local function paint()
        local T = Theme.T
        for i, c in ipairs(cards) do
            local here = i == api.Current
            c.BtnText.Text = here and (tech and "HERE" or "Here") or (tech and "GO" or "Go")
            if here then
                c.Grad.Enabled = false
                c.Btn.BackgroundColor3 = T.A
                c.Btn.BackgroundTransparency = 0.88
                c.Edge.Color, c.Edge.Transparency = T.A, 0.66
                c.BtnText.TextColor3 = T.AText
            elseif tech then
                c.Grad.Enabled = false
                c.Btn.BackgroundTransparency = 1
                c.Edge.Color, c.Edge.Transparency = WHITE, 0.9
                c.BtnText.TextColor3 = RGB(199, 204, 212)
            else
                c.Grad.Enabled = true
                c.Btn.BackgroundColor3 = WHITE
                c.Btn.BackgroundTransparency = 0
                c.Edge.Transparency = 1
                c.BtnText.TextColor3 = T.Ink
            end
            if c.Here then
                c.Here.Visible = here
            end
        end
        for i, d in ipairs(mapDots) do
            d.BackgroundColor3 = i == api.Current and T.A or RGB(61, 66, 75)
        end
        if marker and api._spots[api.Current] then
            local m = api._spots[api.Current]
            Tween(marker, 0.6, { Position = UDim2.fromScale(m[1] / 100, m[2] / 100) }, Enum.EasingStyle.Back)
        end
        for i, c in ipairs(cards) do
            c.Btn.Size = UDim2.fromOffset(TextWidth(c.BtnText.Text, tech and 11 or 14, tech and "mono" or "round") + (tech and 22 or 30), tech and 28 or 32)
        end
    end
    for i, it in ipairs(items) do
        local card = UI.Card(grid, { Name = "Place", LayoutOrder = i, Radius = tech and 12 or 22, Clip = not tech })
        local c = {}
        if not tech then
            local col = PLACE_COLORS[(i - 1) % #PLACE_COLORS + 1]
            local sky, sea, land = it.Sky or col[1], it.Sea or col[2], it.Land or col[3]
            local pic = New("Frame", {
                Name = "Picture",
                Position = UDim2.fromOffset(14, 14),
                Size = UDim2.new(1, -28, 0, 72),
                BackgroundColor3 = WHITE,
                ClipsDescendants = true,
                Parent = card,
            }, { Corner(16) })
            New("UIGradient", { Rotation = 90, Color = ColorSequence.new(sky, sky:Lerp(WHITE, 0.55)), Parent = pic })
            New("Frame", { Name = "Sea", AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 24), BackgroundColor3 = sea, BorderSizePixel = 0, Parent = pic })
            local isle = New("Frame", {
                Name = "Land",
                AnchorPoint = Vector2.new(0.5, 1),
                Position = UDim2.new(0.5, 0, 1, -14),
                Size = UDim2.new(0.4, 0, 0, 30),
                BackgroundColor3 = land,
                BorderSizePixel = 0,
                Parent = pic,
            }, { Corner(0.5, true) })
            Loop(isle, 2.4, { Position = UDim2.new(0.5, 0, 1, -16) })
            Text({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 7), Size = UDim2.fromOffset(60, 16), Text = it.Sub or "", TextSize = 12, FontFace = S.Title, TextColor3 = WHITE, TextXAlignment = Enum.TextXAlignment.Right, Parent = pic })
            local here = New("Frame", {
                Name = "Here",
                Position = UDim2.fromOffset(10, 8),
                Size = UDim2.fromOffset(0, 18),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundColor3 = RGB(24, 27, 34),
                Visible = false,
                Parent = pic,
            }, { Corner(10), Pad(0, 8, 0, 8) })
            Bind(Text({ Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, Text = "You are here", TextSize = 11, FontFace = F(W_SEMI), Parent = here }), { TextColor3 = "AText" })
            Loop(here, 1.3, { Position = UDim2.fromOffset(10, 6) })
            c.Here = here
            Bind(Text({ Position = UDim2.new(0, 14, 1, -46), Size = UDim2.new(1, -110, 0, 32), Text = it.Name, TextSize = 16, FontFace = S.Title, TextTruncate = Enum.TextTruncate.AtEnd, Parent = card }), { TextColor3 = "Text" })
        else
            Bind(Text({ Position = UDim2.fromOffset(12, 11), Size = UDim2.new(1, -90, 0, 18), Text = it.Name, TextSize = 14, FontFace = F(W_SEMI), TextTruncate = Enum.TextTruncate.AtEnd, Parent = card }), { TextColor3 = "Text" })
            Bind(Text({ Position = UDim2.fromOffset(12, 32), Size = UDim2.new(1, -90, 0, 14), Text = it.Sub or "", TextSize = 11, FontFace = S.Mono, Parent = card }), { TextColor3 = "Sub" })
        end
        local btn = New("TextButton", {
            Name = "Go",
            AnchorPoint = tech and Vector2.new(1, 0.5) or Vector2.new(1, 1),
            Position = tech and UDim2.new(1, -12, 0.5, 0) or UDim2.new(1, -14, 1, -14),
            Size = UDim2.fromOffset(52, tech and 28 or 32),
            AutoButtonColor = false,
            Text = "",
            Parent = card,
        }, { Corner(tech and 7 or "full") })
        c.Grad = AccentGradient(btn, 0)
        c.Edge = Stroke(WHITE, 1, 1, btn)
        c.BtnText = Text({ Size = UDim2.fromScale(1, 1), Text = "Go", TextSize = tech and 11 or 14, FontFace = tech and S.Mono or S.Title, TextXAlignment = Enum.TextXAlignment.Center, Parent = btn })
        c.Btn = btn
        UI.Press(btn)
        W:_on(btn.MouseButton1Click, function()
            if api.Current == i then
                return
            end
            api:Set(i)
            if o.Callback then
                task.spawn(o.Callback, it, i)
            end
        end)
        cards[i] = c
    end
    function api:Set(i)
        if type(i) == "string" then
            for k, it in ipairs(items) do
                if it.Name == i then
                    i = k
                end
            end
        end
        self.Current = tonumber(i) or self.Current
        paint()
    end
    Hook(function()
        paint()
    end)
    return api
end

---------------------------------------------------------------------
-- Discord card: server name, a line about it, the invite and a Join button.
-- Join copies the invite and asks the Discord app (if it's open) to show it.
-- Tab:Discord({ Invite = "https://discord.gg/xxxx", Name = "Slime Hub", Text = "Updates, keys and giveaways" })
---------------------------------------------------------------------
function Tab:Discord(o)
    o = o or {}
    local S, W = Theme.Style, self.Window
    local tech = S.Tech
    local BLURPLE = RGB(88, 101, 242)
    local invite = tostring(o.Invite or "")
    local code = string.match(invite, "discord%.gg/([%w%-]+)") or string.match(invite, "invite/([%w%-]+)") or invite
    local card = UI.Card(self:_host(), { Name = "Discord", Height = 86, LayoutOrder = self:_next(), Clip = true })
    local glow = New("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = BLURPLE,
        BorderSizePixel = 0,
        Parent = card,
    }, { Corner(S.R.Card), New("UIGradient", { Transparency = NumberSequence.new(0.82, 1) }) })
    local _ = glow
    local tile = New("Frame", {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 18, 0.5, 0),
        Size = UDim2.fromOffset(46, 46),
        BackgroundColor3 = BLURPLE,
        Parent = card,
    }, { Corner(tech and 11 or 14) })
    Icon("message-circle", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(22, 22),
        ImageColor3 = WHITE,
        Parent = tile,
    })
    Bind(Text({
        Position = UDim2.fromOffset(78, 17),
        Size = UDim2.new(1, -230, 0, 20),
        Text = o.Name or (W.Title .. " Discord"),
        TextSize = tech and 15 or 17,
        FontFace = tech and F(W_SEMI) or S.Title,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = card,
    }), { TextColor3 = "Text" })
    Bind(Text({
        Position = UDim2.fromOffset(78, 38),
        Size = UDim2.new(1, -230, 0, 16),
        Text = o.Text or "Updates, keys and help from the community",
        TextSize = 12,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = card,
    }), { TextColor3 = "Sub" })
    Text({
        Position = UDim2.fromOffset(78, 56),
        Size = UDim2.new(1, -230, 0, 14),
        Text = "discord.gg/" .. code,
        TextSize = 11,
        FontFace = S.Mono,
        TextColor3 = RGB(184, 191, 255),
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = card,
    })
    local btn = New("TextButton", {
        Name = "Join",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -18, 0.5, 0),
        Size = UDim2.fromOffset(tech and 124 or 132, tech and 34 or 38),
        BackgroundColor3 = BLURPLE,
        AutoButtonColor = false,
        Text = "",
        Parent = card,
    }, { Corner(tech and S.R.Button or "full") })
    Text({
        Size = UDim2.fromScale(1, 1),
        Text = tech and "JOIN DISCORD" or "Join Discord",
        TextSize = tech and 11 or 15,
        FontFace = tech and Font.new(FONT_MONO, W_SEMI) or S.Title,
        TextColor3 = WHITE,
        TextXAlignment = Enum.TextXAlignment.Center,
        Parent = btn,
    })
    UI.Press(btn)
    UI.Hover(btn, btn, 0, 0.12)
    local api = { Invite = invite }
    function api:Join()
        local copied = type(setclipboard) == "function" and pcall(setclipboard, "https://discord.gg/" .. code)
        -- ask a running Discord app to open the invite (does nothing if Discord is closed)
        task.spawn(function()
            local req = (syn and syn.request) or (http and http.request) or http_request or request
            if type(req) == "function" then
                pcall(req, {
                    Url = "http://127.0.0.1:6463/rpc?v=1",
                    Method = "POST",
                    Headers = { ["Content-Type"] = "application/json", Origin = "https://discord.com" },
                    Body = HttpService:JSONEncode({ cmd = "INVITE_BROWSER", nonce = HttpService:GenerateGUID(false), args = { code = code } }),
                })
            end
        end)
        W:Notify({
            Title = copied and "Discord invite copied" or "Join our Discord",
            Content = copied and "Paste it in your browser to join" or ("discord.gg/" .. code),
            Icon = "message-circle",
            Ok = true,
        })
        if o.Callback then
            task.spawn(o.Callback)
        end
    end
    W:_on(btn.MouseButton1Click, function()
        api:Join()
    end)
    table.insert(W._cmds, { Title = "Join Discord", Group = self.Name, Rank = 2, Right = function()
        return "Join"
    end, Run = function()
        api:Join()
    end })
    return api
end

-- >>> Extras.lua
---------------------------------------------------------------------
-- Extras: Tech text scramble, the backdrop, the command palette, "Hi there!"
---------------------------------------------------------------------

-- Tech: letters resolve from random glyphs into the real text
function UI.Scramble(label, text, duration)
    local glyphs = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789/<>#_"
    local token = {}
    UI._scramble = UI._scramble or setmetatable({}, { __mode = "k" })
    UI._scramble[label] = token
    task.spawn(function()
        local start = os.clock()
        while UI._scramble[label] == token do
            local p = math.clamp((os.clock() - start) / (duration or 0.4), 0, 1)
            local shown = math.floor(#text * p)
            local out = string.sub(text, 1, shown)
            for i = shown + 1, #text do
                local ch = string.sub(text, i, i)
                if ch == " " then
                    out ..= " "
                else
                    local r = math.random(1, #glyphs)
                    out ..= string.sub(glyphs, r, r)
                end
            end
            label.Text = out
            if p >= 1 then
                break
            end
            task.wait(0.03)
        end
        if UI._scramble[label] == token then
            label.Text = text
        end
    end)
end

-- "Hi there!" speech bubble next to the sidebar mascot (Slime)
function UI.Hi(parent, position, text)
    local S = Theme.Style
    local b = New("Frame", {
        Name = "Hi",
        Position = position,
        Size = UDim2.fromOffset(0, 24),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
        ZIndex = 9,
        Parent = parent,
    }, { Corner(12), Pad(0, 10, 0, 10) })
    AccentGradient(b, 0)
    local l = Bind(Text({
        Size = UDim2.new(0, 0, 1, 0),
        AutomaticSize = Enum.AutomaticSize.X,
        Text = text or "Hi there!",
        TextSize = 13,
        FontFace = S.Title,
        ZIndex = 10,
        Parent = b,
    }), { TextColor3 = "Ink" })
    local sc = New("UIScale", { Scale = 0.4, Parent = b })
    Tween(sc, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
    task.delay(2.4, function()
        Tween(sc, 0.3, { Scale = 0.8 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        Tween(b, 0.3, { BackgroundTransparency = 1 })
        Tween(l, 0.3, { TextTransparency = 1 })
        task.delay(0.35, function()
            b:Destroy()
        end)
    end)
    return b
end

---------------------------------------------------------------------
-- Backdrop behind the window: Slime = drifting blobs + rising bubbles,
-- Tech = a moving perspective floor. It lives in the window holder, so it moves and hides with it.
---------------------------------------------------------------------
function UI.Backdrop(W)
    local S = W.S
    local bd = New("CanvasGroup", {
        Name = "Backdrop",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, 320, 1, 210),
        BackgroundTransparency = 1,
        GroupTransparency = 1,
        ZIndex = 0,
        Parent = W.Holder,
    })
    -- the moving floor / blobs and bubbles spilled outside the window in game: nothing is drawn now
    if true then
        return bd
    end
    if S.Tech then
        -- floor: horizontal lines that get closer towards the horizon and scroll towards you,
        -- plus lines that fan out from the vanishing point; faded towards the top
        local floor = New("Frame", {
            Name = "Floor",
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 360),
            BackgroundTransparency = 1,
            ClipsDescendants = true,
            Parent = bd,
        })
        New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NSK(0, 1), NSK(0.1, 1), NSK(0.8, 0), NSK(1, 0) }), Parent = bd })
        local rows = {}
        for i = 1, 14 do
            rows[i] = New("Frame", { Size = UDim2.new(1, 0, 0, 1), BorderSizePixel = 0, Parent = floor })
        end
        for i = -10, 10 do
            local f = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0),
                Position = UDim2.fromScale(0.5, 0),
                Size = UDim2.new(0, 1, 0, 760),
                Rotation = -i * 7,
                BorderSizePixel = 0,
                Parent = floor,
            })
            Bind(f, { BackgroundColor3 = "A" })
            f.BackgroundTransparency = 0.9
        end
        Hook(function(T)
            for _, r in ipairs(rows) do
                r.BackgroundColor3 = T.A
            end
        end)
        task.spawn(function()
            local phase = 0
            while bd.Parent do
                phase = (phase + 0.012) % 1
                for i, r in ipairs(rows) do
                    local z = (i - 1 + phase) / #rows -- 0 = horizon, 1 = near
                    local y = 360 * (z * z)
                    r.Position = UDim2.fromOffset(0, y)
                    r.BackgroundTransparency = 0.95 - 0.06 * z
                end
                task.wait(1 / 30)
            end
        end)
    else
        local b1 = New("Frame", { Name = "Blob", Position = UDim2.new(0, -120, 0, 400), Size = UDim2.fromOffset(460, 420), BorderSizePixel = 0, Parent = bd }, { Corner(0.48, true) })
        local b2 = New("Frame", { Name = "Blob", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 140, 0, -120), Size = UDim2.fromOffset(420, 400), BorderSizePixel = 0, Parent = bd }, { Corner(0.48, true) })
        Bind(b1, { BackgroundColor3 = "A" })
        Bind(b2, { BackgroundColor3 = "B" })
        b1.BackgroundTransparency, b2.BackgroundTransparency = 0.94, 0.95
        Loop(b1, 9, { Position = UDim2.new(0, -90, 0, 380), Size = UDim2.fromOffset(430, 450) })
        Loop(b2, 11, { Position = UDim2.new(1, 110, 0, -96), Size = UDim2.fromOffset(450, 380) })
        local spots = { { 60, 14, 0 }, { 180, 8, 4 }, { 300, 20, 7 }, { 420, 10, 2 }, { 560, 16, 9 }, { 700, 9, 5 }, { 820, 22, 1 }, { 940, 12, 6 }, { 1060, 18, 3 }, { 1180, 10, 8 } }
        for i, s in ipairs(spots) do
            local b = New("Frame", {
                Name = "Bubble",
                AnchorPoint = Vector2.new(0.5, 0),
                Position = UDim2.new(s[1] / 1280, 0, 1, 30),
                Size = UDim2.fromOffset(s[2], s[2]),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Parent = bd,
            }, { Corner("full") })
            local st = Stroke(WHITE, 1, 1.5, b)
            Hook(function(T)
                b.BackgroundColor3 = T.A
                st.Color = T.A
            end)
            local dur = 11 + (i % 4) * 2
            task.spawn(function()
                task.wait(s[3])
                while b.Parent do
                    b.Position = UDim2.new(s[1] / 1280, 0, 1, 30)
                    Tween(b, dur, { Position = UDim2.new(s[1] / 1280, -8, 0.22, 0) }, Enum.EasingStyle.Linear)
                    Tween(b, dur * 0.12, { BackgroundTransparency = 0.88 })
                    Tween(st, dur * 0.12, { Transparency = 0.68 })
                    task.wait(dur * 0.65)
                    Tween(b, dur * 0.35, { BackgroundTransparency = 1 })
                    Tween(st, dur * 0.35, { Transparency = 1 })
                    task.wait(dur * 0.35 + 0.05)
                end
            end)
        end
    end
    return bd
end

function Window:SetBackdrop(on)
    self.BackdropOn = on and true or false
    if self.Backdrop then
        Tween(self.Backdrop, 0.4, { GroupTransparency = (self.BackdropOn and self.Visible) and 0 or 1 })
    end
    self:_saveLook()
end

---------------------------------------------------------------------
-- Command palette (Search / Ctrl+K): find toggles, buttons and tabs and run them
---------------------------------------------------------------------
function UI.CommandPalette(W)
    local S = W.S
    local tech = S.Tech
    local pal = { Open = false, Sel = 1, Items = {}, Rows = {} }
    local overlay = New("TextButton", {
        Name = "Search",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = RGB(19, 21, 27),
        BackgroundTransparency = 1,
        AutoButtonColor = false,
        Text = "",
        Visible = false,
        ZIndex = 40,
        Parent = W.Main,
    })
    local panel = New("Frame", {
        Name = "Panel",
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 34),
        Size = UDim2.fromOffset(480, 66),
        BackgroundColor3 = tech and RGB(24, 27, 34) or RGB(28, 32, 40),
        ClipsDescendants = true,
        ZIndex = 41,
        Parent = overlay,
    }, { Corner(tech and 12 or 22) })
    Stroke(RGB(48, 54, 66), 0, 1, panel)
    local psc = New("UIScale", { Parent = panel })
    Icon("search", {
        AnchorPoint = Vector2.new(0, 0.5),
        Position = UDim2.new(0, 16, 0, 27),
        Size = UDim2.fromOffset(18, 18),
        ImageColor3 = RGB(125, 132, 145),
        ZIndex = 42,
        Parent = panel,
    })
    local box = New("TextBox", {
        Name = "Query",
        Position = UDim2.fromOffset(46, 0),
        Size = UDim2.new(1, -110, 0, 54),
        BackgroundTransparency = 1,
        Text = "",
        PlaceholderText = "Search features, tabs, places",
        TextSize = 15,
        FontFace = F(W_REG),
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        ZIndex = 42,
        Parent = panel,
    })
    Bind(box, { TextColor3 = "Text", PlaceholderColor3 = "Sub" })
    local esc = New("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -14, 0, 27),
        Size = UDim2.fromOffset(34, 20),
        BackgroundColor3 = RGB(38, 43, 53),
        ZIndex = 42,
        Parent = panel,
    }, { Corner(tech and 5 or 10) })
    Text({ Size = UDim2.fromScale(1, 1), Text = "Esc", TextSize = 11, FontFace = tech and S.Mono or F(W_MED), TextColor3 = RGB(154, 161, 172), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 43, Parent = esc })
    New("Frame", { Position = UDim2.fromOffset(0, 54), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = RGB(40, 45, 55), BorderSizePixel = 0, ZIndex = 42, Parent = panel })
    local list = New("Frame", {
        Name = "Results",
        Position = UDim2.fromOffset(6, 60),
        Size = UDim2.new(1, -12, 0, 0),
        BackgroundTransparency = 1,
        ZIndex = 42,
        Parent = panel,
    }, { List(2) })
    local empty = Text({
        Position = UDim2.fromOffset(18, 60),
        Size = UDim2.new(1, -36, 0, 44),
        Text = "Nothing matches that.",
        TextSize = 13,
        TextColor3 = RGB(125, 132, 145),
        Visible = false,
        ZIndex = 42,
        Parent = panel,
    })

    local function paintSel()
        for i, r in ipairs(pal.Rows) do
            r.BackgroundTransparency = i == pal.Sel and 0 or 1
        end
    end
    local function build()
        for _, r in ipairs(pal.Rows) do
            r:Destroy()
        end
        table.clear(pal.Rows)
        local q = string.lower(Trim(box.Text))
        local sorted = table.clone(W._cmds)
        for i, c in ipairs(sorted) do
            c._i = c._i or i
        end
        table.sort(sorted, function(a, b)
            if (a.Rank or 9) ~= (b.Rank or 9) then
                return (a.Rank or 9) < (b.Rank or 9)
            end
            return a._i < b._i
        end)
        local out = {}
        for _, c in ipairs(sorted) do
            if q == "" or string.find(string.lower(c.Title), q, 1, true) then
                table.insert(out, c)
            end
            if (q == "" and #out >= 6) or #out >= 7 then
                break
            end
        end
        pal.Items = out
        pal.Sel = math.clamp(pal.Sel, 1, math.max(1, #out))
        local T = Theme.T
        for i, c in ipairs(out) do
            local r = New("TextButton", {
                Name = "Result",
                Size = UDim2.new(1, 0, 0, 42),
                BackgroundColor3 = tech and RGB(32, 36, 44) or RGB(36, 41, 51),
                BackgroundTransparency = 1,
                AutoButtonColor = false,
                Text = "",
                LayoutOrder = i,
                ZIndex = 43,
                Parent = list,
            }, { Corner(tech and 8 or 14) })
            Text({ Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -170, 1, 0), Text = c.Title, TextSize = 14, TextColor3 = T.Text, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 44, Parent = r })
            Text({
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -54, 0, 0),
                Size = UDim2.fromOffset(110, 42),
                Text = c.Group or "",
                TextSize = 12,
                FontFace = tech and S.Mono or F(W_REG),
                TextColor3 = T.Sub,
                TextXAlignment = Enum.TextXAlignment.Right,
                ZIndex = 44,
                Parent = r,
            })
            Text({
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -12, 0, 0),
                Size = UDim2.fromOffset(36, 42),
                Text = c.Right and c.Right() or "",
                TextSize = 12,
                FontFace = F(W_SEMI),
                TextColor3 = (c.Hot and c.Hot()) and T.AText or T.Sub,
                TextXAlignment = Enum.TextXAlignment.Right,
                ZIndex = 44,
                Parent = r,
            })
            r.MouseEnter:Connect(function()
                pal.Sel = i
                paintSel()
            end)
            r.MouseButton1Click:Connect(function()
                pal:Run(c)
            end)
            pal.Rows[i] = r
        end
        empty.Visible = #out == 0
        Tween(panel, 0.25, { Size = UDim2.fromOffset(480, 60 + (#out == 0 and 48 or #out * 44) + 6) })
        paintSel()
    end
    function pal:Run(c)
        self:Close()
        task.spawn(function()
            pcall(c.Run)
        end)
    end
    function pal:Show()
        if self.Open then
            return
        end
        if not W.Visible then
            W:SetVisible(true)
        end
        self.Open = true
        box.Text = ""
        self.Sel = 1
        overlay.Visible = true
        overlay.BackgroundTransparency = 1
        Tween(overlay, 0.25, { BackgroundTransparency = 0.28 })
        psc.Scale = 0.92
        Tween(psc, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
        build()
        task.defer(function()
            box:CaptureFocus()
        end)
    end
    function pal:Close()
        if not self.Open then
            return
        end
        self.Open = false
        box:ReleaseFocus()
        Tween(overlay, 0.2, { BackgroundTransparency = 1 })
        Tween(psc, 0.2, { Scale = 0.95 })
        task.delay(0.2, function()
            if not self.Open then
                overlay.Visible = false
            end
        end)
    end
    overlay.MouseButton1Click:Connect(function()
        pal:Close()
    end)
    box:GetPropertyChangedSignal("Text"):Connect(function()
        if pal.Open then
            pal.Sel = 1
            build()
        end
    end)
    box.FocusLost:Connect(function(enter)
        if enter and pal.Open and pal.Items[pal.Sel] then
            pal:Run(pal.Items[pal.Sel])
        end
    end)
    W:_on(UserInputService.InputBegan, function(input)
        if input.UserInputType ~= Enum.UserInputType.Keyboard then
            return
        end
        local k = input.KeyCode
        if pal.Open then
            if k == Enum.KeyCode.Escape then
                pal:Close()
            elseif k == Enum.KeyCode.Down then
                pal.Sel = math.min(pal.Sel + 1, #pal.Items)
                paintSel()
            elseif k == Enum.KeyCode.Up then
                pal.Sel = math.max(pal.Sel - 1, 1)
                paintSel()
            end
        elseif k == Enum.KeyCode.K and (UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)) then
            pal:Show()
        end
    end)
    pal.Box = box
    return pal
end

function Window:OpenSearch()
    if self.Cmd then
        self.Cmd:Show()
    end
end

-- >>> Settings.lua
---------------------------------------------------------------------
-- Built-in Settings tab (colour, background, island notifications, intro,
-- window, config) and config save / load
---------------------------------------------------------------------

-- Colour picker card: Slime "Slime colour", Tech "Accent"
function Tab:_swatches()
    local S, W = Theme.Style, self.Window
    local tech = S.Tech
    local set = SlimeUI.Palettes[S.Name]
    local card = UI.Card(self:_host(), { Name = "Colours", Height = tech and 112 or 116, LayoutOrder = self:_next() })
    Bind(Text({
        Position = UDim2.fromOffset(16, 15),
        Size = UDim2.new(1, -32, 0, 18),
        Text = tech and "Accent" or "Slime colour",
        TextSize = 14,
        FontFace = F(tech and W_MED or W_SEMI),
        Parent = card,
    }), { TextColor3 = "Text" })
    Bind(Text({
        Position = UDim2.fromOffset(16, 34),
        Size = UDim2.new(1, -32, 0, 16),
        Text = tech and "Tints bars, toggles and the island" or "Tints the mascot, toggles, bars and the island",
        TextSize = 12,
        Parent = card,
    }), { TextColor3 = "Sub" })
    local grid = New("Frame", {
        Name = "Swatches",
        Position = UDim2.fromOffset(16, 58),
        Size = UDim2.new(1, -32, 0, tech and 46 or 50),
        BackgroundTransparency = 1,
        Parent = card,
    })
    New("UIGridLayout", {
        CellSize = UDim2.new(0.25, -8, 1, 0),
        CellPadding = UDim2.fromOffset(10, 0),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = grid,
    })
    local buttons = {}
    local function paint()
        for name, b in pairs(buttons) do
            local p = set[name]
            local on = W.Palette == name
            Tween(b.Frame, 0.25, { BackgroundColor3 = on and p.A or (tech and RGB(21, 23, 29) or RGB(25, 29, 36)), BackgroundTransparency = on and 0.88 or 0 })
            b.Stroke.Color = on and p.A or (tech and RGB(38, 41, 47) or RGB(41, 46, 57))
            b.Stroke.Transparency = on and 0.66 or 0
        end
    end
    for i, name in ipairs(set.Order) do
        local p = set[name]
        local b = New("TextButton", {
            Name = name,
            AutoButtonColor = false,
            Text = "",
            LayoutOrder = i,
            Parent = grid,
        }, { Corner(tech and 10 or "full") })
        local st = Stroke(WHITE, 0, 1, b)
        if tech then
            New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 12, 0.5, 0),
                Size = UDim2.fromOffset(20, 20),
                BackgroundColor3 = WHITE,
                BorderSizePixel = 0,
                Parent = b,
            }, { Corner(6), New("UIGradient", { Rotation = 45, Color = ColorSequence.new(p.A, p.B) }) })
        else
            UI.Mascot(b, {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 12, 0.5, 0),
                Size = UDim2.fromOffset(24, 24),
                Shine = false,
                Bob = false,
                Colors = { A = p.A, B = p.B, Ink = p.Ink },
            })
        end
        Bind(Text({
            Position = UDim2.fromOffset(tech and 42 or 46, 0),
            Size = UDim2.new(1, -50, 1, 0),
            Text = name,
            TextSize = tech and 13 or 14,
            FontFace = tech and F(W_MED) or S.Title,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = b,
        }), { TextColor3 = "Text" })
        UI.Press(b)
        buttons[name] = { Frame = b, Stroke = st }
        W:_on(b.MouseButton1Click, function()
            if W.Palette == name then
                return
            end
            W:SetPalette(name)
            if W.Island then
                W.Island:Notify({
                    Title = (tech and "Accent: " or "Slime colour: ") .. name,
                    Content = tech and "Applied to every control" or "Your slime changed colour",
                    Ok = true,
                })
            end
        end)
    end
    Hook(function()
        paint()
    end)
    return card
end

function Window:_buildSettings()
    local S = self.S
    local tech = S.Tech
    local tab = self:Tab({
        Name = "Settings",
        Icon = "sliders-horizontal",
        Description = tech and "Interface" or "Colours and behaviour",
        _order = 1e6,
        _settings = true,
    })
    self.SettingsTab = tab
    tab:_swatches()

    local look = tab:Section(nil)
    look:Toggle({
        Name = "Island notifications",
        Description = "Show feature changes in the top pill",
        Default = self.IslandNotify,
        Callback = function(v)
            self.IslandNotify = v
            self:_saveLook()
            if v and self.Island then
                self.Island:Notify({ Title = "Notifications on", Content = "Changes show up here", Ok = true })
            end
        end,
    })
    look:Button({
        Name = "Intro",
        Description = tech and "Logo loads, then the window builds itself from tiles" or "A slime drop splashes and the window jiggles open",
        ButtonText = "Replay",
        Callback = function()
            self:ReplayIntro()
        end,
    })

    local win = tab:Section("Window")
    win:Slider({
        Name = "UI scale",
        Min = 60,
        Max = 130,
        Increment = 5,
        Default = 100,
        Suffix = "%",
        Callback = function(v)
            self:SetScale(v / 100)
        end,
    })
    win:Toggle({
        Name = "Background blur",
        Description = "Blur the game world behind the window",
        Default = self.BlurEnabled,
        Callback = function(v)
            self:SetBlur(v)
        end,
    })
    win:Keybind({
        Name = "Show / hide",
        Description = "Key that opens and closes the window",
        Default = self.ToggleKey,
        Changed = function(k)
            self.ToggleKey = k
        end,
    })

    if typeof(writefile) == "function" then
        local cfg = tab:Section("Config")
        local nameBox = cfg:Input({ Name = "Config name", Placeholder = "default", Default = "default" })
        cfg:Button({
            Name = "Save config",
            Description = "Store every option with a flag",
            ButtonText = "Save",
            ButtonIcon = "save",
            Callback = function()
                local n = Trim(nameBox.Value) ~= "" and Trim(nameBox.Value) or "default"
                local ok = self:SaveConfig(n)
                self:Notify({ Title = ok and "Config saved" or "Couldn't save config", Content = n, Type = ok and "Success" or "Error", Duration = 3 })
            end,
        })
        cfg:Button({
            Name = "Load config",
            Description = "Put saved options back",
            ButtonText = "Load",
            ButtonIcon = "folder-open",
            Callback = function()
                local n = Trim(nameBox.Value) ~= "" and Trim(nameBox.Value) or "default"
                local ok = self:LoadConfig(n)
                self:Notify({ Title = ok and "Config loaded" or "Config not found", Content = n, Type = ok and "Success" or "Warning", Duration = 3 })
            end,
        })
    end

    local about = tab:Section("About")
    about:Paragraph(self.Title, "Made with SlimeUI " .. SlimeUI.Version .. " by " .. SlimeUI.Author .. ".")
    about:Button({
        Name = "Unload",
        Description = "Close the window and remove everything",
        ButtonText = "Unload",
        Style = "Danger",
        Callback = function()
            self:Destroy()
        end,
    })
end

---------------------------------------------------------------------
-- Config: every option with a Flag is saved as JSON in <Folder>/configs/<name>.json
---------------------------------------------------------------------
function Window:SaveConfig(name)
    if typeof(writefile) ~= "function" then
        return false
    end
    local data = {}
    for flag, api in pairs(SlimeUI.Options) do
        local v = api.Value
        if typeof(v) == "EnumItem" then
            v = { __enum = "KeyCode", name = v.Name }
        end
        if v ~= nil then
            data[flag] = v
        end
    end
    return WriteJSON(SlimeUI.Folder .. "/configs/" .. tostring(name or "default") .. ".json", data)
end

function Window:LoadConfig(name)
    local data = ReadJSON(SlimeUI.Folder .. "/configs/" .. tostring(name or "default") .. ".json")
    if not data then
        return false
    end
    for flag, v in pairs(data) do
        local api = SlimeUI.Options[flag]
        if api and api.Set then
            if type(v) == "table" and v.__enum == "KeyCode" then
                v = Enum.KeyCode[v.name]
            end
            pcall(api.Set, api, v)
        end
    end
    return true
end

-- >>> Intro.lua
---------------------------------------------------------------------
-- Startup and intros
-- Slime: a drop falls, splashes, the window grows out of the splash, cards pop in,
--        the mascot says hi and the island buds up.
-- Tech:  a loader counts to 100 %, the logo flies into the sidebar, the window builds
--        itself from tiles, then the island extends.
---------------------------------------------------------------------
function Window:_start()
    local opts = self.Opts
    if opts.Island ~= false then
        self.Island = UI.Island(self)
    end
    self.Backdrop = UI.Backdrop(self)
    self.Cmd = UI.CommandPalette(self)
    table.insert(self._cmds, {
        Title = "Replay intro",
        Group = "Look",
        Rank = 4,
        Run = function()
            self:ReplayIntro()
        end,
    })
    task.defer(function()
        if not self.Current then
            local first
            for _, t in ipairs(self.Tabs) do
                if not first or t.Order < first.Order then
                    first = t
                end
            end
            if first then
                self:SelectTab(first)
            end
        end
    end)
    if opts.Intro == false or opts.Loader == false then
        task.defer(function()
            self:_open(false)
        end)
    else
        task.defer(function()
            self:_intro()
        end)
    end
end

function Window:_open(fromIntro)
    if self.Destroyed then
        return
    end
    self._introShow = fromIntro
    self:SetVisible(true)
    self._introRunning = false
    self:_afterOpen()
end

-- after the window is up: cards pop in, "Hi there!", the island appears
function Window:_afterOpen()
    local S = self.S
    task.delay(0.1, function()
        if self.Current and not self.Destroyed then
            UI.Pop(self.Current.Page)
        end
    end)
    if self.Island then
        task.delay(S.Tech and 0.7 or 0.75, function()
            if self.Destroyed then
                return
            end
            if self.Island.Root.Visible then
                self.Island:Gulp()
                self.Island:Refresh()
            else
                self.Island:Bud()
            end
        end)
    end
end

function Window:_intro()
    if self.Destroyed then
        return
    end
    self._introRunning = true
    self:_blur(self.BlurEnabled)
    if self.S.Tech then
        self:_introTech()
    else
        self:_introSlime()
    end
end

function Window:ReplayIntro()
    if self._introRunning or self.Destroyed then
        return
    end
    if self.Cmd then
        self.Cmd:Close()
    end
    self._visToken = {}
    self.Visible = false
    self._collapsed = false
    self._animating = false
    self.Holder.Visible = false
    self.Main.GroupTransparency = 1
    if self.Backdrop then
        self.Backdrop.GroupTransparency = 1
    end
    if self.Island then
        self.Island:Refresh()
    end
    self:_intro()
end

-- where the window will sit on screen (absolute pixels)
function Window:_screenRect()
    local _, s = self:_metrics()
    local vp = self.Gui.AbsoluteSize
    local pos = self._restore or UDim2.fromScale(0.5, 0.5)
    local cx = vp.X * pos.X.Scale + pos.X.Offset
    local cy = vp.Y * pos.Y.Scale + pos.Y.Offset
    local w, h = self.Base.X * s, self.Base.Y * s
    return cx, cy, w, h, s
end

function Window:_introSlime()
    local root = New("Frame", { Name = "Intro", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 60, Parent = self.Gui })
    local cx, cy, _, _, s = self:_screenRect()
    local T = Theme.T
    local function blob(w, h, color)
        local f = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Size = UDim2.fromOffset(w, h),
            BackgroundColor3 = color or WHITE,
            BorderSizePixel = 0,
            ZIndex = 61,
            Parent = root,
        }, { Corner(0.5, true) })
        if not color then
            New("UIGradient", { Rotation = 90, Color = ColorSequence.new(T.A, T.B), Parent = f })
        end
        return f
    end
    -- the drop falls, stretching, then squashes flat on landing
    local drop = blob(40, 56)
    drop.Position = UDim2.fromOffset(cx, cy - 420)
    Tween(drop, 0.6, { Position = UDim2.fromOffset(cx, cy) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
    task.delay(0.6, function()
        Tween(drop, 0.12, { Size = UDim2.fromOffset(100, 22) }, Enum.EasingStyle.Quad)
        Tween(drop, 0.3, { Size = UDim2.fromOffset(150, 10), BackgroundTransparency = 1 })
        -- splash: droplets fly out and fall
        local dirs = { { -90, -60, 24 }, { 95, -50, 24 }, { -40, -100, 16 }, { 50, -95, 16 }, { -130, -20, 16 }, { 135, -15, 16 }, { -70, -30, 12 }, { 75, -35, 12 } }
        for i, d in ipairs(dirs) do
            local p = blob(d[3], d[3], i % 2 == 0 and T.B or T.A)
            p.Position = UDim2.fromOffset(cx, cy)
            local tx, ty = cx + d[1], cy + d[2]
            Tween(p, 0.42, { Position = UDim2.fromOffset(tx, ty) }, Enum.EasingStyle.Quad)
            task.delay(0.3, function()
                Tween(p, 0.4, { Position = UDim2.fromOffset(tx, ty + 34), Size = UDim2.fromOffset(4, 4), BackgroundTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            end)
        end
        -- the window grows out of the splash and wobbles into shape
        task.delay(0.08, function()
            self.Scale.Scale = s * 0.06
            self:_open(true)
            Tween(self.Scale, 1.1, { Scale = s }, Enum.EasingStyle.Elastic)
        end)
        task.delay(1.2, function()
            root:Destroy()
        end)
    end)
end

function Window:_introTech()
    local S = self.S
    local root = New("Frame", { Name = "Intro", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 60, Parent = self.Gui })
    local cx, cy, w, h, s = self:_screenRect()
    local T = Theme.T
    -- loader: title, a thin bar, the current step and a percentage
    local loader = New("CanvasGroup", {
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.fromOffset(cx, cy + 20),
        Size = UDim2.fromOffset(300, 70),
        BackgroundTransparency = 1,
        GroupTransparency = 1,
        ZIndex = 62,
        Parent = root,
    })
    Text({ Size = UDim2.new(1, 0, 0, 24), Text = self.Title, TextSize = 20, FontFace = F(W_SEMI), TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 63, Parent = loader })
    local track = New("Frame", { Position = UDim2.fromOffset(0, 36), Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = RGB(34, 37, 45), BorderSizePixel = 0, ZIndex = 63, Parent = loader }, { Corner(1) })
    local bar = New("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 64, Parent = track })
    New("UIGradient", { Color = ColorSequence.new(T.A, T.B), Parent = bar })
    local msg = Text({ Position = UDim2.fromOffset(0, 46), Size = UDim2.new(1, -50, 0, 14), Text = "RESOLVING GAME", TextSize = 11, FontFace = S.Mono, TextColor3 = T.Sub, ZIndex = 63, Parent = loader })
    local pct = Text({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 46), Size = UDim2.fromOffset(50, 14), Text = "0%", TextSize = 11, FontFace = S.Mono, TextColor3 = T.Sub, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 63, Parent = loader })
    loader.Position = UDim2.fromOffset(cx, cy + 28)
    Tween(loader, 0.45, { GroupTransparency = 0, Position = UDim2.fromOffset(cx, cy + 20) })
    -- the logo above the loader
    local logo = { Root = UI.Logo(root, self, UDim2.fromOffset(72, 72), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(cx, cy - 30), ZIndex = 63 }) }
    local msgs = { "RESOLVING GAME", "CHECKING KEY", "LOADING MODULES", "READY" }
    task.spawn(function()
        local p = 0
        while p < 100 do
            p = math.min(100, p + 2 + math.random(0, 2))
            bar.Size = UDim2.fromScale(p / 100, 1)
            pct.Text = p .. "%"
            msg.Text = msgs[math.min(4, math.floor(p / 26) + 1)]
            if p >= 100 then
                pct.TextColor3 = T.AText
            end
            task.wait(0.022)
        end
    end)
    task.delay(1.15, function()
        -- stage 1: loader leaves, the logo flies to the sidebar, tiles build the window
        Tween(loader, 0.3, { GroupTransparency = 1, Position = UDim2.fromOffset(cx, cy + 14) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        local lx, ly = cx - w / 2 + (18 + 17) * s, cy - h / 2 + (18 + 17) * s
        Tween(logo.Root, 0.75, { Position = UDim2.fromOffset(lx, ly), Size = UDim2.fromOffset(34 * s, 34 * s) }, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
        local grid = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromOffset(cx, cy),
            Size = UDim2.fromOffset(w, h),
            BackgroundTransparency = 1,
            ClipsDescendants = true,
            ZIndex = 61,
            Parent = root,
        }, { Corner(S.R.Window * s) })
        local cols, rows = 12, 8
        for r = 0, rows - 1 do
            for c = 0, cols - 1 do
                local tile = New("Frame", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale((c + 0.5) / cols, (r + 0.5) / rows),
                    Size = UDim2.new(1 / cols, -1, 1 / rows, -1),
                    BackgroundColor3 = T.A,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    ZIndex = 61,
                    Parent = grid,
                })
                local sc = New("UIScale", { Scale = 0.5, Parent = tile })
                task.delay((c + r) * 0.032, function()
                    Tween(sc, 0.5, { Scale = 1 }, Enum.EasingStyle.Quint)
                    Tween(tile, 0.22, { BackgroundTransparency = 0.45 })
                    task.delay(0.25, function()
                        Tween(tile, 0.3, { BackgroundColor3 = RGB(22, 25, 32), BackgroundTransparency = 0 })
                    end)
                end)
            end
        end
        task.delay(0.93, function()
            -- stage 2: the real window appears under the tiles, the tiles fade away
            self.Scale.Scale = s
            self:_open(true)
            if self.Current then
                UI.Scramble(self.HeadTitle, self.Current.Name, 0.42)
            end
            for _, tile in ipairs(grid:GetChildren()) do
                if tile:IsA("Frame") then
                    Tween(tile, 0.45, { BackgroundTransparency = 1 })
                end
            end
            Tween(logo.Root, 0.2, { Size = UDim2.fromOffset(30 * s, 30 * s) })
            task.delay(0.1, function()
                logo.Root.Visible = false
            end)
            task.delay(0.6, function()
                root:Destroy()
            end)
        end)
    end)
end

-- >>> KeySystem.lua
---------------------------------------------------------------------
-- Key system: the key check (local list, key server or your own Validate)
-- and the two Get Key screens from the mockups.
-- SlimeUI:KeySystem({ Style = "Slime" | "Tech", Title, Subtitle, Key = { ... } | Api = url, Link, Discord, Premium, SaveKey, FileName })
-- returns true, info when the key is good, false when the player closed the screen.
---------------------------------------------------------------------
function SlimeUI:KeySystem(o)
    o = o or {}
    local file = o.FileName or (SlimeUI.Folder .. "/key.txt")
    local keys = o.Key or o.Keys
    if type(keys) == "string" then
        keys = { keys }
    end
    local apiUrl, apiHwid, apiTimeout = nil, nil, 10
    if type(o.Api) == "string" then
        apiUrl = o.Api
    elseif type(o.Api) == "table" then
        apiUrl, apiHwid = o.Api.Url, o.Api.Hwid
        apiTimeout = tonumber(o.Api.Timeout) or apiTimeout
    end
    if type(apiUrl) == "string" then
        apiUrl = string.gsub(apiUrl, "/+$", "")
    else
        apiUrl = nil
    end
    local NETWORK = "Couldn't reach the key server. Try again."
    local style = Styles[o.Style or ""] or Styles.Slime
    local WRONG = style.Tech and "This key is not valid or has expired" or "That key is wrong or ran out. Grab a new one."
    local info

    local function hwid()
        if type(apiHwid) == "function" then
            local ok, h = pcall(apiHwid)
            if ok and h ~= nil and tostring(h) ~= "" then
                return tostring(h)
            end
        end
        if typeof(gethwid) == "function" then
            local ok, h = pcall(gethwid)
            if ok and h ~= nil and tostring(h) ~= "" then
                return tostring(h)
            end
        end
        local ok, id = pcall(function()
            return game:GetService("RbxAnalyticsService"):GetClientId()
        end)
        return ok and id or "unknown"
    end

    -- returns valid, message, networkError
    local function remote(k)
        local url = apiUrl .. "/verify?key=" .. HttpService:UrlEncode(k) .. "&hwid=" .. HttpService:UrlEncode(hwid())
        local finished, ok, body = false, false, nil
        task.spawn(function()
            ok, body = pcall(function()
                return game:HttpGet(url)
            end)
            finished = true
        end)
        local started = os.clock()
        while not finished and os.clock() - started < apiTimeout do
            task.wait(0.05)
        end
        if not finished or not ok or type(body) ~= "string" then
            return false, NETWORK, true
        end
        local decoded, data = pcall(function()
            return HttpService:JSONDecode(body)
        end)
        if not decoded or type(data) ~= "table" then
            return false, NETWORK, true
        end
        if data.valid == true then
            info = { Key = data.key or k, Tier = data.tier or "free", ExpiresAt = tonumber(data.expiresAt), Remaining = tonumber(data.remaining) }
            return true
        end
        return false, type(data.message) == "string" and data.message or WRONG
    end

    local function check(k)
        k = Trim(k)
        if k == "" then
            return false, "Paste a key first."
        end
        if o.Validate then
            local ok, res, msg = pcall(o.Validate, k)
            if not ok then
                return false, "Couldn't check the key. Try again."
            end
            if res then
                return true
            end
            return false, msg or WRONG
        end
        if apiUrl then
            return remote(k)
        end
        for _, v in ipairs(keys or {}) do
            if Trim(v) == k then
                return true
            end
        end
        return false, WRONG
    end

    -- a key saved last time skips the screen
    local savedKey, savedMsg
    if o.SaveKey ~= false and typeof(isfile) == "function" and typeof(readfile) == "function" then
        local ok, saved = pcall(function()
            return isfile(file) and readfile(file) or nil
        end)
        if ok and saved and Trim(saved) ~= "" then
            local valid, msg = check(saved)
            if valid then
                SlimeUI.KeyInfo = info
                return true, info
            end
            savedKey, savedMsg = Trim(saved), msg
        end
    end

    local look = (ReadJSON(SlimeUI.Folder .. "/look.json") or {})[style.Name] or {}
    Theme.Binds = setmetatable({}, { __mode = "k" })
    Theme.Hooks = {}
    Theme.Build(style, look.Palette or o.Palette)

    local screen = {
        o = o,
        S = style,
        Check = check,
        Info = function()
            return info
        end,
        File = file,
        SavedKey = savedKey,
        SavedMsg = savedMsg,
        Result = nil,
    }
    local gui = NewScreenGui("SlimeUIKey", 10000)
    screen.Gui = gui
    screen.Conns = {}
    if style.Tech then
        UI.KeyTech(screen)
    else
        UI.KeySlime(screen)
    end
    while screen.Result == nil do
        task.wait(0.05)
    end
    for _, c in ipairs(screen.Conns) do
        pcall(function()
            c:Disconnect()
        end)
    end
    SlimeUI._KeyScreen = nil
    if screen.Result then
        SlimeUI.KeyInfo = info
    end
    return screen.Result, screen.Result and info or nil
end

---------------------------------------------------------------------
-- shared pieces of both key screens
---------------------------------------------------------------------
local function KeyOn(screen, sig, fn)
    local c = sig:Connect(fn)
    table.insert(screen.Conns, c)
    return c
end

-- copy a link and say so
local function KeyCopy(screen, url, title, sub)
    local ok = false
    if type(setclipboard) == "function" and type(url) == "string" then
        ok = pcall(setclipboard, url)
    end
    screen.Toast(ok and title or "Couldn't copy the link", ok and sub or tostring(url or ""))
end

-- runs the check; 3 wrong keys in a row lock Verify for 5 seconds
local function KeyVerify(screen, key, onResult)
    if screen.Busy then
        return
    end
    if screen.LockedUntil and os.clock() < screen.LockedUntil then
        onResult(false, string.format("Too many tries. Wait %ds.", math.ceil(screen.LockedUntil - os.clock())), false)
        return
    end
    screen.Busy = true
    task.spawn(function()
        local started = os.clock()
        local ok, msg, network = screen.Check(key)
        local minTime = screen.S.Tech and 1.3 or 1.1
        if os.clock() - started < minTime then
            task.wait(minTime - (os.clock() - started))
        end
        screen.Busy = false
        if ok then
            screen.Fails = 0
            if screen.o.SaveKey ~= false and typeof(writefile) == "function" then
                pcall(function()
                    local folder = string.match(screen.File, "^(.*)/[^/]+$")
                    if folder then
                        EnsureFolder(folder)
                    end
                    writefile(screen.File, Trim(key))
                end)
            end
        else
            screen.Fails = (screen.Fails or 0) + 1
            if screen.Fails >= 3 then
                screen.Fails = 0
                screen.LockedUntil = os.clock() + 5
            end
        end
        onResult(ok, msg, network)
    end)
end

local function KeyClose(screen, result, delay)
    task.delay(delay or 0, function()
        screen.Result = result
        task.delay(0.4, function()
            screen.Gui:Destroy()
        end)
    end)
end

-- link buttons under the form (Discord, Premium)
local function KeyLinks(screen)
    local o, list = screen.o, {}
    if type(o.Discord) == "string" and o.Discord ~= "" then
        table.insert(list, { Text = "Discord", Icon = "message-circle", Color = RGB(88, 101, 242), TextColor = RGB(184, 191, 255), Url = o.Discord, Title = "Discord invite copied", Sub = "Paste it in your browser to join" })
    end
    if type(o.Premium) == "string" and o.Premium ~= "" then
        table.insert(list, { Text = "Premium", Icon = "crown", Color = RGB(255, 194, 61), TextColor = screen.S.Tech and RGB(255, 210, 122) or RGB(255, 217, 138), Url = o.Premium, Title = "Premium link copied", Sub = screen.S.Tech and "Premium keys never expire" or "Premium keys never run out" })
    end
    return list
end

---------------------------------------------------------------------
-- Slime key screen: a reacting mascot over a round card
---------------------------------------------------------------------
function UI.KeySlime(screen)
    local o, S, gui = screen.o, screen.S, screen.Gui
    local T = Theme.T
    local vp = ViewportSize()
    local dim = New("Frame", { Name = "Dim", Size = UDim2.fromScale(1, 1), BackgroundColor3 = RGB(19, 21, 27), BackgroundTransparency = 1, Parent = gui })
    Tween(dim, 0.4, { BackgroundTransparency = 0.35 })
    local fake = { S = S, Holder = dim }
    local bd = UI.Backdrop(fake)
    bd.Size = UDim2.fromScale(1, 1)
    Tween(bd, 0.6, { GroupTransparency = 0 })

    local links = KeyLinks(screen)
    local W0 = 460
    local H0 = 66 + 74 + 14 + 100 + 14 + 48 + (#links > 0 and (14 + 42) or 0) + 14 + 16 + 16 + 31 + 20
    local holder = New("Frame", {
        Name = "Card",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 30),
        Size = UDim2.fromOffset(W0, H0),
        BackgroundTransparency = 1,
        Visible = false,
        Parent = gui,
    })
    local fit = math.min(1, (vp.Y - 140) / H0, (vp.X - 24) / W0)
    local scale = New("UIScale", { Scale = fit, Parent = holder })
    local card = New("Frame", { Name = "Body", Size = UDim2.fromScale(1, 1), BackgroundColor3 = RGB(24, 27, 34), Parent = holder }, { Corner(28) })
    Stroke(WHITE, 0.92, 1, card)

    -- close (returns false)
    local close = New("TextButton", { Name = "Close", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 14), Size = UDim2.fromOffset(30, 30), BackgroundTransparency = 1, Text = "", Parent = card }, { Corner("full") })
    Icon("x", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(15, 15), ImageColor3 = RGB(95, 102, 114), Parent = close })
    UI.Hover(close, close, 1, 0.94)
    close.BackgroundColor3 = WHITE

    local content = New("Frame", { Name = "Content", Position = UDim2.fromOffset(30, 66), Size = UDim2.new(1, -60, 1, -86), BackgroundTransparency = 1, Parent = card })
    local form = New("Frame", { Name = "Form", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = content }, { List(14) })
    local y = 0
    local head = New("Frame", { Size = UDim2.new(1, 0, 0, 56), BackgroundTransparency = 1, LayoutOrder = 1, Parent = form })
    Text({ Size = UDim2.new(1, 0, 0, 34), Text = o.Title or "Slime Hub", TextSize = 30, FontFace = S.Title, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Center, Parent = head })
    Text({ Position = UDim2.fromOffset(0, 37), Size = UDim2.new(1, 0, 0, 18), Text = o.Subtitle or "Paste your key to start farming", TextSize = 14, TextColor3 = T.Label, TextXAlignment = Enum.TextXAlignment.Center, Parent = head })

    local field = New("Frame", { Size = UDim2.new(1, 0, 0, 100), BackgroundTransparency = 1, LayoutOrder = 2, Parent = form })
    Text({ Size = UDim2.new(1, 0, 0, 18), Text = "Your key", TextSize = 14, FontFace = S.Title, TextColor3 = RGB(201, 206, 214), Parent = field })
    local boxBg = New("Frame", { Position = UDim2.fromOffset(0, 26), Size = UDim2.new(1, 0, 0, 52), BackgroundColor3 = RGB(22, 25, 31), Parent = field }, { Corner(26) })
    local boxEdge = Stroke(RGB(43, 49, 60), 0, 2, boxBg)
    Icon("key", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 16, 0.5, 0), Size = UDim2.fromOffset(18, 18), ImageColor3 = RGB(125, 132, 145), Parent = boxBg })
    local box = New("TextBox", {
        Name = "KeyBox",
        Position = UDim2.fromOffset(44, 0),
        Size = UDim2.new(1, -60, 1, 0),
        BackgroundTransparency = 1,
        Text = screen.SavedKey or "",
        PlaceholderText = o.Placeholder or "Paste your key here",
        PlaceholderColor3 = RGB(79, 85, 96),
        TextColor3 = T.Text,
        TextSize = 14,
        FontFace = S.Mono,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        ClipsDescendants = true,
        Parent = boxBg,
    })
    local note = Text({ Position = UDim2.fromOffset(6, 84), Size = UDim2.new(1, -6, 0, 16), Text = "", TextSize = 12.5, TextColor3 = T.Sub, TextTruncate = Enum.TextTruncate.AtEnd, Parent = field })

    local row1 = New("Frame", { Size = UDim2.new(1, 0, 0, 48), BackgroundTransparency = 1, LayoutOrder = 3, Parent = form })
    local getKey = New("TextButton", { Name = "GetKey", Size = UDim2.new(0.5, -5, 1, 0), BackgroundColor3 = WHITE, BackgroundTransparency = 1, AutoButtonColor = false, Text = "", Parent = row1 }, { Corner("full") })
    Stroke(RGB(54, 60, 71), 0, 1, getKey)
    local gk = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Parent = getKey }, { List(8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center) })
    Icon("link", { Size = UDim2.fromOffset(17, 17), ImageColor3 = T.Text, LayoutOrder = 1, Parent = gk })
    Text({ Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, Text = "Get key", TextSize = 16, FontFace = S.Title, TextColor3 = T.Text, LayoutOrder = 2, Parent = gk })
    UI.Hover(getKey, getKey, 1, 0.95)
    UI.Press(getKey)
    local verify = New("TextButton", { Name = "Verify", Position = UDim2.new(0.5, 5, 0, 0), Size = UDim2.new(0.5, -5, 1, 0), BackgroundColor3 = RGB(38, 55, 52), AutoButtonColor = false, Text = "", ClipsDescendants = true, Parent = row1 }, { Corner("full") })
    local vfill = New("Frame", { Name = "Fill", Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BorderSizePixel = 0, ClipsDescendants = true, Parent = verify }, { Corner("full") })
    New("UIGradient", { Rotation = 45, Color = ColorSequence.new(T.A, T.B), Parent = vfill })
    local vwave = New("Frame", { Size = UDim2.new(2, 0, 1, 0), BackgroundColor3 = WHITE, BackgroundTransparency = 0.7, BorderSizePixel = 0, Parent = vfill })
    New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NSK(0, 1), NSK(0.2, 0.3), NSK(1, 1) }), Parent = vwave })
    vwave.Visible = false
    local vtext = Text({ Size = UDim2.fromScale(1, 1), Text = "Verify", TextSize = 16, FontFace = S.Title, TextColor3 = T.Ink, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 2, Parent = verify })
    UI.Press(verify)

    if #links > 0 then
        local row2 = New("Frame", { Size = UDim2.new(1, 0, 0, 42), BackgroundTransparency = 1, LayoutOrder = 4, Parent = form })
        for i, l in ipairs(links) do
            local w = #links == 1 and UDim2.fromScale(1, 1) or UDim2.new(0.5, -5, 1, 0)
            local b = New("TextButton", { Name = l.Text, Position = i == 2 and UDim2.new(0.5, 5, 0, 0) or UDim2.new(), Size = w, BackgroundColor3 = l.Color, BackgroundTransparency = 0.88, AutoButtonColor = false, Text = "", Parent = row2 }, { Corner("full") })
            Stroke(l.Color, 0.62, 1, b)
            local inner = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Parent = b }, { List(8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center) })
            Icon(l.Icon, { Size = UDim2.fromOffset(16, 16), ImageColor3 = l.TextColor, LayoutOrder = 1, Parent = inner })
            Text({ Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, Text = l.Text, TextSize = 15, FontFace = S.Title, TextColor3 = l.TextColor, LayoutOrder = 2, Parent = inner })
            UI.Hover(b, b, 0.88, 0.8)
            UI.Press(b)
            KeyOn(screen, b.MouseButton1Click, function()
                KeyCopy(screen, l.Url, l.Title, l.Sub)
            end)
        end
    end
    Text({ Size = UDim2.new(1, 0, 0, 16), Text = o.Note or "Free keys last 6 to 72 hours. Premium never runs out.", TextSize = 12, TextColor3 = RGB(95, 102, 114), TextXAlignment = Enum.TextXAlignment.Center, LayoutOrder = 5, Parent = form })

    -- success view
    local okView = New("Frame", { Name = "Welcome", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, Parent = content })
    Text({ Position = UDim2.fromOffset(0, 10), Size = UDim2.new(1, 0, 0, 38), Text = "Welcome back!", TextSize = 32, FontFace = S.Title, TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Center, Parent = okView })
    local chip = New("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 60), Size = UDim2.fromOffset(0, 34), AutomaticSize = Enum.AutomaticSize.X, Parent = okView }, { Corner("full"), Pad(0, 16, 0, 16) })
    local chipStroke = Stroke(WHITE, 0.6, 1, chip)
    local chipText = Text({ Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, Text = "", TextSize = 15, FontFace = S.Title, Parent = chip })
    Text({ Position = UDim2.fromOffset(0, 124), Size = UDim2.new(0.6, 0, 0, 20), Text = "Loading " .. (o.Title or "Slime Hub"), TextSize = 15, FontFace = S.Title, TextColor3 = T.Text, Parent = okView })
    Text({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 125), Size = UDim2.new(0.4, 0, 0, 18), Text = o.Game or "", TextSize = 13, TextColor3 = T.Label, TextXAlignment = Enum.TextXAlignment.Right, Parent = okView })
    local loadTrack = New("Frame", { Position = UDim2.fromOffset(0, 152), Size = UDim2.new(1, 0, 0, 22), BackgroundColor3 = RGB(38, 43, 53), ClipsDescendants = true, Parent = okView }, { Corner(11) })
    local loadFill = New("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = WHITE, BorderSizePixel = 0, ClipsDescendants = true, Parent = loadTrack }, { Corner(11) })
    New("UIGradient", { Color = ColorSequence.new(T.A, T.B), Parent = loadFill })
    local lw = New("Frame", { Size = UDim2.new(2, 0, 1, 0), BackgroundColor3 = WHITE, BackgroundTransparency = 0.7, BorderSizePixel = 0, Parent = loadFill })
    New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NSK(0, 1), NSK(0.25, 0.35), NSK(1, 1) }), Parent = lw })
    lw.Visible = false

    -- footer
    local foot = New("Frame", { Name = "Footer", AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 30, 1, -20), Size = UDim2.new(1, -60, 0, 31), BackgroundTransparency = 1, Parent = card })
    New("Frame", { Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = RGB(35, 39, 48), BorderSizePixel = 0, Parent = foot })
    Text({ Position = UDim2.fromOffset(0, 14), Size = UDim2.new(1, 0, 0, 16), Text = (o.Title or "Slime Hub") .. " · by " .. SlimeUI.Author, TextSize = 12, TextColor3 = RGB(95, 102, 114), Parent = foot })

    -- the mascot sits on top of the card, with a speech bubble
    local mbox = New("Frame", { Name = "Mascot", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, -58), Size = UDim2.fromOffset(116, 116), BackgroundTransparency = 1, ZIndex = 5, Parent = holder })
    local mscale = New("UIScale", { Parent = mbox })
    local logoImg = UI.Logo(mbox, { Opts = o }, UDim2.fromOffset(104, 104), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 5 })
    local logoHolder = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 5, Parent = mbox })
    logoImg.Parent = logoHolder
    local body = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, Parent = logoHolder })
    local m = {
        Root = logoHolder,
        Body = body,
        Eyes = {},
        SetMood = function() end,
        SetColors = function(_, c)
            -- a wrong key tints the logo red
            if logoImg:IsA("ImageLabel") then
                Tween(logoImg, 0.25, { ImageColor3 = c and RGB(255, 150, 150) or WHITE })
            end
        end,
    }
    -- extra faces: sad (brows, tear), happy (^ ^ eyes, open smile, blush)
    local function piece(props, r)
        props.BorderSizePixel = 0
        props.ZIndex = 7
        props.Parent = body
        props.AnchorPoint = props.AnchorPoint or Vector2.new(0.5, 0.5)
        return New("Frame", props, { Corner(r or 0.5, r == nil) })
    end
    local sad = New("Frame", { Name = "Sad", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 7, Parent = body })
    local happy = New("Frame", { Name = "Happy", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 7, Parent = body })
    local inkRed = RGB(54, 21, 24)
    for _, d in ipairs({ { 0.38, -20 }, { 0.62, 20 } }) do
        New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(d[1], 0.4), Size = UDim2.fromScale(0.11, 0.035), Rotation = d[2], BackgroundColor3 = inkRed, BorderSizePixel = 0, ZIndex = 7, Parent = sad }, { Corner(0.5, true) })
    end
    local tear = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.67, 0.54), Size = UDim2.fromScale(0.045, 0.067), BackgroundColor3 = RGB(154, 214, 255), BorderSizePixel = 0, ZIndex = 8, Parent = sad }, { Corner(0.5, true) })
    for _, ex in ipairs({ 0.39, 0.61 }) do
        for _, side in ipairs({ -1, 1 }) do
            New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(ex + side * 0.025, 0.445), Size = UDim2.fromScale(0.07, 0.035), Rotation = side * -45, BackgroundColor3 = T.Ink, BorderSizePixel = 0, ZIndex = 8, Parent = happy }, { Corner(0.5, true) })
        end
        New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(ex == 0.39 and 0.31 or 0.69, 0.54), Size = UDim2.fromScale(0.085, 0.05), BackgroundColor3 = RGB(255, 143, 179), BackgroundTransparency = 0.3, BorderSizePixel = 0, ZIndex = 8, Parent = happy }, { Corner(0.5, true) })
    end
    local grin = New("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.55), Size = UDim2.fromScale(0.2, 0.06), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 8, Parent = happy })
    New("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1), Size = UDim2.fromScale(1, 3.3), BackgroundColor3 = T.Ink, BorderSizePixel = 0, ZIndex = 8, Parent = grin }, { Corner(0.5, true) })
    local _ = piece
    local function face(mood)
        local bad, ok = mood == "bad", mood == "ok"
        sad.Visible, happy.Visible = bad, ok
        for _, e in ipairs(m.Eyes) do
            e.Visible = not ok
            e.BackgroundColor3 = bad and inkRed or T.Ink
        end
        m:SetMood((not bad and not ok) and "happy" or nil)
        m:SetColors(bad and { A = RGB(255, 138, 122), B = RGB(255, 107, 107), Ink = inkRed } or nil)
        local shift = mood == "typing" and UDim2.fromOffset(-1, 2) or (mood == "checking" and UDim2.fromOffset(0, -1) or UDim2.new())
        for i, e in ipairs(m.Eyes) do
            Tween(e, 0.25, { Position = UDim2.new(i == 1 and 0.39 or 0.61, shift.X.Offset, 0.44, shift.Y.Offset) })
        end
    end
    local say = New("Frame", { Name = "Say", Position = UDim2.fromOffset(104, 2), Size = UDim2.fromOffset(0, 32), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = WHITE, Visible = false, ZIndex = 9, Parent = mbox }, { Corner(14), Pad(0, 12, 0, 12) })
    local sayGrad = New("UIGradient", { Rotation = 45, Color = ColorSequence.new(T.A, T.B), Parent = say })
    local sayText = Text({ Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, Text = "Hi! Need a key?", TextSize = 14, FontFace = S.Title, TextColor3 = T.Ink, ZIndex = 10, Parent = say })
    local sayScale = New("UIScale", { Parent = say })
    local function speak(text, bad)
        if sayText.Text ~= text or not say.Visible then
            sayText.Text = text
            say.Visible = true
            sayScale.Scale = 0.6
            Tween(sayScale, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
        end
        sayGrad.Enabled = not bad
        say.BackgroundColor3 = bad and RGB(255, 107, 107) or WHITE
        sayText.TextColor3 = bad and inkRed or T.Ink
    end

    -- top toast for copied links
    local toast = New("Frame", { Name = "Toast", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, -70), Size = UDim2.fromOffset(380, 60), BackgroundColor3 = RGB(24, 27, 34), Parent = gui }, { Corner("full") })
    Stroke(WHITE, 0.9, 1, toast)
    local tIcon = New("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 11, 0.5, 0), Size = UDim2.fromOffset(38, 38), BackgroundColor3 = WHITE, Parent = toast }, { Corner("full"), New("UIGradient", { Rotation = 45, Color = ColorSequence.new(T.A, T.B) }) })
    Icon("link", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(17, 17), ImageColor3 = T.Ink, Parent = tIcon })
    local tTitle = Text({ Position = UDim2.fromOffset(61, 11), Size = UDim2.new(1, -78, 0, 20), Text = "", TextSize = 15, FontFace = S.Title, TextColor3 = T.Text, Parent = toast })
    local tSub = Text({ Position = UDim2.fromOffset(61, 31), Size = UDim2.new(1, -78, 0, 16), Text = "", TextSize = 12, TextColor3 = T.Label, TextTruncate = Enum.TextTruncate.AtEnd, Parent = toast })
    local toastToken
    function screen.Toast(title, sub)
        tTitle.Text, tSub.Text = title, sub or ""
        local tok = {}
        toastToken = tok
        Tween(toast, 0.5, { Position = UDim2.new(0.5, 0, 0, 28) }, Enum.EasingStyle.Back)
        task.delay(2.6, function()
            if toastToken == tok then
                Tween(toast, 0.35, { Position = UDim2.new(0.5, 0, 0, -70) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            end
        end)
    end

    -- state
    local phase = "idle"
    local idleLoop
    local function setPhase(p, msg)
        phase = p
        local bad, checking = p == "bad", p == "checking"
        boxEdge.Color = bad and RGB(255, 107, 107) or RGB(43, 49, 60)
        note.Text = bad and msg or "Your key is saved on this device after it checks out."
        note.TextColor3 = bad and RGB(255, 138, 138) or T.Sub
        face(p)
        if idleLoop then
            idleLoop:Cancel()
            idleLoop = nil
        end
        m.Root.Position = UDim2.new()
        if p == "ok" then
            speak("Welcome back!")
        elseif bad then
            speak("Hmm, that one didn't work", true)
            -- shake the card, sad wobble
            local base = card.Position
            task.spawn(function()
                for _, dx in ipairs({ 12, -10, 8, -6, 3, 0 }) do
                    Tween(card, 0.05, { Position = base + UDim2.fromOffset(dx, 0) }, Enum.EasingStyle.Sine)
                    task.wait(0.05)
                end
                card.Position = base
            end)
        elseif checking then
            speak("Checking...")
            idleLoop = Loop(m.Root, 0.28, { Position = UDim2.fromOffset(0, -10) }, Enum.EasingStyle.Quad)
        elseif p == "typing" then
            speak("Ooh, a key!")
            idleLoop = Loop(m.Root, 1.3, { Position = UDim2.fromOffset(0, -3) })
        else
            speak("Hi! Need a key?")
            idleLoop = Loop(m.Root, 1.3, { Position = UDim2.fromOffset(0, -3) })
        end
        -- Verify button: liquid fills up while checking
        if checking then
            vfill.Size = UDim2.fromScale(0, 1)
            Tween(vfill, 1.6, { Size = UDim2.fromScale(0.92, 1) }, Enum.EasingStyle.Quad)
            vtext.Text = "Checking..."
            vtext.TextColor3 = T.Text
        else
            Tween(vfill, 0.3, { Size = UDim2.fromScale(1, 1) })
            vtext.Text = "Verify"
            vtext.TextColor3 = T.Ink
        end
    end

    local function confetti()
        local colors = { T.A, T.B, RGB(255, 194, 61), RGB(255, 111, 177) }
        local spots = { { -80, -60, 10 }, { 70, -70, 12 }, { -110, 10, 8 }, { 110, 0, 9 }, { -50, -100, 7 }, { 40, -105, 8 }, { -130, -40, 6 }, { 130, -40, 7 }, { -20, -120, 6 }, { 95, -95, 7 }, { -95, -85, 6 }, { 20, -70, 5 } }
        for i, c in ipairs(spots) do
            local p = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(c[3], c[3]), BackgroundColor3 = colors[(i - 1) % 4 + 1], BorderSizePixel = 0, ZIndex = 4, Parent = mbox }, { Corner("full") })
            Tween(p, 0.7, { Position = UDim2.new(0.5, c[1], 0.5, c[2]) }, Enum.EasingStyle.Quad)
            task.delay(0.5, function()
                Tween(p, 0.6, { Position = UDim2.new(0.5, c[1], 0.5, c[2] + 60), BackgroundTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            end)
        end
    end

    local function doVerify()
        if phase == "checking" or phase == "ok" then
            return
        end
        local k = Trim(box.Text)
        if k == "" then
            setPhase("bad", "Paste a key first.")
            return
        end
        setPhase("checking")
        KeyVerify(screen, k, function(ok, msg, network)
            if not ok then
                setPhase("bad", msg or "That key is wrong or ran out. Grab a new one.")
                return
            end
            setPhase("ok")
            -- joy jump + confetti, then the welcome view with a loading bar
            mscale.Scale = 1
            Tween(m.Root, 0.25, { Position = UDim2.fromOffset(0, -24) }, Enum.EasingStyle.Quad)
            task.delay(0.25, function()
                Tween(m.Root, 0.5, { Position = UDim2.new() }, Enum.EasingStyle.Bounce)
            end)
            confetti()
            local i = screen.Info() or {}
            local premium = i.Tier == "premium"
            local _, left = UI.KeyLeft(i)
            local timed = i.ExpiresAt ~= nil or i.Remaining ~= nil
            if premium then
                chipText.Text = timed and ("Premium · " .. left) or "Premium · forever"
            else
                chipText.Text = timed and ("Free · " .. left) or "Key accepted"
            end
            chip.BackgroundColor3 = premium and RGB(255, 194, 61) or T.A
            chip.BackgroundTransparency = 0.88
            chipStroke.Color = premium and RGB(255, 194, 61) or T.A
            chipText.TextColor3 = premium and RGB(255, 217, 138) or T.AText
            form.Visible = false
            okView.Visible = true
            UI.Pop(okView)
            Tween(loadFill, 1.6, { Size = UDim2.fromScale(1, 1) }, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
            task.delay(2, function()
                Tween(scale, 0.35, { Scale = fit * 0.9 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
                Tween(dim, 0.35, { BackgroundTransparency = 1 })
                Tween(bd, 0.35, { GroupTransparency = 1 })
                for _, d in ipairs(holder:GetDescendants()) do
                    if d:IsA("GuiObject") then
                        Tween(d, 0.3, { BackgroundTransparency = 1 })
                        if d:IsA("TextLabel") or d:IsA("TextBox") then
                            Tween(d, 0.3, { TextTransparency = 1 })
                        elseif d:IsA("ImageLabel") then
                            Tween(d, 0.3, { ImageTransparency = 1 })
                        end
                    elseif d:IsA("UIStroke") then
                        Tween(d, 0.3, { Transparency = 1 })
                    end
                end
                KeyClose(screen, true, 0.3)
            end)
        end)
    end
    KeyOn(screen, verify.MouseButton1Click, doVerify)
    KeyOn(screen, box.FocusLost, function(enter)
        if enter then
            doVerify()
        end
    end)
    KeyOn(screen, box:GetPropertyChangedSignal("Text"), function()
        if phase == "bad" or phase == "idle" or phase == "typing" then
            local want = #box.Text > 0 and "typing" or "idle"
            if phase ~= want then
                setPhase(want)
            end
        end
    end)
    KeyOn(screen, getKey.MouseButton1Click, function()
        KeyCopy(screen, o.Link, "Key link copied", "Open it in your browser and finish the checkpoints")
    end)
    KeyOn(screen, close.MouseButton1Click, function()
        Tween(scale, 0.25, { Scale = fit * 0.9 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        Tween(dim, 0.25, { BackgroundTransparency = 1 })
        Tween(bd, 0.25, { GroupTransparency = 1 })
        holder.Visible = false
        KeyClose(screen, false, 0.2)
    end)

    -- intro: a drop falls, then the card springs up with the mascot
    local drop = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -420), Size = UDim2.fromOffset(44, 52), BackgroundColor3 = WHITE, ZIndex = 20, Parent = gui }, { Corner(0.5, true), New("UIGradient", { Rotation = 45, Color = ColorSequence.new(T.A, T.B) }) })
    Tween(drop, 0.6, { Position = UDim2.new(0.5, 0, 0.5, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
    task.delay(0.6, function()
        Tween(drop, 0.2, { Size = UDim2.fromOffset(140, 12), BackgroundTransparency = 1 })
        holder.Visible = true
        scale.Scale = fit * 0.3
        Tween(scale, 0.8, { Scale = fit }, Enum.EasingStyle.Back)
        Tween(holder, 0.8, { Position = UDim2.fromScale(0.5, 0.5) }, Enum.EasingStyle.Back)
        mscale.Scale = 0.2
        task.delay(0.25, function()
            Tween(mscale, 0.7, { Scale = 1 }, Enum.EasingStyle.Elastic)
        end)
        task.delay(0.3, function()
            drop:Destroy()
        end)
        UI.Pop(form)
    end)
    setPhase(screen.SavedMsg and "bad" or "idle", screen.SavedMsg and ("Your saved key didn't work: " .. screen.SavedMsg) or nil)
    SlimeUI._KeyScreen = { Gui = gui, KeyBox = box, Verify = doVerify }
end

---------------------------------------------------------------------
-- Tech key screen: loader, tile build, lock island, length cells, check steps
---------------------------------------------------------------------
function UI.KeyTech(screen)
    local o, S, gui = screen.o, screen.S, screen.Gui
    local T = Theme.T
    local vp = ViewportSize()
    local dim = New("Frame", { Name = "Dim", Size = UDim2.fromScale(1, 1), BackgroundColor3 = RGB(17, 19, 23), BackgroundTransparency = 1, Parent = gui })
    Tween(dim, 0.4, { BackgroundTransparency = 0.3 })
    local bd = UI.Backdrop({ S = S, Holder = dim })
    bd.Size = UDim2.fromScale(1, 1)
    Tween(bd, 0.6, { GroupTransparency = 0 })

    local links = KeyLinks(screen)
    local W0, H0 = 440, 540
    local fit = math.min(1, (vp.Y - 120) / H0, (vp.X - 24) / W0)
    local holder = New("Frame", { Name = "Card", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(W0, H0), BackgroundTransparency = 1, Parent = gui })
    local scale = New("UIScale", { Scale = fit, Parent = holder })
    local card = New("CanvasGroup", { Name = "Body", Size = UDim2.fromScale(1, 1), BackgroundColor3 = RGB(19, 21, 27), GroupTransparency = 1, Parent = holder }, { Corner(18) })
    local edge = Stroke(WHITE, 0, 1, card)
    New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NSK(0, 0.84), NSK(0.34, 0.95), NSK(1, 0.93) }), Parent = edge })
    local close = New("TextButton", { Name = "Close", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 18), Size = UDim2.fromOffset(28, 28), BackgroundColor3 = WHITE, BackgroundTransparency = 1, Text = "", Parent = card }, { Corner(7) })
    Icon("x", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(14, 14), ImageColor3 = RGB(79, 85, 96), Parent = close })
    UI.Hover(close, close, 1, 0.94)

    local pad = New("Frame", { Name = "Content", Position = UDim2.fromOffset(26, 24), Size = UDim2.new(1, -52, 1, -42), BackgroundTransparency = 1, Parent = card })
    -- header
    local logoSlot = New("Frame", { Size = UDim2.fromOffset(40, 40), BackgroundTransparency = 1, Parent = pad })
    Text({ Position = UDim2.fromOffset(54, 2), Size = UDim2.new(1, -90, 0, 14), Text = string.upper((o.Title or "Slime Hub") .. " / " .. (o.Game or "Key system")), TextSize = 11, FontFace = S.Mono, TextColor3 = RGB(79, 85, 96), Parent = pad })
    local title = Text({ Position = UDim2.fromOffset(54, 16), Size = UDim2.new(1, -90, 0, 28), Text = "Key required", TextSize = 24, FontFace = F(W_SEMI), TextColor3 = T.Text, Parent = pad })

    -- form
    local form = New("Frame", { Name = "Form", Position = UDim2.fromOffset(0, 58), Size = UDim2.new(1, 0, 1, -100), BackgroundTransparency = 1, Parent = pad })
    Text({ Size = UDim2.new(0.6, 0, 0, 14), Text = "ACCESS KEY", TextSize = 11, FontFace = S.Mono, TextColor3 = T.Sub, Parent = form })
    local lenL = Text({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(80, 14), Text = "0 / 19", TextSize = 11, FontFace = S.Mono, TextColor3 = RGB(79, 85, 96), TextXAlignment = Enum.TextXAlignment.Right, Parent = form })
    local boxBg = New("Frame", { Position = UDim2.fromOffset(0, 23), Size = UDim2.new(1, 0, 0, 46), BackgroundColor3 = RGB(22, 25, 32), Parent = form }, { Corner(9) })
    local boxEdge = Stroke(WHITE, 0.92, 1, boxBg)
    Text({ Position = UDim2.fromOffset(14, 0), Size = UDim2.fromOffset(12, 46), Text = ">", TextSize = 14, FontFace = S.Mono, TextColor3 = T.A, Parent = boxBg })
    local box = New("TextBox", {
        Name = "KeyBox",
        Position = UDim2.fromOffset(32, 0),
        Size = UDim2.new(1, -46, 1, 0),
        BackgroundTransparency = 1,
        Text = screen.SavedKey or "",
        PlaceholderText = o.Placeholder or "SLIME-XXXX-XXXX-XXX",
        PlaceholderColor3 = RGB(61, 66, 75),
        TextColor3 = T.Text,
        TextSize = 15,
        FontFace = S.Mono,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        ClipsDescendants = true,
        Parent = boxBg,
    })
    local cellsRow = New("Frame", { Position = UDim2.fromOffset(0, 78), Size = UDim2.new(1, 0, 0, 4), BackgroundTransparency = 1, Parent = form })
    local cells = {}
    for i = 1, 19 do
        cells[i] = New("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new((i - 1) / 19, 0, 1, 0), Size = UDim2.new(1 / 19, -3, 1, 0), BackgroundColor3 = RGB(34, 37, 45), BorderSizePixel = 0, Parent = cellsRow }, { Corner(1) })
    end
    local note = Text({ Position = UDim2.fromOffset(0, 90), Size = UDim2.new(1, 0, 0, 15), Text = "Saved on this device after verifying", TextSize = 11.5, FontFace = S.Mono, TextColor3 = RGB(79, 85, 96), TextTruncate = Enum.TextTruncate.AtEnd, Parent = form })

    local getKey = New("TextButton", { Name = "GetKey", Position = UDim2.fromOffset(0, 119), Size = UDim2.new(0.5, -5, 0, 44), BackgroundColor3 = WHITE, BackgroundTransparency = 1, AutoButtonColor = false, Text = "", Parent = form }, { Corner(10) })
    Stroke(WHITE, 0.9, 1, getKey)
    local gk = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Parent = getKey }, { List(8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center) })
    Icon("link", { Size = UDim2.fromOffset(15, 15), ImageColor3 = T.Text, LayoutOrder = 1, Parent = gk })
    Text({ Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, Text = "Get key", TextSize = 13.5, FontFace = F(W_MED), TextColor3 = T.Text, LayoutOrder = 2, Parent = gk })
    UI.Hover(getKey, getKey, 1, 0.955)
    local verify = New("TextButton", { Name = "Verify", Position = UDim2.new(0.5, 5, 0, 119), Size = UDim2.new(0.5, -5, 0, 44), BackgroundColor3 = WHITE, AutoButtonColor = false, Text = "", Parent = form }, { Corner(10) })
    local vgrad = New("UIGradient", { Rotation = 45, Color = ColorSequence.new(T.A, T.B), Parent = verify })
    local vedge = Stroke(T.A, 1, 1, verify)
    local vin = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Parent = verify }, { List(8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center) })
    local spinner = Icon("loader", { Size = UDim2.fromOffset(14, 14), ImageColor3 = T.AText, Visible = false, LayoutOrder = 1, Parent = vin })
    local vtext = Text({ Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, Text = "VERIFY", TextSize = 12, FontFace = Font.new(FONT_MONO, W_SEMI), TextColor3 = T.Ink, LayoutOrder = 2, Parent = vin })
    UI.Press(verify)

    -- check steps (shown while checking or after a failed step) and the link row
    local steps = New("Frame", { Name = "Steps", Position = UDim2.fromOffset(0, 177), Size = UDim2.new(1, 0, 0, 120), BackgroundTransparency = 1, Visible = false, Parent = form }, { List(6) })
    local stepRows = {}
    for i, label in ipairs({ "Contact key server", "Match this device", "Check expiry" }) do
        local r = New("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = RGB(24, 27, 34), LayoutOrder = i, Parent = steps }, { Corner(8) })
        local rs = Stroke(WHITE, 0.95, 1, r)
        local badge = New("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0), Size = UDim2.fromOffset(36, 18), BackgroundColor3 = WHITE, BackgroundTransparency = 0.96, Parent = r }, { Corner(4) })
        local bt = Text({ Size = UDim2.fromScale(1, 1), Text = "--", TextSize = 11, FontFace = S.Mono, TextColor3 = RGB(79, 85, 96), TextXAlignment = Enum.TextXAlignment.Center, Parent = badge })
        Text({ Position = UDim2.fromOffset(56, 0), Size = UDim2.new(1, -66, 1, 0), Text = label, TextSize = 11.5, FontFace = S.Mono, TextColor3 = RGB(199, 204, 212), Parent = r })
        stepRows[i] = { Row = r, Stroke = rs, Badge = badge, Text = bt }
    end
    local linkRow = New("Frame", { Name = "Links", Position = UDim2.fromOffset(0, 177), Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, Visible = #links > 0, Parent = form })
    for i, l in ipairs(links) do
        local b = New("TextButton", { Name = l.Text, Position = i == 2 and UDim2.new(0.5, 5, 0, 0) or UDim2.new(), Size = #links == 1 and UDim2.fromScale(1, 1) or UDim2.new(0.5, -5, 1, 0), BackgroundColor3 = l.Color, BackgroundTransparency = 1, AutoButtonColor = false, Text = "", Parent = linkRow }, { Corner(9) })
        Stroke(l.Color, 0.6, 1, b)
        local inner = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, Parent = b }, { List(8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center) })
        Icon(l.Icon, { Size = UDim2.fromOffset(15, 15), ImageColor3 = l.TextColor, LayoutOrder = 1, Parent = inner })
        Text({ Size = UDim2.fromScale(0, 1), AutomaticSize = Enum.AutomaticSize.X, Text = l.Text, TextSize = 13, FontFace = F(W_MED), TextColor3 = l.TextColor, LayoutOrder = 2, Parent = inner })
        UI.Hover(b, b, 1, 0.9)
        KeyOn(screen, b.MouseButton1Click, function()
            KeyCopy(screen, l.Url, l.Title, l.Sub)
        end)
    end

    -- granted view
    local okView = New("Frame", { Name = "Granted", Position = UDim2.fromOffset(0, 58), Size = UDim2.new(1, 0, 1, -100), BackgroundTransparency = 1, Visible = false, Parent = pad })
    local okBox = New("Frame", { Position = UDim2.fromOffset(0, 40), Size = UDim2.fromOffset(44, 44), BackgroundColor3 = WHITE, Parent = okView }, { Corner(12), New("UIGradient", { Rotation = 45, Color = ColorSequence.new(T.A, T.B) }) })
    Icon("check", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(22, 22), ImageColor3 = T.Ink, Parent = okBox })
    local grant = Text({ Position = UDim2.fromOffset(58, 40), Size = UDim2.new(1, -58, 0, 44), Text = "ACCESS GRANTED", TextSize = 24, FontFace = Font.new(FONT_MONO, W_SEMI), TextColor3 = T.AText, Parent = okView })
    local chipVals = {}
    for i, name in ipairs({ "TIER", "EXPIRES", "DEVICE" }) do
        local c = New("Frame", { Position = UDim2.new((i - 1) / 3, (i - 1) * 3, 0, 104), Size = UDim2.new(1 / 3, -6, 0, 54), BackgroundColor3 = RGB(24, 27, 34), Parent = okView }, { Corner(10) })
        Stroke(WHITE, 0.94, 1, c)
        Text({ Position = UDim2.fromOffset(12, 10), Size = UDim2.new(1, -24, 0, 14), Text = name, TextSize = 11, FontFace = S.Mono, TextColor3 = T.Sub, Parent = c })
        chipVals[i] = Text({ Position = UDim2.fromOffset(12, 29), Size = UDim2.new(1, -24, 0, 16), Text = "", TextSize = 14, FontFace = S.Mono, TextColor3 = T.Text, Parent = c })
    end
    Text({ Position = UDim2.fromOffset(0, 176), Size = UDim2.new(0.7, 0, 0, 14), Text = string.upper("Loading " .. (o.Title or "Slime Hub")), TextSize = 11, FontFace = S.Mono, TextColor3 = T.Sub, Parent = okView })
    local loadPct = Text({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 176), Size = UDim2.fromOffset(60, 14), Text = "0%", TextSize = 11, FontFace = S.Mono, TextColor3 = T.Sub, TextXAlignment = Enum.TextXAlignment.Right, Parent = okView })
    local loadRow = New("Frame", { Position = UDim2.fromOffset(0, 198), Size = UDim2.new(1, 0, 0, 8), BackgroundTransparency = 1, Parent = okView })
    local loadSegs = {}
    for i = 1, 24 do
        loadSegs[i] = New("Frame", { Position = UDim2.new((i - 1) / 24, 0, 0, 0), Size = UDim2.new(1 / 24, -3, 1, 0), BackgroundColor3 = RGB(38, 42, 50), BorderSizePixel = 0, Parent = loadRow }, { Corner(2) })
    end

    -- footer
    local foot = New("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 27), BackgroundTransparency = 1, Parent = pad })
    New("Frame", { Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 0.95, BorderSizePixel = 0, Parent = foot })
    Text({ Position = UDim2.fromOffset(0, 12), Size = UDim2.new(1, 0, 0, 14), Text = "BY " .. string.upper(SlimeUI.Author), TextSize = 11, FontFace = S.Mono, TextColor3 = RGB(79, 85, 96), Parent = foot })

    -- lock island at the top: LOCKED / VERIFYING / DENIED / UNLOCKED, and toasts
    local isl = New("Frame", { Name = "Lock", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 28), Size = UDim2.fromOffset(16, 42), BackgroundColor3 = RGB(19, 21, 27), ClipsDescendants = true, Visible = false, Parent = gui }, { Corner("full") })
    local islEdge = Stroke(WHITE, 0.88, 1, isl)
    local lockView = New("CanvasGroup", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = isl })
    local lockBox = New("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0), Size = UDim2.fromOffset(24, 24), BackgroundColor3 = RGB(34, 37, 45), Parent = lockView }, { Corner(7) })
    local lockGrad = New("UIGradient", { Rotation = 45, Color = ColorSequence.new(T.A, T.B), Enabled = false, Parent = lockBox })
    local lockIcon = Icon("lock", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(14, 14), ImageColor3 = RGB(161, 167, 179), Parent = lockBox })
    Text({ Position = UDim2.fromOffset(46, 0), Size = UDim2.fromOffset(120, 42), Text = o.Title or "Slime Hub", TextSize = 14, FontFace = F(W_SEMI), TextColor3 = T.Text, Parent = lockView })
    local lockLabel = Text({ Position = UDim2.fromOffset(46 + TextWidth(o.Title or "Slime Hub", 14, "semi") + 10, 0), Size = UDim2.fromOffset(120, 42), Text = "LOCKED", TextSize = 11, FontFace = S.Mono, TextColor3 = RGB(161, 167, 179), Parent = lockView })
    local toastView = New("CanvasGroup", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, GroupTransparency = 1, Parent = isl })
    local tIcon = New("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0), Size = UDim2.fromOffset(34, 34), BackgroundColor3 = WHITE, Parent = toastView }, { Corner(10), New("UIGradient", { Rotation = 45, Color = ColorSequence.new(T.A, T.B) }) })
    Icon("link", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(16, 16), ImageColor3 = T.Ink, Parent = tIcon })
    local tTitle = Text({ Position = UDim2.fromOffset(60, 12), Size = UDim2.new(1, -140, 0, 18), Text = "", TextSize = 14, FontFace = F(W_SEMI), TextColor3 = T.Text, Parent = toastView })
    local tSub = Text({ Position = UDim2.fromOffset(60, 32), Size = UDim2.new(1, -140, 0, 14), Text = "", TextSize = 11, FontFace = S.Mono, TextColor3 = RGB(161, 167, 179), TextTruncate = Enum.TextTruncate.AtEnd, Parent = toastView })
    local dTrack = New("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16, 0.5, 0), Size = UDim2.fromOffset(52, 3), BackgroundColor3 = RGB(38, 42, 50), ClipsDescendants = true, Parent = toastView }, { Corner(2) })
    local drain = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BorderSizePixel = 0, Parent = dTrack }, { New("UIGradient", { Color = ColorSequence.new(T.A, T.B) }) })
    local lockState = "LOCKED"
    local function lockW()
        return lockState == "UNLOCKED" and 290 or 260
    end
    local function paintLock()
        local ok, bad = lockState == "UNLOCKED", lockState == "DENIED"
        lockLabel.Text = lockState
        islEdge.Color = ok and T.A or (bad and RGB(255, 107, 107) or WHITE)
        islEdge.Transparency = (ok or bad) and 0.6 or 0.88
        lockGrad.Enabled = ok
        lockBox.BackgroundColor3 = ok and WHITE or (bad and RGB(255, 107, 107) or RGB(34, 37, 45))
        lockBox.BackgroundTransparency = bad and 0.85 or 0
        lockIcon.Image = GetIcon(ok and "unlock" or "lock") or lockIcon.Image
        lockIcon.ImageColor3 = ok and T.Ink or (bad and RGB(255, 138, 138) or RGB(161, 167, 179))
        lockLabel.TextColor3 = ok and T.AText or (bad and RGB(255, 138, 138) or RGB(161, 167, 179))
    end
    local function setLock(s)
        lockState = s
        paintLock()
        if isl.Visible and toastView.GroupTransparency > 0.5 then
            Tween(isl, 0.55, { Size = UDim2.fromOffset(lockW(), 42) }, Enum.EasingStyle.Back)
        end
    end
    local toastToken
    function screen.Toast(t1, t2)
        tTitle.Text, tSub.Text = t1, t2 or ""
        local tok = {}
        toastToken = tok
        Tween(lockView, 0.15, { GroupTransparency = 1 })
        Tween(toastView, 0.3, { GroupTransparency = 0 })
        Tween(isl, 0.55, { Size = UDim2.fromOffset(400, 62) }, Enum.EasingStyle.Back)
        drain.Size = UDim2.fromScale(1, 1)
        Tween(drain, 2.6, { Size = UDim2.fromScale(0, 1) }, Enum.EasingStyle.Linear)
        task.delay(2.6, function()
            if toastToken == tok then
                Tween(toastView, 0.15, { GroupTransparency = 1 })
                Tween(lockView, 0.3, { GroupTransparency = 0 })
                Tween(isl, 0.55, { Size = UDim2.fromOffset(lockW(), 42) }, Enum.EasingStyle.Back)
            end
        end)
    end

    local phase = "idle"
    local function paintCells()
        local n = math.min(19, #box.Text)
        lenL.Text = n .. " / 19"
        lenL.TextColor3 = n >= 15 and T.AText or RGB(79, 85, 96)
        for i, c in ipairs(cells) do
            local on = i <= n
            local col = on and (phase == "bad" and RGB(255, 107, 107) or T.A) or RGB(34, 37, 45)
            if on and c:GetAttribute("On") ~= true then
                c.Size = UDim2.new(1 / 19, -3, 0.2, 0)
                Tween(c, 0.4, { Size = UDim2.new(1 / 19, -3, 1, 0) }, Enum.EasingStyle.Back)
            end
            c:SetAttribute("On", on)
            Tween(c, 0.2, { BackgroundColor3 = col })
        end
    end
    local function step(i, state)
        local r = stepRows[i]
        local look = {
            ok = { "OK", T.A, 0.88, T.AText, T.A, 0.6 },
            err = { "ERR", RGB(255, 107, 107), 0.86, RGB(255, 138, 138), RGB(255, 107, 107), 0.6 },
            run = { "···", RGB(34, 211, 238), 0.88, RGB(127, 231, 247), RGB(34, 211, 238), 0.65 },
            idle = { "--", WHITE, 0.96, RGB(79, 85, 96), WHITE, 0.95 },
        }
        local l = look[state]
        r.Text.Text = l[1]
        r.Badge.BackgroundColor3 = l[2]
        r.Badge.BackgroundTransparency = l[3]
        r.Text.TextColor3 = l[4]
        r.Stroke.Color = l[5]
        r.Stroke.Transparency = l[6]
    end
    local function setPhase(p, msg)
        phase = p
        local bad, checking = p == "bad", p == "checking"
        boxEdge.Color = bad and RGB(255, 107, 107) or WHITE
        boxEdge.Transparency = bad and 0.3 or 0.92
        note.Text = bad and msg or "Saved on this device after verifying"
        note.TextColor3 = bad and RGB(255, 138, 138) or RGB(79, 85, 96)
        vgrad.Enabled = not checking
        verify.BackgroundColor3 = checking and T.A or WHITE
        verify.BackgroundTransparency = checking and 0.9 or 0
        vedge.Transparency = checking and 0.65 or 1
        vtext.Text = checking and "VERIFYING" or "VERIFY"
        vtext.TextColor3 = checking and T.AText or T.Ink
        spinner.Visible = checking
        setLock(p == "ok" and "UNLOCKED" or (bad and "DENIED" or (checking and "VERIFYING" or "LOCKED")))
        paintCells()
        if bad then
            local base = holder.Position
            task.spawn(function()
                for _, dx in ipairs({ 10, -8, 6, -4, 2, 0 }) do
                    Tween(holder, 0.05, { Position = base + UDim2.fromOffset(dx, 0) }, Enum.EasingStyle.Sine)
                    task.wait(0.05)
                end
                holder.Position = base
            end)
        end
    end
    local spin = Scroll(spinner, 0.8, { Rotation = 360 })
    local _ = spin

    local function doVerify()
        if phase == "checking" or phase == "ok" then
            return
        end
        local k = Trim(box.Text)
        if k == "" then
            steps.Visible, linkRow.Visible = false, #links > 0
            setPhase("bad", "Paste a key first")
            return
        end
        setPhase("checking")
        steps.Visible, linkRow.Visible = true, false
        for i = 1, 3 do
            step(i, i == 1 and "run" or "idle")
        end
        local shown = 1
        local token = {}
        screen.StepToken = token
        task.spawn(function()
            while phase == "checking" and screen.StepToken == token and shown < 3 do
                task.wait(0.42)
                if phase ~= "checking" or screen.StepToken ~= token then
                    break
                end
                step(shown, "ok")
                shown += 1
                step(shown, "run")
            end
        end)
        KeyVerify(screen, k, function(ok, msg, network)
            screen.StepToken = nil
            if not ok then
                local at = network and 1 or 3
                for i = 1, 3 do
                    step(i, i < at and "ok" or (i == at and "err" or "idle"))
                end
                setPhase("bad", msg or "This key is not valid or has expired")
                return
            end
            for i = 1, 3 do
                step(i, "ok")
            end
            task.wait(0.25)
            setPhase("ok")
            local i = screen.Info() or {}
            local premium = i.Tier == "premium"
            local _, left = UI.KeyLeft(i)
            chipVals[1].Text = premium and "Premium" or "Free"
            chipVals[1].TextColor3 = premium and RGB(255, 210, 122) or T.AText
            chipVals[2].Text = (i.ExpiresAt or i.Remaining) and string.gsub(left, " left", "") or "Never"
            chipVals[3].Text = "Bound"
            form.Visible = false
            okView.Visible = true
            UI.Scramble(title, "Unlocked", 0.4)
            UI.Scramble(grant, "ACCESS GRANTED", 0.45)
            okBox.Size = UDim2.fromOffset(10, 10)
            Tween(okBox, 0.45, { Size = UDim2.fromOffset(44, 44) }, Enum.EasingStyle.Back)
            task.spawn(function()
                for p = 0, 100, 4 do
                    loadPct.Text = p .. "%"
                    local lit = math.floor(p / 100 * 24 + 0.5)
                    for s = 1, 24 do
                        loadSegs[s].BackgroundColor3 = s <= lit and T.A or RGB(38, 42, 50)
                    end
                    task.wait(0.06)
                end
                task.wait(0.3)
                -- close: the card collapses into a line and fades
                Tween(holder, 0.25, { Size = UDim2.fromOffset(W0, 3) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
                Tween(card, 0.3, { GroupTransparency = 1 })
                Tween(dim, 0.35, { BackgroundTransparency = 1 })
                Tween(bd, 0.35, { GroupTransparency = 1 })
                Tween(isl, 0.3, { Size = UDim2.fromOffset(16, 42) })
                task.delay(0.3, function()
                    isl.Visible = false
                end)
                KeyClose(screen, true, 0.35)
            end)
        end)
    end
    KeyOn(screen, verify.MouseButton1Click, doVerify)
    KeyOn(screen, box.FocusLost, function(enter)
        if enter then
            doVerify()
        end
    end)
    KeyOn(screen, box:GetPropertyChangedSignal("Text"), function()
        local up = string.upper(box.Text)
        if up ~= box.Text then
            box.Text = up
            return
        end
        if phase == "bad" then
            phase = "idle"
            steps.Visible, linkRow.Visible = false, #links > 0
            setPhase("idle")
        else
            paintCells()
        end
    end)
    KeyOn(screen, getKey.MouseButton1Click, function()
        KeyCopy(screen, o.Link, "Key link copied", "Open it in your browser, finish the checkpoints")
    end)
    KeyOn(screen, close.MouseButton1Click, function()
        Tween(card, 0.2, { GroupTransparency = 1 })
        Tween(dim, 0.25, { BackgroundTransparency = 1 })
        Tween(bd, 0.25, { GroupTransparency = 1 })
        isl.Visible = false
        KeyClose(screen, false, 0.2)
    end)

    -- intro: loader, logo flies into the header, tiles build the card, the lock island extends
    local loader = New("CanvasGroup", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0.5, 28), Size = UDim2.fromOffset(300, 70), BackgroundTransparency = 1, GroupTransparency = 1, ZIndex = 20, Parent = gui })
    Text({ Size = UDim2.new(1, 0, 0, 24), Text = o.Title or "Slime Hub", TextSize = 20, FontFace = F(W_SEMI), TextColor3 = T.Text, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 21, Parent = loader })
    local ltrack = New("Frame", { Position = UDim2.fromOffset(0, 36), Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = RGB(34, 37, 45), BorderSizePixel = 0, ZIndex = 21, Parent = loader })
    local lbar = New("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 22, Parent = ltrack }, { New("UIGradient", { Color = ColorSequence.new(T.A, T.B) }) })
    local lmsg = Text({ Position = UDim2.fromOffset(0, 46), Size = UDim2.new(1, -50, 0, 14), Text = "STARTING", TextSize = 11, FontFace = S.Mono, TextColor3 = T.Sub, ZIndex = 21, Parent = loader })
    local lpct = Text({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 46), Size = UDim2.fromOffset(50, 14), Text = "0%", TextSize = 11, FontFace = S.Mono, TextColor3 = T.Sub, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 21, Parent = loader })
    Tween(loader, 0.45, { GroupTransparency = 0, Position = UDim2.new(0.5, 0, 0.5, 20) })
    local logo = { Root = UI.Logo(gui, { Opts = o }, UDim2.fromOffset(72, 72), { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -30), ZIndex = 22 }) }
    task.spawn(function()
        local p = 0
        local msgs = { "STARTING", "READING SAVED KEY", "CONNECTING", "READY" }
        while p < 100 do
            p = math.min(100, p + 2 + math.random(0, 2))
            lbar.Size = UDim2.fromScale(p / 100, 1)
            lpct.Text = p .. "%"
            lmsg.Text = msgs[math.min(4, math.floor(p / 26) + 1)]
            if p >= 100 then
                lpct.TextColor3 = T.AText
            end
            task.wait(0.022)
        end
    end)
    task.delay(1.15, function()
        Tween(loader, 0.3, { GroupTransparency = 1, Position = UDim2.new(0.5, 0, 0.5, 14) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        local s = fit
        local cx, cy = gui.AbsoluteSize.X / 2, gui.AbsoluteSize.Y / 2
        local lx, ly = cx - W0 * s / 2 + (26 + 20) * s, cy - H0 * s / 2 + (24 + 20) * s
        Tween(logo.Root, 0.75, { Position = UDim2.fromOffset(lx, ly), Size = UDim2.fromOffset(40 * s, 40 * s) }, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
        local grid = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(W0 * s, H0 * s), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 15, Parent = gui }, { Corner(18 * s) })
        for r = 0, 8 do
            for c = 0, 7 do
                local tile = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale((c + 0.5) / 8, (r + 0.5) / 9), Size = UDim2.new(1 / 8, -1, 1 / 9, -1), BackgroundColor3 = T.A, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 15, Parent = grid })
                local sc = New("UIScale", { Scale = 0.5, Parent = tile })
                task.delay((c + r) * 0.034, function()
                    Tween(sc, 0.5, { Scale = 1 }, Enum.EasingStyle.Quint)
                    Tween(tile, 0.22, { BackgroundTransparency = 0.45 })
                    task.delay(0.25, function()
                        Tween(tile, 0.3, { BackgroundColor3 = RGB(22, 25, 32), BackgroundTransparency = 0 })
                    end)
                end)
            end
        end
        task.delay(0.85, function()
            card.GroupTransparency = 0
            logo.Root.Parent = logoSlot
            logo.Root.AnchorPoint = Vector2.new(0, 0)
            logo.Root.Position = UDim2.new()
            logo.Root.Size = UDim2.fromOffset(40, 40)
            UI.Scramble(title, "Key required", 0.42)
            for _, tile in ipairs(grid:GetChildren()) do
                if tile:IsA("Frame") then
                    Tween(tile, 0.45, { BackgroundTransparency = 1 })
                end
            end
            task.delay(0.5, function()
                grid:Destroy()
                loader:Destroy()
            end)
        end)
        task.delay(1.45, function()
            -- the lock island extends from a thin line
            isl.Visible = true
            isl.Size = UDim2.fromOffset(16, 17)
            Tween(isl, 0.55, { Size = UDim2.fromOffset(lockW(), 42) }, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
        end)
    end)
    setPhase(screen.SavedMsg and "bad" or "idle", screen.SavedMsg and ("Saved key failed: " .. screen.SavedMsg) or nil)
    SlimeUI._KeyScreen = { Gui = gui, KeyBox = box, Verify = doVerify }
end

-- >>> Init.lua
---------------------------------------------------------------------
-- Library entry
---------------------------------------------------------------------
SlimeUI.Theme = Theme
SlimeUI._UI = UI
env.SlimeUI2 = SlimeUI
return SlimeUI
