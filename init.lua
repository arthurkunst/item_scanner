local S = minetest.get_translator("item_scanner")

minetest.register_tool("item_scanner:scanner", {
    description = S("Item Scanner"),
    inventory_image = "item_scanner.png",
})

local hud_ids = {}

minetest.register_globalstep(function(dtime)
    for _, player in ipairs(minetest.get_connected_players()) do
        local name = player:get_player_name()
        local wielded = player:get_wielded_item():get_name()

        if wielded == "item_scanner:scanner" then
            local eye_pos = vector.add(player:get_pos(), {x=0, y=player:get_properties().eye_height, z=0})
            local dir = player:get_look_dir()
            local ray = minetest.raycast(eye_pos, vector.add(eye_pos, vector.multiply(dir, 10)), false, false)
            local pointed = ray:next()
            local text = S("No block in sight.")
            local node_name = S("unknown")

            if pointed and pointed.type == "node" then
                local node = minetest.get_node(pointed.under)
                node_name = node.name
            end
            
            local facing = ""
            if dir.x > 0 then
                facing = facing .. "+X"
            elseif dir.x < 0 then
                facing = facing .. "-X"
            end
            if dir.z > 0 then
                facing = facing .. "+Z"
            elseif dir.z < 0 then
                facing = facing .. "-Z"
            end

            text = S("Block: @1 | Facing: @2", node_name, facing)

            if not hud_ids[name] then
                hud_ids[name] = player:hud_add({
                    hud_elem_type = "text",
                    position = {x = 0.5, y = 0.49},
                    offset = {x = 0, y = 0},
                    text = text,
                    alignment = {x = 0, y = 0},
                    scale = {x = 100, y = 100},
                    number = 0xFFFFFF
                })
            else
                player:hud_change(hud_ids[name], "text", text)
            end
        else
            if hud_ids[name] then
                player:hud_remove(hud_ids[name])
                hud_ids[name] = nil
            end
        end
    end
end)