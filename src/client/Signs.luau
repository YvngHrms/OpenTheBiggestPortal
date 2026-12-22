-- Shared 20-unit silhouettes. Reuse the strokes when a sign changes.
local Signs={}
local shapes={
	Power={{12,2,5,11},{5,11,15,9},{15,9,8,18}},
	Matter={{10,1,3,8},{3,8,10,19},{10,19,17,8},{17,8,10,1},{4,8,16,8},{10,8,10,17}},
	Output={{10,1,10,5,4},{10,15,10,19,4},{1,10,5,10,4},{15,10,19,10,4},{5,5,15,5,3},{5,15,15,15,3},{5,5,5,15,3},{15,5,15,15,3}},
	Upgrade={{10,18,10,3},{3,10,10,3},{17,10,10,3}},
	Build={{3,17,13,7,4},{7,4,11,2},{10,2,18,10,4},{18,10,15,13}},
	Portal={{4,6,10,2},{10,2,16,6},{16,6,16,14},{16,14,10,18},{10,18,4,14},{4,14,4,6},{10,7,10,13}},
	Lock={{4,13,16,13,9},{6,9,6,4},{6,4,14,4},{14,4,14,9}},
	Check={{2,10,8,16},{8,16,18,4}},
}
function Signs.icon(parent,x,y,size)
	local root=Instance.new("Frame")
	root.Name="Symbol"
	root.BackgroundTransparency=1
	root.Size=UDim2.fromOffset(size,size)
	root.Position=UDim2.fromOffset(x,y)
	root.Parent=parent
	local lines={}
	local last,tint
	return function(name,color)
		if last==name and tint==color then return end
		last,tint=name,color
		root.Visible=name~=nil
		if not name then return end
		local shape=shapes[name]
		for i,stroke in shape do
			local line=lines[i]
			if not line then
				line=Instance.new("Frame")
				line.AnchorPoint=Vector2.new(0.5,0.5)
				line.BorderSizePixel=0
				line.Parent=root
				lines[i]=line
			end
			local a,b,c,d,w=table.unpack(stroke)
			line.Position=UDim2.fromScale((a+c)/40,(b+d)/40)
			line.Size=UDim2.fromScale((math.sqrt((c-a)^2+(d-b)^2)+1)/20,(w or 2.4)/20)
			line.Rotation=math.deg(math.atan2(d-b,c-a))
			line.BackgroundColor3=color
		end
		for i,line in lines do line.Visible=i<=#shape end
	end
end

function Signs.beacon(parent,distance)
	local gui=Instance.new("BillboardGui")
	gui.Name="Signal"
	gui.Size=UDim2.fromOffset(42,42)
	gui.StudsOffsetWorldSpace=Vector3.new(0,3.8,0)
	gui.MaxDistance=distance
	gui.LightInfluence=0
	gui.AlwaysOnTop=false
	gui.Enabled=false
	local plate=Instance.new("Frame")
	plate.Size=UDim2.fromScale(1,1)
	plate.BackgroundColor3=Color3.fromRGB(19,38,57)
	plate.BorderSizePixel=0
	plate.Parent=gui
	local corner=Instance.new("UICorner")
	corner.CornerRadius=UDim.new(0,12)
	corner.Parent=plate
	gui.Parent=parent
	return gui,Signs.icon(plate,7,7,28)
end
return Signs
