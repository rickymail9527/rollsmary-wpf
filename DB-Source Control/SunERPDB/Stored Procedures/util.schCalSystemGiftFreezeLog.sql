SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[schCalSystemGiftFreezeLog]
		@pAgentCodeIn	VARCHAR(16) = '',
		@pIsUpdate		VARCHAR(1) = 'Y'
AS
-- Sample Call
-- EXEC [util].[schCalSystemGiftFreezeLog] '1000049318', 'N'
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @sNow DATETIME2 = dbo.fnUTC8Now(),
			@pErrCode INT = 0,
			@pErrMsg NVARCHAR(500),
			@sGiftFreezeLogJson NVARCHAR(MAX),
			@sBaseGiftFreezeLogJson NVARCHAR(MAX) = N'{
								"TestMode": "0",
								"NonceToken": "",
								"LastUpdDT": "",
								"UpdDataSource": "MARY_SETAGENTIDENTITY"
								}';

	WITH cteLastRow AS (
		SELECT
			AgentCodeIn, Category, CrtTimeStamp = MAX(CrtTimeStamp)
		FROM
			SUNERP.dbo.GiftFreezeLog gfl
		WHERE
			(@pAgentCodeIn = '' OR gfl.AgentCodeIn = @pAgentCodeIn)
		GROUP BY
			AgentCodeIn, Category
	)

	SELECT
		gfl.*
	INTO
		#tmpCurrentStatus
	FROM
		SUNERP.dbo.GiftFreezeLog gfl
	INNER JOIN
		cteLastRow l ON gfl.AgentCodeIn = l.AgentCodeIn AND gfl.Category = l.Category AND gfl.CrtTimeStamp = l.CrtTimeStamp
	WHERE
		(@pAgentCodeIn = '' OR gfl.AgentCodeIn = @pAgentCodeIn)

	SELECT gfl.AgentCodeIn, gfl.Category
		, HoldCnt = SUM(IIF(gfl.FreezeType = 'HOLD', 1, 0))
		, HoldCancelCnt = SUM(IIF(gfl.FreezeType = 'HOLD_CANCEL', 1, 0))
	INTO 
		#tmp_Agent_Category_Hold_Cnt
	FROM 
		GiftFreezeLog gfl
	GROUP BY gfl.AgentCodeIn, gfl.Category

	-- 檢查 IOU 超過 100 日
	--2019-11-11 OP#34871, FEATURE [新會籍] 欠M label問題更新,需要排除有"直接授信"的下線
	SELECT 
		ma.wAgentCodeIn
	INTO 
		#sNonBadDebtLst
	FROM 
		Rollsmary.dbo.mAgent ma
	INNER JOIN 
		Rollsmary.dbo.mAgentExt mae ON ma.wAgentCodeIn = mae.wAgentCodeIn
	WHERE 
		ma.wIsDirectCreditAcc = 'Y'
	AND
		mae.wCreditBlackList = 'N'
	AND 
		(ma.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')	

	-- SELECT '#sNonBadDebtLst', * from #sNonBadDebtLst;

	SELECT dcl.wAgentCodeIn,dcl.wLvlAgentCodeIn 
	INTO #tmpDownLineAgent
	FROM Rollsmary.dbo.fnGetDirectCreditAccAgentList(@pAgentCodeIn, IIF(@pAgentCodeIn = '','Y','N'))  dcl
	INNER JOIN #sNonBadDebtLst snbdl ON dcl.wLvlAgentCodeIn = snbdl.wAgentCodeIn

	-- SELECT '#tmpDownLineAgent', * FROM #tmpDownLineAgent;

	SELECT DISTINCT dla.wLvlAgentCodeIn AS wAgentCodeIn
	INTO #sAgentOverdueLst
	FROM Rollsmary.dbo.mAgentIOU iou
	INNER JOIN #tmpDownLineAgent dla
		ON iou.wAgentCodeIn = dla.wAgentCodeIn
	WHERE (iou.wOutstanding - iou.wFreezeAmt > 0) --扣除凍結數後仲有餘數的話
	AND iou.wOverdue = 'Y'
	AND ISNULL(iou.wMType,'') <> 'CH' --扣除個人借貸, 2019-10-28_11:03:43 OP#34768 欠M 及天數 都要把戶口全線"凍結數"及"個人借貸"扣除後, 原本已經扣除(凍結數)

	-- SELECT '#sAgentOverdueLst', * FROM #sAgentOverdueLst;

	SELECT 
		wAgentCodeIn = dla.wLvlAgentCodeIn,
		wDayPassed = MAX(DATEDIFF(DAY, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime), @sNow) - ISNULL(iou.wCreditDay, 0) + 1)
	INTO
		#sDayPassed
	FROM Rollsmary.dbo.mAgentIOU iou	
	INNER JOIN #tmpDownLineAgent dla
		ON iou.wAgentCodeIn = dla.wAgentCodeIn
	INNER JOIN #sAgentOverdueLst saol
		ON saol.wAgentCodeIn = dla.wLvlAgentCodeIn
	WHERE (iou.wOutstanding - iou.wFreezeAmt > 0)
		AND ISNULL(iou.wMType,'') <> 'CH' --扣除個人借貸, 2019-10-28_11:03:43 OP#34768 欠M 及天數 都要把戶口全線"凍結數"及"個人借貸"扣除後, 原本已經扣除(凍結數)
	GROUP BY 
		dla.wLvlAgentCodeIn
	HAVING
		MAX(DATEDIFF(DAY, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime), @sNow) - ISNULL(iou.wCreditDay, 0) + 1) >= 100

	-- SELECT * FROM #sDayPassed;

	SELECT
		ae.wAgentCodeIn, wSystemFreeze = IIF(ae.wStopM = 'Y' OR iou.wAgentCodeIn IS NOT NULL, 'Y', 'N'),
		ae.wStopM, iou.wAgentCodeIn AS wIOUAgentCodeIn
	INTO
		#tmpSystemFreeze
	FROM
		RollsMary.dbo.mAgentExt ae
	LEFT JOIN	
		#sDayPassed iou ON ae.wAgentCodeIn = iou.wAgentCodeIn
	WHERE
		(@pAgentCodeIn = '' OR ae.wAgentCodeIn = @pAgentCodeIn)

	-- SELECT * FROM #tmpSystemFreeze;

		-- GIFT
	SELECT *
	INTO #tmpGiftFreezeLogResult
	FROM (
		SELECT 
			RowID = 0, 
			AgentCodeIn = sf.wAgentCodeIn, 
			CrtTimeStamp = @sNow,
			Category = 'GIFT',
			FreezeType = CASE WHEN (sf.wSystemFreeze = 'N' AND cs.FreezeType IN ('HOLD')) THEN 'HOLD_CANCEL' ELSE 'HOLD' END,
			UpdBy = 1,
			RecordState = 'I'
		FROM 
			#tmpSystemFreeze sf
		LEFT JOIN
			#tmpCurrentStatus cs ON sf.wAgentCodeIn = cs.AgentCodeIn AND cs.Category = 'GIFT'
		WHERE
			-- 本身系統凍結左, 解凍
			(sf.wSystemFreeze = 'N' AND cs.FreezeType IN ('HOLD'))
		OR
			-- 本身特批
			(sf.wSystemFreeze = 'Y' AND ISNULL(cs.CurrentFreezeType, '') NOT IN ('HOLD'))
		UNION
		-- Service
		SELECT 
			RowID = 0, 
			AgentCodeIn = sf.wAgentCodeIn, 
			CrtTimeStamp = @sNow,
			Category = 'SERVICE',
			FreezeType = CASE WHEN (sf.wSystemFreeze = 'N' AND cs.FreezeType IN ('HOLD')) THEN 'HOLD_CANCEL' ELSE 'HOLD' END,
			UpdBy = 1,
			RecordState = 'I'
		FROM 
			#tmpSystemFreeze sf
		LEFT JOIN
			#tmpCurrentStatus cs ON sf.wAgentCodeIn = cs.AgentCodeIn AND cs.Category = 'SERVICE'
		WHERE
			-- 本身系統凍結左, 解凍
			(sf.wSystemFreeze = 'N' AND cs.FreezeType IN ('HOLD'))
		OR
			-- 本身特批
			(sf.wSystemFreeze = 'Y' AND ISNULL(cs.CurrentFreezeType, '') NOT IN ('HOLD'))
	) x

	SELECT 
		tmp.*
	FROM #tmpGiftFreezeLogResult tmp
	LEFT JOIN #tmp_Agent_Category_Hold_Cnt holdCnt
	ON tmp.AgentCodeIn = holdCnt.AgentCodeIn
	AND tmp.Category = holdCnt.Category
	WHERE 
	holdCnt.AgentCodeIn IS NULL
	OR (
			(tmp.FreezeType = 'HOLD' AND (holdCnt.HoldCnt = 0 OR holdCnt.HoldCnt - holdCnt.HoldCancelCnt <= 0))
		OR	(tmp.FreezeType = 'HOLD_CANCEL' AND holdCnt.HoldCnt - holdCnt.HoldCancelCnt > 0)
		)

	IF @pIsUpdate = 'Y' BEGIN
		SET @sGiftFreezeLogJson = (
		SELECT 
			tmp.*
		FROM #tmpGiftFreezeLogResult tmp
		LEFT JOIN #tmp_Agent_Category_Hold_Cnt holdCnt
		ON tmp.AgentCodeIn = holdCnt.AgentCodeIn
		AND tmp.Category = holdCnt.Category
		WHERE
		holdCnt.AgentCodeIn IS NULL
		OR (
				(tmp.FreezeType = 'HOLD' AND (holdCnt.HoldCnt = 0 OR holdCnt.HoldCnt - holdCnt.HoldCancelCnt <= 0))
			OR	(tmp.FreezeType = 'HOLD_CANCEL' AND holdCnt.HoldCnt - holdCnt.HoldCancelCnt > 0)
			)
		FOR JSON AUTO);

		-- SELECT @sGiftFreezeLogJson;

		EXEC SUNERP.[spa].[SetGiftFreezeLog] @sBaseGiftFreezeLogJson, @sGiftFreezeLogJson, 0, 'N',@pErrCode OUTPUT,@pErrMsg OUTPUT;
		IF @pErrCode <> 0 BEGIN
			RAISERROR(@pErrMsg,16,1);
		END
	END


	DROP TABLE IF EXISTS #tmpSystemFreeze;
	DROP TABLE IF EXISTS #tmpCurrentStatus;
	DROP TABLE IF EXISTS #sNonBadDebtLst;
	DROP TABLE IF EXISTS #tmpDownLineAgent;
	DROP TABLE IF EXISTS #sAgentOverdueLst;
	DROP TABLE IF EXISTS #sDayPassed;
	DROP TABLE IF EXISTS #tmp_Agent_Category_Hold_Cnt;
	DROP TABLE IF EXISTS #tmpGiftFreezeLogResult;
END
GO
