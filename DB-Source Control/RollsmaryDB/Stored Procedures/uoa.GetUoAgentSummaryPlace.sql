SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [uoa].[GetUoAgentSummaryPlace]
(	
	/*
	Uo Apps 2015, 
	3.1   Get Agent In House Summary 
	戶口動態 (一日場面狀況）
	*/

	-- exec uoa.GetUoAgentSummaryPlace '9500020009', '2014-05-01', 0	-- 依日期
	-- exec uoa.GetUoAgentSummaryPlace '9500020009', null, 50			-- 依貴賓廳
	
	@pAgentCodeIn	VARCHAR(14),		
	@pDate			DATE,
	@pCompNo		INT = 0,
	@pPageNo		INT = 0,
	@pPageSize		INT = 100

)
AS
BEGIN
	SET NOCOUNT ON

	--FOR DBML
	--declare  @sRtnLst as TABLE
	--(
	--	wCompNo					INT,								-- 公司編號
	--	wCompCName				NVARCHAR(20),						-- 公司名稱
	--	wAgentCodeIn			VARCHAR(14),						-- AgentCodeIn
	--	wAgentCode				NVARCHAR(20),						-- 戶口號碼
	--	wAgentCName				NVARCHAR(30),						-- 戶口姓名
	--	wCustCName				NVARCHAR(30),						-- 客人姓名
	--	wCurrCode				VARCHAR(3),							-- 貨幣碼
	--	wCurrCName				NVARCHAR(20),						-- 貨幣名稱
	--	wInDateTime				DATETIME2(7),						-- 進場時間
	--	wOutDateTime			DATETIME2(7),						-- 離場時間
	--	wRoll					NUMERIC(18,4) default 0,			-- 轉碼
	--	wWinLoss				NUMERIC(18,4) default 0,			-- 上下數
	--	wIsBPlay				VARCHAR(1) default 'N',				-- Y: 是B數
	--	wIsTelebet				VARCHAR(1) default 'N',				-- Y: 是電投
	--	wIsOperate				VARCHAR(1) default 'N',				-- Y: 是營運
	--	wCapitalRemark			NVARCHAR(2000)						-- 本金備註 in JSON format
	--);
	--select * from @sRtnLst
	--return

	DECLARE @sStartDate DATE,
			@sEndDate DATE, 
			@sDefaultMainCompNo INT

	SELECT @sStartDate = wStartDate, @sEndDate = wEndDate from mSettlePeriod 
		Where wCompNo = (CASE WHEN @pCompNo = 0 THEN 10 ELSE @pCompNo END) And convert(date, GETDATE()) between wStartDate And wEndDate 

	----------------------------------------------
	SELECT 
		rt.wCompNo AS wCompNo,
		c.wCName AS wCompCName,
		rt.wAgentCodeIn AS wAgentCodeIn,
		m.wAgentCode AS wAgentCode,
		m.wCName AS wAgentCName,
		cwt.wCustName AS wCustCName,
		rt.wCurrCode AS wCurrCode,
		curr.wCName AS wCurrCName,
		rt.wInDateTime AS wInDateTime,
		rt.wOutDateTime AS wOutDateTime,
		rt.wRolling AS wRoll,
		cwt.wWinLoss AS wWinLoss,
		(CASE WHEN ISNULL(rt.wRefNoBPlay, '') = '' THEN 'N' ELSE 'Y' END) AS wIsBPlay,
		(CASE WHEN ISNULL(rt.wTelbSessionID, '') = '' THEN 'N' ELSE 'Y' END) AS wIsTelebet,
		(CASE WHEN ISNULL(rt.wRefNoOperate, '') = '' THEN 'N' ELSE 'Y' END) AS wIsOperate,
		'' AS wCapitalRemark
	FROM
		eRollTran rt WITH (NOLOCK)
		INNER JOIN eCustWinLossTran cwt ON rt.wTranNo = cwt.wRollTranNo
		INNER JOIN mCompany c ON rt.wCompNo = c.wCompNo
		INNER JOIN mAgent m ON rt.wAgentCodeIn = m.wAgentCodeIn
		INNER JOIN mCurrency curr ON rt.wCurrCode = curr.wCurrCode
	WHERE
		(@pAgentCodeIn = '' OR @pAgentCodeIn = rt.wAgentCodeIn)
	AND
		(@pCompNo = 0 OR @pCompNo = rt.wCompNo)
	AND
		(
			(@pDate is null AND rt.wDate BETWEEN @sStartDate AND @sEndDate) 
			OR 
			@pDate = rt.wDate
		)
	  
END
GO
