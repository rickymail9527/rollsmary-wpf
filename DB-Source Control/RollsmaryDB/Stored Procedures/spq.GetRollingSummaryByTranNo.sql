SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROC [spq].[GetRollingSummaryByTranNo]
(
	/*版面:一條龍管理 - 獲取日轉碼數和月轉碼數
	   EXEC [spq].[GetRollingSummaryByTranNo] '1000031235','20190330162139190_6100_CRL'
	*/
	@pTranNo VARCHAR(14),
	@pBatchGuid VARCHAR(30)
)
AS

--DECLARE 
--@pTranNo VARCHAR(14) = '25000000156296',
--@pBatchGuid VARCHAR(30) = '20190430165656284_2500_CRL'


BEGIN
SET NOCOUNT ON;


	SELECT rt.wCompNo, rt.wCageCodeIn, rt.wAgentCodeIn , rt.wCurrCode, cs.wDate, mp.wStartDate, mp.wEndDate
	INTO #sRollTran
	FROM dbo.eRollTran rt
	INNER JOIN dbo.eCompShift cs
	ON cs.wCompNo = rt.wCompNo
	AND cs.wCageCodeIn = rt.wCageCodeIn
	AND cs.wComplete = 0
	INNER JOIN  dbo.mSettlePeriod mp
	ON mp.wCompNo = rt.wCompNo
	AND mp.wCageCodeIn = rt.wCageCodeIn
	AND cs.wDate BETWEEN mp.wStartDate AND mp.wEndDate
	WHERE rt.wTranNo = @pTranNo

	;WITH cteRollTranDtl AS (
		SELECT dtl.wTranNo, dtl.wDate, dtl.wRolling, dtl.wAgentCodeIn, dtl.wCurrCode 
		FROM dbo.eRollTranDtl dtl
		INNER JOIN #sRollTran cc 
		ON dtl.wCompNo = cc.wCompNo
		AND dtl.wCageCodeIn = cc.wCageCodeIn
		AND dtl.wAgentCodeIn = cc.wAgentCodeIn
		AND dtl.wDate BETWEEN cc.wStartDate AND cc.wEndDate
	), cteTranRolling AS (
		SELECT rd.wAgentCodeIn, rd.wCurrCode, SUM(rd.wRolling) AS wTranBal 
		FROM dbo.eRollTranDtl rd
		WHERE rd.wTranNo = @pTranNo
		GROUP BY rd.wAgentCodeIn, rd.wCurrCode
	), cteDayRolling AS (
		SELECT rd.wAgentCodeIn, rd.wCurrCode, SUM(rd.wRolling) AS wCageDailyBal 
		FROM cteRollTranDtl rd
		INNER JOIN #sRollTran ds
		ON rd.wDate = ds.wDate
		GROUP BY rd.wAgentCodeIn, rd.wCurrCode
	), cteMthRolling AS (
		SELECT rd.wAgentCodeIn, rd.wCurrCode, SUM(rd.wRolling) AS wCageMthBal
		FROM cteRollTranDtl rd
		INNER JOIN #sRollTran ms
		ON rd.wDate BETWEEN ms.wStartDate AND ms.wEndDate
		GROUP BY rd.wAgentCodeIn, rd.wCurrCode
	)


	SELECT cc.wCompNo, cc.wAgentCodeIn
	, '' AS wShowType
	, '' AS wCurrCode
	,ISNULL(tr.wTranBal,0) AS wTranBal
	,ISNULL(dr.wCageDailyBal,0) AS wCageDailyBal
	,ISNULL(mr.wCageMthBal,0) AS wCageMthBal
	FROM #sRollTran cc
	INNER JOIN cteTranRolling tr
	ON cc.wAgentCodeIn = tr.wAgentCodeIn
	AND cc.wCurrCode = tr.wCurrCode
	LEFT JOIN cteDayRolling dr
	ON cc.wAgentCodeIn = dr.wAgentCodeIn
	AND cc.wCurrCode = dr.wCurrCode
	LEFT JOIN cteMthRolling mr
	ON cc.wAgentCodeIn = mr.wAgentCodeIn
	AND cc.wCurrCode = mr.wCurrCode
	

	IF OBJECT_ID('tempdb..#sRollTran') IS NOT NULL
	DROP TABLE #sRollTran

END




GO
