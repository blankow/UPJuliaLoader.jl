"""
    get_jukebox_prefix(jukebox_prefix="")

Return the path to the Brody jukebox/cup share for the current system.
If no argument is given, tries to guess the path based on OS.
Throws an error if the path does not exist.
"""
function get_jukebox_prefix(jukebox_prefix::String="")
    if jukebox_prefix == ""
        if Sys.iswindows()
            jukebox_prefix = "X:"
        elseif Sys.isapple()
            jukebox_prefix = "/Volumes/brody"
            if !isdir(jukebox_prefix)
                jukebox_prefix = "/Volumes/mnt/X"
            end
        else
            jukebox_prefix = "/jukebox/brody"
        end
        if !isdir(jukebox_prefix)
            error("Attempt at finding jukebox (guessed \"%s\") failed.", jukebox_prefix)
        end
    elseif !isdir(jukebox_prefix)
        error("\"%s\" is not a valid directory.", jukebox_prefix)
    end
    return jukebox_prefix
end
