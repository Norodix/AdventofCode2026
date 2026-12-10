import re
import z3

s = z3.Solver()

with open("input") as f:
    for line in f:
        # print(line)
        m = re.match(r"(\w+) is at (\d+),(\d+)", line)
        if m:
            # print(m.group(1), m.group(2), m.group(3))
            node_x = z3.Real(m.group(1) + "_x")
            node_y = z3.Real(m.group(1) + "_y")
            s.add(node_x == float(m.group(2)))
            s.add(node_y == float(m.group(3)))
        m = re.match(r"(\w+) is ([+-]\d+),([+-]\d+) from (\w+)", line)
        if m:
            # print(m.group(1), m.group(2), m.group(3))
            from_x = z3.Real(m.group(4) + "_x")
            from_y = z3.Real(m.group(4) + "_y")
            to_x = z3.Real(m.group(1) + "_x")
            to_y = z3.Real(m.group(1) + "_y")
            s.add(from_x + float(m.group(2)) == to_x)
            s.add(from_y + float(m.group(3)) == to_y)
        m = re.match(r"(\w+) is between (\w+) and (\w+)", line)
        if m:
            # print(m.group(1), m.group(2), m.group(3))
            a_x = z3.Real(m.group(2) + "_x")
            a_y = z3.Real(m.group(2) + "_y")
            b_x = z3.Real(m.group(3) + "_x")
            b_y = z3.Real(m.group(3) + "_y")
            m_x = z3.Real(m.group(1) + "_x")
            m_y = z3.Real(m.group(1) + "_y")
            s.add(a_x + b_x == m_x * 2)
            s.add(a_y + b_y == m_y * 2)


s.check()
model = s.model()
# print(model['SHOVEL_x'], ",", model['SHOVEL_y'])
print(model)

for d in model.decls():
    print("%s = %s" % (d.name(), model[d]))
