-- Perfomance mode
o.launch_on_start("/usr/bin/python3 /usr/bin/powerprofilesctl set performance")

-- ShareX
o.launch_on_start(os.getenv("HOME") .. "/AppImages/sharex.appimage -silent")
