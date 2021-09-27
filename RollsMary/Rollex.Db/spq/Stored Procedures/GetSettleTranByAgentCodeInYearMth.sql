CREATE PROCEDURE [spq].[GetSettleTranByAgentCodeInYearMth]
	@pAgentCodeIn		VARCHAR(14),
	@pYearMth			VARCHAR(6)
AS
BEGIN
	SET NOCOUNT ON;
	WITH cteData AS
	(
		SELECT   st.RowID, st.wCompNo, st.wCageCodeIn, st.wSettleTranNo, st.wYearMth, st.wDate, st.wCurDateTime, st.wShift, 
                st.wSettleType, st.wAgentCodeIn, st.wCurrCode, st.wC_Roll, st.wC_Comm, st.wC_Drink, st.wS_Roll, st.wS_Comm, 
                st.wS_Drink, st.wI_Roll, st.wI_Comm, st.wI_Drink, st.wCI_Roll, st.wCI_Comm, st.wCI_Drink, st.wBFDrink, 
                st.wBFDrinkDeduct, st.wBFExp, st.wBFExpDeduct, st.wPenalty, st.wPenaltyDeduct, st.wCurTotComm, st.wCurTotDrink, 
                st.wCurTotExp, st.wCurTotExp_Card, st.wDrinkToNextMonth, st.wDrinkToCash, st.wDrinkRemain, st.wExpRemain, 
                st.wExpRemainFinal_Normal, st.wExpRemainFinal_Card, st.wCommission, st.wCommissionCutoff, st.wStatus, 
                st.wPaidCompNo, st.wPaidDate, st.wPaidShift, st.wPaidBy, st.wPaidDt, st.wUpdBy, st.wUpdDt, st.wSettleLineGrp, 
                st.wCurTotDrinkRemain, u.wCName AS wPaidByCName, u.wName AS wPaidByEName, 
                c.wCName AS wPaidCompCName, c.wEName AS wPaidCompEName, a.wAgentCode, a.wCName AS wAgentCName, 
                a.wEName AS wAgentEName, st.wSettleLineGrp AS wLineGrp, a.wViewGrp, iou.wIOUAmt, a.wAgentCode_Display, 
                (CASE WHEN st.wCustomerRid IS NULL THEN st.wRecBy ELSE cust.wCustCName END) AS wRecByCName, st.wRemark, 
                st.wRemarkCancel, st.wDrinkToCashRate, st.wCurTotExp_Org, st.wCurTotExp_CardOrg, st.wCurTotExpFxRate, 
                st.wGlobalPoint_InHKD, st.wGlobalPointUse_InHKD, st.wGlobalPointUse_InForeignCurr, st.wGlobalPointFxRateToLocal, 
                st.wCommissionCutoffHKD, (CASE WHEN st.wCommissionCutoffHKD IS NOT NULL 
                THEN st.wCommissionCutoffHKD ELSE st.wCommissionCutoff * cu.wFxRate END) AS wRealCommissionCutoffHKD, 
                st.wLocationGrp, ml.wTitle AS wLocationName, ml.wCode AS wLocationEName, st.wCentralUpdBy, 
                cent.wCName AS wCentralUpdbyCName, st.wAuthBy, auth.wCName AS wAuthByCName, st.wIVRAuthBy, 
                ivr.wCName AS wIVRAuthByCName, st.wIVRAuthDt, st.wCustomerRid, bfexp.wBFExpAmt
	FROM      dbo.eSettleTran AS st LEFT OUTER JOIN
                dbo.mAgent AS a ON st.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN
                dbo.mUsr AS u ON st.wPaidBy = u.RowID LEFT OUTER JOIN
                dbo.mAgent AS ag ON st.wRecBy = ag.wAgentCodeIn LEFT OUTER JOIN
                    (SELECT   wAgentCodeIn, SUM(wAmountHKD - wTotSetAmtHKD) AS wIOUAmt
                     FROM      dbo.eIOUTran
                     WHERE   (wTranType IN ('IO', 'SO', 'CIO')) AND (wStatus = 'O')
                     GROUP BY wAgentCodeIn) AS iou ON iou.wAgentCodeIn = st.wAgentCodeIn LEFT OUTER JOIN
                dbo.mCompany AS c ON st.wPaidCompNo = c.wCompNo LEFT OUTER JOIN
                dbo.mCompany AS mc ON st.wCompNo = mc.wCompNo LEFT OUTER JOIN
                dbo.mLookUp AS ml ON mc.wLocation = ml.wCode AND ml.wType = 'COUNTRY' LEFT OUTER JOIN
                    (SELECT   RowID, wCompNo, wCageCodeIn, wCurrCode, wPeriodCodeIn, wFxRate, wFxRateDivide, wToCurrCode, 
                                     wYearMth, wUpdBy, wUpdDt, wType, wDate
                     FROM      dbo.mCurrencyPeriod AS c
                     WHERE   ((wCurrCode + wToCurrCode + wYearMth) IN
                                         (SELECT   wCurrCode + wToCurrCode + MAX(wYearMth) AS wYearMth
                                          FROM      dbo.mCurrencyPeriod
                                          WHERE   (wToCurrCode = 'HKD')
                                          GROUP BY wCurrCode, wToCurrCode))) AS cu ON cu.wCurrCode = st.wCurrCode AND 
                cu.wToCurrCode = 'HKD' LEFT OUTER JOIN
                dbo.mUsr AS cent ON st.wCentralUpdBy = cent.RowID LEFT OUTER JOIN
                dbo.mUsr AS auth ON st.wAuthBy = auth.RowID LEFT OUTER JOIN
                dbo.mAgent AS ivr ON st.wIVRAuthBy = ivr.wAgentCodeIn LEFT OUTER JOIN
                dbo.mCustomer AS cust ON st.wCustomerRid = cust.RowID LEFT OUTER JOIN
                    (SELECT   wAgentCodeIn, SUM(wInAmtHKD - wTotSetAmtHKD) AS wBFExpAmt
                     FROM      dbo.eBFTran
                     WHERE   (wItemGrp = 'BFEXP') AND (wStatus = 'O')
                     GROUP BY wAgentCodeIn) AS bfexp ON bfexp.wAgentCodeIn = st.wAgentCodeIn
	)
	SELECT * FROM cteData 
	WHERE wAgentCodeIn = @pAgentCodeIn AND
		  wYearMth = @pYearMth
END
