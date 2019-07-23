

CREATE View [test].[vwIOUTran]
AS

WITH cteIOUBonusHold AS
(
	SELECT 
		rtd.wIOURefNo, 'Y' AS 'wHasIOUBonusHold'
	FROM
		eRollTranDtl rtd WITH (NOLOCK)
	INNER JOIN
		eIOUBonus iouB ON iouB.wRollTranNo = rtd.wTranNo
	WHERE
		iouB.wStatus='H'
	GROUP BY
		rtd.wIOURefNo
),
cteCustomer AS
(
	SELECT 
    	wAgentCodeIn, wCustCName, ISNULL(max(wIDNo),'') AS wIDNo
    FROM
    	mCustomer
    GROUP BY
    	wAgentCodeIn, wCustCName
),
cteIOUPenalty AS
(
	Select ip.wAgentCodeIn, ip.wIOURid, sum(isnull(ip.wOutstandAmt,0)) as wOutstandAmt
		From vwIOUPenalty ip
			Left Join eIOUTran i on i.RowID = ip.wIOURid
			Left Join mCompany c on c.wCompNo = ip.wCompNo
		Where ip.wActionType = '' and ip.wDisable_Current != 1 And ip.wDisable_Permanent != 1 And ip.wActionType = ''		
		Group by ip.wAgentCodeIn, ip.wAgentCode, c.wCompNo, c.wCName, ip.wIOURid, i.wRefNo
		Having sum(isnull(ip.wOutstandamt,0)) <> 0
)

SELECT
	iou.RowID, iou.wCompNo, iou.wCageCodeIn, iou.wDate, iou.wCurDateTime, iou.wShift, iou.wCounter, iou.wTranType, iou.wIOUType, iou.wAgentCodeIn, iou.wAgentCodeInRoll, iou.wAgentStaff, iou.wBorrower, iou.wOrgDate, iou.wRefNo, iou.wCurrCode, iou.wAmount, iou.wCreditDay, iou.wPenaltyRate, iou.wRemark, iou.wGuarantorCodeIn, iou.wChqCodeIn, iou.wStatus, iou.wLastSettleDate, iou.wReturnType, iou.wTotSetAmt, iou.wReferRID, iou.wPeriodCodeIn, iou.wUpdBy, iou.wUpdDt, iou.wAuthBy, iou.wConditionType, 
	aR.wAgentCode AS wAgentCodeRoll, aR.wCName AS wAgentCNameRoll,
    m.wCName AS wCompCName, m.wShortName as wCompShortName,
    CASE WHEN iou.wTranType IN ('SO','IO','CIO') THEN
    	(iou.wAmount - iou.wTotSetAmt)
    ELSE
    	(iouCS.wAmount - iouCS.wTotSetAmt)
    END AS wPendingAmount,
    a.wAgentCode, a.wCName AS wAgentCName, a.wEName AS wAgentEName, a.wUpLvlAgentCodeIn, a.wAllLevelAgentCodeIn, a.wLineGrp,
    ag.wAgentCode AS wGuarantorCode, ag.wCName AS wGuarantorCName, ag.wEName AS wGuarantorEName,
    u.wCName AS wUserName,
    -- For Silverlight Data Transfer
    (iou.wTotSetAmt * 0.0) AS wAgentSelfTotalAmount,
    'N' AS wSMSSelected,
    CAST(0 AS BIGINT) AS wCustomerRowID,
    --------------------------------
    uu.wCName AS wAuthCName,
    ISNULL(iouBH.wHasIOUBonusHold,'') AS wHasIOUBonusHold,
    c.wIDNo, iouPen.wOutstandAmt
FROM
	eIOUTran AS iou 
LEFT JOIN
	eIOUTran AS iouCS ON iou.wTranType IN ('SR','IR','CIR') AND iouCS.wTranType IN ('SO','IO','CIO') AND iou.wRefNo = iouCS.wRefNo
INNER JOIN
	mAgent AS a WITH (NOLOCK) ON iou.wAgentCodeIn=a.wAgentCodeIn
LEFT JOIN
	mAgent AS ag WITH (NOLOCK) ON iou.wGuarantorCodeIn = ag.wAgentCodeIn
LEFT JOIN
	mAgent AS aR WITH (NOLOCK) ON iou.wAgentCodeInRoll = aR.wAgentCodeIn
LEFT JOIN
	mUsr AS u WITH (NOLOCK) ON iou.wUpdBy = u.RowID
LEFT JOIN
	mUsr AS uu WITH (NOLOCK) ON iou.wAuthBy = uu.RowID
LEFT JOIN
	mCompany m WITH (NOLOCK) ON m.wCompNo = iou.wCompNo
LEFT JOIN
	cteCustomer c ON c.wAgentCodeIn = iou.wAgentCodeIn AND c.wCustCName = iou.wBorrower
LEFT JOIN
	cteIOUBonusHold iouBH ON iouBH.wIOURefNo = iou.wRefNo
LEFT JOIN
	cteIOUPenalty iouPen ON iouPen.wAgentCodeIn = (CASE WHEN isnull(iou.wAgentCodeInRoll,'')='' THEN iou.wAgentCodeIn ELSE iou.wAgentCodeInRoll END)
							And iouPen.wIOURid = iou.RowID