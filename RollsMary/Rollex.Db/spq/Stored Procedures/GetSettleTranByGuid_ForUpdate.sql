create PROCEDURE [spq].[GetSettleTranByGuid_ForUpdate]
(
	@pGuid VARCHAR(30),
	@pIsTryRun VARCHAR(1)
)
AS
BEGIN
	SET NOCOUNT ON;
	
	IF (@pIsTryRun = 'N')
	BEGIN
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
			st.wDrinkToCashRate, wCurTotExp_Org, wCurTotExp_CardOrg, wCurTotExpFxRate,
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
			eSettleTran st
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
				eIOUTran 
			WHERE wTranType IN ('IO','SO','CIO') and wStatus ='O'
			GROUP BY
				wAgentCodeIn
			) AS iou ON iou.wAgentCodeIn = st.wAgentCodeIn
		LEFT JOIN
			mCompany c ON st.wPaidCompNo = c.wCompNo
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
			FROM eBFTran 
			WHERE
				wItemGrp='BFEXP' and wStatus='O'
			GROUP BY
				wAgentCodeIn
		) AS bfexp ON bfexp.wAgentCodeIn =st.wAgentCodeIn
		  WHERE 
		  st.wGuid = @pGuid
		  and st.wStatus <> 'X'
	END
	ELSE IF (@pIsTryRun = 'Y')
	BEGIN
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
			st.wDrinkToCashRate, wCurTotExp_Org, wCurTotExp_CardOrg, wCurTotExpFxRate,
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
			eSettleTran_TryRun st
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
				eIOUTran 
			WHERE wTranType IN ('IO','SO','CIO') and wStatus ='O'
			GROUP BY
				wAgentCodeIn
			) AS iou ON iou.wAgentCodeIn = st.wAgentCodeIn
		LEFT JOIN
			mCompany c ON st.wPaidCompNo = c.wCompNo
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
			FROM eBFTran 
			WHERE
				wItemGrp='BFEXP' and wStatus='O'
			GROUP BY
				wAgentCodeIn
		) AS bfexp ON bfexp.wAgentCodeIn =st.wAgentCodeIn
		  WHERE 
		  st.wGuid = @pGuid
		  and st.wStatus <> 'X'
	END
END