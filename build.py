import os

# Run from anywhere
os.chdir(os.path.dirname(os.path.abspath(__file__)))

def readfile(path):
    with open(path, "r", encoding="utf-8") as file:
        return file.read()

output = readfile("header.lua") + "\n\nlocal EmbeddedModules = {\n"

# Sorted so every platform produces the same out.lua
for filename in sorted(os.listdir("modules")):
    moduleName, extension = os.path.splitext(filename)
    if extension != ".lua":
        continue
    output += '["' + moduleName + '"] = function()\n' + readfile("modules/" + filename) + '\nend,\n'

output += "}\n" + readfile("main.lua")

with open("out.lua", "w", encoding="utf-8", newline="\n") as file:
    file.write(output)
