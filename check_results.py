import re

actual = {}
for line in open("results.txt"):
    if "=" in line:
        name, value = line.split("=")
        name = name.strip().replace("mem[0x", "mem[").lower()
        if name.startswith("mem["):
            name = "mem[" + str(int(name[4:-1], 16)) + "]"
        actual[name] = int(value, 16)

# Read expected values from the comments after "|" in the test program
passed = 0
total = 0
failed = []
for line in open("rv32i_tests.s"):
    if "|" not in line:
        continue
    command = line.split("#")[0].strip()
    comment = line.split("|")[1]
    for name, value in re.findall(r"(x\d+|mem\[0x[0-9a-fA-F]+\]) = (0x[0-9a-fA-F]+)", comment):
        if name.startswith("mem["):
            key = "mem[" + str(int(name[4:-1], 16)) + "]"
        else:
            key = name
        total += 1
        if actual.get(key) == int(value, 16):
            passed += 1
        else:
            got = actual.get(key)
            got = "missing" if got is None else f"0x{got:08x}"
            failed.append(f"{command:25} expected {name} = {value}, got {got}")

# x31 should stay 0 if every branch/jump skipped its next line
total += 1
if actual.get("x31") == 0:
    passed += 1
else:
    failed.append(f"{'branches/jumps':25} expected x31 = 0x00000000, got 0x{actual.get('x31', 0):08x}")

print(f"Accuracy: {passed}/{total} ({100 * passed / total:.1f}%)")
print("Failed:")
for f in failed:
    print("  " + f)
