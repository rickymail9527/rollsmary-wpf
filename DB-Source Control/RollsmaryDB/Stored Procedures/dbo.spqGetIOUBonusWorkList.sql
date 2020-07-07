SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetIOUBonusWorkList]
(
	-- exec dbo.spqGetIOUBonusWorkList '', '', 3
	--2020-06-23 OP#29498 佣金設定優化 (跟貨幣), eSettleItemSet改爲eSettleItemSetV2,  去掉wChipCode，wPlayType這兩個Field
	@pLineGrp			NVARCHAR(10),
    @pStatus			VARCHAR(2),
    @pNormalMDay		INT = 3
)
AS
BEGIN
SET NOCOUNT ON;
--DECLARE @IOUBonus TABLE(
--		RowID  BIGINT,
--		wTranNo NVARCHAR(10),
--		wCardCodeFilter NVARCHAR(5), 
--		wCardCode  NVARCHAR(5),  
--		wCompNo INT, 
--		wInDateTime DATETIME, 
--		wOutDateTime DATETIME,
--		wAgentCodeIn varchar(14),
--		wRolling NUMERIC(18,4), 
--		wCustWinLoss NUMERIC(18,4),
--		wPeriodCodeIn NVARCHAR(20),
--		wCurrCode varchar(3),
--		wFxRate NUMERIC(18,4),
--        wRollC NUMERIC(18,4),
--		wRollS NUMERIC(18,4),
--		wRollI NUMERIC(18,4),
--		wRollCI NUMERIC(18,4),
--        wRateC NUMERIC(18,4), 
--		wRateS NUMERIC(18,4),
--		wRateI NUMERIC(18,4), 
--		wRateCI NUMERIC(18,4),
--        wRateC_O NUMERIC(18,4),
--		wRateS_O NUMERIC(18,4), 
--		wRateI_O NUMERIC(18,4), 
--		wRateCI_O NUMERIC(18,4),
--        wRateC_T NUMERIC(18,4), 
--		wRateS_T NUMERIC(18,4), 
--		wRateI_T NUMERIC(18,4), 
--		wRateCI_T NUMERIC(18,4),
--		wIOUAmount NUMERIC(18,4), 
--		wIOUTotSetAmt NUMERIC(18,4), 
--		wIOUOutstanding NUMERIC(18,4), 
--		wChipTranICnt INT,
--		wIOURefNos NVARCHAR(MAX),
--		wDiffAmt NUMERIC(18,4), 
--		wHoldAgentCodeIn varchar(20), 
--		wHoldDatetime DATETIME, 
--		wCompleteDatetime DATETIME, 
--		wCompleteYear NVARCHAR(4), 
--		wCompleteMonth NVARCHAR(2), 
--        wStatus NVARCHAR(2), 
--		wPartialPercentage NUMERIC(5,2),
--        wShareRolling NUMERIC(18,6),
--		wIOURolling NUMERIC(18,4), 
--		wCIOURolling NUMERIC(18,4), 
--		wUpdBy BIGINT, 
--		wUpdDt DATETIME,
--        wLastSettleYearMth varchar(6),
--		wAgentCode NVARCHAR(20), 
--		wRollAgentCName NVARCHAR(30),
--		wHoldAgentCode NVARCHAR(20), 
--		wHoldAgentCName NVARCHAR(30), 
--		wCompleteYearMth varchar(10),
--		wUpdByCName NVARCHAR(30),
--		wCompCName NVARCHAR(30),
--		wAgentCode_Display NVARCHAR(MAX)
--)
--SELECT * FROM @IOUBonus
DECLARE 
	@sLastSettleYearMth AS		VARCHAR(6),
    @sTodayAccountDate AS		DATETIME,
    @sTodayAccountYearMonth AS	VARCHAR(6),
    @sFromAccountYearMonth AS	VARCHAR(6),
    @sDefaultDiffAmt AS			INT,
    @sDefaultPercentage AS		INT

SET @sDefaultDiffAmt = 20;
SET @sDefaultPercentage = 100;

SELECT @sLastSettleYearMth = MAX(wYearMth) FROM eSettleTran;
SELECT @sTodayAccountDate = MAX(wDate) FROM eCompShift WHERE wComplete = 0;
SET @sFromAccountYearMonth = CAST(YEAR(DATEADD(MONTH, -3, @sTodayAccountDate)) AS VARCHAR(4)) + dbo.fnFillZero(MONTH(DATEADD(MONTH, -3, @sTodayAccountDate)), 2);

--SELECT @sLastSettleYearMth, @sTodayAccountDate
-- --------------------------------------------------------------------------------
-- Rolling Scope
-----------------------------------------------------------------------------------
DECLARE @sRollingRowId TABLE
(
	RowId BIGINT,
    wAgentCodeIn VARCHAR(14)
)

CREATE TABLE #sRollingRowId 
(
	RowId BIGINT,
    wAgentCodeIn VARCHAR(14)
)

/*
	eIOUBonus - Status 'A'[未處理]
*/
INSERT INTO #sRollingRowId 
	SELECT 
		rt.RowId, rt.wAgentCodeIn
	FROM 
		eRollTran rt WITH (NOLOCK) 
	INNER JOIN
		eROllTranDtl rtd WITH (NOLOCK)  ON rt.wTranNo = rtd.wTranNo
	INNER JOIN
		mAgent a ON a.wAgentCodeIn = rt.wAgentCodeIn
	WHERE 
		a.wLineGrp NOT IN (SELECT DISTINCT wLineGrp FROM mCompanyLineGrp WHERE wExpireYearMth = '' AND wLineGrp != @pLineGrp)
	AND
		rt.wDate < @sTodayAccountDate
	AND
		rtd.wIOURefNo != ''
	AND
		(
    		rt.wCardCode LIKE '%Z%' 
		OR
    		( 
    		rt.wRolling >= 25000000
			AND
			rt.wStatus = 'C'
			AND
			rt.wCustWinLoss < 0
			AND
			(DATEADD(DAY, @pNormalMDay, rt.wOutDateTime) >= @sTodayAccountDate)
    		)
		)
	AND 
		rtd.wYear+rtd.wMonth >= @sFromAccountYearMonth
	AND 
		ISNULL(rt.wShowType,'') in ('','BX','E')
	GROUP BY 
		rt.RowId, rt.wAgentCodeIn
	UNION
	SELECT
		rt.RowId, rt.wAgentCodeIn
	FROM
		eIOUBonus iouB
	INNER JOIN
		eRollTran rt WITH (NOLOCK) ON iouB.wRollTranNo = rt.RowID
	WHERE
		iouB.wStatus != 'A'
		AND ISNULL(rt.wShowType,'') in ('','BX','E')
---
--Select * from #sRollingRowId
--RETURN
-- --------------------------------------------------------------------------------
-- Settle Rate Provided by Marco
-----------------------------------------------------------------------------------
CREATE TABLE #sSettleRate
(
    wAgentCodeIn		NVARCHAR(14),
    wCompNo				INT,
    wYearMth			VARCHAR(6),
	wCurrCode			VARCHAR(3),
    wRateC				NUMERIC(18,4),
    wRateS				NUMERIC(18,4),
    wRateI				NUMERIC(18,4),
    wRateCI				NUMERIC(18,4),
    wRateC_O			NUMERIC(18,4),
    wRateS_O			NUMERIC(18,4),
    wRateI_O			NUMERIC(18,4),
    wRateCI_O			NUMERIC(18,4),
    wRateC_T			NUMERIC(18,4),
    wRateS_T			NUMERIC(18,4),
    wRateI_T			NUMERIC(18,4),
    wRateCI_T			NUMERIC(18,4)
)

;WITH cteYearMthLst as
      (Select CAST(YEAR(@sTodayAccountDate) AS VARCHAR(4)) + dbo.fnFillZero(MONTH(@sTodayAccountDate), 2) as wYearMth
       union all Select CAST(YEAR(DATEADD(MONTH, -1, @sTodayAccountDate)) AS VARCHAR(4)) + dbo.fnFillZero(MONTH(DATEADD(MONTH, -1, @sTodayAccountDate)), 2)
       union all Select CAST(YEAR(DATEADD(MONTH, -2, @sTodayAccountDate)) AS VARCHAR(4)) + dbo.fnFillZero(MONTH(DATEADD(MONTH, -2, @sTodayAccountDate)), 2)
       union all Select @sFromAccountYearMonth)

INSERT INTO
	#sSettleRate
	   Select wAgentCodeIn, wCompNo, wYearMth, wCurrCode,
		 max(isnull([C],0)) as wRateC, max(isnull([S],0)) as wRateS, max(isnull([I],0)) as wRateI, max(isnull([CI],0)) as wRateCI,
		 max(isnull([C_O],0)) as wRateC_O, max(isnull([S_O],0)) as wRateS_O, max(isnull([I_O],0)) as wRateI_O, max(isnull([CI_O],0)) as wRateCI_O,
		 max(isnull([C_T],0)) as wRateC_T, max(isnull([S_T],0)) as wRateS_T, max(isnull([I_T],0)) as wRateI_T, max(isnull([CI_T],0)) as wRateCI_T
		from (
		 Select s.wAgentCodeIn, s.wCompNo, a.wYearMth, s.wCurrCode, s.wRollTypeCode, 
			(s.wRollTypeCode + '_O') as wRollTypeCode_O, (s.wRollTypeCode + '_T') as wRollTypeCode_T, wStatus,
			(CASE 
				 WHEN s.wAgentCodeIn = s.wAgentCodeIn10 And wAgentLevel10 is not null THEN s.wCommRate10
				 WHEN s.wAgentCodeIn = s.wAgentCodeIn09 And wAgentLevel09 is not null THEN s.wCommRate09	
				 WHEN s.wAgentCodeIn = s.wAgentCodeIn08 And wAgentLevel08 is not null THEN s.wCommRate08	
				 WHEN s.wAgentCodeIn = s.wAgentCodeIn07 And wAgentLevel07 is not null THEN s.wCommRate07
				 WHEN s.wAgentCodeIn = s.wAgentCodeIn06 And wAgentLevel06 is not null THEN s.wCommRate06
				 WHEN s.wAgentCodeIn = s.wAgentCodeIn05 And wAgentLevel05 is not null THEN s.wCommRate05
				 WHEN s.wAgentCodeIn = s.wAgentCodeIn04 And wAgentLevel04 is not null THEN s.wCommRate04
				 WHEN s.wAgentCodeIn = s.wAgentCodeIn03 And wAgentLevel03 is not null THEN s.wCommRate03
				 WHEN s.wAgentCodeIn = s.wAgentCodeIn02 And wAgentLevel02 is not null THEN s.wCommRate02
				 WHEN s.wAgentCodeIn = s.wAgentCodeIn01 And wAgentLevel01 is not null THEN s.wCommRate01 ELSE 0 END) as wCommRate,
			((CASE WHEN wAgentLevel10 is null THEN s.wCommRate10 ELSE 0 END)+
				(CASE WHEN wAgentLevel09 is null THEN s.wCommRate09 ELSE 0 END)+
				(CASE WHEN wAgentLevel08 is null THEN s.wCommRate08 ELSE 0 END)+
				(CASE WHEN wAgentLevel07 is null THEN s.wCommRate07 ELSE 0 END)+
				(CASE WHEN wAgentLevel06 is null THEN s.wCommRate06 ELSE 0 END)+
				(CASE WHEN wAgentLevel05 is null THEN s.wCommRate05 ELSE 0 END)+
				(CASE WHEN wAgentLevel04 is null THEN s.wCommRate04 ELSE 0 END)+
				(CASE WHEN wAgentLevel03 is null THEN s.wCommRate03 ELSE 0 END)+
				(CASE WHEN wAgentLevel02 is null THEN s.wCommRate02 ELSE 0 END)+
				(CASE WHEN wAgentLevel01 is null THEN s.wCommRate01 ELSE 0 END)+
				s.wIntroCommRate01 + s.wIntroCommRate02) as wCommRate_O,
			(s.wCommRate01+s.wCommRate02+s.wCommRate03+s.wCommRate04+s.wCommRate05+s.wCommRate06+s.wCommRate07+s.wCommRate08+s.wCommRate09+s.wCommRate10+
				s.wCompCommRate+s.wIntroCommRate01+s.wIntroCommRate02) as wCommRate_T
		 From cteYearMthLst a inner join dbo.eSettleItemSetV2 s 
		  on s.wEffectYearMth <= a.wYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= a.wYearMth) 
		 Where s.wStatus='C' AND s.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sRollingRowId)
		) as p
		pivot (max(wCommRate) for wRollTypeCode In ([C], [S], [I], [CI])) as s1
		pivot (max(wCommRate_O) for wRollTypeCode_O In ([C_O], [S_O], [I_O], [CI_O])) as s2
		pivot (max(wCommRate_T) for wRollTypeCode_T In ([C_T], [S_T], [I_T], [CI_T])) as s3
		Group by wAgentCodeIn, wCompNo, wYearMth, wCurrCode
   
--SELECT * FROM #sSettleRate

-- --------------------------------------------------------------------------------
-- CTEs FOR Main QUery
-----------------------------------------------------------------------------------
;WITH cteRollIOU AS (
SELECT
	rtd.wTranNo,
    SUM(wAmount) AS wAmount,
    SUM(wTotSetAmt) AS wTotSetAmt,
    SUM(wAmount - wTotSetAmt) AS wOutstanding,
    SUM(ct.wCnt) AS wChipTranICnt
FROM
--	eRollTran rt WITH (NOLOCK)
--INNER JOIN
	#sRollingRowId x --ON rt.RowId=x.RowId
INNER JOIN
	eROllTranDtl rtd WITH (NOLOCK) ON x.RowId = rtd.wTranNo
INNER JOIN
	eIOUTran iou WITH (NOLOCK) ON rtd.wIOURefNo = iou.wRefNo
LEFT JOIN
	(SELECT wIOURefNo, COUNT(*) AS wCnt FROM eChipTran WHERE wType='I' AND wStatus='O' AND wTranType='CS' GROUP BY wIOURefNo) AS ct ON ct.wIOURefNo = iou.wRefNo
WHERE
--	(rt.wCardCode LIKE '%Z%' OR (DATEADD(DAY, 3, rt.wOutDateTime) <= @sTodayAccountDate))
--AND
	iou.wTranType IN ('SO','IO','CIO')
AND
	rtd.wSetType = 'KEY'
--AND 
--	iou.wConditionType != 'NORMAL'
--AND
--	iou.wStatus = 'O'
--AND
--	rtd.wIOURefNo != ''
--AND
--	rtd.wYear+rtd.wMonth >= @sFromAccountYearMonth
GROUP BY
	rtd.wTranNo
),

cteRollDtl AS (
SELECT
	rtd.wTranNo,
    rtd.wIOURefNo
FROM
--	eRollTran rt WITH (NOLOCK)
--INNER JOIN
	#sRollingRowId x --ON rt.RowId=x.RowId
INNER JOIN
	eROllTranDtl rtd WITH (NOLOCK) ON x.RowId = rtd.wTranNo
--WHERE
--	(rt.wCardCode LIKE '%Z%' OR (DATEADD(DAY, 3, rt.wOutDateTime) <= @sTodayAccountDate))
--AND
--	rtd.wIOURefNo != ''
--AND
--	rtd.wYear+rtd.wMonth >= @sFromAccountYearMonth
GROUP BY
	rtd.wTranNo, rtd.wIOURefNo
),

cteRoll AS (
SELECT
	rtd.wTranNo,
    SUM(CASE WHEN rtdr.wRollTypeCode = 'C' THEN rtdr.wRollRatio ELSE 0 END) AS wRollC,
    SUM(CASE WHEN rtdr.wRollTypeCode = 'S' THEN rtdr.wRollRatio ELSE 0 END) AS wRollS,
    SUM(CASE WHEN rtdr.wRollTypeCode = 'I' THEN rtdr.wRollRatio ELSE 0 END) AS wRollI,
    SUM(CASE WHEN rtdr.wRollTypeCode = 'CI' THEN rtdr.wRollRatio ELSE 0 END) AS wRollCI
FROM
--	eRollTran rt WITH (NOLOCK)
--INNER JOIN
	#sRollingRowId x --ON rt.RowId=x.RowId
INNER JOIN	
	eRollTranDtl rtd WITH (NOLOCK) ON x.RowId = rtd.wTranNo
INNER JOIN
	eRollTranDtlRatio rtdr WITH (NOLOCK) ON rtd.RowID = rtdr.wReferRID
-- Adjust to C should not included 
WHERE
	rtd.wShift != 4
----------------------------------------
GROUP BY
	rtd.wTranNo
)

-- --------------------------------------------------------------------------------
-- Main Query
-----------------------------------------------------------------------------------
	SELECT
		ROW_NUMBER() OVER (ORDER BY rt.wOutDateTime) AS RowID,
		rt.wTranNo, (CASE WHEN rt.wCardCode like '%Z%' THEN 'Z' ELSE rt.wCardCode END) as wCardCodeFilter, rt.wCardCode,  
		rt.wCompNo, rt.wInDateTime, rt.wOutDateTime, rt.wAgentCodeIn, rt.wRolling, rt.wCustWinLoss, rt.wPeriodCodeIn,rt.wCurrCode,rt.wFxRate,
        rtr.wRollC, rtr.wRollS, rtr.wRollI, rtr.wRollCI,
        --CAST(0.0 AS NUMERIC(18,4)) AS wRateC, CAST(0.0 AS NUMERIC(18,4)) AS wRateS, CAST(0.0 AS NUMERIC(18,4)) AS wRateI, CAST(0.0 AS NUMERIC(18,4)) AS wRateCI,
        --CAST(0.0 AS NUMERIC(18,4)) AS wRateC_O, CAST(0.0 AS NUMERIC(18,4)) AS wRateS_O, CAST(0.0 AS NUMERIC(18,4)) AS wRateI_O, CAST(0.0 AS NUMERIC(18,4)) AS wRateCI_O,
        --CAST(0.0 AS NUMERIC(18,4)) AS wRateC_T, CAST(0.0 AS NUMERIC(18,4)) AS wRateS_T, CAST(0.0 AS NUMERIC(18,4)) AS wRateI_T, CAST(0.0 AS NUMERIC(18,4)) AS wRateCI_T,
        sr.wRateC, sr.wRateS, sr.wRateI, sr.wRateCI,
        sr.wRateC_O, sr.wRateS_O, sr.wRateI_O, sr.wRateCI_O,
        sr.wRateC_T, sr.wRateS_T, sr.wRateI_T, sr.wRateCI_T,
		iou.wAmount AS wIOUAmount, iou.wTotSetAmt AS wIOUTotSetAmt, iou.wOutstanding AS wIOUOutstanding, ISNULL(iou.wChipTranICnt,0) AS wChipTranICnt,
		(CASE WHEN rt.wCustWinLoss >=0 THEN N'(贏) ' ELSE '' END) +
		(SELECT wIOURefNo + ',' FROM cteRollDtl WHERE wTranNo = rt.wTranNo FOR XML PATH('')) AS wIOURefNos, --iou.wMaxIOURefNo, 		
		ISNULL(iouB.wDiffAmt, (CASE WHEN rt.wCardCode like '%Z%' THEN @sDefaultDiffAmt ELSE 0 END)) AS wDiffAmt, 
		iouB.wHoldAgentCodeIn, iouB.wHoldDatetime, iouB.wCompleteDatetime, iouB.wCompleteYear, iouB.wCompleteMonth, 
        ISNULL(iouB.wStatus,'') AS wStatus, ISNULL(iouB.wPartialPercentage, @sDefaultPercentage) AS wPartialPercentage,
        iouB.wShareRolling, iouB.wIOURolling, iouB.wCIOURolling, iouB.wUpdBy, iouB.wUpdDt,
        @sLastSettleYearMth AS wLastSettleYearMth,
		ar.wAgentCode, ar.wCName AS wRollAgentCName,
		a.wAgentCode AS wHoldAgentCode, a.wCName AS wHoldAgentCName, (isnull(ioub.wCompleteYear,'')+isnull(ioub.wCompleteMonth,'')) as wCompleteYearMth,
		u.wCName AS wUpdByCName,
		c.wCName AS wCompCName,
		ar.wAgentCode_Display
	FROM 
		eROllTran rt WITH (NOLOCK)
	INNER JOIN
		#sRollingRowId x ON rt.RowId=x.RowId
	LEFT JOIN
		cteRollIOU iou ON rt.wTranNo = iou.wTranNo
	LEFT JOIN
		mAgent ar WITH (NOLOCK) ON ar.wAgentCodeIn = rt.wAgentCodeIn
    LEFT JOIN
		mSettlePeriod sp ON rt.wPeriodCodeIn = sp.wPeriodCodeIn
    LEFT JOIN
    	cteRoll rtr ON rt.wTranNo = rtr.wTranNo
	LEFT JOIN
		eIOUBonus ioub ON ioub.wRollTranNo = rt.wTranNo
	LEFT JOIN
		mUsr u WITH (NOLOCK) ON ioub.wUpdBy = u.RowID
	LEFT JOIN
		mAgent a WITH (NOLOCK) ON a.wAgentCodeIn = iouB.wHoldAgentCodeIn
	LEFT JOIN
		mCompany c WITH (NOLOCK) ON rt.wCompNo = c.wCompNo
    LEFT JOIN
    	#sSettleRate sr ON rt.wCompNo = sr.wCompNo AND rt.wAgentCodeIn = sr.wAgentCodeIn AND sr.wYearMth = (sp.wYear + sp.wMonth) AND rt.wCurrCode = sr.wCurrCode
	WHERE 
    	(ISNULL(@pLineGrp,'') = '' OR ar.wLineGrp = @pLineGrp)    
--    AND
--    	rt.wDate < @sTodayAccountDate
--    AND
--    	rt.wCustWinLoss < 0
    AND
    	(ISNULL(@pStatus,'') = '' OR ISNULL(ioub.wStatus,'A')= @pStatus)
    AND
    	(
        	iouB.wStatus = 'I'
        OR
        	rt.wCardCode LIKE '%Z%'
        OR
        	(ISNULL(rtr.wRollS,0) + ISNULL(rtr.wRollI,0) + ISNULL(rtr.wRollCI,0) >= 25000000)
        )
	AND ISNULL(rt.wShowType,'') in ('','BX','E')


	IF OBJECT_ID('tempdb..#sRollingRowId') IS NOT NULL
		DROP TABLE #sRollingRowId
	IF OBJECT_ID('tempdb..#sSettleRate') IS NOT NULL
		DROP TABLE #sSettleRate
END






GO
