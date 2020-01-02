SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSettleTranByGuid_ForUpdate]
(
	@pGuid VARCHAR(30),
	@pIsTryRun VARCHAR(1)
)
AS
BEGIN
	SET NOCOUNT ON;
	
	IF (@pIsTryRun = 'N')
	BEGIN

		WITH cteAllBFTran AS
	     (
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
			wCommissionCutoff, wStatus, wPaidCompNo, wPaidDate, wPaidShift, wSettleLineGrp,
			wPaidBy, wPaidDt, wUpdBy, wUpdDt, wCurTotDrinkRemain, wCustomerRid, wRecBy,
			wRemark, wRemarkCancel, wDrinkToCashRate, wCurTotExp_Org, wCurTotExp_CardOrg, wCurTotExpFxRate,
			wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr,
			wGlobalPointFxRateToLocal, wCommissionCutoffHKD, wLocationGrp, wCentralUpdBy, wAuthBy, wIVRAuthBy, wIVRAuthDt, wGuid 
			FROM dbo.eSettleTran AS est
		  UNION ALL
		  SELECT RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, 
			wSettleType, wAgentCodeIn, wCurrCode, wC_Roll, wC_Comm, wC_Drink, 
			wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, 
			wCI_Roll, wCI_Comm, wCI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, 
			wPenalty, wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card,
			wDrinkToNextMonth, wDrinkToCash, wDrinkRemain, wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card, wCommission, 
			wCommissionCutoff, wStatus, wPaidCompNo, wPaidDate, wPaidShift, wSettleLineGrp,
			wPaidBy, wPaidDt, wUpdBy, wUpdDt, wCurTotDrinkRemain, wCustomerRid, wRecBy,
			wRemark, wRemarkCancel, wDrinkToCashRate, wCurTotExp_Org, wCurTotExp_CardOrg, wCurTotExpFxRate,
			wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr,
			wGlobalPointFxRateToLocal, wCommissionCutoffHKD, wLocationGrp, wCentralUpdBy, wAuthBy, wIVRAuthBy, wIVRAuthDt, wGuid 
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
			u.wCName AS wPaidByCName, u.wName as wPaidByEName,
			c.wCName AS wPaidCompCName, c.wEName as wPaidCompEName,
			a.wAgentCode, a.wCName AS wAgentCName, a.wEName as wAgentEName,
			st.wSettleLineGrp AS wLineGrp, a.wViewGrp, iou.wIOUAmt, a.wAgentCode_Display, 
			(CASE 
				WHEN st.wCustomerRid IS NULL THEN st.wRecBy
				ELSE cust.wCustCName
			END) AS wRecByCName, 
			st.wRemark, st.wRemarkCancel,
			st.wDrinkToCashRate, st.wCurTotExp_Org, st.wCurTotExp_CardOrg, st.wCurTotExpFxRate,
			st.wGlobalPoint_InHKD, st.wGlobalPointUse_InHKD, st.wGlobalPointUse_InForeignCurr,
			st.wGlobalPointFxRateToLocal, st.wCommissionCutoffHKD, 
			(CASE WHEN st.wCommissionCutoffHKD is not null THEN st.wCommissionCutoffHKD ELSE
				st.wCommissionCutoff * cu.wFxRate END) as wRealCommissionCutoffHKD,
			st.wLocationGrp,ml.wTitle AS wLocationName, ml.wCode as wLocationEName,
			st.wCentralUpdBy as wCentralUpdBy, cent.wCName as wCentralUpdbyCName,
			st.wAuthBy AS wAuthBy, auth.wCName AS wAuthByCName,
			st.wIVRAuthBy AS wIVRAuthBy, ivr.wCName as wIVRAuthByCName, st.wIVRAuthDt as wIVRAuthDt, st.wCustomerRid AS wCustomerRid,
			bfexp.wBFExpAmt,CONVERT(BIT, 0) AS wIsTryRun
		FROM
			cteAllSettleTran st
		LEFT JOIN
			dbo.mAgent a ON st.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN
			dbo.mUsr u ON st.wPaidBy = u.RowID
		LEFT JOIN
			dbo.mAgent ag ON st.wRecBy = ag.wAgentCodeIn
		LEFT JOIN
			(
			SELECT
				cait.wAgentCodeIn ,
				SUM(cait.wAmountHKD - cait.wTotSetAmtHKD) as wIOUAmt
			FROM  
				cteAllIOUTran cait
			WHERE cait.wTranType IN ('IO','SO','CIO','PO') and cait.wStatus ='O'
			GROUP BY
				cait.wAgentCodeIn
			) AS iou ON iou.wAgentCodeIn = st.wAgentCodeIn
		LEFT JOIN
			dbo.mCompany c ON st.wPaidCompNo = c.wCompNo
		LEFT JOIN 
			dbo.mCompany mc ON st.wCompNo = mc.wCompNo
		LEFT JOIN 
			dbo.mLookUp ml ON mc.wLocation = ml.wCode and ml.wType ='COUNTRY'
		LEFT JOIN
			(Select c.* from dbo.mCurrencyPeriod c
				Where c.wCurrCode+c.wToCurrCode+c.wYearMth
				In (select wCurrCode+wToCurrCode+max(wYearMth) as wYearMth From dbo.mCurrencyPeriod where wToCurrCode='HKD' 
					Group by wCurrCode, wToCurrCode)
			) as cu on cu.wCurrCode = st.wCurrCode And cu.wToCurrCode ='HKD'
		LEFT JOIN
			dbo.mUsr cent ON st.wCentralUpdBy = cent.RowID
		LEFT JOIN
			dbo.mUsr auth ON st.wAuthBy = auth.RowID
		LEFT JOIN
			dbo.mAgent ivr ON st.wIVRAuthBy = ivr.wAgentCodeIn
		LEFT JOIN
			dbo.mCustomer cust ON st.wCustomerRid = cust.RowID
		LEFT JOIN
			(SELECT 
				cteAllBFTran.wAgentCodeIn,
				SUM(cteAllBFTran.wInAmtHKD - cteAllBFTran.wTotSetAmtHKD) AS wBFExpAmt
			FROM cteAllBFTran
			WHERE
				cteAllBFTran.wItemGrp='BFEXP' and cteAllBFTran.wStatus='O'
			GROUP BY
				cteAllBFTran.wAgentCodeIn
		) AS bfexp ON bfexp.wAgentCodeIn =st.wAgentCodeIn
		  WHERE 
		  st.wGuid = @pGuid
		  and st.wStatus <> 'X'
	END
	ELSE IF (@pIsTryRun = 'Y')
	BEGIN

		WITH cteAllBFTran AS
	     (
		  SELECT wAgentCodeIn, wInAmtHKD, wTotSetAmtHKD, wItemGrp, wStatus FROM dbo.eBFTran AS ebt
		  UNION ALL
		  SELECT wAgentCodeIn, wInAmtHKD, wTotSetAmtHKD, wItemGrp, wStatus FROM arch.vwBFTran AS vbt
	     ),
		cteAllIOUTran AS (
		  SELECT wAgentCodeIn, wAmountHKD, wTotSetAmtHKD, wTranType, wStatus FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wAgentCodeIn, wAmountHKD, wTotSetAmtHKD, wTranType, wStatus FROM arch.vwIOUTran AS vit
		),
		cteAllSettleTran_TryRun AS (
		  SELECT
			 RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, wAgentCodeIn, wCurrCode, wC_Roll, wC_Comm, wC_Drink,
			 wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, wCI_Roll, wCI_Comm, wCI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wPenalty,
			 wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkToNextMonth, wDrinkToCash, wDrinkRemain, wExpRemain, wExpRemainFinal_Normal,
			 wExpRemainFinal_Card, wCommission, wCommissionCutoff, wStatus, wPaidCompNo, wPaidDate, wPaidShift, wPaidBy, wPaidDt, wUpdBy, wUpdDt, wSettleLineGrp,
			 wRemark, wRemarkCancel, wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr, wRecBy, wGlobalPointFxRateToLocal, wCommissionCutoffHKD,
			 wLocationGrp, wCentralUpdBy, wAuthBy, wIVRAuthBy, wIVRAuthDt, wCurTotDrinkRemain, wCustomerRid, wDrinkToCashRate, wCurTotExp_Org, wCurTotExp_CardOrg,
			 wCurTotExpFxRate, wGuid
		  FROM dbo.eSettleTran_TryRun AS esttr
		  UNION ALL
		  SELECT
			 RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, wAgentCodeIn, wCurrCode, wC_Roll, wC_Comm, wC_Drink,
			 wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, wCI_Roll, wCI_Comm, wCI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wPenalty,
			 wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkToNextMonth, wDrinkToCash, wDrinkRemain, wExpRemain, wExpRemainFinal_Normal,
			 wExpRemainFinal_Card, wCommission, wCommissionCutoff, wStatus, wPaidCompNo, wPaidDate, wPaidShift, wPaidBy, wPaidDt, wUpdBy, wUpdDt, wSettleLineGrp,
			 wRemark, wRemarkCancel, wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr, wRecBy, wGlobalPointFxRateToLocal, wCommissionCutoffHKD,
			 wLocationGrp, wCentralUpdBy, wAuthBy, wIVRAuthBy, wIVRAuthDt, wCurTotDrinkRemain, wCustomerRid, wDrinkToCashRate, wCurTotExp_Org, wCurTotExp_CardOrg,
			 wCurTotExpFxRate, wGuid
		  FROM arch.vwSettleTran_TryRun AS vsttr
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
			u.wCName AS wPaidByCName, u.wName as wPaidByEName,
			c.wCName AS wPaidCompCName, c.wEName as wPaidCompEName,
			a.wAgentCode, a.wCName AS wAgentCName, a.wEName as wAgentEName,
			st.wSettleLineGrp AS wLineGrp, a.wViewGrp, iou.wIOUAmt, a.wAgentCode_Display, 
			(CASE 
				WHEN st.wCustomerRid IS NULL THEN st.wRecBy
				ELSE cust.wCustCName
			END) AS wRecByCName, 
			st.wRemark, st.wRemarkCancel,
			st.wDrinkToCashRate, st.wCurTotExp_Org, st.wCurTotExp_CardOrg, st.wCurTotExpFxRate,
			st.wGlobalPoint_InHKD, st.wGlobalPointUse_InHKD, st.wGlobalPointUse_InForeignCurr,
			st.wGlobalPointFxRateToLocal, st.wCommissionCutoffHKD, 
			(CASE WHEN st.wCommissionCutoffHKD is not null THEN st.wCommissionCutoffHKD ELSE
				st.wCommissionCutoff * cu.wFxRate END) as wRealCommissionCutoffHKD,
			st.wLocationGrp,ml.wTitle AS wLocationName, ml.wCode as wLocationEName,
			st.wCentralUpdBy as wCentralUpdBy, cent.wCName as wCentralUpdbyCName,
			st.wAuthBy AS wAuthBy, auth.wCName AS wAuthByCName,
			st.wIVRAuthBy AS wIVRAuthBy, ivr.wCName as wIVRAuthByCName, st.wIVRAuthDt as wIVRAuthDt, st.wCustomerRid AS wCustomerRid,
			bfexp.wBFExpAmt,CONVERT(BIT, 0) AS wIsTryRun
		FROM
			cteAllSettleTran_TryRun st
		LEFT JOIN
			dbo.mAgent a ON st.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN
			dbo.mUsr u ON st.wPaidBy = u.RowID
		LEFT JOIN
			dbo.mAgent ag ON st.wRecBy = ag.wAgentCodeIn
		LEFT JOIN
			(
			SELECT
				cait.wAgentCodeIn ,
				SUM(cait.wAmountHKD - cait.wTotSetAmtHKD) as wIOUAmt
			FROM  
				cteAllIOUTran cait
			WHERE cait.wTranType IN ('IO','SO','CIO','PO') and cait.wStatus ='O'
			GROUP BY
				cait.wAgentCodeIn
			) AS iou ON iou.wAgentCodeIn = st.wAgentCodeIn
		LEFT JOIN
			dbo.mCompany c ON st.wPaidCompNo = c.wCompNo
		LEFT JOIN 
			dbo.mCompany mc ON st.wCompNo = mc.wCompNo
		LEFT JOIN 
			dbo.mLookUp ml ON mc.wLocation = ml.wCode and ml.wType ='COUNTRY'
		LEFT JOIN
			(Select c.* from dbo.mCurrencyPeriod c
				Where c.wCurrCode+c.wToCurrCode+c.wYearMth
				In (select wCurrCode+wToCurrCode+max(wYearMth) as wYearMth From dbo.mCurrencyPeriod where wToCurrCode='HKD' 
					Group by wCurrCode, wToCurrCode)
			) as cu on cu.wCurrCode = st.wCurrCode And cu.wToCurrCode ='HKD'
		LEFT JOIN
			dbo.mUsr cent ON st.wCentralUpdBy = cent.RowID
		LEFT JOIN
			dbo.mUsr auth ON st.wAuthBy = auth.RowID
		LEFT JOIN
			dbo.mAgent ivr ON st.wIVRAuthBy = ivr.wAgentCodeIn
		LEFT JOIN
			dbo.mCustomer cust ON st.wCustomerRid = cust.RowID
		LEFT JOIN
			(SELECT 
				cteAllBFTran.wAgentCodeIn,
				SUM(cteAllBFTran.wInAmtHKD - cteAllBFTran.wTotSetAmtHKD) AS wBFExpAmt
			FROM cteAllBFTran
			WHERE
				cteAllBFTran.wItemGrp='BFEXP' and cteAllBFTran.wStatus='O'
			GROUP BY
				cteAllBFTran.wAgentCodeIn
		) AS bfexp ON bfexp.wAgentCodeIn =st.wAgentCodeIn
		  WHERE 
		  st.wGuid = @pGuid
		  and st.wStatus <> 'X'
	END
END
GO
