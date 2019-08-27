SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE VIEW [dbo].[vwSettleTran] 
AS
SELECT
	st.RowID, st.wCompNo, st.wCageCodeIn, st.wSettleTranNo, st.wYearMth, st.wDate, st.wCurDateTime, st.wShift, 
	st.wSettleType, st.wAgentCodeIn, st.wCurrCode, st.wC_Roll, st.wC_Comm, st.wC_Drink, 
	st.wS_Roll, st.wS_Comm, st.wS_Drink, st.wI_Roll, st.wI_Comm, st.wI_Drink, 
	st.wCI_Roll, st.wCI_Comm, st.wCI_Drink, st.wBFDrink, st.wBFDrinkDeduct, st.wBFExp, st.wBFExpDeduct, 
	st.wPenalty, st.wPenaltyDeduct, st.wCurTotComm, st.wCurTotDrink, st.wCurTotExp, st.wCurTotExp_Card,
	st.wDrinkToNextMonth, st.wDrinkToCash, st.wDrinkRemain, st.wExpRemain, st.wExpRemainFinal_Normal, st.wExpRemainFinal_Card, st.wCommission, 
	st.wCommissionCutoff, st.wStatus, st.wPaidCompNo, st.wPaidDate, st.wPaidShift, 
	st.wPaidBy, st.wPaidDt, st.wUpdBy, st.wUpdDt, st.wSettleLineGrp, st.wCurTotDrinkRemain, 
    u.wCName AS wPaidByCName, u.wName AS wPaidByEName,
    c.wCName AS wPaidCompCName, c.wEName AS wPaidCompEName,
    a.wAgentCode, a.wCName AS wAgentCName, a.wEName AS wAgentEName,
    st.wSettleLineGrp AS wLineGrp, a.wViewGrp, iou.wIOUAmt, a.wAgentCode_Display, 
	(CASE 
		WHEN st.wCustomerRid IS NULL THEN st.wRecBy
		ELSE cust.wCustCName
	END) AS wRecByCName, 
	st.wRemark, st.wRemarkCancel,
	st.wDrinkToCashRate, wCurTotExp_Org, wCurTotExp_CardOrg, wCurTotExpFxRate,
	st.wGlobalPoint_InHKD, st.wGlobalPointUse_InHKD, st.wGlobalPointUse_InForeignCurr,
	st.wGlobalPointFxRateToLocal, st.wCommissionCutoffHKD, 
	(CASE WHEN st.wCommissionCutoffHKD IS NOT NULL THEN st.wCommissionCutoffHKD ELSE
		st.wCommissionCutoff * cu.wFxRate END) AS wRealCommissionCutoffHKD,
	st.wLocationGrp,ml.wTitle AS wLocationName, ml.wCode AS wLocationEName,
	st.wCentralUpdBy AS wCentralUpdBy, cent.wCName AS wCentralUpdbyCName,
	st.wAuthBy AS wAuthBy, auth.wCName AS wAuthByCName,
	st.wIVRAuthBy AS wIVRAuthBy, ivr.wCName AS wIVRAuthByCName, st.wIVRAuthDt AS wIVRAuthDt, st.wCustomerRid AS wCustomerRid,
	bfexp.wBFExpAmt
FROM
	eSettleTran st
LEFT JOIN
	mAgent a ON st.wAgentCodeIn = a.wAgentCodeIn
LEFT JOIN
	mUsr u ON st.wPaidBy = u.RowID
LEFT JOIN
	mAgent ag ON st.wRecBy = ag.wAgentCodeIn
LEFT JOIN
	(
    --SELECT
    --	wAgentCodeIn,
    --    SUM(CASE WHEN wTranType IN ('IO','SO','CIO') THEN 1 ELSE -1 END * wAmount) AS wIOUAmt
    --FROM
    --	eIOUTran
    --GROUP BY
    --	wAgentCodeIn
	SELECT
		wAgentCodeIn ,
		SUM(wAmountHKD - wTotSetAmtHKD) AS wIOUAmt
	FROM  
		eIOUTran 
	WHERE wTranType IN ('IO','SO','CIO','PO') AND wStatus ='O'
	GROUP BY
		wAgentCodeIn
    ) AS iou ON iou.wAgentCodeIn = st.wAgentCodeIn
LEFT JOIN
	mCompany c ON st.wPaidCompNo = c.wCompNo
LEFT JOIN 
	mCompany mc ON st.wCompNo = mc.wCompNo
LEFT JOIN 
	mLookup ml ON mc.wLocation = ml.wCode AND ml.wType ='COUNTRY'
LEFT JOIN
	(SELECT c.* FROM mCurrencyPeriod c
		WHERE c.wCurrCode+c.wToCurrCode+c.wYearMth
		IN (SELECT wCurrCode+wToCurrCode+MAX(wYearMth) AS wYearMth FROM mCurrencyPeriod WHERE wToCurrCode='HKD' 
			GROUP BY wCurrCode, wToCurrCode)
	) AS cu ON cu.wCurrCode = st.wCurrCode AND cu.wToCurrCode ='HKD'
LEFT JOIN
	mUsr cent ON st.wCentralUpdBy = cent.RowID
LEFT JOIN
	mUsr auth ON st.wAuthBy = auth.RowID
LEFT JOIN
	mAgent ivr ON st.wIVRAuthBy = ivr.wAgentCodeIn
LEFT JOIN
	mCustomer cust ON st.wCustomerRid = cust.RowID
LEFT JOIN
	(SELECT 
		wAgentCodeIn,
		SUM(wInAmtHKD - wTotSetAmtHKD) AS wBFExpAmt
	FROM eBFTran 
	WHERE
		wItemGrp='BFEXP' AND wStatus='O'
	GROUP BY
		wAgentCodeIn
	) AS bfexp ON bfexp.wAgentCodeIn =st.wAgentCodeIn
WHERE st.wGuid IS NULL

--WHERE 
--	((st.wSettleLineGrp ='' And st.wYearMth >='201401') Or st.wSettleLineGrp!='')



























GO
