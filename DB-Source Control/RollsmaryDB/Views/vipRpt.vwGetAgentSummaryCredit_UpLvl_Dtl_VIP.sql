SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW [vipRpt].[vwGetAgentSummaryCredit_UpLvl_Dtl_VIP] AS 
WITH tmpAgentLvl AS (
	SELECT 
				lv.wAgentCodeIn, ag.wUpLvlAgentCodeIn
			FROM 
				dbo.mAgentLevel lv
			INNER JOIN 
				dbo.mAgent ag ON lv.wAgentCodeIn = ag.wAgentCodeIn
			WHERE lv.wExpireYearMth = ''
),
RtnData AS (
SELECT agiou.wRefRID AS RowID,
		c.wCName AS wCompName
		,cg.wCName AS wCageCName
		,agiou.wRefNo
		,ag.wAgentCode
		,ag.wCName AS wAgentCName
		,agiou.wCurDateTime
		,'' AS wBorrower
		,agiou.wCurrCode
		,wAmount
		,wOutstanding
		,wMType
		,wRollSource
		,(CASE WHEN agiou.wMType = 'F' THEN 'FIOU'
			WHEN agiou.wMType = 'Y' THEN 'YIOU'
			ELSE agiou.wMType END )
				AS wIOUType
		,wCreditDay
		,DATEDIFF(DAY,ISNULL(wCheckOutDateTime,dbo.fnUTC8Now()),dbo.fnUTC8Now()) + 1 AS wDaysPassed
		,'' AS wRemark
		,0 AS wUpdBy
		,wRefRID
	FROM 
		dbo.mAgentIOU agiou WITH (NOLOCK)
	INNER JOIN 
		tmpAgentLvl lv ON lv.wAgentCodeIn=agiou.wAgentCodeIn
	INNER JOIN 
		dbo.mAgent ag WITH (NOLOCK) ON ag.wAgentCodeIn =agiou.wAgentCodeIn	
	INNER JOIN
		dbo.mCompany c WITH (NOLOCK) ON c.wCompNo=agiou.wCompNo
	INNER JOIN
		dbo.mCage cg WITH (NOLOCK) ON cg.wCageCodeIn = agiou.wCageCodeIn
	WHERE 
		agiou.wOutstanding <>0
), --SELECT * FROM RtnData)
cteCurrRate AS (
	SELECT wToCurr,wFxRateDivide FROM  dbo.fnGetCurrListByDate('HKD','',dbo.fnUTC8Now())
),
cteAllIOUTran AS (
	SELECT RowID, wRemark, wUpdBy, wCustomerRid,CASE WHEN eit.wRateType ='D' THEN ISNULL(cteCurr.wFxRateDivide,1) ELSE eit.wFxRate END AS wRate
	FROM dbo.eIOUTran AS eit WITH ( NOLOCK )
	LEFT JOIN cteCurrRate cteCurr ON eit.wCurrCode=cteCurr.wToCurr
	UNION ALL
	SELECT RowID, wRemark, wUpdBy, wCustomerRid, CASE WHEN vit.wRateType ='D' THEN ISNULL(cteCurr.wFxRateDivide,1) ELSE vit.wFxRate END AS wRate 
	FROM arch.vwIOUTran AS vit WITH ( NOLOCK )
	LEFT JOIN cteCurrRate cteCurr ON vit.wCurrCode=cteCurr.wToCurr
),
cteAllSpecialIOUTran AS (
	SELECT RowID, wRemark, wUpdBy, wCustomerRid,CASE WHEN eit.wRateType ='D' THEN  ISNULL(cteCurr.wFxRateDivide,1) ELSE eit.wFxRateHKD END AS wRate 
	FROM dbo.eSpecialIOUTran AS eit WITH ( NOLOCK )
	LEFT JOIN cteCurrRate cteCurr ON eit.wCurrCode=cteCurr.wToCurr
    UNION ALL
	SELECT RowID, wRemark, wUpdBy, wCustomerRid,CASE WHEN vit.wRateType ='D' THEN  ISNULL(cteCurr.wFxRateDivide,1) ELSE vit.wFxRateHKD END AS wRate 
	FROM arch.vwSpecialIOUTran AS vit WITH ( NOLOCK )
	LEFT JOIN cteCurrRate cteCurr ON vit.wCurrCode=cteCurr.wToCurr	
),
cteResult1 AS(
SELECT 
		r.RowID
		,r.wCompName
		,r.wCageCName
		,r.wRefNo		
		,r.wAgentCode	
		,r.wAgentCName
		,r.wCurDateTime
		,r.wBorrower --ISNULL(mc.wCustCName,'') AS wBorrower --wBorrower
		,r.wCurrCode	
		,r.wAmount	
		,r.wOutstanding
		,r.wMType		
		,r.wRollSource	
		,r.wIOUType		
		,r.wCreditDay		
		,r.wDaysPassed	
		,ISNULL(iou.wRemark,'') AS wRemark --r.wRemark
		,r.wUpdBy --u.wCName AS wUpdBy --r.wUpdBy
		,iou.wCustomerRid
		,iou.wUpdBy	AS wIOUUpdBy
		,iou.wRate	
FROM RtnData r
LEFT JOIN
	cteAllIOUTran iou ON iou.RowID=r.wRefRID 
--left join 
--	dbo.mUsr u on u.RowID=iou.wUpdBy
--left Join 
--	mCustomer mc WITH (NOLOCK)  on mc.RowID = iou.wCustomerRid
WHERE
	r.wMType IN ('IOU','CH') 
),
cteResult2 AS(
SELECT 
		r.RowID
		,r.wCompName
		,r.wCageCName
		,r.wRefNo		
		,r.wAgentCode	
		,r.wAgentCName
		,r.wCurDateTime
		,r.wBorrower	--ISNULL(mc.wCustCName,'') AS wBorrower
		,r.wCurrCode	
		,r.wAmount	
		,r.wOutstanding
		,r.wMType		
		,r.wRollSource	
		,r.wIOUType		
		,r.wCreditDay		
		,r.wDaysPassed	
		,ISNULL(iou.wRemark,'') AS wRemark	
		,r.wUpdBy --u.wCName AS wUpdBy --r.wUpdBy	 
		,iou.wCustomerRid
		,iou.wUpdBy AS wIOUUpdBy
		,iou.wRate	
FROM RtnData r
	 LEFT JOIN
		cteAllSpecialIOUTran iou WITH (NOLOCK) ON iou.RowID=r.wRefRID
	--left Join 
	--	mCustomer mc WITH (NOLOCK)  on mc.RowID = iou.wCustomerRid
	--left join 
	--	dbo.mUsr u on u.RowID=iou.wUpdBy
	WHERE 
		r.wMType IN ('Y', 'F')
),
cteFinalResult AS (
SELECT * FROM cteResult1
UNION
SELECT * FROM cteResult2
)
SELECT r.RowID
		,r.wCompName
		,r.wCageCName
		,r.wRefNo		
		,r.wAgentCode	
		,r.wAgentCName
		,r.wCurDateTime
		,ISNULL(mc.wCustCName,'') AS wBorrower
		,r.wCurrCode	
		,r.wAmount	
		,r.wOutstanding
		,r.wMType		
		,r.wRollSource	
		,r.wIOUType		
		,r.wCreditDay		
		,r.wDaysPassed	
		,r.wRemark	
		,u.wCName AS wUpdBy
		,r.wRate		
FROM cteFinalResult r
	LEFT JOIN 
		mCustomer mc WITH (NOLOCK)  ON mc.RowID = r.wCustomerRid
	LEFT JOIN 
		dbo.mUsr u ON u.RowID=r.wIOUUpdBy

--SELECT * FROM vipRpt.vwGetAgentSummaryCredit_UpLvl_Dtl_VIP




GO
