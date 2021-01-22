SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetAgentTypeLabel] 
	/*
		Agent Type Label 

		exec [spq].[GetAgentTypeLabel] '1000010180', 'ALL'
		exec [spq].[GetAgentTypeLabel] '1000010180', 'CRM'
	*/
	@pAgentCodeIn VARCHAR(14),
	@pType VARCHAR(20) = 'ALL'
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @sDisConnect VARCHAR(1) = 'N';

	--DECLARE @ResultData TABLE
	-- (
	--  wAgentCodeIn VARCHAR(14)
	--  ,wLabel NVARCHAR(20)
	--  ,wSeq INT
	--  ,wColorA VARCHAR(20)
	--  ,wColorB VARCHAR(20)
	--  ,wTitle NVARCHAR(100) 
	--	,wTextColor VARCHAR(20)
	-- )

	--SELECT * FROM @ResultData
	--RETURN;

	CREATE TABLE #GetLabel_ResultData
	(
		wAgentCodeIn VARCHAR(14)
		,wLabel NVARCHAR(20)
		,wSeq INT
		,wColorA VARCHAR(20)
		,wColorB VARCHAR(20)
		,wTitle NVARCHAR(100)
		,wTextColor VARCHAR(20)
	)

	-- CreditControl ------------------------------------------------------------------------------------------
	;WITH cteAllCreditControlContact AS (
		SELECT RowID, wAgentCodeIn, wSeq, wRefNo, wStatus FROM dbo.eCreditControlContact AS eccc WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wSeq, wRefNo, wStatus FROM arch.vwCreditControlContact AS vccc WITH (nolock)
	), cteAllCreditControlContactDtl AS (
		SELECT wContactRID, wSeqNo, wLabel, wRefNo FROM dbo.eCreditControlContactDtl AS ecccd WITH (nolock)
		UNION ALL
		SELECT wContactRID, wSeqNo, wLabel, wRefNo FROM arch.vwCreditControlContactDtl AS vcccd WITH (nolock)
	), cteLastSeq AS(
		SELECT 
			wAgentCodeIn, 
			wSeq = MAX(wSeq)
		FROM cteAllCreditControlContact
		WHERE wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = ''
		GROUP BY wAgentCodeIn
	), cteLastContact AS (
		SELECT 
			ccc.wAgentCodeIn, 
			ccc.RowID		
		FROM cteAllCreditControlContact ccc
		INNER JOIN cteLastSeq cls 
			ON ccc.wSeq = cls.wSeq
	), cteAllCreditControlCase AS (
		SELECT RowID, wRefNo, wStatus, wAgentCodeIn FROM dbo.eCreditControlCase AS eccc WITH (nolock)
		-- UNION ALL
		-- SELECT RowID, wRefNo, wStatus, wAgentCodeIn  FROM arch.vwCreditControlCase AS vccc WITH (nolock)
	)
	SELECT 
		cCase.wAgentCodeIn, wLabel
	INTO #sLabel
	FROM cteAllCreditControlContact ccc
	INNER JOIN cteAllCreditControlCase cCase
		ON ccc.wRefNo = cCase.wRefNo
	INNER JOIN cteAllCreditControlContactDtl cccd
		ON ccc.RowID = cccd.wContactRID
	INNER JOIN cteLastContact lc 
		ON ccc.RowID = lc.RowID 
		AND ccc.wAgentCodeIn = lc.wAgentCodeIn
	WHERE cCase.wStatus = 'A'
		AND ccc.wStatus = 'A'
		AND cccd.wLabel = 'DISCONNECT'
	
	IF (SELECT COUNT(sl.wAgentCodeIn) FROM #sLabel sl) > 0 BEGIN
		SET @sDisConnect = 'Y'
	END
	

	;WITH cteAgentBal
	AS (
		SELECT ab.wAgentCodeIn,
			wStoreCashChip = SUM(wStoreCashChip * ISNULL(cp.wFxRate, 1)),
			wHoldChipAmt = SUM(wHoldChipAmt * ISNULL(cp.wFxRate, 1)),
			wMthInterestAmt = SUM(wMthInterestAmt * ISNULL(cp.wFxRate, 1)),
			wCapitalAmt = SUM((ab.wCapitalAmt + ab.wForeignCapitalAmt) * ISNULL(cp.wFxRate, 1))
		FROM mAgentBal ab WITH (NOLOCK)
		LEFT JOIN 
			dbo.fnGetCurrList('', 'HKD', '', '', '') AS cp ON ab.wCurrCode = cp.wCurr
		INNER JOIN
			(SELECT wAgentCodeIn, wUpLvlAgentCodeIn FROM mAgent WHERE wAgentCodeIn = @pAgentCodeIn) AS aFil ON ab.wAgentCodeIn = aFil.wAgentCodeIn OR ab.wAgentCodeIn = aFil.wUpLvlAgentCodeIn
		GROUP BY ab.wAgentCodeIn
	)
	SELECT 
		ma.wAgentCodeIn, 
		CASE WHEN ISNULL(mi.wValue,'N') = 'Y' THEN 'STAR' ELSE 'EMPTY' END AS wMarketLevelType, -- 星級
		ISNULL(ca.wMthInterestAmt, 0) AS wMthInterestAmt, -- 股息 / 月息
		ISNULL(ca.wCapitalAmt, 0) AS wCapitalAmt, -- 股東
		CASE WHEN DATEDIFF(DAY,ma.wCreateDate,dbo.fnUTC8Now()) < 15 THEN 'Y' ELSE 'N' END AS wShowNew, -- 新開戶
		ISNULL(ca.wStoreCashChip, 0) + ISNULL(ca.wMthInterestAmt, 0) wShowHighDeposit, -- 大額
		mae.wIsPatron, -- 人頭戶
		ISNULL(ma.wAgentType, '') AS wAgentType, -- 代理 / 玩家
		ma.wStatus, -- 活躍 / 不活躍 / 停用戶口
		@sDisConnect AS wDisConLabel,
		mae.wIsFamous AS wIsFamous -- 名人
	INTO #tmpAgentData
	FROM dbo.mAgent ma
	INNER JOIN dbo.mAgentExt mae
		ON mae.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN mAgentIdentity mi 
		ON mi.wAgentCodeIn = ma.wAgentCodeIn AND mi.wType = 'STAR'
	LEFT JOIN cteAgentBal ca
		ON ca.wAgentCodeIn = ma.wAgentCodeIn
	WHERE ma.wAgentCodeIn = @pAgentCodeIn

	DECLARE @Labellst TABLE(
		wLabel VARCHAR(20),
		wTitle NVARCHAR(100),
		wSeq INT,
		wColorA VARCHAR(20),
		wColorB VARCHAR(20),
		wTextColor VARCHAR(20)
	)

	INSERT INTO @Labellst SELECT 'SHAREINT', (CASE WHEN @pType = 'CRM' THEN N'月息' ELSE N'股息' END), '101', '#002DD1', '#002AC4', '#FFFFFF' WHERE @pType IN ('ALL', 'CRM') -- 股息
	INSERT INTO @Labellst SELECT 'SHARE', N'股東', '102', '#009615', '#008C14', '#FFFFFF' WHERE @pType IN ('ALL', 'CRM') -- 股東
	INSERT INTO @Labellst SELECT 'NEW', N'新開戶', '103', '#FF6CD7', '#EE65C9', '#FFFFFF' WHERE @pType IN ('ALL', 'CRM') -- 新開戶
	INSERT INTO @Labellst SELECT 'HIGHDEPOSIT', N'大額', '104', '#F09F00', '#E19400', '#FFFFFF' WHERE @pType IN ('ALL', 'CRM') -- 大額
	INSERT INTO @Labellst SELECT 'MARKETLEVEL', N'星級', '105', '#6839f4', '#6839f4', '#FFFFFF' WHERE @pType IN ('ALL', 'CRM') -- 星級
	INSERT INTO @Labellst SELECT 'AGENTTYPE', 'AGENTTYPE', '106', '#009615', '#EE65C9', '#FFFFFF' WHERE @pType IN ('ALL', 'CRM') -- 代理 / 玩家
	INSERT INTO @Labellst SELECT 'PATRON', N'人頭戶', '107', '#A901DB', '#EE65C9', '#FFFFFF' WHERE @pType IN ('ALL', 'CRM') -- 人頭戶
	INSERT INTO @Labellst SELECT 'STATUS_A', N'活躍', '108', '#009615', '#008C14', '#FFFFFF' WHERE @pType IN ('ALL', 'CRM') -- 活躍
	INSERT INTO @Labellst SELECT 'STATUS_I', N'不活躍', '109', '#009615', '#008C14', '#FFFFFF' WHERE @pType IN ('ALL', 'CRM') -- 不活躍
	INSERT INTO @Labellst SELECT 'STATUS_T', N'停用戶口', '110', '#009615', '#008C14', '#FFFFFF' WHERE @pType IN ('ALL', 'CRM') -- 停用戶口
	INSERT INTO @Labellst SELECT 'DISCONNECT', N'失聯戶口', '111', '#6A5ACD', '#6A5ACD', '#FFFFFF' WHERE @pType IN ('ALL', 'CRM') -- 失聯戶口
	INSERT INTO @Labellst SELECT 'FAMOUS', N'名人', '112', '#009615', '#008C14', '#FFFFFF' WHERE @pType IN ('ALL', 'CRM') -- 名人

	INSERT INTO #GetLabel_ResultData ( wAgentCodeIn, wLabel, wSeq, wColorA, wColorB, wTitle, wTextColor )		
	SELECT 
		tad.wAgentCodeIn,
		CASE WHEN ll.wLabel = 'AGENTTYPE' THEN tad.wAgentType ELSE ll.wLabel END,
		ll.wSeq, 
		ll.wColorA, 
		ll.wColorB, 
		ll.wTitle,
		ll.wTextColor
	FROM #tmpAgentData tad
	JOIN @Labellst ll
	ON 1 = 1
	AND 
	(
		(ll.wLabel = 'SHAREINT' AND tad.wMthInterestAmt > 0)
		OR (ll.wLabel = 'SHARE' AND tad.wCapitalAmt > 0)
		OR (ll.wLabel = 'NEW' AND tad.wShowNew = 'Y')
		OR (ll.wLabel = 'HIGHDEPOSIT' AND tad.wShowHighDeposit >= 10000000)
		OR (ll.wLabel = 'MARKETLEVEL' AND tad.wMarketLevelType != 'EMPTY')
		OR (ll.wLabel = 'AGENTTYPE' AND tad.wAgentType != '')
		OR (ll.wLabel = 'PATRON' AND tad.wIsPatron = 'Y')
		OR (ll.wLabel = 'STATUS_A' AND tad.wStatus = 'A')
		OR (ll.wLabel = 'STATUS_I' AND tad.wStatus = 'I')
		OR (ll.wLabel = 'STATUS_T' AND tad.wStatus = 'T')
		OR (ll.wLabel = 'DISCONNECT' AND tad.wDisConLabel = 'Y')
		OR (ll.wLabel = 'FAMOUS' AND tad.wIsFamous = 'Y')
	)

	--Convert Lang
	UPDATE rd SET wTitle = lu.wTitle
	FROM #GetLabel_ResultData rd
	INNER JOIN dbo.mLookUp lu
	ON rd.wLabel = lu.wCode
	AND lu.wType IN ('MarketLevelType','AGENTTYPE')

	SELECT * FROM #GetLabel_ResultData

	IF object_id('tempdb..#sLabel') IS NOT NULL
	DROP TABLE #sLabel
	IF object_id('tempdb..#GetLabel_ResultData') IS NOT NULL
	DROP TABLE #GetLabel_ResultData
	IF object_id('tempdb..#tmpAgentData') IS NOT NULL
	DROP TABLE #tmpAgentData
END



GO
