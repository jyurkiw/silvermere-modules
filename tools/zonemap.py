"""Lay the Old Trade Road out on a grid, check that no two rooms share a square, and draw it."""
D = {'N': (0, -1), 'S': (0, 1), 'E': (1, 0), 'W': (-1, 0),
     'NW': (-1, -1), 'NE': (1, -1), 'SW': (-1, 1), 'SE': (1, 1)}

MAIN = 'W W W W W NW N N NW NW W NW N N N N N1 N N N NW W W W NW N N N2'.split()
BRANCH = 'W W W NW NW3'.split()   # from N2 (see the doc's open questions)
NORTH = 'N N NW W NW W NW N N NW W NW NW'.split()   # on from the branch's end, to the Broken Bridge


def walk(start, steps, first_no, rooms, links, marks):
    pos, no, prev = start, first_no, rooms_at(rooms, start)
    for s in steps:
        mark = ''.join(ch for ch in s if ch.isdigit())
        d = s.rstrip('0123456789')
        dx, dy = D[d]
        pos = (pos[0] + dx, pos[1] + dy)
        if pos in rooms:
            raise SystemExit(f'room {no} lands on room {rooms[pos]} at {pos}')
        rooms[pos] = no
        links.append((prev, no, d))
        if mark:
            marks[no] = mark
        prev = no
        no += 1
    return no


def rooms_at(rooms, pos):
    return rooms[pos]


rooms = {(0, 0): 'G'}
links, marks = [], {}
nxt = walk((0, 0), MAIN, 1, rooms, links, marks)
n2_room = next(r for r, m in marks.items() if m == '2')
n2_pos = next(p for p, r in rooms.items() if r == n2_room)
end = walk(n2_pos, BRANCH, nxt, rooms, links, marks)
fork = next(p for p, r in rooms.items() if r == end - 1)
end = walk(fork, NORTH, end, rooms, links, marks)

pos_of = {r: p for p, r in rooms.items()}
xs = [p[0] for p in rooms]
ys = [p[1] for p in rooms]
minx, maxx, miny, maxy = min(xs), max(xs), min(ys), max(ys)
CW, RH = 6, 2          # a room every 6 columns and 2 rows
W = (maxx - minx) * CW + 6
H = (maxy - miny) * RH + 1
grid = [[' '] * (W + 12) for _ in range(H)]


def put(x, y, text):
    for i, ch in enumerate(text):
        grid[y][x + i] = ch


def at(p):
    return ((p[0] - minx) * CW, (p[1] - miny) * RH)


for a, b, d in links:
    (ax, ay), (bx, by) = at(pos_of[a]), at(pos_of[b])
    if ay == by:                       # east-west
        put(min(ax, bx) + 4, ay, '--')
    elif ax == bx:                     # north-south
        put(ax + 1, min(ay, by) + 1, '|')
    else:                              # diagonal: midway between the two rooms
        mx, my = (ax + bx) // 2 + 2, (ay + by) // 2
        slash = '\\' if (bx - ax) * (by - ay) > 0 else '/'
        put(mx, my, slash)
for r, p in pos_of.items():
    x, y = at(p)
    label = r if isinstance(r, str) else f'{r:02d}'
    m = marks.get(r)
    put(x, y, f'[{label}]' if not m else {'1': '{' + label + '}', '2': '<' + label + '>',
                                         '3': '(' + label + ')'}[m])
# the city wall east of the gate
gx, gy = at((0, 0))
put(gx + 4, gy, ' >> Silvermere')
print('\n'.join(''.join(row).rstrip() for row in grid))
print()
print('rooms on the new map:', end - 1, '| bridge', [r for r, m in marks.items() if m == '1'],
      '| encampment gate', n2_room, '| bandit hole', [r for r, m in marks.items() if m == '3'])
