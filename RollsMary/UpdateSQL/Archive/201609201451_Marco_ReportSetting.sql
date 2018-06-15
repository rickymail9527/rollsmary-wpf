/* 
	市場部報表 > 已信貸額玩家戶口及轉碼 (ACCESS RIGHT)
	市場部報表 > 批碼金額及戶口 (ACCESS RIGHT)
	轉碼報表 > 股東轉碼報表 (ACCESS RIGHT)

	--------------------------
	借貸批額 > 信貸額況列表 (BY AGENT)
	借貸批額 > 借貸批額報表 (BY AGENT)
	戶口資料表 > 戶口資料表 (BY AGENT)
	戶口資料表 > 太陽城戶口身份級別報表 (BY AGENT)
	VIP轉碼報表 > 業績報表 (BY AGENT)
	VIP轉碼報表 > VIP轉碼報表 (BY AGENT)

	--------------------------
	轉碼報表 > 轉碼總數表 (REMOVE 層 股東 & 股東組)
	轉碼報表 > 轉碼日報表 (REMOVE 層 股東 & 股東組)
	海外借貸報表 > 借貨現況表 (REMOVE 層 股東 & 股東組)
	營運借貸報表 > 借貨現況表 (REMOVE 層 股東 & 股東組)
	借貸現況表 > 借貨現況表 (REMOVE 層 股東 & 股東組)
*/

-- Hidden Option 股東, 股東組
	SELECT * from mLevelSet
		-- update s Set wHidden='Y' From mLevelSet s Where wAgentLevel In (2,3)


-- Set Report Control
	--exec util.GetRptParam N'現況表'
	Select * 
	-- Update p Set wIsNull='N'
		from mParam p
		Where wParamType='UC_AGENT' And wFunctionCd In ('RAGENTSUMMARYCREDITINFORPT','RPTCREDITTRANRPT','RAGENTINFORPT','RAGENTLEVELINFORPT','RBUSINESSRPT', 'RTOPVIPROLLTREERPT') 