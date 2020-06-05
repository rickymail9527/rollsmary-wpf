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
	FROM eRollTran rt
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
		INNER JOIN dbo.eRollTranDtl rd
		ON rt.wTranNo = rd.wTranNo
		WHERE (
				rd.wAgentCodeIn = @pAgentCodeIn
				OR @pAgentCodeIn = ''
				)
		GROUP BY rd.wTranNo
		),
	cteWinLossSum
	AS (
		SELECT cwlt.wRollTranNo,
			SUM(cwlt.wWinLoss * wFxRate) AS wWinLoss
		FROM #sRollTran rt
		INNER JOIN dbo.eCustWinLossTran cwlt
		ON rt.wTranNo = cwlt.wRollTranNo
		GROUP BY wRollTranNo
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
	LEFT JOIN dbo.mCompany c
		ON c.wCompNo = rt.wCompNo

	IF OBJECT_ID('tempdb..#sRollTran') IS NOT NULL
	DROP TABLE #sRollTran
END


GO
