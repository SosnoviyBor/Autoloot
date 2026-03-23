
local core = require("openmw.core")

local encStrMult = core.getGMST("fEncumbranceStrMult")

local function isOwned(player, o)
    if not o.owner then
        return false
    end

    if o.owner.factionId then
        local rank = player.type.getFactionRank(player, o.owner.factionId)
        return o.owner.factionRank and o.owner.factionRank > rank
    end

    return o.owner.recordId
end

local function hasScript(o)
    return o.type.records[o.recordId].mwscript
end

local function isTooFar(player, o, maxDist)
    return (player.position - o.position):length() > maxDist
end

local function isLocked(o)
    return o.type.isLocked(o)
        or o.type.getTrapSpell(o)
end

function SkipContainer(player, o, maxDist)
    return isTooFar(player, o, maxDist)
        or isOwned(player, o)
        or isLocked(o)
        or hasScript(o)
        or not o:isValid()
end

function SkipItem(player, o, maxDist)
    return isTooFar(player, o, maxDist)
        or isOwned(player, o)
        or not o.type.isCarriable(o)
        or hasScript(o)
        or not o:isValid()
end

function SkipActor(player, o, maxDist)
    return isTooFar(player, o, maxDist)
        or not o.type.isDead(o)
        or hasScript(o)
        or not o:isValid()
end

function GetEncumbranceRatio(actor)
    local enc  = actor.type.getEncumbrance(actor)
    local strength = actor.type.stats.attributes.strength(actor)
    local carryweight = strength.modified * encStrMult
    return enc / carryweight
end
