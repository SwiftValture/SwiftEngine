var idleIndex = 0;

function setup() {
	character.loadAtlasKey("menu/characterSelect/characters/pico/CharacterSelect_Nene");

	character.addAnimationByLabel("enter", "Enter", 24, false);
	character.addAnimationByLabel("idle0", "IdleLeft", 24, false);
	character.addAnimationByLabel("idle1", "IdleRight", 24, false);
	character.addAnimationByLabel("confirm", "Confirm", 24, true);
	character.addAnimationByLabel("cancel", "Cancel", 24, false);
	character.addAnimationByLabel("exit", "Exit", 24, false);
}

function playEnter() {
	character.playAnim("enter", true);
}

function playIdle() {
	if (character.curAnimName != "enter" || character.finishedAnim) {
		character.playAnim("idle" + idleIndex, true);
		idleIndex = idleIndex == 1 ? 0 : 1;
	}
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
