SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetRollingAgentForMonthlyAdjust]
(
-- *** HISTORY ***
-- Jay: 2013-05-03		After Month end of 2013 May, seperate adjust by curreny also, 
--						fetch data before may caused problem as mixed curreny before.


--EXEC dbo.spqGetRollingAgentForMonthlyAdjust 201410,10,''
-- *** END HISTORY ***
	/*
		exec dbo.spqGetRollingAgentForMonthlyAdjust '201509', 28, ''
	*/
	@pYearMonth AS 		varchar(6),
    @pCompNo 	AS		INT,
    @pLineGrp 	AS 		nvarchar(10) = ''
)
AS
BEGIN
SET NOCOUNT ON
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

DECLARE 
	@sNow AS			DATETIME,
	@sUpdBy AS			BIGINT,
    @sPeriodCodeIn AS 	varchar(14)

SET @sNow = GETDATE();
SET @sUpdBy = 0;
--SET @sPeriodCodeIn = CAST(@pCompNo AS VARCHAR(2)) + '_' + @pYearMonth + '_001';
SET @sPeriodCodeIn = (SELECT msp.wPeriodCodeIn FROM dbo.mSettlePeriod msp WHERE msp.wCompNo = @pCompNo AND msp.wYear + msp.wMonth = @pYearMonth)
PRINT @sPeriodCodeIn
--  Silverlight edmx
/*
		SELECT 
			a.wAgentCode, a.wCName AS wAgentCName,a.wAgentCode_Display, @pYearMonth as wYearMonth,
			a.wAgentCodeIn, CAST ('' AS VARCHAR(5)) AS wCurrCode,CAST ('' AS NVARCHAR(10)) AS wChipCode,CAST ('' AS NVARCHAR(50)) AS wPlayType , a.wCompNo,
			CAST(0 AS NUMERIC(18,4)) AS wCapitalCash, 
			CAST(0 AS NUMERIC(18,4)) AS wCapitalShare, 
			CAST(0 AS NUMERIC(18,4)) AS wCapitalIOU, 
			CAST(0 AS NUMERIC(18,4)) AS wCapitalCIOU,
			CAST(0 AS NUMERIC(18,4)) AS wRolling,
			ISNULL(CAST(0 AS NUMERIC(18,4)),0) AS wACapitalCash, 
			ISNULL(CAST(0 AS NUMERIC(18,4)),0) AS wACapitalShare, 
			ISNULL(CAST(0 AS NUMERIC(18,4)),0) AS wACapitalIOU, 
			ISNULL(CAST(0 AS NUMERIC(18,4)),0) AS wACapitalCIOU,
			ISNULL(CAST(0 AS NUMERIC(18,4)),0) AS wZCapitalCash, 
			ISNULL(CAST(0 AS NUMERIC(18,4)),0) AS wZCapitalShare, 
			ISNULL(CAST(0 AS NUMERIC(18,4)),0) AS wZCapitalIOU, 
			ISNULL(CAST(0 AS NUMERIC(18,4)),0) AS wZCapitalCIOU,
			CAST(0 AS BIGINT) AS wUpdBy,
			GETDATE() AS wUpdDt
        FROM
        	mAgent a
	RETURN
*/
--  End



CREATE TABLE #tAgent
(
	wAgentCodeIn varchar(14)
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
        --AND
        --	a.wLineGrp NOT IN (SELECT wLineGrp FROM dbo.fnSettleExcludeLineGrp('', @pYearMonth, '') Where wLineGrp != '')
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


;WITH cteRatioCannotAdjustDtl AS
(
			SELECT
				rt.wAgentCodeIn,
                rt.wCurrCode,
				rt.wCompNo,
				rt.wChipCode,
				ISNULL(rt.wPlayType,'') AS wPlayType,
				SUM(CASE WHEN rtdr.wRollTypeCode = 'C' THEN CASE WHEN rt.wCardCode LIKE '%Z%'THEN rtdr.wRollRatio ELSE rtdr.wRollRatio * (ISNULL(iouB.wPartialPercentage,0) / 100) END ELSE 0 END) / 10000 AS wZCapitalCash,
				SUM(CASE WHEN rtdr.wRollTypeCode = 'S' THEN CASE WHEN rt.wCardCode LIKE '%Z%'THEN rtdr.wRollRatio ELSE rtdr.wRollRatio * (ISNULL(iouB.wPartialPercentage,0) / 100) END ELSE 0 END) / 10000 AS wZCapitalShare,
				SUM(CASE WHEN rtdr.wRollTypeCode = 'I' THEN CASE WHEN rt.wCardCode LIKE '%Z%'THEN rtdr.wRollRatio ELSE rtdr.wRollRatio * (ISNULL(iouB.wPartialPercentage,0) / 100) END ELSE 0 END) / 10000 AS wZCapitalIOU,
				SUM(CASE WHEN rtdr.wRollTypeCode = 'CI' THEN CASE WHEN rt.wCardCode LIKE '%Z%'THEN rtdr.wRollRatio ELSE rtdr.wRollRatio * (ISNULL(iouB.wPartialPercentage,0) / 100) END ELSE 0 END) / 10000 AS wZCapitalCIOU
			FROM 
    			eRollTran rt
            INNER JOIN
            	#tAgent aLineGrp ON rt.wAgentCodeIn = aLineGrp.wAgentCodeIn
			INNER JOIN
    			eRollTranDtl rtd ON rt.wTranNo = rtd.wTranNo
			INNER JOIN
    			eRollTranDtlRatio rtdr ON rtd.RowID = rtdr.wReferRID
            LEFT JOIN
            	eIOUBonus ioub ON rt.wTranNo = ioub.wRollTranNo AND ioub.wStatus = 'I'
			WHERE
            	(rt.wCardCode LIKE '%Z%' OR ioub.wStatus IS NOT NULL)
            AND
            	rt.wCompNo = @pCompNo
			AND
    			rt.wShift < 4
			AND
    			rtd.wShift < 4
			AND
    			rtd.wPeriodCodeIn = @sPeriodCodeIn
			AND 
				ISNULL(rt.wShowType,'') in ('','BX','E')
			GROUP BY
    			rt.wAgentCodeIn, rt.wCurrCode, rt.wCompNo,rt.wChipCode,rt.wPlayType
				),

 cteRatioCannotAdjust AS
(
			SELECT
				rt.wAgentCodeIn,
                rt.wCurrCode,
				rt.wCompNo,
				rt.wChipCode,
				rt.wPlayType,
				ROUND(SUM(wZCapitalCash), 0, 1) * 10000.0 AS wZCapitalCash,
				ROUND(SUM(wZCapitalShare), 0, 1) * 10000.0 AS wZCapitalShare,
				ROUND(SUM(wZCapitalIOU), 0, 1) * 10000.0 AS wZCapitalIOU,
				ROUND(SUM(wZCapitalCIOU), 0, 1) * 10000.0 AS wZCapitalCIOU
			FROM 
    			cteRatioCannotAdjustDtl rt
			
			GROUP BY
    			rt.wAgentCodeIn, rt.wCurrCode, rt.wCompNo,rt.wChipCode,rt.wPlayType
				),

cteRatioCanAdjustDtl AS
(
			SELECT 
				rt.wAgentCodeIn,
                rt.wCurrCode,
				rt.wCompNo,
				rt.wChipCode,
				ISNULL(rt.wPlayType,'') AS wPlayType,
				SUM(CASE WHEN rtdr.wRollTypeCode = 'C' THEN rtdr.wRollRatio ELSE 0 END) wCapitalCash,
				SUM(CASE WHEN rtdr.wRollTypeCode = 'S' THEN rtdr.wRollRatio ELSE 0 END) wCapitalShare,
				SUM(CASE WHEN rtdr.wRollTypeCode = 'I' THEN rtdr.wRollRatio ELSE 0 END) wCapitalIOU,
				SUM(CASE WHEN rtdr.wRollTypeCode = 'CI' THEN rtdr.wRollRatio ELSE 0 END) wCapitalCIOU
			FROM 
				eROllTranDtl rtd 
			INNER JOIN
				eRollTran rt ON rt.wTranNo = rtd.wTranNo
            INNER JOIN
            	#tAgent aLineGrp ON rt.wAgentCodeIn = aLineGrp.wAgentCodeIn
			LEFT JOIN
				eROllTranDtlRatio rtdr ON rtd.RowID = rtdr.wReferRID
			WHERE 
--            	rt.wCardCode NOT LIKE '%Z%'
--			AND
    			rt.wShift < 4
			AND
    			rtd.wShift < 4
			AND
				rtd.wPeriodCodeIn = @sPeriodCodeIn--CAST(rtd.wCompNo AS VARCHAR(2)) + '_' + @pYearMonth + '_' + '00'
			AND 
				ISNULL(rt.wShowType,'') in ('','BX','E')
			GROUP BY
				rt.wAgentCodeIn, rt.wCurrCode, rt.wCompNo,rt.wChipCode,rt.wPlayType
),

cteRatioCanAdjust AS
(
			SELECT 
				rt.wAgentCodeIn,
                rt.wCurrCode,
				rt.wCompNo,
				rt.wChipCode,
				rt.wPlayType,
				SUM(wCapitalCash) AS wCapitalCash,
				SUM(wCapitalShare) AS wCapitalShare,
				SUM(wCapitalIOU) AS wCapitalIOU,
				SUM(wCapitalCIOU) AS wCapitalCIOU
			FROM 
				cteRatioCanAdjustDtl rt
			
			GROUP BY
				rt.wAgentCodeIn, rt.wCurrCode, rt.wCompNo,rt.wChipCode,rt.wPlayType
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
				rt.wAgentCodeIn,
                rt.wCurrCode,
				rt.wCompNo,
				rt.wChipCode,
				ISNULL(rt.wPlayType,'') AS wPlayType,
				SUM(CASE WHEN rtdr.wRollTypeCode = 'C' THEN rtdr.wRollRatio ELSE 0 END) wACapitalCash,
				SUM(CASE WHEN rtdr.wRollTypeCode = 'S' THEN rtdr.wRollRatio ELSE 0 END) wACapitalShare,
				SUM(CASE WHEN rtdr.wRollTypeCode = 'I' THEN rtdr.wRollRatio ELSE 0 END) wACapitalIOU,
				SUM(CASE WHEN rtdr.wRollTypeCode = 'CI' THEN rtdr.wRollRatio ELSE 0 END) wACapitalCIOU
			FROM 
    			eRollTran rt
            INNER JOIN
            	#tAgent aLineGrp ON rt.wAgentCodeIn = aLineGrp.wAgentCodeIn
			INNER JOIN
    			eRollTranDtl rtd ON rt.wTranNo = rtd.wTranNo
			INNER JOIN
    			eRollTranDtlRatio rtdr ON rtd.RowID = rtdr.wReferRID
			WHERE
            	rt.wCardCode NOT LIKE '%Z%'
            AND
            	rt.wCompNo = @pCompNo
			AND
    			rt.wShift = 4
			AND
    			rtd.wShift = 4
			AND
    			rt.wUpdBy = 0 AND rtd.wUpdBy != 0 AND rtdr.wUpdBy != 0
			AND
    			rtd.wPeriodCodeIn = @sPeriodCodeIn
			AND 
				ISNULL(rt.wShowType,'') in ('','BX','E')
			GROUP BY
    			rt.wAgentCodeIn, rt.wCurrCode, rt.wCompNo,rt.wChipCode,rt.wPlayType
),
cteRatioAdjusted AS
(
			SELECT
				rt.wAgentCodeIn,
                rt.wCurrCode,
				rt.wCompNo,
				rt.wChipCode,
				rt.wPlayType,
				SUM(wACapitalCash) wACapitalCash,
				SUM(wACapitalShare) wACapitalShare,
				SUM(wACapitalIOU) wACapitalIOU,
				SUM(wACapitalCIOU) wACapitalCIOU
			FROM 
    		cteRatioAdjustedDtl rt
			GROUP BY
    			rt.wAgentCodeIn, rt.wCurrCode, rt.wCompNo,rt.wChipCode,rt.wPlayType
)

		SELECT 
			a.wAgentCode, a.wCName AS wAgentCName, a.wAgentCode_Display, @pYearMonth as wYearMonth,
			rtSum.wAgentCodeIn, rtSum.wCurrCode, rtSum.wCompNo,rtSum.wChipCode,rtSum.wPlayType,
			CAST((ISNULL(rtSum.wCapitalCash,0) - ISNULL(rtZCard.wZCapitalCash,0)) AS NUMERIC(18,4)) AS wCapitalCash, 
			CAST((ISNULL(rtSum.wCapitalShare,0) - ISNULL(rtZCard.wZCapitalShare,0)) AS NUMERIC(18,4)) AS wCapitalShare, 
			CAST((ISNULL(rtSum.wCapitalIOU,0) - ISNULL(rtZCard.wZCapitalIOU,0)) AS NUMERIC(18,4)) AS wCapitalIOU, 
			CAST((ISNULL(rtSum.wCapitalCIOU,0) - ISNULL(rtZCard.wZCapitalCIOU,0)) AS NUMERIC(18,4)) AS wCapitalCIOU,
			CAST((ISNULL(rtSum.wCapitalCash,0) - ISNULL(rtZCard.wZCapitalCash,0)) +
				(ISNULL(rtSum.wCapitalShare,0) - ISNULL(rtZCard.wZCapitalShare,0)) +
				(ISNULL(rtSum.wCapitalIOU,0) - ISNULL(rtZCard.wZCapitalIOU,0)) +
				(ISNULL(rtSum.wCapitalCIOU,0) - ISNULL(rtZCard.wZCapitalCIOU,0))
			 AS NUMERIC(18,4)) as wRolling,
			--rtdSum.wRolling,
			CAST(ISNULL(rtAdjust.wACapitalCash, (ISNULL(rtSum.wCapitalCash,0) - ISNULL(rtZCard.wZCapitalCash,0))) AS NUMERIC(18,4)) AS wACapitalCash, 
			CAST(ISNULL(rtAdjust.wACapitalShare, (ISNULL(rtSum.wCapitalShare,0) - ISNULL(rtZCard.wZCapitalShare,0))) AS NUMERIC(18,4)) AS wACapitalShare, 
			CAST(ISNULL(rtAdjust.wACapitalIOU, (ISNULL(rtSum.wCapitalIOU,0) - ISNULL(rtZCard.wZCapitalIOU,0))) AS NUMERIC(18,4)) AS wACapitalIOU, 
			CAST(ISNULL(rtAdjust.wACapitalCIOU, (ISNULL(rtSum.wCapitalCIOU,0) - ISNULL(rtZCard.wZCapitalCIOU,0))) AS NUMERIC(18,4)) AS wACapitalCIOU,
			CAST(ISNULL(rtZCard.wZCapitalCash,0) AS NUMERIC(18,4)) AS wZCapitalCash, 
			CAST(ISNULL(rtZCard.wZCapitalShare,0) AS NUMERIC(18,4)) AS wZCapitalShare, 
			CAST(ISNULL(rtZCard.wZCapitalIOU,0) AS NUMERIC(18,4)) AS wZCapitalIOU, 
			CAST(ISNULL(rtZCard.wZCapitalCIOU,0) AS NUMERIC(18,4)) AS wZCapitalCIOU,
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
		ORDER BY
			a.wAgentCode, rtSum.wCurrCode,rtSum.wChipCode,rtSum.wPlayType

	IF OBJECT_ID('tempdb..#tAgent') IS NOT NULL
		DROP TABLE #tAgent


END




GO
