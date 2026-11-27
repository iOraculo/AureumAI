---------------------------------------------------------------------
-- AureumAI - Extensões e Otimizações para Homúnculo (H_Extra.lua)
-- Carregado automaticamente ao final de AI.lua pelo AzzyAI original.
-- Aplica correções e otimizações de performance sobre AzzyUtil.lua
-- sem quebrar a verificação de versão (AUVersion) do AzzyAI upstream.
-- Compatível com Lua 5.0 e Lua 5.1.
---------------------------------------------------------------------

local math_abs   = math.abs
local math_max   = math.max
local math_min   = math.min
local math_floor = math.floor
local math_sqrt  = math.sqrt
local pairs      = pairs
local ipairs     = ipairs

-- Garante que a tabela de reutilização de Cinzas Vulcânicas exista
if SkillInfo ~= nil and MH_VOLCANIC_ASH ~= nil and SkillInfo[MH_VOLCANIC_ASH] ~= nil and SkillInfo[MH_VOLCANIC_ASH][9] == nil then
	SkillInfo[MH_VOLCANIC_ASH][9] = SkillInfo[MH_VOLCANIC_ASH][8] or {12000,14000,16000,18000,20000}
end

-- ==================================================================
-- 1. IsNotKS otimizado com suporte direto a AllowKS == 2
-- ==================================================================
function IsNotKS(myid,target)
	if target == nil then
		return 0
	end
	-- Servidor private com KS liberado globalmente: retorno imediato O(1)
	if AllowKS == 2 then
		return 1
	end
	if (target == MyEnemy and BypassKSProtect == 1) then
		return 1
	end
	if (IsPlayer(target) == 1) then
		return 1
	end
	local targettarget = GetV(V_TARGET,target)
	if (IsFriend(targettarget) == 1 or targettarget == myid) then
		return 1
	end
	local tactks = GetTact(TACT_KS,target)
	local motion = GetV(V_MOTION,target)
	if ((tactks == KS_POLITE or DoNotAttackMoving == 1) and motion == MOTION_MOVE) then
		return 0
	elseif (tactks == KS_ALWAYS) then
		return 1
	elseif targettarget > 0 and IsMonster(targettarget) ~= 1 and Actors[targettarget] == 1 then
		return 0
	else
		local actors = GetActors() or {}
		for i,v in ipairs(actors) do
			if (IsMonster(v) ~= 1 and IsFriendOrSelf(v) == 0) then
				if (GetV(V_TARGET,v) == target and (v > 100000 or KSMercHomun ~= 1)) then
					return 0
				end
			end
		end
		return 1
	end
end

-- ==================================================================
-- 2. GetMobCount otimizado (sem logstring pesado, cache de posição e
--    correção do bug de variável 'myid' indefinida em ML_BRANDISH)
-- ==================================================================
function GetMobCount(skill,level,target,aggro)
	local mobcount = 0
	if skill == 0 or level == 0 or skill == nil or level == nil then
		return 0
	end
	local aoeEntry = SkillAOEInfo ~= nil and SkillAOEInfo[skill] or nil
	local skillaoe = (aoeEntry ~= nil and aoeEntry[1] ~= nil) and aoeEntry[1][level] or nil
	local x,y = GetV(V_POSITION,MyID)
	if skillaoe == nil then
		if skill == ML_BRANDISH then
			for k,v in pairs(Targets) do
				if v[1] ~= -1 then
					if (v[2] > 0 or aggro ~= 0) then
						local dMe = GetDistanceA(MyID,k)
						if (dMe <= 1 and GetDistanceA(target,k) <= 1) then
							mobcount = mobcount + GetTact(TACT_WEIGHT,k)
						elseif (dMe == 2 and GetDistance3(MyID,k) < 2.5 and GetDistance3(target,k) < 2.5) then
							mobcount = mobcount + GetTact(TACT_WEIGHT,k)
						end
					end
				end
			end
		elseif skill == MA_SHARPSHOOTING then
			local mx,my = GetV(V_POSITION,target)
			local dx = math_abs(x - mx)
			local dy = math_abs(y - my)
			if ((dx == 0) or (dx == 1 and dy > 1) or (dx == 2 and dy > 6) or (dx == 3 and dy > 9) or (dx == 4 and dy > 11)) then
				if my > y then
					mobcount = GetFASTargetCount(MyID,0,1,aggro)
				elseif my < y then
					mobcount = GetFASTargetCount(MyID,0,-1,aggro)
				end
			elseif ((dy == 0) or (dy == 1 and dx > 1) or (dy == 2 and dx > 6) or (dy == 3 and dx > 9) or (dy == 4 and dx > 11)) then
				if mx > x then
					mobcount = GetFASTargetCount(MyID,1,0,aggro)
				elseif mx < x then
					mobcount = GetFASTargetCount(MyID,-1,0,aggro)
				end
			elseif mx > x then
				if my > y then
					mobcount = GetFASTargetCount(MyID,1,1,aggro)
				else
					mobcount = GetFASTargetCount(MyID,-1,1,aggro)
				end
			elseif my > y then
				mobcount = GetFASTargetCount(MyID,1,-1,aggro)
			else
				mobcount = GetFASTargetCount(MyID,-1,-1,aggro)
			end
		end
	else
		if GetSkillInfo(skill,7) == 0 then
			target = MyID
		end
		local tx,ty = GetV(V_POSITION,target)
		if tx == -1 then
			return 0
		end
		local range = (skillaoe - 1) / 2
		local doLog = (LogEnable ~= nil and LogEnable["AAI_MOBCOUNT"] == 1)
		local logstring = ""
		for k,v in pairs(Targets) do
			if (v[2] > 0 or aggro ~= 0) then
				local kx,ky = GetV(V_POSITION,k)
				if kx ~= -1 and math_max(math_abs(tx - kx), math_abs(ty - ky)) <= range then
					local tbas = GetTact(TACT_BASIC,k)
					if tbas ~= 0 then
						local w = GetTact(TACT_WEIGHT,k)
						mobcount = mobcount + w
						if doLog then
							logstring = logstring.."|"..k.."+"..w
						end
					end
				end
			end
		end
		if doLog then
			logappend("AAI_MOBCOUNT","Contagem AoE "..FormatSkill(skill,level).." raio "..range.." detalhe: "..logstring.." total: "..mobcount)
		end
	end
	return mobcount
end

-- ==================================================================
-- 3. GetBestAoETarget otimizado (elimina chamada duplicada a GetMobCount
--    e valida alcance da habilidade no candidato)
-- ==================================================================
function GetBestAoETarget(myid,skill,level)
	local mcount = 0
	local result = -1
	local range = GetSkillInfo(skill,2,level)
	for k,v in pairs(Targets) do
		if GetDistanceA(myid,k) <= range then
			local c = GetMobCount(skill,level,k,1)
			if c > mcount then
				result = k
				mcount = c
			end
		end
	end
	return result
end

-- ==================================================================
-- 4. GetBestAoECoord otimizado com Soma de Prefixos 2D (Summed-Area Table)
--    Avalia cada célula candidata em O(1) em vez de O(aoesize^2),
--    reduzindo ~11.000 buscas de tabela para ~225 somas no Lava Slide!
-- ==================================================================
function GetBestAoECoord(myid,skill,level)
	local aoeEntry = SkillAOEInfo ~= nil and SkillAOEInfo[skill] or nil
	if aoeEntry == nil or aoeEntry[1] == nil or aoeEntry[1][level] == nil then
		return -1,-1
	end
	local range = GetSkillInfo(skill,2,level)
	local aoesize = math_floor((aoeEntry[1][level] - 1) / 2)
	local myx,myy = GetV(V_POSITION,myid)
	if myx == -1 then
		return -1,-1
	end

	-- Grade local cobrindo [myx - span, myx + span] x [myy - span, myy + span]
	local span = range + aoesize
	local size = span * 2 + 1
	local minX = myx - span
	local minY = myy - span
	local maxX = myx + span
	local maxY = myy + span

	-- Inicializa matriz de soma de prefixos (1-indexada com borda 0)
	local sat = {}
	for i = 0, size do
		local row = {}
		for j = 0, size do
			row[j] = 0
		end
		sat[i] = row
	end

	-- Popula pesos dos alvos válidos na grade
	local hasTargets = false
	for k,v in pairs(Targets) do
		local tbas = GetTact(TACT_BASIC,k)
		if tbas ~= 0 then
			local kx,ky = GetV(V_POSITION,k)
			if kx >= minX and kx <= maxX and ky >= minY and ky <= maxY then
				local ix = kx - minX + 1
				local iy = ky - minY + 1
				sat[ix][iy] = sat[ix][iy] + GetTact(TACT_WEIGHT,k)
				hasTargets = true
			end
		end
	end

	if not hasTargets then
		return -1,-1
	end

	-- Constrói soma de prefixos 2D em uma única passada
	for i = 1, size do
		local row = sat[i]
		local prevRow = sat[i - 1]
		local rowSum = 0
		for j = 1, size do
			rowSum = rowSum + row[j]
			row[j] = rowSum + prevRow[j]
		end
	end

	-- Avalia todas as células dentro do alcance da skill em O(1) cada
	local mcount = 0
	local resultx, resulty = -1, -1
	local rangeSq = (range + 0.9999) * (range + 0.9999)
	for dx = -range, range do
		local dxSq = dx * dx
		local cx = dx + span + 1
		local x1 = cx - aoesize
		local x2 = cx + aoesize
		local rowX2 = sat[x2]
		local rowX1 = sat[x1 - 1]
		for dy = -range, range do
			if (dxSq + dy * dy) <= rangeSq then
				local cy = dy + span + 1
				local y1 = cy - aoesize
				local y2 = cy + aoesize
				local thiscount = rowX2[y2] - rowX1[y2] - rowX2[y1 - 1] + rowX1[y1 - 1]
				if thiscount > mcount then
					mcount = thiscount
					resultx = myx + dx
					resulty = myy + dy
				end
			end
		end
	end
	return resultx, resulty
end

-- ==================================================================
-- 5. GetBestBrandishTarget corrigido (bug upstream retornava tabela 'v'
--    em vez do ID do monstro 'k')
-- ==================================================================
function GetBestBrandishTarget(myid)
	local maxmobs = 0
	local besttarget = -1
	for k,v in pairs(Targets) do
		if (GetDistanceA(myid,k) <= 1) then
			local mobs = 0
			for kk,vv in pairs(Targets) do
				if GetTact(TACT_BASIC,kk) ~= 0 then
					local dMe = GetDistanceA(myid,kk)
					if (dMe <= 1 and GetDistanceA(k,kk) <= 1) then
						mobs = mobs + 1
					elseif (dMe == 2 and GetDistance3(myid,kk) < 2.5 and GetDistance3(k,kk) < 2.5) then
						mobs = mobs + 1
					end
				end
			end
			if (mobs > maxmobs) then
				maxmobs = mobs
				besttarget = k
			end
		end
	end
	return besttarget
end
