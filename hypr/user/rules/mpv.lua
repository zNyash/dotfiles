-- mpv opens as a centered floating window. mpv sizes the window to the video
-- (capped by autofit-larger in ~/.config/mpv/mpv.conf).
o.window("^mpv$", { float = true, center = true })
