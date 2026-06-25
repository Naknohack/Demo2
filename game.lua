
local composer = require( "composer" )
local loadsave = require("loadsave")
local Leaderboard = require("Leaderboard")
local adsLib      = require("adsLib")
local scene = composer.newScene()

local screenGroup
local bgGroup
local gameGroup
local uiGroup 

local _W = display.contentWidth
local _H = display.contentHeight
local mF = math.floor 
local mR = math.random 

local background
local background_rect = {}
local platforms = {}  
local planks = {}
local player 
local text_score
local text_rect 

  
local platformYPosition = _H-164  
local playerXPosition = 80  
local touchAllowed = true 
local startPhase = true  	
local playerTrans 			
local plankTrans			
local plankTimer 			
local currentScore = 0 		
local bestScore = 0 	

local makePlatform
local movePlatforms
local backgroundTouched
local updateScore 
local gameOver
local failCount = 0

local options =
{
    frames =
    {
		{x=2 , y=2  , width=52 , height=45},
		{x=2 , y=49  , width=52 , height=45},
		{x=2 , y=96  , width=52 , height=45},
		{x=2 , y=143  , width=52 , height=45},
		{x=2 , y=190  , width=52 , height=45},
		{x=2 , y=237  , width=52 , height=45},
		{x=2 , y=284  , width=52 , height=45},
		{x=2 , y=331  , width=52 , height=45},
		{x=2 , y=378  , width=52 , height=45},
		{x=2 , y=425  , width=52 , height=45},
		{x=1 , y=472  , width=52 , height=45},
		{x=2 , y=519  , width=52 , height=45},
		{x=2 , y=566  , width=52 , height=45},
		{x=2 , y=613  , width=52 , height=45},
		{x=2 , y=660  , width=52 , height=45},
		{x=2 , y=707  , width=52 , height=45}
    }
}
local spriteSheet = graphics.newImageSheet( "images/sprite.png", options )
local sequenceData = {
		                { name="stop", sheet=spriteSheet, frames= {12,13,14,15,16 }, count=1, time=1000, loopCount=0 },
		                { name="kick", sheet=spriteSheet, frames= { 4,3,2,1,2,3,4 }, count=1, time=300, loopCount=1 },
		                { name="walk", sheet=spriteSheet, frames= { 5,6,7,8,9,10,11 }, count=1, time=1000, loopCount=0 }
	                }



local function initParallax()
	for i=#background_rect, 1, -1 do 
		if background_rect[i] ~= nil then 
			display.remove(background_rect[i])
			background_rect[i] = nil 
		end
	end

	for i=1, 1 do
		background_rect[i]= display.newImage( bgGroup,"images/shape" .. math.random(1,backgroundNumber) ..".png",0,_H,true)
		background_rect[i].x=100
		background_rect[i].y=300
		background_rect[i].anchorX = 0
		background_rect[i].anchorY = 1
		if i > 1 then 
			background_rect[i].x = background_rect[i-1].x + background_rect[i-1].width + mR(10,100)
		end
	end
end

local function restartGame()
	buildUI()
	for i=gameGroup.numChildren, 1, -1 do 
		if gameGroup[i] ~= nil and gameGroup[i].id == nil or gameGroup[i].id ~= nil and gameGroup[i].id ~= "player" then 
			display.remove(gameGroup[i])
			gameGroup[i] = nil 
		end
	end
	initParallax()
	platforms = {}
	planks = {}

	startPhase = true
	touchAllowed = true 
	makePlatform()

	player.x = playerXPosition
	player.y = platformYPosition

	currentScore = 0 
	text_score.text = currentScore
	text_score.isVisible = true
	text_rect.isVisible = true
end

function gameOver()
	stopBackgroundMusic()
	local overGroup = display.newGroup()
	screenGroup:insert(overGroup)
	overGroup.y = _H
	playSound("gameover")

	text_score.isVisible = false
	text_rect.isVisible = false

	if (failBeforeInterstitial == failCount) then
		adsLib.showInterstitial()
		failCount = 0
	else
		failCount = failCount + 1
	end


	if currentScore > bestScore then 
		bestScore = currentScore
 		saveDataTable.bestScore = bestScore
        loadsave.saveTable(saveDataTable, "stickhero.json")
        if useLeaderboard == true then
			Leaderboard.addScoreToLeaderboard(bestScore)
		end
	end

	local function moveScreen() 
        gameGroup.x = math.random(1, 6)
        gameGroup.y = math.random(1, 6) 
    end

    local function resetScreen()
        gameGroup.x = 0
        gameGroup.y = 0
    end

    for i=1, 15 do timer.performWithDelay(10*(i-1), moveScreen) end
    timer.performWithDelay(150, resetScreen)

	local fadeRect = display.newRect(uiGroup,_W*0.5,_H*0.5,_W,_H)
	fadeRect:setFillColor(0,0,0,0.8)
	fadeRect.alpha = 0.01

	local overText = display.newText({parent=overGroup,text="GAME OVER!",font=native.systemFontBold,fontSize=38})
	overText.x = _W*0.5
	overText.y = mF(_H*0.18)
	overText:setFillColor(1)

	local overRect = display.newImageRect(overGroup,"images/rect_over.png", 220, 170)
	overRect.x = overText.x; overRect.y = overText.y + 124

	local scoreText1 = display.newText({parent=overGroup,text="SCORE",font=native.systemFontBold,fontSize=14})
	scoreText1.x = overRect.x
	scoreText1.y = overRect.y - overRect.height/2 + 28
	scoreText1:setFillColor(0)

	local scoreText2 = display.newText({parent=overGroup,text=currentScore,font=native.systemFontBold,fontSize=32})
	scoreText2.x = scoreText1.x
	scoreText2.y = scoreText1.y + 26
	scoreText2:setFillColor(0)

	local highText1 = display.newText({parent=overGroup,text="BEST",font=native.systemFontBold,fontSize=14})
	highText1.x = overRect.x
	highText1.y = scoreText1.y + 72
	highText1:setFillColor(0)

	local highText2 = display.newText({parent=overGroup,text=bestScore,font=native.systemFontBold,fontSize=32})
	highText2.x = highText1.x
	highText2.y = highText1.y + 26
	highText2:setFillColor(0)

	local retryBtn = display.newImageRect(overGroup,"images/rect_btn.png", 90, 40)
	retryBtn.x = overRect.x; retryBtn.y = overRect.y + overRect.height/2 + 38
	retryBtn:setFillColor(0.94,0.4,0.4); retryBtn.id = "retry"

	local retryText = display.newText({parent=overGroup,text="RETRY",font=native.systemFontBold,fontSize=18})
	retryText.x = retryBtn.x; retryText.y = retryBtn.y; retryText:setFillColor(1)

	local rateBtn = display.newImageRect(overGroup,"images/btn_rate.png", 40, 40)
	rateBtn.x = overRect.x; rateBtn.y = retryBtn.y + retryBtn.height/2 + 38; rateBtn.id = "rate"

	local homeBtn = display.newImageRect(overGroup,"images/btn_home.png", 40, 40)
	homeBtn.x = rateBtn.x - 64; homeBtn.y = rateBtn.y; homeBtn.id = "home"

	local gameCenterBtn = display.newImageRect(overGroup,"images/btn_gameCenter.png", 40, 40)
	gameCenterBtn.x = rateBtn.x + 64; gameCenterBtn.y = rateBtn.y; gameCenterBtn.id = "gameCenter"

	if (useLeaderboard == false) then
		gameCenterBtn.isVisible = false
	end

	local trans = transition.to(fadeRect, {time=250, delay=250, alpha=1})
	local trans2 = transition.to(overGroup, {time=250, delay=250, y=0, onComplete=function()
		local function buttonTouched(event)
			local t = event.target
			local id = t.id 

			if event.phase == "began" then 
				display.getCurrentStage():setFocus( t )
				t.isFocus = true
				t.alpha = 0.7

			elseif t.isFocus then 
				if event.phase == "ended"  then 
					display.getCurrentStage():setFocus( nil )
					t.isFocus = false
					t.alpha = 1

					local b = t.contentBounds
					if event.x >= b.xMin and event.x <= b.xMax and event.y >= b.yMin and event.y <= b.yMax then 
						playSound("select")

						if id == "home" then 
							composer.gotoScene( "scenes.menu", "fade", 400 )

						elseif id == "gameCenter" then 
							if useLeaderboard == true then
								print("show Leaderboard")
							 	Leaderboard.showLeaderboard()
							end
						elseif id == "rate" then 
							local options =
							{
							   iOSAppId = iOSAppId,
							   nookAppEAN = nookAppEAN,
							   supportedAndroidStores = { "google", "samsung", "amazon", "nook" },
							}
							native.showPopup( "appStore", options )

						else
							retryBtn:removeEventListener("touch", buttonTouched)
							rateBtn:removeEventListener("touch", buttonTouched)
							homeBtn:removeEventListener("touch", buttonTouched)
							gameCenterBtn:removeEventListener("touch", buttonTouched)
							restartGame()

							local trans = transition.to(fadeRect, {time=250, alpha=0.01})
							local trans2 = transition.to(overGroup, {time=250, y=_H, onComplete=function()
								display.remove(overGroup)
								overGroup = nil 
								display.remove(fadeRect)
								fadeRect = nil 
							end})
						end
					end
				end
			end
			return true
		end
		retryBtn:addEventListener("touch", buttonTouched)
		rateBtn:addEventListener("touch", buttonTouched)
		homeBtn:addEventListener("touch", buttonTouched)
		gameCenterBtn:addEventListener("touch", buttonTouched)
	end})
end

function updateScore()
	currentScore = currentScore + 1
	text_score.text = currentScore
	playSound("score")
end

function movePlatforms()
	local xDif = player.x - playerXPosition
	local moveSpeed = 500 
	

	for i=gameGroup.numChildren, 1, -1 do		
		local toX = gameGroup[i].x-xDif
		if gameGroup[i].gap ~= nil then 
			toX = playerXPosition + gameGroup[i].gap 
			gameGroup[i].gap = nil 
		end

		local trans = transition.to( gameGroup[i], {time=moveSpeed, x=toX, onComplete=function()
			if i == 1 then 
				touchAllowed = true 
				if gameGroup[i].x + gameGroup[i].width < 0 then 
					display.remove(gameGroup[i])
					gameGroup[i] = nil 
				end
			end
		end})
	end

	for i=bgGroup.numChildren, 1, -1 do 
		local trans = transition.to( bgGroup[i], {time=moveSpeed, x=bgGroup[i].x-(xDif/4), onComplete=function()
			if bgGroup[i].x + bgGroup[i].width < 0 then 
				bgGroup[i].x = _W*2
			end
		end})
	end
end

function makePlatform()

	local width = mR(platformWidth[1], platformWidth[2])
	local gap = mR(platformGap[1], platformGap[2])

	platforms[#platforms+1] = display.newRect( gameGroup, _W+platformWidth[2], platformYPosition, width, _H-platformYPosition )
	platforms[#platforms].anchorX = 0
	platforms[#platforms].anchorY = 0
	platforms[#platforms]:setFillColor(0)


	if startPhase == true then 
		platforms[#platforms].x = 0
		platforms[#platforms].width = playerXPosition + 2
		
		platforms[#platforms+1] = display.newRect( gameGroup, playerXPosition+gap, platformYPosition, width, _H-platformYPosition )
		platforms[#platforms].anchorX = 0
		platforms[#platforms].anchorY = 0
		platforms[#platforms]:setFillColor(0)

		startPhase = false
	else
		platforms[#platforms].gap = gap
		movePlatforms()
	end
end

function backgroundTouched(event)
	local t = event.target

	if touchAllowed == true then 
		if event.phase == "began" then 
			display.getCurrentStage():setFocus( t )
			t.isFocus = true

			planks[#planks+1] = display.newRect(gameGroup,playerXPosition,platformYPosition,3,4)
			planks[#planks].anchorX = 1
			planks[#planks].anchorY = 1
			planks[#planks]:setFillColor(0)

			plankTimer = timer.performWithDelay(1, function()
				if planks[#planks].height < _H then
					planks[#planks].height = planks[#planks].height + 4
				end
			end, 0)

		elseif t.isFocus then 
			if event.phase == "ended" then 
				display.getCurrentStage():setFocus( nil )
				t.isFocus = false

				timer.cancel(plankTimer)
				plankTimer = nil 
				touchAllowed = false 
				local function planksStart()
					player:setSequence( "kick" )
					player:play()
				end

				plankTrans = transition.to( planks[#planks], {time=500, rotation=90, transition=easing.inQuad,onStart = planksStart, onComplete=function()
					local success = false
					local transX = planks[#planks].x + planks[#planks].height
					playSound("plank")
					if transX >= platforms[#platforms].x and transX <= platforms[#platforms].x + platforms[#platforms].width then 
						success = true 
						transX = platforms[#platforms].x + platforms[#platforms].width - 2
					end

					local function transitionStart()
						player:setSequence( "walk" )
						player:play()
					end
					local function transitionComplete()
						if success == true then 
							updateScore()
							makePlatform()
							player:setSequence( "stop" )
							player:play()
						else
							playerTrans = transition.to( player, {time = 400, y=_H+player.height, transition=easing.inQuad, onComplete = gameOver })
							plankTrans = transition.to( planks[#planks], {time = 300, rotation=180, transition=easing.inQuad})
						end
					end
					playerTrans = transition.to( player, {time = 500, x = transX, onComplete = transitionComplete ,onStart = transitionStart })
				end})
			end
		end
	end
	return true
end

function buildUI()
	playBackgroundMusic()
	background = display.newImage(screenGroup, "images/bg" .. math.random(1,backgroundNumber) ..".png")

	bgGroup = display.newGroup()
	gameGroup = display.newGroup()
	uiGroup = display.newGroup()
	screenGroup:insert(bgGroup)
	screenGroup:insert(gameGroup)
	screenGroup:insert(uiGroup)

	initParallax()

	text_rect = display.newImageRect(uiGroup,"images/rect_score.png", 64, 40)
	text_rect.x = _W*0.5
	text_rect.y = 34
	text_rect:setFillColor(0)
	text_rect.alpha = 0.4

	text_score = display.newText({parent=uiGroup,text=currentScore,font=native.systemFontBold,fontSize=26})
	text_score.x = text_rect.x
	text_score.y = text_rect.y 
	text_score:setFillColor(1)

	makePlatform()


	player = display.newSprite(gameGroup, spriteSheet, sequenceData )
	player:scale(0.5,0.5)
	player.x = playerXPosition
	player.y = platformYPosition
	player:setSequence( "stop" )
	player:play()

	player.anchorX = 1
	player.anchorY = 1
	player.id = "player"  
end

function scene:create( event )
	screenGroup = self.view
	adsLib.init()
	buildUI()
end

function scene:show( event )
    local sceneGroup = self.view
    local phase = event.phase

    if ( phase == "will" ) then
       adsLib.showBannerAd("bottom")

    elseif ( phase == "did" ) then
        composer.removeHidden() 
        background:addEventListener("touch", backgroundTouched)
    end
end

function scene:hide( event )
    local sceneGroup = self.view
    local phase = event.phase

    if ( phase == "will" ) then
        if playerTrans ~= nil then 
        	transition.cancel(playerTrans)
        	playerTrans = nil 
        end

        if plankTrans ~= nil then 
        	transition.cancel(plankTrans)
        	plankTrans = nil 
        end

        if plankTimer ~= nil then 
        	timer.cancel(plankTimer)
        	plankTimer = nil 
        end

    elseif ( phase == "did" ) then

    end
end

function scene:destroy( event )
    local sceneGroup = self.view
end

scene:addEventListener( "create", scene )
scene:addEventListener( "show", scene )
scene:addEventListener( "hide", scene )
scene:addEventListener( "destroy", scene )


return scene
