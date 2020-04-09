SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRollingAgentForMonthlyAdjust]
(
-- *** HISTORY ***
-- Jay: 2013-05-03		After Month end of 2013 May, seperate adjust by curreny also, 
--						fetch data before may caused problem as mixed curreny before.


--EXEC dbo.spqGetRollingAgentForMonthlyAdjust 201404,10,''
-- *** END HISTORY ***
	/*
		版面:月結-->轉碼月轉換Lst
		exec spq.GetRollingAgentForMonthlyAdjust '201410', 51,'5100000001','', '', 1, 100
		exec spq.GetRollingAgentForMonthlyAdjust '201510', 10,'1000000001','', '', 1, 100
	*/
	@pYearMonth			AS VARCHAR(6),
    @pCompNo			AS INT,
	@pCageCodeIn		AS VARCHAR(14),
    @pLineGrp			AS NVARCHAR(10) = '',
	@pSort				AS varchar(20),
	@pPageNum			AS int,
	@pPageSize			AS int
)
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE 
		@sNow AS			DATETIME,
		@sUpdBy AS			BIGINT,
		@sYearMth AS		VARCHAR(6)

	SET @sNow = GETDATE();
	SET @sUpdBy = 0;	
	SET @sYearMth = (SELECT msp.wYear + msp.wMonth FROM dbo.mSettlePeriod msp WHERE msp.wCompNo = @pCompNo AND msp.wYear + msp.wMonth = @pYearMonth AND msp.wCageCodeIn = @pCageCodeIn)
	SET @pSort = ISNULL(@pSort, 'DEFAULT');
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);
	IF @pPageSize <= 0
		SET @pPageSize = 0;

	--PRINT @sPeriodCodeIn
	--  Silverlight edmx/dbml
	/*
		SELECT 
			a.wAgentCode, 
			a.wCName AS wAgentCName,
			a.wAgentCode_Display, 
			@pYearMonth as wYearMonth,
			a.wAgentCodeIn, 
			CAST ('' AS VARCHAR(5)) AS wCurrCode,
			CAST ('' AS VARCHAR(5)) AS wSettleCurrCode,
			CAST ('' AS NVARCHAR(10)) AS wChipCode,
			CAST ('' AS NVARCHAR(50)) AS wPlayType, 
			a.wCompNo, 
			a.wCageCodeIn,
			CAST(0 AS NUMERIC(18,4)) AS wCapitalCash, 
			CAST(0 AS NUMERIC(18,4)) AS wCapitalShare, 
			CAST(0 AS NUMERIC(18,4)) AS wCapitalIOU, 
			CAST(0 AS NUMERIC(18,4)) AS wCapitalCIOU,
			CAST(0 AS NUMERIC(18,4)) AS wCapitalMIOU,
			CAST(0 AS NUMERIC(18,4)) AS wRolling,
			ISNULL(CAST(0 AS NUMERIC(18,4)),0) AS wACapitalCash, 
			ISNULL(CAST(0 AS NUMERIC(18,4)),0) AS wACapitalShare, 
			ISNULL(CAST(0 AS NUMERIC(18,4)),0) AS wACapitalIOU, 
			ISNULL(CAST(0 AS NUMERIC(18,4)),0) AS wACapitalCIOU,
			ISNULL(CAST(0 AS NUMERIC(18,4)),0) AS wACapitalMIOU,
			ISNULL(CAST(0 AS NUMERIC(18,4)),0) AS wZCapitalCash, 
			ISNULL(CAST(0 AS NUMERIC(18,4)),0) AS wZCapitalShare, 
			ISNULL(CAST(0 AS NUMERIC(18,4)),0) AS wZCapitalIOU, 
			ISNULL(CAST(0 AS NUMERIC(18,4)),0) AS wZCapitalCIOU,
			ISNULL(CAST(0 AS NUMERIC(18,4)),0) AS wZCapitalMIOU,

			CAST(0 AS NUMERIC(18,4)) AS wTotalRolling,
			CAST(0 AS NUMERIC(18,4)) AS wTotalCash,
			CAST(0 AS NUMERIC(18,4)) AS wTotalCapital,
			CAST(0 AS NUMERIC(18,4)) AS wTotalIOU,
			CAST(0 AS NUMERIC(18,4)) AS wTotalCIOU,
			CAST(0 AS NUMERIC(18,4)) AS wTotalMIOU,

			CAST(0 AS INT) AS wRecordCount,

			CAST(0 AS BIGINT) AS wUpdBy,
			GETDATE() AS wUpdDt
		FROM
			mAgent a
		RETURN
	--*/
	--  End

	CREATE TABLE #sTelebetTranAPlayBEX
	(
		AdmissionID BIGINT
	)

	--2019-04-30 E城碼特別Handle BE 的B數偷食算A數
	INSERT INTO #sTelebetTranAPlayBEX(AdmissionID)
	SELECT tt.AdmissionID
	FROM SUNERP.dbo.TelebetTran tt WITH(NOLOCK)
	INNER JOIN SUNERP.dbo.TelebetTranPlayTypeInfo ttpti WITH(NOLOCK) ON ttpti.AdmissionID = tt.AdmissionID AND ttpti.PlayType = 'BPLAY'
	INNER JOIN dbo.eBPlayTran ebpt WITH(NOLOCK) ON ebpt.wRefNo = ttpti.RefNo
	INNER JOIN dbo.eBPlayTranAgent ebpta WITH(NOLOCK) ON ebpta.wBPlayTranRID = ebpt.RowID AND ebpta.wAgentCodeIn = tt.AgentCodeIn
	WHERE ebpta.wRatio = 0
	GROUP BY tt.AdmissionID;

	CREATE TABLE #tAgent
	(
		wAgentCodeIn VARCHAR(14)
	)

	IF @pLineGrp = ''
		BEGIN
    		INSERT INTO
        		#tAgent
			SELECT 
        		wAgentCodeIn 
			FROM 
        		mAgent a 
			LEFT JOIN
				(SELECT wLineGrp FROM dbo.fnSettleExcludeLineGrp('', @pYearMonth, '') Where wLineGrp != '') as ex 
				on ex.wLineGrp In (a.wLineGrp, a.wViewGrp)
			WHERE
        		a.wType IN ('AGENT','STORE') AND ex.wLineGrp IS NULL 
		END
	ELSE
		BEGIN
    		INSERT INTO
        		#tAgent
			SELECT 
        		wAgentCodeIn 
			FROM 
        		mAgent a 
			WHERE
        		a.wType IN ('AGENT','STORE')
			AND
				@pLineGrp IN (a.wLineGrp,a.wViewGrp) --2017-05-03  R#31024 加上wViewGrp處理
		END

-- All RollTranDtl
	;WITH cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wCompNo, wCardCode, wCageCodeIn, wCurrCode, wSettleCurrCode, wChipCode, wPlayType, wShift, wShowType, wTranNo, wUpdBy, wTelbSessionID
		from arch.vwRollTran WITH (nolock)
		UNION ALL
		Select RowID, wAgentCodeIn, wCompNo, wCardCode, wCageCodeIn, wCurrCode, wSettleCurrCode, wChipCode, wPlayType, wShift, wShowType, wTranNo, wUpdBy, wTelbSessionID
		from dbo.eRollTran WITH (nolock)
	)
	SELECT rt.* 
	INTO #sAllRollTran
	FROM #tAgent aLineGrp WITH (nolock)
	INNER JOIN  cteAllRollTran rt ON rt.wAgentCodeIn = aLineGrp.wAgentCodeIn
	LEFT JOIN #sTelebetTranAPlayBEX ttab ON rt.wTelbSessionID = ttab.AdmissionID
	WHERE rt.wCompNo = @pCompNo
			AND rt.wCageCodeIn = @pCageCodeIn
			AND (ISNULL(rt.wShowType,'') in ('','BX','E') OR (rt.wShowType = 'BE' AND ttab.AdmissionID IS NOT NULL))

	;WITH cteAllRollTranDtl AS
	(
		Select  RowID, wTranNo, wShift, wYear+wMonth AS wYearMth, wUpdBy, wSettleCurrCode
		from arch.vwRollTranDtl WITH (nolock)
		UNION ALL
		Select  RowID, wTranNo, wShift, wYear+wMonth AS wYearMth, wUpdBy, wSettleCurrCode
		from dbo.eRollTranDtl WITH (nolock)
	)
	SELECT  rt.wAgentCodeIn,
			rt.wCurrCode,
			rt.wSettleCurrCode,
			rt.wCompNo,
			rt.wCageCodeIn,
			rt.wChipCode,
			rt.wShift as wRollTranShift,
			ISNULL(rt.wPlayType, '') AS wPlayType,
			rt.wCardCode AS wCardCode,
			rt.wUpdBy as wRollTranUpdBy,
			rtd.RowID, rtd.wTranNo, rtd.wShift, rtd.wUpdBy
	INTO #sAllRollTranDtl
	FROM #sAllRollTran rt WITH (nolock)
	INNER JOIN cteAllRollTranDtl rtd WITH (nolock) ON rt.wTranNo = rtd.wTranNo
	Where rtd.wYearMth = @sYearMth

	;WITH cteAllIOUBonus AS (
		SELECT wPartialPercentage, wRollTranNo, wStatus FROM dbo.eIOUBonus AS eib
		UNION ALL
		SELECT wPartialPercentage, wRollTranNo, wStatus FROM arch.vwIOUBonus AS vib
	), cteAllRollTranDtlRatio AS (
		SELECT wRollTypeCode, wReferRID, wRollRatio, wUpdBy FROM dbo.eRollTranDtlRatio AS ertdr
		UNION ALL
		SELECT wRollTypeCode, wReferRID, wRollRatio, wUpdBy FROM arch.vwRollTranDtlRatio AS vrtdr
	), cteRatioCannotAdjustDtl AS (
			SELECT
				rtd.wAgentCodeIn,
                rtd.wCurrCode,
				rtd.wSettleCurrCode,
				rtd.wCompNo,
				rtd.wCageCodeIn,
				rtd.wChipCode,
				rtd.wPlayType,
				SUM(CASE WHEN rtdr.wRollTypeCode = 'C' THEN CASE WHEN rtd.wCardCode LIKE '%Z%'THEN rtdr.wRollRatio ELSE rtdr.wRollRatio * (ISNULL(iouB.wPartialPercentage,0) / 100) END ELSE 0 END) / 10000 AS wZCapitalCash,
				SUM(CASE WHEN rtdr.wRollTypeCode = 'S' THEN CASE WHEN rtd.wCardCode LIKE '%Z%'THEN rtdr.wRollRatio ELSE rtdr.wRollRatio * (ISNULL(iouB.wPartialPercentage,0) / 100) END ELSE 0 END) / 10000 AS wZCapitalShare,
				SUM(CASE WHEN rtdr.wRollTypeCode = 'I' THEN CASE WHEN rtd.wCardCode LIKE '%Z%'THEN rtdr.wRollRatio ELSE rtdr.wRollRatio * (ISNULL(iouB.wPartialPercentage,0) / 100) END ELSE 0 END) / 10000 AS wZCapitalIOU,
				SUM(CASE WHEN rtdr.wRollTypeCode = 'CI' THEN CASE WHEN rtd.wCardCode LIKE '%Z%'THEN rtdr.wRollRatio ELSE rtdr.wRollRatio * (ISNULL(iouB.wPartialPercentage,0) / 100) END ELSE 0 END) / 10000 AS wZCapitalCIOU,
				SUM(CASE WHEN rtdr.wRollTypeCode = 'MI' THEN CASE WHEN rtd.wCardCode LIKE '%Z%'THEN rtdr.wRollRatio ELSE rtdr.wRollRatio * (ISNULL(iouB.wPartialPercentage,0) / 100) END ELSE 0 END) / 10000 AS wZCapitalMIOU
			FROM
    			#sAllRollTranDtl rtd
			INNER JOIN
    			cteAllRollTranDtlRatio rtdr ON rtd.RowID = rtdr.wReferRID
            LEFT JOIN
            	cteAllIOUBonus ioub ON rtd.wTranNo = ioub.wRollTranNo AND ioub.wStatus = 'I'
			WHERE
            	(rtd.wCardCode LIKE '%Z%' OR ioub.wStatus IS NOT NULL)
			AND 
				rtd.wRollTranShift < 4
			AND
    			rtd.wShift < 4
			GROUP BY
    			rtd.wAgentCodeIn, rtd.wCurrCode, rtd.wCompNo, rtd.wCageCodeIn, rtd.wChipCode, rtd.wPlayType, rtd.wSettleCurrCode
				),

		 cteRatioCannotAdjust AS
		(
			SELECT
				rt.wAgentCodeIn,
                rt.wCurrCode,
				rt.wSettleCurrCode,
				rt.wCompNo,
				rt.wCageCodeIn,
				rt.wChipCode,
				rt.wPlayType,
				ROUND(SUM(wZCapitalCash), 0, 1) * 10000.0 AS wZCapitalCash,
				ROUND(SUM(wZCapitalShare), 0, 1) * 10000.0 AS wZCapitalShare,
				ROUND(SUM(wZCapitalIOU), 0, 1) * 10000.0 AS wZCapitalIOU,
				ROUND(SUM(wZCapitalCIOU), 0, 1) * 10000.0 AS wZCapitalCIOU,
				ROUND(SUM(wZCapitalMIOU),0,1) * 10000.0 AS wZCapitalMIOU
			FROM 
    			cteRatioCannotAdjustDtl rt

			GROUP BY
    			rt.wAgentCodeIn, rt.wCurrCode, rt.wCompNo, rt.wCageCodeIn, rt.wChipCode, rt.wPlayType, rt.wSettleCurrCode
				),

			cteRatioCanAdjustDtl AS
			(
				SELECT 
				rtd.wAgentCodeIn,
                rtd.wCurrCode,
				rtd.wSettleCurrCode,
				rtd.wCompNo,
				rtd.wCageCodeIn,
				rtd.wChipCode,
				ISNULL(rtd.wPlayType,'') AS wPlayType,
				SUM(CASE WHEN rtdr.wRollTypeCode = 'C' THEN rtdr.wRollRatio ELSE 0 END) wCapitalCash,
				SUM(CASE WHEN rtdr.wRollTypeCode = 'S' THEN rtdr.wRollRatio ELSE 0 END) wCapitalShare,
				SUM(CASE WHEN rtdr.wRollTypeCode = 'I' THEN rtdr.wRollRatio ELSE 0 END) wCapitalIOU,
				SUM(CASE WHEN rtdr.wRollTypeCode = 'CI' THEN rtdr.wRollRatio ELSE 0 END) wCapitalCIOU,
				SUM(CASE WHEN rtdr.wRollTypeCode = 'MI' THEN rtdr.wRollRatio ELSE 0 END) wCapitalMIOU
			FROM 
				#sAllRollTranDtl rtd 
			LEFT JOIN
				cteAllRollTranDtlRatio rtdr ON rtd.RowID = rtdr.wReferRID
			WHERE 
    			rtd.wRollTranShift < 4
			AND
    			rtd.wShift < 4
			GROUP BY
				rtd.wAgentCodeIn, rtd.wCurrCode, rtd.wCompNo, rtd.wCageCodeIn, rtd.wChipCode, rtd.wPlayType, rtd.wSettleCurrCode
			),

			cteRatioCanAdjust AS
			(
			SELECT 
				rt.wAgentCodeIn,
                rt.wCurrCode,
				rt.wSettleCurrCode,
				rt.wCompNo,
				rt.wCageCodeIn,
				rt.wChipCode,
				rt.wPlayType,
				SUM(wCapitalCash) AS wCapitalCash,
				SUM(wCapitalShare) AS wCapitalShare,
				SUM(wCapitalIOU) AS wCapitalIOU,
				SUM(wCapitalCIOU) AS wCapitalCIOU,
				SUM(wCapitalMIOU) AS wCapitalMIOU
			FROM 
				cteRatioCanAdjustDtl rt

			GROUP BY
				rt.wAgentCodeIn, rt.wCurrCode, rt.wCompNo, rt.wCageCodeIn, rt.wChipCode, rt.wPlayType, rt.wSettleCurrCode
		),
		--cteRollTranDtlSumDtl AS
		--(
		--			SELECT 
		--				rt.wAgentCodeIn, rt.wCurrCode, rt.wCompNo,rt.wChipCode,
		--				ISNULL(rt.wPlayType,'') AS wPlayType,
		--				SUM(CASE WHEN wCardCode LIKE '%Z%' THEN 0 ELSE rtd.wRolling END * ((100 - ISNULL(iouB.wPartialPercentage, 0)) / 100))  AS wRolling
		--			FROM 
		--				eROllTranDtl rtd 
		--			INNER JOIN
		--				eRollTran rt ON rtd.wTranNo = rt.wTranNo
		--            INNER JOIN
		--            	#tAgent aLineGrp ON rt.wAgentCodeIn = aLineGrp.wAgentCodeIn
		--            LEFT JOIN
		--            	eIOUBonus ioub ON rt.wTranNo = ioub.wRollTranNo AND ioub.wStatus = 'I'
		--			WHERE 
		--            	rt.wCompNo = @pCompNo
		--			AND
		--    			rt.wShift < 4
		--			AND
		--    			rtd.wShift < 4
		--			AND
		--				rtd.wPeriodCodeIn = @sPeriodCodeIn
		--			AND 
		--				ISNULL(rt.wShowType,'') in ('','BX')
		--			GROUP BY
		--				rt.wAgentCodeIn, rt.wCurrCode, rt.wCompNo,rt.wChipCode,rt.wPlayType
		--),

		--cteRollTranDtlSum AS
		--(
		--			SELECT 
		--				rt.wAgentCodeIn, rt.wCurrCode, rt.wCompNo,rt.wChipCode,
		--				rt.wPlayType,
		--				cast(SUM(wRolling) as decimal(18,4)) AS wRolling
		--			--	CEILING(SUM(wRolling) / 10000.0) * 10000.0 AS wRolling
		--			FROM 
		--				cteRollTranDtlSumDtl rt

		--			GROUP BY
		--				rt.wAgentCodeIn, rt.wCurrCode, rt.wCompNo,rt.wChipCode,rt.wPlayType
		--),
		cteRatioAdjustedDtl AS
		(
			SELECT
				rtd.wAgentCodeIn,
                rtd.wCurrCode,
				rtd.wSettleCurrCode,
				rtd.wCompNo,
				rtd.wCageCodeIn,
				rtd.wChipCode,
				ISNULL(rtd.wPlayType,'') AS wPlayType,
				SUM(CASE WHEN rtdr.wRollTypeCode = 'C' THEN rtdr.wRollRatio ELSE 0 END) wACapitalCash,
				SUM(CASE WHEN rtdr.wRollTypeCode = 'S' THEN rtdr.wRollRatio ELSE 0 END) wACapitalShare,
				SUM(CASE WHEN rtdr.wRollTypeCode = 'I' THEN rtdr.wRollRatio ELSE 0 END) wACapitalIOU,
				SUM(CASE WHEN rtdr.wRollTypeCode = 'CI' THEN rtdr.wRollRatio ELSE 0 END) wACapitalCIOU,
				SUM(CASE WHEN rtdr.wRollTypeCode = 'MI' THEN rtdr.wRollRatio ELSE 0 END) wACapitalMIOU
			FROM 
    			#sAllRollTranDtl rtd
			INNER JOIN
    			cteAllRollTranDtlRatio rtdr ON rtd.RowID = rtdr.wReferRID
			WHERE
            	rtd.wCardCode NOT LIKE '%Z%'         
			AND
    			rtd.wRollTranShift = 4
			AND
    			rtd.wShift = 4
			AND
    			rtd.wRollTranUpdBy = 0 AND rtd.wUpdBy != 0 AND rtdr.wUpdBy != 0
			GROUP BY
    			rtd.wAgentCodeIn, rtd.wCurrCode, rtd.wCompNo, rtd.wCageCodeIn, rtd.wChipCode, rtd.wPlayType, rtd.wSettleCurrCode
		),
		cteRatioAdjusted AS
		(
			SELECT
				rt.wAgentCodeIn,
                rt.wCurrCode,
				rt.wSettleCurrCode,
				rt.wCompNo,
				rt.wCageCodeIn,
				rt.wChipCode,
				rt.wPlayType,
				SUM(wACapitalCash) wACapitalCash,
				SUM(wACapitalShare) wACapitalShare,
				SUM(wACapitalIOU) wACapitalIOU,
				SUM(wACapitalCIOU) wACapitalCIOU,
				SUM(wACapitalMIOU) wACapitalMIOU
			FROM 
    		cteRatioAdjustedDtl rt
			GROUP BY
    			rt.wAgentCodeIn, rt.wCurrCode, rt.wCompNo, rt.wCageCodeIn, rt.wChipCode, rt.wPlayType, rt.wSettleCurrCode
		),
		cteData  AS (
		SELECT 
			a.RowID,a.wAgentCode, a.wCName AS wAgentCName, a.wAgentCode_Display, @pYearMonth as wYearMonth,
			rtSum.wAgentCodeIn, rtSum.wCurrCode, rtSum.wSettleCurrCode, rtSum.wCompNo, rtSum.wCageCodeIn,rtSum.wChipCode,rtSum.wPlayType,
			CAST((ISNULL(rtSum.wCapitalCash,0) - ISNULL(rtZCard.wZCapitalCash,0)) AS NUMERIC(18,4)) AS wCapitalCash, 
			CAST((ISNULL(rtSum.wCapitalShare,0) - ISNULL(rtZCard.wZCapitalShare,0)) AS NUMERIC(18,4)) AS wCapitalShare, 
			CAST((ISNULL(rtSum.wCapitalIOU,0) - ISNULL(rtZCard.wZCapitalIOU,0)) AS NUMERIC(18,4)) AS wCapitalIOU, 
			CAST((ISNULL(rtSum.wCapitalCIOU,0) - ISNULL(rtZCard.wZCapitalCIOU,0)) AS NUMERIC(18,4)) AS wCapitalCIOU,
			CAST((ISNULL(rtSum.wCapitalMIOU,0) - ISNULL(rtZCard.wZCapitalMIOU,0)) AS NUMERIC(18,4)) AS wCapitalMIOU,
			CAST((ISNULL(rtSum.wCapitalCash,0) - ISNULL(rtZCard.wZCapitalCash,0)) +
				(ISNULL(rtSum.wCapitalShare,0) - ISNULL(rtZCard.wZCapitalShare,0)) +
				(ISNULL(rtSum.wCapitalIOU,0) - ISNULL(rtZCard.wZCapitalIOU,0)) +
				(ISNULL(rtSum.wCapitalCIOU,0) - ISNULL(rtZCard.wZCapitalCIOU,0)) +
				(ISNULL(rtSum.wCapitalMIOU,0) - ISNULL(rtZCard.wZCapitalMIOU,0))
			 AS NUMERIC(18,4)) as wRolling,
			--rtdSum.wRolling,
			CAST(ISNULL(rtAdjust.wACapitalCash, (ISNULL(rtSum.wCapitalCash,0) - ISNULL(rtZCard.wZCapitalCash,0))) AS NUMERIC(18,4)) AS wACapitalCash, 
			CAST(ISNULL(rtAdjust.wACapitalShare, (ISNULL(rtSum.wCapitalShare,0) - ISNULL(rtZCard.wZCapitalShare,0))) AS NUMERIC(18,4)) AS wACapitalShare, 
			CAST(ISNULL(rtAdjust.wACapitalIOU, (ISNULL(rtSum.wCapitalIOU,0) - ISNULL(rtZCard.wZCapitalIOU,0))) AS NUMERIC(18,4)) AS wACapitalIOU, 
			CAST(ISNULL(rtAdjust.wACapitalCIOU, (ISNULL(rtSum.wCapitalCIOU,0) - ISNULL(rtZCard.wZCapitalCIOU,0))) AS NUMERIC(18,4)) AS wACapitalCIOU,
			CAST(ISNULL(rtAdjust.wACapitalMIOU, (ISNULL(rtSum.wCapitalMIOU,0) - ISNULL(rtZCard.wZCapitalMIOU,0))) AS NUMERIC(18,4)) AS wACapitalMIOU,
			CAST(ISNULL(rtZCard.wZCapitalCash,0) AS NUMERIC(18,4)) AS wZCapitalCash, 
			CAST(ISNULL(rtZCard.wZCapitalShare,0) AS NUMERIC(18,4)) AS wZCapitalShare, 
			CAST(ISNULL(rtZCard.wZCapitalIOU,0) AS NUMERIC(18,4)) AS wZCapitalIOU, 
			CAST(ISNULL(rtZCard.wZCapitalCIOU,0) AS NUMERIC(18,4)) AS wZCapitalCIOU,
			CAST(ISNULL(rtZCard.wZCapitalMIOU,0) AS NUMERIC(18,4)) AS wZCapitalMIOU,
			@sUpdBy AS wUpdBy,
			@sNow AS wUpdDt
		FROM
			cteRatioCanAdjust rtSum
		--INNER JOIN
		--	cteRollTranDtlSum rtdSum ON rtSum.wAgentCodeIn = rtdSum.wAgentCodeIn AND rtSum.wCurrCode = rtdSum.wCurrCode AND rtdSum.wCompNo=rtSum.wCompNo AND rtSum.wChipCode = rtdSum.wChipCode AND rtSum.wPlayType =rtdSum.wPlayType
		LEFT JOIN
			cteRatioAdjusted rtAdjust ON rtSum.wAgentCodeIn = rtAdjust.wAgentCodeIn AND rtSum.wCurrCode = rtAdjust.wCurrCode AND rtAdjust.wCompNo=rtSum.wCompNo AND rtSum.wChipCode = rtAdjust.wChipCode AND rtSum.wPlayType = rtAdjust.wPlayType
		LEFT JOIN
			cteRatioCannotAdjust rtZCard ON rtSum.wAgentCodeIn = rtZCard.wAgentCodeIn AND rtSum.wCurrCode = rtZCard.wCurrCode AND rtZCard.wCompNo=rtSum.wCompNo AND rtSum.wChipCode = rtZCard.wChipCode AND rtSum.wPlayType =rtZCard.wPlayType
		LEFT JOIN
			mAgent a ON rtSum.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN
			mCompany c ON rtSum.wCompNo = c.wCompNo
		--LEFT JOIN 
		--	dbo.mLookUp mlu ON mlu.wCode = rtdSum.wPlayType AND  mlu.wType = 'PLAYTYPE'
		--ORDER BY
		--	a.wAgentCode, rtSum.wCurrCode,rtSum.wChipCode,rtSum.wPlayType
		)
		,cteCnt
	AS (
		SELECT count(cd.RowID) AS wRecordCount,SUM(wZCapitalShare) +SUM(wZCapitalCash) + SUM(wZCapitalIOU) + SUM(wZCapitalCIOU) + Sum(wZCapitalMIOU)+ ISNULL(SUM(wRolling),0) as wTotalRolling,
			  SUM(wACapitalCash) as wTotalCash,SUM(wACapitalShare) as wTotalCapital,SUM(wACapitalIOU) as wTotalIOU,SUM(wACapitalCIOU) as wTotalCIOU,SUM(wACapitalMIOU) as wTotalMIOU
		FROM cteData cd
	)
	SELECT *
		FROM cteData cd
			    ,cteCnt cc
		ORDER BY wAgentCode,wCurrCode,wChipCode,wPlayType OFFSET @pPageSize * (@pPageNum - 1) ROWS

		FETCH NEXT @pPageSize ROWS ONLY;

	IF OBJECT_ID('tempdb..#sTelebetTranAPlayBEX') IS NOT NULL
		DROP TABLE #sTelebetTranAPlayBEX
	IF OBJECT_ID('tempdb..#tAgent') IS NOT NULL
		DROP TABLE #tAgent
	IF OBJECT_ID('tempdb..#sAllRollTran') IS NOT NULL
		DROP TABLE #sAllRollTran
	IF OBJECT_ID('tempdb..#sAllRollTranDtl') IS NOT NULL
		DROP TABLE #sAllRollTranDtl
	IF OBJECT_ID('tempdb..#eAllIOUBonus') IS NOT NULL
		DROP TABLE #eAllIOUBonus
END


GO
