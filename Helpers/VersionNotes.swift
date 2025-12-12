//
//  VersionNotes.swift
//  Swap It
//
//  Created by Andrew Mascolo on 5/6/23.
//

import Foundation

struct Version {
	let ver: String
	let notes: String
}

let versionNotes:[Version] = [
	Version(ver: "0.1", notes: """
Created game logic
Added Basic UI
"""),
	Version(ver: "0.2", notes: """
Minor color changes
Added Level Label
Added Score Label
Added Moves Label
Added restart button
Added grid gameover animation
"""),
	Version(ver: "0.3", notes: """
Got feedback from friends
Changed "Samples" to "Goal" - Don
Changed Level and Time Remaining constraints - Travis
Fixed layout for Iphone Support - Travis
Moved Goal above Player when in portrait mode - Aryk
Added Final score and level to gameover screen
"""),
	Version(ver: "0.4", notes: """
Added color to Time Remaining for better visuals
Added game types, Linear and Non-Linear (determins how the grid is expanded)
Added score multiplier based on time remaining. x3 for green time, x2 orange time and x1 red time
Starting code cleanup to separate files
"""),
	Version(ver: "0.4.01", notes: "Fixed issue where middle cells were not able to be selected."),
	Version(ver: "0.5", notes: """
Added Highscores
Changed shape of "Block" to more like a gem
Changed Linear and Non-Linear to Game A, Game B
Game settings (Gear Icon) now changes how the game starts
"""),
	Version(ver: "0.5.1", notes: """
Fixed layout for iPhone support
Added sound effects
"""),
	Version(ver: "0.5.2", notes: """
Removed fake player scores
Now you will only see the top 5 scores for each type
Slight change to how score is calculated
Added score increase visual, duration is 2 seconds
Every 10 levels, time increases by 10 seconds
"""),
	Version(ver: "0.6", notes: """
Additional game types added (Time Attack and Limit Breaker)
Home screen changed to accommodate new game types
Settings view controller removed (The Cog next to the start button)
Minor game mechanics changed based on game type
"""),
	Version(ver: "0.7.0", notes: """
New Icons
New background
"""),
	Version(ver: "0.7.1", notes: """
Easy and Time Attack use an indexed array to build the images/shapes per row, whereas Hard and Limit Breaker use a random index per row.
Fixed iPhone Congratulations text when playing Limit Breaker.
Removed player name entry when the play fails to reach the set limit when playing Limit Breaker.
"""),
	Version(ver: "0.7.2", notes: """
Finally added swapping animation
Hide "End Game" button when Game Over screen is shown
"""),
	Version(ver: "0.7.3", notes: """
Swapping animation caused a weird bug where the swapping anything with the very first block would cause that block to end up behind the other block it was swapped with.
Added a new level label when starting a level, also tied in the fade in and fade out animation with the level/timer reset
"""),
	Version(ver: "0.7.4", notes: "Added a continue option for both Easy and Hard Modes, Time Attack and Limit Breaker do NOT have this continue feature."),
	Version(ver: "0.7.5", notes: """
Added Audio loops for background music.
Epic Synthline Synth by Sahmaoui Abdessamie, Free-Loops.com
Hip Hop Piano Dark Instrument by motionsamples, Free-Loops.com
Chilled Piano Loop Instrument by Unknown, Free-Loops.com
"Autumn" Ambient Bells & Flute Loop by Scaryele, SampleFocus.com
"Christmas Lights" Lo-Fi Rhodes Piano Melody by Beatsbykim, SampleFocus.com
Sly Piccolo by Kosmo, SampleFocus.com
Forbidden Fruit - Beautiful Bell Melody by Online Forever, SampleFocus.com
Christmas Ambient Bell Melody by Scaryele, SampleFocus.com
Slow Calm Dark Dark Ambient Halloween Walth - Horror and Creepy by SoundGalleryByDmitryTaras, pixabay.com
Dark Mysterious Halloween Night - Scary Creepy Spooky Horror Music by SoundGalleryBy, pixabay.com
Autumn Rain by NaturesEye, pixabay.com
Sad Autumn by Music For Videos, pixabay.com
Autumn Cinematic Music by SoulProdMusic, pixabay.com
Autumn Gold by SergePavkinMusic, pixabay.com
Christmas Music - Magical Fairy Tale for Children Kids by SoundGalleryBy, pixabay.com
Christmas Knocking to the Door by Lesfm, pixabay.com
Christmas Cinematic Dream Piano by Daddy_s_Music, pixabay.com
Holy night by Tomomi_Kato, pixabay.com
Cute Creatures by geoffharvey, pixabay.com
Safari by Mapamusic, pixabay.com
Funny by AudioCoffee, pixabay.com
Happy Upbeat Ukulele by The_Mountain, pixabay.com
Be Happy by AudioCoffee, pixabay.com
Leva - Eternity by lemonmusicstudio, pixabay.com 
Simple Piano Melody by Daddy_s_Music, pixabay.com
Stranger Things by Music_Unlimited, pixabay.com
Phantom by lemonmusicstudio, pixabay.com
"""),
	Version(ver: "0.7.6", notes: """
Added Audio Controls
Game is paused and puzzle grids are hidden when audio controls are displayed. (No Cheating)
"""),
	Version(ver: "0.7.7", notes: "Minor Audio fix")
	
]

