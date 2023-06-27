SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [apiGet].[SUNMD_GetCurActiveRollTran] (
	@pAgentCodeIn VARCHAR(14)
/*
	Sun MD Api
	Exec [apiGet].[SUNMD_GetCurActiveRollTran] 
*/
)
AS
BEGIN
	SET NOCOUNT ON

	----DBML
	/*
	DECLARE @rtn TABLE (
		[wAgentCodeIn] VARCHAR(14),
		[wTranNo] VARCHAR(14),
		[wInDateTime] DATETIME2(7),
		[wOutDateTime] DATETIME2(7),
		[wCompNo] INT,
		[wCompCName] NVARCHAR(30),
		[wRollingKey] DECIMAL(22, 4),
		[wTotalRolling] DECIMAL(38, 4),
		[wWinLoss] DECIMAL(38, 10)
		)

	SELECT *
	FROM @rtn r

	RETURN
	--*/


	DECLARE @sCurDateTimeLess2Hr DATETIME = dateadd(HOUR, -2, dbo.fnUTC8Now())

	SELECT rt.wAgentCodeIn,
		rt.wTranNo,
		rt.wInDateTime,
		rt.wOutDateTime,
		rt.wCompNo,
		rt.wRollingKey,
		rt.wStatus
	INTO #sRollTran
	FROM RollsMary.dbo.eRollTran rt
	WHERE (
			rt.wAgentCodeIn = @pAgentCodeIn
			OR @pAgentCodeIn = ''
			)
		AND (
			rt.wStatus = 'O'
			OR rt.wOutDateTime >= @sCurDateTimeLess2Hr
			)

	;WITH cteRollingSum
	AS (
		SELECT rd.wTranNo,
			SUM(rd.wRollingHKD) AS wTotalRolling
		FROM #sRollTran rt
		INNER JOIN RollsMary.dbo.eRollTranDtl rd
		ON rt.wTranNo = rd.wTranNo
		WHERE (
				rd.wAgentCodeIn = @pAgentCodeIn
				OR @pAgentCodeIn = ''
				)
		GROUP BY rd.wTranNo
		),
	 ctePitTranCapitalAmt 
	 AS (
		SELECT ptc.PitTranRID,SUM(ptc.amt) AS CapitalAmt   
		FROM  dbo.PitTranCapital  ptc 
		WHERE ptc.RecType='Capital'
		AND ptc.RecStatus = 'A'
		GROUP BY ptc.PitTranRID
	    ),
	ctePitTranLevelAmt 
	AS (
		SELECT ptc.PitTranRID,SUM(ptc.amt) AS LeaveAmt   
		FROM  dbo.PitTranCapital  ptc 
		WHERE ptc.RecType='Leave'
		AND ptc.RecStatus = 'A'
		GROUP BY ptc.PitTranRID
	    ),
	cteWinLossSum
	AS (
		SELECT pt.RollTranNo AS wRollTranNo,
			SUM((ISNULL(ptl.LeaveAmt,0)-ISNULL(ptc.CapitalAmt,0)) * pt.FxRate) AS wWinLoss
		FROM #sRollTran rt
		INNER JOIN dbo.PitTran pt	ON rt.wTranNo = pt.RollTranNo
		--LEFT JOIN  dbo.PitTranRoll ptr ON ptr.PitTranRID = pt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
		LEFT JOIN ctePitTranCapitalAmt ptc ON ptc.PitTranRID = pt.RowID
		LEFT JOIN ctePitTranLevelAmt ptl ON ptl.PitTranRID = pt.RowID
		WHERE pt.RecStatus <>'D'
		GROUP BY  pt.RollTranNo
		)
	SELECT rt.wAgentCodeIn,
		rt.wTranNo,
		rt.wInDateTime,
		rt.wOutDateTime,
		rt.wCompNo,
		c.wCName AS wCompCName,
		rt.wRollingKey,
		rd.wTotalRolling,
		ISNULL(wls.wWinLoss * (-1), 0) AS wWinLoss  --2018-03-01 OP#16857 API 所有相關Winloss數據的資料, 結果都需要乘 (-1)
	FROM #sRollTran rt
	INNER JOIN cteRollingSum rd
		ON rt.wTranNo = rd.wTranNo
	LEFT JOIN cteWinLossSum wls
		ON wls.wRollTranNo = rt.wTranNo
	LEFT JOIN RollsMary.dbo.mCompany c
		ON c.wCompNo = rt.wCompNo

	IF OBJECT_ID('tempdb..#sRollTran') IS NOT NULL
		DROP TABLE #sRollTran
	
END





GO
