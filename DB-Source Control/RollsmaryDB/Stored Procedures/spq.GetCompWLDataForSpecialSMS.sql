SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCompWLDataForSpecialSMS] (
	 @pCompNo AS VARCHAR(MAX),
	 @pCompWLComp AS VARCHAR(MAX),
	 @pDate AS DATE,
	 @pGroupType AS VARCHAR(20), /* COMP / COMPWLCOMP */
	 @pToCurrCode AS VARCHAR(3) = 'HKD'
	)
AS
	BEGIN

		DECLARE	@sRtn TABLE (
			 wCompCode NVARCHAR(50) NOT NULL,			-- wCompNo for grouping by COMP / wCompName for grouping by COMPWLCOMP
			 wCompCName NVARCHAR(50) NOT NULL,
			 wCurrCode VARCHAR(3) NOT NULL,
			 wADailyWL NUMERIC(18, 4) NOT NULL,
			 wBDailyWL NUMERIC(18, 4) NOT NULL,
			 wDailyWL NUMERIC(18, 4) NOT NULL,
			 wAMonthlyWL NUMERIC(18, 4) NOT NULL,
			 wBMonthlyWL NUMERIC(18, 4) NOT NULL,
			 wMonthlyWL NUMERIC(18, 4) NOT NULL,
			 wADailyRolling NUMERIC(18, 4) NOT NULL,
			 wBDailyRolling NUMERIC(18, 4) NOT NULL,
			 wDailyRolling NUMERIC(18, 4) NOT NULL,
			 wAMonthlyRolling NUMERIC(18, 4) NOT NULL,
			 wBMonthlyRolling NUMERIC(18, 4) NOT NULL,
			 wMonthlyRolling NUMERIC(18, 4) NOT NULL,
			 wADailyCasinoWL NUMERIC(18, 4) NOT NULL,
			 wBDailyCasinoWL NUMERIC(18, 4) NOT NULL,
			 wDailyCasinoWL NUMERIC(18, 4) NOT NULL,
			 wAMonthlyCasinoWL NUMERIC(18, 4) NOT NULL,
			 wBMonthlyCasinoWL NUMERIC(18, 4) NOT NULL,
			 wMonthlyCasinoWL NUMERIC(18, 4) NOT NULL,
			 wSort INT NOT NULL
			);

		DECLARE	@sCompLst TABLE (
			 wRowNum INT,
			 wCompNo VARCHAR(10)
			);

		DECLARE	@sCompWLCompLst TABLE (
			 wRowNum INT,
			 wCompWLCompCode VARCHAR(50)
			);

		INSERT	INTO @sCompLst
				( wRowNum,
				  wCompNo )
		SELECT DISTINCT
			fs.RowId,
			fs.item
		FROM
			dbo.fnSplit(@pCompNo, ',') AS fs;

		INSERT	INTO @sCompWLCompLst
				( wRowNum,
				  wCompWLCompCode )
		SELECT DISTINCT
			fs.RowId,
			fs.item
		FROM
			dbo.fnSplit(@pCompWLComp, ',') AS fs;

		DECLARE	@sFirstDate DATETIME;
		DECLARE	@sLastDate DATETIME;
		DECLARE	@sLastDateOfMonth DATETIME;
		DECLARE	@sSpecialCompNo NVARCHAR(100);
		SET @sFirstDate = DATEADD(DAY, -1, DATEADD(MONTH, DATEDIFF(MONTH, 0, @pDate), 0));
		SET @sLastDate = DATEADD(DAY, 1, @pDate);
		SET @sLastDateOfMonth = DATEADD(d, -1, DATEADD(m, DATEDIFF(m, 0, @pDate) + 1, 0));
		SELECT
			@sSpecialCompNo = wValue
		FROM
			dbo.mSysTable
		WHERE
			wItemCode = 'ACCSUM_SPECIALDATE_COMP';

		SELECT
			wCurr AS wCurrCode,
			wToCurr AS wToCurrCode,
			wFxRate,
			'D' AS wRateType
		INTO
			#sCurrRate
		FROM
			dbo.fnGetCurrListByDate('', @pToCurrCode, dbo.fnUTC8Now());

		--DECLARE @sUseArch VARCHAR(1)
		--SELECT @sUseArch = dbo.fnGetUseArch(@sFirstDate)
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArcheCompWinLossTran VARCHAR(1);

		SET @sTable = 'eCompWinLossTran';
		SET @sDateTime = @sFirstDate;
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheCompWinLossTran OUTPUT; 	

		;WITH	cteAllCompWinLossTran
				 AS (
					SELECT RowID, wCompNo, wCageCodeIn, wDate
					FROM dbo.eCompWinLossTran AS ecwlt WITH (nolock)
					UNION ALL
					SELECT RowID, wCompNo, wCageCodeIn, wDate
					FROM arch.vwCompWinLossTran AS vcwlt WITH (nolock) WHERE @sUseArcheCompWinLossTran = 'Y'
				),
				cteAllCompWinLossTranDtl
				AS (
					SELECT RowID, wCompName, wCurrCode, wChipType, wWinLossAmt, wBuyChipAmt, wCasinoWinLossAmt, wCompWLTranRowID
					FROM dbo.eCompWinLossTranDtl AS ecwltd WITH (nolock)
					UNION ALL
					SELECT RowID, wCompName, wCurrCode, wChipType, wWinLossAmt, wBuyChipAmt, wCasinoWinLossAmt, wCompWLTranRowID
					FROM arch.vwCompWinLossTranDtl AS vcwltd WITH (nolock) WHERE @sUseArcheCompWinLossTran = 'Y'
				),
				cteCompWinLossTran
				  AS (
					   SELECT
						cwlt.wCompNo,
						cwlt.wDate,
						cwlt.wCageCodeIn,
						cwltd.wCompName AS wCompWLCompCode,
						cwltd.wCurrCode,
						cwltd.wChipType,
						SUM(cwltd.wWinLossAmt) AS wWinLossAmt,
						SUM(cwltd.wBuyChipAmt) AS wBuyChipAmt,
						SUM(cwltd.wCasinoWinLossAmt) AS wCasinoWinLossAmt,
					--(CASE 
					--WHEN CHARINDEX(CONVERT(VARCHAR(10), cwlt.wCompNo), @sSpecialCompNo) > 0 
					--	AND cwlt.wDate < @sLastDateOfMonth THEN 'Y'
					--WHEN CHARINDEX(CONVERT(VARCHAR(10), cwlt.wCompNo), @sSpecialCompNo) = 0 
					--	AND cwlt.wDate > @sFirstDate THEN 'Y'	
					--ELSE
					--	'N'
					--END) as wIsDisplay
						( CASE WHEN ( ( CHARINDEX(CONVERT(VARCHAR(10), cwlt.wCompNo), @sSpecialCompNo) > 0
										AND cwlt.wDate < @sLastDateOfMonth
										AND @sLastDateOfMonth <> @pDate )
									  OR ( @pDate = @sLastDateOfMonth ) ) THEN 'Y'
							   WHEN CHARINDEX(CONVERT(VARCHAR(10), cwlt.wCompNo), @sSpecialCompNo) = 0
									AND cwlt.wDate > @sFirstDate THEN 'Y'
							   ELSE 'N'
						  END ) AS wIsDisplay
					   FROM
						cteAllCompWinLossTran cwlt
						INNER JOIN cteAllCompWinLossTranDtl cwltd ON cwlt.RowID = cwltd.wCompWLTranRowID
						INNER JOIN @sCompLst AS scl ON scl.wCompNo = cwlt.wCompNo
						INNER JOIN @sCompWLCompLst AS scwcl ON scwcl.wCompWLCompCode = cwltd.wCompName
															   OR ( @pCompWLComp = '' )
					   WHERE
						cwlt.wDate >= @sFirstDate
						AND cwlt.wDate < @sLastDate
					   GROUP BY
						cwlt.wCompNo,
						cwlt.wDate,
						cwlt.wCageCodeIn,
						cwltd.wCompName,
						cwltd.wCurrCode,
						cwltd.wChipType
					 )
			SELECT
				( CASE WHEN @pGroupType = 'COMP' THEN mc.wCName
					   ELSE mlu.wTitle
				  END ) AS wCompCName,
				ct.wCurrCode,
				SUM(( CASE WHEN @pDate = ct.wDate
								AND ct.wChipType = 'A' THEN ct.wWinLossAmt
						   ELSE 0
					  END ) * ISNULL(scr.wFxRate, 1)) AS wADailyWL,
				SUM(( CASE WHEN @pDate = ct.wDate
								AND ct.wChipType = 'B' THEN ct.wWinLossAmt
						   ELSE 0
					  END ) * ISNULL(scr.wFxRate, 1)) AS wBDailyWL,
				SUM(( CASE WHEN @pDate = ct.wDate THEN ct.wWinLossAmt
						   ELSE 0
					  END ) * ISNULL(scr.wFxRate, 1)) AS wDailyWL,
				SUM(( CASE WHEN ct.wChipType = 'A' THEN ct.wWinLossAmt
						   ELSE 0
					  END ) * ISNULL(scr.wFxRate, 1)) AS wAMonthlyWL,
				SUM(( CASE WHEN ct.wChipType = 'B' THEN ct.wWinLossAmt
						   ELSE 0
					  END ) * ISNULL(scr.wFxRate, 1)) AS wBMonthlyWL,
				SUM(( wWinLossAmt ) * ISNULL(scr.wFxRate, 1)) AS wMonthlyWL,
				SUM(( CASE WHEN @pDate = ct.wDate
								AND ct.wChipType = 'A' THEN ct.wBuyChipAmt
						   ELSE 0
					  END ) * ISNULL(scr.wFxRate, 1)) AS wADailyRolling,
				SUM(( CASE WHEN @pDate = ct.wDate
								AND ct.wChipType = 'B' THEN ct.wBuyChipAmt
						   ELSE 0
					  END ) * ISNULL(scr.wFxRate, 1)) AS wBDailyRolling,
				SUM(( CASE WHEN @pDate = ct.wDate THEN ct.wBuyChipAmt
						   ELSE 0
					  END ) * ISNULL(scr.wFxRate, 1)) AS wDailyRolling,
				SUM(( CASE WHEN ct.wChipType = 'A' THEN ct.wBuyChipAmt
						   ELSE 0
					  END ) * ISNULL(scr.wFxRate, 1)) AS wAMonthlyRolling,
				SUM(( CASE WHEN ct.wChipType = 'B' THEN ct.wBuyChipAmt
						   ELSE 0
					  END ) * ISNULL(scr.wFxRate, 1)) AS wBMonthlyRolling,
				SUM(( wBuyChipAmt ) * ISNULL(scr.wFxRate, 1)) AS wMonthlyRolling,
				SUM(( CASE WHEN @pDate = ct.wDate
								AND ct.wChipType = 'A' THEN ct.wCasinoWinLossAmt
						   ELSE 0
					  END ) * ISNULL(scr.wFxRate, 1)) AS wADailyCasinoWL,
				SUM(( CASE WHEN @pDate = ct.wDate
								AND ct.wChipType = 'B' THEN ct.wCasinoWinLossAmt
						   ELSE 0
					  END ) * ISNULL(scr.wFxRate, 1)) AS wBDailyCasinoWL,
				SUM(( CASE WHEN @pDate = ct.wDate THEN ct.wCasinoWinLossAmt
						   ELSE 0
					  END ) * ISNULL(scr.wFxRate, 1)) AS wDailyCasinoWL,
				SUM(( CASE WHEN ct.wChipType = 'A' THEN ct.wCasinoWinLossAmt
						   ELSE 0
					  END ) * ISNULL(scr.wFxRate, 1)) AS wAMonthlyCasinoWL,
				SUM(( CASE WHEN ct.wChipType = 'B' THEN ct.wCasinoWinLossAmt
						   ELSE 0
					  END ) * ISNULL(scr.wFxRate, 1)) AS wBMonthlyCasinoWL,
				SUM(( ct.wCasinoWinLossAmt ) * ISNULL(scr.wFxRate, 1)) AS wMonthlyCasinoWL
			INTO
				#sTemp
			FROM
				dbo.mCompany AS mc
				LEFT JOIN cteCompWinLossTran ct ON mc.wCompNo = ct.wCompNo
				LEFT JOIN #sCurrRate scr ON ct.wCurrCode = scr.wCurrCode
				LEFT JOIN dbo.mLookUp AS mlu ON mlu.wCode = ct.wCompWLCompCode
												AND mlu.wType = 'ACCT_WL_COMP'
			WHERE
				ct.wIsDisplay = 'Y'
			GROUP BY
				( CASE WHEN @pGroupType = 'COMP' THEN CAST(ct.wCompNo AS VARCHAR(2))
					   ELSE ct.wCompWLCompCode
				  END ),
				( CASE WHEN @pGroupType = 'COMP' THEN mc.wCName
					   ELSE mlu.wTitle
				  END ),
				ct.wCurrCode;
		
-- Final Result
		IF @pGroupType = 'COMP'
			BEGIN
				INSERT	INTO @sRtn
				SELECT
					mc.wCompNo,
					mc.wCName,
					ISNULL(sr.wCurrCode, ''),
					ISNULL(sr.wADailyWL, 0),
					ISNULL(sr.wBDailyWL, 0),
					ISNULL(sr.wDailyWL, 0),
					ISNULL(sr.wAMonthlyWL, 0),
					ISNULL(sr.wBMonthlyWL, 0),
					ISNULL(sr.wMonthlyWL, 0),
					ISNULL(sr.wADailyRolling, 0),
					ISNULL(sr.wBDailyRolling, 0),
					ISNULL(sr.wDailyRolling, 0),
					ISNULL(sr.wAMonthlyRolling, 0),
					ISNULL(sr.wBMonthlyRolling, 0),
					ISNULL(sr.wMonthlyRolling, 0),
					ISNULL(sr.wADailyCasinoWL, 0),
					ISNULL(sr.wBDailyCasinoWL, 0),
					ISNULL(sr.wDailyCasinoWL, 0),
					ISNULL(sr.wAMonthlyCasinoWL, 0),
					ISNULL(sr.wBMonthlyCasinoWL, 0),
					ISNULL(sr.wMonthlyCasinoWL, 0),
					scl.wRowNum
				FROM
					dbo.mCompany AS mc
					INNER JOIN @sCompLst AS scl ON scl.wCompNo = mc.wCompNo
					LEFT JOIN #sTemp AS sr ON sr.wCompCName = mc.wCName;
			END;
		ELSE
			BEGIN
				INSERT	INTO @sRtn
				SELECT
					mlu.wCode,
					mlu.wTitle,
					ISNULL(sr.wCurrCode, ''),
					ISNULL(sr.wADailyWL, 0),
					ISNULL(sr.wBDailyWL, 0),
					ISNULL(sr.wDailyWL, 0),
					ISNULL(sr.wAMonthlyWL, 0),
					ISNULL(sr.wBMonthlyWL, 0),
					ISNULL(sr.wMonthlyWL, 0),
					ISNULL(sr.wADailyRolling, 0),
					ISNULL(sr.wBDailyRolling, 0),
					ISNULL(sr.wDailyRolling, 0),
					ISNULL(sr.wAMonthlyRolling, 0),
					ISNULL(sr.wBMonthlyRolling, 0),
					ISNULL(sr.wMonthlyRolling, 0),
					ISNULL(sr.wADailyCasinoWL, 0),
					ISNULL(sr.wBDailyCasinoWL, 0),
					ISNULL(sr.wDailyCasinoWL, 0),
					ISNULL(sr.wAMonthlyCasinoWL, 0),
					ISNULL(sr.wBMonthlyCasinoWL, 0),
					ISNULL(sr.wMonthlyCasinoWL, 0),
					scwcl.wRowNum
				FROM
					dbo.mLookUp AS mlu
					INNER JOIN @sCompWLCompLst AS scwcl ON scwcl.wCompWLCompCode = mlu.wCode
					LEFT JOIN #sTemp AS sr ON sr.wCompCName = mlu.wTitle
											  AND mlu.wType = 'ACCT_WL_COMP';
			END;

-- Return Result
		SELECT
			*
		FROM
			@sRtn AS sr
		ORDER BY
			sr.wSort;

		IF OBJECT_ID('#sCurrRate', 'U') IS NOT NULL
			DROP TABLE #sCurrRate;

		IF OBJECT_ID('#sTemp', 'U') IS NOT NULL
			DROP TABLE #sTemp;

	END;

GO
