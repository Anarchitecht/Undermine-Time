# The short manual, and one line about every structure.
extends RefCounted

const KINDS := {
	0: "Makes workers, houses 15 people, stores a little of everything. Your first one decides where you settle.",
	1: "Soldiers inside shoot further with every level of height. Houses people. Walls join towers.",
	2: "Stops units. With depth it stops tunnels too.",
	3: "Lets your own and allied units through. Its height sets how large the units may be.",
	4: "Makes Melee soldiers, which beat Magic.",
	5: "Makes Magic soldiers, which beat Ranged.",
	6: "Makes Ranged soldiers, which beat Melee.",
	7: "Joins soldiers into units of 2 to 6. Every other structure needs its research first. Carries the university.",
	8: "Makes spies and researches.",
	9: "Stores food; farms grow around it.",
	10: "Stores metal. Miners bring ore here.",
	11: "Stores stone.",
	12: "Stores timber; with research its workers plant trees.",
	13: "Heals the units inside.",
	14: "Swaps resources at changing prices, and trades with players.",
	15: "Lifts water from one cell to another.",
	16: "Opens and closes a channel.",
	17: "Stores time crystals and allows rewinds. The more crystals it holds, the taller it grows, and everyone who sees it sees that. It falls into a ruin that keeps crystals.",
	18: "Builds and launches gliders from a tower.",
}

const TEXT := """[b][color=#ffd16b]The aim[/color][/b]
Destroy what the other teams own. A player without a city center, or without time to build one, is out.

[b][color=#ffd16b]The first ten minutes[/color][/b]
1. You arrive in a glider. Fly with [b]W A S D[/b] or a right click, and land with [b]E[/b] where trees, berries and stone lie close together. Then 3 workers get out: click [b]City center[/b] and place it.
2. Select the city center and order workers. Workers find work by themselves: the window [b]Workers (O)[/b] sets what comes first.
3. Open [b]Research (N)[/b]: the combining center first, then granary, lumber mill, quarry, mine and one barracks.
4. A combining center needs level, free ground for 6 barracks around it. Three spaces form a triangle and are open at once: magenta for magic to the north, yellow for melee to the lower right, cyan for ranged to the lower left. The research \"Three more barracks\" opens the other three. Build the barracks there: a tube joins them, and soldiers can be combined.
5. Stone and metal come out of the ground. Right click grey stone or brown ore with a worker, or dig tunnels (J) and pits (K). Dug earth is brown; the keys 1 to 7 show the levels under the grass.

[b][color=#ffd16b]Soldiers[/color][/b]
Ranged (cyan triangle) beats Melee, Melee (yellow diamond) beats Magic, Magic (magenta circle) beats Ranged. Units of 2 to 6 soldiers mix the types; colour and shape on the chest show the mix. A unit with all three types is a siege brute, which breaks towers.

[b][color=#ffd16b]Under the ground[/color][/b]
Keys [b]1[/b] to [b]7[/b] cut the ground at level −1 to −7, with [b]U[/b] held at +1 to +7, [b]0[/b] returns to the surface. [b]Page Up[/b] and [b]Page Down[/b], or [b]Ctrl[/b] with the wheel, move by one level. The column beside the small map shows every level: a click goes there, the numbers count your units (green) and enemies (red), and the bar shows how much is dug. Each level under the ground has its own colour, from yellow at −1 to violet at −7: the edges of tunnels, the column and the side view use it. In a level view the city above is seen through, a filled arrow marks a unit on that level, and a line with a number leads to a unit in the ground on another level. Tunnels with people in them are lit and show through the ground, also from the surface. The side view at the top shows the ground cut through at the mouse. The key left of 1 changes the style, [b]Tab[/b] sets where the ground is see-through.
A structure falls when no column of ground under it or beside it holds any more. A column is broken by one open prism that lies deeper than the structure is tall: dig a layer under a tower, or blow the last column away. Dug soil is carried out of the tunnel; a pile higher than a house buries it.

[b][color=#ffd16b]Spies and charges[/color][/b]
A combining center with a university makes spies; with a time tower they can carry 1 to 4 time crystals for more abilities. The enemy sees a spy as its own worker. [b]Charges (I)[/b] opens the workshop: draw a shape in three dimensions, level by level, and save it under a name. With a spy selected, choose a design and click the place. Blocks need no research; every other shape needs [b]Shaped charges[/b].

[b][color=#ffd16b]Time[/color][/b]
A time tower and crystals let you turn the whole match back, 1 crystal for each second.

[b][color=#ffd16b]Mouse and keys[/color][/b]
Left click or box selects; a double click, or [b]Ctrl[/b] with a click, selects all of the same kind in view; right click gives the natural order; [b]Shift[/b] adds units to the selection and orders to the queue.
Arrow keys, the screen edge or [b]Ctrl[/b] with the middle button move the view, the wheel zooms, the middle button turns it.
[b]Ctrl[/b] with [b]1[/b]–[b]8[/b] or [b]F1[/b]–[b]F8[/b] sets a group of units or structures, [b]Shift[/b] with [b]F1[/b]–[b]F8[/b] adds to it, [b]F1[/b]–[b]F8[/b] selects it, twice moves the view there. The numbers alone show levels.
[b].[/b] finds the next idle worker, [b]Space[/b] goes to the last alarm, again to the one before, [b]Home[/b] to your city, [b]8[/b] shows the level of the selected unit, [b]Enter[/b] writes a message, [b]F10[/b] pauses.
The letters on the card at the lower right press its buttons. Every key can be changed: Settings, Keys."""


static func page(high := 560.0) -> Control:
	var t := RichTextLabel.new()
	t.bbcode_enabled = true
	t.text = TEXT
	t.custom_minimum_size = Vector2(860, high)
	t.add_theme_font_size_override("normal_font_size", 15)
	t.add_theme_font_size_override("bold_font_size", 15)
	return t
