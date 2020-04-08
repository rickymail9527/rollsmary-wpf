SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE  [spq].[GetRollingCentreExchangeCurr]

	@pBatchGuid VARCHAR(30)
AS 
--DECLARE @pBatchGuid VARCHAR(30) = '20190111213650195_1000_CRL'
BEGIN
	
	DECLARE @sResult TABLE
	(
		[RowID] BIGINT,
		[wCompNo] INT,
		[wCompCName] NVARCHAR(100),
		[wCageCodeIn] VARCHAR(14),
		[wCageCName] NVARCHAR(100),
		[wCurrCode] VARCHAR(3),
		[wAmount] DECIMAL(18, 4),
		[wCurrCode_Org] VARCHAR(3),
		[wFxRate] DECIMAL(12, 6),
		[wSourceType] VARCHAR(15),
		[wAmount_Org] DECIMAL(18, 4)
	);
	SELECT *
	FROM @sResult;
	RETURN;

	DECLARE @sCanExchangeWin CHAR(1) = 'N', @sExchagngeCurrCode VARCHAR(3), @sExchangeFxRate NUMERIC(12,6), @sDate_7 DATE = DATEADD(DAY,-7,dbo.fnUTC8Now())

	Create table #sCurrList
	(	
		wCurr VARCHAR(3),
		wCName NVARCHAR(20),
		wEName VARCHAR(20),
		wFxRate DECIMAL(12, 6),
		wFxRateDivide DECIMAL(12, 6),
		wFxRate_Mth DECIMAL(12, 6),
		wFxRateDivide_Mth DECIMAL(12, 6),
		wToCurr VARCHAR(3),
		wCurrCodeAvailable VARCHAR(1)	
	);

	INSERT into #sCurrList (wCurr,wCName,wEName,wFxRate,wFxRateDivide,wFxRate_Mth,wFxRateDivide_Mth,wToCurr,wCurrCodeAvailable)
	EXEC spq.GetCurrList '', '', '', '';

	--如果只有一個來源就可以連WIN錢都回
	--即係轉換 RTN_ECHIP_B_W
	SELECT @sCanExchangeWin = CASE WHEN COUNT(DISTINCT wGuid) > 1 OR dtl.wCurDateTime < @sDate_7 THEN 'N' ELSE 'Y' END
	, @sExchagngeCurrCode = wCurrCode_Org 
	, @sExchangeFxRate = wFxRate
	FROM dbo.eRollingCentreDtl dtl
	WHERE dtl.wBatchGuid = @pBatchGuid
	AND dtl.wType IN ('ECHIP_B')
	AND dtl.wTranType = 'CR'				 
	GROUP BY wCurrCode_Org,wFxRate,dtl.wCurDateTime

	--SELECT @sCanExchangeWin, @sExchagngeCurrCode, @sExchangeFxRate

	SELECT dtl.RowID,
		   dtl.wCompNo_Org AS wCompNo,
		   mc.wCName AS wCompCName,
		   dtl.wCageCodeIn_Org AS wCageCodeIn,
		   ca.wCName AS wCageCName,
		   dtl.wCurrCode,
		   dtl.wAmount,
		   ISNULL(rcd.wCurrCode_Org, @sExchagngeCurrCode) AS wCurrCode_Org,
		   CASE
			   WHEN dtl.wCurDateTime < @sDate_7 THEN
				   ISNULL(scl.wFxRate, 1)
			   ELSE
				   ISNULL(rcd.wFxRate, @sExchangeFxRate)
		   END AS wFxRate,
		   dtl.wSourceType,
		   FLOOR(dtl.wAmount * 1 / CASE
			   WHEN dtl.wCurDateTime < @sDate_7 THEN
				   ISNULL(scl.wFxRate, 1)
			   ELSE
				   ISNULL(rcd.wFxRate, @sExchangeFxRate)
		   END) AS  wAmount_Org
	FROM dbo.eRollingCentreDtl dtl
	LEFT JOIN dbo.eRollingCentreDtl rcd
	ON dtl.wSettleRid = rcd.RowID
	INNER JOIN #sCurrList scl
	ON scl.wCurr = ISNULL(rcd.wCurrCode_Org, @sExchagngeCurrCode)
	AND scl.wToCurr = dtl.wCurrCode
	INNER JOIN dbo.mCompany mc
	ON mc.wCompNo = dtl.wCompNo_Org
	INNER JOIN dbo.mCage ca
	ON dtl.wCageCodeIn_Org = ca.wCageCodeIn
	WHERE dtl.wBatchGuid = @pBatchGuid
	AND dtl.wType IN ('RTN_ECHIP_B_L', CASE WHEN @sCanExchangeWin = 'Y' THEN 'RTN_ECHIP_B_W' ELSE '' END )
	AND dtl.wStatus = 'C'
	AND dtl.wCurrCode != @sExchagngeCurrCode


	IF OBJECT_ID('tempdb..#sCurrList') IS NOT NULL
	DROP TABLE #sCurrList
END




GO
