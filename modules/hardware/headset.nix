{
    flake.modules.nixos.headset =
        { pkgs, ... }:
        let
            anc = pkgs.writers.writePython3Bin "anc" { flakeIgnore = [ "E501" ]; } ''
                import glob
                import os
                import select
                import subprocess
                import sys

                HID_ID = "00001038:000012E0"
                MODES = ["off", "transparent", "anc"]
                PREVIOUS = os.path.join(os.environ.get("XDG_RUNTIME_DIR", "/tmp"), "anc-previous")


                def find_device():
                    for node in sorted(glob.glob("/sys/class/hidraw/hidraw*")):
                        dev = os.path.realpath(os.path.join(node, "device"))
                        with open(os.path.join(dev, "uevent")) as f:
                            if HID_ID not in f.read().upper():
                                continue
                        with open(os.path.join(os.path.dirname(dev), "bInterfaceNumber")) as f:
                            if f.read().strip() == "04":
                                return "/dev/" + os.path.basename(node)
                    sys.exit("Arctis Nova Pro Wireless base station not found")


                def send(fd, *data):
                    os.write(fd, bytes(data).ljust(64, b"\0"))


                def get_mode(fd):
                    send(fd, 0x06, 0xB0)
                    while select.select([fd], [], [], 1)[0]:
                        reply = os.read(fd, 64)
                        if reply[:2] == b"\x06\xb0":
                            return MODES[reply[10]]
                    sys.exit("no reply from the base station")


                def set_mode(fd, mode):
                    send(fd, 0x06, 0xBD, MODES.index(mode))
                    subprocess.run(["${pkgs.libnotify}/bin/notify-send", "-a", "Headset", "-h", "string:x-canonical-private-synchronous:anc", "Noise cancelling", mode])
                    print(mode)


                def main():
                    arg = sys.argv[1] if len(sys.argv) > 1 else "status"
                    if arg not in MODES + ["status", "toggle"]:
                        sys.exit("usage: anc [status|toggle|off|transparent|anc]")
                    fd = os.open(find_device(), os.O_RDWR)
                    if arg == "status":
                        print(get_mode(fd))
                    elif arg == "toggle":
                        current = get_mode(fd)
                        if current == "transparent":
                            previous = open(PREVIOUS).read().strip() if os.path.exists(PREVIOUS) else "anc"
                            set_mode(fd, previous)
                        else:
                            with open(PREVIOUS, "w") as f:
                                f.write(current)
                            set_mode(fd, "transparent")
                    else:
                        set_mode(fd, arg)


                main()
            '';
        in
        {
            services.udev.packages = [ pkgs.headsetcontrol ];

            hm.home.packages = with pkgs; [
                anc
                headsetcontrol
            ];
        };
}
