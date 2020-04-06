SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE VIEW [dbo].[vwAgentHasCreditOrIOU] 
AS

WITH cteIOU AS (
	SELECT 
		wAgentCodeIn, 
	    wIOUM = SUM(CASE WHEN wTranType = 'SO' THEN wAmount - wTotSetAmt ELSE 0 END),
    	wIOUU = SUM(CASE WHEN wTranType != 'SO' THEN wAmount - wTotSetAmt ELSE 0 END)
	FROM
		eIOUTran iou WITH (NOLOCK)
	INNER JOIN 
		mCompany mc ON iou.wCompNo = mc.wCompNo
	WHERE
		RIGHT(iou.wTranType, 1) = 'O'
	AND
		iou.wStatus = 'O'
	AND 
		mc.wLocationGrp = 'mac01'
	GROUP BY
		wAgentCodeIn
-- using for calculate AgentSummaryRealtimeCredit dun need this part for performance consideration
/*        
), cteSIOU AS (
	SELECT 
		wAgentCodeIn, 
	    wIOUF = SUM(CASE WHEN wType = 'F' THEN wAmount - wTotSetAmt ELSE 0 END),
    	wIOUY = SUM(CASE WHEN wType = 'Y' THEN wAmount - wTotSetAmt ELSE 0 END),
	    wIOUC = SUM(CASE WHEN wType = 'C' THEN wAmount - wTotSetAmt ELSE 0 END)
	FROM
		eSpecialIOUTran iou WITH (NOLOCK)
	WHERE
		RIGHT(iou.wTranType, 1) = 'O'
	AND
		wStatus = 'O'
	GROUP BY
		wAgentCodeIn
), cteHasOutstandingIOU AS (
	SELECT
		wAgentCodeIn = ISNULL(iou.wAgentCodeIn, siou.wAgentCodeIn),
	    iou.wIOUM, iou.wIOUU, siou.wIOUF, siou.wIOUY, siou.wIOUC
	FROM
		cteIOU iou
	FULL JOIN
		cteSIOU siou ON iou.wAgentCodeIn = siou.wAgentCodeIn  
*/
), cteCredit AS (
	SELECT
		ct.*
	FROM
		eCreditTran ct WITH (NOLOCK)
    INNER JOIN
    	mAgent a WITH (NOLOCK) ON ct.wAgentCodeIn = a.wAgentCodeIn AND a.wStatus='A'
	WHERE
		ct.wStatus='O' AND ct.wCapitalAmt != 0
), cteAgentBal AS (
	SELECT
		wAgentCodeIn,
	    wMthInterestAmt = ISNULL(SUM(wMthInterestAmt), 0),
        wFreezeAmt = ISNULL(SUM(wFreezeAmt), 0)
	FROM
		mAgentBal mab WITH (NOLOCK)
	INNER JOIN 
		mCompany mc ON mab.wCompNo = mc.wCompNo
	WHERE	
		mc.wLocationGrp = 'mac01'
	GROUP BY
		wAGentCodeIn
	HAVING
		SUM(wMthInterestAmt) > 0
), cteAgentHasCapital AS (    
	SELECT	
		wAgentCodeIn = ISNULL(c.wAgentCodeIn, ab.wAgentCodeIn), c.wCapitalAmt, ab.wMthInterestAmt, ab.wFreezeAmt
	FROM
		cteCredit c
	FULL JOIN
		cteAgentBal ab ON c.wAgentCodeIn = ab.wAgentCodeIn
)

SELECT
	a.wAgentCode_Display, a.wAgentLevel, a.wShareGrp, 
	wAgentCodeIn = ISNULL(hasC.wAgentCodeIn, hasIOU.wAgentCodeIn),
    wCapMthAmt = ISNULL(hasC.wCapitalAmt, 0) + ISNULL(wMthInterestAmt, 0),
    wCapitalAmt = ISNULL(hasC.wCapitalAmt, 0), 
    wMthInterestAmt = ISNULL(wMthInterestAmt, 0),
    wFreezeAmt = ISNULL(wFreezeAmt, 0),
    wIOUMU = ISNULL(wIOUM, 0) + ISNULL(wIOUU, 0), 
    wIOUM = ISNULL(wIOUM, 0), 
    wIOUU = ISNULL(wIOUU, 0)
--    wIOUF = ISNULL(wIOUF, 0), 
--    wIOUY = ISNULL(wIOUY, 0), 
--    wIOUC = ISNULL(wIOUC, 0)
FROM
	cteAgentHasCapital hasC
--FULL JOIN
--	cteHasOutstandingIOU hasIOU ON hasC.wAgentCodeIn = hasIOU.wAgentCodeIn
FULL JOIN
	cteIOU hasIOU ON hasC.wAgentCodeIn = hasIOU.wAgentCodeIn
LEFT JOIN
	mAgent a WITH (NOLOCK) ON a.wAgentCodeIn = ISNULL(hasC.wAgentCodeIn, hasIOU.wAgentCodeIn)
/*
WHERE
	a.wAgentLevel > 3 
AND 
	(ISNULL(wCapitalAmt, 0) + ISNULL(wMthInterestAmt, 0)) > (ISNULL(wIOUM, 0) + ISNULL(wIOUU, 0)) 
AND
	(ISNULL(wIOUM, 0) + ISNULL(wIOUU, 0)) > 0
*/






GO
