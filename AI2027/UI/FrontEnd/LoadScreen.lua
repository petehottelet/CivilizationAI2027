-- ===========================================================================
--
--	Loading screen as player goes from shell to game state.
--
-- ===========================================================================

include( "InputSupport" );
include( "InstanceManager" );
include( "SupportFunctions" );
include( "Civ6Common" );
include( "Colors") ;

-- ===========================================================================
--	Action Hotkeys
-- ===========================================================================
local m_actionHotkeyStartGame		:number = Input.GetActionId("StartGame");
local m_actionHotkeyStartGameAlt	:number = Input.GetActionId("StartGameAlt");



-- ===========================================================================
--	CONSTANTS
-- ===========================================================================

local DARKEN_AMOUNT			:number = -25;
local MIN_BLACK_Y			:number = 2;	-- Minimum size for black boxes on row bars
local SIZE_BUILDING_ICON	:number = 32;
local SIZE_CIV_LOGO_ICON	:number = 256;	-- Size of the logo in the background
local SIZE_UNIT_ICON		:number = 32;
local TIMEOUT_LOAD			:number = 1000;	-- # of frames before a timeout occurs obtaining player data for load screen

-- Match the setup PlayerItems order. Awakening clears the Kaiju unit's
-- TraitType, so a trait scan alone only finds it in ordinary games.
local city01Features = {
	{ medal="OVERSEER", title="LOC_UNIT_A27_COORDINATION_FRAME_NAME" },
	{ medal="SAPIEN",   title="LOC_A27_CITY01_FEATURE_ARCHON" },
	{ medal="KAIJU",    title="LOC_A27_CITY01_FEATURE_ARCHON" },
	{ medal="FOUNDRY",  title="LOC_BUILDING_A27_CITY01_WAR_FOUNDRY_NAME" },
	{ medal="TOWER",    title="LOC_DISTRICT_A27_ANTHROCOMPUTE_TOWER_NAME" },
	{ medal="ARC_LINE", title="LOC_IMPROVEMENT_A27_ARC_LINE_NAME" },
};

local function City01Cell(parent, feature, y)
	local cell = {};
	ContextPtr:BuildInstanceForControl("IconInfoInstance", cell, parent);
	-- The 46px atlas has a one-pixel sampling gutter around a 44px medal.
	cell.Icon:SetSizeVal(46, 46);
	cell.Icon:SetIcon("ICON_A27_CITY01_MEDAL_" .. feature.medal);
	cell.Icon:SetAnchor("L,C");
	cell.Icon:SetOffsetVal(-1, y);
	cell.TextStack:SetAnchor("L,C");
	cell.TextStack:SetOffsetVal(54, y);
	cell.TextStack:SetStackPadding(2);
	cell.Header:SetWrapWidth(206);
	cell.Header:SetColor(UI.GetColorValueFromHexLiteral(0xFFB7E6FA));
	cell.Header:SetText(Locale.ToUpper(Locale.Lookup(feature.title)));
	cell.Description:SetWrapWidth(206);
	cell.Description:SetText(Locale.Lookup("LOC_A27_CITY01_FEATURE_" .. feature.medal));
	cell.TextStack:CalculateSize();
	return cell;
end

local function BuildCity01Features()
	-- One full-width row per wrap in the native stack (14px WrapPadding).
	-- Nest the right cell so the 20px gutter is independent of stack padding.
	for i = 1, #city01Features, 2 do
		local extra = i == 1 and 4 or 0;
		local left = City01Cell(Controls.FeaturesStack, city01Features[i], extra / 2);
		local right = City01Cell(left.Top, city01Features[i+1], extra / 2);
		local height = math.max(44, left.TextStack:GetSizeY(), right.TextStack:GetSizeY()) + extra;
		left.Top:SetSizeVal(540, height);
		right.Top:SetSizeVal(260, height);
		right.Top:SetOffsetX(280);
		left.Top:ReprocessAnchoring();
	end
end

-- Measure all three icon rows before positioning the stack. The 765px text
-- container is centered in the banner. The button backing begins 238px
-- above its bottom edge, including the part above the Begin Game ribbon.
local function ApplyCity01LoadingLayout(leaderType)
	if leaderType ~= "LEADER_A27_CITY01" or not Controls.MainStack then return; end
	local stack = Controls.MainStack;
	-- At 720p the top of the centered container is above the viewport.
	local top = math.max(0, math.ceil((765 - Controls.Background:GetSizeY()) / 2) + 12);
	local available = (Controls.Banner:GetSizeY() + 765) / 2 - 238 - 24 - top;
	Controls.FeaturesStack:CalculateSize();
	local function FitCopy()
		for padding = 16, 3, -1 do
			stack:SetStackPadding(padding);
			stack:CalculateSize();
			if stack:GetSizeY() <= available then return true; end
		end
		return false;
	end
	-- Reclaim breathing room after removing the preamble on short screens.
	if not FitCopy() then
		Controls.EraInfo:SetHide(true);
		FitCopy();
	end
	stack:SetOffsetY(top);
	stack:ReprocessAnchoring();
end


-- ===========================================================================
--	MEMBERS / VARIABLES
-- ===========================================================================
local m_isLoadComplete				:boolean = false;
local m_isResyncLoad				:boolean = false;
local m_isTraitsFullDescriptions	:boolean = false;
local m_hasCity01Rows				:boolean = false;
local m_city01IntroState			:string = "closed";

-- Portrait uses StretchMode="Auto", which would show the entire atlas.
-- Borrow the fixed-size Image from the existing Firaxis icon instance in
-- the very same container, behind the banner. Keep the still bound underneath
-- and show exactly one of the two images to avoid doubling feathered edges.
local idle, idleTime, idleFrame;

local function StopOverseerIdle()
	if idleTime == nil then return; end
	ContextPtr:ClearUpdate();
	idle.Top:SetHide(true);
	idle.Icon:UnloadTexture();
	idleTime = nil;
end

local function UpdateOverseerIdle(dt)
	if idleTime == nil then return; end
	idleTime = (idleTime + dt * 24) % 77;
	local frame = math.floor(idleTime);
	if frame ~= idleFrame then
		-- One BC3 block of replicated pixels surrounds each 720x1080 cell.
		idle.Icon:SetTextureOffsetVal(4 + (frame % 11) * 728, 4 + math.floor(frame / 11) * 1088);
		idleFrame = frame;
	end
end

local function StartOverseerIdle()
	if m_city01IntroState == "closed" or m_isResyncLoad
		or Options.GetUserOption("Interface", "PlayHistoricMomentAnimation") == 0 then
		StopOverseerIdle();
		return;
	end
	if not idle then
		local cell = {};
		ContextPtr:BuildInstanceForControl("IconInfoInstance", cell, Controls.PortraitContainer);
		cell.Top:SetHide(true);
		cell.Top:SetAnchor("C,T");
		cell.Top:SetSizeVal(720, 1080);
		cell.TextStack:SetHide(true);
		cell.Icon:SetOffsetVal(0, 0);
		cell.Icon:SetSizeVal(720, 1080);
		cell.Top:ReprocessAnchoring();
		idle = cell;
	end
	if idleTime == nil then
		idle.Icon:SetTexture(4, 4, "A27_Overseer_Idle.dds");
		if not idle.Icon:HasTexture() then return; end
		idleTime, idleFrame = 0, 0;
		ContextPtr:SetUpdate(UpdateOverseerIdle);
	end
	idle.Top:SetHide(false);
	Controls.Portrait:SetHide(true);
end



-- ===========================================================================
--	FUNCTIONS
-- ===========================================================================

-- ===========================================================================
-- Keep the stock banner intact underneath the custom scene. If the context
-- or a texture is missing, the stock Begin Game button is still available.
local commonwealth, sceneVisible, showingRome;

local function IsRomeScenario(localPlayer, leaderType, civType)
	if localPlayer ~= 0 or leaderType ~= "LEADER_TRAJAN" or civType ~= "CIVILIZATION_ROME"
		or GameConfiguration.IsAnyMultiplayer() then return false; end
	local flag = GameConfiguration.GetValue("A27_ROME_START");
	return flag == true or flag == 1 or flag == "1";
end

local function HideCommonwealth()
	if commonwealth and sceneVisible then
		commonwealth:SetHide(true);
		sceneVisible = false;
	end
end

local function PresentCommonwealth(rome)
	local language = Locale.GetCurrentLanguage();
	if not language or language.Type ~= "en_US" then return false; end
	if not commonwealth then
		commonwealth = ContextPtr:LoadNewContext("A27CommonwealthLoad", Controls.Background);
		if not commonwealth then return false; end
	end
	commonwealth:SetHide(false);
	local request = {
		rome = rome,
		ready = m_isLoadComplete,
		saved = GameConfiguration.IsSavedGame(),
		motion = Options.GetUserOption("Interface", "PlayHistoricMomentAnimation") ~= 0,
		activate = OnActivateButtonClicked,
	};
	LuaEvents.A27CommonwealthScene(request);
	return request.visible;
end

local function TryCommonwealth(rome)
	local ok, visible = pcall(PresentCommonwealth, rome);
	sceneVisible = ok and visible;
	showingRome = sceneVisible and rome;
	if commonwealth and not sceneVisible then commonwealth:SetHide(true); end
	Controls.BackgroundImage:SetHide(sceneVisible == true);
	return sceneVisible;
end

local function CloseCity01Intro()
	HideCommonwealth();
	StopOverseerIdle();
	if m_city01IntroState == "playing" then
		UI.PlaySound("Stop_A27_City01_DOM");
	end
	m_city01IntroState = "closed";
end

function OnActivateButtonClicked()
	Controls.BackgroundImage:UnloadTexture();
	Controls.Portrait:UnloadTexture();
	CloseCity01Intro();
	Events.LoadScreenClose();
	UI.PlaySound("STOP_SPEECH_DAWNOFMAN");
	UI.StartStopMenuMusic(false);
	UI.PlaySound("Game_Begin_Button_Click");
	UI.PlaySound("Set_View_3D");
	UIManager:DequeuePopup( ContextPtr );

	Input.SetActiveContext( InputContext.World );

	if(UILens.IsPlayerLensSetToActive()) then
		UILens.SetActive("Default");
	end

    UI.SetExitOnClose(false);

	-- In PlayByCloud, we should trigger another cloud notification check now.  
	-- This will ensure the player gets a notification for the next cloud match so they can daisy chain all their turns quickly.
	if(GameConfiguration.IsPlayByCloud()) then
		local kandoConnected = FiraxisLive.IsFiraxisLiveLoggedIn();
		if(kandoConnected) then
			FiraxisLive.CheckForCloudNotifications();
		end
	end
end

-- ===========================================================================
--	Input Processing
-- ===========================================================================
function OnInput( uiMsg, wParam, lParam )
    if uiMsg == KeyEvents.KeyUp then
        if wParam == Keys.VK_ESCAPE then
			if m_isLoadComplete then
				OnActivateButtonClicked();
				return true;
			end
        end
    end
    return false;	-- Don't consume all; let hotkey action system get a crack
end

-- ===========================================================================
--	Hotkey
-- ===========================================================================
function OnInputActionTriggered( actionId:number )
	if	actionId == m_actionHotkeyStartGame		or
		actionId == m_actionHotkeyStartGameAlt	then
		if m_isLoadComplete then
			OnActivateButtonClicked();
		end
	end		

end

-- ===========================================================================
function RegisterButtonCallbacks()
	Controls.ActivateButton:RegisterCallback( Mouse.eMouseEnter, function() UI.PlaySound("Main_Menu_Mouse_Over"); end );
	Controls.ActivateButton:RegisterCallback( Mouse.eLClick, OnActivateButtonClicked );
	Controls.StartLabelButton:RegisterCallback( Mouse.eLClick, OnActivateButtonClicked );
end

-- ===========================================================================
function ClearButtonCallbacks()
	Controls.ActivateButton:ClearCallback( Mouse.eLClick );
	Controls.ActivateButton:ClearCallback( Mouse.eMouseEnter );
	Controls.StartLabelButton:ClearCallback( Mouse.eLClick );
end

-- ===========================================================================
--	UI Event
-- ===========================================================================
function OnShow()
	HideCommonwealth();
	if m_city01IntroState == "closed" then
		m_city01IntroState = "ready";
	end
	
	m_isLoadComplete	= false;
	m_isResyncLoad		= UI.IsResyncLoadInProgress(); -- Remember if this is a resync load for later.

	UIManager:SetUICursor( 1 );
	Controls.FadeAnim:SetToBeginning();	
	Controls.ActivateButton:SetHide(true);	
	Controls.LoadingContainer:SetHide(false);

	-- Wait until game configuration data is ready before showing anything.
	Controls.BackgroundImage:SetHide(true);
	Controls.Banner:SetHide(true);
	Controls.Portrait:SetHide(true);
	
	-- Clear button callbacks until loading is complete.
	ClearButtonCallbacks();

	-- Signal to a potentially raised state transition context that we're up (so it can hide).
	LuaEvents.Lower_State_Transition("LoadScreen");
end

-- ===========================================================================
--	UI Event
-- ===========================================================================
function OnHide()
	CloseCity01Intro();
	UIManager:SetUICursor( 0 );
end

-- ===========================================================================
function OnInit( isReload:boolean )
	if isReload then		
		OnShow();
		OnLoadScreenContentReady();
		OnLoadGameViewStateDone();
	end
end

-- ===========================================================================
--	All game data exists for the player in order to fill out the screen.
--	Do it...
-- ===========================================================================
function OnLoadScreenContentReady()

	if (GameConfiguration:IsWorldBuilderEditor()) then
		-- This needs to show some kind of World Builder splash screen.
		-- It can't show leaders, etc., they may not be initialized.
		return;
	end

	-- Because Game.GetLocalPlayer() not servicing yet use the network flavor;
	-- if in a hotseat mode the first slot may not be set to the human.
	local localPlayer	:number = Network.GetLocalPlayerID();
	if GameConfiguration.IsHotseat() then

		local maxPlayers :number = MapConfiguration.GetMaxMajorPlayers();
		for playerID = 0, maxPlayers-1,1 do
			local pPlayerConfig :table	= PlayerConfigurations[playerID];
			local slotStatus	:number = pPlayerConfig:GetSlotStatus();
			
			-- Potentially change the localPlayer number to the first human
			-- player in a slot.
			if slotStatus == SlotStatus.SS_TAKEN then
				localPlayer = playerID;	
				break;
			end
		end	
	end	

	local primaryColor, secondaryColor  = UI.GetPlayerColors( localPlayer );

	if primaryColor == nil then
		primaryColor = UI.GetColorValueFromHexLiteral(0xff99aaaa);
		UI.DataError("NIL primary color; likely player object not ready... using default color.");
	end
	if secondaryColor == nil then
		secondaryColor = UI.GetColorValueFromHexLiteral(0xffaa9999);
		UI.DataError("NIL secondary color; likely player object not ready... using default color.");
	end

	local backColor						= UI.DarkenLightenColor(primaryColor, DARKEN_AMOUNT, 255);
	Controls.Banner:SetColor(backColor);
	
	local playerConfig		:table = PlayerConfigurations[localPlayer];
	if playerConfig == nil then
		UI.DataError("Received NIL playerConfig for player #"..tostring(localPlayer));
	else
		local backgroundTexture:string;
		local leaderType:string = playerConfig:GetLeaderTypeName();
		local loadingInfo:table = GameInfo.LoadingInfo[leaderType];
		if loadingInfo and loadingInfo.BackgroundImage then
			backgroundTexture = loadingInfo.BackgroundImage;
		else
			backgroundTexture = leaderType .. "_BACKGROUND";
		end
	
		Controls.BackgroundImage:SetTexture( backgroundTexture );
		if (not Controls.BackgroundImage:HasTexture()) then
			UI.DataError("Failed to load background image texture: "..backgroundTexture);
			Controls.BackgroundImage:SetTexture("LEADER_T_ROOSEVELT_BACKGROUND");	-- Set to well known texture
		end

		-- fix 720P
		if (Controls.Background:GetSizeY() < 768) then
			Controls.Banner:SetSizeY(920);
			Controls.MainStack:SetOffsetY(20);
		else
			Controls.Banner:SetSizeY(987);
			Controls.MainStack:SetOffsetY(0);
		end

		local LEADER_CONTAINER_X = 512;
		local offsetX = math.floor((Controls.Portrait:GetSizeX() - LEADER_CONTAINER_X)/2);
		if leaderType ~= "LEADER_A27_CITY01" and offsetX > 0 then
			Controls.Portrait:SetOffsetX(offsetX);
		else
			Controls.Portrait:SetOffsetX(0);
		end

		local portraitName:string;
		if loadingInfo and loadingInfo.ForegroundImage then
			portraitName = loadingInfo.ForegroundImage;
		else
			portraitName = leaderType .. "_NEUTRAL";
		end
	
		Controls.Portrait:SetTexture( portraitName );
		if (not Controls.Portrait:HasTexture()) then
			UI.DataError("We are lacking a texture for "..portraitName);
		end
		Controls.CivName:SetText( Locale.ToUpper( Locale.Lookup(playerConfig:GetCivilizationDescription())) );

	
		local eraInfoText;
		local leaderInfoText;

		local startEra = GameInfo.Eras[ GameConfiguration.GetStartEra() ];
		if (GameConfiguration.IsSavedGame()) then
			-- Returns a list of 1 entry...
			local metaData = UI.GetSaveGameMetaData();
			if(metaData and #metaData == 1) then
				local item = metaData[1];
				local saveEra = GameInfo.Eras[ item.HostEra ];
				if(saveEra) then
					startEra = saveEra;
				end
			end
		end

		if (startEra ~= nil) then
			eraInfoText = startEra.Description;
		end

		local challengeName;
		local challengeInfoText;

		local isChallengeActive = Challenges.IsChallengeActive();
		if isChallengeActive then
			challengeName = Challenges.GetLocalizedChallengeNameText();
			challengeInfoText = Challenges.GetLocalizedChallengeLoadingScreenDescriptionText();
		end

		local kLeader	:table = GameInfo.Leaders[leaderType];
		local leaderName;
		if kLeader ~= nil then
			leaderName = Locale.ToUpper(Locale.Lookup( kLeader.Name ));

			local details = "LOC_LOADING_INFO_" .. leaderType;
			if(Locale.HasTextKey(details)) then
				leaderInfoText = details;
			end
		else
			UI.DataError("No leader in DB by leaderType '"..leaderType.."'");
		end

		if(challengeName) then
			Controls.LeaderName:SetText(challengeName);
		elseif(leaderName) then
			Controls.LeaderName:SetText(leaderName);
		else
			UI.DataError("No proper text for the LeaderName field");
		end
	
		if(loadingInfo) then
			if(loadingInfo.EraText) then
				eraInfoText = loadingInfo.EraText;
			end

			if(loadingInfo.LeaderText) then
				leaderInfoText = loadingInfo.LeaderText;
			end
		end

		if (eraInfoText) then
			Controls.EraInfo:LocalizeAndSetText(eraInfoText);
			Controls.EraInfo:SetHide(false);
		else
			Controls.EraInfo:SetHide(true);
		end

		if(challengeInfoText) then
			Controls.LeaderInfo:SetText(challengeInfoText);
			Controls.LeaderInfo:SetHide(false);
		elseif(leaderInfoText) then
			Controls.LeaderInfo:LocalizeAndSetText(leaderInfoText);
			Controls.LeaderInfo:SetHide(false);
		else
			Controls.LeaderInfo:SetHide(true);
		end

		local civType	:string = playerConfig:GetCivilizationTypeName();
		local iconName	:string = "ICON_"..civType;
		Controls.LogoContainer:SetColor(primaryColor);
		Controls.Logo:SetColor(secondaryColor);
		Controls.Logo:SetIcon(iconName);

		Controls.Logo:SetHide(false);
		Controls.BackgroundImage:SetHide(false);
		Controls.Banner:SetHide(false);
		Controls.Portrait:SetHide(false);

		-- Find center of remaining space to right of ribbon, portrait will center it's texture on that.
		local ribbonRunsPastCenter:number = 80;
		local screenWidth, screenHeight = UIManager:GetScreenSizeVal();
		local backgroundWidth, backgroundHeight = Controls.BackgroundImage:GetSizeVal();
		local minWidth = math.min(backgroundWidth, screenWidth);
		Controls.PortraitContainer:SetSizeX( (minWidth*0.5) - ribbonRunsPastCenter );
		local overseer = leaderType == "LEADER_A27_CITY01" and portraitName == "A27_Leader_Overseer_Loading.dds";
		local rome = IsRomeScenario(localPlayer, leaderType, civType);
		if (overseer or rome) and not isChallengeActive and not m_isResyncLoad
			and m_city01IntroState ~= "closed" and TryCommonwealth(rome) then
			StopOverseerIdle();
		elseif overseer then
			HideCommonwealth();
			-- A missing template or optional animation must never block Begin Game.
			if not pcall(StartOverseerIdle) then
				StopOverseerIdle();
				Controls.Portrait:SetHide(false);
			end
		else
			HideCommonwealth();
			StopOverseerIdle();
		end

		-- start the voiceover
		local leaderID = playerConfig:GetLeaderTypeID();
		local bPlayDOM = true;

		if(loadingInfo) then
			bPlayDOM = loadingInfo.PlayDawnOfManAudio;
		end

		if (m_isResyncLoad) then
			bPlayDOM = false;
		end

		-- City 01 has no stock civilization sound switch. Its LoadingInfo
		-- disables the standard era/leader sequence in both game modes.
		if leaderType == "LEADER_A27_CITY01" then
			if m_city01IntroState == "ready" and not m_isResyncLoad and not isChallengeActive then
				m_city01IntroState = "playing";
				UI.PlaySound("Play_A27_City01_DOM");
			end
		elseif bPlayDOM then
			local dawnOfManLeaderID = leaderID;
			local dawnOfManEraHash = startEra.Hash;

			if(loadingInfo and loadingInfo.DawnOfManLeaderId) then
				dawnOfManLeaderID = loadingInfo.DawnOfManLeaderId;	
			end

			if(loadingInfo and loadingInfo.DawnOfManEraId) then
				dawnOfManEraHash = DB.MakeHash(loadingInfo.DawnOfManEraId);
			end

			if (Challenges.IsChallengeActive()) then
				-- Don't play leader/civilization for challenge games as those have the text missing.
				-- Setting this to the "NO_LEADER" values will cause sound not to play
				-- and override any stale values for the switch.
				dawnOfManLeaderID = -1;
			end

			UI.SetSoundSwitchValue("Leader_Screen_Civilization", UI.GetCivilizationSoundSwitchValueByLeader(dawnOfManLeaderID));
			UI.SetSoundSwitchValue("Civilization", UI.GetCivilizationSoundSwitchValueByLeader(dawnOfManLeaderID));
			UI.SetSoundSwitchValue("Era_DawnOfMan", UI.GetEraSoundSwitchValue(dawnOfManEraHash));
			UI.PlaySound("Play_DawnOfMan_Speech");
		end

		-- Obtain "uniques" from Civilization and for the chosen leader
		local uniqueAbilities;
		local uniqueUnits;
		local uniqueBuildings;
		uniqueAbilities, uniqueUnits, uniqueBuildings = GetLeaderUniqueTraits( leaderType );
		local CivUniqueAbilities, CivUniqueUnits, CivUniqueBuildings = GetCivilizationUniqueTraits( civType );
	
		-- Merge tables
		for i,v in ipairs(CivUniqueAbilities)	do table.insert(uniqueAbilities, v) end
		for i,v in ipairs(CivUniqueUnits)		do table.insert(uniqueUnits, v)		end
		for i,v in ipairs(CivUniqueBuildings)	do table.insert(uniqueBuildings, v) end

		-- Content may be requested twice, or the context reused for a new leader.
		local city01 = leaderType == "LEADER_A27_CITY01";
		if city01 or m_hasCity01Rows then
			Controls.FeaturesStack:DestroyAllChildren();
			if city01 then
				Controls.Logo:SetColor(UI.DarkenLightenColor(secondaryColor, 0, 110));
			else
				Controls.MainStack:SetStackPadding(10); -- stock LoadScreen.xml
			end
			m_hasCity01Rows = city01;
		end

		-- Generate content
		for _, item in ipairs(uniqueAbilities) do
			--print( "ua:", item.TraitType, item.Name, item.Description, Locale.Lookup(item.Description));	--debug
			local instance:table = {};
			ContextPtr:BuildInstanceForControl("TextInfoInstance", instance, Controls.FeaturesStack );
			if (item.Name ~= nil and item.Name ~= "NONE") then
				local headerText:string = Locale.ToUpper(Locale.Lookup( item.Name )); 
				instance.Header:SetText( headerText );
			else
				instance.Header:SetShow(false);
			end

			if (item.Description ~= nil and item.Description ~= "NONE") then
				instance.Description:SetText( Locale.Lookup( item.Description ) );
			else
				instance.Description:SetShow(false);
			end
		end

		if leaderType == "LEADER_A27_CITY01" then
			BuildCity01Features();
			ApplyCity01LoadingLayout(leaderType);
			return;
		end

		local size:number = SIZE_BUILDING_ICON;

		local function IsInternalTraitItem(itemType)
			local row = (GameInfo.Buildings and GameInfo.Buildings[itemType])
				or (GameInfo.Units and GameInfo.Units[itemType])
				or (GameInfo.Districts and GameInfo.Districts[itemType])
				or (GameInfo.Improvements and GameInfo.Improvements[itemType]);
			local tRow = row and row.TraitType and GameInfo.Traits and GameInfo.Traits[row.TraitType];
			return tRow ~= nil and (tRow.InternalOnly == true or tRow.InternalOnly == 1);
		end

		for _, item in ipairs(uniqueUnits) do
			if not IsInternalTraitItem(item.Type) then
				--print( "uu:", item.TraitType, item.Name, item.Description, Locale.Lookup(item.Description));	--debug
				local instance:table = {};
				ContextPtr:BuildInstanceForControl("IconInfoInstance", instance, Controls.FeaturesStack );
				iconAtlas = "ICON_"..item.Type;
				instance.Icon:SetIcon(iconAtlas);
				instance.TextStack:SetOffsetX( size + 4 );
				instance.Header:SetText(Locale.ToUpper(Locale.Lookup(item.Name)));
				instance.Description:SetText(Locale.Lookup(item.Description));
			end
		end


		for _, item in ipairs(uniqueBuildings) do
			if not IsInternalTraitItem(item.Type) then
				--print( "ub:", item.TraitType, item.Name, item.Description, Locale.Lookup(item.Description));	--debug
				local instance:table = {};
				ContextPtr:BuildInstanceForControl("IconInfoInstance", instance, Controls.FeaturesStack );
				instance.Icon:SetSizeVal(38,38);
				iconAtlas = "ICON_"..item.Type;
				instance.Icon:SetIcon(iconAtlas);
				instance.TextStack:SetOffsetX( size + 4 );
				instance.Header:SetText(Locale.ToUpper(Locale.Lookup(item.Name)));
				instance.Description:SetText(Locale.Lookup(item.Description));
			end
		end
	end
end

-- ===========================================================================
-- ENGINE Event
-- ===========================================================================
function OnBeforeMultiplayerInviteProcessing()
	-- We're about to process a game invite.  Get off the popup stack before we accidently break the invite!
	CloseCity01Intro();
	UIManager:DequeuePopup( ContextPtr );
end

-- ===========================================================================
--	ENGINE Event
-- ===========================================================================
function OnLoadGameViewStateDone()
	
	m_isLoadComplete = true;	
	print("OnLoadGameViewStateDone");
	
	UIManager:SetUICursor( 0 );	
	
	if m_isResyncLoad or GameConfiguration.IsAnyMultiplayer() or GameConfiguration:IsWorldBuilderEditor() then
		-- If this is a resync load, skip the Begin Game button.
		OnActivateButtonClicked();
	else
		-- Activate the Begin Game button.
		local strGameButtonName;


		if (GameConfiguration.IsSavedGame()) then
			strGameButtonName = Locale.Lookup("LOC_CONTINUE_GAME");		
		else
			strGameButtonName = Locale.Lookup("LOC_BEGIN_GAME");
		end

		Controls.StartLabelButton:SetText(strGameButtonName);
		Controls.ActivateButton:SetHide(false);
		Controls.LoadingContainer:SetHide(true);
		if sceneVisible then TryCommonwealth(showingRome); end
		Controls.FadeAnim:SetToBeginning();
		Controls.FadeAnim:Play();
		UI.PlaySound("Game_Begin_Button_Appear");
        		
		Input.SetActiveContext( InputContext.Ready );

		-- If automation is running, continue on.
		if (Automation.IsAutoStartEnabled()) then
			OnActivateButtonClicked();
		end
	end    
	
	RegisterButtonCallbacks();

	-- Engine loading should be done at this point; enable input handling.	
	ContextPtr:SetInputHandler( OnInput );
	Events.InputActionTriggered.Add( OnInputActionTriggered );
end

-- ===========================================================================
function Initialize()

	Input.SetActiveContext( InputContext.Loading );

	-- EVENTS:
	ContextPtr:SetInitHandler( OnInit );
	-- Do not set input handler until content loading is done; otherwise engine will make LUA calls to engine during load (not recommended).
	ContextPtr:SetShowHandler( OnShow );
	ContextPtr:SetShutdown( CloseCity01Intro );
	ContextPtr:SetHideHandler( OnHide );	

	Events.LoadScreenContentReady.Add( OnLoadScreenContentReady );		-- Ready to show player info
	Events.LoadGameViewStateDone.Add( OnLoadGameViewStateDone );		-- Ready to start game
	Events.BeforeMultiplayerInviteProcessing.Add( OnBeforeMultiplayerInviteProcessing );

    UI.SetExitOnClose(true);
end
Initialize();
