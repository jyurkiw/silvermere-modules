-- The kind numbers of the stock monsters aligned Good or Lawful Good, which cost evil points
-- to snipe (design/harrier.md, "Good monsters"): a script can't read a monster's alignment.
-- Made by tools/good_monsters.py; don't edit by hand.

local M = {}

M.GOOD = {}
for _, n in ipairs({
  13, 14, 22, 23, 24, 25, 26, 27, 28, 32, 38, 39, 40, 41,
  42, 43, 45, 46, 47, 61, 62, 70, 73, 74, 75, 76, 77, 78,
  83, 85, 87, 88, 90, 91, 92, 93, 94, 96, 97, 98, 102, 103,
  104, 105, 106, 132, 198, 199, 214, 243, 244, 245, 246, 247, 248, 282,
  283, 284, 285, 286, 287, 288, 289, 290, 291, 292, 330, 331, 332, 355,
  362, 363, 367, 368, 370, 381, 382, 384, 385, 386, 387, 395, 396, 397,
  398, 399, 400, 401, 402, 417, 418, 419, 420, 421, 422, 423, 424, 425,
  426, 427, 428, 429, 430, 431, 432, 433, 444, 445, 446, 465, 539, 542,
  545, 546, 553, 554, 555, 556, 560, 561, 576, 604, 694, 695, 696, 697,
  698, 708, 709, 715, 716, 718, 722, 757, 780, 782, 784, 789, 795, 831,
  846, 847, 849, 863, 901, 905, 913, 914, 916, 920, 960, 982, 983, 1001,
  1116,
}) do
  M.GOOD[n] = true
end

--- Counts kind `number` as good too: for a pack with good monsters of its own.
function M.add(number) M.GOOD[number] = true end

--- Whether monster `m` is good.
function M.is_good(m) return M.GOOD[m.number] == true end

return M
