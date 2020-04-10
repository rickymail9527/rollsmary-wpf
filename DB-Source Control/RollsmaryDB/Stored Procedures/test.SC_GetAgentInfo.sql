SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [test].[SC_GetAgentInfo]
(	
	/*
	Suncity Internal Host Apps, 
	1.1   Agent Profile
	戶口概況
	*/

	-- exec test.SC_GetAgentInfo '','JZ8296'
	-- exec test.SC_GetAgentInfo '1000031235',''

	@pAgentCodeIn	VARCHAR(14),		-- AgentCodeIn
	@pAgentCode		NVARCHAR(50)		-- 戶口 (必填)
)
AS
BEGIN
	SET NOCOUNT ON

	/*
	declare @sRtnLst as TABLE
	(
		wAgentCodeIn		VARCHAR(14),	-- AgentCodeIn
		wAgentCode			NVARCHAR(20),	-- AgentCode
		wAgentCName			NVARCHAR(30),	-- Agent中文名稱
		wAccountType		VARCHAR(10),	-- 級別, 1 - 7 see below
		wAccountTypeName	NVARCHAR(5),	-- 1:太陽客戶, 2:金太陽, 3:卓越, 4:非凡, 5:奇蹟, 6:傳奇, 7:至尊
		wIsShare			CHAR(1),		-- 股東 Y/N
		wIsHighDeposit		CHAR(1),		-- 大額 Y/N
		wIsMthInterest		CHAR(1),		-- 月息 Y/N
		wIsNewAcct			CHAR(1),		-- 新開戶 Y/N
		wIsDirectCreditAcc	CHAR(1),		-- 直接信貸 Y/N
		wIsExpTerminate		CHAR(1),		-- 停止消費 Y/N
		wIsIOUTerminate		CHAR(1),		-- 停M Y/N
		wIsCommTerminate	CHAR(1),		-- 停佣		
		wFollowGroup		NVARCHAR(50)	-- 跟進組別 Y/N
	);
	select * from @sRtnLst
	return	
	*/

	DECLARE @sSearchKey NVARCHAR(50) = replace(@pAgentCode,' ','')
	DECLARE @sAgentCodeIn NVARCHAR(14) = @pAgentCodeIn

    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	--------------------------------------------------------------------------------------------------------------------------------
	--Find AgentCodeIn if use key to search
	IF ISNULL(@pAgentCodeIn, '') = ''
		AND NOT ISNULL(@pAgentCode, '') = ''
	BEGIN
		SELECT @sAgentCodeIn = wAgentCodeIn 
		FROM mAgent a 
		WHERE(@sSearchKey = '' Or replace(a.wAgentCode,' ','') = @sSearchKey Or replace(a.wAgentCode_Old,' ','') = @sSearchKey 
			Or replace(a.wAgentCode_Src,' ','') = @sSearchKey Or replace(a.wCName,' ','') like '%'+@sSearchKey+'%') 
			AND wType = 'AGENT' AND wStatus = 'A'
	END
	--SELECT @sAgentCodeIn
	--------------------------------------------------------------------------------------------------------------------------------
		SELECT 
			wAgentCodeIn, 
			wStoreCashChipHKD = SUM(ISNULL(ab.wStoreCashChip, 0) * ISNULL(cp.wFxRate, 1)), 
			wMthInterestAmtHKD = SUM(ISNULL(ab.wMthInterestAmt, 0) * ISNULL(cp.wFxRate, 1)), 
			wCapitalAmtHKD = SUM((ISNULL(ab.wCapitalAmt, 0) + ISNULL(ab.wForeignCapitalAmt, 0)) * ISNULL(cp.wFxRate, 1))
		FROM
			mAgentBal ab
		LEFT JOIN
			mCurrencyPeriod cp ON ab.wCurrCode = cp.wCurrCode and wToCurrCode = 'HKD' AND cp.wType = 'DATE' AND wDate =  CAST(dbo.fnUTC8Now() AS DATE)
		WHERE
			wAgentCodeIn = @sAgentCodeIn
		GROUP BY
			wAgentCodeIn


	;With cteAgentBal AS (
		SELECT 
			wAgentCodeIn, 
			wStoreCashChipHKD = SUM(ISNULL(ab.wStoreCashChip, 0) * ISNULL(cp.wFxRate, 1)), 
			wMthInterestAmtHKD = SUM(ISNULL(ab.wMthInterestAmt, 0) * ISNULL(cp.wFxRate, 1)), 
			wCapitalAmtHKD = SUM((ISNULL(ab.wCapitalAmt, 0) + ISNULL(ab.wForeignCapitalAmt, 0)) * ISNULL(cp.wFxRate, 1))
		FROM
			mAgentBal ab
		LEFT JOIN
			mCurrencyPeriod cp ON ab.wCurrCode = cp.wCurrCode and wToCurrCode = 'HKD' AND cp.wType = 'DATE' AND wDate =  CAST(dbo.fnUTC8Now() AS DATE)
		WHERE
			wAgentCodeIn = @sAgentCodeIn
		GROUP BY
			wAgentCodeIn
	)
	SELECT 
		a.wAgentCodeIn
		,a.wAgentCode
		,wAgentCName = a.wCName
		,a.wAccountType
		,wAccountTypeName = luAccountType.wTitle
		-- 股東:股本>0
		,wIsShare = CASE WHEN ab.wCapitalAmtHKD > 0 THEN 'Y' ELSE 'N' END
		-- 大額: 集團結存 + 月息 >=  1000萬
		,wIsHighDeposit  = CASE WHEN ISNULL(ab.wCapitalAmtHKD, 0) + ISNULL(ab.wStoreCashChipHKD, 0) >= 10000000 THEN 'Y' ELSE 'N' END
		-- 月息: 月息>0
		,wIsMthInterest = CASE WHEN ISNULL(ab.wMthInterestAmtHKD, 0) > 0 THEN 'Y' ELSE 'N' END
		--新開戶: 開戶15日內
		,wIsNewAcct = CASE WHEN DATEDIFF(hh, a.wCreateDate, GETDATE()) <= 15 THEN 'Y' ELSE 'N' END
		,wIsDirectCreditAcc = CASE WHEN a.wIsDirectCreditAcc = 'Y' THEN 'Y' ELSE 'N' END
		,wIsExpTerminate = CASE WHEN a.wExpTerminate = 'Y' THEN 'Y' ELSE 'N' END 
		--停M:URemark = 'PAUSE'
		,wIsIOUTerminate= ae.wStopM
		,wIsCommTerminate = 'N' --?unknown
		,wFollowGroup = (
			CASE WHEN ass.wMainResponseStaff IS NULL
					AND ass.wBdGroup IS NULL
					AND ass.wMarketResponseStaff IS NULL
					AND ass.wOverseaResponseStaff IS NULL THEN '' ELSE ISNULL(ass.wMainResponseStaff, '') + ' | ' + ISNULL(ass.wBdGroup, '') + ' | ' + ISNULL(ass.wMarketResponseStaff, '') + ' | ' + ISNULL(ass.wOverseaResponseStaff, '') END
			)
	FROM (
		SELECT *
		FROM mAgent
		WHERE wAgentCodeIn = @sAgentCodeIn
		) AS a
	LEFT JOIN
		mAgentExt ae ON a.wAgentCodeIn = ae.wAgentCodeIn
	LEFT JOIN
		cteAgentBal ab ON a.wAgentCodeIn = ab.wAgentCodeIn
	LEFT JOIN mAgentAssistance ass
		ON ass.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN mLookUp luAccountType
		ON a.wAccountType = luAccountType.wCode
			AND luAccountType.wType = 'AGENT_ACCT_TYPE'
			AND luAccountType.wActive = 'Y'
END
GO
