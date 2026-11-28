function setup() {
	character.loadAtlasKey("menu/characterSelect/characters/locked/CharacterSelect_Locked");

	character.addAnimationByLabel("enter", "Enter", 24, false);
	character.addAnimationByLabel("idle", "Idle", 24, true);
	character.addAnimationByLabel("exit", "Exit", 24, false);

	character.animationEndCallback = function(name) {
		if (name == "enter")
			character.playAnim("idle", true);
	};
}

function playEnter() {
	character.playAnim("enter", true);
}

function playExit() {
	character.playAnim("exit", true);
}
