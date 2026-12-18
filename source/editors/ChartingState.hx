package editors;

import song.Section.SwagSection;
import song.Song.SwagSong;
import flixel.FlxBasic;
import flixel.FlxG;
import flixel.FlxSprite;
import flixel.addons.display.FlxGridOverlay;
import flixel.addons.ui.FlxUI;
import flixel.addons.ui.FlxUICheckBox;
import flixel.addons.ui.FlxUIDropDownMenu;
import flixel.addons.ui.FlxUIInputText;
import flixel.addons.ui.FlxUINumericStepper;
import flixel.addons.ui.FlxUITabMenu;
import shaderslmfao.ColorSwap;
import flixel.group.FlxGroup;
import flixel.math.FlxMath;
import flixel.sound.FlxSound;
import flixel.text.FlxText;
import flixel.ui.FlxButton;
import flixel.util.FlxColor;
import haxe.Json;
import openfl.events.Event;
import openfl.events.IOErrorEvent;
import openfl.geom.Rectangle;
import openfl.net.FileReference;
import song.Song.CamEvent;
import song.Song.BpmEvent;
import song.ZoomScript.ZoomEvent;
import characters.Character;
import song.Conductor;
import backend.CoolUtil;
import characters.HealthIcon;
import states.LoadingState;
import backend.ModManager;
import states.MusicBeatState;
import gameplay.Note;
import gameplay.NoteSkin;
import states.PlayState;
import song.Section;
import song.Song;
import song.ZoomScript;
#if sys
import sys.FileSystem;
import sys.io.File;
#end

using StringTools;

class ChartingState extends MusicBeatState
{
	var _file:FileReference;

	var UI_box:FlxUITabMenu;

	var curSection:Int = 0;

	public static var lastSection:Int = 0;

	var bpmTxt:FlxText;
	var statusTxt:FlxText;
	var statusTimer:Float = 0;

	var strumLine:FlxSprite;

	var CAM_X:Int = 0;
	var CAM_W:Int = 44;
	var camRendered:FlxTypedGroup<FlxSprite>;
	var curCamTarget:Int = 0;

	var curSelectedCam:CamEvent = null;
	var camEaseName:String = "CLASSIC";
	var camDurSteps:Float = 4;
	var camOffX:Float = 0;
	var camOffY:Float = 0;
	var updatingCamUI:Bool = false;
	var dropCamEase:FlxUIDropDownMenu;
	var stepperCamDur:FlxUINumericStepper;
	var stepperCamX:FlxUINumericStepper;
	var stepperCamY:FlxUINumericStepper;
	var camSelTxt:FlxText;

	var BPM_X:Int = 0;
	var BPM_W:Int = 44;
	var bpmRendered:FlxTypedGroup<FlxSprite>;
	var curSelectedBpm:BpmEvent = null;
	var bpmValue:Float = 120;
	var updatingBpmUI:Bool = false;
	var stepperBpmEvent:FlxUINumericStepper;
	var bpmSelTxt:FlxText;

	var ZOOM_X:Int = 0;
	var ZOOM_W:Int = 44;
	var zoomRendered:FlxTypedGroup<FlxSprite>;
	var zoomScript:ZoomScript = new ZoomScript();
	var zoomPaths:Array<String> = [];
	var zoomBackedUp:Array<String> = [];
	var zoomWritable:Bool = false;
	var zoomDirty:Bool = false;
	var curSelectedZoom:ZoomEvent = null;
	var updatingZoomUI:Bool = false;
	var zoomStepVal:Int = 0;
	var zoomHasZoom:Bool = true;
	var zoomValue:Float = 0.8;
	var zoomDur:Float = 8;
	var zoomEaseName:String = "expoOut";
	var zoomHasMod:Bool = false;
	var zoomInterval:Int = 4;
	var zoomMult:Float = 1;
	var zoomSelTxt:FlxText;
	var zoomPathTxt:FlxText;
	var stepperZoomStep:FlxUINumericStepper;
	var stepperZoomValue:FlxUINumericStepper;
	var stepperZoomDur:FlxUINumericStepper;
	var stepperZoomInterval:FlxUINumericStepper;
	var stepperZoomMult:FlxUINumericStepper;
	var check_zoomHasZoom:FlxUICheckBox;
	var check_zoomHasMod:FlxUICheckBox;
	var dropZoomEase:FlxUIDropDownMenu;

	var segTimes:Array<Float> = [0];
	var segSteps:Array<Float> = [0];
	var segStepMs:Array<Float> = [125];
	var segBpm:Array<Float> = [120];

	var strumSprites:Array<FlxSprite> = [];
	var strumLit:Array<Bool> = [];
	var strumFlash:Array<Float> = [];
	var strumHoldUntil:Array<Float> = [];

	static var STRUM_DIRS:Array<String> = ['LEFT', 'DOWN', 'UP', 'RIGHT'];
	static var STRUM_NAMES:Array<String> = ['left', 'down', 'up', 'right'];

	static var CAM_EASES:Array<String> = [
		"CLASSIC",
		"INSTANT",
		"linear",
		"quadIn",
		"quadOut",
		"quadInOut",
		"cubeIn",
		"cubeOut",
		"cubeInOut",
		"sineIn",
		"sineOut",
		"sineInOut",
		"expoIn",
		"expoOut",
		"expoInOut",
		"smoothStepIn",
		"smoothStepOut",
		"smoothStepInOut",
		"smootherStepInOut",
		"backOut",
		"elasticOut",
		"bounceOut"
	];

	static var ZOOM_EASES:Array<String> = [
		"INSTANT",
		"linear",
		"quadIn",
		"quadOut",
		"quadInOut",
		"cubeIn",
		"cubeOut",
		"cubeInOut",
		"sineIn",
		"sineOut",
		"sineInOut",
		"expoIn",
		"expoOut",
		"expoInOut",
		"smoothStepIn",
		"smoothStepOut",
		"smoothStepInOut",
		"smootherStepInOut",
		"backOut",
		"elasticOut",
		"bounceOut"
	];

	var GRID_SIZE:Int = 40;
	var GRID_W:Int = 320;
	var CHUNK_H:Int = 640;
	var GRID_X:Int = 160;
	var PLAYER_ON_RIGHT:Bool = true;
	var STRUM_SCREEN_Y:Int = 250;
	var dummyArrow:FlxSprite;
	var curRenderedNotes:FlxTypedGroup<Note>;
	var curRenderedSustains:FlxTypedGroup<FlxSprite>;
	var altAnimTexts:FlxTypedGroup<FlxText>;
	var noteLookup:Map<Note, Array<Dynamic>> = new Map<Note, Array<Dynamic>>();
	var noteSecLookup:Map<Note, Int> = new Map<Note, Int>();
	var gridGroup:FlxGroup;
	var gridChunks:Array<FlxSprite> = [];
	var markerLines:Array<FlxSprite> = [];
	var markerLabels:Array<FlxText> = [];
	var dirtyNotes:Bool = true;
	var renderedTop:Float = 1e9;
	var renderedBottom:Float = -1e9;
	var secTimes:Array<Float> = [];
	var secSteps:Array<Float> = [];
	var secStepMs:Array<Float> = [];
	var endTime:Float = 0;
	var endStep:Float = 0;
	var lastBpm:Float = 100;

	var songEndY:Float = 0;

	var _song:SwagSong;

	var typingShit:FlxUIInputText;

	var curSelectedNote:Array<Dynamic>;

	var curSelectedSec:Int = 0;

	var vocals:FlxSound;
	var playerVocals:FlxSound;

	var splitVocals:Bool = false;
	var muteOppVocals:Bool = false;
	var mutePlayerVocals:Bool = false;

	var hitsoundSide:Int = 0;

	var leftIcon:HealthIcon;
	var rightIcon:HealthIcon;

	var quantList:Array<Int> = [4, 8, 12, 16, 20, 24, 32, 48, 64, 96, 192];
	var quantIdx:Int = 3;

	var hitsoundsEnabled:Bool = false;
	var hitsoundPath:String = "";
	var lastHitTime:Float = 0;
	var playbackRate:Float = 1;

	var undoStack:Array<Array<Array<Dynamic>>> = [];
	var redoStack:Array<Array<Array<Dynamic>>> = [];

	var steppers:Array<FlxUINumericStepper> = [];
	var scrollHold:Float = 0;
	var autosaveTimer:Float = 0;

	var totalNotes:Int = 0;

	var curNoteType:Int = 0;
	var dropNoteType:FlxUIDropDownMenu;

	static var CUSTOM_TYPES:Array<String> = ['', 'begin', 'whisper', 'yell'];

	var curCustomType:String = '';
	var dropCustomType:FlxUIDropDownMenu;

	static inline var HELP_TEXT:String = "Click: place / remove note (right click removes too)\n"
		+ "Ctrl+Click on note: select | Ctrl+Click empty: both sides\n"
		+ "Space: play / pause | W/S / mouse wheel: scroll\n"
		+ "A/D: jump section (Shift = 4) | Left/Right: snap\n"
		+ "Q/E: sustain | X: alt anim | Delete: remove selected note\n"
		+ "Ctrl+Z / Ctrl+Y: undo / redo | Ctrl+S: save\n"
		+ "Enter: playtest | R: section start (Shift = song start)\n"
		+ "Camera lane (right of grid): click = new event / change target, right click = remove, 1/2/3 = Dad/BF/GF\n"
		+ "Ctrl+Click on a camera event: select it, then set ease / duration / offset in the Camera tab\n"
		+ "BPM lane (left of grid): click = new BPM event / select, right click = remove, value in the BPM tab\n"
		+ "Zoom lane (right of camera lane): click = new zoom event / select, right click = remove, values in the Zoom tab (writes events.hx on save)\n";

	override function create()
	{
		GRID_W = GRID_SIZE * 8;
		CHUNK_H = GRID_SIZE * 16;
		GRID_X = Std.int((FlxG.width / 2 - GRID_W) / 2);
		CAM_X = GRID_X + GRID_W + 6;
		BPM_X = GRID_X - 6 - BPM_W;
		ZOOM_X = CAM_X + CAM_W + 6;

		altAnimTexts = new FlxTypedGroup<FlxText>();

		if (PlayState.SONG != null)
			_song = PlayState.SONG;
		else
		{
			_song = {
				song: 'Test',
				notes: [],
				bpm: 150,
				needsVoices: true,
				player1: 'bf',
				player2: 'dad',
				speed: 1,
				validScore: false
			};
		}

		if (_song.notes == null)
			_song.notes = [];

		lastBpm = _song.bpm;
		if (_song.notes.length == 0)
			addSection();

		Song.migrateCameraEvents(_song);
		Song.migrateBpmEvents(_song);
		bpmValue = _song.bpm;

		rebuildTempo();
		Conductor.changeBPM(_song.bpm);
		Conductor.mapBPMChanges(_song);

		gridGroup = new FlxGroup();
		add(gridGroup);
		buildGridChunks();

		for (i in 0...12)
		{
			var line:FlxSprite = new FlxSprite(GRID_X, 0).makeGraphic(GRID_W, 2, 0xFF3B82F6);
			line.visible = false;
			add(line);
			markerLines.push(line);

			var label:FlxText = new FlxText(6, 0, BPM_X - 12, "", 10);
			label.color = 0xFF94A3B8;
			label.visible = false;
			add(label);
			markerLabels.push(label);
		}

		leftIcon = new HealthIcon('bf');
		rightIcon = new HealthIcon('dad');
		leftIcon.scrollFactor.set();
		rightIcon.scrollFactor.set();

		leftIcon.setGraphicSize(0, 45);
		rightIcon.setGraphicSize(0, 45);
		leftIcon.updateHitbox();
		rightIcon.updateHitbox();

		leftIcon.setPosition(GRID_X, 0);
		rightIcon.setPosition(GRID_X + GRID_W / 2, 0);

		curRenderedNotes = new FlxTypedGroup<Note>();
		curRenderedSustains = new FlxTypedGroup<FlxSprite>();

		FlxG.mouse.visible = true;

		hitsoundPath = Paths.sound('hitSound');
		if (!openfl.utils.Assets.exists(hitsoundPath))
			hitsoundPath = Paths.sound('scrollMenu');

		loadSong(_song.song);

		strumLine = new FlxSprite(GRID_X, 0).makeGraphic(GRID_W, 3, 0xFF38BDF8);
		add(strumLine);

		buildStrums();

		dummyArrow = new FlxSprite().makeGraphic(GRID_SIZE, GRID_SIZE);
		dummyArrow.alpha = 0.4;
		add(dummyArrow);

		add(curRenderedSustains);
		add(curRenderedNotes);
		add(altAnimTexts);

		var camBg:FlxSprite = new FlxSprite(CAM_X, 0).makeGraphic(CAM_W, FlxG.height, 0xAA0F172A);
		camBg.scrollFactor.set();
		add(camBg);

		var camLabel:FlxText = new FlxText(CAM_X - 4, 0, CAM_W + 8, "Camera", 10);
		camLabel.color = 0xFF94A3B8;
		camLabel.alignment = CENTER;
		camLabel.scrollFactor.set();
		add(camLabel);

		camRendered = new FlxTypedGroup<FlxSprite>();
		add(camRendered);

		var bpmBg:FlxSprite = new FlxSprite(BPM_X, 0).makeGraphic(BPM_W, FlxG.height, 0xAA0F172A);
		bpmBg.scrollFactor.set();
		add(bpmBg);

		var bpmLabel:FlxText = new FlxText(BPM_X - 4, 0, BPM_W + 8, "BPM", 10);
		bpmLabel.color = 0xFF94A3B8;
		bpmLabel.alignment = CENTER;
		bpmLabel.scrollFactor.set();
		add(bpmLabel);

		bpmRendered = new FlxTypedGroup<FlxSprite>();
		add(bpmRendered);

		var zoomBg:FlxSprite = new FlxSprite(ZOOM_X, 0).makeGraphic(ZOOM_W, FlxG.height, 0xAA0F172A);
		zoomBg.scrollFactor.set();
		add(zoomBg);

		var zoomLabel:FlxText = new FlxText(ZOOM_X - 4, 0, ZOOM_W + 8, "Zoom", 10);
		zoomLabel.color = 0xFF94A3B8;
		zoomLabel.alignment = CENTER;
		zoomLabel.scrollFactor.set();
		add(zoomLabel);

		zoomRendered = new FlxTypedGroup<FlxSprite>();
		add(zoomRendered);

		add(leftIcon);
		add(rightIcon);

		bpmTxt = new FlxText(1000, 50, 0, "", 14);
		bpmTxt.color = 0xFFE2E8F0;
		bpmTxt.scrollFactor.set();
		add(bpmTxt);

		statusTxt = new FlxText(10, FlxG.height - 40, 0, "", 16);
		statusTxt.scrollFactor.set();
		statusTxt.color = 0xFF38BDF8;
		add(statusTxt);

		loadZoomScript();

		var tabs = [
			{name: "Song", label: 'Song'},
			{name: "Section", label: 'Section'},
			{name: "Note", label: 'Note'},
			{name: "Camera", label: 'Camera'},
			{name: "BPM", label: 'BPM'},
			{name: "Zoom", label: 'Zoom'}
		];

		UI_box = new FlxUITabMenu(null, tabs, true);

		UI_box.resize(300, 400);
		UI_box.x = FlxG.width / 2;
		UI_box.y = 20;
		add(UI_box);

		addSongUI();
		addSectionUI();
		addNoteUI();
		addCameraUI();
		addBpmUI();
		addZoomUI();

		if (lastSection > 0 && lastSection < _song.notes.length)
			seek(secTimes[lastSection]);

		curSection = sectionAtTime(FlxG.sound.music.time);
		applyConductorBPM();
		updateSectionUI();

		super.create();
	}

	override function destroy()
	{
		if (FlxG.sound.music != null)
			FlxG.sound.music.pitch = 1;
		super.destroy();
	}

	function camName(t:Int):String
		return ["Dad", "BF", "GF"][t];

	function camColor(t:Int):Int
		return [0xFFEF4444, 0xFF3B82F6, 0xFFEC4899][t];

	function rebuildTempo():Void
	{
		if (_song.bpmEvents == null)
			_song.bpmEvents = [];

		Song.sortBpmEvents(_song.bpmEvents);

		segTimes = [0];
		segSteps = [0];
		segStepMs = [15000 / _song.bpm];
		segBpm = [_song.bpm];

		for (ev in _song.bpmEvents)
		{
			if (ev.bpm <= 0)
				continue;

			var last:Int = segTimes.length - 1;

			if (ev.time <= segTimes[last])
			{
				segStepMs[last] = 15000 / ev.bpm;
				segBpm[last] = ev.bpm;
				continue;
			}

			segSteps.push(segSteps[last] + (ev.time - segTimes[last]) / segStepMs[last]);
			segTimes.push(ev.time);
			segStepMs.push(15000 / ev.bpm);
			segBpm.push(ev.bpm);
		}

		secTimes = [];
		secSteps = [];
		secStepMs = [];

		var s:Float = 0;

		for (sec in _song.notes)
		{
			secSteps.push(s);
			secTimes.push(stepToTime(s));
			secStepMs.push(segStepMs[segAtStep(s)]);

			s += sec.lengthInSteps;
		}

		endStep = s;
		endTime = stepToTime(s);
		lastBpm = segBpm[segBpm.length - 1];
	}

	function tempoChanged():Void
	{
		rebuildTempo();
		Conductor.mapBPMChanges(_song);
		applyConductorBPM();
		dirtyNotes = true;
	}

	function applyConductorBPM():Void
	{
		var b:Float = bpmAtTime(FlxG.sound.music.time);
		if (b != Conductor.bpm)
			Conductor.changeBPM(b);
	}

	function sectionAtTime(t:Float):Int
	{
		var lo:Int = 0;
		var hi:Int = secTimes.length - 1;
		while (lo < hi)
		{
			var mid:Int = (lo + hi + 1) >> 1;
			if (secTimes[mid] <= t)
				lo = mid;
			else
				hi = mid - 1;
		}
		return lo;
	}

	function sectionAtStep(st:Float):Int
	{
		var lo:Int = 0;
		var hi:Int = secSteps.length - 1;
		while (lo < hi)
		{
			var mid:Int = (lo + hi + 1) >> 1;
			if (secSteps[mid] <= st)
				lo = mid;
			else
				hi = mid - 1;
		}
		return lo;
	}

	function segAtTime(t:Float):Int
	{
		var lo:Int = 0;
		var hi:Int = segTimes.length - 1;
		while (lo < hi)
		{
			var mid:Int = (lo + hi + 1) >> 1;
			if (segTimes[mid] <= t)
				lo = mid;
			else
				hi = mid - 1;
		}
		return lo;
	}

	function segAtStep(st:Float):Int
	{
		var lo:Int = 0;
		var hi:Int = segSteps.length - 1;
		while (lo < hi)
		{
			var mid:Int = (lo + hi + 1) >> 1;
			if (segSteps[mid] <= st)
				lo = mid;
			else
				hi = mid - 1;
		}
		return lo;
	}

	function bpmAtTime(t:Float):Float
	{
		return segBpm[segAtTime(t)];
	}

	function timeToStep(t:Float):Float
	{
		var i:Int = segAtTime(t);
		return segSteps[i] + (t - segTimes[i]) / segStepMs[i];
	}

	function stepToTime(st:Float):Float
	{
		var i:Int = segAtStep(st);
		return segTimes[i] + (st - segSteps[i]) * segStepMs[i];
	}

	function timeToY(t:Float):Float
	{
		return timeToStep(t) * GRID_SIZE;
	}

	function yToTime(y:Float):Float
	{
		return stepToTime(y / GRID_SIZE);
	}

	function ensureSectionFor(t:Float):Void
	{
		var guard:Int = 0;
		while (t >= endTime && guard < 5000)
		{
			addSection();
			rebuildTempo();
			guard++;
		}
	}

	private function addSection(lengthInSteps:Int = 16):Void
	{
		var prev:SwagSection = (_song.notes.length > 0) ? _song.notes[_song.notes.length - 1] : null;

		var sec:SwagSection = {
			lengthInSteps: lengthInSteps,
			bpm: lastBpm,
			changeBPM: false,
			mustHitSection: (prev != null) ? prev.mustHitSection : true,
			sectionNotes: [],
			typeOfSection: 0,
			altAnim: false
		};

		_song.notes.push(sec);
	}

	function buildGridChunks():Void
	{
		var base:FlxSprite = FlxGridOverlay.create(GRID_SIZE, GRID_SIZE, GRID_W, CHUNK_H, true, 0xFF090D16, 0xFF0F172A);

		var bd = base.pixels;
		for (b in 0...4)
		{
			var thick:Int = (b == 0) ? 2 : 1;
			var col:Int = (b == 0) ? 0xFF1E293B : 0xFF111827;
			bd.fillRect(new Rectangle(0, b * 4 * GRID_SIZE, GRID_W, thick), col);
		}
		bd.fillRect(new Rectangle(GRID_W / 2 - 1, 0, 2, CHUNK_H), 0xFF030712);
		base.pixels = bd;

		var needed:Int = Std.int(Math.ceil(FlxG.height / CHUNK_H)) + 2;

		for (i in 0...needed)
		{
			var chunk:FlxSprite = (i == 0) ? base : new FlxSprite().loadGraphicFromSprite(base);
			chunk.x = GRID_X;
			gridGroup.add(chunk);
			gridChunks.push(chunk);
		}
	}

	function updateGridChunks(camTop:Float):Void
	{
		var first:Int = Math.floor(camTop / CHUNK_H);

		for (i in 0...gridChunks.length)
		{
			var chunk:FlxSprite = gridChunks[i];
			chunk.y = (first + i) * CHUNK_H;

			chunk.visible = (chunk.y + CHUNK_H > 0) && (chunk.y < songEndY);
		}
	}

	function updateSectionMarkers(camTop:Float, camBottom:Float):Void
	{
		var first:Int = sectionAtTime(yToTime(camTop));
		var last:Int = sectionAtTime(yToTime(camBottom));
		var count:Int = 0;

		for (i in first...(last + 1))
		{
			if (count >= markerLines.length)
				break;

			var y:Float = timeToY(secTimes[i]);
			var sec:SwagSection = _song.notes[i];

			var line:FlxSprite = markerLines[count];
			line.visible = true;
			line.y = y - 1;

			var txt:String = "Section " + i + "\nLanes: " + (sec.mustHitSection ? _song.player1 : _song.player2);
			var label:FlxText = markerLabels[count];
			label.visible = true;
			label.y = y - 1;
			if (label.text != txt)
				label.text = txt;

			count++;
		}

		for (i in count...markerLines.length)
		{
			markerLines[i].visible = false;
			markerLabels[i].visible = false;
		}
	}

	function wipe<T:FlxBasic>(group:FlxTypedGroup<T>):Void
	{
		for (m in group.members)
			if (m != null)
				m.destroy();
		group.clear();
	}

	function refreshNotes(top:Float, bottom:Float):Void
	{
		dirtyNotes = false;
		renderedTop = top;
		renderedBottom = bottom;

		wipe(curRenderedNotes);
		wipe(curRenderedSustains);
		wipe(altAnimTexts);
		wipe(camRendered);
		wipe(bpmRendered);
		wipe(zoomRendered);
		noteLookup.clear();
		noteSecLookup.clear();

		var tMin:Float = yToTime(top);
		var tMax:Float = yToTime(bottom);

		totalNotes = 0;

		for (si in 0..._song.notes.length)
		{
			var sec:SwagSection = _song.notes[si];
			totalNotes += sec.sectionNotes.length;

			for (n in sec.sectionNotes)
			{
				var arr:Array<Dynamic> = n;
				var strumTime:Float = arr[0];
				var lane:Int = Std.int(arr[1]);
				var sus:Float = (arr[2] == null) ? 0 : arr[2];

				if (strumTime > tMax || strumTime + sus < tMin)
					continue;

				var startStep:Float = timeToStep(strumTime);

				var note:Note = new Note(strumTime, lane % 4);
				note.sustainLength = sus;
				note.setGraphicSize(GRID_SIZE, GRID_SIZE);
				note.updateHitbox();
				note.x = GRID_X + laneToCol(lane, sec.mustHitSection) * GRID_SIZE;
				note.y = Math.floor(startStep * GRID_SIZE);

				if (arr == curSelectedNote)
					note.color = 0xFFFACC15;

				curRenderedNotes.add(note);
				noteLookup.set(note, arr);
				noteSecLookup.set(note, si);

				if (sus > 0)
				{
					var susSteps:Float = timeToStep(strumTime + sus) - startStep;
					var susHeight:Int = Std.int(Math.max(1, susSteps * GRID_SIZE));
					var sustainVis:FlxSprite = new FlxSprite(note.x + (GRID_SIZE / 2) - 4, note.y + GRID_SIZE / 2).makeGraphic(8, susHeight, 0xFF38BDF8);
					sustainVis.alpha = 0.5;
					curRenderedSustains.add(sustainVis);
				}

				var type:Int = getNoteType(arr);
				if (type != 0)
				{
					var altText:FlxText = new FlxText(note.x, note.y, GRID_SIZE, (type == 1) ? "1" : "N", 16);
					altText.alignment = CENTER;
					altText.color = FlxColor.WHITE;
					altAnimTexts.add(altText);
				}
				var ct:String = getCustomType(arr);
				if (ct != '')
				{
					var ctText:FlxText = new FlxText(note.x, note.y + GRID_SIZE - 14, GRID_SIZE, ct.substr(0, 4), 10);
					ctText.alignment = CENTER;
					ctText.color = 0xFF38BDF8;
					altAnimTexts.add(ctText);
				}
				if (type == 2 && arr != curSelectedNote)
					note.alpha = 0.5;
			}
		}

		for (ev in _song.bpmEvents)
		{
			if (ev.time > tMax || ev.time < tMin)
				continue;

			var bY:Float = Math.floor(timeToStep(ev.time) * GRID_SIZE);

			if (ev == curSelectedBpm)
			{
				var bOutline:FlxSprite = new FlxSprite(BPM_X - 2, bY - 1).makeGraphic(BPM_W + 4, GRID_SIZE, 0xFFFACC15);
				bpmRendered.add(bOutline);
			}

			var bSpr:FlxSprite = new FlxSprite(BPM_X, bY).makeGraphic(BPM_W, GRID_SIZE - 2, 0xFFF59E0B);
			bSpr.alpha = 0.9;
			bpmRendered.add(bSpr);

			var bTxt:FlxText = new FlxText(BPM_X, bY + 6, BPM_W, Std.string(FlxMath.roundDecimal(ev.bpm, 2)), 10);
			bTxt.color = 0xFF111827;
			bTxt.alignment = CENTER;
			bpmRendered.add(bTxt);
		}

		for (ev in _song.cameraEvents)
		{
			var isTween:Bool = Song.camIsTween(ev);
			var dur:Float = isTween ? Song.camDuration(ev) : 0;
			var endT:Float = (dur > 0) ? stepToTime(timeToStep(ev.time) + dur) : ev.time;

			if (ev.time > tMax || endT < tMin)
				continue;

			var evY:Float = Math.floor(timeToStep(ev.time) * GRID_SIZE);

			if (dur > 0)
			{
				var bar:FlxSprite = new FlxSprite(CAM_X + CAM_W - 7, evY).makeGraphic(5, Std.int(Math.max(1, dur * GRID_SIZE)), camColor(ev.target));
				bar.alpha = 0.5;
				camRendered.add(bar);
			}

			if (ev == curSelectedCam)
			{
				var outline:FlxSprite = new FlxSprite(CAM_X - 2, evY - 1).makeGraphic(CAM_W + 4, GRID_SIZE, 0xFFFACC15);
				camRendered.add(outline);
			}

			var spr:FlxSprite = new FlxSprite(CAM_X, evY).makeGraphic(CAM_W, GRID_SIZE - 2, camColor(ev.target));
			spr.alpha = 0.85;
			camRendered.add(spr);

			var txt:FlxText = new FlxText(CAM_X, spr.y + (isTween ? 4 : 12), CAM_W, camName(ev.target), 12);
			txt.color = 0xFFFFFFFF;
			txt.alignment = CENTER;
			camRendered.add(txt);

			if (isTween)
			{
				var easeTxt:FlxText = new FlxText(CAM_X, spr.y + 22, CAM_W, ev.ease, 8);
				easeTxt.color = 0xFFE2E8F0;
				easeTxt.alignment = CENTER;
				camRendered.add(easeTxt);
			}
		}

		var sMin:Float = timeToStep(tMin);
		var sMax:Float = timeToStep(tMax);

		for (zev in zoomScript.events)
		{
			var zDur:Float = (zev.hasZoom && zev.ease != "INSTANT" && !zev.durIsSec) ? zev.dur : 0;

			if (zev.step > sMax || zev.step + zDur < sMin)
				continue;

			var zY:Float = zev.step * GRID_SIZE;
			var zCol:Int = zev.hasZoom ? 0xFF10B981 : 0xFF8B5CF6;

			if (zDur > 0)
			{
				var zBar:FlxSprite = new FlxSprite(ZOOM_X + ZOOM_W - 7, zY).makeGraphic(5, Std.int(Math.max(1, zDur * GRID_SIZE)), zCol);
				zBar.alpha = 0.5;
				zoomRendered.add(zBar);
			}

			if (zev == curSelectedZoom)
			{
				var zOutline:FlxSprite = new FlxSprite(ZOOM_X - 2, zY - 1).makeGraphic(ZOOM_W + 4, GRID_SIZE, 0xFFFACC15);
				zoomRendered.add(zOutline);
			}

			var zSpr:FlxSprite = new FlxSprite(ZOOM_X, zY).makeGraphic(ZOOM_W, GRID_SIZE - 2, zCol);
			zSpr.alpha = 0.85;
			zoomRendered.add(zSpr);

			var zTxt:FlxText = new FlxText(ZOOM_X, zY + 2, ZOOM_W, zev.hasZoom ? Std.string(ZoomScript.round(zev.zoom, 3)) : "bop", 10);
			zTxt.color = 0xFFFFFFFF;
			zTxt.alignment = CENTER;
			zoomRendered.add(zTxt);

			if (zev.hasZoom)
			{
				var zEase:FlxText = new FlxText(ZOOM_X, zY + 15, ZOOM_W, zev.ease, 8);
				zEase.color = 0xFFE2E8F0;
				zEase.alignment = CENTER;
				zoomRendered.add(zEase);
			}

			if (zev.hasMod)
			{
				var zMod:FlxText = new FlxText(ZOOM_X, zY + 26, ZOOM_W, zev.interval + "x" + zev.mult, 8);
				zMod.color = 0xFFFDE68A;
				zMod.alignment = CENTER;
				zoomRendered.add(zMod);
			}
		}
	}

	function mouseWX():Float
	{
		return FlxG.mouse.screenX + FlxG.camera.scroll.x;
	}

	function mouseWY():Float
	{
		return FlxG.mouse.screenY + FlxG.camera.scroll.y;
	}

	function mouseInGrid(mx:Float, my:Float):Bool
	{
		return mx >= GRID_X && mx < GRID_X + GRID_W && my >= 0 && my < songEndY;
	}

	function laneToCol(lane:Int, mustHit:Bool):Int
	{
		var swap:Bool = (mustHit == PLAYER_ON_RIGHT);
		return swap ? (lane + 4) % 8 : lane;
	}

	function snappedStep(my:Float):Float
	{
		var step:Float = my / GRID_SIZE;
		if (FlxG.keys.pressed.SHIFT)
			return step;

		var snapSteps:Float = 16 / quant();
		return Math.floor(step / snapSteps) * snapSteps;
	}

	function addSongUI():Void
	{
		var UI_songTitle = new FlxUIInputText(10, 10, 70, _song.song, 8);
		typingShit = UI_songTitle;

		var check_voices = new FlxUICheckBox(10, 25, null, null, "Has voice track", 100);
		check_voices.checked = _song.needsVoices;
		check_voices.callback = function()
		{
			_song.needsVoices = check_voices.checked;
		};

		var check_mute_inst = new FlxUICheckBox(10, 200, null, null, "Mute Instrumental (in editor)", 100);
		check_mute_inst.checked = false;
		check_mute_inst.callback = function()
		{
			FlxG.sound.music.volume = check_mute_inst.checked ? 0 : 1;
		};

		var check_hitsounds = new FlxUICheckBox(10, 225, null, null, "Hitsounds (in editor)", 100);
		check_hitsounds.checked = hitsoundsEnabled;
		check_hitsounds.callback = function()
		{
			hitsoundsEnabled = check_hitsounds.checked;
		};

		var saveButton:FlxButton = new FlxButton(110, 8, "Save", function()
		{
			saveLevel();
		});

		var reloadSong:FlxButton = new FlxButton(saveButton.x + saveButton.width + 10, saveButton.y, "Reload Audio", function()
		{
			loadSong(_song.song);
		});

		var reloadSongJson:FlxButton = new FlxButton(reloadSong.x, saveButton.y + 30, "Reload JSON", function()
		{
			loadJson(_song.song.toLowerCase());
		});

		var loadAutosaveBtn:FlxButton = new FlxButton(reloadSongJson.x, reloadSongJson.y + 30, 'Load autosave', loadAutosave);

		var stepperSpeed:FlxUINumericStepper = new FlxUINumericStepper(10, 80, 0.1, 1, 0.1, 10, 2);
		stepperSpeed.value = _song.speed;
		stepperSpeed.name = 'song_speed';
		steppers.push(stepperSpeed);

		var stepperBPM:FlxUINumericStepper = new FlxUINumericStepper(10, 65, 1, 100, 1, 999, 3);
		stepperBPM.value = _song.bpm;
		stepperBPM.name = 'song_bpm';
		steppers.push(stepperBPM);

		var stepperRate:FlxUINumericStepper = new FlxUINumericStepper(10, 135, 0.25, 1, 0.25, 3, 2);
		stepperRate.value = playbackRate;
		stepperRate.name = 'song_rate';
		steppers.push(stepperRate);

		var characters:Array<String> = Character.getCharacterList();
		if (characters.length == 0)
			return;

		var player1DropDown = new FlxUIDropDownMenu(10, 100, FlxUIDropDownMenu.makeStrIdLabelArray(characters, true), function(character:String)
		{
			_song.player1 = characters[Std.parseInt(character)];
			updateHeads();
		});
		player1DropDown.selectedLabel = _song.player1;

		var player2DropDown = new FlxUIDropDownMenu(140, 100, FlxUIDropDownMenu.makeStrIdLabelArray(characters, true), function(character:String)
		{
			_song.player2 = characters[Std.parseInt(character)];
			updateHeads();
		});
		player2DropDown.selectedLabel = _song.player2;

		var check_mute_opp = new FlxUICheckBox(10, 160, null, null, "Mute opponent vocals", 120);
		check_mute_opp.checked = muteOppVocals;
		check_mute_opp.callback = function()
		{
			muteOppVocals = check_mute_opp.checked;
			applyVocalMute();
			if (!splitVocals)
				showStatus("This song has no split vocals");
		};

		var check_mute_player = new FlxUICheckBox(10, 180, null, null, "Mute player vocals", 120);
		check_mute_player.checked = mutePlayerVocals;
		check_mute_player.callback = function()
		{
			mutePlayerVocals = check_mute_player.checked;
			applyVocalMute();
			if (!splitVocals)
				showStatus("This song has no split vocals");
		};

		var hitsoundSideNames:Array<String> = ["Both", "Opponent only", "Player only"];
		var dropHitsoundSide = new FlxUIDropDownMenu(150, 222, FlxUIDropDownMenu.makeStrIdLabelArray(hitsoundSideNames, true), function(id:String)
		{
			hitsoundSide = Std.parseInt(id);
		});
		dropHitsoundSide.selectedLabel = hitsoundSideNames[hitsoundSide];

		var tab_group_song = new FlxUI(null, UI_box);
		tab_group_song.name = "Song";
		tab_group_song.add(UI_songTitle);

		tab_group_song.add(check_voices);
		tab_group_song.add(check_mute_inst);
		tab_group_song.add(check_hitsounds);
		tab_group_song.add(saveButton);
		tab_group_song.add(reloadSong);
		tab_group_song.add(reloadSongJson);
		tab_group_song.add(loadAutosaveBtn);
		tab_group_song.add(stepperBPM);
		tab_group_song.add(stepperSpeed);
		tab_group_song.add(stepperRate);

		var txtBpm = new FlxText(stepperBPM.x + 70, stepperBPM.y, 0, "Start BPM", 8);
		txtBpm.color = 0xFFE2E8F0;
		tab_group_song.add(txtBpm);
		var txtSpd = new FlxText(stepperSpeed.x + 70, stepperSpeed.y, 0, "Scroll speed", 8);
		txtSpd.color = 0xFFE2E8F0;
		tab_group_song.add(txtSpd);
		var txtRat = new FlxText(stepperRate.x + 70, stepperRate.y, 0, "Playback rate", 8);
		txtRat.color = 0xFFE2E8F0;
		tab_group_song.add(txtRat);
		var txtHelp = new FlxText(10, 255, 280, HELP_TEXT, 8);
		txtHelp.color = 0xFF94A3B8;
		tab_group_song.add(txtHelp);

		tab_group_song.add(check_mute_opp);
		tab_group_song.add(check_mute_player);
		tab_group_song.add(player1DropDown);
		tab_group_song.add(player2DropDown);
		tab_group_song.add(dropHitsoundSide);

		UI_box.addGroup(tab_group_song);
		UI_box.scrollFactor.set();
	}

	var stepperLength:FlxUINumericStepper;
	var check_mustHitSection:FlxUICheckBox;
	var check_altAnim:FlxUICheckBox;

	function addSectionUI():Void
	{
		var tab_group_section = new FlxUI(null, UI_box);
		tab_group_section.name = 'Section';

		stepperLength = new FlxUINumericStepper(10, 10, 4, 16, 4, 999, 0);
		stepperLength.value = 16;
		stepperLength.name = "section_length";
		steppers.push(stepperLength);

		var stepperCopy:FlxUINumericStepper = new FlxUINumericStepper(110, 130, 1, 1, 1, 999, 0);
		steppers.push(stepperCopy);

		var copyButton:FlxButton = new FlxButton(10, 130, "Copy last section", function()
		{
			copySection(Std.int(stepperCopy.value));
		});

		var clearSectionButton:FlxButton = new FlxButton(10, 150, "Clear", clearSection);

		var swapSection:FlxButton = new FlxButton(10, 170, "Swap section", function()
		{
			pushUndo();
			for (n in _song.notes[curSection].sectionNotes)
			{
				var arr:Array<Dynamic> = n;
				arr[1] = (Std.int(arr[1]) + 4) % 8;
			}
			dirtyNotes = true;
			autosaveSong();
		});

		check_mustHitSection = new FlxUICheckBox(10, 30, null, null, "Must hit section", 100);
		check_mustHitSection.name = 'check_mustHit';
		check_mustHitSection.checked = true;

		check_altAnim = new FlxUICheckBox(10, 105, null, null, "Alt Animation", 100);
		check_altAnim.name = 'check_altAnim';

		tab_group_section.add(stepperLength);
		var txtLen = new FlxText(stepperLength.x + 70, stepperLength.y, 0, "Length (steps)", 8);
		txtLen.color = 0xFFE2E8F0;
		tab_group_section.add(txtLen);
		tab_group_section.add(stepperCopy);
		tab_group_section.add(check_mustHitSection);
		tab_group_section.add(check_altAnim);
		tab_group_section.add(copyButton);
		tab_group_section.add(clearSectionButton);
		tab_group_section.add(swapSection);
		var txtSecInfo = new FlxText(10, 200, 280, "These settings apply to the section the strum line is currently in.", 8);
		txtSecInfo.color = 0xFF94A3B8;
		tab_group_section.add(txtSecInfo);

		UI_box.addGroup(tab_group_section);
	}

	var stepperSusLength:FlxUINumericStepper;

	var check_noteAltAnim:FlxUICheckBox;

	function addNoteUI():Void
	{
		var tab_group_note = new FlxUI(null, UI_box);
		tab_group_note.name = 'Note';

		stepperSusLength = new FlxUINumericStepper(10, 10, Conductor.stepCrochet / 2, 0, 0, Conductor.stepCrochet * 16);
		stepperSusLength.value = 0;
		stepperSusLength.name = 'note_susLength';
		steppers.push(stepperSusLength);

		check_noteAltAnim = new FlxUICheckBox(10, 40, null, null, "Alt Animation Note", 100);
		check_noteAltAnim.name = 'check_noteAltAnim';

		tab_group_note.add(stepperSusLength);
		var txtSus = new FlxText(stepperSusLength.x + 80, stepperSusLength.y, 0, "Sustain (ms)", 8);
		txtSus.color = 0xFFE2E8F0;
		tab_group_note.add(txtSus);
		tab_group_note.add(check_noteAltAnim);

		UI_box.addGroup(tab_group_note);

		var noteTypeNames:Array<String> = ["Normal", "Alt Animation", "No Animation"];
		dropNoteType = new FlxUIDropDownMenu(10, 90, FlxUIDropDownMenu.makeStrIdLabelArray(noteTypeNames, true), function(id:String)
		{
			curNoteType = Std.parseInt(id);
		});
		dropNoteType.selectedLabel = noteTypeNames[0];

		var txtPlace = new FlxText(10, 75, 0, "Place new notes as:", 8);
		txtPlace.color = 0xFFE2E8F0;
		tab_group_note.add(txtPlace);
		tab_group_note.add(dropNoteType);

		var txtCust = new FlxText(10, 125, 0, "Custom note type:", 8);
		txtCust.color = 0xFFE2E8F0;
		tab_group_note.add(txtCust);
		tab_group_note.add(new FlxButton(150, 140, "Set on selected", function()
		{
			if (curSelectedNote != null)
			{
				pushUndo();
				setCustomType(curSelectedNote, curCustomType);
				dirtyNotes = true;
			}
		}));
		dropCustomType = new FlxUIDropDownMenu(10, 140, FlxUIDropDownMenu.makeStrIdLabelArray(CUSTOM_TYPES, true), function(id:String)
		{
			curCustomType = CUSTOM_TYPES[Std.parseInt(id)];
		});
		dropCustomType.selectedLabel = CUSTOM_TYPES[0];
		tab_group_note.add(dropCustomType);
	}

	function addCameraUI():Void
	{
		var tab_group_cam = new FlxUI(null, UI_box);
		tab_group_cam.name = 'Camera';

		camSelTxt = new FlxText(10, 10, 280, "", 8);
		camSelTxt.color = 0xFFE2E8F0;

		stepperCamDur = new FlxUINumericStepper(10, 85, 1, camDurSteps, 0, 256, 1);
		stepperCamDur.value = camDurSteps;
		stepperCamDur.name = 'cam_duration';
		steppers.push(stepperCamDur);

		stepperCamX = new FlxUINumericStepper(10, 115, 10, camOffX, -3000, 3000, 0);
		stepperCamX.value = camOffX;
		stepperCamX.name = 'cam_x';
		steppers.push(stepperCamX);

		stepperCamY = new FlxUINumericStepper(10, 145, 10, camOffY, -3000, 3000, 0);
		stepperCamY.value = camOffY;
		stepperCamY.name = 'cam_y';
		steppers.push(stepperCamY);

		tab_group_cam.add(camSelTxt);
		var txtEaseInfo = new FlxText(10, 30, 280, "Ease (CLASSIC = normal lerp follow, everything else = tween like V-Slice)", 8);
		txtEaseInfo.color = 0xFF94A3B8;
		tab_group_cam.add(txtEaseInfo);
		tab_group_cam.add(stepperCamDur);
		var txtDur = new FlxText(stepperCamDur.x + 70, stepperCamDur.y, 0, "Duration (steps)", 8);
		txtDur.color = 0xFFE2E8F0;
		tab_group_cam.add(txtDur);
		tab_group_cam.add(stepperCamX);
		var txtOffX = new FlxText(stepperCamX.x + 70, stepperCamX.y, 0, "Offset X", 8);
		txtOffX.color = 0xFFE2E8F0;
		tab_group_cam.add(txtOffX);
		tab_group_cam.add(stepperCamY);
		var txtOffY = new FlxText(stepperCamY.x + 70, stepperCamY.y, 0, "Offset Y", 8);
		txtOffY.color = 0xFFE2E8F0;
		tab_group_cam.add(txtOffY);
		var txtDurInfo = new FlxText(10, 180, 280,
			"Duration / offset only matter for tween eases. INSTANT = hard cut. " + "Changes apply to the selected event, new events use the current values.",
			8);
		txtDurInfo.color = 0xFF94A3B8;
		tab_group_cam.add(txtDurInfo);

		dropCamEase = new FlxUIDropDownMenu(10, 55, FlxUIDropDownMenu.makeStrIdLabelArray(CAM_EASES, true), function(id:String)
		{
			if (updatingCamUI)
				return;

			camEaseName = CAM_EASES[Std.parseInt(id)];
			applyCamUI();
		});
		dropCamEase.selectedLabel = camEaseName;
		tab_group_cam.add(dropCamEase);

		UI_box.addGroup(tab_group_cam);

		updateCamUI();
	}

	function addBpmUI():Void
	{
		var tab_group_bpm = new FlxUI(null, UI_box);
		tab_group_bpm.name = 'BPM';

		bpmSelTxt = new FlxText(10, 10, 280, "", 8);
		bpmSelTxt.color = 0xFFE2E8F0;

		stepperBpmEvent = new FlxUINumericStepper(10, 60, 1, bpmValue, 1, 999, 3);
		stepperBpmEvent.value = bpmValue;
		stepperBpmEvent.name = 'bpm_value';
		steppers.push(stepperBpmEvent);

		var txtBpmVal = new FlxText(stepperBpmEvent.x + 70, stepperBpmEvent.y, 0, "BPM", 8);
		txtBpmVal.color = 0xFFE2E8F0;

		var deleteBpmBtn:FlxButton = new FlxButton(10, 90, "Delete selected", function()
		{
			if (curSelectedBpm != null)
			{
				_song.bpmEvents.remove(curSelectedBpm);
				curSelectedBpm = null;
				updateBpmUI();
				tempoChanged();
				autosaveSong();
			}
		});

		var txtBpmInfo = new FlxText(10, 125, 280,
			"BPM lane (left of the grid): click = new BPM event (uses the value above) or select, right click = remove. " +
			"The BPM at the start of the song is set in the Song tab. Events are placed on whole steps.",
			8);
		txtBpmInfo.color = 0xFF94A3B8;

		tab_group_bpm.add(bpmSelTxt);
		tab_group_bpm.add(stepperBpmEvent);
		tab_group_bpm.add(txtBpmVal);
		tab_group_bpm.add(deleteBpmBtn);
		tab_group_bpm.add(txtBpmInfo);

		UI_box.addGroup(tab_group_bpm);

		updateBpmUI();
	}

	function updateBpmUI():Void
	{
		updatingBpmUI = true;

		if (curSelectedBpm != null)
		{
			bpmValue = curSelectedBpm.bpm;
			bpmSelTxt.text = "Selected: " + curSelectedBpm.bpm + " BPM @ " + FlxMath.roundDecimal(curSelectedBpm.time, 1) + " ms";
		}
		else
			bpmSelTxt.text = "No BPM event selected. Click in the BPM lane to add one.";

		stepperBpmEvent.value = bpmValue;

		updatingBpmUI = false;
	}

	function findProjectRoot():String
	{
		#if sys
		var p:String = haxe.io.Path.removeTrailingSlashes(Sys.getCwd());

		for (i in 0...8)
		{
			if (FileSystem.exists(p + "/Project.xml"))
				return p;

			var parent:String = haxe.io.Path.directory(p);
			if (parent == "" || parent == p)
				break;
			p = parent;
		}
		#end
		return null;
	}

	function loadZoomScript():Void
	{
		zoomScript = new ZoomScript();
		zoomPaths = [];
		zoomWritable = false;
		zoomDirty = false;

		#if sys
		var song:String = _song.song.toLowerCase();

		var gameDirs:Array<String> = [];
		for (d in ModManager.dirs('songs/' + song))
			gameDirs.push(d);

		var srcDirs:Array<String> = [];
		var root:String = findProjectRoot();
		if (root != null)
		{
			srcDirs.push(root + '/assets/songs/' + song);
			srcDirs.push(root + '/assets/preload/songs/' + song);
		}
		srcDirs.push('assets/songs/' + song);
		srcDirs.push('assets/preload/songs/' + song);

		var seen:Array<String> = [];
		var existing:Array<String> = [];
		var primary:String = null;
		var firstDir:String = null;
		var primaryIsGame:Bool = false;

		var all:Array<String> = gameDirs.concat(srcDirs);
		for (i in 0...all.length)
		{
			var dir:String = all[i];
			while (dir.length > 1 && dir.endsWith('/'))
				dir = dir.substr(0, dir.length - 1);

			if (!FileSystem.exists(dir) || !FileSystem.isDirectory(dir))
				continue;

			var full:String = FileSystem.fullPath(dir);
			if (seen.contains(full))
				continue;
			seen.push(full);

			if (firstDir == null)
				firstDir = dir;

			var f:String = dir + '/events.hx';
			if (FileSystem.exists(f))
			{
				existing.push(f);
				if (primary == null)
					primary = f;
			}
		}

		if (primary == null && firstDir != null)
			primary = firstDir + '/events.hx';

		if (primary == null)
		{
			showStatus("Zoom events: no song folder found for '" + song + "'");
			return;
		}

		zoomPaths = [primary];
		zoomWritable = true;

		if (FileSystem.exists(primary))
		{
			var content:String = File.getContent(primary).replace("\r\n", "\n");
			zoomScript = ZoomScript.parse(content);

			if (!zoomScript.valid)
			{
				zoomWritable = false;
				showStatus("events.hx has no 'switch (curStep)' - zoom editor is read-only");
				return;
			}

			var primFull:String = FileSystem.fullPath(primary);
			for (f in existing)
			{
				if (FileSystem.fullPath(f) == primFull)
					continue;

				if (File.getContent(f).replace("\r\n", "\n") == content)
					zoomPaths.push(f);
			}
		}
		#else
		showStatus("Zoom events can only be edited on sys targets");
		#end
	}

	function saveZoomScript():Void
	{
		#if sys
		if (!zoomWritable || !zoomDirty)
			return;

		var text:String = zoomScript.write();
		var written:Int = 0;

		for (p in zoomPaths)
		{
			try
			{
				if (FileSystem.exists(p) && !zoomBackedUp.contains(p))
				{
					File.copy(p, p + '.bak');
					zoomBackedUp.push(p);
				}

				File.saveContent(p, text);
				written++;
			}
			catch (e:Dynamic)
			{
				showStatus("Error while writing " + p + ": " + e);
			}
		}

		if (written > 0)
		{
			zoomDirty = false;
			showStatus("Saved events.hx (" + written + " file" + (written == 1 ? "" : "s") + ", " + zoomScript.events.length + " events)");
			updateZoomUI();
		}
		#end
	}

	function markZoomDirty():Void
	{
		zoomDirty = true;
		dirtyNotes = true;
		updateZoomUI();
	}

	function addZoomUI():Void
	{
		var tab:FlxUI = new FlxUI(null, UI_box);
		tab.name = 'Zoom';

		var addLabel = function(s:FlxUINumericStepper, t:String)
		{
			var f:FlxText = new FlxText(s.x + 70, s.y, 0, t, 8);
			f.color = 0xFFE2E8F0;
			tab.add(f);
		};

		zoomSelTxt = new FlxText(10, 8, 280, "", 8);
		zoomSelTxt.color = 0xFFE2E8F0;
		tab.add(zoomSelTxt);

		stepperZoomStep = new FlxUINumericStepper(10, 42, 1, 0, 0, 99999, 0);
		stepperZoomStep.name = 'zoom_step';
		steppers.push(stepperZoomStep);
		tab.add(stepperZoomStep);
		addLabel(stepperZoomStep, "Step");

		check_zoomHasZoom = new FlxUICheckBox(10, 68, null, null, "Zoom tween", 100);
		check_zoomHasZoom.checked = zoomHasZoom;
		check_zoomHasZoom.callback = function()
		{
			if (updatingZoomUI)
				return;
			zoomHasZoom = check_zoomHasZoom.checked;
			applyZoomUI();
		};
		tab.add(check_zoomHasZoom);

		stepperZoomValue = new FlxUINumericStepper(10, 93, 0.05, zoomValue, 0.05, 5, 3);
		stepperZoomValue.value = zoomValue;
		stepperZoomValue.name = 'zoom_value';
		steppers.push(stepperZoomValue);
		tab.add(stepperZoomValue);
		addLabel(stepperZoomValue, "Target zoom");

		stepperZoomDur = new FlxUINumericStepper(10, 118, 1, zoomDur, 0, 512, 2);
		stepperZoomDur.value = zoomDur;
		stepperZoomDur.name = 'zoom_dur';
		steppers.push(stepperZoomDur);
		tab.add(stepperZoomDur);
		addLabel(stepperZoomDur, "Duration (steps)");

		var txtEase:FlxText = new FlxText(10 + 140, 143, 0, "Ease", 8);
		txtEase.color = 0xFFE2E8F0;
		tab.add(txtEase);

		check_zoomHasMod = new FlxUICheckBox(10, 178, null, null, "Cam bop change (camZoomInterval)", 220);
		check_zoomHasMod.checked = zoomHasMod;
		check_zoomHasMod.callback = function()
		{
			if (updatingZoomUI)
				return;
			zoomHasMod = check_zoomHasMod.checked;
			applyZoomUI();
		};
		tab.add(check_zoomHasMod);

		stepperZoomInterval = new FlxUINumericStepper(10, 203, 1, zoomInterval, 1, 9999, 0);
		stepperZoomInterval.value = zoomInterval;
		stepperZoomInterval.name = 'zoom_interval';
		steppers.push(stepperZoomInterval);
		tab.add(stepperZoomInterval);
		addLabel(stepperZoomInterval, "Interval (beats)");

		stepperZoomMult = new FlxUINumericStepper(10, 228, 0.1, zoomMult, 0, 20, 2);
		stepperZoomMult.value = zoomMult;
		stepperZoomMult.name = 'zoom_mult';
		steppers.push(stepperZoomMult);
		tab.add(stepperZoomMult);
		addLabel(stepperZoomMult, "Strength (1 = 0.015 / 0.03)");

		var deleteBtn:FlxButton = new FlxButton(10, 258, "Delete selected", function()
		{
			if (curSelectedZoom != null)
			{
				zoomScript.events.remove(curSelectedZoom);
				curSelectedZoom = null;
				markZoomDirty();
			}
		});
		tab.add(deleteBtn);

		var saveBtn:FlxButton = new FlxButton(deleteBtn.x + deleteBtn.width + 10, 258, "Save events.hx", function()
		{
			saveZoomScript();
		});
		tab.add(saveBtn);

		var reloadBtn:FlxButton = new FlxButton(saveBtn.x + saveBtn.width + 10, 258, "Reload file", function()
		{
			curSelectedZoom = null;
			loadZoomScript();
			updateZoomUI();
			dirtyNotes = true;
			showStatus("events.hx reloaded");
		});
		tab.add(reloadBtn);

		var txtInfo:FlxText = new FlxText(10, 288, 280,
			"Zoom lane (right of the camera lane): click = new event with the values above, click on an event = select it, right click = remove. " +
			"Events sit on whole steps. Changes are written to events.hx with Ctrl+S, the Save button here, or when you playtest (Enter). " +
			"A backup (events.hx.bak) is made once per session. Handwritten code in events.hx is kept as is.",
			8);
		txtInfo.color = 0xFF94A3B8;
		tab.add(txtInfo);

		zoomPathTxt = new FlxText(10, 365, 280, "", 8);
		zoomPathTxt.color = 0xFF64748B;
		tab.add(zoomPathTxt);

		dropZoomEase = new FlxUIDropDownMenu(10, 143, FlxUIDropDownMenu.makeStrIdLabelArray(ZOOM_EASES, true), function(id:String)
		{
			if (updatingZoomUI)
				return;

			zoomEaseName = ZOOM_EASES[Std.parseInt(id)];
			applyZoomUI();
		});
		dropZoomEase.selectedLabel = zoomEaseName;
		tab.add(dropZoomEase);

		UI_box.addGroup(tab);

		updateZoomUI();
	}

	function applyZoomUI():Void
	{
		if (curSelectedZoom == null || !zoomWritable)
			return;

		var e:ZoomEvent = curSelectedZoom;

		if (!zoomHasZoom && !zoomHasMod && e.extra == "")
		{
			showStatus("An event needs a zoom tween or a bop change - right click it to remove it");
			updateZoomUI();
			return;
		}

		if (zoomStepVal != e.step)
		{
			for (o in zoomScript.events)
			{
				if (o != e && o.step == zoomStepVal)
				{
					showStatus("There is already a zoom event at step " + zoomStepVal);
					updateZoomUI();
					return;
				}
			}

			e.step = zoomStepVal;
			zoomScript.events.sort(function(a, b) return a.step - b.step);
		}

		e.hasZoom = zoomHasZoom;
		e.zoom = zoomValue;
		e.dur = zoomDur;
		e.durIsSec = false;
		e.ease = zoomEaseName;

		e.hasMod = zoomHasMod;
		e.interval = zoomInterval;
		if (ZoomScript.round(e.mult, 4) != ZoomScript.round(zoomMult, 4))
			e.mult = zoomMult;

		markZoomDirty();
	}

	function updateZoomUI():Void
	{
		updatingZoomUI = true;

		if (curSelectedZoom != null)
		{
			var e:ZoomEvent = curSelectedZoom;
			zoomStepVal = e.step;
			zoomHasZoom = e.hasZoom;
			zoomValue = e.zoom;
			zoomDur = e.dur;
			zoomEaseName = e.ease;
			zoomHasMod = e.hasMod;
			zoomInterval = e.interval;
			zoomMult = e.mult;
		}

		stepperZoomStep.value = zoomStepVal;
		check_zoomHasZoom.checked = zoomHasZoom;
		stepperZoomValue.value = zoomValue;
		stepperZoomDur.value = zoomDur;
		dropZoomEase.selectedLabel = zoomEaseName;
		check_zoomHasMod.checked = zoomHasMod;
		stepperZoomInterval.value = zoomInterval;
		stepperZoomMult.value = zoomMult;

		var dirtyMark:String = zoomDirty ? "  (unsaved)" : "";

		if (!zoomWritable)
			zoomSelTxt.text = "Zoom events are not editable (no writable events.hx found)";
		else if (curSelectedZoom != null)
			zoomSelTxt.text = "Selected: step " + curSelectedZoom.step + " @ " + Std.int(stepToTime(curSelectedZoom.step)) + " ms" + dirtyMark;
		else
			zoomSelTxt.text = "No zoom event selected. The values below are used for new events." + dirtyMark;

		if (zoomPathTxt != null)
			zoomPathTxt.text = (zoomPaths.length > 0) ? "File: " + zoomPaths.join("\n      ") : "";

		updatingZoomUI = false;
	}

	function setCamEventMode(ev:CamEvent):Void
	{
		if (camEaseName == Song.CAM_CLASSIC)
		{
			Reflect.deleteField(ev, "ease");
			Reflect.deleteField(ev, "duration");
			Reflect.deleteField(ev, "x");
			Reflect.deleteField(ev, "y");
		}
		else
		{
			ev.ease = camEaseName;
			ev.duration = camDurSteps;
			ev.x = camOffX;
			ev.y = camOffY;
		}
	}

	function makeCamEvent(time:Float, target:Int):CamEvent
	{
		var ev:CamEvent = {time: time, target: target};
		setCamEventMode(ev);
		return ev;
	}

	function applyCamUI():Void
	{
		if (curSelectedCam == null)
			return;

		setCamEventMode(curSelectedCam);
		dirtyNotes = true;
		autosaveSong();
	}

	function updateCamUI():Void
	{
		updatingCamUI = true;

		if (curSelectedCam != null)
		{
			camEaseName = Song.camIsTween(curSelectedCam) ? curSelectedCam.ease : Song.CAM_CLASSIC;
			camDurSteps = Song.camDuration(curSelectedCam);
			camOffX = (curSelectedCam.x == null) ? 0 : curSelectedCam.x;
			camOffY = (curSelectedCam.y == null) ? 0 : curSelectedCam.y;
		}

		dropCamEase.selectedLabel = camEaseName;
		stepperCamDur.value = camDurSteps;
		stepperCamX.value = camOffX;
		stepperCamY.value = camOffY;

		if (curSelectedCam != null)
			camSelTxt.text = "Selected: " + camName(curSelectedCam.target) + " @ " + FlxMath.roundDecimal(curSelectedCam.time, 1) + " ms";
		else
			camSelTxt.text = "No camera event selected (Ctrl+Click one in the camera lane). The values below are used for new events.";

		updatingCamUI = false;
	}

	override function getEvent(id:String, sender:Dynamic, data:Dynamic, ?params:Array<Dynamic>)
	{
		if (id == FlxUICheckBox.CLICK_EVENT)
		{
			var check:FlxUICheckBox = cast sender;
			var label = check.getLabel().text;
			switch (label)
			{
				case 'Must hit section':
					_song.notes[curSection].mustHitSection = check.checked;
					updateHeads();
					dirtyNotes = true;

				case "Alt Animation":
					_song.notes[curSection].altAnim = check.checked;

				case "Alt Animation Note":
					if (curSelectedNote != null)
					{
						setNoteType(curSelectedNote, check.checked ? 1 : 0);
						dirtyNotes = true;
					}
			}
		}
		else if (id == FlxUINumericStepper.CHANGE_EVENT && (sender is FlxUINumericStepper))
		{
			var nums:FlxUINumericStepper = cast sender;
			var wname = nums.name;

			if (wname == 'section_length')
			{
				var newLen:Int = Std.int(nums.value);
				if (newLen >= 1 && _song.notes[curSection].lengthInSteps != newLen)
				{
					_song.notes[curSection].lengthInSteps = newLen;
					tempoChanged();
				}
			}
			else if (wname == 'song_speed')
			{
				_song.speed = nums.value;
			}
			else if (wname == 'song_bpm')
			{
				if (_song.bpm != nums.value)
				{
					_song.bpm = nums.value;
					tempoChanged();
				}
			}
			else if (wname == 'song_rate')
			{
				playbackRate = nums.value;
				applyRate();
			}
			else if (wname == 'note_susLength')
			{
				if (curSelectedNote != null)
				{
					curSelectedNote[2] = nums.value;
					dirtyNotes = true;
				}
			}
			else if (wname == 'cam_duration' || wname == 'cam_x' || wname == 'cam_y')
			{
				if (!updatingCamUI)
				{
					if (wname == 'cam_duration')
						camDurSteps = nums.value;
					else if (wname == 'cam_x')
						camOffX = nums.value;
					else
						camOffY = nums.value;

					applyCamUI();
				}
			}
			else if (wname == 'zoom_step' || wname == 'zoom_value' || wname == 'zoom_dur' || wname == 'zoom_interval' || wname == 'zoom_mult')
			{
				if (!updatingZoomUI)
				{
					switch (wname)
					{
						case 'zoom_step':
							zoomStepVal = Std.int(nums.value);
						case 'zoom_value':
							zoomValue = nums.value;
						case 'zoom_dur':
							zoomDur = nums.value;
						case 'zoom_interval':
							zoomInterval = Std.int(nums.value);
						case 'zoom_mult':
							zoomMult = nums.value;
					}

					applyZoomUI();
				}
			}
			else if (wname == 'bpm_value')
			{
				if (!updatingBpmUI && nums.value > 0)
				{
					bpmValue = nums.value;

					if (curSelectedBpm != null)
					{
						curSelectedBpm.bpm = nums.value;
						tempoChanged();
						autosaveSong();
					}
				}
			}
		}
	}

	function updateSectionUI():Void
	{
		var sec = _song.notes[curSection];

		stepperLength.value = sec.lengthInSteps;
		check_mustHitSection.checked = sec.mustHitSection;
		check_altAnim.checked = sec.altAnim;

		updateHeads();
	}

	function updateHeads():Void
	{
		leftIcon.changeIcon(PLAYER_ON_RIGHT ? _song.player2 : _song.player1);
		rightIcon.changeIcon(PLAYER_ON_RIGHT ? _song.player1 : _song.player2);
	}

	function updateNoteUI():Void
	{
		if (curSelectedNote != null)
		{
			stepperSusLength.value = (curSelectedNote[2] == null) ? 0 : curSelectedNote[2];
			check_noteAltAnim.checked = (getNoteType(curSelectedNote) == 1);
		}
	}

	function showStatus(msg:String):Void
	{
		statusTxt.text = msg;
		statusTimer = 4;
	}

	function isTyping():Bool
	{
		if (typingShit != null && typingShit.hasFocus)
			return true;

		for (s in steppers)
		{
			for (m in s.members)
			{
				if (m != null && Std.isOfType(m, FlxUIInputText))
				{
					var field:FlxUIInputText = cast m;
					if (field.hasFocus)
						return true;
				}
			}
		}

		return false;
	}

	function loadSong(daSong:String):Void
	{
		if (FlxG.sound.music != null)
			FlxG.sound.music.stop();

		if (vocals != null)
			vocals.stop();

		if (playerVocals != null)
			playerVocals.stop();

		FlxG.sound.playMusic(Paths.inst(daSong), 1.0);

		var oppVoices:String = Paths.voices(daSong, '-opponent');
		var playerVoices:String = Paths.voices(daSong, '-player');
		var plainVoices:String = Paths.voices(daSong);
		splitVocals = Paths.useSplitVocals(daSong, PlayState.difficulty);

		if (splitVocals)
		{
			vocals = openfl.utils.Assets.exists(oppVoices) ? new FlxSound().loadEmbedded(oppVoices) : new FlxSound();
			playerVocals = openfl.utils.Assets.exists(playerVoices) ? new FlxSound().loadEmbedded(playerVoices) : new FlxSound();
		}
		else
		{
			vocals = openfl.utils.Assets.exists(plainVoices) ? new FlxSound().loadEmbedded(plainVoices) : new FlxSound();
			playerVocals = new FlxSound();
		}

		FlxG.sound.list.add(vocals);
		FlxG.sound.list.add(playerVocals);

		pauseAll();
		applyRate();
		applyVocalMute();

		FlxG.sound.music.onComplete = function()
		{
			seek(0);
		};
	}

	function applyRate():Void
	{
		if (FlxG.sound.music != null)
			FlxG.sound.music.pitch = playbackRate;
		if (vocals != null)
			vocals.pitch = playbackRate;
		if (playerVocals != null)
			playerVocals.pitch = playbackRate;
	}

	function applyVocalMute():Void
	{
		if (vocals != null)
			vocals.volume = (splitVocals && muteOppVocals) ? 0 : 1;
		if (playerVocals != null)
			playerVocals.volume = (splitVocals && mutePlayerVocals) ? 0 : 1;
	}

	function isPlayerNote(lane:Int, mustHit:Bool):Bool
	{
		return (lane < 4) == mustHit;
	}

	function buildStrums():Void
	{
		var skin:NoteSkin = NoteSkin.current;

		var staticNames:Array<String> = [
			'arrow static instance 1',
			'arrow static instance 2',
			'arrow static instance 4',
			'arrow static instance 3'
		];
		var confirmNames:Array<String> = ['left confirm', 'down confirm', 'up confirm', 'right confirm'];

		for (col in 0...8)
		{
			var i:Int = col % 4;

			var spr:FlxSprite = new FlxSprite(GRID_X + col * GRID_SIZE, STRUM_SCREEN_Y);

			var colorswap:ColorSwap = new ColorSwap();
			spr.shader = colorswap.shader;
			colorswap.update(Note.arrowColors[i]);

			if (skin.pixel)
			{
				spr.loadGraphic(Paths.image(skin.image), true, 17, 17);
				spr.animation.add('static', [i]);
				spr.animation.add('confirm', [12 + i, 16 + i], 24, false);
			}
			else
			{
				spr.frames = Paths.getSparrowAtlas(skin.image);
				spr.animation.addByPrefix('static', staticNames[i]);
				spr.animation.addByPrefix('confirm', confirmNames[i], 24, false);
			}

			spr.antialiasing = skin.antialiasing;
			spr.animation.play('static');
			spr.setGraphicSize(GRID_SIZE, 0);
			spr.scrollFactor.set();
			add(spr);

			strumSprites.push(spr);
			strumLit.push(false);
			strumFlash.push(0);
			strumHoldUntil.push(0);

			setStrumAnim(col, 'static', true);
		}
	}

	function setStrumAnim(col:Int, name:String, force:Bool = false):Void
	{
		var spr:FlxSprite = strumSprites[col];
		spr.animation.play(name, force);
		spr.updateHitbox();
		spr.x = GRID_X + col * GRID_SIZE + (GRID_SIZE - spr.width) / 2;
		spr.y = STRUM_SCREEN_Y + (GRID_SIZE - spr.height) / 2;
		spr.alpha = (name == 'confirm') ? 1 : 0.6;
	}

	function lightStrum(col:Int, holdUntil:Float):Void
	{
		strumFlash[col] = 0.12;
		strumHoldUntil[col] = Math.max(strumHoldUntil[col], holdUntil);
		strumLit[col] = true;
		setStrumAnim(col, 'confirm', true);
	}

	function updateStrums(elapsed:Float, songPos:Float, playing:Bool):Void
	{
		for (col in 0...strumSprites.length)
		{
			if (!playing)
			{
				strumFlash[col] = 0;
				strumHoldUntil[col] = 0;
			}
			else
			{
				strumFlash[col] = Math.max(0, strumFlash[col] - elapsed);
			}

			var lit:Bool = strumFlash[col] > 0 || (playing && songPos < strumHoldUntil[col]);

			if (strumLit[col] && !lit)
			{
				strumLit[col] = false;
				setStrumAnim(col, 'static', true);
			}
		}
	}

	function pauseAll():Void
	{
		FlxG.sound.music.pause();
		vocals.pause();
		playerVocals.pause();
	}

	function stopAll():Void
	{
		FlxG.sound.music.stop();
		vocals.stop();
		playerVocals.stop();
	}

	function togglePlay():Void
	{
		if (FlxG.sound.music.playing)
		{
			pauseAll();
		}
		else
		{
			var t:Float = FlxG.sound.music.time;
			vocals.time = t;
			playerVocals.time = t;
			lastHitTime = t;

			vocals.play();
			playerVocals.play();
			FlxG.sound.music.play();
		}
	}

	function seek(t:Float):Void
	{
		t = FlxMath.bound(t, 0, FlxG.sound.music.length);

		pauseAll();

		FlxG.sound.music.time = t;
		vocals.time = t;
		playerVocals.time = t;

		Conductor.songPosition = t;
		lastHitTime = t;
	}

	function quant():Int
	{
		return quantList[quantIdx];
	}

	function snapTime():Float
	{
		return Conductor.stepCrochet * 16 / quant();
	}

	function jumpSections(amount:Int):Void
	{
		var target:Int = curSection + amount;

		if (target < 0)
			target = 0;

		if (target >= _song.notes.length)
		{
			if (endTime >= FlxG.sound.music.length)
				return;

			while (_song.notes.length <= target)
				addSection();
			rebuildTempo();
		}

		seek(secTimes[target]);
	}

	function copySection(sectionNum:Int):Void
	{
		var from:Int = curSection - sectionNum;

		if (sectionNum < 1 || from < 0 || _song.notes[from] == null)
		{
			showStatus("No section to copy from");
			return;
		}

		pushUndo();

		var offset:Float = secTimes[curSection] - secTimes[from];

		for (n in _song.notes[from].sectionNotes)
		{
			var arr:Array<Dynamic> = n;
			var copied:Array<Dynamic> = arr.copy();
			var t:Float = arr[0];
			copied[0] = t + offset;

			if (_song.notes[from].mustHitSection != _song.notes[curSection].mustHitSection)
				copied[1] = (Std.int(arr[1]) + 4) % 8;
			_song.notes[curSection].sectionNotes.push(copied);
		}

		dirtyNotes = true;
		autosaveSong();
	}

	function clearSection():Void
	{
		pushUndo();
		_song.notes[curSection].sectionNotes = [];
		curSelectedNote = null;

		dirtyNotes = true;
		autosaveSong();
	}

	function noteExistsAt(time:Float, lane:Int):Bool
	{
		var si:Int = sectionAtTime(time);
		var from:Int = Std.int(Math.max(0, si - 1));
		var to:Int = Std.int(Math.min(_song.notes.length, si + 2));

		for (i in from...to)
		{
			for (n in _song.notes[i].sectionNotes)
			{
				var arr:Array<Dynamic> = n;
				var t:Float = arr[0];
				if (Math.abs(t - time) < 1 && Std.int(arr[1]) == lane)
					return true;
			}
		}
		return false;
	}

	function getNoteType(arr:Array<Dynamic>):Int
	{
		if (arr[4] == true)
			return 2;
		if (arr[3] == true)
			return 1;
		return 0;
	}

	function getCustomType(arr:Array<Dynamic>):String
	{
		return (arr.length > 5 && arr[5] != null) ? Std.string(arr[5]) : '';
	}

	function setCustomType(arr:Array<Dynamic>, t:String):Void
	{
		if (t == '' && arr.length <= 5)
			return;
		while (arr.length < 5)
			arr.push(false);
		arr[5] = t;
	}

	function setNoteType(arr:Array<Dynamic>, type:Int):Void
	{
		arr[3] = (type == 1);
		arr[4] = (type == 2);
	}

	private function addNote(mx:Float, my:Float):Void
	{
		var noteStrum:Float = FlxMath.roundDecimal(stepToTime(snappedStep(my)), 3);
		var col:Int = Std.int(FlxMath.bound(Math.floor((mx - GRID_X) / GRID_SIZE), 0, 7));

		if (noteStrum < 0)
			return;

		ensureSectionFor(noteStrum);
		var si:Int = sectionAtTime(noteStrum);
		var sec:SwagSection = _song.notes[si];
		var noteData:Int = laneToCol(col, sec.mustHitSection);

		if (noteExistsAt(noteStrum, noteData))
			return;

		pushUndo();

		var newNote:Array<Dynamic> = [noteStrum, noteData, 0, curNoteType == 1, curNoteType == 2];
		sec.sectionNotes.push(newNote);
		curSelectedNote = newNote;
		curSelectedSec = si;

		setCustomType(newNote, curCustomType);
		if (FlxG.keys.pressed.CONTROL)
		{
			var mirrorLane:Int = (noteData + 4) % 8;
			if (!noteExistsAt(noteStrum, mirrorLane))
			{
				var mirrored:Array<Dynamic> = [noteStrum, mirrorLane, 0, curNoteType == 1, curNoteType == 2];
				sec.sectionNotes.push(mirrored);
			}
		}

		dirtyNotes = true;
		updateNoteUI();
		autosaveSong();
	}

	function selectNote(note:Note):Void
	{
		var data:Array<Dynamic> = noteLookup.get(note);
		if (data == null)
			return;

		curSelectedNote = data;
		curSelectedSec = noteSecLookup.get(note);

		dirtyNotes = true;
		updateNoteUI();
	}

	function deleteNote(note:Note):Void
	{
		var data:Array<Dynamic> = noteLookup.get(note);
		if (data == null)
			return;

		pushUndo();

		_song.notes[noteSecLookup.get(note)].sectionNotes.remove(data);
		if (curSelectedNote == data)
			curSelectedNote = null;

		dirtyNotes = true;
		autosaveSong();
	}

	function deleteSelectedNote():Void
	{
		if (curSelectedNote == null)
			return;

		pushUndo();

		_song.notes[curSelectedSec].sectionNotes.remove(curSelectedNote);
		curSelectedNote = null;

		dirtyNotes = true;
		autosaveSong();
	}

	function changeNoteSustain(value:Float):Void
	{
		if (curSelectedNote != null)
		{
			pushUndo();

			var cur:Float = (curSelectedNote[2] == null) ? 0 : curSelectedNote[2];
			curSelectedNote[2] = Math.max(cur + value, 0);

			updateNoteUI();
			dirtyNotes = true;
		}
	}

	function toggleAltAnimNote():Void
	{
		if (curSelectedNote != null)
		{
			pushUndo();
			setNoteType(curSelectedNote, (getNoteType(curSelectedNote) + 1) % 3);
			updateNoteUI();
			dirtyNotes = true;
		}
	}

	function snapshot():Array<Array<Dynamic>>
	{
		var snap:Array<Array<Dynamic>> = [];

		for (sec in _song.notes)
		{
			var notes:Array<Dynamic> = [];
			for (n in sec.sectionNotes)
			{
				var arr:Array<Dynamic> = n;
				notes.push(arr.copy());
			}
			snap.push(notes);
		}

		return snap;
	}

	function restoreSnapshot(snap:Array<Array<Dynamic>>):Void
	{
		for (i in 0..._song.notes.length)
		{
			if (i < snap.length)
				_song.notes[i].sectionNotes = snap[i];
			else
				_song.notes[i].sectionNotes = [];
		}

		curSelectedNote = null;
		dirtyNotes = true;
		autosaveSong();
	}

	function pushUndo():Void
	{
		undoStack.push(snapshot());
		if (undoStack.length > 100)
			undoStack.shift();

		redoStack = [];
	}

	function undo():Void
	{
		if (undoStack.length == 0)
		{
			showStatus("Nothing to undo");
			return;
		}

		redoStack.push(snapshot());
		restoreSnapshot(undoStack.pop());
		showStatus("Undo");
	}

	function redo():Void
	{
		if (redoStack.length == 0)
		{
			showStatus("Nothing to redo");
			return;
		}

		undoStack.push(snapshot());
		restoreSnapshot(redoStack.pop());
		showStatus("Redo");
	}

	override function update(elapsed:Float)
	{
		var music = FlxG.sound.music;

		Conductor.songPosition = music.time;
		_song.song = typingShit.text;

		var songPos:Float = Conductor.songPosition;
		var typing:Bool = isTyping();
		var ctrl:Bool = FlxG.keys.pressed.CONTROL;
		var shift:Bool = FlxG.keys.pressed.SHIFT;

		songEndY = timeToY(music.length);

		var newSec:Int = sectionAtTime(songPos);
		if (newSec != curSection)
		{
			curSection = newSec;
			applyConductorBPM();
			updateSectionUI();
		}

		applyConductorBPM();

		curStep = Std.int(Math.floor(Math.max(0, timeToStep(songPos))));
		updateBeat();

		strumLine.y = timeToY(songPos);
		FlxG.camera.scroll.set(0, strumLine.y - STRUM_SCREEN_Y);

		var camTop:Float = FlxG.camera.scroll.y;
		var camBottom:Float = camTop + FlxG.height;

		updateGridChunks(camTop);
		updateSectionMarkers(camTop, camBottom);

		if (dirtyNotes || camTop < renderedTop + 600 || camBottom > renderedBottom - 600)
			refreshNotes(camTop - 2400, camBottom + 2400);

		if (statusTimer > 0)
		{
			statusTimer -= elapsed;
			if (statusTimer <= 0)
				statusTxt.text = "";
		}

		autosaveTimer += elapsed;
		if (autosaveTimer >= 60)
		{
			autosaveTimer = 0;
			autosaveSong();
		}

		if (music.playing)
		{
			var played:Bool = false;
			var from:Int = Std.int(Math.max(0, curSection - 1));
			var to:Int = Std.int(Math.min(_song.notes.length, curSection + 2));

			for (si in from...to)
			{
				var mustHit:Bool = _song.notes[si].mustHitSection;

				for (n in _song.notes[si].sectionNotes)
				{
					var arr:Array<Dynamic> = n;
					var t:Float = arr[0];

					if (t > lastHitTime && t <= songPos)
					{
						var lane:Int = Std.int(arr[1]);
						var sus:Float = (arr[2] == null) ? 0 : arr[2];
						var isPlayer:Bool = isPlayerNote(lane, mustHit);

						if (hitsoundSide == 0 || (hitsoundSide == 1 && !isPlayer) || (hitsoundSide == 2 && isPlayer))
							played = true;

						lightStrum(laneToCol(lane, mustHit), t + sus);
					}
				}
			}

			if (played && hitsoundsEnabled)
				FlxG.sound.play(hitsoundPath, 1.0);
		}
		lastHitTime = songPos;

		updateStrums(elapsed, songPos, music.playing);

		var mx:Float = mouseWX();
		var my:Float = mouseWY();

		if (FlxG.mouse.justPressed || FlxG.mouse.justPressedRight)
		{
			var hitNote:Note = null;
			for (note in curRenderedNotes.members)
			{
				if (note != null && note.exists && mx >= note.x && mx < note.x + GRID_SIZE && my >= note.y && my < note.y + GRID_SIZE)
				{
					hitNote = note;
					break;
				}
			}

			if (hitNote != null)
			{
				if (FlxG.mouse.justPressed && ctrl)
					selectNote(hitNote);
				else
					deleteNote(hitNote);
			}
			else if (FlxG.mouse.justPressed && mouseInGrid(mx, my))
			{
				addNote(mx, my);
			}
		}

		if ((FlxG.mouse.justPressed || FlxG.mouse.justPressedRight)
			&& mx >= BPM_X
			&& mx < BPM_X + BPM_W
			&& my >= 0
			&& my < songEndY)
		{
			var hitBpm:BpmEvent = null;
			for (bev in _song.bpmEvents)
			{
				var bevY:Float = timeToY(bev.time);
				if (my >= bevY && my < bevY + GRID_SIZE)
				{
					hitBpm = bev;
					break;
				}
			}

			if (FlxG.mouse.justPressedRight)
			{
				if (hitBpm != null)
				{
					_song.bpmEvents.remove(hitBpm);
					if (curSelectedBpm == hitBpm)
						curSelectedBpm = null;
					updateBpmUI();
					tempoChanged();
					autosaveSong();
				}
			}
			else if (hitBpm != null)
			{
				curSelectedBpm = hitBpm;
				updateBpmUI();
				dirtyNotes = true;
				showStatus("BPM event selected (BPM tab)");
			}
			else
			{
				var bpmTime:Float = FlxMath.roundDecimal(stepToTime(Math.floor(my / GRID_SIZE)), 3);

				if (bpmTime <= 0)
					showStatus("Start BPM is set in the Song tab");
				else
				{
					var newBpmEv:BpmEvent = {time: bpmTime, bpm: bpmValue};
					_song.bpmEvents.push(newBpmEv);
					curSelectedBpm = newBpmEv;
					updateBpmUI();
					tempoChanged();
					autosaveSong();
				}
			}
		}

		if ((FlxG.mouse.justPressed || FlxG.mouse.justPressedRight)
			&& mx >= CAM_X
			&& mx < CAM_X + CAM_W
			&& my >= 0
			&& my < songEndY)
		{
			var hitEv:CamEvent = null;
			for (ev in _song.cameraEvents)
			{
				var ey:Float = timeToY(ev.time);
				if (my >= ey && my < ey + GRID_SIZE)
				{
					hitEv = ev;
					break;
				}
			}

			if (FlxG.mouse.justPressedRight)
			{
				if (hitEv != null)
				{
					_song.cameraEvents.remove(hitEv);
					if (curSelectedCam == hitEv)
					{
						curSelectedCam = null;
						updateCamUI();
					}
				}
			}
			else if (hitEv != null)
			{
				if (ctrl)
				{
					curSelectedCam = hitEv;
					updateCamUI();
					showStatus("Camera event selected (Camera tab)");
				}
				else
					hitEv.target = (hitEv.target + 1) % 3;
			}
			else
			{
				var evTime:Float = FlxMath.roundDecimal(stepToTime(snappedStep(my)), 3);
				var newEv:CamEvent = makeCamEvent(evTime, curCamTarget);
				_song.cameraEvents.push(newEv);
				_song.cameraEvents.sort(function(a, b) return Std.int(a.time - b.time));
				curSelectedCam = newEv;
				updateCamUI();
			}

			dirtyNotes = true;
			autosaveSong();
		}

		if ((FlxG.mouse.justPressed || FlxG.mouse.justPressedRight)
			&& mx >= ZOOM_X
			&& mx < ZOOM_X + ZOOM_W
			&& my >= 0
			&& my < songEndY)
		{
			if (!zoomWritable)
				showStatus("Zoom events are not editable (see Zoom tab)");
			else
			{
				var zStep:Int = Std.int(Math.floor(my / GRID_SIZE));
				var hitZoom:ZoomEvent = null;

				for (zev in zoomScript.events)
				{
					if (zev.step == zStep)
					{
						hitZoom = zev;
						break;
					}
				}

				if (FlxG.mouse.justPressedRight)
				{
					if (hitZoom != null)
					{
						zoomScript.events.remove(hitZoom);
						if (curSelectedZoom == hitZoom)
							curSelectedZoom = null;
						markZoomDirty();
					}
				}
				else if (hitZoom != null)
				{
					curSelectedZoom = hitZoom;
					updateZoomUI();
					dirtyNotes = true;
					showStatus("Zoom event selected (Zoom tab)");
				}
				else
				{
					var newZoom:ZoomEvent = new ZoomEvent(zStep);
					newZoom.hasZoom = zoomHasZoom || !zoomHasMod;
					newZoom.zoom = zoomValue;
					newZoom.dur = zoomDur;
					newZoom.ease = zoomEaseName;
					newZoom.hasMod = zoomHasMod;
					newZoom.interval = zoomInterval;
					newZoom.mult = zoomMult;

					zoomScript.events.push(newZoom);
					zoomScript.events.sort(function(a, b) return a.step - b.step);
					curSelectedZoom = newZoom;
					markZoomDirty();
				}
			}
		}

		if (mouseInGrid(mx, my))
		{
			dummyArrow.visible = true;
			dummyArrow.x = GRID_X + Math.floor((mx - GRID_X) / GRID_SIZE) * GRID_SIZE;
			dummyArrow.y = snappedStep(my) * GRID_SIZE;
		}
		else
		{
			dummyArrow.visible = false;
		}

		if (ctrl)
		{
			if (FlxG.keys.justPressed.S)
				saveLevel();

			if (!typing)
			{
				if (FlxG.keys.justPressed.Z)
				{
					if (shift)
						redo();
					else
						undo();
				}

				if (FlxG.keys.justPressed.Y)
					redo();
			}
		}

		if (!typing)
		{
			if (FlxG.keys.justPressed.ENTER)
			{
				lastSection = curSection;
				autosaveSong();
				saveZoomScript();

				PlayState.startPosition = shift ? music.time : 0;

				PlayState.SONG = _song;
				music.pitch = 1;
				stopAll();
				FlxG.switchState(new PlayState());
				return;
			}

			if (FlxG.keys.justPressed.X)
				toggleAltAnimNote();

			if (FlxG.keys.justPressed.E)
				changeNoteSustain(Conductor.stepCrochet);
			if (FlxG.keys.justPressed.Q)
				changeNoteSustain(-Conductor.stepCrochet);

			if (FlxG.keys.justPressed.DELETE)
				deleteSelectedNote();

			if (FlxG.keys.justPressed.TAB)
			{
				if (shift)
				{
					UI_box.selected_tab -= 1;
					if (UI_box.selected_tab < 0)
						UI_box.selected_tab = 5;
				}
				else
				{
					UI_box.selected_tab += 1;
					if (UI_box.selected_tab >= 6)
						UI_box.selected_tab = 0;
				}
			}

			if (FlxG.keys.justPressed.SPACE)
				togglePlay();

			if (FlxG.keys.justPressed.R && !ctrl)
				seek(shift ? 0 : secTimes[curSection]);

			if (FlxG.keys.justPressed.RIGHT)
			{
				quantIdx = Std.int(Math.min(quantIdx + 1, quantList.length - 1));
				showStatus("Snap: 1/" + quant());
			}
			if (FlxG.keys.justPressed.LEFT)
			{
				quantIdx = Std.int(Math.max(quantIdx - 1, 0));
				showStatus("Snap: 1/" + quant());
			}

			var sectionJump:Int = shift ? 4 : 1;
			if (FlxG.keys.justPressed.D)
				jumpSections(sectionJump);
			if (FlxG.keys.justPressed.A)
				jumpSections(-sectionJump);

			if (FlxG.mouse.wheel != 0)
				seek(music.time - (FlxG.mouse.wheel * Conductor.stepCrochet * 0.4));

			if (!ctrl)
			{
				if (FlxG.keys.justPressed.W || FlxG.keys.justPressed.S)
				{
					var dirJ:Int = FlxG.keys.justPressed.W ? -1 : 1;
					seek(music.time + dirJ * snapTime());
					scrollHold = 0;
				}
				else if (FlxG.keys.pressed.W || FlxG.keys.pressed.S)
				{
					scrollHold += elapsed;
					if (scrollHold > 0.3)
					{
						var dir:Int = FlxG.keys.pressed.W ? -1 : 1;
						var speed:Float = shift ? 4000 : 1000;
						seek(music.time + dir * speed * elapsed);
					}
				}
				else
				{
					scrollHold = 0;
				}
			}

			if (FlxG.keys.justPressed.ONE)
			{
				curCamTarget = 0;
				showStatus("New camera events: Dad");
			}
			if (FlxG.keys.justPressed.TWO)
			{
				curCamTarget = 1;
				showStatus("New camera events: BF");
			}
			if (FlxG.keys.justPressed.THREE)
			{
				curCamTarget = 2;
				showStatus("New camera events: GF");
			}
		}

		bpmTxt.text = Std.string(FlxMath.roundDecimal(Conductor.songPosition / 1000, 2))
			+ " / "
			+ Std.string(FlxMath.roundDecimal(music.length / 1000, 2))
			+ "\nSection: "
			+ curSection
			+ "\nStep: "
			+ curStep
			+ " | Beat: "
			+ curBeat
			+ "\nBPM: "
			+ Conductor.bpm
			+ "\nSnap: 1/"
			+ quant()
			+ "\nRate: "
			+ playbackRate
			+ "x"
			+ "\nNotes: "
			+ totalNotes;

		super.update(elapsed);
	}

	function loadJson(song:String):Void
	{
		PlayState.SONG = Song.loadFromJson(song.toLowerCase(), song.toLowerCase());
		LoadingState.loadAndSwitchState(new ChartingState());
	}

	function loadAutosave():Void
	{
		if (FlxG.save.data.autosave == null)
		{
			showStatus("No autosave found");
			return;
		}

		PlayState.SONG = Song.parseJSONshit(FlxG.save.data.autosave);
		FlxG.resetState();
	}

	function autosaveSong():Void
	{
		FlxG.save.data.autosave = Json.stringify({
			"song": _song
		});
		FlxG.save.flush();
	}

	private function saveLevel()
	{
		saveZoomScript();

		var json = {
			"song": _song
		};

		var data:String = Json.stringify(json, "\t");

		if ((data != null) && (data.length > 0))
		{
			var suffix:String = CoolUtil.chartSuffix(PlayState.difficulty);

			var fileName:String = _song.song.toLowerCase() + suffix + ".json";

			#if sys
			var dir:String = "assets/data/songs/" + _song.song.toLowerCase();
			var path:String = dir + "/" + fileName;

			try
			{
				if (!FileSystem.exists(dir))
					FileSystem.createDirectory(dir);

				File.saveContent(path, data.trim());
				showStatus("Saved: " + path);
				FlxG.log.notice("Saved successfully to: " + path);
			}
			catch (e:Dynamic)
			{
				showStatus("Error while saving: " + e);
				FlxG.log.error("Error while saving: " + e);
			}
			#else
			_file = new FileReference();
			_file.addEventListener(Event.COMPLETE, onSaveComplete);
			_file.addEventListener(Event.CANCEL, onSaveCancel);
			_file.addEventListener(IOErrorEvent.IO_ERROR, onSaveError);
			_file.save(data.trim(), fileName);
			#end
		}
	}

	function releaseFile():Void
	{
		if (_file == null)
			return;

		_file.removeEventListener(Event.COMPLETE, onSaveComplete);
		_file.removeEventListener(Event.CANCEL, onSaveCancel);
		_file.removeEventListener(IOErrorEvent.IO_ERROR, onSaveError);
		_file = null;
	}

	function onSaveComplete(_):Void
	{
		releaseFile();
		showStatus("Level data saved");
	}

	function onSaveCancel(_):Void
	{
		releaseFile();
	}

	function onSaveError(_):Void
	{
		releaseFile();
		showStatus("Problem saving level data");
	}
}
