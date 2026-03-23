local self = require("openmw.self")
local nearby = require("openmw.nearby")
local types = require("openmw.types")

require("scripts.Autoloot.utils.common")

local dist = 300
local cooldown = 1
local objTypes = {
    actor = "actor",
    container = "container",
    item = "item"
}
local maxEncumbrance = .9

local deltaTime = 0
local pendingObjects = {}
local toScan = { nearby.actors, nearby.containers, nearby.items }
local function onUpdate(dt)
    deltaTime = deltaTime + dt
    if #pendingObjects == 0 then
        if deltaTime < cooldown then
            return
        end

        deltaTime = 0

        if GetEncumbranceRatio(self) > maxEncumbrance then
            return
        end

        for _, objects in ipairs(toScan) do
            for _, obj in ipairs(objects) do
                pendingObjects[#pendingObjects + 1] = obj
            end
        end
    end

    for _ = 1, 10 do
        if not next(pendingObjects) then
            break
        end

        local currObj = table.remove(pendingObjects)
        local objType

        if types.Actor.objectIsInstance(currObj) and not SkipActor(self, currObj, dist) then
            objType = objTypes.actor
        elseif types.Container.objectIsInstance(currObj) and not SkipContainer(self, currObj, dist) then
            objType = objTypes.container
        elseif types.Item.objectIsInstance(currObj) and not SkipItem(self, currObj, dist) then
            objType = objTypes.item
        else
            goto continue
        end

        print(currObj)

        ::continue::
    end
end

return {
    engineHandlers = {
        onUpdate = onUpdate
    }
}
