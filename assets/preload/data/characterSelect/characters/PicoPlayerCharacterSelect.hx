function setup() {
	character.loadAtlasKey("menu/characterSelect/characters/pico/CharacterSelect_Pico");

	character.addAnimationByLabel("enter", "Enter", 24, false);
	character.addAnimationByLabel("idle", "Idle", 24, false);
	character.addAnimationByLabel("confirm", "Confirm", 24, false);
	character.addAnimationByLabel("cancel", "Cancel", 24, true, -8);
	character.addAnimationByLabel("exit", "Exit", 24, false);
}

function playEnter() {
	character.playAnim("enter", true);
}

function playIdle() {
	if (character.curAnimName != "enter" || character.finishedAnim)
		character.playAnim("idle", true);
}

function playConfirm() {
	character.playAnim("confirm", true);
}

function playCancel() {
	character.playAnim("cancel", true);
}

function playExit() {
	character.playAnim("exit", true);
}
