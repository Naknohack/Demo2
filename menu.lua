
local composer = require( "composer" )
local scene = composer.newScene()

local _W = display.contentWidth
local _H = display.contentHeight

local gameGroup
local uiGroup

local player
local playButton
local text_title
local background
local platform


local platformYPosition = _H-140 
local playerXPosition = _W*0.5  
local playButtonTrans 

local options =
{
    frames =
    {
		{x=2 , y=519  , width=52 , height=45},
		{x=2 , y=566  , width=52 , height=45},
		{x=2 , y=613  , width=52 , height=45},
		{x=2 , y=660  , width=52 , height=45},
		{x=2 , y=707  , width=52 , height=45}
    }
}
local spriteSheet = graphics.newImageSheet( "images/sprite.png", options )
local sequenceData = {
		                { name="stop", sheet=spriteSheet, frames= {1,2,3,4,5 }, count=1, time=1000, loopCount=0 }
	                }


local function playTouched(event)
	local t = event.target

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
				composer.gotoScene( "scenes.game", "fade", 400 )
			end
		end
	end
	return true
end

function scene:create( event )
	local screenGroup = self.view

	gameGroup = display.newGroup()
	uiGroup = display.newGroup()

	screenGroup:insert(gameGroup)
	screenGroup:insert(uiGroup)

	text_title = display.newText({parent=uiGroup,text=gameName,width=_W,height=0,font=native.systemFontBold,fontSize=40,align="center"})
	text_title.x = _W*0.5 
	text_title.y = _H*0.20
	text_title:setFillColor(0)

	playButton = display.newImageRect(uiGroup, "images/btn_play.png", 108, 108)
	playButton.x = _W*0.5
	playButton.y = _H*0.5

	background =   display.newImage(gameGroup, "images/bg" .. math.random(1,backgroundNumber) ..".png")
	background.anchorX = 0
	background.anchorY = 0
 

	platform = display.newRect( gameGroup, playerXPosition, platformYPosition, 110, _H-platformYPosition )
	platform.anchorY = 0
	platform:setFillColor(0)

	player = display.newSprite(gameGroup, spriteSheet, sequenceData )
	player:scale(0.7,0.7)
	player.x = playerXPosition + 10
	player.y = platformYPosition
	player:setSequence( "stop" )
	player:play()

	player.anchorX = 1
	player.anchorY = 1

end

function scene:show( event )
    local sceneGroup = self.view
    local phase = event.phase

    if ( phase == "will" ) then

    elseif ( phase == "did" ) then
        composer.removeHidden() 
        playButton:addEventListener("touch", playTouched)
        local playStartY = playButton.y 
        local function transUp()
       	 	local function transDown()
       	 		playButtonTrans = transition.to(playButton, {time=2000,y=playStartY+10,transition=easing.inOutQuad, onComplete=transUp})	
        	end
        	playButtonTrans = transition.to(playButton, {time=2000,y=playStartY-10,transition=easing.inOutQuad, onComplete=transDown})
        end
        transUp()
    end
end

function scene:hide( event )
    local sceneGroup = self.view
    local phase = event.phase

    if ( phase == "will" ) then
        if playButtonTrans ~= nil then 
        	transition.cancel(playButtonTrans)
        	playButtonTrans = nil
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