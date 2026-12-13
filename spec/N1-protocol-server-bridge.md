# N1 Protocol, match server, bridge and C interface

## 1. Header

- Systems: `N-PROTO`, `N-SERVER`, `N-BRIDGE`, `N-FFI`
- GDD sections: §5.8, §19.3, §19.6, §19.8
- Needs: F1-numbers-time-jobs.md, F2-state-snapshots.md, F3-parameters-match-setup.md, A1-automated-build.md
- Status: reviewed
- Version: 8

## 2. Function

A match is computed by one server, and the game of each player is a client of that server. The client sends the orders of its player to the server as commands and receives a view: the part of the world that its player sees. A client never receives the rest of the world, so a changed client cannot show hidden units. The client does not compute an outcome ahead of the server: it draws the last two views and moves between them, and an order takes effect when the server has applied it. A match of one person and a match that one game hosts run the same server inside the game, through the bridge, which is the part that connects the server to what Godot draws. A second, small interface in the language C keeps the way to consoles open.

## 3. Coverage of the GDD

| GDD section | Sentence | Stated by |
|---|---|---|
| §5.8 | A player's zone of control is the ground where that | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | City centers and time towers (§15.7) anchor it. | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | Besides anchoring the zone, a city center: | Explanation: introduces the list of four items that follows |
| §5.8 | Recruits workers. | Other file: `P1-production-combining.md` states the recruiting of workers |
| §5.8 | Carries out the player's early research, until the player builds | Other file: `P2-research.md` states the early research of a city center |
| §5.8 | Accepts every gathered ordinary resource, and time crystals while the | Other file: `E1-resources.md` states where gathered resources are accepted |
| §5.8 | Houses population and raises the population cap (§9.2), so a | Other file: `E6-population.md` states housing and the population cap |
| §5.8 | The zone spreads outward from each of the player's city | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | Every area enclosed by the player's walls that contains a | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | The zone is therefore everywhere between a player's walls and | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | A city center or time tower that no wall encloses | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | Ground outside every player's zone is neutral, and any player | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | An area counts as enclosed from the moment its | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | A gate, open or closed, is part of the ring. | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | A breach (§5.7) opens a part of the area. | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | For a breach and a city center or time | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | Until the breach is repaired, every cell of the | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | Every other cell of the area stays in the | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | Wall cells that were destroyed side by side are | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | A ring with several city centers or time towers | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | A ring that has not yet been closed encloses nothing. | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | Where the 5-cell zones of two players overlap, the overlap | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | Consequence: an attacker who breaches a ring can build | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | A wider breach opens a wider triangle, and a | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | A player with no city center and no time tower | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | The ground the zone covered becomes open: enemies can build | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | The player can also still build there, so the player | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | An enemy who builds both a city center and a | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | A player who builds a time tower on the ruins | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | The ruins of a time tower are the time | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | They lie on the surface of the cells of | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | Where the ground under the tower was dug away, | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | Workers can dig and fill the cells of the | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | A time tower can be built on the ruins | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | Workers can mine the crystals out of the ruins | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | Building there is possible once the ruins lie outside the | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | In a match of two players, eliminating the enemy wins. | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | In a match of more than two, it eliminates only | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | The match ends when every player that is not | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | Those players win, and with them every eliminated player | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | A player who has no time tower is eliminated when | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | When a player has no city center and no time | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | At the start of a match it starts only when | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | If the player has not completed a new city center | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | Completing a city center or a time tower stops the | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | The countdown runs on game time and is part of | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | A player who is captured (Capture, above) has neither, so | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | Consequence: a player cannot avoid elimination by hiding a few | Other file: `S5-zone-victory.md` states the zone of control and the elimination of a player |
| §5.8 | A match has 2 to 8 players. | Other file: `F3-parameters-match-setup.md` states the count of players of a match (F-SETUP.004, F-SETUP.006, F-SETUP.041) |
| §5.8 | Each player holds a cooperation level toward each other | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.009, F-SETUP.043) |
| §5.8 | War is the lowest level and shared ground the | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.009) |
| §5.8 | The level in force between two players is the | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.009) |
| §5.8 | Match setup can put players in teams. | Other file: `F3-parameters-match-setup.md` states the setup, match setup and the teams of a match (F-SETUP.001, F-SETUP.002, F-SETUP.003, F-SETUP.004, F-SETUP.008, F-SETUP.035, F-SETUP.039, F-SETUP.040) |
| §5.8 | It accepts every division of the players into at | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.004, F-SETUP.008) |
| §5.8 | The players of a team start with the level | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.043) |
| §5.8 | During the match a player raises or lowers its | Other file: `S5-zone-victory.md` states the orders by which a player raises or lowers a cooperation level |
| §5.8 | A raise comes into force when the other player | Other file: `S5-zone-victory.md` states the orders by which a player raises or lowers a cooperation level |
| §5.8 | A lowering comes into force at once, and both | Other file: `S5-zone-victory.md` states the orders by which a player raises or lowers a cooperation level |
| §5.8 | A raise is refused if it would leave no | Other file: `S5-zone-victory.md` states the orders by which a player raises or lowers a cooperation level |
| §5.8 | A teammate of a player is every player with | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.009) |
| §5.8 | Every other player is its enemy. | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.009) |
| §5.8 | The team of a player is the player and | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.009) |
| §5.8 | Teammates share sight (§10.6), cannot harm each other, pass each | Other file: `U5-sight-fog.md` states the shared sight of teammates; the rule files of combat, of movement and of victory state the other three effects and read F-SETUP.009 |
| §5.8 | Each teammate keeps its own zone of control, economy and | Other file: `S5-zone-victory.md` states that each teammate keeps its own zone of control |
| §5.8 | "Cannot harm each other" covers attacks; ground that a teammate | Other file: `U4-combat.md` states what teammates cannot do to each other |
| §5.8 | With alliance in force, neither player can build in | Other file: `S5-zone-victory.md` states where a teammate can build |
| §5.8 | With shared ground in force, each can build in | Other file: `S5-zone-victory.md` states where a teammate can build |
| §5.8 | When the level between two players falls to war, | Other file: `S5-zone-victory.md` states what follows when a cooperation level falls to war |
| §5.8 | A building that stands in an enemy's zone keeps | Other file: `S5-zone-victory.md` states what follows when a cooperation level falls to war |
| §5.8 | The cooperation levels are part of the reversible state | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.043) |
| §5.8 | Consequence: shared ground lets two bases grow into one, | Explanation: a consequence of the rules of building in the zone of a teammate |
| §5.8 | Each player starts with 3 workers (provisional) and nothing else: | Other file: `G1-gliders-anti-air.md` states the start of each player with workers on a glider |
| §5.8 | The 3 workers arrive together on one glider that enters | Other file: `G1-gliders-anti-air.md` states the starting glider |
| §5.8 | The map sets one entry point per player on its | Other file: `W7-map-generation.md` states the entry points of a map |
| §5.8 | Each entry point is as far from its nearest neighbour | Other file: `W7-map-generation.md` states the distance between entry points |
| §5.8 | Every glider enters heading into the map. | Other file: `G1-gliders-anti-air.md` states the heading of a starting glider |
| §5.8 | The player steers the glider to choose a site and | Other file: `S5-zone-victory.md` states the founding of the first city center |
| §5.8 | Each player's first city center costs nothing. | Other file: `S5-zone-victory.md` states the cost of the first city center |
| §5.8 | The cost of a city center after the first and | Other file: `S5-zone-victory.md` states the cost of every later city center |
| §5.8 | The glider stays where it landed as an ordinary glider | Other file: `G1-gliders-anti-air.md` states what the starting glider is after it has landed |
| §5.8 | A player may surrender. | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.023) |
| §5.8 | Match setup chooses what a surrender does (`Q-F3-019`). | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.001, F-SETUP.042) |
| §5.8 | With the choice "neutral", which holds unless it is | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.023) |
| §5.8 | With the choice "computer", a computer player takes over | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.023, F-SETUP.044) |
| §5.8 | A rewind to a moment before a surrender restores | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.023, F-SETUP.044) |
| §5.8 | If the person has left the server by then, | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.045); N-SERVER.021 of this file states the end of a connection |
| §5.8 | In a match with more than one human player, each | Other file: `F3-parameters-match-setup.md` states the pauses of a match and the direct request `resume`; N-SERVER.011 and N-SERVER.012 of this file state how a request reaches the server (F-SETUP.007, F-SETUP.024, F-SETUP.025, F-SETUP.026, F-SETUP.027, F-SETUP.028, F-SETUP.029, F-SETUP.030, F-SETUP.033, F-SETUP.036) |
| §5.8 | An eliminated player cannot pause. | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.024) |
| §5.8 | A pause ends at the first of these moments: | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.029, F-SETUP.033) |
| §5.8 | When no such other player exists, the pause ends | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.029, F-SETUP.033) |
| §5.8 | No other player ends a pause. | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.029, F-SETUP.033) |
| §5.8 | A surrender that a player orders during a pause | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.029, F-SETUP.030, F-SETUP.049) |
| §5.8 | In a match with exactly one human player, that | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.026, F-SETUP.029, F-SETUP.033, F-SETUP.046) |
| §5.8 | A pause that is ordered while the match is | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.046) |
| §5.8 | One player can queue several of its pauses (`Q-F3-021`). | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.046) |
| §5.8 | When the running pause ends, the first queued pause | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.049) |
| §5.8 | A queued pause of a player that is eliminated | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.049) |
| §5.8 | During a pause the server refuses every order. | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.030) |
| §5.8 | The players can look at the map, send messages, | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.030, F-SETUP.032, F-SETUP.033, F-SETUP.034, F-SETUP.046, F-SETUP.048) |
| §5.8 | Match setup offers the match rule "orders during a | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.001, F-SETUP.030, F-SETUP.042) |
| §5.8 | When a pause and a rewind are ordered for | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.028, F-SETUP.049) |
| §5.8 | No pause follows the rewind. | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.027, F-SETUP.028) |
| §5.8 | During a pause that stands before a rewind, every | Other file: `N2-player-views.md` states the notice that a rewind follows a pause |
| §5.8 | A pause is the one order that a player | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.047) |
| §5.8 | The pauses a player has used are not restored | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.026) |
| §5.8 | Players can send text messages to all players or to | N-PROTO.007, N-SERVER.011 |
| §5.8 | An eliminated player sends and receives messages like every | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.034) |
| §5.8 | A player can block another player: from then on | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.048) |
| §5.8 | The blocked player is not told (`Q-F3-018`). | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.048) |
| §5.8 | Match setup chooses whether a match recording keeps no | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.001, F-SETUP.038, F-SETUP.042) |
| §5.8 | Match setup offers a match speed that scales every economic | Other file: `F3-parameters-match-setup.md` states the match speed and the timers that it scales (F-SETUP.013, F-SETUP.018, F-SETUP.019, F-SETUP.020, F-SETUP.021) |
| §5.8 | The default speed uses the timings in this document, which | Other file: `F3-parameters-match-setup.md` states the first match speed (F-SETUP.014) |
| §5.8 | Faster speeds divide those timers by a fixed factor. | Other file: `F3-parameters-match-setup.md` states the division of a timer by the factor of the match speed (F-SETUP.019, F-SETUP.021) |
| §5.8 | Match setup offers four speeds, with factors 1×, 1.5×, 2× | Other file: `F3-parameters-match-setup.md` states the four match speeds and their factors (F-SETUP.001, F-SETUP.014, F-SETUP.015) |
| §5.8 | Combat, the strike time and the time between hits | Other file: `F3-parameters-match-setup.md` states this sentence as a rule (F-SETUP.022) |
| §5.8 | When a player is eliminated, that player's units stay on | Other file: `S5-zone-victory.md` states what happens to the units of an eliminated player |
| §5.8 | Spies convert them faster than other units; the factor is | Other file: `Y3-conversion.md` states the conversion of the units of an eliminated player |
| §5.8 | An eliminated player's buildings stay standing as neutral structures that | Other file: `S5-zone-victory.md` states the neutral buildings of an eliminated player |
| §5.8 | Any player can recycle one (§8.7) or convert it with | Other file: `Y3-conversion.md` states the conversion of a neutral building |
| §5.8 | Converting a neutral building takes the time of a building | Other file: `Y3-conversion.md` states the time of that conversion |
| §5.8 | Stored resources and gliders stay inside a building and pass | Other file: `Y3-conversion.md` states what passes to the player who converts |
| §5.8 | A player who converts a neutral city center or time | Other file: `S5-zone-victory.md` states the zone of a converted city center or time tower |
| §5.8 | The time tower that eliminates a player, built on the | Other file: `S5-zone-victory.md` states the time tower on the ruins |
| §5.8 | Consequence: city centers and time towers are the structures a | Other file: `S5-zone-victory.md` states which structures a player has to defend |
| §5.8 | Destroying them all opens the enemy's land to building, and | Other file: `S5-zone-victory.md` states what follows when all of them are destroyed |
| §5.8 | Mining all the crystals of the ruins takes as | Other file: `S5-zone-victory.md` states the time tower on the ruins and the mining of the ruins |
| §5.8 | Mutants (§10.10) never strike enemy city centers, and strike an | Other file: `U8-mutants-healing.md` states what a mutant strikes |
| §19.3 | The repository holds one Rust workspace and one Godot project: | Other file: `A1-automated-build.md` states the parts of the repository that the automated build builds (A-CI.004) and the dependencies among them that it checks (A-CI.032) |
| §19.3 | `crates/sim` Rust library, no standard library | N-PROTO.001 |
| §19.3 | `crates/protocol` Rust library, no standard library | N-PROTO.001, N-PROTO.002, N-PROTO.003, N-PROTO.004, N-PROTO.005, N-PROTO.006, N-PROTO.008, N-PROTO.009, N-PROTO.010, N-PROTO.011, N-PROTO.012 |
| §19.3 | `crates/server` Rust program | N-SERVER.001, N-SERVER.002, N-SERVER.003, N-SERVER.004, N-SERVER.005, N-SERVER.006, N-SERVER.007, N-SERVER.008, N-SERVER.009, N-SERVER.010, N-SERVER.011, N-SERVER.012, N-SERVER.013, N-SERVER.014, N-SERVER.016, N-SERVER.017, N-SERVER.020, N-SERVER.021, N-SERVER.022, N-SERVER.023, N-SERVER.024 |
| §19.3 | `crates/godot-bridge` Rust library loaded by Godot | N-BRIDGE.001, N-BRIDGE.002, N-BRIDGE.003, N-BRIDGE.004, N-BRIDGE.005, N-BRIDGE.008, N-BRIDGE.009 |
| §19.3 | `crates/sim-ffi` Rust library with a C interface | N-FFI.001, N-FFI.002, N-FFI.004, N-FFI.005, N-FFI.006, N-FFI.007, N-FFI.008, N-FFI.009, N-FFI.010, N-FFI.011 |
| §19.3 | `godot/` Godot project | N-BRIDGE.001, N-BRIDGE.005, N-BRIDGE.007 |
| §19.3 | The simulation needs no standard library. | N-PROTO.001 |
| §19.3 | Rust's standard library is the part of Rust that calls | Explanation: defines a term of the language Rust; no rule follows from it |
| §19.3 | `crates/sim` is written without it. | N-PROTO.001 |
| §19.3 | Rust calls such code `no_std`: it uses only the core | Explanation: names the kind of code; the rule is N-PROTO.001 |
| §19.3 | This costs little, because a deterministic simulation must not read | Other file: `F1-numbers-time-jobs.md` states that the rules read no clock, no random source of the operating system and no file (F-TICK.031) |
| §19.3 | The library gets each of the four things it would otherwise | Explanation: introduces the list of four items that follows |
| §19.3 | Memory: the program that embeds the library supplies the allocator. | N-SERVER.018, N-FFI.003 |
| §19.3 | Time: the simulation counts ticks (§19.4) and never reads a clock. | Other file: `F1-numbers-time-jobs.md` states the tick and the game time (F-TICK.001, F-TICK.002) |
| §19.3 | Randomness: a seeded random generator whose state is part of | Other file: `F1-numbers-time-jobs.md` states the seeded random generator and its state value `random.state` (F-TICK.024); N-SERVER.007 of this file forms the seed |
| §19.3 | The server forms the seed by chance when a | N-SERVER.007, N-SERVER.019 |
| §19.3 | A match between computer players and a test name | N-SERVER.007 |
| §19.3 | Parallel work: the simulation splits a tick's work into independent jobs | N-SERVER.018, N-FFI.003 |
| §19.3 | Consequence: `crates/sim` compiles for any processor that Rust's compiler supports | Explanation: follows from N-PROTO.001; N-FFI.001 states the build for a processor with no operating system |
| §19.3 | Godot scripts hold no rules. | N-BRIDGE.007 |
| §19.3 | GDScript, Godot's own scripting language, is used for scene logic: | Explanation: describes what the scripts of the Godot project do; N-BRIDGE.007 states what they cannot reach |
| §19.3 | Any number that decides an outcome — a range, a cost, | N-BRIDGE.007 |
| §19.3 | Consequence: a balance change is a change to Rust code and | Explanation: follows from N-BRIDGE.007 |
| §19.6 | The server is the only authority (§19.1). | N-SERVER.001 |
| §19.6 | Each client sends commands and receives a view: the part | N-PROTO.004, N-PROTO.008, N-SERVER.009, N-SERVER.014 |
| §19.6 | A client never receives the full world. | N-SERVER.015, N-SERVER.019 |
| §19.6 | Consequence: a modified client cannot reveal hidden units, soldiers inside | Explanation: follows from N-SERVER.015 |
| §19.6 | A design where each client runs the full simulation from | Explanation: gives the reason for N-SERVER.001 and N-SERVER.015 by naming the design that is not used |
| §19.6 | The client does not predict outcomes ahead of the server. | N-BRIDGE.004 |
| §19.6 | It draws the last two views it received and moves | N-BRIDGE.005, N-BRIDGE.006, N-BRIDGE.004, N-SERVER.013 |
| §19.6 | In a real-time strategy game, a delay of about 0.1 | Explanation: gives the reason why the delay of N-BRIDGE.004 is accepted; no program reads the number |
| §19.6 | Single-player and local matches run the same server inside the | N-SERVER.001, N-SERVER.002, N-BRIDGE.002 |
| §19.6 | The network library and the online platform services (matchmaking, accounts) | Other file: `N3-network-online-services.md` states the network transport, the network library and the online services |
| §19.8 | Windows, macOS, Linux Godot export with `godot-bridge` | N-BRIDGE.001 |
| §19.8 | PlayStation, Xbox, Switch Port by a Godot console porting | Explanation: names a port that a porting company makes under a licence; N-FFI.001 states what the repository keeps ready for it |
| §19.8 | Web, Android, iOS — Not targets. | Explanation: names the platforms for which nothing is built; N-BRIDGE.001 and N-FFI.001 list every build |
| §19.8 | godot-rust support there is experimental. | Explanation: gives the reason for the row |
| §19.8 | Consoles. Console development tools are confidential, so whether godot-rust | Explanation: states what cannot be checked without a licence; no program does anything for it |
| §19.8 | The two possible obstacles and their answers: | Explanation: introduces the list of two items that follows |
| §19.8 | Rust's standard library may not exist for a console. | Explanation: names the obstacle that N-PROTO.001 and N-FFI.001 answer |
| §19.8 | `crates/sim` does not use it (§19.3). | N-PROTO.001 |
| §19.8 | It needs only Rust's compiler to produce code for the | N-FFI.001 |
| §19.8 | The networking in `crates/server` does use the standard library and | N-SERVER.002 |
| §19.8 | A console may not load libraries at runtime, and godot-rust | Explanation: names the obstacle that N-FFI.001 answers; N-BRIDGE.001 states that Godot loads the bridge at runtime |
| §19.8 | The answer is `crates/sim-ffi`: it is compiled into a static | N-FFI.001, N-FFI.002 |
| §19.8 | A module is compiled into the engine itself, and console | Explanation: describes how a porting company builds Godot; the repository holds no module |
| §19.8 | Two checks remain that only a licensed porting company can | Explanation: names work of a console port, which is no part of the repository |
| §19.8 | If Rust proved impossible on one console, only `crates/sim` would | Explanation: follows from N-PROTO.001, N-SERVER.001 and N-BRIDGE.007: no other part holds a rule of the game |
| §19.8 | Web, Android and iOS remain possible later by the same | Explanation: names a later possibility; nothing is built for these platforms |

## 4. State

This file stores no value.

## 5. Rules

### N-PROTO.001

The libraries `crates/sim` and `crates/protocol` are written without the standard library of Rust: the source text of each declares `no_std`, each depends only on libraries that declare the same, and `crates/protocol` depends on `crates/sim` and on no other part of the repository. The checks are those of A-CI.021 and A-CI.032.

Origin: GDD §19.3

### N-PROTO.009

The library `crates/protocol` holds the kinds of protocol message (N-PROTO.002) and the functions that encode and decode a value and a protocol message (N-PROTO.003, N-PROTO.004, N-PROTO.005, N-PROTO.008). The library `crates/sim` encodes and decodes nothing: it holds the command registry (N-PROTO.006) and the event registry (N-PROTO.012), and it hands out a setup value, an argument of a command, the content of an event, a state entry and the fields of a view as values of the five value types of N-PROTO.003 and not as bytes. The library `crates/sim-ffi`, which depends on `crates/sim` alone (N-FFI.001), holds functions of its own that encode and decode a value as N-PROTO.003 states and that fail in the cases of the parts (b) to (g) and (i) of N-PROTO.005; it uses them for the byte sequences of N-FFI.004, N-FFI.005, N-FFI.007, N-FFI.008 and N-FFI.009. Part (i) does not hold where `ut_snapshot_restore` decodes its byte sequence (N-FFI.009): a list of that byte sequence has the depth that the form of its state value gives (N-FFI.007, part (e) of N-FFI.009), also where that depth is above param:protocol.list.depth_max, so that the depth of the form of a state value does not let `ut_snapshot_restore` reject bytes that `ut_snapshot_save` gave. Part (i) holds for every other byte sequence that a function of `crates/sim-ffi` decodes. The functions of the two libraries give the same bytes for the same value and fail for the same bytes. `crates/server` and `crates/godot-bridge` call the functions of `crates/protocol`, and no other part of the repository encodes or decodes a value or a protocol message.

Origin: GDD §19.3

### N-PROTO.002

A protocol message is one byte sequence that a client and a server exchange. There are exactly these kinds of protocol message, and the kind number of a kind is its position in this list, counted from 0: `hello`, `setup`, `command`, `request`, `welcome`, `refused`, `view`, `event`, `match_removed`. A client sends the kinds `hello`, `setup`, `command` and `request`, and a server sends the other kinds. A transport (N-SERVER.002) hands over each protocol message whole, and the protocol messages of one connection in the order in which they were sent.

Origin: GDD §19.3

### N-PROTO.003

A value is encoded as bytes in one of these ways. (a) A whole number (F-FIX.001) is encoded as param:sim.number.bit_count bits in bytes of eight bits each: the number in two's complement, the byte with the lowest bits first. (b) A fixed-point number is encoded as its raw value (F-FIX.002), as part (a) states. (c) A value that is true or false is encoded as one byte, which holds 1 for true and 0 for false. (d) A text is encoded as the count of its bytes, as part (a) states, followed by its bytes in the Unicode transformation format with units of eight bits. A name is a text. (e) A list is encoded as the count of its entries, as part (a) states, followed by its entries in their order, each as a tagged value. The depth of a list is 1 if the list is no entry of a list; otherwise it is the depth of the list that holds it, plus 1. (f) A tagged value is one byte that holds the type number of the value, followed by the value. The value types are `whole`, `fixed`, `truth`, `text` and `list`, for the parts (a) to (e) in this order, and the type number of a value type is its position in this list, counted from 0. (g) A row of named values is encoded as the count of the named values, as part (a) states, followed by the named values in their order; a named value is a name, as part (d) states, followed by a tagged value. Equal values have equal bytes. The build fails and produces no program if param:sim.number.bit_count is not a whole multiple of eight.

Origin: GDD §19.3

### N-PROTO.004

A protocol message is encoded as one byte that holds its kind number (N-PROTO.002), followed by the fields of its kind, in the order in which this rule and N-PROTO.008 name them, each encoded as N-PROTO.003 states. The fields of the kinds that a client sends are these. `hello`: the protocol version of the client, a whole number. `setup`: the setup values, a row of named values (N-PROTO.010); then the count of seats, a whole number; then the seats, each a whole number (N-SERVER.006). `command`: the rewind count that the client holds (N-BRIDGE.004), a whole number; then the name of the command, a text; then the arguments, a row of named values. `request`: the name of the direct request (F-SETUP.032), a text; then the arguments, a row of named values. A protocol message has the same bytes on every transport (N-SERVER.002).

Origin: GDD §19.3

### N-PROTO.010

In a row of named values that carries a setup, in a `setup` protocol message (N-PROTO.004) and in the byte sequence of `ut_match_create` (N-FFI.004), each setup value of F-SETUP.001 stands under its name with one value type. `player_count`, `map_width`, `map_height`, `map_number` and `seed` are `whole` values. `player_kinds` is a `list` value whose entries are `text` values, and `teams` is a `list` value whose entries are `whole` values. `map_kind`, `match_speed`, `pause_orders`, `recorded_messages` and `surrendered_player` are `text` values. `parameter_changes` is a `list` value in which each entry is one pair: a `list` value of exactly two `text` values, first the identifier of the entry of the parameter file and then the decimal text (F-PARAM.005). Each of these is a value that F-SETUP.001 does not allow, so that match setup rejects the setup in act (a) of F-SETUP.002 (F-SETUP.003): a value of another value type under one of these names, a `fixed` value in the place of a `whole` value included; a list with an entry of another value type; and a pair with another count of entries. A name of F-SETUP.001 is the text of a `text` value, and two names are equal if their bytes are equal.

Origin: GDD §19.3

### N-PROTO.008

The fields of the kinds of protocol message that a server sends are these, encoded as N-PROTO.004 states. `welcome`: the connection number, a whole number. `refused`: the reason, a text that is `version` or `match_exists`. `view`: the fields of a view, which are the tick number, the rewind count and the player number, each a whole number; then the count of events, a whole number, followed by the events in their order; then the count of view entries, a whole number, followed by the view entries. `event`: one event. `match_removed`: no field. An event is encoded as its name, a text, followed by its content, a row of named values under the names, in the order and with the value types that the event registry holds for the event (N-PROTO.012). The form of a view entry is stated by `N2-player-views.md`; a program that holds no rule of that file sends the count 0 and no view entry.

Origin: GDD §19.3

### N-PROTO.005

Decoding a byte sequence gives a protocol message, or it fails. It fails in each of these cases and in no other. (a) The byte sequence is empty, or its first byte holds a number that is no kind number. (b) The byte sequence ends before the last field of the kind ends, or bytes follow the last field. (c) The bits of a whole number are the bits of the number that lies 1 below the smallest whole number. (d) A count is below 0 or above the count of bytes that follow it in the byte sequence. (e) The byte of a value that is true or false holds a number above 1. (f) The bytes of a text are not in the format that part (d) of N-PROTO.003 names; this holds also for bytes that write a code point with more bytes than the format needs for it, for bytes that write a code point which Unicode reserves for the halves of a pair of units of sixteen bits, and for bytes that write a number above the largest code point of Unicode. (g) The first byte of a tagged value holds a number that is no type number. (h) A client sent the byte sequence, and it holds more than param:protocol.message.client_byte_count_max bytes; such a byte sequence is not read further. (i) A list has a depth above param:protocol.list.depth_max (part (e) of N-PROTO.003). Decoding the bytes that encoding gave for a protocol message returns that protocol message with the same kind, the same fields, the same names and the same value types, unless one of the parts (h) and (i) holds for these bytes. The rule needs the two parameters as whole numbers (F-FIX.021); with a param:protocol.message.client_byte_count_max below 1, decoding fails for every byte sequence of a client, and with a param:protocol.list.depth_max below 1, it fails for every byte sequence that holds a list.

Origin: GDD §19.3

### N-PROTO.006

The library `crates/sim` holds a command registry: one entry for each kind of command that the simulation applies, with the name of the command and its arguments in their order, each argument with its name and its value type (N-PROTO.003), and for a `list` argument with the value type of its entries (N-PROTO.011). The build reads the section "Commands and events" of every rule file in the directory `spec` of the repository: from each heading that starts with `Command:` the name of the command, and from the line `Arguments:` below it the arguments in their order. If the text after `Arguments:`, without the spaces at its start and at its end, is exactly `none`, the line names no argument. Otherwise the line names one argument for each opening bracket that lies inside no other bracket: the name of the argument is the run of small letters, digits and underscores that ends directly before the one space before that bracket, and the words inside the bracket give its value type (N-PROTO.011). The build fails and produces no program if an entry of the command registry has a name that no such heading holds, or if its arguments differ from the arguments of that line in their count, in the name at a position or in the value type at a position. A heading whose name has no entry does not stop the build: the program then holds no command of that name. A probe command of a test build (A-CI.041) is an entry that no heading holds, and the check leaves it out. A direct request (F-SETUP.032) has no entry.

Origin: GDD §19.3

### N-PROTO.011

The value type of an argument of a command and of a content value of an event follows from the first words inside its bracket in the line `Arguments:` or `Content:` of its rule file. The words `whole number`, `tick number`, `player number`, `count` and `identifier` give `whole`. The words `fixed-point number` give `fixed`. The words `true or false` give `truth`. The words `name`, `the name`, `text` and `the text` give `text`. The words `list of` give `list`, and the words that follow them give the value type of every entry of the list in the same way. The identifier of a thing is carried as its whole number (F-STATE.010), and a name as its text. The build fails and produces no program if a bracket of a line `Arguments:` or `Content:` of a rule file starts with none of these words. The list that the first words `list of` of a bracket give has the depth 1, because an argument and a content value are no entry of a list (N-PROTO.003), and each `list of` among the words that follow gives a list whose depth is higher by 1. The build also fails and produces no program if the words of a bracket give a list of a depth above param:protocol.list.depth_max, or if an entry of the command registry or of the event registry holds the value type of a list of such a depth; the second check holds also for a probe command (N-PROTO.006) and for a probe event (N-PROTO.012), which no heading holds. A program therefore holds no command and no event whose bytes part (i) of N-PROTO.005 lets no receiver decode. The rule needs the parameter as a whole number (F-FIX.021); with a value below 1, the build fails for every bracket and for every entry that gives a list.

Origin: GDD §19.3

### N-PROTO.012

The library `crates/sim` holds an event registry: one entry for each event that a rule reports, with the name of the event and its content values in their order, each with its name and its value type (N-PROTO.011). The build reads each heading that starts with `Event:` in the sections "Commands and events" of the rule files, and the line `Content:` below it, as N-PROTO.006 reads a heading `Command:` and its line `Arguments:`. The build fails and produces no program if an entry of the event registry has a name that no such heading holds, or if its content values differ from those of that line in their count, in the name at a position or in the value type at a position. A heading whose name has no entry does not stop the build. A probe event of a test build is an entry that no heading holds, and the check leaves it out.

Origin: GDD §19.3

### N-PROTO.007

The `text` of a direct request `message` (F-SETUP.034) has the form that F-SETUP.037 names if all of these hold: its tagged value has the value type `text`; the count of its characters is not below 1; and the count of its characters is not above param:message.text.character_count_max. A character is one code point of the text: a letter that is followed by a combining mark is two characters, and a code point that needs two units of sixteen bits in another format is one character. Every other value does not have the form. The rule needs param:message.text.character_count_max as a whole number (F-FIX.021); with a value below 1, no text has the form.

Origin: GDD §5.8
Question: Q-N1-001

### N-SERVER.001

The match server is the part `crates/server` of the repository: a library, and the headless server program (N-SERVER.023), which is built from that library and holds nothing else but its own start. The library holds the world state of a match, has the rules of the library `crates/sim` evaluated and is the only part that changes a state value of the match. A client holds no state value: it holds the protocol messages that the server sent to it. The headless server program and the in-process server of the bridge (N-BRIDGE.002) run this one library, built from the same source text. For the same setup and the same commands with the same stamps, player numbers and arrival numbers, both send the same bytes in every `view` protocol message.

Origin: GDD §19.6

### N-SERVER.002

The server reaches clients only through a transport: the part of a program that hands the server the byte sequences of each connection and takes from the server the byte sequences for each connection. A connection is one path between the server and one client. There are two transports. The in-process transport is part of `crates/godot-bridge` and has one connection, to the bridge of the same game process (N-BRIDGE.002). The network transport, the network library that it uses, the use of both transports by one server and the moments at which a connection of the network transport starts and ends are stated by `N3-network-online-services.md`; no other part of `crates/server` uses the networking of the standard library. The server program is started in one of the two ways of F-SETUP.036. (a) With clients: the headless server program on the network transport, or the in-process server on the in-process transport (N-BRIDGE.002). (b) Without clients: the headless server program computes a match file with no transport (N-SERVER.023), or the in-process server computes a match file for the bridge (N-BRIDGE.003). A server that is started without clients sends no protocol message and accepts none; N-SERVER.020 states the one exception, which is what the in-process server sends the bridge.

Origin: GDD §19.3

### N-SERVER.003

When the server handles a `hello` protocol message of a connection that is not welcomed, it answers on that connection with one protocol message. (a) If the protocol version of the `hello` differs from param:protocol.version.number, the answer is `refused` with the reason `version`. (b) Otherwise, if a match exists (F-SETUP.039), the answer is `refused` with the reason `match_exists`. (c) Otherwise the answer is `welcome` with the connection number, and the connection is welcomed from this moment until it ends. The connection number is the count of connections that the server program has welcomed before, since it was started; a connection number is never given a second time, also after its connection has ended (N-SERVER.021). A refused connection stays open and is not welcomed, and a later `hello` of it is handled by this rule again. A person whose connection ended during a match is allowed to come back to it (`Q-N1-003`): the connections that a server welcomes while a match exists, for such a person and for a person who watches a match, are stated by `A3-saving-recordings-spectators.md`, and this rule welcomes none of them. The server program holds the welcomed connections with their connection numbers outside the library `crates/sim`: they are no state value, no snapshot holds them, and neither a rewind nor the removal of a match (N-SERVER.017) changes them. The rule needs param:protocol.version.number as a whole number (F-FIX.021).

Origin: GDD §19.3
Question: Q-N1-003

### N-SERVER.004

The server rejects a byte sequence that a connection hands it in each of these cases. (a) Decoding fails (N-PROTO.005). (b) The protocol message is of a kind that a server sends (N-PROTO.002). (c) The connection is not welcomed, and the kind is not `hello`. (d) The connection is welcomed, and the kind is `hello`. For a rejected byte sequence the server sends no protocol message, stores nothing, reports no event and changes no state value, and the connection stays as it is. The server checks the cases at the moment at which it handles the byte sequence (N-SERVER.012).

Origin: GDD §19.6

### N-SERVER.005

The server accepts a `setup` protocol message only from the setup connection: the connection that has the smallest connection number among the connections that are welcomed at the moment at which the server handles the `setup`. For a `setup` of another welcomed connection, the server hands nothing to match setup, and the setup is rejected with the effects that F-SETUP.003 states for a setup that match setup rejects: no match starts from it, and the connection that sent it receives the event `setup_rejected` once (N-SERVER.016).

Origin: GDD §19.3
Question: Q-N1-002

### N-SERVER.006

A seat is the tie of one human player of a match to one connection. For a `setup` that N-SERVER.005 accepts, the server checks the seats before it forms the seed (N-SERVER.007). The count of human entries is the count of entries of the setup value `player_kinds` that are the text `human`; it is 0 if the row of named values holds no value of that name, holds several, or holds one that is no list. The check fails if the count of seats differs from the count of human entries, if a seat is not the connection number of a connection that is welcomed at this moment, or if two seats are equal. If the check fails, the server takes no byte from the random source, hands nothing to match setup, and the setup is rejected with the effects that F-SETUP.003 states for a setup that match setup rejects: no match starts from it, and the connection that sent it receives the event `setup_rejected` once (N-SERVER.016).

Origin: GDD §19.3

### N-SERVER.007

For a `setup` whose seats N-SERVER.006 accepts, the server makes these acts in this order. (a) If the row of named values holds a value under the name `seed`, the server hands nothing to match setup, and the setup is rejected with the effects that F-SETUP.003 states for a setup that match setup rejects: no match starts from it, and the connection that sent it receives the event `setup_rejected` once (N-SERVER.016); act (b) is then not made. (b) The server asks the random source of the operating system, which is the interface through which the operating system gives a program random bytes that are fit for cryptographic keys, once for as many bytes as the bytes of one whole number (N-PROTO.003). If the random source reports a failure or gives fewer bytes, the server asks no second time, and the setup is rejected with the same effects as in act (a). Otherwise the server reads the bytes as a number without sign with the first byte as the lowest bits, and forms the seed as the remainder of that number divided by two to the power (param:sim.number.bit_count minus 1). It adds the seed to the end of the row under the name `seed`, as a `whole` value, and hands the row to match setup as the setup (F-SETUP.001), at this moment (F-SETUP.002). The random source is read outside the library `crates/sim`. A setup of a match file names its seed, and this rule does not hold for it.

Origin: GDD §19.3

### N-SERVER.008

When match setup has ended for a setup of N-SERVER.007 without rejecting it, the server sets the seat table: the seat at the position k of the `setup`, counted from 0, ties its connection to the human player that has the position k among the human players in ascending order of their player numbers (F-SETUP.007). The connection that the seat table names for a player is the client of that player in the sense of F-TICK.033, F-TICK.006, F-SETUP.033 and F-SETUP.034. The server program holds the seat table outside the library `crates/sim`: it is no state value, no snapshot holds it, and a rewind does not change it. It does not change while the match exists, also when the connection of a seat ends (N-SERVER.021), and the removal of the match empties it (N-SERVER.017). Directly after the seat table is set, the server sends the first views (N-SERVER.014).

Origin: GDD §19.6

### N-SERVER.009

When the server receives a `command` protocol message (F-TICK.034, N-SERVER.012), it rejects the command in each of these cases. (a) The seat table names no player for the connection. (b) The command registry (N-PROTO.006) holds no entry under the name of the command. (c) The arguments differ from the arguments of that entry: in their count, in the name of the argument at a position, or in the value type of the argument at a position, which for a `list` argument includes the value type of every entry of the list (N-PROTO.006). For a rejected command the server does not add a command to `command.stored`, `command.arrival_count` does not change, the simulation applies nothing, and no state value changes. A command that neither this rule nor N-SERVER.010 rejects is a command of the client of the player that the seat table names, and the server receives it as F-TICK.033, F-TICK.006 and F-TICK.005 state; its content is the name and the values of the arguments. F-SETUP.030, F-SETUP.040 and part (a) of F-SNAP.021 reject a command at the same moment, each under its own condition. A command that one of these rules, this rule or N-SERVER.010 rejects is rejected, whichever of them is checked first, because each of them changes nothing.

Origin: GDD §19.6

### N-SERVER.010

When the server receives a `command` protocol message that N-SERVER.009 does not reject, it compares the rewind count of the protocol message with the count of pairs that `snapshot.rewinds` holds at this moment. If the two differ, the server rejects the command, with the effects that N-SERVER.009 states for a rejected command. A client holds the rewind count of the last view that it received (N-BRIDGE.004), so a command that a client sent before it received the first view after a rewind is rejected.

Origin: GDD §19.6

### N-SERVER.011

A `request` protocol message of a connection for which the seat table names a player is a direct request (F-SETUP.032) of that player: its name is the name of the protocol message, and its arguments are the named values of the protocol message. The server handles it at the moments that F-SETUP.032 and N-SERVER.012 state, and F-SETUP.037 states the direct requests that it rejects. For F-SETUP.037, an argument whose name stands more than once in the row is a further argument, and the `recipients` is the name `all` or the name `team` only if its tagged value has the value type `text`, and the `player` of a `block` or of an `unblock` (F-SETUP.048) is a player number only if its tagged value has the value type `whole`. The server rejects a `request` of a connection for which the seat table names no player, with the effects that F-SETUP.037 states for a rejected direct request.

Origin: GDD §19.6

### N-SERVER.012

After `step_snapshot` of a tick that is not a replayed tick has ended, the server makes these acts in this order, each completely before the next, before `step_commands` of the next tick starts. (a) It sends the views of the tick (N-SERVER.014). (b) The reading of F-SETUP.028. (c) It handles every waiting byte sequence that is no `command` protocol message of a welcomed connection, in the order in which they reached the server: a `request` (F-SETUP.032, N-SERVER.011), a `hello` (N-SERVER.003), a `setup` (N-SERVER.005), a byte sequence that N-SERVER.004 rejects and the report that a connection has ended (N-SERVER.021); such a byte sequence that reaches the server during this act is handled in this act, after the last waiting one. (d) While the match is paused (F-SETUP.028), it waits for the end of the pause and of every queued pause (F-SETUP.029, F-SETUP.049). (e) The reading of F-SNAP.009, with the rewind that it carries out, and then the act of F-SETUP.045. (f) It takes the waiting `command` protocol messages one after another, in the order in which they reached the server (F-TICK.034, F-SNAP.021, N-SERVER.009, N-SERVER.010); a `command` of a welcomed connection that reaches the server during this act is taken in this act, after the last waiting one. It then handles the byte sequences of the kinds of act (c) that wait, and then carries out a removal of the match that was ordered (N-SERVER.017). (g) It waits for the due time (N-SERVER.013). A byte sequence is a `command` of a welcomed connection if decoding it gives a `command` protocol message (N-PROTO.005) and the connection is welcomed at the moment at which it reaches the server. Such a `command` that reaches the server from the start of `step_commands` of a tick to the end of act (f) after that tick waits and is taken in act (f). Two kinds do not wait in this way. While the match is paused, in act (d) or during a rewind of act (e), the server treats a `command` at the moment at which it reaches the server, as F-SETUP.030 states; a command that F-SETUP.030 lets wait is taken in act (f). During the shown replay of a rewind (F-SNAP.014) the server treats a command `pause` as F-SETUP.047 states. A `command` that waited when the reading of act (b) found the match paused keeps waiting through the pause, and F-SETUP.030 does not reject it. Every other byte sequence waits in the times in which F-SETUP.032 lets a direct request wait, and the server handles it at the moment at which F-SETUP.032 has a waiting direct request handled; the handling in act (c) and the handling in act (f) are two of these moments. At every other moment, also during act (d), during act (g), before the first tick of a match and while no match exists, the server handles such a byte sequence at the moment at which it reaches the server. During the shown replay of a rewind in act (e), a server that is started with clients makes these acts after each replayed tick, in this order: it sends the views of the replayed tick (N-SERVER.014); it handles the waiting byte sequences of the kinds of act (c) and a waiting command `pause` (F-SETUP.047), and it waits for the end of a pause that this starts and of every queued pause (F-SETUP.049); and, if a further replayed tick follows, it waits for the due time (N-SERVER.013). A server that is started without clients makes none of these acts after a replayed tick and does not wait (F-SETUP.036). If a rewind that was carried out (F-SNAP.010) has no replayed tick, a server that is started with clients sends the views once when the rewind has ended. The server program holds the waiting byte sequences outside the library `crates/sim`: they are no state value, and no snapshot holds them.

Origin: GDD §19.3
Question: Q-F2-005
Question: Q-F3-015

### N-SERVER.013

A server that is started with clients holds a due time: a whole number of nanoseconds of the clock that F-SETUP.029 names. The tick duration of a match is the whole quotient (F-FIX.008) of one thousand million, which is the count of nanoseconds of one second, and param:sim.tick.rate; the server reads the parameter from the parameter set of the match (F-PARAM.004) when the seat table is set and keeps the quotient for the match. When the seat table of a match is set (N-SERVER.008), the due time becomes the reading of the clock plus the tick duration. Before `step_commands` of the first tick of the match starts, the server waits as in act (g). In act (g) of N-SERVER.012 the server waits until the reading of the clock is not below the due time; it does not wait if the reading is not below the due time already. Directly before `step_commands` of the next tick starts, the due time changes: if the reading of the clock minus the due time is above the tick duration, the due time becomes the reading plus the tick duration; otherwise the due time rises by the tick duration. During the shown replay of a rewind (N-SERVER.012), the server waits in the same way after each replayed tick that a further replayed tick follows, and the due time changes in the same way directly before `step_commands` of that further replayed tick starts, so that the replayed ticks follow each other at the pace of the other ticks. When a pause ends (F-SETUP.029), the due time becomes the reading of the clock at that moment, so that act (g) does not wait. The server program holds the due time outside the library `crates/sim`: it is no state value, no rule of the simulation reads it, and a rewind does not change it. A server that is started without clients holds no due time and does not wait in act (g) (F-SETUP.036, A-CI.043). The rule needs param:sim.tick.rate as a whole number (F-FIX.021); F-TICK.035 excludes a value below 1. A tick rate above one thousand million gives the tick duration 0: the due time then never lies above a reading of the clock, and the server does not wait in act (g).

Origin: GDD §19.6
Question: Q-F2-005

### N-SERVER.014

The server sends views at these moments: directly after the seat table is set (N-SERVER.008); in act (a) of N-SERVER.012 after every tick that is not a replayed tick; after every replayed tick of the shown replay of a rewind, if the server is started with clients; and once after a rewind that was carried out and has no replayed tick (N-SERVER.012). At each of these moments it sends one `view` protocol message to the connection of each seat, in ascending order of the player numbers of the seats; N-SERVER.021 states the seat whose connection has ended. The fields (N-PROTO.008) are: the tick number, which is `sim.tick` at this moment; the rewind count, which is the count of pairs that `snapshot.rewinds` holds at this moment; the player number of the seat; the events of the view event list of that player (N-SERVER.016), in the order of the list; and the view entries that `N2-player-views.md` states for that player. The server sends no view while the match is paused, and a server that is started without clients sends none for a replayed tick. The view of act (a) after a tick in which a rewind was ordered holds the tick number and the events of that tick and the rewind count before the rewind. Each view of the rewind holds the rewind count that F-SNAP.018 has raised for the rewind, and the last of them holds the tick number to which the rewind went. `N2-player-views.md` states the view entry by which a client learns that a view is the view of a replayed tick.

Origin: GDD §19.6
Question: Q-F2-005

### N-SERVER.015

A protocol message that the server sends to a connection holds nothing of the world state except what the fields of N-PROTO.008 name: the tick number, the rewind count, the player number, the events that were reported to the view of the player of that connection, and the view entries that `N2-player-views.md` states for that player. The server sends no snapshot, no command of `command.stored` or of `snapshot.discarded_commands`, no state entry as such, and no event that was reported to the view of another player. A connection for which the seat table names no player receives no `view` protocol message.

Origin: GDD §19.6

### N-SERVER.016

An event that a rule reports to the view reaches clients in one of two ways. The players of the event are the player that the report names, or, for an event that is reported to the view with no player named, every player of the match in ascending order of the player numbers. (a) An event that a rule reports in a step of a tick: the library `crates/sim` hands the event, with its players, to the embedding program through the event function, which is a function that the embedding program supplies when it creates the match. It hands over the events of a rule that is no parallel rule at the moment of the report, and the events of a parallel rule at the merge of F-JOBS.004, in the order of the merged list. The simulation keeps no event that it has handed over, so that no value of F-STATE.003 holds one. The server adds the event to the end of the view event list of each of its players that has a seat. The view event list of a player is a list that the server program holds outside the world state (N-SERVER.022): it is empty when the seat table is set; the sending of a view to the player (N-SERVER.014) empties it; and the simulation hands over the events of a replayed tick as those of every other tick (F-SNAP.022), so that the view of a replayed tick holds the events of that replayed tick. (b) An event that the server reports outside a step (F-SETUP.033, F-SETUP.034) is sent at the moment of the report, as one `event` protocol message for each of its players, to the connection of the seat of that player. An event for a player without a seat is not sent and, in case (a), not added; N-SERVER.020 states the one exception. The event `setup_rejected` (F-SETUP.003) is sent at the moment of the report, as one `event` protocol message, to the connection that sent the `setup`; N-SERVER.023 and N-BRIDGE.003 state how a program that handed the server a match file learns of the report.

Origin: GDD §19.3
Question: Q-F2-005

### N-SERVER.017

The server program removes a match when the program that holds the server orders the removal and when a rule has ended the match (N-SERVER.024), and at no other moment: the bridge orders it as N-BRIDGE.008 states, and the headless server program as N-SERVER.023 states. An order that is given from the start of `step_commands` of a tick to the end of act (f) of N-SERVER.012 after that tick, at a moment at which the match is not paused, waits and is carried out at the end of act (f); every other order is carried out at once. The removal makes these acts in this order: the match no longer exists (F-SETUP.039); the server drops the world state of the match, its parameter set, the seat table, the view event lists and the due time; and the server sends one `match_removed` protocol message to every welcomed connection, in ascending order of the connection numbers. The welcomed connections stay welcomed with their connection numbers. If no match exists, the order changes nothing, and no protocol message is sent.

Origin: GDD §19.3

### N-SERVER.018

The program that holds the server is the embedding program of the simulation (F-JOBS.005). The headless server program and the game process with the bridge supply the allocator of the operating system to the library `crates/sim`, as the global allocator of the program. They run the jobs of a parallel rule on a thread count that equals the count of processors that the operating system reports when the server is started, and on one thread if the operating system reports no count or a count below 1. The thread count does not change while the server runs.

Origin: GDD §19.3

### N-SERVER.019

While a match exists (F-SETUP.039), the server sends the setup value `seed`, the value of `setup.seed` and the value of `random.state` in no field of a protocol message, and no field is a number that a draw of F-TICK.024 gave. A rule that draws writes what it makes of the drawn number into a state value, and a client learns of a state value only what N-SERVER.015 allows. Two matches that differ in the seed alone, and in which no rule writes a value that depends on a draw into a state value, therefore receive the same bytes in every protocol message. This file sends the seed at no later moment; `A3-saving-recordings-spectators.md` states the match recording that holds it.

Origin: GDD §19.6

### N-SERVER.020

An in-process server that is started without clients (N-SERVER.002, N-BRIDGE.003) sends the bridge the `view` protocol messages of the player with the player number 0, although that player has no seat. It holds a view event list for that player as part (a) of N-SERVER.016 states for a player with a seat; the list is empty when match setup has ended. It sends the first view when match setup has ended without a rejection and the server has received or rejected every command of the list of the match file (A-CI.043), before the first tick is computed. It sends one view after every tick that is not a replayed tick, after the reading of F-SNAP.009 and the rewind that this reading carries out, and none for a replayed tick, so that the view after a rewind holds the events of the tick before the rewind and of the replayed ticks; after the tick at which A-CI.043 stops the server, it sends this view before it stops. The fields of each view are those that N-SERVER.014 states for a seat of the player 0, and the sending empties the view event list. When the removal of its match is carried out on an order of N-BRIDGE.008, it sends the bridge one `match_removed` protocol message. It sends no other protocol message. The headless server program that is started without clients holds no view event list and sends nothing.

Origin: GDD §19.3

### N-SERVER.021

When a transport reports that a connection has ended (N-SERVER.002), the server handles the report at the moment at which it would handle a `hello` that reached it at the same moment (N-SERVER.012), with these acts. (a) The connection is no longer welcomed, and the server drops every waiting byte sequence of that connection that it has not handled. (b) If the seat table names a player for the connection, the seat stays in the seat table and the player stays a player of the match: no state value changes except `match.departed`, which F-SETUP.045 sets for a player that has surrendered; the things of the player keep the orders that they have, and the server computes the ticks as before. (c) From this moment the server sends no protocol message to the connection: at each moment at which N-SERVER.014 sends views it sends none for this seat and empties the view event list of its player, and it sends this player no event of part (b) of N-SERVER.016. (d) If the match is paused at this moment, part (c) of F-SETUP.029 states the pause that the end of the connection ends, and F-SETUP.033 states the comparison that the server then makes for the agreement to end the pause; F-SETUP.049 states that a queued pause of the player is dropped at the moment at which it would start. A byte sequence that the server sent to the connection before it handled the report is dropped by the transport. This rule ends no match and eliminates no player; `A3-saving-recordings-spectators.md` states how the person comes back to the match and what the match does while the person is absent.

Origin: GDD §19.6
Question: Q-N1-003

### N-SERVER.022

The server program and the bridge keep these values from one tick to the next outside the library `crates/sim`, and no other: the way in which the server was started (N-SERVER.002); the welcomed connections with their connection numbers, and the count of connections welcomed before (N-SERVER.003); the seat table (N-SERVER.008); the waiting byte sequences (N-SERVER.012); an order of the removal of the match that waits (N-SERVER.017); the due time and the tick duration of the match (N-SERVER.013); the view event lists (N-SERVER.016, N-SERVER.020); the thread count (N-SERVER.018); whether the match is paused, which is true from the start of a pause (F-SETUP.028, F-SETUP.047) to the end of that pause and of every queued pause (F-SETUP.029, F-SETUP.049) and false at every other time, and the reading of the clock of the running pause (F-SETUP.029); the set of the players that have agreed to end the running pause (F-SETUP.033); the block set of each player (F-SETUP.048); the kept messages (F-SETUP.038); for a server that computes a match file, the tick count of the match file and the count of commands of its list that the server rejected (A-CI.043, N-SERVER.023, N-BRIDGE.003); and, in the bridge, whether the bridge holds a server and in which of the two ways that server was started (N-BRIDGE.002, N-BRIDGE.003, N-BRIDGE.004, N-BRIDGE.008), the byte sequences that the server has sent and that no frame has handled (N-BRIDGE.005), the previous view, the latest view and the stored reading (N-BRIDGE.005, N-BRIDGE.006), and the reading of the clock of the present frame and the tick duration of the bridge (N-BRIDGE.006). The library `crates/sim-ffi` keeps the caller table and the view event lists of its matches in the same way (N-FFI.004, N-FFI.008). None of these values is a state value: no section "State" lists it, the state registry (F-STATE.002) has no entry for it, no snapshot holds it, no rule of the simulation reads it, a rewind does not change it, and F-STATE.003, which limits the changeable values of the simulation, does not hold for it. The value of the list that tells whether the match is paused is not the state value `match.paused` of `F3-parameters-match-setup.md`, which the section "State" of that file lists: `match.paused` stays true after the last pause has ended, until F-SETUP.027 is evaluated in the next tick (F-SETUP.029), and the value of the server program is false from the end of the last pause; during a pause of F-SETUP.047, `match.paused` is false and the value of the server program is true. Where N-SERVER.012 or N-SERVER.014 names a match that is paused, it names the value of the server program.

Origin: GDD §19.3

### N-SERVER.023

The headless server program is started with no argument, or with the path of a match file as its one argument. (a) With no argument it is started with clients on the network transport; `N3-network-online-services.md` states its connections and the moment at which it ends, and directly before it ends it orders the removal of the match (N-SERVER.017). (b) With one argument it is started without clients and computes the match file as A-CI.043 states. When the server has stopped, the program writes one line to its standard output: the value of `sim.tick` at the stop and the count of commands of the list that the server rejected, each in decimal digits, with one space between them. It then orders the removal of the match and ends with the exit code 0. (c) The program writes nothing to its standard output and ends with the exit code 1 if it is started with more than one argument, if the match file cannot be read (A-CI.041), or if match setup rejects the setup of the match file (F-SETUP.003); in the last case the report `setup_rejected` reaches the program as the result of its call of the server. `A1-automated-build.md` states the record mode and the speed mode of the program (A-CI.016, A-CI.030); this rule states the start without a mode.

Origin: GDD §19.3

### N-SERVER.024

When a rule of `S5-zone-victory.md` has ended the match in a tick (F-SETUP.039), a server that is started with clients makes these acts after that tick, in this order. (a) Act (a) of N-SERVER.012, so that the views carry the events of that tick. (b) Act (b) of N-SERVER.012, the reading of F-SETUP.028. (c) It handles the waiting `request` byte sequences and the waiting reports that a connection has ended, as act (c) of N-SERVER.012 states for them, and leaves every other waiting byte sequence waiting. (d) Act (d) of N-SERVER.012: while the match is paused, it waits for the end of the pause and of every queued pause. (e) The reading of F-SNAP.009. For the place of a recorded act (F-SETUP.050), the acts (c), (d) and (e) of this rule count as the acts (c), (d) and (e) of N-SERVER.012. A pause that was ordered in the tick in which the match ended therefore runs before the reading of F-SNAP.009, as after every other tick. If that reading carries out no rewind, the server carries out the removal of the match as N-SERVER.017 states, directly after the reading. It then handles the waiting byte sequences as the acts (c) and (f) of N-SERVER.012 state, and it does not make act (g) of N-SERVER.012. It computes no further tick of that match. If the reading carries out a rewind, the server goes on with that rewind and the acts that follow it in act (e) of N-SERVER.012, and then with the acts (f) and (g), as after every other tick, and `S5-zone-victory.md` states whether the match has ended. For a server that is started without clients, A-CI.043 states the stop.

Origin: GDD §19.6
Question: Q-N1-004

### N-BRIDGE.001

The bridge is the library `crates/godot-bridge`. It is built with the library godot-rust as a library that Godot loads at runtime, for Windows, for macOS and for Linux, and the Godot project `godot/` names it in the file `godot/undermine_time.gdextension`. It depends on `crates/protocol`, on `crates/server` and on godot-rust (A-CI.032). It registers exactly two classes in Godot: `MatchBridge`, a node, and `MatchView`, an object that holds the fields of one view (N-PROTO.008). For a match on the in-process server, `MatchBridge` has exactly these methods: `start_local`, `start_match_file`, `send_command`, `send_request`, `end_match`, `latest_view`, `previous_view` and `draw_fraction`; and exactly these signals: `view_received` with one argument, the new `MatchView`; `event_received` with two arguments, the name of the event as a Godot `String` and its content as a Godot `Dictionary` (N-BRIDGE.009); `match_removed` with no argument; and `match_file_finished` with two arguments, each a Godot `int`. `N3-network-online-services.md` adds the methods and the signals with which a script connects the bridge to a server on the network transport, and no other rule file adds a method or a signal. `MatchView` has no method that changes it, and it has these values for reading: `tick_number`, `rewind_count` and `player_number`, each a Godot `int`; `events`, a Godot `Array` (N-BRIDGE.009); and `entries`, a Godot `Array` whose entries `N2-player-views.md` states. Each node `MatchBridge` holds a server, a connection and views of its own, and two nodes share none of them.

Origin: GDD §19.3

### N-BRIDGE.002

`start_local` has one argument: a dictionary of the setup values of F-SETUP.001 without `seed`, each under its name. The method first converts the dictionary as N-BRIDGE.004 states; if the conversion fails, or if the bridge holds a server that was started without clients (N-BRIDGE.003), it starts nothing, sends nothing and returns false. Otherwise, if the bridge holds no server, it starts the in-process server with clients (N-SERVER.002) on a thread of its own and sends a `hello` protocol message with param:protocol.version.number. It then sends one `setup` protocol message with the converted values, in the order of the dictionary, and with exactly one seat, the connection number 0, and returns true. The in-process transport has this one connection, so the server starts a match from the `setup` only if its `player_kinds` hold exactly one entry `human` (N-SERVER.006); a match of several human players is started on the network transport, as `N3-network-online-services.md` states. The in-process server is the server of N-SERVER.001, and every protocol message between it and the bridge passes the in-process transport as the bytes of N-PROTO.004 and N-PROTO.008. If the server rejects the setup, the scripts learn it from the event `setup_rejected` (N-BRIDGE.005).

Origin: GDD §19.6

### N-BRIDGE.003

`start_match_file` has one argument, the path of a match file (A-CI.041). If the bridge holds a server, or if the match file cannot be read (A-CI.041), the method starts nothing and returns false. Otherwise it starts the in-process server without clients (N-SERVER.002) on a thread of its own, which computes the match file as A-CI.043 states and sends the bridge what N-SERVER.020 states, and returns true. In the first frame (N-BRIDGE.005) after that server has stopped (A-CI.043), the bridge first handles the byte sequences that the server sent and then emits the signal `match_file_finished` once, with two whole numbers: the value of `sim.tick` at the stop, and the count of commands of the list that the server rejected. The bridge then holds no server and keeps the views that it holds. If match setup rejects the setup of the match file (F-SETUP.003), the server computes no tick and stops: in the first frame after that, the bridge emits `event_received` once, with the name `setup_rejected` and an empty `Dictionary`, and then `match_file_finished` with the numbers 0 and 0, and it then holds no server. If a script calls `end_match` before the server has stopped, N-BRIDGE.008 holds, and the bridge emits no `match_file_finished`.

Origin: GDD §19.3

### N-BRIDGE.004

`send_command` has two arguments: the name of a command, a text, and a dictionary of its arguments. `send_request` has the same two arguments for a direct request. Each converts the dictionary to a row of named values in the order of the dictionary. A Godot text is a value of the Godot type `String` or of the Godot type `StringName`. A key is the name and is a Godot text; a Godot `int` becomes a `whole` value, a Godot `bool` a `truth` value, a Godot text a `text` value, and a Godot `Array` a `list` value whose entries are converted in the same way. The conversion fails if a key is no Godot text, if an `int` is no whole number (F-FIX.001), if a value is of another Godot type, a `float` included, or if an `Array` has a depth above param:protocol.list.depth_max (N-PROTO.003, N-PROTO.005). If the conversion fails, or if the bridge holds no server that was started with clients, the method sends nothing and returns false. Otherwise it sends one `command` or one `request` protocol message and returns true. The rewind count of a `command` is the rewind count of the latest view (N-BRIDGE.005), and 0 if the bridge holds no view. The method changes no view that the bridge holds and hands the scripts nothing: the client predicts no outcome, and the scripts see the effect of a command first in the view of the tick of its stamp (F-TICK.033).

Origin: GDD §19.6

### N-BRIDGE.005

A frame of the bridge is one call that Godot makes of the method `_process` of the node `MatchBridge`, which Godot makes once for each picture that it draws; the physics step of Godot is no frame. In every frame, the bridge takes the byte sequences that the server has sent since the frame before, in the order in which the server sent them, and handles each completely before the next. For a `view`, the bridge makes a new `MatchView` from the fields, makes its latest view the previous view and the new one the latest view, stores the reading of the clock of this frame (N-BRIDGE.006) and emits `view_received` with the new view. For an `event`, it emits `event_received` with the name of the event and a `Dictionary` of its content (N-BRIDGE.009). For a `match_removed`, it emits `match_removed`. For a `welcome` and for a `refused`, it emits no signal. A byte sequence for which decoding fails (N-PROTO.005), or that is a protocol message of a kind that a client sends, is dropped: no signal is emitted, and the views that the bridge holds do not change. Each view and each event reaches the scripts exactly once.

Origin: GDD §19.3

### N-BRIDGE.006

The bridge holds at most two views, the previous view and the latest view (N-BRIDGE.005); `previous_view` and `latest_view` return them, or nothing where the bridge holds none. `draw_fraction` returns a ratio from 0 to 1 that tells a script where between the previous view and the latest view it draws. It returns 1 if the bridge holds fewer than two views, if the rewind counts of the two views differ, or if the tick number of the latest view is not the tick number of the previous view plus 1. Otherwise it returns the exact quotient of two counts of nanoseconds, replaced by 1 if it is above 1: the reading of the clock of the present frame minus the reading that was stored when the latest view was handed over, divided by the tick duration of the bridge. The tick duration of the bridge is the whole quotient (F-FIX.008) of one thousand million and the base value of param:sim.tick.rate with which the bridge was built (F-PARAM.004), because a client holds no parameter set of a match; if it is 0, `draw_fraction` returns 1. The clock is a clock of the operating system that never goes backwards, read once at the start of each frame. The ratio is handed to the script as the Godot floating-point number with the smallest distance from it. The views, the stored reading and the ratio are values of the game process outside the library `crates/sim`: they are no state values, and no rule of the simulation reads them.

Origin: GDD §19.6

### N-BRIDGE.007

A script of the Godot project reaches a match only through the methods and the signals of `MatchBridge` (N-BRIDGE.001). No method returns a state value, a parameter or a snapshot: a number of the match reaches a script only as a field of a `MatchView` or as the content of an event. No call of a script changes a state value: `send_command` and `send_request` send a protocol message, and the server alone changes the world state (N-SERVER.001). The Godot project holds no copy of the parameter file, and the bridge hands no value of the parameter set of the match to a script.

Origin: GDD §19.3

### N-BRIDGE.008

`end_match` has no argument. If the bridge holds no server, the method does nothing. Otherwise it orders the removal of the match (N-SERVER.017) and waits until the removal has been carried out; for an order that is given while a tick is computed, this is the end of act (f) of N-SERVER.012 after that tick, or an earlier moment at which the match is paused. It then stops the in-process server and waits until the thread of the server has ended. Before it returns, it handles every byte sequence that the server sent and that it has not handled, as N-BRIDGE.005 states for a frame, so that the signals of these byte sequences are emitted inside the call, the signal `match_removed` among them if a match existed; it then drops the previous view and the latest view. When the method returns, the bridge holds no server and no view, and a call of `start_local` or of `start_match_file` starts a new server. The bridge makes the same call when Godot removes the node `MatchBridge` from the scene and when Godot ends the game process.

Origin: GDD §19.6

### N-BRIDGE.009

The bridge hands a value that the server sent to a script as a Godot value: a `whole` value as a Godot `int`; a `truth` value as a Godot `bool`; a `text` value as a Godot `String`; a `list` value as a Godot `Array` of its entries in their order, each converted in the same way; and a `fixed` value as the Godot `float` with the smallest distance from the number, and of two with the same distance as the one whose lowest bit is 0. A row of named values becomes a Godot `Dictionary` with one `String` key for each name, in the order of the row; where a name stands more than once, the key stands at the place of the first and holds the last value. The value `events` of a `MatchView` is an `Array` with one `Dictionary` for each event of the view, in the order of the view; each holds exactly the two keys `name`, with the name of the event, and `content`, with the content of the event as a `Dictionary`. An event inside a view emits no signal `event_received`.

Origin: GDD §19.3

### N-FFI.001

The C interface is the library `crates/sim-ffi`. It depends on `crates/sim` and on no other part of the repository (A-CI.032), it is written without the standard library of Rust (N-PROTO.001), and it is built as a static library together with one header file in the language C, `crates/sim-ffi/include/undermine_time.h`, which declares its functions and its types. In every run of the automated build, the Linux machine builds the library for its own target and for the target `aarch64-unknown-none`, and it compiles a C program that calls every function of N-FFI.002 and links it with the build for its own target. The run fails if one of the two builds, the compiling or the linking fails. No program of the game for Windows, for macOS or for Linux holds the library.

Origin: GDD §19.8

### N-FFI.002

The C interface has exactly these functions: `ut_protocol_version`, `ut_match_create`, `ut_match_destroy`, `ut_command_apply`, `ut_tick_step`, `ut_tick_number`, `ut_snapshot_save`, `ut_snapshot_restore` and `ut_view_read`. `ut_protocol_version` has no argument and returns param:protocol.version.number. A match of the C interface is reached through a match pointer, which `ut_match_create` returns. The calling program calls the functions of one match one after another and never two at the same time. A function that receives the null pointer as its match pointer changes nothing and returns its failure value; `ut_match_destroy` returns nothing. The failure value of a function is the value that it returns when it does not do what its rule states. A whole number and a count of bytes are passed in the C type `int64_t`, a status in the C type `int32_t`, and a byte sequence as a pointer to bytes with its count of bytes (N-FFI.010). The build of `crates/sim-ffi` fails and produces no library if param:sim.number.bit_count differs from the count of bits of the C type `int64_t`, which is sixty-four. A match of the C interface is not paused: no function makes the reading of F-SETUP.028.

Origin: GDD §19.3

### N-FFI.003

`ut_match_create` receives a caller table: three function pointers that the calling program supplies (N-FFI.010). `allocate` receives a count of bytes and an alignment and returns a pointer to that many bytes, or the null pointer. `release` receives a pointer that `allocate` returned, with the same count and the same alignment. `run_jobs` receives a count of jobs, a job function and a context pointer; it calls the job function once for each job number from 0 to the count minus 1, with the context pointer, on the threads and in the order that the calling program chooses, and returns when every call has ended (F-JOBS.005). The library defines the allocator of its build as two functions that call `allocate` and `release` of the caller table, and it depends on no library that takes memory in another way: it takes every byte of memory that it and the library `crates/sim` use for a match through `allocate` and gives it back through `release`, and it runs the jobs of every parallel rule through `run_jobs`. If `allocate` returns the null pointer in a function other than `ut_match_create`, the library calls `ut_abort` (N-FFI.010), which ends the program; the panic handler of the library calls the same function.

Origin: GDD §19.3

### N-FFI.004

`ut_match_create` receives a caller table (N-FFI.003) and a byte sequence that is a row of named values (N-PROTO.003): a setup with every setup value of F-SETUP.001, the `seed` included. It has match setup evaluated for this setup (F-SETUP.002) and returns the match pointer of the new match. It returns the null pointer, and gives back every byte that it took, if a function pointer of the caller table is the null pointer, if the byte sequence is not a row of named values with no byte after it, if match setup rejects the setup (N-PROTO.010, F-SETUP.003), or if `allocate` returns the null pointer. All matches of the C interface that exist at one moment use one caller table: the function also returns the null pointer if a match of the C interface exists and one of the three function pointers differs from the pointer of the same name with which that match was created. The library copies the three pointers and does not read the caller table after the call. Each match pointer is a match of its own, and F-SETUP.039 holds for each apart. `ut_match_destroy` receives a match pointer and removes the match: it gives back every byte of the match through `release`, and the calling program does not use the match pointer afterwards.

Origin: GDD §19.3

### N-FFI.005

`ut_command_apply` receives a match pointer, a player number and a byte sequence: the name of a command, a text, followed by its arguments, a row of named values (N-PROTO.003). These are the fields of a `command` protocol message without the rewind count (N-PROTO.004). The function stands in the place of the receiving of a command from the client of that player. It rejects the command and returns 1, its failure value, if the byte sequence does not have this form with no byte after it, if the player number is not a player number of the match, or in the cases (b) and (c) of N-SERVER.009; a rejected command changes no state value. Otherwise the command is received as F-TICK.033, F-TICK.006 and F-TICK.005 state, and the function returns 0. The calling program calls the function between two calls of `ut_tick_step`, which is between two ticks (F-TICK.034). N-SERVER.010 does not hold for the C interface, because the calling program stands in the place of the server.

Origin: GDD §19.3

### N-FFI.006

`ut_tick_step` receives a match pointer. It has one tick computed with the steps of F-TICK.009, then makes the reading of F-SNAP.009 with the rewind that this reading carries out, and returns the value that `sim.tick` has afterwards. For a match that a rule has ended (F-SETUP.039), `ut_tick_step` computes no tick, changes nothing and returns `sim.tick`. `ut_tick_number` receives a match pointer and returns `sim.tick` without changing a state value. The failure value of both is the whole number that lies 1 below 0.

Origin: GDD §19.3

### N-FFI.007

`ut_snapshot_save` receives a match pointer, a buffer and the capacity of the buffer in bytes. It forms the bytes of a full snapshot (F-SNAP.001) of the reversible state as it is at this moment: the tick number, a whole number; the count of state entries, a whole number; and the state entries in the order of F-SNAP.023, each as the three whole numbers of its key followed by its value as a tagged value (N-PROTO.003). A whole number is a `whole` value; a fixed-point number a `fixed` value; a value that is true or false a `truth` value; a name a `text` value; a collection a `list` value of its entries in the order in which F-STATE.007 walks it, with the key of an entry of an ordered map directly before the entry; an entry or a key of several parts a `list` value of its parts in the order in which its rule names them; and a number without sign of F-TICK.024 a `list` value of two whole numbers, which are its quotient by two to the power (param:sim.number.bit_count minus 1), rounded down, and the remainder of that division. The function returns the count of these bytes. It writes them into the buffer only if the capacity is not below that count, and it changes no state value. Its failure value is 0.

Origin: GDD §19.3

### N-FFI.009

`ut_snapshot_restore` receives a match pointer and a byte sequence. It accepts the byte sequence only if all of these hold. (a) The byte sequence has the form of N-FFI.007 with no byte after it. (b) The keys of its state entries stand in ascending order and no key stands more than once (F-SNAP.023). (c) The first number of every key is the position of a name of the state registry whose part is the reversible state (F-STATE.002). (d) The two numbers of the owner in every key name an owner of the kind that the state registry holds for that name: for the match, 0 and 0; for a player, a player number of the match and 0; for a cell, the row number and the column number of a cell of the map; for a thing, 0 as the second number and, as the first, an identifier below the value of the entry `state.next_identifier` of the byte sequence. (e) The value of every state entry has the value type and the parts that N-FFI.007 states for the state value of that name. (f) The byte sequence holds the state entries `sim.tick`, `random.state` and `state.next_identifier`, and the tick number at its start equals the value of its entry `sim.tick`. Part (i) of N-PROTO.005 does not hold for the byte sequence (N-PROTO.009): the function accepts a list at every depth that part (e) gives it. If the function accepts the byte sequence, it sets the reversible state to the state entries of the byte sequence, as F-SNAP.011 sets it to the state of a stored snapshot: every state entry of the byte sequence receives its value, and every state entry of the reversible state that the byte sequence lacks is removed. It then changes three values of the ledger, so that no later rewind restores a state of the time before the call: `snapshot.stored` becomes the list with one full snapshot (F-SNAP.001) of the restored state, whose tick number is the new value of `sim.tick`; `command.stored` loses every command whose stamp is above that tick number, and its other commands stay in their order; and `snapshot.rewind_pending` becomes false. It changes no other value of the ledger and returns 0. If the function does not accept the byte sequence, it changes nothing and returns 1, its failure value. The calling program calls the function between two calls of `ut_tick_step`.

Origin: GDD §19.3

### N-FFI.008

`ut_view_read` receives a match pointer, a player number, a buffer and the capacity of the buffer in bytes. It forms the fields of a view of that player (N-PROTO.008) with the values that N-SERVER.014 states, without the byte of the kind number, and with the events of the view event list of that player. The library `crates/sim-ffi` holds one view event list for each player of each of its matches, outside the library `crates/sim` (N-SERVER.022): it supplies the event function of part (a) of N-SERVER.016 and adds each event to the end of the list of each of the players of the event. A list is empty when the match is created; nothing is added to it in a replayed tick; no snapshot holds it; and `ut_snapshot_restore` does not change it. The function returns the count of the bytes of the fields. If the capacity is not below that count, it writes the bytes into the buffer and empties the view event list of that player; otherwise it writes nothing, and the list stays as it is. If the player number is not a player number of the match, the function changes nothing and returns 0, its failure value. N-SERVER.015 and N-SERVER.019 hold for these bytes.

Origin: GDD §19.3

### N-FFI.010

The header file `undermine_time.h` declares these types and functions, with these names and with the arguments in this order. `ut_match` is a structure whose members the header file does not declare, and a match pointer has the type `ut_match *`. `ut_job_function` is the type `void (*)(void *context, int64_t job_number)`. `ut_caller_table` is a structure with exactly three members, in this order: `void *(*allocate)(int64_t byte_count, int64_t alignment)`, `void (*release)(void *pointer, int64_t byte_count, int64_t alignment)` and `void (*run_jobs)(int64_t job_count, ut_job_function job, void *context)`. The functions of the library are: `int64_t ut_protocol_version(void)`; `ut_match *ut_match_create(const ut_caller_table *table, const uint8_t *setup, int64_t setup_byte_count)`; `void ut_match_destroy(ut_match *match)`; `int32_t ut_command_apply(ut_match *match, int64_t player_number, const uint8_t *command, int64_t command_byte_count)`; `int64_t ut_tick_step(ut_match *match)`; `int64_t ut_tick_number(const ut_match *match)`; `int64_t ut_snapshot_save(const ut_match *match, uint8_t *buffer, int64_t capacity)`; `int32_t ut_snapshot_restore(ut_match *match, const uint8_t *snapshot, int64_t snapshot_byte_count)`; and `int64_t ut_view_read(ut_match *match, int64_t player_number, uint8_t *buffer, int64_t capacity)`. A status is the value that `ut_command_apply` and `ut_snapshot_restore` return: 0 if the function did what its rule states, and 1, the failure value, if it changed nothing. The header file also declares one function that the calling program defines and the library calls: `void ut_abort(void)`, which does not return to the library.

Origin: GDD §19.3

### N-FFI.011

A function of the C interface changes nothing and returns its failure value if a count of bytes or a capacity that it receives is below 0, or if a pointer to the bytes of a byte sequence is the null pointer while the count of bytes is above 0. For `ut_match_create` the failure value is the null pointer. `ut_match_create` also returns the null pointer and changes nothing if the pointer to the caller table that it receives (N-FFI.010) is the null pointer: it then reads no caller table and calls no function of a caller table. `ut_snapshot_save` and `ut_view_read` treat a buffer that is the null pointer as a buffer of the capacity 0: they return the count of bytes needed, write nothing, and `ut_view_read` leaves the view event list as it is.

Origin: GDD §19.3

## 6. Parameters

- param:sim.number.bit_count
- param:sim.tick.rate
- param:protocol.version.number
- param:protocol.message.client_byte_count_max
- param:protocol.list.depth_max
- param:message.text.character_count_max

## 7. Commands and events

This file has no command and no event.

## 8. Interactions

| Rule | Kind | Other rule | State value |
|---|---|---|---|
| N-SERVER.010 | reads | F-SNAP.018 | `snapshot.rewinds` |
| N-SERVER.014 | reads | F-SNAP.018 | `snapshot.rewinds` |
| N-SERVER.014 | reads | F-TICK.001 | `sim.tick` |
| N-SERVER.023 | reads | F-TICK.001 | `sim.tick` |
| N-BRIDGE.003 | reads | F-TICK.001 | `sim.tick` |
| N-FFI.006 | reads | F-TICK.001 | `sim.tick` |
| N-FFI.007 | reads | F-TICK.001 | `sim.tick` |
| N-FFI.007 | reads | F-TICK.024 | `random.state` |
| N-FFI.007 | reads | F-STATE.010 | `state.next_identifier` |
| N-FFI.009 | changes | F-TICK.001 | `sim.tick` |
| N-FFI.009 | changes | F-TICK.024 | `random.state` |
| N-FFI.009 | changes | F-STATE.010 | `state.next_identifier` |
| N-FFI.009 | changes | F-TICK.005 | `command.stored` |
| N-FFI.009 | changes | F-SNAP.006 | `snapshot.stored` |
| N-FFI.009 | changes | F-SNAP.009 | `snapshot.rewind_pending` |

## 9. Tests

A probe and a test parameter file are those that section 9 of `F1-numbers-time-jobs.md` defines. The small test parameter file, a test build, the probe value `probe.value`, the probe commands of the kinds `add` and `order`, the base match and the names commands_stored, replayed_ticks, rewinds_carried_out, snapshots, state_entries, reversible_state_differences and the arrival counts are those that section 9 of `F2-state-snapshots.md` defines. The setup test parameter file, the foundation build, the base setup, the computer setup and the names matches_started, setup_rejected_events, state_differences, view_events, waits and build_failures are those that section 9 of `F3-parameters-match-setup.md` defines.

**The protocol build.** A protocol build is a foundation build that also holds the rules of this file. Every case is built as a protocol build with the setup test parameter file, unless the case states another build. No rule of `N2-player-views.md` exists, so every view holds the count 0 of view entries (N-PROTO.008). The command registry of a protocol build holds the probe commands `add`, `create` and `order`, each with the one argument `content` of the value type `whole`, beside the commands `pause` and `surrender`. It also holds the probe command `pair`, which exists in a protocol build only and stands in no match file: it has the three arguments `first` and `second`, each of the value type `whole`, and `items`, a `list` whose entries are `whole` values, and the simulation applies it as it applies an `add` whose `content` is the value of `first`.

**The test transport.** In a protocol build the server is started with clients on a transport that the test drives. The test opens connections; client c is the connection that the test opened as the c-th, counted from 0. The test hands the server a byte sequence as a client sent it, and it records every byte sequence that the server sends to each connection, in the order of the sending. A welcomed client has sent a `hello` with the protocol version of the build and has received its `welcome`. Unless a case says otherwise, a byte sequence reaches the server while no tick is computed, so that it is handled at once (N-SERVER.012). Where a case says that the test ends a connection, the test transport reports to the server that the connection has ended (N-SERVER.021).

**The client setup.** The client setup is a `setup` protocol message whose named values are the setup values of the base setup without `seed`, in the order in which F-SETUP.001 names them, with the seats that the case states. `player_count`, `map_width`, `map_height` and `map_number` are `whole` values; `player_kinds` is a `list` value of `text` values and `teams` a `list` value of `whole` values; `map_kind`, `match_speed`, `pause_orders`, `recorded_messages` and `surrendered_player` are `text` values; `parameter_changes` is a `list` value with no entry.

**The test random source.** In a test build the random source of N-SERVER.007 gives the bytes that the case states, in their order. Where a case states none, every byte that it gives is 0, so that the seed is 0. Where a case says that the test random source fails, it reports a failure and gives no byte.

**The test clock.** In a test build of this file, the clock of F-SETUP.029, the clock of N-SERVER.013 and the clock of N-BRIDGE.006 are one clock, the test clock. The test sets it to a reading in whole nanoseconds, and never to a reading below the reading before. No rule changes it. Section 9 of `F3-parameters-match-setup.md` states the same clock for the real time of a pause, counted from the start of the pause.

**The two-client match.** The clients 0 and 1 are welcomed, and client 0 sends the client setup with the seats 0, 1. Match setup starts the match, client 0 is the client of the player 0, and client 1 is the client of the player 1. The test clock stands at 0 when the seat table is set. To let the server compute one tick or one replayed tick, the test sets the test clock to the due time (N-SERVER.013); "after the tick n" names the moment at which the server waits in act (g) of N-SERVER.012 after the tick with the tick number n.

**Probe events.** A probe event has the name `probe_event` and the content `amount`, a whole number. A probe reports it to the view of the player that the case states, or, where the case says so, to the view with no player named. A second probe event has the name `probe_ratio_event` and the content `ratio`, a fixed-point number. The event registry of a protocol build holds both.

**Bridge cases.** The cases 30 to 37 and 55 run in Godot with no window, started as A-CI.028 starts it, with a script of the test that calls the methods of `MatchBridge` and records its signals. The bridge of these cases is built as a protocol build, and its clock (N-BRIDGE.006) and the clock of its server are the test clock. A frame is one call of the method `_process` of the node `MatchBridge` (N-BRIDGE.005); the test waits before a frame until the thread of the server waits. The local setup is a Godot dictionary of the setup values of the base setup without `seed`, in the order of F-SETUP.001, with the `player_kinds` human, computer. The local match is the match that a bridge without a server starts when a script calls `start_local` with the local setup; the script is the client of the player 0. The tests in code of these cases are written when the Godot project exists.

**C cases.** In the cases 38 to 46, 56, 57 and 60 a C program of the test calls the functions of the C interface. Its caller table (N-FFI.003) counts the bytes that `allocate` handed out and `release` took back, and the calls of the job function. Its function `ut_abort` (N-FFI.010) counts its calls and leaves the call of the library by a jump to the place of the test that made the call. The library is built as a protocol build. A match of these cases is created from the base setup, encoded as a row of named values with the `seed` 1234567 as a `whole` value after `map_number`.

**What a test counts.** A name that starts with bytes_of is the count of bytes of the named byte sequence, and a name that names a byte is the number that this byte holds; bytes are counted from the first. A name that starts with returned is the value that the named call returned, with true written as 1 and false as 0. A name that starts with decoded is 1 if decoding gives a protocol message and 0 if it fails. A name that starts with stored is the count of commands that the named `command` protocol message added to `command.stored`. A name that starts with started is 1 if a match exists after the named setup, as in `F3-parameters-match-setup.md`. views_of_client_c is the count of `view` protocol messages that client c has received, and protocol_messages_sent the count of byte sequences that the server sent during the action. A position is counted from 1.

### Case 1: the libraries without the standard library

- Rules: N-PROTO.001
- Start: a test repository in which no check fails. Second start: the source text of `crates/sim` names a function of the standard library. Third start: the source text of `crates/protocol` names a function of the standard library. Fourth start: the file `Cargo.toml` of `crates/protocol` names `crates/server` beside `crates/sim`
- Action: the two builds of A-CI.021 with each of the first three starts, and the check of A-CI.032 with the fourth start
- Expected: build_failures = 0; computed N1.py
- Expected: build_failures_with_standard_library_in_sim = 1; computed N1.py
- Expected: build_failures_with_standard_library_in_protocol = 1; computed N1.py
- Expected: dependency_check_failures_with_further_part = 1; computed N1.py

### Case 2: the kinds of protocol message

- Rules: N-PROTO.002
- Start: none
- Action: the program states the kind number of each kind and the count of kinds
- Expected: kind_number_of_hello = 0; computed N1.py
- Expected: kind_number_of_setup = 1; computed N1.py
- Expected: kind_number_of_command = 2; computed N1.py
- Expected: kind_number_of_request = 3; computed N1.py
- Expected: kind_number_of_welcome = 4; computed N1.py
- Expected: kind_number_of_refused = 5; computed N1.py
- Expected: kind_number_of_view = 6; computed N1.py
- Expected: kind_number_of_event = 7; computed N1.py
- Expected: kind_number_of_match_removed = 8; computed N1.py
- Expected: kinds = 9; computed N1.py

### Case 3: the bytes of values

- Rules: N-PROTO.003
- Start: the whole numbers 258 and −2, the largest and the smallest whole number; the fixed-point number 1.5 as a tagged value; the values true and false as tagged values; the text of the two characters a and ñ, which has 3 bytes; the tagged `list` value of the whole number 1, the value false and the text b; the row of the two named values `content`, the whole number 5, and `on`, the value true. Second start: a test parameter file in which `sim.number.bit_count` is 60
- Action: each value is encoded. The value bytes of a tagged value are the bytes after its type byte; count_field_of_text is the whole number of the first bytes of the text. With the second start the build is run
- Expected: bytes_of_whole_number = 8; computed N1.py
- Expected: first_byte_of_258 = 2; computed N1.py
- Expected: second_byte_of_258 = 1; computed N1.py
- Expected: third_byte_of_258 = 0; computed N1.py
- Expected: first_byte_of_minus_2 = 254; computed N1.py
- Expected: last_byte_of_minus_2 = 255; computed N1.py
- Expected: last_byte_of_largest = 127; computed N1.py
- Expected: first_byte_of_smallest = 1; computed N1.py
- Expected: last_byte_of_smallest = 128; computed N1.py
- Expected: bytes_of_tagged_fixed = 9; computed N1.py
- Expected: type_byte_of_fixed = 1; computed N1.py
- Expected: fourth_value_byte_of_fixed = 128; computed N1.py
- Expected: fifth_value_byte_of_fixed = 1; computed N1.py
- Expected: bytes_of_tagged_truth = 2; computed N1.py
- Expected: value_byte_of_true = 1; computed N1.py
- Expected: value_byte_of_false = 0; computed N1.py
- Expected: bytes_of_text = 11; computed N1.py
- Expected: count_field_of_text = 3; computed N1.py
- Expected: bytes_of_tagged_list = 30; computed N1.py
- Expected: type_byte_of_list = 4; computed N1.py
- Expected: type_byte_of_first_entry = 0; computed N1.py
- Expected: type_byte_of_second_entry = 2; computed N1.py
- Expected: type_byte_of_third_entry = 3; computed N1.py
- Expected: bytes_of_named_values = 44; computed N1.py
- Expected: build_failures_with_60_bits = 1; computed N1.py

### Case 4: the protocol messages of a client

- Rules: N-PROTO.004
- Start: a `hello` with the protocol version of the build; the client setup with the seats 0, 1; a `command` with the rewind count 0, the name `add` and the argument `content`, the whole number 5; a `request` with the name `resume` and no argument; a `request` with the name `message` and the arguments `recipients`, the text team, and `text`, the text hi
- Action: each protocol message is encoded
- Expected: bytes_of_hello = 9; computed N1.py
- Expected: first_byte_of_hello = 0; computed N1.py
- Expected: second_byte_of_hello = 1; computed N1.py
- Expected: bytes_of_setup = 456; computed N1.py
- Expected: bytes_of_command = 52; computed N1.py
- Expected: first_byte_of_command = 2; computed N1.py
- Expected: second_byte_of_command = 0; computed N1.py
- Expected: tenth_byte_of_command = 3; computed N1.py
- Expected: bytes_of_request_resume = 23; computed N1.py
- Expected: bytes_of_request_message = 78; computed N1.py

### Case 5: the protocol messages of the server

- Rules: N-PROTO.008
- Start: a `welcome` with the connection number 1; a `refused` with each of the two reasons; a `view` with the tick number 3, the rewind count 0, the player number 1, no event and no view entry; the same `view` with one probe event whose `amount` is 7; an `event` with the event `message_received` whose `sender` is 0, whose `recipients` is the text all and whose `text` is the text hi; a `match_removed`
- Action: each protocol message is encoded
- Expected: bytes_of_welcome = 9; computed N1.py
- Expected: second_byte_of_welcome = 1; computed N1.py
- Expected: bytes_of_refused_version = 16; computed N1.py
- Expected: bytes_of_refused_match_exists = 21; computed N1.py
- Expected: bytes_of_view_without_events = 41; computed N1.py
- Expected: bytes_of_view_with_one_event = 91; computed N1.py
- Expected: bytes_of_event = 109; computed N1.py
- Expected: bytes_of_match_removed = 1; computed N1.py

### Case 6: byte sequences that are no protocol message

- Rules: N-PROTO.005
- Start: four byte sequences that encoding gave: the `hello`, the `command` and the `request` with the name `resume` of case 4, and the client setup. Ten byte sequences of a client: the empty byte sequence; one byte that holds the count of kinds, followed by the whole number 0; the `hello` without its last byte; the `hello` followed by one byte 0; a `hello` whose whole number has the bits of the number 1 below the smallest whole number; the `request` `resume` with the count −1 of arguments; the same with the count 1 and no argument; a `request` whose name has the count 2 and the bytes 255, 254; the `request` `resume` with one argument `a` whose type byte holds the count of value types; the same with the type byte of `truth` and the value byte 2. Two `hello` protocol messages whose whole number is the smallest whole number and the number 1 above it. Three `request` protocol messages with the name `a` and one argument `b` of the value type `truth`, whose value byte is 0, 1 and 2. Three `request` protocol messages with no argument whose name has these bytes, written in sixteen-based notation: C0 80, which writes the code point 0 with two bytes; ED A0 80, which writes the code point D800, a half of a pair of units of sixteen bits; F4 90 80 80, which writes the number 110000, 1 above the largest code point. A `match_removed` of a server, and one byte of a server that holds the count of kinds. Nine protocol messages, one of each kind: the `hello`, the client setup, the `command` and the `request` `message` of case 4, and the `welcome`, the `refused` with the reason `version`, the `view` with one event, the `event` and the `match_removed` of case 5
- Action: each byte sequence is decoded. decoded is the count of the four for which decoding gives a protocol message, and decode_failures the count of the ten for which it fails. Each of the nine protocol messages is encoded, decoded and encoded again from what decoding returned; roundtrip_byte_differences is the count of bytes that differ between the first and the second encoding of the nine, and roundtrip_messages the count of the nine for which decoding gives a protocol message
- Expected: decoded = 4; computed N1.py
- Expected: decode_failures = 10; computed N1.py
- Expected: decoded_smallest_whole_number = 1; computed N1.py
- Expected: decoded_one_above_smallest_whole_number = 1; computed N1.py
- Expected: decoded_truth_byte_0 = 1; computed N1.py
- Expected: decoded_truth_byte_1 = 1; computed N1.py
- Expected: decoded_truth_byte_2 = 0; computed N1.py
- Expected: decoded_code_point_with_more_bytes_than_needed = 0; computed N1.py
- Expected: decoded_half_of_pair = 0; computed N1.py
- Expected: decoded_above_largest_code_point = 0; computed N1.py
- Expected: decoded_highest_kind_number = 1; computed N1.py
- Expected: decoded_kind_number_above_highest = 0; computed N1.py
- Expected: roundtrip_messages = 9; computed N1.py
- Expected: roundtrip_byte_differences = 0; computed N1.py

### Case 7: the largest byte sequence of a client

- Rules: N-PROTO.005
- Start: `protocol.message.client_byte_count_max` is 65536. Three `request` protocol messages with the name `message` and the one argument `text`, a text of the letter a repeated so often that the byte sequence has 65536, 65535 and 65537 bytes
- Action: each is decoded as a byte sequence of a client; the one of 65537 bytes also as a byte sequence of a server
- Expected: bytes_at_limit = 65536; computed N1.py
- Expected: decoded_at_limit = 1; computed N1.py
- Expected: decoded_below_limit = 1; computed N1.py
- Expected: decoded_above_limit = 0; computed N1.py
- Expected: decoded_above_limit_from_server = 1; computed N1.py

### Case 8: the command registry and the rule files

- Rules: N-PROTO.006
- Start: a test build whose directory `spec` holds one rule file with two commands: `add` with the line `Arguments: content (whole number, any)`, and `swap` with the line `Arguments: first (identifier of a unit (of the player)), second (whole number, 0 or more)`. The command registry holds the entries `add` with `content`, a `whole` value, and `swap` with `first` and `second`, two `whole` values. Second start: the registry also holds an entry `grow` with `content`. Third start: the entry `add` has the argument `amount`. Fourth start: the entry `swap` has `second`, `first`. Fifth start: the entry `swap` has `first` alone. Sixth start: the first start, and the rule file holds a third command `idle` with the line `Arguments: none` and no entry. Seventh start: the entry `add` has the arguments `content`, `more`. Eighth start: the line of `add` is `Arguments: content (whole number, or none)`. Ninth start: the entry `add` has `content` as a `text` value. Tenth start: the rule file holds a command `fill` with the line `Arguments: cells (list of whole number)`, and the entry `fill` has `cells` as a `list` whose entries are `text` values. Eleventh start: the sixth start, and the command registry holds an entry `idle` with the argument `content`
- Action: the build with each start
- Expected: build_failures = 0; computed N1.py
- Expected: build_failures_without_heading = 1; computed N1.py
- Expected: build_failures_with_other_argument_name = 1; computed N1.py
- Expected: build_failures_with_other_order = 1; computed N1.py
- Expected: build_failures_with_missing_argument = 1; computed N1.py
- Expected: build_failures_with_heading_without_entry = 0; computed N1.py
- Expected: build_failures_with_further_argument = 1; computed N1.py
- Expected: build_failures_with_none_inside_bracket = 0; computed N1.py
- Expected: build_failures_with_other_value_type = 1; computed N1.py
- Expected: build_failures_with_other_value_type_of_entries = 1; computed N1.py
- Expected: build_failures_with_argument_for_line_none = 1; computed N1.py

### Case 9: the length of a text message

- Rules: N-PROTO.007, N-SERVER.011
- Start: the two-client match; `message.text.character_count_max` is 200. Client 0 sends ten `request` protocol messages with the name `message`, the `recipients` all and these values of `text`: the character ñ 200 times, which has 400 bytes; 199 times; 201 times; the empty text; the text a; the whole number 5; the code point 1D11E in sixteen-based notation, which needs two units of sixteen bits, 200 times; the same code point 201 times; the letter a followed by the combining mark with the code point 301 in sixteen-based notation, 100 times, which are 200 code points; the same pair 101 times
- Action: each request is handled. Each name that starts with view_events is the count of `event` protocol messages that client 1 received for that request
- Expected: characters_at_limit = 200; computed N1.py
- Expected: bytes_of_text_at_limit = 400; computed N1.py
- Expected: view_events_at_limit = 1; computed N1.py
- Expected: view_events_below_limit = 1; computed N1.py
- Expected: view_events_above_limit = 0; computed N1.py
- Expected: view_events_of_empty_text = 0; computed N1.py
- Expected: view_events_of_one_character = 1; computed N1.py
- Expected: view_events_of_whole_number = 0; computed N1.py
- Expected: view_events_of_200_code_points_of_two_units = 1; computed N1.py
- Expected: view_events_of_201_code_points_of_two_units = 0; computed N1.py
- Expected: view_events_of_100_letters_with_mark = 1; computed N1.py
- Expected: view_events_of_101_letters_with_mark = 0; computed N1.py

### Case 10: only the server changes the world

- Rules: N-SERVER.001, N-SERVER.004
- Start: the two-client match after the tick 3. Client 1 sends a `view` protocol message with the tick number 9, the player number 0 and no event, and a `welcome` with the connection number 0. Second start: a server on the test transport with the welcomed client 0, which sends the client setup with the `player_kinds` human, computer and the one seat 0; and the local match of a bridge (section "Bridge cases"), whose test random source gives the same bytes; in both, client 0 sends an `add` with the `content` 5 after the tick 2, and 6 ticks are computed
- Action: the server handles the two byte sequences; state_differences is counted over this handling. In the second start view_byte_differences is the count of `view` protocol messages of the player 0 that differ in a byte between the two servers
- Expected: state_differences = 0; computed N1.py
- Expected: commands_stored = 0; computed N1.py
- Expected: view_byte_differences = 0; computed N1.py

### Case 11: the ways to start a server

- Rules: N-SERVER.002, N-SERVER.020
- Start: a match file with the base setup, the tick count 20 and no command. A probe in `step_work` of the tick 5 reports one probe event with the `amount` 7 to the view of the player 0 and one with the `amount` 9 to the view of the player 1. First start: the headless server program receives the path as its one argument. Second start: a script hands the path to `start_match_file` of a bridge and, when a view has arrived, calls `send_command` with the name `add` and the `content` 5
- Action: each server computes the match file. ticks_without_clients is `sim.tick` when the headless server program has stopped; views_of_watcher is the count of views that the bridge handed to the script, and events_in_all_watcher_views the count of events in all of them
- Expected: ticks_without_clients = 20; computed N1.py
- Expected: protocol_messages_sent_without_clients = 0; computed N1.py
- Expected: views_of_watcher = 21; computed N1.py
- Expected: player_number_of_watcher_views = 0; computed N1.py
- Expected: commands_stored_from_watcher = 0; computed N1.py
- Expected: tick_number_of_first_watcher_view = 0; computed N1.py
- Expected: tick_number_of_last_watcher_view = 20; computed N1.py
- Expected: events_in_watcher_view_of_tick_5 = 1; computed N1.py
- Expected: amount_in_watcher_view_of_tick_5 = 7; computed N1.py
- Expected: events_in_all_watcher_views = 1; computed N1.py

### Case 12: the answer to a hello

- Rules: N-SERVER.003
- Start: a server on the test transport, no match; `protocol.version.number` is 1. The clients 0, 1 and 2 send a `hello` with the version 1. Client 3 sends a `hello` with the version 0, then one with the version 2, then one with the version 1. Client 0 then sends the client setup with the seats 0, 1. Client 4 then sends a `hello` with the version 1 and then one with the version 2
- Action: each `hello` is handled. An answer kind is the kind number of the answer; the three names of connection numbers belong to the clients 0, 1 and 2; refused_while_match_exists is 1 if the first answer to client 4 is a `refused` with the reason `match_exists`, and refused_for_version_while_match_exists is 1 if the second is a `refused` with the reason `version`
- Expected: answer_kind_at_version = 4; computed N1.py
- Expected: answer_kind_below_version = 5; computed N1.py
- Expected: answer_kind_above_version = 5; computed N1.py
- Expected: connection_number_of_first = 0; computed N1.py
- Expected: connection_number_of_second = 1; computed N1.py
- Expected: connection_number_of_third = 2; computed N1.py
- Expected: connection_number_of_refused_client_after_right_hello = 3; computed N1.py
- Expected: bytes_of_refusal_of_version = 16; computed N1.py
- Expected: refused_while_match_exists = 1; computed N1.py
- Expected: bytes_of_refusal_while_match_exists = 21; computed N1.py
- Expected: refused_for_version_while_match_exists = 1; computed N1.py

### Case 13: byte sequences that the server rejects

- Rules: N-SERVER.004
- Start: the two-client match after the tick 2, and a client 2 that is not welcomed. Client 2 sends the `command` of case 4. Client 0 sends a `hello` with the protocol version of the build. Client 1 sends the empty byte sequence and a `match_removed`
- Action: the server handles the four byte sequences. connections_welcomed is the count of welcomed connections afterwards
- Expected: protocol_messages_sent = 0; computed N1.py
- Expected: state_differences = 0; computed N1.py
- Expected: commands_stored = 0; computed N1.py
- Expected: connections_welcomed = 2; computed N1.py

### Case 14: only the first client sends the setup

- Rules: N-SERVER.005, N-SERVER.016
- Start: a server on the test transport with the welcomed clients 0 and 1, no match. Client 1 sends the client setup with the seats 0, 1. Client 0 then sends the same client setup
- Action: each `setup` is handled. matches_started_by_client_1 is counted before client 0 sends
- Expected: matches_started_by_client_1 = 0; computed N1.py
- Expected: setup_rejected_events_of_client_1 = 1; computed N1.py
- Expected: setup_rejected_events_of_client_0 = 0; computed N1.py
- Expected: matches_started_by_client_0 = 1; computed N1.py

### Case 15: the seats of a setup

- Rules: N-SERVER.006
- Start: a server on the test transport with the welcomed clients 0, 1 and 2. Client 0 sends the client setup nine times, and after each match that started the test has the server program remove it: with the seats 0, 1; with 2, 0; with the one seat 0; with 0, 1, 2; with 1, 1; with 0, 3; with 0, −1; with the `player_kinds` computer, computer and no seat; with the whole number 5 as `player_kinds` and the one seat 0
- Action: each `setup` is handled. setup_rejected_events is the count of `event` protocol messages `setup_rejected` that client 0 received in the first seven and in the ninth start
- Expected: started_with_seats_0_1 = 1; computed N1.py
- Expected: started_with_seats_2_0 = 1; computed N1.py
- Expected: started_with_one_seat = 0; computed N1.py
- Expected: started_with_three_seats = 0; computed N1.py
- Expected: started_with_seat_twice = 0; computed N1.py
- Expected: started_with_unknown_connection = 0; computed N1.py
- Expected: started_with_negative_connection = 0; computed N1.py
- Expected: started_with_computers_and_no_seat = 1; computed N1.py
- Expected: started_with_kinds_that_are_no_list_and_one_seat = 0; computed N1.py
- Expected: setup_rejected_events = 6; computed N1.py

### Case 16: the seed of a match

- Rules: N-SERVER.007, N-SERVER.006
- Start: a server on the test transport with the welcomed clients 0 and 1. Client 0 sends the client setup with the seats 0, 1 four times, and the test has the server program remove each match. The test random source gives for the four matches: 1 and seven bytes 0; eight bytes 255; seven bytes 0 and 128; 2, 1 and six bytes 0. Fifth start: the client setup holds, after `map_number`, the named value `seed` with the whole number 5. Sixth start: the client setup with the seats 1, 1. Seventh start: the client setup with the seats 0, 1, and the test random source fails
- Action: each `setup` is handled, and the test reads `setup.seed` of each match. The names that start with bytes_taken count the bytes that the server took from the test random source
- Expected: seed_of_first_match = 1; computed N1.py
- Expected: seed_of_second_match = 9223372036854775807; computed N1.py
- Expected: seed_of_third_match = 0; computed N1.py
- Expected: seed_of_fourth_match = 258; computed N1.py
- Expected: started_with_seed_in_setup = 0; computed N1.py
- Expected: bytes_taken_for_rejected_setup = 0; computed N1.py
- Expected: bytes_taken_for_one_match = 8; computed N1.py
- Expected: bytes_taken_for_setup_with_seat_twice = 0; computed N1.py
- Expected: started_with_failing_random_source = 0; computed N1.py
- Expected: setup_rejected_events_with_failing_random_source = 1; computed N1.py

### Case 17: the seat table

- Rules: N-SERVER.008, N-SERVER.014
- Start: a server on the test transport with the welcomed clients 0, 1 and 2. Client 0 sends the client setup with `player_count` 4, the `player_kinds` computer, human, human, computer, the `teams` 2, 0, 2, 1, the `map_height` 129, an odd number of rows as part (f) of F-SETUP.005 requires for a symmetric map of four players, and the seats 1, 0. After the tick 1, client 0 sends the `command` of case 4
- Action: the `setup` is handled and 2 ticks are computed. The test reads the player number in the views of each client and the player number of the stored command; the two positions are those of the two `view` protocol messages that the server sends after the tick 2
- Expected: player_number_in_views_of_client_0 = 2; computed N1.py
- Expected: player_number_in_views_of_client_1 = 1; computed N1.py
- Expected: views_of_client_2 = 0; computed N1.py
- Expected: tick_number_of_first_view = 0; computed N1.py
- Expected: player_number_of_command_of_client_0 = 2; computed N1.py
- Expected: position_of_view_of_client_1 = 1; computed N1.py
- Expected: position_of_view_of_client_0 = 2; computed N1.py

### Case 18: the receiving of a command

- Rules: N-SERVER.009
- Start: the two-client match, with a welcomed client 2 that has no seat, after the tick 3. Client 0 sends eleven `command` protocol messages with the rewind count 0: `add` with `content` 5; `grow` with `content` 5; `add` with no argument; `add` with `content` 5 and `more` 1; `add` with `amount` 5; `add` with `content` true; `add` with `content` as the text 5; `pair` with `first` 1, `second` 2 and `items`, a list of the whole number 3; `pair` with `second` 2, `first` 1 and the same `items`; `pair` with `first` 1, `second` 2 and `items`, a list of the text 3; `pair` with `first` 1, `second` 2 and `items`, the whole number 3. Client 2 then sends `add` with `content` 5
- Action: the server receives each. commands_stored and stamp_of_stored_command belong to the first
- Expected: commands_stored = 1; computed N1.py
- Expected: stamp_of_stored_command = 4; computed N1.py
- Expected: stored_with_unknown_name = 0; computed N1.py
- Expected: stored_without_argument = 0; computed N1.py
- Expected: stored_with_further_argument = 0; computed N1.py
- Expected: stored_with_other_argument_name = 0; computed N1.py
- Expected: stored_with_truth_as_content = 0; computed N1.py
- Expected: stored_with_text_as_content = 0; computed N1.py
- Expected: stored_with_three_arguments = 1; computed N1.py
- Expected: stored_with_arguments_in_other_order = 0; computed N1.py
- Expected: stored_with_list_of_other_value_type = 0; computed N1.py
- Expected: stored_with_whole_number_as_list = 0; computed N1.py
- Expected: stored_from_client_without_seat = 0; computed N1.py
- Expected: arrival_count_of_player_0 = 2; computed N1.py

### Case 19: a command of a client that has not seen the rewind

- Rules: N-SERVER.010
- Start: the two-client match. After the tick 5, client 0 sends the probe command `order` with the `content` 2 and the rewind count 0; in the tick 6 it orders a rewind to the tick 2, which is carried out after that tick. Client 0 then sends three `command` protocol messages `add` with `content` 5: with the rewind count 1, with 0 and with 2
- Action: the server receives each of the three
- Expected: rewinds_carried_out = 1; computed N1.py
- Expected: stored_with_rewind_count_at_server_count = 1; computed N1.py
- Expected: stored_with_rewind_count_below = 0; computed N1.py
- Expected: stored_with_rewind_count_above = 0; computed N1.py
- Expected: arrival_count_of_player_0 = 2; computed N1.py

### Case 20: direct requests of clients

- Rules: N-SERVER.011, N-SERVER.013
- Start: the two-client match, with a welcomed client 2 that has no seat; the test clock stands at 0 when the seat table is set, and the test sets it to the due time for each tick. After the tick 3, client 0 sends the command `pause`; the match is paused after the tick 4. Client 2 sends a `request` with the name `resume`, and the test sets the test clock forward by one tick duration. Client 1 then sends a `request` `resume`, and the test then sets the test clock forward by one tick duration. Client 1 then sends a `request` `message` with the `recipients` all and the `text` hi, and one with the whole number 1 as `recipients` and the `text` hi
- Action: each request is handled, and after each act the server goes on until it waits. ticks_after_resume_of_client_without_seat is `sim.tick` after the first step of the clock; ticks_after_resume_of_client_1 is `sim.tick` directly after the `resume` of client 1, before the second step of the clock; ticks_after_step_of_clock_after_resume is `sim.tick` after the second step. The names that start with view_events count the `event` protocol messages `message_received` that the clients 0 and 1 received for each of the two requests
- Expected: waits = 1; computed N1.py
- Expected: ticks_after_resume_of_client_without_seat = 4; computed N1.py
- Expected: ticks_after_resume_of_client_1 = 5; computed N1.py
- Expected: ticks_after_step_of_clock_after_resume = 6; computed N1.py
- Expected: view_events_of_message = 2; computed N1.py
- Expected: view_events_of_message_with_whole_number_as_recipients = 0; computed N1.py

### Case 21: the order of the acts between two ticks

- Rules: N-SERVER.012, N-SERVER.014
- Start: the two-client match, and a client 2 that is not welcomed. After the tick 5, client 0 sends the probe command `order` with the `content` 2. While the tick 6 is computed, a probe in `step_work` lets these byte sequences reach the server, in this order: a `hello` of client 2; a `request` `message` of client 1 with the `recipients` all and the `text` hi; a `command` `add` of client 1 with `content` 5 and the rewind count 0. While the server handles that `request` in act (c), the test transport lets a second `request` `message` of client 0, with the `text` ho, reach the server. The test sets the test clock to the due time each time the server waits for it
- Action: the tick 6 and the acts after it. The test records in which order these six things happen: client 1 is sent its `view` of the tick 6; client 2 is sent its `refused`; client 1 is sent the `event` of the first request; client 1 is sent the `event` of the second request; the rewind ends; the server takes the `command`, which part (a) of F-SNAP.021 rejects. tick_number_of_view and rewind_count_of_view are fields of that `view`. The rewind restores the snapshot of the tick 0 and replays the ticks 1 and 2; the test counts the `view` protocol messages that client 1 receives for them and reads the fields of the last
- Expected: position_of_view = 1; computed N1.py
- Expected: position_of_hello = 2; computed N1.py
- Expected: position_of_request = 3; computed N1.py
- Expected: position_of_request_that_arrived_in_act_c = 4; computed N1.py
- Expected: position_of_rewind = 5; computed N1.py
- Expected: position_of_command = 6; computed N1.py
- Expected: commands_stored_after_rewind = 0; computed N1.py
- Expected: tick_number_of_view = 6; computed N1.py
- Expected: rewind_count_of_view = 0; computed N1.py
- Expected: views_of_replayed_ticks_of_client_1 = 2; computed N1.py
- Expected: tick_number_of_last_view_of_rewind = 2; computed N1.py
- Expected: rewind_count_of_last_view_of_rewind = 1; computed N1.py

### Case 22: the pace of a server with clients

- Rules: N-SERVER.013
- Start: the two-client match; the test clock stands at 0 when the seat table is set; `sim.tick.rate` is 20. The test sets the test clock to these readings in nanoseconds, one after another, and each time lets the server go on until it waits: 49999999; 50000000; 50000001; 100000000; 200000001; 250000000; 250000001. Second start: the readings 100000000 and then 200000000. Third start: a server without clients computes a match file with the base setup, the tick count 20 and no command while the test clock stands at 0
- Action: the server runs. Each name that starts with ticks is `sim.tick` at one reading, in the order of the readings; ticks_when_late_by_one_tick_duration belongs to the second start
- Expected: tick_duration = 50000000; computed N1.py
- Expected: ticks_one_nanosecond_before_first_due_time = 0; computed N1.py
- Expected: ticks_at_first_due_time = 1; computed N1.py
- Expected: ticks_one_nanosecond_after_first_due_time = 1; computed N1.py
- Expected: ticks_at_second_due_time = 2; computed N1.py
- Expected: ticks_when_late_by_more_than_one_tick_duration = 3; computed N1.py
- Expected: ticks_one_nanosecond_before_new_due_time = 3; computed N1.py
- Expected: ticks_at_new_due_time = 4; computed N1.py
- Expected: ticks_when_late_by_one_tick_duration = 4; computed N1.py
- Expected: ticks_without_clients_at_clock_0 = 20; computed N1.py

### Case 23: the views of a match

- Rules: N-SERVER.014
- Start: the two-client match
- Action: 5 ticks are computed. The two positions are those of the two `view` protocol messages that the server sends after the tick 5
- Expected: views_of_client_0 = 6; computed N1.py
- Expected: views_of_client_1 = 6; computed N1.py
- Expected: tick_number_of_last_view = 5; computed N1.py
- Expected: bytes_of_each_view = 41; computed N1.py
- Expected: position_of_view_of_player_0 = 1; computed N1.py
- Expected: position_of_view_of_player_1 = 2; computed N1.py

### Case 24: the views of a rewind

- Rules: N-SERVER.014, N-SERVER.012, N-SERVER.013
- Start: the two-client match. After the tick 26, client 0 sends the probe command `order` with the `content` 17; the rewind restores the snapshot of the tick 10 and replays the ticks 11 to 17. The test sets the test clock to the due time each time the server waits for it. Second start: the same commands in a match file on a server that is started without clients
- Action: 27 ticks are computed that are not replayed ticks, and the rewind is carried out. views_of_client_0 counts every `view` that client 0 receives: one after the seat table is set, one after each of the 27 ticks and one after each replayed tick. The view before the rewind is the view of act (a) after the tick 27, and the view after the rewind is the last view of the rewind. waits_for_due_time_in_rewind is the count of the moments at which the server waits for the due time from the start of the first replayed tick to the end of the last. views_without_clients_of_replayed_ticks is the count of views that the server of the second start sends for replayed ticks
- Expected: views_of_client_0 = 35; computed N1.py
- Expected: views_of_replayed_ticks = 7; computed N1.py
- Expected: tick_number_of_first_view_of_rewind = 11; computed N1.py
- Expected: tick_number_of_view_after_rewind = 17; computed N1.py
- Expected: rewind_count_of_view_after_rewind = 1; computed N1.py
- Expected: rewind_count_of_view_before_rewind = 0; computed N1.py
- Expected: tick_number_of_view_before_rewind = 27; computed N1.py
- Expected: replayed_ticks = 7; computed N1.py
- Expected: waits_for_due_time_in_rewind = 6; computed N1.py
- Expected: views_without_clients_of_replayed_ticks = 0; computed N1.py

### Case 25: a client never receives the full world

- Rules: N-SERVER.015, N-SERVER.016
- Start: the two-client match. After the tick 1, client 0 sends `add` with `content` 150, so that `probe.value` is 150. A probe in `step_work` of the tick 4 reports a probe event with the `amount` 7 to the view of the player 1
- Action: 4 ticks are computed. The two names that start with bytes_of_view belong to the views of the tick 4; protocol_messages_of_other_kinds counts the byte sequences that the server sent after the tick 0 and that are no `view`
- Expected: bytes_of_view_of_client_0 = 41; computed N1.py
- Expected: bytes_of_view_of_client_1 = 91; computed N1.py
- Expected: snapshots = 1; computed N1.py
- Expected: commands_stored = 1; computed N1.py
- Expected: protocol_messages_of_other_kinds = 0; computed N1.py

### Case 26: the delivery of events

- Rules: N-SERVER.016, N-SERVER.014
- Start: the two-client match. A probe reports a probe event with the `amount` 4 to the view with no player named in `step_work` of the tick 2. A probe reports to the view of the player 1 a probe event with the `amount` 7 in `step_work` of the tick 3 and one with the `amount` 9 in `step_combat` of the tick 3. After the tick 4, client 0 sends the command `pause`; while the match is paused after the tick 5, client 0 sends a `request` `message` with the `recipients` all and the `text` hi. Second start: the match of case 24 with a probe that reports one probe event to the view of the player 0 in `step_work` of every tick
- Action: the ticks are computed. views_during_pause counts the `view` protocol messages that the server sends from the reading that finds the pause to the handling of the request. In the second start the test reads the count of probe events in the view of the tick 27, which the server sends before the rewind, and in the view of each replayed tick; events_of_replayed_ticks is the sum over the views of the replayed ticks
- Expected: events_in_view_of_tick_2_of_client_0 = 1; computed N1.py
- Expected: events_in_view_of_tick_2_of_client_1 = 1; computed N1.py
- Expected: events_in_view_of_tick_3_of_client_1 = 2; computed N1.py
- Expected: events_in_view_of_tick_3_of_client_0 = 0; computed N1.py
- Expected: events_in_view_of_tick_4_of_client_1 = 0; computed N1.py
- Expected: first_amount_in_view_of_client_1 = 7; computed N1.py
- Expected: second_amount_in_view_of_client_1 = 9; computed N1.py
- Expected: event_messages_during_pause_of_client_0 = 1; computed N1.py
- Expected: event_messages_during_pause_of_client_1 = 1; computed N1.py
- Expected: bytes_of_event_message = 109; computed N1.py
- Expected: views_during_pause = 0; computed N1.py
- Expected: events_in_view_of_tick_27 = 1; computed N1.py
- Expected: events_in_each_view_of_replayed_tick = 1; computed N1.py
- Expected: events_of_replayed_ticks = 7; computed N1.py

### Case 27: the seed stays with the server

- Rules: N-SERVER.019, N-SERVER.007
- Start: the two-client match, started twice in two servers. In the first the test random source gives the bytes 21, 124, 74, 127, 185, 121, 55, 30, and in the second eight bytes 0. In both, a probe in `step_work` makes one draw below 1000 (F-TICK.025) in every tick and writes the drawn number into no state value
- Action: 10 ticks are computed in each match. The test compares every byte sequence that the first server sent, which are 2 `welcome` and 22 `view` protocol messages, with the byte sequence at the same position of the second server. seeds_differ is 1 if `setup.seed` differs between the two matches, and random_states_differ is 1 if `random.state` differs between them after the tick 10
- Expected: seeds_differ = 1; computed N1.py
- Expected: random_states_differ = 1; computed N1.py
- Expected: protocol_messages_compared = 24; computed N1.py
- Expected: protocol_message_byte_differences = 0; computed N1.py

### Case 28: the removal of a match

- Rules: N-SERVER.017
- Start: the two-client match after the tick 3, in which client 0 has sent one `add`. The test has the server program order the removal, sets the test clock forward by 3 tick durations, and has it order the removal a second time. Client 2 then sends a `hello`, and client 0 sends the client setup with the seats 0, 1. Second start: the two-client match; a probe in `step_work` of the tick 5 has the server program order the removal
- Action: the acts in this order. commands_stored_after_removal is the count of stored commands that the server holds after the first order, and views_after_removal the count of `view` protocol messages between the first order and the new `setup`. In the second start the four positions are those of the byte sequences that the server sends after `step_commands` of the tick 5 has started, and tick_number_of_view_before_removal is a field of the first of them
- Expected: match_removed_messages_of_client_0 = 1; computed N1.py
- Expected: match_removed_messages_of_client_1 = 1; computed N1.py
- Expected: commands_stored_after_removal = 0; computed N1.py
- Expected: views_after_removal = 0; computed N1.py
- Expected: matches_started_after_removal = 1; computed N1.py
- Expected: tick_number_of_first_view_of_second_match = 0; computed N1.py
- Expected: connection_number_after_removal = 2; computed N1.py
- Expected: protocol_messages_sent_for_order_without_match = 0; computed N1.py
- Expected: position_of_view_of_client_0_before_removal = 1; computed N1.py
- Expected: position_of_view_of_client_1_before_removal = 2; computed N1.py
- Expected: position_of_match_removed_of_client_0 = 3; computed N1.py
- Expected: position_of_match_removed_of_client_1 = 4; computed N1.py
- Expected: tick_number_of_view_before_removal = 5; computed N1.py
- Expected: protocol_messages_sent_in_tick_of_order = 4; computed N1.py

### Case 29: the threads of the jobs

- Rules: N-SERVER.018
- Start: the base match of `F2-state-snapshots.md`, computed five times by a server whose test operating system reports 4 processors, 2 processors, 1 processor, 0 processors and no count
- Action: 30 ticks are computed in each run. state_differences is the count of state entries whose value differs between any two of the runs
- Expected: threads_with_4_processors = 4; computed N1.py
- Expected: threads_with_2_processors = 2; computed N1.py
- Expected: threads_with_1_processor = 1; computed N1.py
- Expected: threads_with_0_processors = 1; computed N1.py
- Expected: threads_with_no_count = 1; computed N1.py
- Expected: state_differences = 0; computed N1.py

### Case 30: the classes of the bridge

- Rules: N-BRIDGE.001
- Start: Godot starts on the Godot project and a script lists what the library `crates/godot-bridge` registered. Second start: the file `godot/undermine_time.gdextension` names a library file that does not exist
- Action: the start of Godot, as the check of A-CI.028 makes it
- Expected: classes_registered = 2; computed N1.py
- Expected: methods_of_match_bridge = 8; computed N1.py
- Expected: signals_of_match_bridge = 4; computed N1.py
- Expected: godot_start_failures = 0; computed N1.py
- Expected: godot_start_failures_without_library = 1; computed N1.py

### Case 31: a local match

- Rules: N-BRIDGE.002
- Start: a bridge that holds no server. A script calls `start_local` with the local setup in which a Godot node stands under the name `teams`; then with the local setup; and, after one frame, with the local setup a second time. Second start: a bridge that holds no server, and a script calls `start_local` with the local setup in which the `player_kinds` are human, human
- Action: the calls and two frames. The test records the byte sequences that the bridge sends on the in-process transport; seats_sent is the count of seats of the `setup` protocol message; views_handed and the two fields belong to the first frame, and setup_rejected_events counts the signals `event_received` with that name in the second frame. In the second start the names count over one frame
- Expected: returned_by_start_local = 1; computed N1.py
- Expected: bytes_of_first_protocol_message = 9; computed N1.py
- Expected: kind_of_second_protocol_message = 1; computed N1.py
- Expected: seats_sent = 1; computed N1.py
- Expected: views_handed = 1; computed N1.py
- Expected: tick_number_of_first_view = 0; computed N1.py
- Expected: player_number_of_first_view = 0; computed N1.py
- Expected: returned_by_second_start_local = 1; computed N1.py
- Expected: returned_for_dictionary_with_node = 0; computed N1.py
- Expected: setup_rejected_events = 1; computed N1.py
- Expected: returned_for_two_human_players = 1; computed N1.py
- Expected: views_handed_for_two_human_players = 0; computed N1.py
- Expected: setup_rejected_events_for_two_human_players = 1; computed N1.py

### Case 32: a match file in the bridge

- Rules: N-BRIDGE.003, N-SERVER.020
- Start: a match file with the base setup, the tick count 20 and no command. A script calls `start_match_file` with its path. Second start: with the path of a file that does not exist. Third start: the match file holds one probe command with the stamp 0, which F-TICK.007 rejects. Fourth start: the setup of the match file has the `player_count` 1, which match setup rejects. Fifth start: the first start, and the script calls `end_match` directly after the first frame that handed over a view
- Action: the call, and frames until the signal `match_file_finished` arrives; in the fifth start, three frames after the call of `end_match`
- Expected: returned_by_start_match_file = 1; computed N1.py
- Expected: views_handed = 21; computed N1.py
- Expected: match_file_finished_signals = 1; computed N1.py
- Expected: ticks_of_signal = 20; computed N1.py
- Expected: commands_rejected_of_signal = 0; computed N1.py
- Expected: returned_for_absent_file = 0; computed N1.py
- Expected: commands_rejected_with_stamp_0 = 1; computed N1.py
- Expected: setup_rejected_events_for_rejected_setup = 1; computed N1.py
- Expected: views_handed_for_rejected_setup = 0; computed N1.py
- Expected: ticks_of_signal_for_rejected_setup = 0; computed N1.py
- Expected: commands_rejected_of_signal_for_rejected_setup = 0; computed N1.py
- Expected: match_file_finished_signals_after_end_match = 0; computed N1.py
- Expected: match_removed_signals_after_end_match = 1; computed N1.py
- Expected: views_held_after_end_match = 0; computed N1.py

### Case 33: a command of a script

- Rules: N-BRIDGE.004
- Start: the local match, in which the bridge has handed over the view of the tick 3; `protocol.list.depth_max` is 4. A script calls `send_command` with the name `add` and a dictionary that holds under `content`: the integer 5; the floating-point number 0.5; the integer that lies 1 below the smallest whole number; the smallest whole number; true; the text 5; an empty array; an array of the integer 5; an array that holds an array of the integer 5; an array of the depth 4; an array of the depth 5. It then calls `send_command` with a dictionary whose one key is the integer 1. Second start: the bridge has handed over the view after a rewind that was carried out
- Action: the calls, with no frame between them. bytes_sent belongs to the first call; the three type bytes are the type bytes of the argument in the `command` protocol messages of the calls with true, with the text and with the empty array. rewind_count_sent_after_rewind is the rewind count of a `command` that the script sends in the second start
- Expected: returned_by_send_command = 1; computed N1.py
- Expected: bytes_sent = 52; computed N1.py
- Expected: tick_number_of_latest_view_after_send = 3; computed N1.py
- Expected: stamp_of_stored_command = 4; computed N1.py
- Expected: returned_for_float = 0; computed N1.py
- Expected: returned_for_number_beyond_whole_numbers = 0; computed N1.py
- Expected: returned_for_smallest_whole_number = 1; computed N1.py
- Expected: bytes_sent_for_rejected_values = 0; computed N1.py
- Expected: type_byte_of_bool = 2; computed N1.py
- Expected: type_byte_of_string = 3; computed N1.py
- Expected: type_byte_of_array = 4; computed N1.py
- Expected: bytes_sent_for_array_of_one_integer = 61; computed N1.py
- Expected: bytes_sent_for_array_in_array = 70; computed N1.py
- Expected: returned_for_array_at_depth_limit = 1; computed N1.py
- Expected: returned_for_array_above_depth_limit = 0; computed N1.py
- Expected: returned_for_key_that_is_no_text = 0; computed N1.py
- Expected: rewind_count_sent_after_rewind = 1; computed N1.py

### Case 34: the frames of the bridge

- Rules: N-BRIDGE.005
- Start: the local match after the frame that handed over the view of the tick 0. First frame: the server has sent nothing more. Before the second frame the server computes the tick 1, handles a `request` `message` of the script with the `recipients` all and the `text` hi, and computes the tick 2. Before the third frame the test lets the empty byte sequence and a `hello` reach the bridge on the in-process transport
- Action: the three frames. The positions are those of the signals of the second frame
- Expected: signals_in_first_frame = 0; computed N1.py
- Expected: signals_in_second_frame = 3; computed N1.py
- Expected: position_of_view_of_tick_1 = 1; computed N1.py
- Expected: position_of_event = 2; computed N1.py
- Expected: position_of_view_of_tick_2 = 3; computed N1.py
- Expected: signals_for_byte_sequence_that_is_no_protocol_message = 0; computed N1.py

### Case 35: the draw fraction

- Rules: N-BRIDGE.006
- Start: a bridge with the test clock; `sim.tick.rate` is 20. The bridge has handed over the view of the tick 1 alone. It then hands over the view of the tick 2 in a frame at the reading 0, and further frames follow at the readings 25000000, 49999999, 50000000 and 50000001 nanoseconds. Second start: the two views have the tick numbers 27 and 11 and the rewind counts 0 and 1, and then the tick numbers 11 and 12 and the rewind count 1, as the views of the first two replayed ticks of a rewind have them. Third start: a test server sends two views with the tick number 2. Fourth start: a test server sends two views with the tick numbers 2 and 4 and the rewind count 0
- Action: `draw_fraction` is called before the view of the tick 2, in the frame of that view and in each further frame; in the second, third and fourth start it is called at the reading 25000000, and each pair of views of the second start is handed over at the reading 0. fraction_one_nanosecond_before_tick_duration_below_1 is 1 if the value at 49999999 is below 1
- Expected: fraction_with_one_view = 1; computed N1.py
- Expected: fraction_at_hand_over = 0; computed N1.py
- Expected: fraction_at_half = 0.5; computed N1.py
- Expected: fraction_one_nanosecond_before_tick_duration_below_1 = 1; computed N1.py
- Expected: fraction_at_tick_duration = 1; computed N1.py
- Expected: fraction_one_nanosecond_after_tick_duration = 1; computed N1.py
- Expected: fraction_after_rewind = 1; computed N1.py
- Expected: fraction_between_views_of_replayed_ticks = 0.5; computed N1.py
- Expected: fraction_with_equal_tick_numbers = 1; computed N1.py
- Expected: fraction_with_tick_number_2_above = 1; computed N1.py
- Expected: tick_number_of_previous_view = 1; computed N1.py
- Expected: tick_number_of_latest_view = 2; computed N1.py

### Case 36: what a script reaches

- Rules: N-BRIDGE.007
- Start: the local match after the tick 3, with `probe.value` 150
- Action: a script calls `latest_view`, `previous_view` and `draw_fraction`. methods_that_return_a_state_value is the count of methods of N-BRIDGE.001 that return anything but true, false, a ratio, nothing or a `MatchView`; parameter_files_in_godot_project is the count of files of `godot/` whose name is `params.toml`
- Expected: methods_that_return_a_state_value = 0; computed N1.py
- Expected: state_differences_after_calls_of_scripts = 0; computed N1.py
- Expected: parameter_files_in_godot_project = 0; computed N1.py

### Case 37: the end of a local match

- Rules: N-BRIDGE.008
- Start: the local match after the tick 3; the server has sent the view of the tick 3, and no frame has handed it over. A script calls `end_match`. Second start: a bridge that holds no server
- Action: the call of `end_match`; then, with no frame between, `latest_view`, `previous_view` and `send_command` with the name `add` and the `content` 5; then `start_local` with the local setup; then three frames, in which the test clock is set forward by 3 tick durations. view_received_signals_inside_call and match_removed_signals count the signals that are emitted before `end_match` returns; views_held_after_end is the count of views that `latest_view` and `previous_view` return; views_after_end is the count of signals `view_received` after the call whose view belongs to the ended match
- Expected: view_received_signals_inside_call = 1; computed N1.py
- Expected: match_removed_signals = 1; computed N1.py
- Expected: views_after_end = 0; computed N1.py
- Expected: views_held_after_end = 0; computed N1.py
- Expected: returned_by_send_command_after_end = 0; computed N1.py
- Expected: returned_by_start_local_after_end = 1; computed N1.py
- Expected: tick_number_of_first_view_of_new_match = 0; computed N1.py
- Expected: match_removed_signals_without_match = 0; computed N1.py

### Case 38: the library of the C interface

- Rules: N-FFI.001, N-FFI.002, N-FFI.010
- Start: a test repository in which no check fails. The C program of the test includes the header file and then declares each type and each function a second time, with the text of N-FFI.010; a declaration that differs from the header file fails the compiling. Second start: the source text of `crates/sim-ffi` names a function of the standard library. Third start: a test parameter file in which `sim.number.bit_count` is 32
- Action: the two builds, the compiling and the linking of N-FFI.001. functions_exported is the count of functions of the static library whose name starts with `ut_`, and members_of_caller_table the count of members of the structure `ut_caller_table` of the header file
- Expected: build_failures = 0; computed N1.py
- Expected: build_failures_for_aarch64 = 0; computed N1.py
- Expected: build_failures_with_standard_library = 1; computed N1.py
- Expected: functions_exported = 9; computed N1.py
- Expected: members_of_caller_table = 3; computed N1.py
- Expected: c_program_compile_failures = 0; computed N1.py
- Expected: c_program_link_failures = 0; computed N1.py
- Expected: build_failures_with_32_bits = 1; computed N1.py

### Case 39: the null pointer and the protocol version

- Rules: N-FFI.002
- Start: `protocol.version.number` is 1
- Action: the C program calls `ut_protocol_version`, and each function that takes a match pointer with the null pointer
- Expected: protocol_version = 1; computed N1.py
- Expected: returned_by_command_apply_for_null = 1; computed N1.py
- Expected: returned_by_tick_step_for_null = -1; computed N1.py
- Expected: returned_by_tick_number_for_null = -1; computed N1.py
- Expected: returned_by_snapshot_save_for_null = 0; computed N1.py
- Expected: returned_by_snapshot_restore_for_null = 1; computed N1.py
- Expected: returned_by_view_read_for_null = 0; computed N1.py

### Case 40: the caller table

- Rules: N-FFI.003
- Start: three caller tables that each lack one of the three function pointers. A fourth caller table with all three. The match has a map of 2 S cells and one row, so that it has two regions (F-JOBS.001), and the neighbour probe, where S, a map of w cells and h rows and the neighbour probe are those of section 9 of `F1-numbers-time-jobs.md`. The C program replaces the function `malloc` of its C library by a function that counts the bytes it hands out
- Action: `ut_match_create` with each of the first three. With the fourth: two matches are created from the same setup; in the first, one tick is computed with a `run_jobs` that calls the job numbers in ascending order, and in the second with one that calls them in descending order; the bytes of `ut_snapshot_save` of the two matches are compared; both matches are destroyed. bytes_taken_through_malloc_by_library counts the bytes that the counting function handed out during the calls of the library
- Expected: matches_created_without_allocate = 0; computed N1.py
- Expected: matches_created_without_release = 0; computed N1.py
- Expected: matches_created_without_run_jobs = 0; computed N1.py
- Expected: allocations_not_released_after_destroy = 0; computed N1.py
- Expected: bytes_taken_through_malloc_by_library = 0; computed N1.py
- Expected: jobs_run_by_caller_in_each_tick = 2; computed N1.py
- Expected: snapshot_byte_differences_between_job_orders = 0; computed N1.py

### Case 41: creating a match through the C interface

- Rules: N-FFI.004
- Start: the base setup with the `seed` 1234567 as a row of named values. Second start: the same row without `seed`. Third start: the row without its last byte
- Action: `ut_match_create` with each start. In the first start the test reads `ut_tick_number` and `setup.seed`
- Expected: matches_created = 1; computed N1.py
- Expected: tick_number_after_create = 0; computed N1.py
- Expected: seed_of_match = 1234567; computed N1.py
- Expected: matches_created_without_seed = 0; computed N1.py
- Expected: matches_created_from_bytes_that_are_no_named_values = 0; computed N1.py
- Expected: allocations_not_released_after_rejected_setup = 0; computed N1.py

### Case 42: a command through the C interface

- Rules: N-FFI.005
- Start: a match of the C interface in which no tick is computed. The byte sequence is the name `add` and the argument `content`, the whole number 5
- Action: `ut_command_apply` with the player number 1; then with the player numbers 2 and −1; then with the name `grow`; then with one more byte 0 at the end
- Expected: returned_for_command = 0; computed N1.py
- Expected: commands_stored = 1; computed N1.py
- Expected: stamp_of_stored_command = 1; computed N1.py
- Expected: arrival_count_of_player_1 = 1; computed N1.py
- Expected: returned_for_player_number_2 = 1; computed N1.py
- Expected: returned_for_player_number_minus_1 = 1; computed N1.py
- Expected: returned_for_unknown_name = 1; computed N1.py
- Expected: returned_for_bytes_with_one_more_byte = 1; computed N1.py
- Expected: bytes_of_command = 43; computed N1.py

### Case 43: ticks through the C interface

- Rules: N-FFI.006
- Start: a match of the C interface. Before the first tick the C program applies `add` with `content` 5 for the player 0. Before the tick 27 it applies the probe command `order` with `content` 17. Second start: a match of the C interface in which a probe in `step_work` of the tick 3 ends the match as a rule of `S5-zone-victory.md` ends it
- Action: `ut_tick_step` is called 27 times, then `ut_tick_number`. In the second start `ut_tick_step` is called 5 times, and returned_by_tick_step_after_end is the value of the fifth call
- Expected: returned_by_first_tick_step = 1; computed N1.py
- Expected: probe_value_after_first_tick = 5; computed N1.py
- Expected: returned_by_tick_step_of_tick_27 = 17; computed N1.py
- Expected: returned_by_tick_number = 17; computed N1.py
- Expected: replayed_ticks = 7; computed N1.py
- Expected: returned_by_tick_step_after_end = 3; computed N1.py

### Case 44: saving a snapshot through the C interface

- Rules: N-FFI.007
- Start: a match of the C interface after 3 ticks, with `probe.value` 150. The key of the state entry of `probe.value` has the numbers 2, 0, 0 in this build. Second start: `random.state` holds the largest number without sign
- Action: `ut_snapshot_save` with the capacity 0, whose result is the count needed; then with a capacity at that count, 1 below it and 1 above it. The two numbers of the second start are the two whole numbers of the value of `random.state` in the bytes
- Expected: tick_number_in_bytes = 3; computed N1.py
- Expected: entries_in_bytes_minus_state_entries = 0; computed N1.py
- Expected: bytes_of_entry_of_probe_value = 33; computed N1.py
- Expected: bytes_of_entry_of_random_state = 51; computed N1.py
- Expected: first_number_of_largest_random_state = 1; computed N1.py
- Expected: second_number_of_largest_random_state = 9223372036854775807; computed N1.py
- Expected: bytes_written_at_needed_minus_needed = 0; computed N1.py
- Expected: bytes_written_below_needed = 0; computed N1.py
- Expected: bytes_written_above_needed_minus_needed = 0; computed N1.py
- Expected: returned_below_needed_minus_needed = 0; computed N1.py
- Expected: state_differences = 0; computed N1.py

### Case 45: restoring a snapshot through the C interface

- Rules: N-FFI.009
- Start: a match of the C interface with the small test parameter file, in which a snapshot tick stands every 10 ticks, with two stored commands `add`, with the stamps 1 and 5, and `probe.ledger_value` 9. The bytes of `ut_snapshot_save` after the tick 3 are kept, and 3 more ticks are computed.
- Action: `ut_snapshot_restore` with the kept bytes. Then with nine changed copies of the kept bytes: without the last byte; with one more byte; with a first key number that equals the count of names of the state registry; with the value of `sim.tick` as a `text` value; with the position of the name `probe.ledger_value` as the first key number of the state entry of `probe.value`; with the last state entry twice; with the player number 2 as the owner of a state entry of a player; without the state entry `random.state`; with the tick number 4 at the start. Then 11 ticks are computed, to the tick 14; before the tick 14 the C program applies the probe command `order` with `content` 12, and after it one with `content` 2. reversible_state_differences compares the state after the restoring with the state after the tick 3; snapshots_after_restore is the count of snapshots of `snapshot.stored` after the restoring; reversible_state_differences_after_rewind compares the state after the rewind with the state after the tick 12
- Expected: returned_by_restore = 0; computed N1.py
- Expected: tick_number_after_restore = 3; computed N1.py
- Expected: reversible_state_differences = 0; computed N1.py
- Expected: commands_stored_after_restore = 1; computed N1.py
- Expected: snapshots_after_restore = 1; computed N1.py
- Expected: tick_number_of_snapshot_after_restore = 3; computed N1.py
- Expected: probe_ledger_value_after_restore = 9; computed N1.py
- Expected: returned_for_cut_bytes = 1; computed N1.py
- Expected: returned_for_one_more_byte = 1; computed N1.py
- Expected: returned_for_name_position_beyond_registry = 1; computed N1.py
- Expected: returned_for_other_value_type = 1; computed N1.py
- Expected: returned_for_name_of_ledger = 1; computed N1.py
- Expected: returned_for_key_twice = 1; computed N1.py
- Expected: returned_for_owner_that_is_no_player = 1; computed N1.py
- Expected: returned_without_random_state = 1; computed N1.py
- Expected: returned_for_other_tick_number = 1; computed N1.py
- Expected: state_differences_after_rejected_restores = 0; computed N1.py
- Expected: rewinds_carried_out = 1; computed N1.py
- Expected: replayed_ticks = 2; computed N1.py
- Expected: tick_number_after_rewind = 12; computed N1.py
- Expected: reversible_state_differences_after_rewind = 0; computed N1.py
- Expected: tick_number_after_rewind_before_restored_tick = 13; computed N1.py

### Case 46: a view through the C interface

- Rules: N-FFI.008
- Start: a match of the C interface after 3 ticks; a probe in `step_work` of the tick 3 reports a probe event with the `amount` 7 to the view of the player 1 and one with the `amount` 8 to the view of the player 0
- Action: `ut_view_read` for the player 1 with the capacity 0, twice. Then `ut_snapshot_save`, and `ut_snapshot_restore` with its bytes. Then `ut_view_read` for the player 1 with the capacities 0, 89, 90 and 90, in this order; then for the player 0 with the capacity 91; then for the player number 2. bytes_needed is the result of the first call, bytes_needed_after_restore the result of the third and bytes_needed_at_second_reading the result of the sixth; byte_differences_to_view_protocol_message compares the bytes of the fifth call with the `view` protocol message of the same fields without its first byte
- Expected: bytes_needed = 90; computed N1.py
- Expected: bytes_needed_after_reading_with_capacity_0 = 90; computed N1.py
- Expected: bytes_needed_after_restore = 90; computed N1.py
- Expected: bytes_written_with_capacity_below_needed = 0; computed N1.py
- Expected: bytes_written_with_capacity_at_needed = 90; computed N1.py
- Expected: bytes_needed_at_second_reading = 40; computed N1.py
- Expected: bytes_written_with_capacity_above_needed = 90; computed N1.py
- Expected: returned_for_player_number_2 = 0; computed N1.py
- Expected: byte_differences_to_view_protocol_message = 0; computed N1.py

### Case 47: the two libraries that encode

- Rules: N-PROTO.009
- Start: the ten values of the first start of case 3. The ten byte sequences of the cases 6 and 58 in which a value fails: a whole number with the bits of the number 1 below the smallest whole number; a count −1; a count above the bytes that follow; a truth byte 2; a type byte that holds the count of value types; the three texts of case 6 that are not in the format; a text without its last byte; a list of the depth 5
- Action: each value is encoded once with the function of `crates/protocol` and once with the function of `crates/sim-ffi`, and each of the ten byte sequences is decoded with both. decode_result_differences is the count of the ten for which one library fails and the other does not; dependencies_of_sim_ffi_on_protocol is the count of lines of the file `Cargo.toml` of `crates/sim-ffi` that name `crates/protocol`
- Expected: values_compared = 10; computed N1.py
- Expected: byte_differences_between_protocol_and_sim_ffi = 0; computed N1.py
- Expected: decode_failures_of_protocol = 10; computed N1.py
- Expected: decode_result_differences = 0; computed N1.py
- Expected: dependencies_of_sim_ffi_on_protocol = 0; computed N1.py

### Case 48: the value types of a setup

- Rules: N-PROTO.010
- Start: a server on the test transport with the welcomed client 0, which sends the client setup with the `player_kinds` computer, computer and no seat eight times, and the test has the server program remove each match that started. The setups differ in one value each: none; `parameter_changes` with one pair, a `list` value of the two `text` values sim.tick.rate and 20; `parameter_changes` with these two `text` values as two entries of the outer list; `parameter_changes` with one pair of three `text` values; `player_count` as the `fixed` value 2; `player_count` as the `truth` value true; `teams` as a list of the `text` values 0 and 1; `map_kind` as the `whole` value 0
- Action: each `setup` is handled
- Expected: started_with_value_types_of_rule = 1; computed N1.py
- Expected: started_with_pair_as_list_of_two_texts = 1; computed N1.py
- Expected: started_with_pair_as_two_entries = 0; computed N1.py
- Expected: started_with_pair_of_three_texts = 0; computed N1.py
- Expected: started_with_fixed_player_count = 0; computed N1.py
- Expected: started_with_truth_as_player_count = 0; computed N1.py
- Expected: started_with_texts_as_teams = 0; computed N1.py
- Expected: started_with_whole_number_as_map_kind = 0; computed N1.py
- Expected: setup_rejected_events = 6; computed N1.py

### Case 49: the value types of the words of a rule file

- Rules: N-PROTO.011, N-PROTO.012, N-PROTO.006
- Start: a test build whose directory `spec` holds one rule file with the event `noted` and the line `Content: amount (whole number, 0 or more), who (player number of the sender), label (the name of the thing), parts (list of whole number), flag (true or false), share (fixed-point number), thing (identifier of a unit), words (list of text)`. The event registry holds the entry `noted` with these eight content values and the value types that N-PROTO.011 gives. Second start: the entry has `label` as a `whole` value. Third start: the entry has `parts` as a list of `text` values. Fourth start: the line holds `size (number of things)` in the place of `amount (whole number, 0 or more)`. Fifth start: the rule file holds a second event `seen` with the line `Content: none` and no entry. Sixth start: the registry holds an entry `heard` that no heading holds. Seventh start: the entry lacks `words`. Eighth start: `protocol.list.depth_max` is 4, the line holds `parts (list of list of list of list of whole number)` in the place of `parts (list of whole number)`, and the entry has `parts` with the value type that these words give. Ninth start: the same with `parts (list of list of list of list of list of whole number)`. Tenth start: the first start, and the event registry also holds a probe event `probe_deep_event` whose content value `parts` is a list of the depth 5 with `whole` values in its innermost lists. Eleventh start: the first start, and the rule file also holds the command `stack` with the line `Arguments: items (list of list of list of list of list of whole number)`, and the command registry holds the entry `stack` with the value type that these words give. Twelfth start: the eighth start with `parts (list of list of list of whole number)`, a list of the depth 3, which is one step below the largest depth. Thirteenth start: the first start, and the command registry also holds a probe command `probe_deep_command` whose argument `items` is a list of the depth 5 with `whole` values in its innermost lists; no heading holds this command. Fourteenth start: the first start, and the event registry also holds a probe event `probe_limit_event` whose content value `parts` is a list of the depth 4, the largest depth, with `whole` values in its innermost lists; no heading holds this event
- Action: the build with each start. Each name that starts with type_number is the type number of the value type that the registry of the first start holds for one content value; the two names of entries belong to `parts` and `words`
- Expected: build_failures = 0; computed N1.py
- Expected: type_number_of_amount = 0; computed N1.py
- Expected: type_number_of_who = 0; computed N1.py
- Expected: type_number_of_label = 3; computed N1.py
- Expected: type_number_of_parts = 4; computed N1.py
- Expected: type_number_of_entries_of_parts = 0; computed N1.py
- Expected: type_number_of_flag = 2; computed N1.py
- Expected: type_number_of_share = 1; computed N1.py
- Expected: type_number_of_thing = 0; computed N1.py
- Expected: type_number_of_entries_of_words = 3; computed N1.py
- Expected: build_failures_with_other_value_type = 1; computed N1.py
- Expected: build_failures_with_other_value_type_of_entries = 1; computed N1.py
- Expected: build_failures_with_other_first_words = 1; computed N1.py
- Expected: build_failures_with_heading_without_entry = 0; computed N1.py
- Expected: build_failures_without_heading = 1; computed N1.py
- Expected: build_failures_with_missing_content_value = 1; computed N1.py
- Expected: build_failures_with_list_at_depth_limit = 0; computed N1.py
- Expected: build_failures_with_list_above_depth_limit = 1; computed N1.py
- Expected: build_failures_with_probe_event_above_depth_limit = 1; computed N1.py
- Expected: build_failures_with_command_above_depth_limit = 1; computed N1.py
- Expected: build_failures_with_list_below_depth_limit = 0; computed N1.py
- Expected: build_failures_with_probe_command_above_depth_limit = 1; computed N1.py
- Expected: build_failures_with_probe_event_at_depth_limit = 0; computed N1.py

### Case 50: byte sequences that reach the server during the acts

- Rules: N-SERVER.012, N-SERVER.009
- Start: the two-client match after the tick 3. While the tick 4 is computed, a probe in `step_work` lets a `command` `add` of client 0 with the `content` 5 reach the server. While the server sends the `view` of client 0 in act (a), the test transport lets a `command` `add` of client 1 with the `content` 6 and then a `request` `message` of client 1 with the `recipients` all and the `text` hi reach the server. While the server takes the first `command` in act (f), the test transport lets a `command` `add` of client 0 with the `content` 7 reach the server. Every `command` carries the rewind count 0. Second start: the first start without the `command` with the `content` 7, and after the tick 3, before the tick 4 is computed, client 0 has sent the command `pause`, which is applied in the tick 4, so that the reading of act (b) after the tick 4 finds the match paused. While the match is paused, client 0 sends a `command` `add` with the `content` 8, and client 1 then sends a `request` `resume`. Third start: the second start in a match whose client setup holds the `pause_orders` allowed
- Action: the tick 4 and the acts after it. The test records in which order these five things happen: client 1 is sent its `view`; client 1 is sent the `event` of the request; the server stores the first, the second and the third command. The three stamps are the stamps of the three stored commands. The names that end with with_pause belong to the second start and the names that end with with_orders_allowed to the third. In both, each name that starts with stored belongs to one of the three `add` commands and each name that starts with stamp to a stored command; event_messages counts the `event` protocol messages `message_received` that the clients 0 and 1 received for the request; ticks_in_pause is `sim.tick` at the moment at which the server waits in act (d), and ticks_after_resume is `sim.tick` at the moment at which the server waits in act (g) after the `resume`, which ends the pause as part (c) of F-SETUP.033 states
- Expected: commands_stored = 3; computed N1.py
- Expected: position_of_view = 1; computed N1.py
- Expected: position_of_request = 2; computed N1.py
- Expected: position_of_first_command = 3; computed N1.py
- Expected: position_of_command_that_arrived_in_act_a = 4; computed N1.py
- Expected: position_of_command_that_arrived_in_act_f = 5; computed N1.py
- Expected: stamp_of_first_command = 5; computed N1.py
- Expected: stamp_of_command_that_arrived_in_act_a = 5; computed N1.py
- Expected: stamp_of_command_that_arrived_in_act_f = 5; computed N1.py
- Expected: arrival_count_of_player_0 = 2; computed N1.py
- Expected: arrival_count_of_player_1 = 1; computed N1.py
- Expected: stored_of_first_command_with_pause = 1; computed N1.py
- Expected: stamp_of_first_command_with_pause = 5; computed N1.py
- Expected: stored_of_command_that_arrived_in_act_a_with_pause = 1; computed N1.py
- Expected: stamp_of_command_that_arrived_in_act_a_with_pause = 5; computed N1.py
- Expected: stored_of_command_sent_during_pause_with_pause = 0; computed N1.py
- Expected: event_messages_with_pause = 2; computed N1.py
- Expected: ticks_in_pause_with_pause = 4; computed N1.py
- Expected: ticks_after_resume_with_pause = 5; computed N1.py
- Expected: stored_of_first_command_with_orders_allowed = 1; computed N1.py
- Expected: stamp_of_first_command_with_orders_allowed = 5; computed N1.py
- Expected: stored_of_command_that_arrived_in_act_a_with_orders_allowed = 1; computed N1.py
- Expected: stamp_of_command_that_arrived_in_act_a_with_orders_allowed = 5; computed N1.py
- Expected: stored_of_command_sent_during_pause_with_orders_allowed = 1; computed N1.py
- Expected: stamp_of_command_sent_during_pause_with_orders_allowed = 5; computed N1.py
- Expected: event_messages_with_orders_allowed = 2; computed N1.py
- Expected: ticks_in_pause_with_orders_allowed = 4; computed N1.py
- Expected: ticks_after_resume_with_orders_allowed = 5; computed N1.py

### Case 51: the headless server program

- Rules: N-SERVER.023
- Start: a match file with the base setup, the tick count 20 and no command; the headless server program receives its path as its one argument. Second start: the match file holds one probe command with the stamp 0, which F-TICK.007 rejects. Third start: the path of a file that does not exist. Fourth start: two arguments, each the path of the match file. Fifth start: the setup of the match file has the `player_count` 1, which match setup rejects
- Action: the program runs with each start. The two numbers of a line are the two numbers that the program writes to its standard output; lines_written counts the lines of its standard output
- Expected: exit_code = 0; computed N1.py
- Expected: lines_written = 1; computed N1.py
- Expected: first_number_of_line = 20; computed N1.py
- Expected: second_number_of_line = 0; computed N1.py
- Expected: exit_code_with_rejected_command = 0; computed N1.py
- Expected: second_number_of_line_with_rejected_command = 1; computed N1.py
- Expected: exit_code_for_absent_file = 1; computed N1.py
- Expected: lines_written_for_absent_file = 0; computed N1.py
- Expected: exit_code_for_two_arguments = 1; computed N1.py
- Expected: lines_written_for_two_arguments = 0; computed N1.py
- Expected: exit_code_for_rejected_setup = 1; computed N1.py
- Expected: lines_written_for_rejected_setup = 0; computed N1.py

### Case 52: a connection that ends

- Rules: N-SERVER.021, N-SERVER.005, N-SERVER.003
- Start: the two-client match with a welcomed client 2 that has no seat, after the tick 2. The test ends the connection of client 1. A probe reports a probe event with the `amount` 7 to the view of the player 1 in `step_work` of the tick 3. After the tick 3, client 0 sends a `request` `message` with the `recipients` all and the `text` hi. After the tick 5 the test has the server program remove the match and ends the connection of client 0. A client 3 then sends a `hello`, and client 2 then sends the client setup with the `player_kinds` human, computer and the one seat 2. Second start: the two-client match; after the tick 3, client 1 sends the command `pause`, so that the pause of the player 1 runs after the tick 4, and the test then ends the connection of client 1. Third start: the two-client match; after the tick 3, client 0 sends the command `pause`, and during the pause the test ends the connection of client 1 and leaves the test clock where it stands. Fourth start: the two-client match after the tick 2; client 1 sends the command `surrender`, the tick 3 is computed, and the test ends the connection of client 1. Fifth start: the fourth start without the `surrender`
- Action: the acts in this order, with 3 ticks after the end of the connection. state_differences is counted over the handling of the report that the connection has ended. events_held_for_player_1 is the count of events in the view event list of the player 1 after the views of the tick 3 have been sent. The names that count views and protocol messages of the clients 0 and 1 count from the end of the connection of client 1. In the second and in the third start, the two names that start with ticks_after are `sim.tick` at the moment at which the server waits again after it has handled the report: in the second start part (c) of F-SETUP.029 ends the pause, and in the third start the pause has no waiting player and lasts (F-SETUP.033). In the fourth and in the fifth start the test reads `match.departed` of the player 1 after the report, written as 1 for true; state_differences_after_surrender is counted over the handling of the report in the fourth start
- Expected: state_differences = 0; computed N1.py
- Expected: views_of_client_1 = 0; computed N1.py
- Expected: views_of_client_0 = 3; computed N1.py
- Expected: events_held_for_player_1 = 0; computed N1.py
- Expected: event_messages_of_client_0 = 1; computed N1.py
- Expected: event_messages_of_client_1 = 0; computed N1.py
- Expected: match_removed_messages_of_client_1 = 0; computed N1.py
- Expected: match_removed_messages_of_client_0 = 1; computed N1.py
- Expected: started_by_client_2_after_end_of_client_0 = 1; computed N1.py
- Expected: connection_number_of_client_3 = 3; computed N1.py
- Expected: ticks_in_pause_of_player_1 = 4; computed N1.py
- Expected: ticks_after_end_of_connection_of_pause_player = 5; computed N1.py
- Expected: ticks_after_end_of_connection_of_other_player = 4; computed N1.py
- Expected: departed_of_player_1_after_surrender = 1; computed N1.py
- Expected: departed_of_player_1_without_surrender = 0; computed N1.py
- Expected: state_differences_after_surrender = 1; computed N1.py

### Case 53: the values that the server program keeps

- Rules: N-SERVER.022
- Start: the match of case 24, in which the rewind is carried out after the tick 27. The names of the values of N-SERVER.022 in the source text of the server program are given to the test
- Action: the ticks of case 24. connections_welcomed is read directly before the reading of F-SNAP.009 and directly after the rewind has ended. The due time is read directly before the reading of F-SNAP.009 and directly before the first replayed tick starts; N-SERVER.013 changes it from that moment on; entries_of_state_registry_for_server_values is the count of entries of the state registry that name a value of N-SERVER.022, and state_entries_of_snapshot_minus_registry is the count of state entries of the full snapshot of the tick 0 whose name the state registry lacks
- Expected: connections_welcomed_before_rewind = 2; computed N1.py
- Expected: connections_welcomed_after_rewind = 2; computed N1.py
- Expected: due_time_differences_by_rewind = 0; computed N1.py
- Expected: player_number_in_view_of_client_1_after_rewind = 1; computed N1.py
- Expected: entries_of_state_registry_for_server_values = 0; computed N1.py
- Expected: state_entries_of_snapshot_minus_registry = 0; computed N1.py

### Case 54: a match that a rule has ended

- Rules: N-SERVER.024, N-SERVER.017
- Start: the two-client match, and a client 2 that is not welcomed. A probe in `step_work` of the tick 3 ends the match as a rule of `S5-zone-victory.md` ends it, and it reports a probe event with the `amount` 7 to the view of the player 0. While the tick 3 is computed, a probe lets a `hello` of client 2 and then the client setup of client 0 with the seats 0, 1 reach the server. The test in code that replaces the probe by a rule is written when `S5-zone-victory.md` exists
- Action: the tick 3 and the acts after it; the test clock is then set forward by 3 tick durations. The five positions are those of the byte sequences that the server sends after `step_commands` of the tick 3 has started. ticks_of_ended_match_after_end is the count of ticks of the first match that the server computes after the tick 3
- Expected: position_of_view_of_client_0 = 1; computed N1.py
- Expected: position_of_view_of_client_1 = 2; computed N1.py
- Expected: position_of_match_removed_of_client_0 = 3; computed N1.py
- Expected: position_of_match_removed_of_client_1 = 4; computed N1.py
- Expected: position_of_answer_to_hello = 5; computed N1.py
- Expected: answer_kind_of_hello = 4; computed N1.py
- Expected: events_in_last_view_of_client_0 = 1; computed N1.py
- Expected: tick_number_of_last_view = 3; computed N1.py
- Expected: ticks_of_ended_match_after_end = 0; computed N1.py
- Expected: matches_started_from_waiting_setup = 1; computed N1.py
- Expected: tick_number_of_first_view_of_second_match = 0; computed N1.py

### Case 61: a pause in the tick in which a rule ends the match

- Rules: N-SERVER.024, F-SETUP.028, F-SETUP.033
- Start: the match of case 54, without the setup of client 0. The client of the player 0 sends a `pause` that receives the stamp 3, and the probe in `step_work` of the tick 3 ends the match. While the tick 3 is computed, the `hello` of client 2 and a `resume` of the client of the player 1 reach the server
- Action: the tick 3 and the acts after it. The pause starts after the views of the tick 3; the waiting `resume` of the player 1 is handled before the server waits for the end of the pause, and it is one agreement of one waiting player, so it ends the pause. The five positions are those of the byte sequences that the server sends after `step_commands` of the tick 3 has started
- Expected: pauses_started_after_end = 1; computed N1.py
- Expected: position_of_view_of_client_0 = 1; computed N1.py
- Expected: position_of_view_of_client_1 = 2; computed N1.py
- Expected: position_of_match_removed_of_client_0 = 3; computed N1.py
- Expected: position_of_match_removed_of_client_1 = 4; computed N1.py
- Expected: position_of_answer_to_hello = 5; computed N1.py
- Expected: match_removed_before_the_end_of_the_pause = 0; computed N1.py

### Case 55: the values that the bridge hands to a script

- Rules: N-BRIDGE.009, N-BRIDGE.001
- Start: the local match. A probe in `step_work` of the tick 1 reports to the view of the player 0 a probe event with the `amount` 7, a `probe_ratio_event` with the `ratio` 1.5, and a `probe_ratio_event` whose `ratio` has the raw value two to the power 53, plus 1. After the tick 1 the script sends a `request` `message` with the `recipients` all and the `text` hi
- Action: the tick 1 and one frame. The names that end with handed are the Godot values of the content of the three events of the view, in their order; keys_of_event counts the keys of the first `Dictionary` of `events`; signals_for_events_of_view counts the signals `event_received` whose name is the name of a probe event
- Expected: events_in_view_of_tick_1 = 3; computed N1.py
- Expected: keys_of_event = 2; computed N1.py
- Expected: amount_handed = 7; computed N1.py
- Expected: ratio_handed = 1.5; computed N1.py
- Expected: ratio_at_equal_distance_handed = 2097152; computed N1.py
- Expected: signals_for_events_of_view = 0; computed N1.py
- Expected: signals_for_message = 1; computed N1.py
- Expected: keys_of_content_of_message = 3; computed N1.py
- Expected: sender_handed = 0; computed N1.py

### Case 56: counts and pointers of the C interface

- Rules: N-FFI.011
- Start: a match of the C interface after 3 ticks; a probe in `step_work` of the tick 3 reports a probe event with the `amount` 7 to the view of the player 1. The byte sequence of case 42 has 43 bytes
- Action: `ut_command_apply` for the player 1 with the byte sequence and the count −1, and with the null pointer and the count 43. `ut_snapshot_save` with the capacity −1, and with the null pointer as the buffer and a capacity 1 above the count needed. `ut_snapshot_restore` with the null pointer and the count 1. `ut_view_read` for the player 1 with the capacity −1, then with the null pointer as the buffer and the capacity 90, then with a buffer of the capacity 0. `ut_match_create` with the null pointer as the setup and the count 10, and with the null pointer as the pointer to the caller table and the setup of the C cases; calls_of_caller_table_for_null_caller_table counts the calls of the three functions of the caller table of the test during the second of these calls. state_differences is counted over all calls
- Expected: returned_by_command_apply_for_count_below_0 = 1; computed N1.py
- Expected: returned_by_command_apply_for_null_bytes = 1; computed N1.py
- Expected: commands_stored = 0; computed N1.py
- Expected: returned_by_snapshot_save_for_capacity_below_0 = 0; computed N1.py
- Expected: returned_by_snapshot_save_for_null_buffer_minus_needed = 0; computed N1.py
- Expected: bytes_written_for_null_buffer = 0; computed N1.py
- Expected: returned_by_snapshot_restore_for_null_bytes = 1; computed N1.py
- Expected: returned_by_view_read_for_capacity_below_0 = 0; computed N1.py
- Expected: returned_by_view_read_for_null_buffer = 90; computed N1.py
- Expected: bytes_needed_after_reading_with_null_buffer = 90; computed N1.py
- Expected: matches_created_from_null_setup = 0; computed N1.py
- Expected: matches_created_from_null_caller_table = 0; computed N1.py
- Expected: calls_of_caller_table_for_null_caller_table = 0; computed N1.py
- Expected: state_differences = 0; computed N1.py

### Case 57: memory that the caller refuses, and two caller tables

- Rules: N-FFI.003, N-FFI.004
- Start: a caller table whose `allocate` returns the null pointer from its first call. Second start: a caller table whose `allocate` returns the null pointer from the first call that is made inside the first call of `ut_tick_step`. Third start: a match exists; `ut_match_create` is called with the same caller table, then with a caller table whose `allocate` is another function; both matches of the first table are then destroyed, and `ut_match_create` is called with the second table
- Action: `ut_match_create` with the first start; `ut_match_create` and one call of `ut_tick_step` with the second; the calls of the third. abort_calls is the count of calls of `ut_abort`
- Expected: matches_created_when_allocate_refuses = 0; computed N1.py
- Expected: allocations_not_released_when_allocate_refuses = 0; computed N1.py
- Expected: abort_calls_in_match_create = 0; computed N1.py
- Expected: abort_calls = 1; computed N1.py
- Expected: matches_created_with_same_table = 1; computed N1.py
- Expected: matches_created_with_other_table_while_match_exists = 0; computed N1.py
- Expected: matches_created_with_other_table_after_destroy = 1; computed N1.py

### Case 58: the depth of a list

- Rules: N-PROTO.005, N-PROTO.003
- Start: `protocol.list.depth_max` is 4. Three `request` protocol messages of a client with the name `a` and one argument `b`: a list of the depth 4, which holds one list that holds one list that holds one empty list; a list of the depth 3; a list of the depth 5. The list of the depth 5 also in an `event` protocol message of a server. A `request` with two arguments, each a list of the depth 4
- Action: each byte sequence is decoded
- Expected: list_depth_limit = 4; computed N1.py
- Expected: decoded_list_at_depth_limit = 1; computed N1.py
- Expected: decoded_list_below_depth_limit = 1; computed N1.py
- Expected: decoded_list_above_depth_limit = 0; computed N1.py
- Expected: decoded_list_above_depth_limit_from_server = 0; computed N1.py
- Expected: decoded_two_lists_at_depth_limit = 1; computed N1.py

### Case 59: the tick duration of a match and of the bridge

- Rules: N-SERVER.013, N-BRIDGE.006
- Start: a server on the test transport with the welcomed client 0, which sends the client setup with the `player_kinds` computer, computer, no seat and the `parameter_changes` (sim.tick.rate, 40); the test clock stands at 0 when the seat table is set, and the test sets it to 24999999 and then to 25000000 nanoseconds. Second start: a test parameter file in which `sim.tick.rate` is 2000000000; a server with clients computes 5 ticks of the same setup without `parameter_changes` while the test clock stands at 0, and a bridge of that build holds the views of the ticks 1 and 2 with the rewind count 0
- Action: the server runs. In the second start waits_for_due_time counts the moments at which the server waits in act (g), and `draw_fraction` is called in the frame that handed over the view of the tick 2
- Expected: tick_duration_of_match_with_changed_rate = 25000000; computed N1.py
- Expected: ticks_one_nanosecond_before_due_time = 0; computed N1.py
- Expected: ticks_at_due_time = 1; computed N1.py
- Expected: tick_duration_with_rate_above_one_thousand_million = 0; computed N1.py
- Expected: ticks_at_clock_0_with_tick_duration_0 = 5; computed N1.py
- Expected: waits_for_due_time = 0; computed N1.py
- Expected: fraction_with_tick_duration_0 = 1; computed N1.py

### Case 60: the depth of a list in a snapshot of the C interface

- Rules: N-FFI.009, N-PROTO.009
- Start: `protocol.list.depth_max` is 4. A match of the C interface whose build also holds the probe value `probe.nest`: a state value of the reversible state, owned by the match, whose form is a collection of collections to the depth 5, with whole numbers as the entries of the innermost collections. A probe sets it at the start of the match to a collection that holds one collection, which holds one collection, which holds one collection, which holds one empty collection. 3 ticks are computed
- Action: `ut_snapshot_save`; then `ut_snapshot_restore` with its bytes; then `ut_snapshot_restore` with a changed copy of these bytes in which the innermost list of the state entry of `probe.nest` holds one empty list, which the form of the state value does not allow. depth_of_list_of_probe_nest is the depth of the innermost list of that state entry in the bytes of `ut_snapshot_save`, and bytes_of_entry_of_probe_nest the count of bytes of that state entry; reversible_state_differences compares the state after the first restoring with the state before it
- Expected: list_depth_limit = 4; computed N1.py
- Expected: depth_of_list_of_probe_nest = 5; computed N1.py
- Expected: bytes_of_entry_of_probe_nest = 69; computed N1.py
- Expected: returned_by_restore = 0; computed N1.py
- Expected: reversible_state_differences = 0; computed N1.py
- Expected: returned_for_list_deeper_than_form = 1; computed N1.py

## 10. Questions for the owner

- Q-N1-001 (written for the recommended option)
- Q-N1-002 (written for the recommended option)
- Q-N1-003 (written for the recommended option)
- Q-N1-004 (written for the recommended option)
- Q-F2-003
- Q-F2-005 (written for the recommended option)
- Q-F3-003
- Q-F3-014
- Q-F3-015 (written for the recommended option)

## 11. Choices of the specification

| Choice | Rule | Why a player cannot see or use the difference |
|---|---|---|
| The library `crates/sim-ffi` holds a second set of functions that encode and decode a value, beside those of `crates/protocol`, and `crates/sim` holds the two registries | N-PROTO.009 | Which library holds a function changes no byte and no outcome: case 47 compares the bytes of the two libraries. §19.3 places the encoding in `crates/protocol` and lets `crates/sim-ffi` depend on `crates/sim` alone, so the C interface cannot call it |
| The kinds of protocol message, their numbers and their fields; a whole number as eight bytes with the lowest first; a type byte before each argument and each setup value | N-PROTO.002, N-PROTO.003, N-PROTO.004, N-PROTO.008 | A player never sees a byte. Every client of one protocol version reads the same bytes in the same way |
| A byte sequence that cannot be decoded, that has more bytes than the limit for a client or that the sender is not allowed to send is dropped, and nothing else happens | N-PROTO.005, N-SERVER.004, N-BRIDGE.005 | The game of a player sends no such byte sequence; the case arises only from a changed client, whose bytes then change nothing |
| The program holds a list of all commands with their arguments and a list of all events with their content, and the build compares both with the rule files; the first words inside a bracket of a rule file give the value type | N-PROTO.006, N-PROTO.011, N-PROTO.012 | A failed build never reaches a player. The rule that rejects a command with wrong arguments exists for a changed client: the game sends only commands of the list |
| A client and a server compare one number, the protocol version, when a connection starts, and the server refuses a client with another number | N-SERVER.003 | A client of another protocol version cannot read the bytes of the server, so no match can be played between them. The check of the version of the game that a player sees is a rule of `N3-network-online-services.md` (`PLAN.md`, gap `GO-05`) |
| The seats of a setup name the connection of each human player, and the seat table ties connections to player numbers | N-SERVER.006, N-SERVER.008 | The rule fixes how the choice is carried, not who chooses: which person plays which player is decided where the setup is made (`Q-N1-002`) |
| A setup value has one value type, and a pair of `parameter_changes` is a list of two texts | N-PROTO.010 | A player never sees a byte; the game of a player sends the value types of the rule |
| A list inside a protocol message has a largest depth | N-PROTO.005, N-BRIDGE.004 | No command and no setup of the rule files holds a list of a greater depth than a list of lists; the limit stops a changed client, whose bytes then change nothing |
| If the random source of the operating system gives no bytes, the setup is rejected | N-SERVER.007 | An operating system on which the game runs gives these bytes; a seed that is not random would let a player compute the draws (`Q-F3-014`) |
| The seed is formed from as many random bytes as a whole number has, without the highest bit | N-SERVER.007 | Every seed from 0 to the largest whole number is equally likely, and no player learns the seed during the match (`Q-F3-014`) |
| A command with wrong arguments or of a client without a player is rejected when the server receives it, before it is stored | N-SERVER.009 | The game of a player sends no such command. Rejecting it later, when it is applied, would change nothing a player sees |
| The order of the acts between two ticks: the views, the reading of the pause, the waiting byte sequences that are no command, the wait for the pauses, the rewind, the waiting commands, the wait for the due time | N-SERVER.012 | §5.8 places a pause before a rewind of the same tick, and F-SETUP.028 and F-SNAP.009 state that order. The views are sent first so that every player sees the tick in which the pause was ordered while the match is paused. Another place for the handling of a request moves it by less than one tick, 0.05 s at the provisional tick rate |
| One view is sent to each client after every tick | N-SERVER.014 | §19.4 states that Godot places each object between its last two tick positions, so a client needs the positions of every tick. Fewer views would delay what a player sees by a further tick; the rule sends as many as the tick rate allows |
| The view of the tick in which a rewind was ordered is sent before the rewind, with the events of that tick. A rewind that has no replayed tick is followed by one sending of the views | N-SERVER.012, N-SERVER.014 | The notice of the rewind (§15.4) is one of these events, and the player sees it before the shown replay starts. Without the one sending, a client would not learn the state after a rewind that goes exactly to a snapshot before the next tick |
| After the last replayed tick of a rewind the server does not wait in the rewind; it waits for the due time once, in act (g) | N-SERVER.012, N-SERVER.013 | The last replayed tick is followed by the next tick after one tick duration, as every tick is. A second wait would hold the match for 0.05 s more at the provisional tick rate |
| A `command` that reaches the server after the waiting commands were taken is received before the next tick, behind the requests that reached the server before it | N-SERVER.012 | It is applied in the same tick as a command that reached the server a moment earlier |
| A server with clients starts each tick one tick duration after the one before; a server that is late by more than one tick duration does not compute the missed ticks in a burst | N-SERVER.013 | The game time then passes at the tick rate. The second half applies only when the computer of the server cannot compute a tick in its duration, which §19.4 excludes by a factor of 20 |
| The clock of the pace counts whole nanoseconds, and the tick duration is rounded down to a whole nanosecond | N-SERVER.013, N-BRIDGE.006 | At 20 ticks per second the division leaves no remainder; at another tick rate the rounding is below one nanosecond for each tick |
| An event that is reported outside a tick, such as a text message during a pause, is sent at once and not with the next view | N-SERVER.016 | No view is sent during a pause, so the text message would otherwise arrive only when the pause has ended |
| The server program removes a match only on an order of the program that holds it or after the tick in which a rule ended the match | N-SERVER.017 | For the in-process server the order is the leaving of the match by the person whose game holds it. When a match over a network ends for the other players is a rule of `N3-network-online-services.md`. What a player sees after a rule has ended the match is the subject of `Q-N1-004` (N-SERVER.024) |
| The jobs run on as many threads as the computer has processors | N-SERVER.018 | F-JOBS.005 makes the result of a tick the same for every thread count |
| The names of the two Godot classes, of their methods and signals, and of the file that names the library | N-BRIDGE.001, N-BRIDGE.002, N-BRIDGE.003, N-BRIDGE.004, N-BRIDGE.005, N-BRIDGE.008 | A player sees no name of the program |
| A script cannot send a fixed-point number: a Godot floating-point number is not converted | N-BRIDGE.004 | No command of §18.10 carries a fraction that a script would have to compute; a script that held such a number would hold a number that decides an outcome (§19.3) |
| The ratio between the two views is the real time since the latest view was handed over, divided by the tick duration, and it is 1 after a rewind and after a pause | N-BRIDGE.006 | §19.6 states that the client moves between the last two views. Another ratio moves a drawn position by less than the way of one tick; after a rewind the world is drawn at once where it was restored |
| The C interface has nine functions with the names and types of the rules; memory and jobs reach it through three function pointers | N-FFI.002, N-FFI.003, N-FFI.004 | §19.3 states that the interface is unused on PC, so no player of the game runs it |
| A match of the C interface is not paused, takes no command for a rewind count, and ends the program when memory runs out | N-FFI.002, N-FFI.003, N-FFI.005 | The interface is unused on PC. The program that calls it stands in the place of the server and carries out the pause and the check of N-SERVER.010 itself when a console port is made |
| The byte form of a snapshot of the C interface; restoring it makes the restored state the one stored snapshot and removes the stored commands of later ticks | N-FFI.007, N-FFI.009 | The interface is unused on PC. The form holds every state entry of the reversible state, so a restored state is the saved state in every bit; a rewind after the restoring goes back to the restored tick at most |
| The declarations of the header file, the failure value of each function for a count below 0 and for a null pointer, the function `ut_abort`, and one caller table for all matches that exist together | N-FFI.004, N-FFI.010, N-FFI.011 | The interface is unused on PC, so no player of the game runs it |
| An in-process server without clients sends the bridge the views of the player 0 | N-SERVER.020 | No player plays a match file: the automated build runs one in Godot and counts the views (A-CI.029) |
| The headless server program ends with the exit code 0 or 1 and writes one line | N-SERVER.023 | A player starts no headless server program with a match file |
| The server keeps the seat of a connection that has ended and sends it nothing | N-SERVER.021 | The rule changes no state value; what the other players and the absent person see is the subject of `Q-N1-003` |
| The bridge hands a fixed-point number to a script as the nearest Godot `float`, and the content of an event as a `Dictionary` | N-BRIDGE.009 | A script draws the number and computes no outcome from it (§19.3); the difference to the exact number is below one part in two to the power 52 |
| `end_match` returns when the server has stopped, and the signals of the last byte sequences are emitted inside the call | N-BRIDGE.008 | The call waits for the end of one tick at most, 0.05 s at the provisional tick rate, at the moment at which the player leaves the match |
| A `command` that waited when the reading of the pause found the match paused keeps waiting through the pause and is taken after it, also where the match refuses orders during a pause. A `command` that reaches the server while the match is paused is treated at once | N-SERVER.012 | The waiting command was sent before any game showed the pause, so the player gave it to a running match. If a rewind follows the pause, the command is rejected with every other waiting command (F-SNAP.021) |
| The largest depth of a list does not hold for the bytes of a snapshot of the C interface, and the build fails for a command or an event whose list is deeper than it | N-PROTO.009, N-PROTO.011, N-FFI.009 | The C interface is unused on PC (§19.3), and the program that calls it is no changed client. A failed build never reaches a player |
| The bridge divides by a tick duration that it forms from the tick rate of its build | N-BRIDGE.006 | F-PARAM.008 lets no match with a human player change a parameter (`Q-F3-003`), so the tick duration of the bridge is the tick duration of every match that a person plays |
| The automated build builds the C interface for the target `aarch64-unknown-none` and links a C program with it | N-FFI.001 | A failed build never reaches a player. §19.3 states that the library is kept compiling, and the Switch uses a 64-bit ARM processor (§19.8) |

## 12. Change history

- Version 1, 2026-12-10: first version, task `PP1-05a`.
- Version 2, 2026-12-10: corrected after the reviews `docs/tasks/PP1-05b-review.md` and `docs/tasks/PP1-05c-review.md`, task `PP1-05d`: 12 new rules (N-PROTO.009 to N-PROTO.012, N-SERVER.020 to N-SERVER.024, N-BRIDGE.009, N-FFI.010 and N-FFI.011), 13 new cases (47 to 59), §5.8 in the header with its 74 coverage rows, `A1-automated-build.md` in the line "Needs", one new parameter, two new questions `Q-N1-003` and `Q-N1-004`.
- Version 3, 2026-12-10: corrected after the closing review `docs/tasks/PP1-05e-review.md`, task `PP1-05f`: the eight differences E 1 to E 8. Changed rules: N-PROTO.009, N-PROTO.011, N-SERVER.012, N-SERVER.022, N-BRIDGE.006 (the line `Question:`), N-FFI.009 and N-FFI.011. Changed cases: 49, 50 and 56; new case 60. One row of section 8 for N-SERVER.023, `Q-F3-003` in section 10, two rows of section 11.
- Version 4, 2026-12-10: corrected after the second closing review `docs/tasks/PP1-05g-review.md`, task `PP1-05h`: the differences G 1 to G 3 (G 4 and G 5 are corrected in `spec/questions.md`). Changed rule: N-SERVER.022, the entry of the pause and two sentences about the state value `match.paused`. Changed case: 49, three new starts, the twelfth to the fourteenth, with three expected numbers.
- Version 5, 2026-12-10: status "reviewed" after the third closing review `docs/tasks/PP1-05i-review.md`, task `PP1-05i`, which found no open difference. No rule and no case changed.
- Version 6, 2026-12-10: brought in line with the owner's answers of 2026-12-10 (`docs/decisions/2026-12-10-form-answers.md`, `docs/decisions/2026-12-10-gdd-changes-applied.md`) by the change procedure, task `PP1-22`. Status "draft" until the closing review. Changed rules: N-PROTO.010 (the named values of a setup follow F-SETUP.001), N-SERVER.011 (the argument `player`), N-SERVER.012 (new order of the acts: the views, the reading of the pause, the pauses, the rewind with the views of its replayed ticks, the waiting commands), N-SERVER.013 (the pace of the replayed ticks), N-SERVER.014 and N-SERVER.016 (views and events of replayed ticks), N-SERVER.017 and N-BRIDGE.008 (the moment of a waiting removal), N-SERVER.020, N-SERVER.021 (the end of a connection and a pause, `match.departed`), N-SERVER.022 (the agreement set, the block sets, the kept messages) and N-SERVER.024. Changed cases: 4, 21, 24, 26, 35, 50, 52 and 53. The coverage table follows the sentences of the changed GDD. `Q-F2-005` and `Q-F3-015` in section 10.
- Version 7, 2026-12-10: corrected after the reviews `docs/tasks/PP1-21b-review.md` and `docs/tasks/PP1-21c-review.md`, task `PP1-21d`, and set to "reviewed" (`docs/decisions/2026-12-10-faster-procedure.md`, section 2). N-SERVER.024 makes the reading of F-SETUP.028 and the wait for the pause after the tick in which a rule ended the match, before the reading of F-SNAP.009, and handles the waiting direct requests and reports of an ended connection before that wait; the other waiting byte sequences still wait until after the removal (difference 7 of `PP1-21c`); for the place of a recorded act of F-SETUP.050 its acts (c), (d) and (e) count as those of N-SERVER.012 (difference 5 of `PP1-21c`). New case 61. The coverage table follows the sentences of §5.8 that `PP1-21d` changed or added (differences 3, 4, 12, 13, 14 and 20 of `PP1-21b`).
- Version 8, 2026-12-12: step a of task `HX-13`: case 40 names the map of 2 S cells and one row and the neighbour probe of section 9 of `F1-numbers-time-jobs.md` (version 19), in place of the one-row map and the parallel probe of a case of version 17 that no longer exists (defect line of `HX-12`, difference 4 of `docs/tasks/HX-12-review.md`); case 17 starts with `map_height` 129, because part (f) of F-SETUP.005 (version 7 of `F3-parameters-match-setup.md`) rejects a symmetric map for four players with an even height. No rule changed; the status stays "reviewed".
