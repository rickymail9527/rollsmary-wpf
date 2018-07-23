SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*會計總表*/
-- exec [spq].[GetRptAccountingSummaryMonthAmt] '20161004','201610','HKD'
-- exec [spq].[GetRptAccountingSummaryDailyAmt] '20161004','201610','HKD'
CREATE PROCEDURE [spq].[GetRptAccountingSummaryDailyAmt]
	(
	    @pDate DATE,
		@pYearMth VARCHAR(6),
		@pCurrCode VARCHAR(3)
	)
AS
	BEGIN
		SET NOCOUNT ON;

		DECLARE @FirstDate DATETIME
		DECLARE @LastDate DATETIME
		DECLARE @LastDateOfMonth DATETIME
		DECLARE @SPCompNo NVARCHAR(100)
		SET @FirstDate = DATEADD(DAY, -1, DATEADD(MONTH, DATEDIFF(MONTH, 0, @pDate), 0))
		SET @LastDate = DATEADD(DAY, 1, @pDate)
		SET @LastDateOfMonth = DATEADD(d, -1, DATEADD(m, DATEDIFF(m, 0, @pDate) + 1, 0))
		SELECT @SPCompNo = wValue FROM mSysTable WHERE wItemCode = 'ACCSUM_SPECIALDATE_COMP'

		DECLARE @sUseArch VARCHAR(1)
		SELECT @sUseArch = dbo.fnGetUseArch(@FirstDate)

		DECLARE @sUseArch2 VARCHAR(1)
		SELECT @sUseArch2 = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))

		;WITH cteAllCompWinLossTran
		AS (
			SELECT RowID, wCompNo, wDate
			FROM dbo.eCompWinLossTran AS ecwlt WITH (nolock)
			UNION ALL
			SELECT RowID, wCompNo, wDate
			FROM arch.vwCompWinLossTran AS vcwlt WITH (nolock) WHERE @sUseArch = 'Y'
		), cteAllCompWinLossTranDtl
		AS (
			SELECT RowID, wWinLossAmt, wBuyChipAmt, wCompWLTranRowID, wCurrCode
			FROM dbo.eCompWinLossTranDtl AS ecwltd WITH (nolock)
			UNION ALL
			SELECT RowID, wWinLossAmt, wBuyChipAmt, wCompWLTranRowID, wCurrCode
			FROM arch.vwCompWinLossTranDtl AS vcwltd WITH (nolock) WHERE @sUseArch = 'Y'
		), cteAllMthEndFxRate AS (
			 SELECT wFxRate, wCurrCode, wToCurrCode, wYearMth FROM dbo.eMthEndFxRate AS emefr
			 UNION ALL
			 SELECT wFxRate, wCurrCode, wToCurrCode, wYearMth FROM arch.vwMthEndFxRate AS vmefr WHERE @sUseArch2 = 'Y'
		)
		SELECT WLT.wCompNo, WLT.wDate, 
			CASE WHEN CP.wLocation = 'macau' THEN 'N' ELSE 'Y' END AS wIsForeign,
			SUM(WLTDTL.wWinLossAmt * ( ISNULL(MEFR.wFxRate, 1) )) as wWinLossAmt, 
			SUM(wBuyChipAmt * ( ISNULL(MEFR.wFxRate, 1) )) as wRollingAmt,
			CASE 
			WHEN CHARINDEX(CONVERT(VARCHAR(10), WLT.wCompNo), @SPCompNo) > 0 
				AND WLT.wDate < @LastDateOfMonth THEN 'Y'
			WHEN CHARINDEX(CONVERT(VARCHAR(10), WLT.wCompNo), @SPCompNo) = 0 
				AND WLT.wDate > @FirstDate THEN 'Y'	
			ELSE
				'N'
			END as wIsDisplay	
		FROM cteAllCompWinLossTran WLT
		INNER JOIN cteAllCompWinLossTranDtl WLTDTL
		ON WLT.RowID = WLTDTL.wCompWLTranRowID
		INNER JOIN mCompany CP
		ON CP.wCompNo = WLT.wCompNo
		LEFT JOIN cteAllMthEndFxRate MEFR
		ON MEFR.wCurrCode = WLTDTL.wCurrCode
		AND MEFR.wToCurrCode = @pCurrCode
		AND MEFR.wYearMth = @pYearMth
		WHERE WLT.wDate >= @FirstDate AND WLT.wDate < @LastDate
		GROUP BY WLT.wCompNo, WLT.wDate, CP.wLocation
		Order BY WLT.wCompNo, WLT.wDate
	END;
GO
