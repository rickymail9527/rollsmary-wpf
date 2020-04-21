SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*賭場上下數報表*/
--exec [spq].[GetRptCompWinLossTran] 0,'','','','HKD'
CREATE PROCEDURE [spq].[GetRptCompWinLossTran]
	(
	  @pCompNo INT = 0,
	  @pCageCodeIn VARCHAR(14),
	  @pLocation VARCHAR(50) = '',
	  @pYearMth VARCHAR(6) = '',
	  @pCurrCode VARCHAR(3) = 'HKD'
	)
AS
	BEGIN
		SET NOCOUNT ON;

		--SELECT ecwlt.RowID, ecwlt.wCompNo, mclg.wLineGrpCompCName as wCName, mclg.wLineGrpCompEName as wEName, ecwlt.wCurrCode, ecwlt.wPeriodCodeIn, ecwlt.wCurDateTime, ecwlt.wDate, ecwlt.wWinLossAmt, ecwlt.wMthWinLossAmt,
		--	ecwlt.wBuyChipAmt, ecwlt.wMthBuyChipAmt, ecwlt.wRollingAmt, ecwlt.wMthRollingAmt, ecwlt.wCasinoWinLossAmt, ecwlt.wUpdBy, ecwlt.wUpdDt, mu.wCName AS wUpdCName
		--FROM dbo.eCompWinLossTran ecwlt 
		--INNER JOIN dbo.mCompany mc ON mc.wCompNo = ecwlt.wCompNo
		--INNER JOIN dbo.mCompanyLineGrp mclg ON mclg.wCompNo = mc.wCompNo AND mclg.wLineGrp = '' AND mclg.wExpireYearMth = ''
		--INNER JOIN dbo.mSettlePeriod msp ON msp.wPeriodCodeIn = ecwlt.wPeriodCodeIn
		--LEFT JOIN dbo.mUsr mu ON mu.RowID = ecwlt.wUpdBy
		--WHERE 
		--	(ecwlt.wCompNo = @pCompNo OR @pCompNo = 0)
		--AND (mc.wLocation = @pLocation OR @pLocation = '')
		--AND msp.wYear + msp.wMonth = @pYearMth
		--ORDER BY ecwlt.wDate

		DECLARE @sNow DATE = CAST(dbo.fnUTC8Now() AS DATE);
		DECLARE @sDate DATE = CAST((LEFT(@pYearMth, 4) + '-' + RIGHT(@pYearMth, 2) + '-15') AS DATE)

		DECLARE @sFirstDate DATETIME
		DECLARE @sLastDate DATETIME
		DECLARE @sLastDateOfMonth DATETIME
		DECLARE @sSpecialCompNo NVARCHAR(100)
		SET @sFirstDate = DATEADD(DAY, -1, DATEADD(MONTH, DATEDIFF(MONTH, 0, @sDate), 0))
		SET @sLastDate = DATEADD(DAY, 1, @sDate)
		SET @sLastDateOfMonth = DATEADD(d, -1, DATEADD(m, DATEDIFF(m, 0, @sDate) + 1, 0))
		SELECT @sSpecialCompNo = wValue FROM mSysTable WHERE wItemCode = 'ACCSUM_SPECIALDATE_COMP'

		--PRINT @sFirstDate
		--PRINT @sLastDate
		--PRINT @sLastDateOfMonth
		
		--DECLARE @sUseArch VARCHAR(1)
		--SELECT @sUseArch = dbo.fnGetUseArch(@sFirstDate)

		--DECLARE @sUseArch2 VARCHAR(1)
		--SELECT @sUseArch2 = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))

		
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchCompWinLossTran VARCHAR(1),
				@sUseArchMthEndFxRate VARCHAR(1);

		SET @sTable = 'eCompWinLossTran';
		SET @sDateTime = @sFirstDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchCompWinLossTran OUTPUT;	--varchar(1)

		SET @sTable = 'eMthEndFxRate';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchMthEndFxRate OUTPUT;	--varchar(1)

		;WITH cteAllCompWinLossTran
		AS (
			SELECT RowID, wDate, wCompNo, wCageCodeIn, wUpdBy
			FROM dbo.eCompWinLossTran AS ecwlt WITH (nolock)
			UNION ALL
			SELECT RowID, wDate, wCompNo, wCageCodeIn, wUpdBy
			FROM arch.vwCompWinLossTran AS vcwlt WITH (nolock) WHERE @sUseArchCompWinLossTran = 'Y'
		), cteAllCompWinLossTranDtl
		AS (
			SELECT RowID, wChipType, wCurrCode, wWinLossAmt, wBuyChipAmt, wRollingAmt, wCasinoWinLossAmt, wCompWLTranRowID, wCompName
			FROM dbo.eCompWinLossTranDtl AS ecwltd WITH (nolock)
			UNION ALL
			SELECT RowID, wChipType, wCurrCode, wWinLossAmt, wBuyChipAmt, wRollingAmt, wCasinoWinLossAmt, wCompWLTranRowID, wCompName
			FROM arch.vwCompWinLossTranDtl AS vcwltd WITH (nolock) WHERE @sUseArchCompWinLossTran = 'Y'
		), cteAllMthEndFxRate AS (
			SELECT wFxRate, wFxRateDivide, wCurrCode, wToCurrCode, wYearMth, wType FROM dbo.eMthEndFxRate AS emefr
			UNION ALL
			SELECT wFxRate, wFxRateDivide, wCurrCode, wToCurrCode, wYearMth, wType FROM arch.vwMthEndFxRate AS vmefr WHERE @sUseArchMthEndFxRate = 'Y'
	     )
		SELECT
			ecwlt.wDate,
			ecwltd.wChipType,
			ecwlt.wCompNo,
			ecwlt.wCageCodeIn,
			mclg.wLineGrpCompCName AS wCompCName,
			mclg.wLineGrpCompEName AS wCompEName,
			mlu.wTitle AS wCompName,
			ecwltd.wCurrCode,
			ecwltd.wWinLossAmt,
			ecwltd.wWinLossAmt * ( ISNULL(emefr.wFxRate, 1) ) / ISNULL(emefr.wFxRateDivide, 1)  AS wWinLossToCurrAmt,
			ecwltd.wBuyChipAmt,
			ecwltd.wBuyChipAmt * ( ISNULL(emefr.wFxRate, 1) ) / ISNULL(emefr.wFxRateDivide, 1) AS wBuyChipToCurrAmt,
			ecwltd.wRollingAmt,
			ecwltd.wRollingAmt * ( ISNULL(emefr.wFxRate, 1) ) / ISNULL(emefr.wFxRateDivide, 1) AS wRollingToCurrAmt,
			ecwltd.wCasinoWinLossAmt,
			ecwltd.wCasinoWinLossAmt * ( ISNULL(emefr.wFxRate, 1) ) / ISNULL(emefr.wFxRateDivide, 1) AS wCasinoWinLossToCurrAmt,
			mc.wSortSeq
		FROM
			cteAllCompWinLossTran ecwlt
			INNER JOIN cteAllCompWinLossTranDtl ecwltd
			ON ecwlt.RowID = ecwltd.wCompWLTranRowID
			INNER JOIN dbo.mCompany mc
			ON mc.wCompNo = ecwlt.wCompNo
			INNER JOIN dbo.mCage cg
			ON cg.wCageCodeIn = ecwlt.wCageCodeIn
			INNER JOIN dbo.mCompanyLineGrp mclg
			ON mclg.wCompNo = mc.wCompNo and mclg.wCageCodeIn = cg.wCageCodeIn
			   AND mclg.wLineGrp = ''
			   AND mclg.wExpireYearMth = ''
		--INNER JOIN dbo.mSettlePeriod msp ON msp.wPeriodCodeIn = ecwlt.wPeriodCodeIn
			--INNER JOIN dbo.mSettlePeriod msp
			--ON msp.wCompNo = ecwlt.wCompNo AND msp.wCageCodeIn = ecwlt.wCageCodeIn
			LEFT JOIN cteAllMthEndFxRate emefr
			ON emefr.wCurrCode = ecwltd.wCurrCode
			   AND emefr.wToCurrCode = @pCurrCode
			   AND emefr.wYearMth = @pYearMth
			   AND emefr.wType = 'ACCT_WL'
			LEFT JOIN dbo.mUsr mu
			ON mu.RowID = ecwlt.wUpdBy
			LEFT JOIN dbo.mLookUp AS mlu
			ON mlu.wCode = ecwltd.wCompName
			AND mlu.wType = 'ACCT_WL_COMP'
		WHERE
			( ecwlt.wCompNo = @pCompNo
			  OR @pCompNo = 0 )
			AND (ecwlt.wCageCodeIn = @pCageCodeIn
				OR @pCageCodeIn =''
			)
			AND ( mc.wLocation = @pLocation
				  OR @pLocation = '' )
			--AND msp.wYear + msp.wMonth = @pYearMth
			--AND ecwlt.wDate BETWEEN msp.wStartDate AND msp.wEndDate
			AND ecwlt.wDate >= @sFirstDate AND ecwlt.wDate <= @sLastDateOfMonth
			AND (CASE 
								WHEN CHARINDEX(CONVERT(VARCHAR(10), ecwlt.wCompNo), @sSpecialCompNo) > 0 
									AND ecwlt.wDate < @sLastDateOfMonth THEN 'Y'
								WHEN CHARINDEX(CONVERT(VARCHAR(10), ecwlt.wCompNo), @sSpecialCompNo) = 0 
									AND ecwlt.wDate > @sFirstDate THEN 'Y'	
								ELSE
									'N'
								END) = 'Y'
		ORDER BY
			ecwlt.wDate,
			ecwltd.wCurrCode;

	--ORDER BY ecwlt.wDate DESC
	END;

GO
