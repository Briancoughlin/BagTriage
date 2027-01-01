"""Fails if the addon holds anything this addon has no reason to do.

A guard against careless or hostile changes, not a proof of safety: review
every change before merging it.
"""
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

FORBIDDEN = {
    "runs text as code": r"\b(loadstring|RunScript|RunMacroText|setfenv|getfenv)\b",
    "runs a script from a macro": r"/(run|script|console)\b",
    "sends chat, addon messages or mail": r"\b(SendChatMessage|SendAddonMessage\w*|SendMail|"
                                          r"BNSendWhisper|BNSendGameData)\b",
    "moves money or sells items": r"\b(SetTradeMoney|AcceptTrade|SetSendMailMoney|PickupPlayerMoney|"
                                  r"C_AuctionHouse|PostAuction|DepositGuildBankMoney|WithdrawGuildBankMoney)\b",
    "changes guild, group or friends": r"\b(Guild(Invite|Uninvite|Promote|Disband|Leave)|InviteUnit|C_FriendList)\b",
    "uses an item from a button (that can equip it)": r"""["']type["']\s*,\s*["']item["']""",
    "looks up a global by a built name": r"_G\s*\[\s*['\"]",
}


def scan(folder):
    problems = []
    deletes = 0
    names = sorted(os.listdir(folder))
    listed = set()
    for name in names:
        if name.endswith(".toc"):
            with open(os.path.join(folder, name), encoding="utf-8") as handle:
                listed |= {line.strip() for line in handle if line.strip() and not line.startswith("#")}
    for name in names:
        path = os.path.join(folder, name)
        if not os.path.isfile(path) or not name.endswith((".lua", ".toc")):
            problems.append(f"{name}: only .lua and .toc files belong in the addon")
            continue
        if not name.endswith(".lua"):
            continue
        if name not in listed:
            problems.append(f"{name}: not listed in the .toc")
        with open(path, encoding="utf-8") as handle:
            for number, line in enumerate(handle, 1):
                code = line.split("--")[0]
                for reason, pattern in FORBIDDEN.items():
                    if re.search(pattern, code):
                        problems.append(f"{name}:{number}: {reason}")
                # The only macro text allowed equips an item; other "/" strings are our own command.
                for text in re.findall(r"""["'](/[A-Za-z]+ ?)""", code):
                    if text not in ("/equipslot ", "/bagtriage", "/bagtriage "):
                        problems.append(f"{name}:{number}: macro text may only equip")
                found = len(re.findall(r"\bDeleteCursorItem\b", code))
                if found:
                    deletes += found
                    if name != "Core.lua" or deletes > 1:
                        problems.append(f"{name}:{number}: items may be deleted in one place only, in Core.lua")
    return problems


if __name__ == "__main__":
    found = scan(os.path.join(ROOT, "BagTriage"))
    for problem in found:
        print(problem)
    print("no problems" if not found else f"{len(found)} problem(s)")
    sys.exit(1 if found else 0)
