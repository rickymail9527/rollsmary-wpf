SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSSettleTranByGuid]
(
/*綜合出佣SMS*/
	@pGuid VARCHAR(30)
)
AS
BEGIN
	SET NOCOUNT ON;
	
	    WITH cteAllBFTran AS (
		  SELECT wAgentCodeIn, wInAmtHKD, wTotSetAmtHKD, wItemGrp, wStatus FROM dbo.eBFTran AS ebt
		  UNION ALL
		  SELECT wAgentCodeIn, wInAmtHKD, wTotSetAmtHKD, wItemGrp, wStatus FROM arch.vwBFTran AS vbt
	    ),
	    cteAllIOUTran AS (
		  SELECT wAgentCodeIn, wAmountHKD, wTotSetAmtHKD, wTranType, wStatus FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wAgentCodeIn, wAmountHKD, wTotSetAmtHKD, wTranType, wStatus FROM arch.vwIOUTran AS vit
		),
		cteAllSettleTran AS (
			SELECT RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, 
			wSettleType, wAgentCodeIn, wCurrCode, wC_Roll, wC_Comm, wC_Drink, 
			wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, 
			wCI_Roll, wCI_Comm, wCI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, 
			wPenalty, wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card,
			wDrinkToNextMonth, wDrinkToCash, wDrinkRemain, wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card, wCommission, 
			wCommissionCutoff, wStatus, wPaidCompNo, wPaidDate, wPaidShift, 
			wPaidBy, wPaidDt, wUpdBy, wUpdDt, wSettleLineGrp, wCurTotDrinkRemain,
			wCustomerRid, wRecBy, wRemark, wRemarkCancel, wGuid,
			wDrinkToCashRate, wCurTotExp_Org, wCurTotExp_CardOrg, wCurTotExpFxRate,
			wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr,
			wGlobalPointFxRateToLocal, wCommissionCutoffHKD, wLocationGrp, wCentralUpdBy, wAuthBy, wIVRAuthBy, wIVRAuthDt 
			FROM dbo.eSettleTran AS est
			UNION ALL
			SELECT RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, 
			wSettleType, wAgentCodeIn, wCurrCode, wC_Roll, wC_Comm, wC_Drink, 
			wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, 
			wCI_Roll, wCI_Comm, wCI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, 
			wPenalty, wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card,
			wDrinkToNextMonth, wDrinkToCash, wDrinkRemain, wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card, wCommission, 
			wCommissionCutoff, wStatus, wPaidCompNo, wPaidDate, wPaidShift, 
			wPaidBy, wPaidDt, wUpdBy, wUpdDt, wSettleLineGrp, wCurTotDrinkRemain,
			wCustomerRid, wRecBy, wRemark, wRemarkCancel, wGuid,
			wDrinkToCashRate, wCurTotExp_Org, wCurTotExp_CardOrg, wCurTotExpFxRate,
			wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr,
			wGlobalPointFxRateToLocal, wCommissionCutoffHKD, wLocationGrp, wCentralUpdBy, wAuthBy, wIVRAuthBy, wIVRAuthDt
			FROM arch.vwSettleTran AS vst
		)
		SELECT
			st.RowID, st.wCompNo, st.wCageCodeIn, st.wSettleTranNo, st.wYearMth, st.wDate, st.wCurDateTime, st.wShift, 
			st.wSettleType, st.wAgentCodeIn, st.wCurrCode, st.wC_Roll, st.wC_Comm, st.wC_Drink, 
			st.wS_Roll, st.wS_Comm, st.wS_Drink, st.wI_Roll, st.wI_Comm, st.wI_Drink, 
			st.wCI_Roll, st.wCI_Comm, st.wCI_Drink, st.wBFDrink, st.wBFDrinkDeduct, st.wBFExp, st.wBFExpDeduct, 
			st.wPenalty, st.wPenaltyDeduct, st.wCurTotComm, st.wCurTotDrink, st.wCurTotExp, st.wCurTotExp_Card,
			st.wDrinkToNextMonth, st.wDrinkToCash, st.wDrinkRemain, st.wExpRemain, st.wExpRemainFinal_Normal, st.wExpRemainFinal_Card, st.wCommission, 
			st.wCommissionCutoff, st.wStatus, st.wPaidCompNo, st.wPaidDate, st.wPaidShift, 
			st.wPaidBy, st.wPaidDt, st.wUpdBy, st.wUpdDt, st.wSettleLineGrp, st.wCurTotDrinkRemain, 
			u.wCName AS wPaidByCName, u.wName as wPaidByEName, u.wUsrId AS wPaidByUsrId,
			--c.wCName AS wPaidCompCName, c.wEName as wPaidCompEName,
			mclg.wLineGrpCompCName AS wPaidCompCName, mclg.wLineGrpCompEName AS wPaidCompEName,
			a.wAgentCode, a.wCName AS wAgentCName, a.wEName as wAgentEName,
			st.wSettleLineGrp AS wLineGrp, a.wViewGrp, iou.wIOUAmt, a.wAgentCode_Display, 
			(CASE 
				WHEN st.wCustomerRid IS NULL THEN st.wRecBy
				ELSE cust.wCustCName
			END) AS wRecByCName, 
			st.wRemark, st.wRemarkCancel,
			st.wDrinkToCashRate, wCurTotExp_Org, wCurTotExp_CardOrg, wCurTotExpFxRate,
			st.wGlobalPoint_InHKD, st.wGlobalPointUse_InHKD, st.wGlobalPointUse_InForeignCurr,
			st.wGlobalPointFxRateToLocal, st.wCommissionCutoffHKD, 
			(CASE WHEN st.wCommissionCutoffHKD is not null THEN st.wCommissionCutoffHKD ELSE
				st.wCommissionCutoff * cu.wFxRate END) as wRealCommissionCutoffHKD,
			st.wLocationGrp,ml.wTitle AS wLocationName, ml.wCode as wLocationEName,
			st.wCentralUpdBy as wCentralUpdBy, cent.wCName as wCentralUpdbyCName,
			st.wAuthBy AS wAuthBy, auth.wCName AS wAuthByCName,auth.wUsrId AS wAuthByUsrId,
			st.wIVRAuthBy AS wIVRAuthBy, ivr.wCName as wIVRAuthByCName, st.wIVRAuthDt as wIVRAuthDt, st.wCustomerRid AS wCustomerRid,
			bfexp.wBFExpAmt,CONVERT(BIT, 0) AS wIsTryRun
		FROM
			cteAllSettleTran st
		LEFT JOIN
			mAgent a ON st.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN
			mUsr u ON st.wPaidBy = u.RowID
		LEFT JOIN
			mAgent ag ON st.wRecBy = ag.wAgentCodeIn
		LEFT JOIN
			(
			SELECT
				wAgentCodeIn ,
				SUM(wAmountHKD - wTotSetAmtHKD) as wIOUAmt
			FROM  
				cteAllIOUTran 
			WHERE wTranType IN ('IO','SO','CIO','PO') and wStatus ='O'
			GROUP BY
				wAgentCodeIn
			) AS iou ON iou.wAgentCodeIn = st.wAgentCodeIn
		LEFT JOIN
			mCompany c ON st.wPaidCompNo = c.wCompNo
		LEFT JOIN 
			dbo.mCompanyLineGrp mclg ON st.wPaidCompNo = mclg.wCompNo AND mclg.wLineGrp = '' AND mclg.wExpireYearMth = ''
		LEFT JOIN 
			mCompany mc ON st.wCompNo = mc.wCompNo
		LEFT JOIN 
			mLookup ml ON mc.wLocation = ml.wCode and ml.wType ='COUNTRY'
		LEFT JOIN
			(Select c.* from mCurrencyPeriod c
				Where c.wCurrCode+c.wToCurrCode+c.wYearMth
				In (select wCurrCode+wToCurrCode+max(wYearMth) as wYearMth From mCurrencyPeriod where wToCurrCode='HKD' 
					Group by wCurrCode, wToCurrCode)
			) as cu on cu.wCurrCode = st.wCurrCode And cu.wToCurrCode ='HKD'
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
			FROM cteAllBFTran 
			WHERE
				wItemGrp='BFEXP' and wStatus='O'
			GROUP BY
				wAgentCodeIn
		) AS bfexp ON bfexp.wAgentCodeIn =st.wAgentCodeIn
		  WHERE 
		  st.wGuid = @pGuid
END
GO
