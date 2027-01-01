"""Source of the changes that this fork makes to bin/avSimplest.dll.

avSimplest.dll was written by the original project (luizrenault/a-29b-community).
We do not have its C++ source. This script holds every change made by this fork:
it takes the original DLL and writes the one we distribute, byte for byte.

    python patch_avSimplest.py original.dll output.dll

Original: bin/avSimplest.dll of luizrenault/a-29b-community at commit 1f632f0.
Needs only Python 3. Addresses are relative to the image base (RVA).
"""
import hashlib
import math
import struct
import sys

ORIGINAL = "fb473c7e06d59e2465590cba59c253ee4ca53e097c0b81324a49c4dd38226ef7"
PATCHED = "b99d52fd7a74b4797b03569c526f1c8e16697190dc462bfa2d2ce0d5b5b7fb30"

TEXT = 0x1000               # start of the .text section
TEXT_TO_FILE = 0xC00        # RVA - offset in the file, inside .text
NEW_CODE = 0x2CAF0          # unused space at the end of .text
NEW_CODE_END = 0x2CC00

CAGE_SPEED = 120.0          # turret speed while caging, degrees per second
TRACK_SPEED = 360.0         # turret speed while following the ground or a target
LASER_TEMPERATURE = 288.0   # kelvin
LASER_LIFE = 1200.0         # seconds


def asm(*lines):
    """Joins (bytes, "instruction") pairs. The text is only for the reader."""
    return b"".join(bytes.fromhex(c) if isinstance(c, str) else c for c, _ in lines)


def rel32(opcode, at, target):
    """Instruction at `at` that ends with a 32-bit relative address."""
    return opcode + struct.pack("<i", target - (at + len(opcode) + 4))


def jmp(at, target):
    return rel32(b"\xE9", at, target)


def call(at, target):
    return rel32(b"\xE8", at, target)


def call_import(at, slot):
    return rel32(b"\xFF\x15", at, slot)


def nop(n):
    return b"\x90" * n


def pad16(code):
    return code + b"\xCC" * (-len(code) % 16)


def f64(value):
    return struct.pack("<d", value)


def build(dll):
    dll = bytearray(dll)

    def replace(rva, old, new):
        """Changes the code at `rva`, after checking what is there."""
        old = bytes.fromhex(old)
        at = rva - TEXT_TO_FILE
        assert dll[at:at + len(old)] == old, "unexpected code at %#x" % rva
        assert len(new) <= len(old), "new code does not fit at %#x" % rva
        dll[at:at + len(old)] = new + nop(len(old) - len(new))

    # ----------------------------------------------------------------- new code

    # 1. The laser code set on the FLIR also goes to the weapon system, so the
    #    released weapon uses it. Before, weapons always used 1688.
    #    In: eax = code, rsi = FLIR.
    a = weapon_code = NEW_CODE
    code = asm(("48 8B D0", "mov rdx, rax"))
    code += rel32(b"\x48\x8B\x0D", a + len(code), 0x66AC8)  # mov rcx, [weapon system]
    code += asm(
        ("48 85 C9", "test rcx, rcx"),
        ("74 06", "je +6"),
        ("89 81 C8 0A 00 00", "mov [rcx+0AC8h], eax   ; laser code"),
        ("48 8D 8E D0 00 00 00", "lea rcx, [rsi+0D0h]    ; replaced instruction"))
    code += jmp(a + len(code), 0x4B35)
    cave = pad16(code)

    # 2. After cage(): both turret motors run at CAGE_SPEED.
    #    In: rbx = FLIR. Ends with the end of the original function.
    cage_speed = NEW_CODE + len(cave)
    cave += pad16(asm(
        ("48 8B 43 08", "mov rax, [rbx+8]       ; turret"),
        ("48 85 C0", "test rax, rax"),
        ("74 12", "je end"),
        (b"\x48\xB9" + f64(math.radians(CAGE_SPEED)), "mov rcx, CAGE_SPEED"),
        ("48 89 48 28", "mov [rax+28h], rcx     ; azimuth motor"),
        ("48 89 48 68", "mov [rax+68h], rcx     ; elevation motor"),
        ("48 8B 5C 24 40", "end: mov rbx, [rsp+40h]"),
        ("0F 28 74 24 20", "movaps xmm6, [rsp+20h]"),
        ("48 83 C4 30", "add rsp, 30h"),
        ("5F", "pop rdi"),
        ("C3", "ret")))

    # 3. Screen condition of the FLIR. Condition 6 is a blank picture. It stays
    #    only while the camera starts; otherwise the normal picture is shown.
    #    In: rcx = FLIR. Out: al = condition.
    a = screen = NEW_CODE + len(cave)
    code = asm(
        ("53", "push rbx"),
        ("48 83 EC 20", "sub rsp, 20h"),
        ("48 8B D9", "mov rbx, rcx"))
    code += call_import(a + len(code), 0x2D2A0)             # get_screen
    code += asm(
        ("3C 06", "cmp al, 6"),
        ("75 18", "jne end"),
        ("8B 8B A8 0A 00 00", "mov ecx, [rbx+0AA8h]   ; status"),
        ("D1 E9", "shr ecx, 1"),
        ("FF C9", "dec ecx"),
        ("74 0C", "je end                 ; 2 or 3: starting"),
        ("0F B6 83 11 06 00 00", "movzx eax, byte [rbx+611h]  ; 0 TV, 1 infrared"),
        ("6B C0 06", "imul eax, eax, 6"),
        ("FF C0", "inc eax                ; 1 TV, 7 infrared"),
        ("48 83 C4 20", "end: add rsp, 20h"),
        ("5B", "pop rbx"),
        ("C3", "ret"))
    cave += pad16(code)

    # 4. Before the FLIR update: fast turret while it follows the ground or a
    #    target and is not caged, default speed otherwise. The master mode goes
    #    from 2 to 4 during the update, so the airframe mask is not applied.
    #    In: rcx = FLIR.
    a = before_update = NEW_CODE + len(cave)
    code = asm(
        ("48 89 74 24 38", "mov [rsp+38h], rsi     ; replaced instruction"),
        ("48 8B 41 08", "mov rax, [rcx+8]       ; turret"),
        ("48 85 C0", "test rax, rax"),
        ("74 30", "je mode"),
        ("80 B9 AA 03 00 00 00", "cmp byte [rcx+3AAh], 0 ; caged"),
        ("75 27", "jne mode"),
        ("0F B6 91 40 03 00 00", "movzx edx, byte [rcx+340h]  ; tracking mode"),
        ("83 EA 02", "sub edx, 2"),
        ("83 FA 02", "cmp edx, 2"),
        ("77 0C", "ja default"),
        (b"\x49\xB8" + f64(math.radians(TRACK_SPEED)), "mov r8, TRACK_SPEED"),
        ("EB 04", "jmp store"),
        ("4C 8B 40 48", "default: mov r8, [rax+48h]"),
        ("4C 89 40 28", "store: mov [rax+28h], r8    ; azimuth motor"),
        ("4C 89 40 68", "mov [rax+68h], r8      ; elevation motor"),
        ("83 B9 A4 0A 00 00 02", "mode: cmp dword [rcx+0AA4h], 2"),
        ("75 0A", "jne end"),
        ("C7 81 A4 0A 00 00 04 00 00 00", "mov dword [rcx+0AA4h], 4"))
    code += jmp(a + len(code), 0x45FB)                      # end
    cave += pad16(code)

    # 5. After the FLIR update: the master mode goes back to 2.
    #    In: rdi = FLIR, rax = result of the original call.
    a = after_update = NEW_CODE + len(cave)
    code = asm(
        ("83 BF A4 0A 00 00 04", "cmp dword [rdi+0AA4h], 4"),
        ("75 0A", "jne +10"),
        ("C7 87 A4 0A 00 00 02 00 00 00", "mov dword [rdi+0AA4h], 2"),
        ("48 8B F0", "mov rsi, rax           ; replaced instructions"),
        ("48 85 C0", "test rax, rax"))
    code += jmp(a + len(code), 0x4610)
    cave += code

    assert NEW_CODE + len(cave) <= NEW_CODE_END
    at = NEW_CODE - TEXT_TO_FILE
    assert not any(dll[at:at + len(cave)]), "the space for the new code is in use"
    dll[at:at + len(cave)] = cave

    # -------------------------------------------- changes in the original code

    replace(0x4B2B, "48 8B D0 48 8D 8E D0 00 00 00", jmp(0x4B2B, weapon_code))
    replace(0x45F6, "48 89 74 24 38", jmp(0x45F6, before_update))
    replace(0x460A, "48 8B F0 48 85 C0", jmp(0x460A, after_update))
    replace(0x17898, "FF 15 02 5A 01 00", call(0x17898, screen))
    replace(0x1A169, "FF 15 31 31 01 00", call(0x1A169, screen))

    # cage(): a call instead of a jump, so the speed is set afterwards.
    code = asm(("FF 92 A8 00 00 00", "call [rdx+0A8h]        ; cage"))
    code += jmp(0x781D + len(code), cage_speed)
    replace(0x781D, "48 8B 5C 24 40 0F 28 74 24 20 48 83 C4 30 5F 48 FF A2 A8 00 00 00",
            code.ljust(22, b"\xCC"))

    # FLIR POWER command: the laser is switched together with the camera.
    # Before, only a hot start powered the laser, so after a cold start the
    # camera worked and the laser never fired. 0x48B0 powers the camera and the
    # laser, 0x48E0 switches both off. The second part uses the bytes left by
    # the change of cage() above.
    power_off = 0x7828
    code = asm(
        ("48 8D 8B 00 03 00 00", "lea rcx, [rbx+300h]    ; power of the camera"),
        ("48 8B 01", "mov rax, [rcx]"),
        ("FF 50 10", "call [rax+10h]         ; getElecPower"),
        ("48 8B CB", "mov rcx, rbx           ; device"),
        ("84 C0", "test al, al"))
    code += rel32(b"\x0F\x85", 0x789C + len(code), power_off)  # jne power_off
    code += call(0x789C + len(code), 0x49E0)                # power_on, below
    replace(0x789C, "48 8D 8B 00 03 00 00 48 8B 01 48 8B 5C 24 40"
                    " 0F 28 74 24 20 48 83 C4 30 5F 48 FF 60 08", code)
    code = call(power_off, 0x48E0)                          # both off
    code += jmp(power_off + len(code), 0x78B9)              # next command
    replace(power_off, "CC " * 11, code.ljust(11, b"\xCC"))

    # LASER command: the laser only starts when the FLIR is ready (status 5),
    # not while the camera cools down. Switching it off always works.
    code = asm(
        ("48 81 C3 D0 00 00 00", "add rbx, 0D0h          ; FLIR"),
        ("48 8B CB", "mov rcx, rbx"))
    code += call_import(0x7A4B + len(code), 0x2D890)        # get_designator_fire
    code += asm(
        ("48 8B CB", "mov rcx, rbx"),
        ("84 C0", "test al, al"),
        ("74 08", "je start"))
    code += call_import(0x7A4B + len(code), 0x2D838)        # set_designator_off
    code += asm(
        ("EB 0F", "jmp end"),
        ("83 BB A8 0A 00 00 05", "start: cmp dword [rbx+0AA8h], 5  ; status"),
        ("75 06", "jne end"))
    code += call_import(0x7A4B + len(code), 0x2D830)        # set_designator_on
    replace(0x7A4B, "48 81 C3 D0 00 00 00 48 8B CB FF 15 35 5E 02 00 48 8B CB"
                    " 84 C0 74 16 48 8B 5C 24 40 0F 28 74 24 20 48 83 C4 30 5F"
                    " 48 FF 25 C0 5D 02 00 FF 15 B2 5D 02 00", code)   # end follows

    # TRACK command: value 2 always switches between AREA and POINT.
    # Value 1 works as before.
    code = asm(("48 8B CB", "mov rcx, rbx           ; FLIR"))
    code += call_import(0x79EE + len(code), 0x2D648)        # getMode
    code += asm(
        ("2C 03", "sub al, 3"),
        ("48 8B CB", "mov rcx, rbx"),
        ("3C 01", "cmp al, 1"),
        ("77 09", "ja track               ; not tracking yet"),
        ("F3 0F 2C C6", "cvttss2si eax, xmm6    ; value of the command"),
        ("3C 02", "cmp al, 2"),
        ("72 20", "jb track_inertial"),
        ("90", "nop"))                                      # track follows
    replace(0x79EE, "48 8B CB FF 15 71 5E 02 00 48 8B CB FF 15 48 5C 02 00"
                    " 2C 03 48 8B CB 3C 01 76 1F", code)

    # Turret on the FLIR station? Called in every frame, it connects the FLIR to
    # the electrical system or cuts it off. The camera stays off after a change:
    # a turret added by the ground crew starts with FLIR POWER, not by itself.
    # In a hot start the electrical system is connected later. Written again, shorter, to make room
    # for the two functions below. Any item on its own station is accepted: our
    # turret is a rail ({4, 4, 32} in loadout.lua), not a pod ({4, 15, 44}).
    a = installed = 0x4960
    code = asm(
        ("48 89 5C 24 08", "mov [rsp+8], rbx"),
        ("57", "push rdi"),
        ("48 83 EC 20", "sub rsp, 20h"),
        ("48 8B F9", "mov rdi, rcx           ; device"))
    code += call_import(a + len(code), 0x2D7E0)             # c_payload
    code += asm(
        ("4C 8B 00", "mov r8, [rax]"),
        ("48 8B C8", "mov rcx, rax"),
        ("8B 97 F8 0D 00 00", "mov edx, [rdi+0DF8h]   ; station"),
        ("41 FF 90 98 00 00 00", "call [r8+98h]          ; type of the item"),
        ("80 38 04", "cmp byte [rax], 4      ; 0: nothing there"),
        ("0F 94 C3", "sete bl"),
        ("48 8D 8F 80 14 00 00", "lea rcx, [rdi+1480h]   ; switch of the station"),
        ("48 8B 01", "mov rax, [rcx]"),
        ("FF 90 F0 00 00 00", "call [rax+0F0h]        ; is it on?"),
        ("3A C3", "cmp al, bl"),
        ("74 14", "je same"),
        ("48 8D 8F 80 14 00 00", "lea rcx, [rdi+1480h]"),
        ("48 8B 01", "mov rax, [rcx]"),
        ("8A D3", "mov dl, bl"),
        ("FF 90 F8 00 00 00", "call [rax+0F8h]        ; set it"),
        ("EB 0D", "jmp off                ; a new turret waits for FLIR POWER"),
        ("84 DB", "same: test bl, bl"),
        ("75 11", "jne done"),
        ("80 BF 08 03 00 00 00", "cmp byte [rdi+308h], 0 ; power of the camera"),
        ("74 08", "je done"),
        ("48 8B CF", "off: mov rcx, rdi"))
    code += call(a + len(code), 0x48E0)                     # both off
    code += asm(
        ("8A C3", "done: mov al, bl"),
        ("48 8B 5C 24 30", "mov rbx, [rsp+30h]"),
        ("48 83 C4 20", "add rsp, 20h"),
        ("5F", "pop rdi"),
        ("C3", "ret"))
    body = pad16(code)

    # FLIR POWER command, switching on: nothing happens without the turret.
    # Before, the command powered the camera of an empty station.
    #    In: rcx = device. Same stack as the function above.
    a = installed + len(body)
    assert a == 0x49E0                                      # called from 0x78B4
    code = asm(
        ("48 89 5C 24 08", "mov [rsp+8], rbx"),
        ("57", "push rdi"),
        ("48 83 EC 20", "sub rsp, 20h"),
        ("48 8B F9", "mov rdi, rcx"),
        ("48 8B 01", "mov rax, [rcx]"),
        ("FF 90 88 00 00 00", "call [rax+88h]         ; turret installed?"),
        ("84 C0", "test al, al"),
        ("74 08", "je end"),
        ("48 8B CF", "mov rcx, rdi"))
    code += call(a + len(code), 0x48B0)                     # both on
    code += asm(
        ("48 8B 5C 24 30", "end: mov rbx, [rsp+30h]"),
        ("48 83 C4 20", "add rsp, 20h"),
        ("5F", "pop rdi"),
        ("C3", "ret"))
    body += pad16(code)

    # Hot start: the FLIR is ready at once only if it has power. Before, its
    # status went to 5 (ready) also without the turret, and stayed there.
    #    In: rcx = FLIR.
    a = hot_start = installed + len(body)
    code = asm(
        ("80 B9 38 02 00 00 00", "cmp byte [rcx+238h], 0 ; power of the camera"),
        ("75 01", "jne on"),
        ("C3", "ret"))
    code += rel32(b"\xFF\x25", a + len(code), 0x2D848)      # on: on_hot_air_start
    body += pad16(code)

    replace(installed, "48 89 5C 24 08 57 48 83 EC 20 48 8B F9 FF 15 6D 8E 02 00 48"
                    " 8D 8F D0 00 00 00 48 8B D8 FF 15 ED 8E 02 00 48 8B 13 48 8B"
                    " CB 4C 8B 82 98 00 00 00 8B D0 41 FF D0 48 8B 10 80 FA 04 75"
                    " 4F 48 8B C2 48 C1 E8 08 3C 0F 75 44 48 C1 EA 10 80 FA 2C 75"
                    " 3B 48 8B 87 80 14 00 00 48 8D 8F 80 14 00 00 FF 90 F0 00 00"
                    " 00 84 C0 75 16 48 8B 87 80 14 00 00 48 8D 8F 80 14 00 00 B2"
                    " 01 FF 90 F8 00 00 00 B0 01 48 8B 5C 24 30 48 83 C4 20 5F C3"
                    " 48 8B 87 80 14 00 00 48 8D 8F 80 14 00 00 FF 90 F0 00 00 00"
                    " 84 C0 74 16 48 8B 87 80 14 00 00 48 8D 8F 80 14 00 00 33 D2"
                    " FF 90 F8 00 00 00 48 8B 5C 24 30 32 C0 48 83 C4 20 5F C3",
            body.ljust(0x4A27 - installed, b"\xCC"))
    replace(0x6F67, "FF 15 DB 68 02 00", call(0x6F67, hot_start))

    # Same checks in the update. The laser takes their place: it does not
    # overheat or wear out.
    replace(0x4638, "48 8B C1 48 C1 E8 08 3C 0F 0F 85 A2 00 00 00"
                    " 48 C1 E9 10 80 F9 2C 0F 85 95 00 00 00", asm(
        (b"\xC7\x87" + struct.pack("<If", 0x9B0, LASER_TEMPERATURE),
         "mov dword [rdi+9B0h], LASER_TEMPERATURE"),
        (b"\xC7\x87" + struct.pack("<If", 0x9BC, LASER_LIFE),
         "mov dword [rdi+9BCh], LASER_LIFE")))

    # The turret model gets the whole angle of the camera, not half of it
    # (azimuth and elevation).
    replace(0x469B, "F2 0F 59 05 ED DF 04 00", b"")         # mulsd xmm0, 0.5
    replace(0x46D6, "F2 0F 59 05 B2 DF 04 00", b"")

    # PE header: .text now includes the new code (VirtualSize).
    pe = struct.unpack_from("<I", dll, 0x3C)[0]
    section = pe + 24 + struct.unpack_from("<H", dll, pe + 20)[0]
    assert dll[section:section + 5] == b".text"
    struct.pack_into("<I", dll, section + 8, NEW_CODE - TEXT + len(cave))
    return bytes(dll)


def main():
    if len(sys.argv) != 3:
        sys.exit(__doc__)
    with open(sys.argv[1], "rb") as f:
        original = f.read()
    if hashlib.sha256(original).hexdigest() != ORIGINAL:
        sys.exit("This is not the original avSimplest.dll of commit 1f632f0.")
    patched = build(original)
    if hashlib.sha256(patched).hexdigest() != PATCHED:
        sys.exit("The result is not the DLL distributed by this fork.")
    with open(sys.argv[2], "wb") as f:
        f.write(patched)
    print("OK: %s written, same as bin/avSimplest.dll" % sys.argv[2])


if __name__ == "__main__":
    main()
