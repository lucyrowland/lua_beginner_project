this_mf = {}

colour_lib = require("lib/colour")

ColourList = {}
function this_mf.add_colours(hex_code, name)

    r,g,b = colour_lib.unpack_rgb(hex_code)
    ColourList[name] = {r=r, g=g, b=b}
end
function this_mf.rgb_colour(name)
    colour = ColourList[name]
    return {colour.r, colour.g, colour.b}
end
function this_mf.get_colour(colour_name)
    if ColourList[colour_name] then
        return ColourList[colour_name]
    else
        return {1, 1, 1}
    end
end
function this_mf.get_colourAlpha(colour_name, alpha)
    if ColourList[colour_name] then
        colour = ColourList[colour_name]
        return {colour.r, colour.g, colour.b, alpha}
    else
        return {1,1,1,alpha}
    end
end


this_mf.add_colours(0xd161a3, "pink")
this_mf.add_colours(0xfffbf5, "cream")
this_mf.add_colours(0xffff00, "yellow")
this_mf.add_colours(0xfe9955, "orange")
this_mf.add_colours(0xffffff, "white")
this_mf.add_colours(0xfff4e6, "cream_die")
this_mf.add_colours(0x2d1b4e, "purple_border")
this_mf.add_colours(0x8b4789, "purple_text")

return this_mf