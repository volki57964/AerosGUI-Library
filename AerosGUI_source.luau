local Aeros = {}
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local C = {
	base = Color3.fromRGB(30, 30, 30),
	panel = Color3.fromRGB(45, 45, 45),
	selected = Color3.fromRGB(64, 64, 64),
	off = Color3.fromRGB(78, 78, 78),
	light = Color3.fromRGB(205, 205, 205),
	text = Color3.fromRGB(239, 239, 239),
	muted = Color3.fromRGB(150, 150, 150),
}

local function make(class, parent, props)
	local o = Instance.new(class)
	for k, v in pairs(props or {}) do
		o[k] = v
	end
	o.Parent = parent
	return o
end
local function corner(parent, r)
	make("UICorner", parent, { CornerRadius = UDim.new(0, r) })
end
local function tween(o, props)
	TweenService:Create(o, TweenInfo.new(0.16), props):Play()
end
local function label(parent, value, size, bold)
	return make(
		"TextLabel",
		parent,
		{
			BackgroundTransparency = 1,
			Text = value,
			TextColor3 = C.text,
			TextSize = size,
			Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham,
			TextXAlignment = Enum.TextXAlignment.Left,
		}
	)
end
local function list(parent, gap)
	make("UIListLayout", parent, { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, gap) })
end
local function pad(parent, x, y)
	make(
		"UIPadding",
		parent,
		{
			PaddingLeft = UDim.new(0, x),
			PaddingRight = UDim.new(0, x),
			PaddingTop = UDim.new(0, y),
			PaddingBottom = UDim.new(0, y),
		}
	)
end
local function scroll(parent, pos, size)
	local group =
		make("CanvasGroup", parent, { Position = pos, Size = size, BackgroundTransparency = 1, BorderSizePixel = 0 })
	local s = make(
		"ScrollingFrame",
		group,
		{
			Position = UDim2.new(),
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = C.panel,
			BorderSizePixel = 0,
			CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollBarThickness = 4,
			ScrollBarImageColor3 = C.off,
			ScrollingDirection = Enum.ScrollingDirection.Y,
		}
	)
	corner(s, 14)
	return s
end
function Aeros.new(parent, title)
	assert(parent, "Pass a PlayerGui or another GUI parent")
	local gui = make(
		"ScreenGui",
		parent,
		{ Name = "AerosGUI", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }
	)
	local shell = make(
		"Frame",
		gui,
		{
			Name = "Window",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(720, 480),
			BackgroundTransparency = 1,
		}
	)
	local function edge(level)
		local lo, hi = 0, 1
		for n = 1, 12 do
			local m = (lo + hi) / 2
			if 22 * m * m * (3 - 2 * m) < level then
				lo = m
			else
				hi = m
			end
		end
		return (75 - 75 * (lo + hi) / 2) / 210
	end
	for y = 0, 21 do
		local outer = math.max(0.0001, edge(y + 1))
		local inner = edge(y)
		local row = make(
			"Frame",
			shell,
			{
				Position = UDim2.new(0.5, -105, 0, y),
				Size = UDim2.fromOffset(210, 1),
				BackgroundColor3 = C.base,
				BorderSizePixel = 0,
			}
		)
		make(
			"UIGradient",
			row,
			{
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(outer, 1),
					NumberSequenceKeypoint.new(inner, 0),
					NumberSequenceKeypoint.new(1 - inner, 0),
					NumberSequenceKeypoint.new(1 - outer, 1),
					NumberSequenceKeypoint.new(1, 1),
				}),
			}
		)
	end
	local body = make(
		"Frame",
		shell,
		{
			Position = UDim2.fromOffset(0, 22),
			Size = UDim2.new(1, 0, 1, -22),
			BackgroundColor3 = C.base,
			BorderSizePixel = 0,
		}
	)
	corner(body, 20)
	local heading = label(shell, title or "AEROS", 16, true)
	heading.TextXAlignment = Enum.TextXAlignment.Center
	heading.Position = UDim2.new(0.5, -72, 0, 1)
	heading.Size = UDim2.fromOffset(144, 20)
	heading.Active = true
	local dragInput, dragStart, startPosition, startAbsolute
	heading.InputBegan:Connect(function(input)
		if
			input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			dragInput, dragStart, startPosition, startAbsolute =
				input, input.Position, shell.Position, shell.AbsolutePosition
		end
	end)
	local dragChanged = game:GetService("RunService").RenderStepped:Connect(function()
		if not dragInput then
			return
		end
		local point = dragInput.UserInputType == Enum.UserInputType.MouseButton1
				and (UserInputService:GetMouseLocation() - game:GetService("GuiService"):GetGuiInset())
			or dragInput.Position
		local dx, dy = point.X - dragStart.X, point.Y - dragStart.Y
		local camera = workspace.CurrentCamera
		if camera then
			local viewport = camera.ViewportSize
			local centerX = startAbsolute.X + shell.AbsoluteSize.X / 2
			dx = math.clamp(dx, 30 - centerX, math.max(30, viewport.X - 30) - centerX)
			dy = math.clamp(dy, -startAbsolute.Y, math.max(0, viewport.Y - 24) - startAbsolute.Y)
		end
		shell.Position = UDim2.new(
			startPosition.X.Scale,
			startPosition.X.Offset + dx,
			startPosition.Y.Scale,
			startPosition.Y.Offset + dy
		)
	end)
	local dragEnded = UserInputService.InputEnded:Connect(function(input)
		if input == dragInput then
			local final = input.UserInputType == Enum.UserInputType.MouseButton1
					and (UserInputService:GetMouseLocation() - game:GetService("GuiService"):GetGuiInset())
				or input.Position
			local dx, dy = final.X - dragStart.X, final.Y - dragStart.Y
			local camera = workspace.CurrentCamera
			if camera then
				local viewport = camera.ViewportSize
				local centerX = startAbsolute.X + shell.AbsoluteSize.X / 2
				dx = math.clamp(dx, 30 - centerX, math.max(30, viewport.X - 30) - centerX)
				dy = math.clamp(dy, -startAbsolute.Y, math.max(0, viewport.Y - 24) - startAbsolute.Y)
			end
			shell.Position = UDim2.new(
				startPosition.X.Scale,
				startPosition.X.Offset + dx,
				startPosition.Y.Scale,
				startPosition.Y.Offset + dy
			)
			dragInput = nil
		end
	end)
	gui.Destroying:Connect(function()
		dragInput = nil
		dragChanged:Disconnect()
		dragEnded:Disconnect()
	end)
	local bar = make(
		"ScrollingFrame",
		body,
		{
			Position = UDim2.fromOffset(22, 10),
			Size = UDim2.new(1, -44, 0, 42),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.X,
			ScrollingDirection = Enum.ScrollingDirection.X,
			ScrollBarThickness = 0,
		}
	)
	make(
		"UIListLayout",
		bar,
		{
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 14),
		}
	)
	local window = { tabs = {}, active = nil }
	local viewTweens = {}
	local function showView(view, show)
		if view.Visible == show then
			return
		end
		local group = view.Parent
		if viewTweens[view] then
			viewTweens[view]:Cancel()
			viewTweens[view] = nil
		end
		if not show then
			view.Visible = false
			group.GroupTransparency = 0
			return
		end
		view.Visible = true
		group.GroupTransparency = 1
		local transition = TweenService:Create(
			group,
			TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ GroupTransparency = 0 }
		)
		viewTweens[view] = transition
		transition:Play()
	end
	local function refresh()
		for _, t in ipairs(window.tabs) do
			local active = window.active == t
			showView(t.list, active)
			tween(t.button, { BackgroundTransparency = active and 0 or 1, TextColor3 = active and C.base or C.muted })
			for _, f in ipairs(t.features) do
				showView(f.settings, active and t.selected == f)
				tween(f.row, { BackgroundTransparency = t.selected == f and 0 or 1 })
			end
		end
	end
	function window:Destroy()
		gui:Destroy()
	end
	function window:Tab(name)
		local t = { features = {}, selected = nil }
		t.button = make(
			"TextButton",
			bar,
			{
				Size = UDim2.fromOffset(120, 36),
				LayoutOrder = #window.tabs + 1,
				Text = name,
				Font = Enum.Font.GothamBold,
				TextSize = 15,
				TextColor3 = C.muted,
				BackgroundColor3 = C.light,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				AutoButtonColor = false,
			}
		)
		corner(t.button, 16)
		t.list = scroll(body, UDim2.new(0.03, 0, 0, 62), UDim2.new(0.44, 0, 1, -82))
		list(t.list, 8)
		pad(t.list, 12, 12)
		table.insert(window.tabs, t)
		if not window.active then
			window.active = t
		end
		t.button.MouseButton1Click:Connect(function()
			window.active = t
			refresh()
		end)
		function t:Feature(name, default, callback)
			local f = { enabled = default == true, count = 1 }
			f.row = make(
				"TextButton",
				t.list,
				{
					LayoutOrder = #t.features + 1,
					Size = UDim2.new(1, 0, 0, 50),
					Text = "",
					BackgroundColor3 = C.selected,
					BackgroundTransparency = 1,
					BorderSizePixel = 0,
					AutoButtonColor = false,
				}
			)
			corner(f.row, 12)
			local nameLabel = label(f.row, name, 15, true)
			nameLabel.Position = UDim2.fromOffset(16, 0)
			nameLabel.Size = UDim2.new(1, -82, 1, 0)
			local track = make(
				"Frame",
				f.row,
				{
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -14, 0.5, 0),
					Size = UDim2.fromOffset(50, 28),
					BackgroundColor3 = C.off,
					BorderSizePixel = 0,
				}
			)
			corner(track, 14)
			local knob = make(
				"Frame",
				track,
				{
					Position = UDim2.fromOffset(4, 4),
					Size = UDim2.fromOffset(20, 20),
					BackgroundColor3 = C.light,
					BorderSizePixel = 0,
				}
			)
			corner(knob, 10)
			f.settings = scroll(body, UDim2.new(0.49, 0, 0, 62), UDim2.new(0.47, 0, 1, -82))
			list(f.settings, 14)
			pad(f.settings, 16, 16)
			local settingsTitle = label(f.settings, name, 15, true)
			settingsTitle.Size = UDim2.new(1, 0, 0, 26)
			settingsTitle.LayoutOrder = 1
			table.insert(t.features, f)
			if not t.selected then
				t.selected = f
			end
			local function renderToggle()
				tween(track, { BackgroundColor3 = f.enabled and C.light or C.off })
				tween(
					knob,
					{
						Position = UDim2.fromOffset(f.enabled and 26 or 4, 4),
						BackgroundColor3 = f.enabled and C.base or C.light,
					}
				)
			end
			function f:SetEnabled(value)
				value = value == true
				if self.enabled == value then
					return
				end
				self.enabled = value
				renderToggle()
				if callback then
					callback(value)
				end
			end
			f.row.MouseButton1Click:Connect(function()
				f:SetEnabled(not f.enabled)
			end)
			f.row.MouseButton2Click:Connect(function()
				t.selected = f
				refresh()
			end)
			renderToggle()
			refresh()
			function f:Slider(caption, minimum, maximum, initial, onChange, step)
				assert(maximum > minimum, "Slider maximum must exceed minimum")
				step = step or 1
				assert(step > 0, "Slider step must be positive")
				self.count = self.count + 1
				local box = make(
					"Frame",
					self.settings,
					{ Size = UDim2.new(1, 0, 0, 78), LayoutOrder = self.count, BackgroundTransparency = 1 }
				)
				local captionLabel = label(box, caption, 15, true)
				captionLabel.Size = UDim2.new(1, 0, 0, 24)
				local hit = make(
					"TextButton",
					box,
					{
						Position = UDim2.fromOffset(0, 40),
						Size = UDim2.new(1, 0, 0, 24),
						BackgroundTransparency = 1,
						Text = "",
						AutoButtonColor = false,
					}
				)
				local line = make(
					"Frame",
					hit,
					{
						Position = UDim2.new(0, 0, 0.5, -3),
						Size = UDim2.new(1, 0, 0, 6),
						BackgroundColor3 = C.off,
						BorderSizePixel = 0,
					}
				)
				corner(line, 3)
				local fill = make(
					"Frame",
					line,
					{ Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.light, BorderSizePixel = 0 }
				)
				corner(fill, 3)
				local dot = make(
					"Frame",
					hit,
					{
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0, 0.5),
						Size = UDim2.fromOffset(18, 18),
						BackgroundColor3 = C.light,
						BorderSizePixel = 0,
					}
				)
				corner(dot, 9)
				local bubble = make(
					"Frame",
					dot,
					{
						AnchorPoint = Vector2.new(0.5, 1),
						Position = UDim2.new(0.5, 0, 0, -6),
						Size = UDim2.fromOffset(30, 25),
						BackgroundColor3 = C.light,
						BorderSizePixel = 0,
						Visible = false,
						ClipsDescendants = true,
					}
				)
				corner(bubble, 10)
				local bubbleText = label(bubble, "", 14, true)
				bubbleText.Size = UDim2.fromScale(1, 1)
				bubbleText.TextColor3 = C.base
				bubbleText.TextXAlignment = Enum.TextXAlignment.Center
				local pendingText, animating = nil, false
				local function showNumber(nextText)
					bubble.Size = UDim2.fromOffset(math.max(30, #nextText * 9 + 14), 25)
					if not bubble.Visible and not animating then
						bubbleText.Text = nextText
						return
					end
					pendingText = nextText
					if animating then
						return
					end
					animating = true
					task.spawn(function()
						while pendingText and bubble.Parent do
							local target = pendingText
							pendingText = nil
							if bubbleText.Text ~= target then
								local incoming = label(bubble, target, 14, true)
								incoming.Size = UDim2.fromScale(1, 1)
								incoming.Position = UDim2.fromScale(0, -1)
								incoming.TextColor3 = C.base
								incoming.TextXAlignment = Enum.TextXAlignment.Center
								local info = TweenInfo.new(0.13, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
								TweenService
									:Create(
										bubbleText,
										info,
										{ Position = UDim2.fromScale(0, 1), TextTransparency = 1 }
									)
									:Play()
								local transition =
									TweenService:Create(incoming, info, { Position = UDim2.fromScale(0, 0) })
								transition:Play()
								transition.Completed:Wait()
								bubbleText:Destroy()
								bubbleText = incoming
							end
						end
						animating = false
					end)
				end
				local value, dragging, hovering = nil, false, false
				local function update(v, emit)
					v = math.clamp(minimum + math.floor((v - minimum) / step + 0.5) * step, minimum, maximum)
					local changed = v ~= value
					value = v
					local ratio = (value - minimum) / (maximum - minimum)
					if changed then
						if emit then
							local info = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
							TweenService:Create(fill, info, { Size = UDim2.fromScale(ratio, 1) }):Play()
							TweenService:Create(dot, info, { Position = UDim2.fromScale(ratio, 0.5) }):Play()
						else
							fill.Size = UDim2.fromScale(ratio, 1)
							dot.Position = UDim2.fromScale(ratio, 0.5)
						end
						showNumber(string.format("%g", value))
					end
					if changed and emit and onChange then
						onChange(value)
					end
				end
				local function fromPointer(x)
					update(
						minimum
							+ math.clamp((x - hit.AbsolutePosition.X) / math.max(hit.AbsoluteSize.X, 1), 0, 1)
								* (maximum - minimum),
						true
					)
				end
				hit.MouseEnter:Connect(function()
					hovering = true
					bubble.Visible = true
				end)
				hit.MouseLeave:Connect(function()
					hovering = false
					if not dragging then
						bubble.Visible = false
					end
				end)
				hit.InputBegan:Connect(function(input)
					if
						input.UserInputType == Enum.UserInputType.MouseButton1
						or input.UserInputType == Enum.UserInputType.Touch
					then
						dragging = true
						bubble.Visible = true
						fromPointer(input.Position.X)
					end
				end)
				local changed = UserInputService.InputChanged:Connect(function(input)
					if
						dragging
						and (
							input.UserInputType == Enum.UserInputType.MouseMovement
							or input.UserInputType == Enum.UserInputType.Touch
						)
					then
						fromPointer(input.Position.X)
					end
				end)
				local ended = UserInputService.InputEnded:Connect(function(input)
					if
						input.UserInputType == Enum.UserInputType.MouseButton1
						or input.UserInputType == Enum.UserInputType.Touch
					then
						if dragging then
							fromPointer(input.Position.X)
						end
						dragging = false
						bubble.Visible = hovering
					end
				end)
				gui.Destroying:Connect(function()
					changed:Disconnect()
					ended:Disconnect()
				end)
				update(initial or minimum, false)
				return {
					Get = function()
						return value
					end,
					Set = function(_, v)
						update(v, true)
					end,
				}
			end
			function f:Toggle(caption, default, onChange)
				self.count = self.count + 1
				local value = default == true
				local row = make(
					"TextButton",
					self.settings,
					{
						LayoutOrder = self.count,
						Size = UDim2.new(1, 0, 0, 36),
						Text = "",
						BackgroundTransparency = 1,
						AutoButtonColor = false,
					}
				)
				local captionLabel = label(row, caption, 15, false)
				captionLabel.Size = UDim2.new(1, -62, 1, 0)
				local track = make(
					"Frame",
					row,
					{
						AnchorPoint = Vector2.new(1, 0.5),
						Position = UDim2.new(1, 0, 0.5, 0),
						Size = UDim2.fromOffset(50, 28),
						BackgroundColor3 = value and C.light or C.off,
						BorderSizePixel = 0,
					}
				)
				corner(track, 14)
				local knob = make(
					"Frame",
					track,
					{
						Position = UDim2.fromOffset(value and 26 or 4, 4),
						Size = UDim2.fromOffset(20, 20),
						BackgroundColor3 = value and C.base or C.light,
						BorderSizePixel = 0,
					}
				)
				corner(knob, 10)
				local function render()
					tween(track, { BackgroundColor3 = value and C.light or C.off })
					tween(
						knob,
						{
							Position = UDim2.fromOffset(value and 26 or 4, 4),
							BackgroundColor3 = value and C.base or C.light,
						}
					)
				end
				row.MouseButton1Click:Connect(function()
					value = not value
					render()
					if onChange then
						onChange(value)
					end
				end)
				return {
					Get = function()
						return value
					end,
					Set = function(_, v)
						value = v == true
						render()
						if onChange then
							onChange(value)
						end
					end,
				}
			end
			function f:TextInput(caption, default, onChange)
				self.count = self.count + 1
				local row = make(
					"Frame",
					self.settings,
					{ LayoutOrder = self.count, Size = UDim2.new(1, 0, 0, 68), BackgroundTransparency = 1 }
				)
				local title = label(row, caption, 15, false)
				title.Size = UDim2.new(1, 0, 0, 24)
				local box = make(
					"TextBox",
					row,
					{
						Position = UDim2.fromOffset(0, 28),
						Size = UDim2.new(1, 0, 0, 34),
						BackgroundColor3 = C.off,
						BorderSizePixel = 0,
						ClearTextOnFocus = false,
						Text = tostring(default or ""),
						PlaceholderText = "Enter text",
						TextColor3 = C.text,
						PlaceholderColor3 = C.muted,
						Font = Enum.Font.Gotham,
						TextSize = 15,
						TextXAlignment = Enum.TextXAlignment.Left,
					}
				)
				corner(box, 8)
				pad(box, 10, 0)
				box.Focused:Connect(function()
					tween(box, { BackgroundColor3 = C.selected })
				end)
				box.FocusLost:Connect(function()
					tween(box, { BackgroundColor3 = C.off })
					if onChange then
						onChange(box.Text)
					end
				end)
				return {
					Get = function()
						return box.Text
					end,
					Set = function(_, value)
						box.Text = tostring(value or "")
						if onChange then
							onChange(box.Text)
						end
					end,
				}
			end
			function f:MultiSelect(caption, options, defaults, onChange)
				self.count = self.count + 1
				local state, rows = {}, {}
				for _, v in ipairs(defaults or {}) do
					state[v] = true
				end
				local box = make(
					"Frame",
					self.settings,
					{
						LayoutOrder = self.count,
						Size = UDim2.new(1, 0, 0, 34 + #options * 38),
						BackgroundTransparency = 1,
					}
				)
				local captionLabel = label(box, caption, 15, true)
				captionLabel.Size = UDim2.new(1, 0, 0, 24)
				local function get()
					local result = {}
					for _, v in ipairs(options) do
						if state[v] then
							table.insert(result, v)
						end
					end
					return result
				end
				local function render(row, enabled, animated)
					local color = enabled and C.light or C.off
					local alpha = enabled and 0 or 1
					row.first.Visible = true
					row.second.Visible = true
					if animated then
						tween(row.check, { BackgroundColor3 = color })
						tween(row.first, { BackgroundTransparency = alpha })
						tween(row.second, { BackgroundTransparency = alpha })
						row.scale.Scale = 0.82
						TweenService:Create(
							row.scale,
							TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
							{ Scale = 1 }
						):Play()
					else
						row.check.BackgroundColor3 = color
						row.first.BackgroundTransparency = alpha
						row.second.BackgroundTransparency = alpha
						row.scale.Scale = 1
					end
				end
				for i, option in ipairs(options) do
					local button = make(
						"TextButton",
						box,
						{
							Position = UDim2.fromOffset(0, 30 + (i - 1) * 38),
							Size = UDim2.new(1, 0, 0, 34),
							Text = "",
							BackgroundTransparency = 1,
							AutoButtonColor = false,
						}
					)
					local optionLabel = label(button, tostring(option), 15, false)
					optionLabel.Size = UDim2.new(1, -38, 1, 0)
					local check = make(
						"Frame",
						button,
						{
							AnchorPoint = Vector2.new(1, 0.5),
							Position = UDim2.new(1, -2, 0.5, 0),
							Size = UDim2.fromOffset(24, 24),
							BorderSizePixel = 0,
						}
					)
					corner(check, 4)
					make("UIStroke", check, { Color = C.muted, Thickness = 1 })
					local first = make(
						"Frame",
						check,
						{
							Position = UDim2.fromOffset(5, 12),
							Size = UDim2.fromOffset(7, 2),
							Rotation = 45,
							BackgroundColor3 = C.base,
							BorderSizePixel = 0,
						}
					)
					local second = make(
						"Frame",
						check,
						{
							Position = UDim2.fromOffset(9, 10),
							Size = UDim2.fromOffset(11, 2),
							Rotation = -45,
							BackgroundColor3 = C.base,
							BorderSizePixel = 0,
						}
					)
					local row =
						{ check = check, scale = make("UIScale", check, { Scale = 1 }), first = first, second = second }
					rows[option] = row
					render(row, state[option] == true)
					button.MouseButton1Click:Connect(function()
						state[option] = not state[option]
						render(row, state[option], true)
						if onChange then
							onChange(get())
						end
					end)
				end
				return {
					Get = get,
					Set = function(_, values)
						state = {}
						for _, v in ipairs(values) do
							state[v] = true
						end
						for _, v in ipairs(options) do
							render(rows[v], state[v] == true)
						end
						if onChange then
							onChange(get())
						end
					end,
				}
			end
			return f
		end
		refresh()
		return t
	end
	return window
end

return Aeros
