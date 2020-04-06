SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSettleTranInstantBySettleTranNo]
	@pSettleTranNo varchar(14)
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteAllIOUTran AS (
		  SELECT eit.RowID, eit.wAgentCodeIn, eit.wTranType, eit.wAmount FROM dbo.eIOUTran AS eit WITH (nolock)
		  UNION ALL
		  SELECT vit.RowID, vit.wAgentCodeIn, vit.wTranType, vit.wAmount FROM arch.vwIOUTran AS vit WITH (nolock)
	),
	cteAllSettleTranInstant AS (
		SELECT esti.RowID, esti.wCompNo, esti.wCageCodeIn, esti.wSettleTranNo, esti.wYearMth, esti.wDate, esti.wCurDateTime, esti.wShift, esti.wSettleType, esti.wAgentCodeIn,
		esti.wCurrCode,esti.wFxRate, esti.wC_Roll, esti.wC_Comm, esti.wC_Drink, esti.wS_Roll, esti.wS_Comm, esti.wS_Drink, esti.wI_Roll, esti.wI_Comm, esti.wI_Drink, esti.wCI_Roll, 
		esti.wCI_Comm, esti.wCI_Drink, esti.wBFDrink, esti.wBFDrinkDeduct, esti.wBFExp, esti.wBFExpDeduct, esti.wPenalty, esti.wPenaltyDeduct, esti.wCurTotComm, esti.wCurTotDrink, 
		esti.wCurTotExp, esti.wCurTotExp_Card, esti.wDrinkToNextMonth, esti.wDrinkToCash, esti.wDrinkRemain, esti.wExpRemain, esti.wCommission, esti.wCommissionCutoff, 
		esti.wSettleCurrCode, esti.wSettleFxRate, esti.wSettleCommissionCutoff, esti.wPaidAtMacau, esti.wType, esti.wStatus, esti.wPaidCompNo, esti.wVoidDate, esti.wPaidDate,
		esti.wVoidShift, esti.wPaidShift, esti.wVoidUpdBy, esti.wPaidBy, esti.wVoidUpdDt, esti.wPaidDt, esti.wUpdBy, esti.wUpdDt, esti.wSettleLineGrp, esti.wVoidCompNo, esti.wVoidDateTime,
		esti.wRefSettleTranNo, esti.wToAgentCodeIn, esti.wCustomerRid, esti.wRemark, esti.wRemarkCancel, esti.wCommissionCutoffHKD, esti.wEliteMember 
		FROM dbo.eSettleTranInstant AS esti WITH (nolock)
		UNION ALL
		SELECT vsti.RowID, vsti.wCompNo, vsti.wCageCodeIn, vsti.wSettleTranNo, vsti.wYearMth, vsti.wDate, vsti.wCurDateTime, vsti.wShift, vsti.wSettleType, vsti.wAgentCodeIn,
		vsti.wCurrCode,vsti.wFxRate, vsti.wC_Roll, vsti.wC_Comm, vsti.wC_Drink, vsti.wS_Roll, vsti.wS_Comm, vsti.wS_Drink, vsti.wI_Roll, vsti.wI_Comm, vsti.wI_Drink, vsti.wCI_Roll, 
		vsti.wCI_Comm, vsti.wCI_Drink, vsti.wBFDrink, vsti.wBFDrinkDeduct, vsti.wBFExp, vsti.wBFExpDeduct, vsti.wPenalty, vsti.wPenaltyDeduct, vsti.wCurTotComm, vsti.wCurTotDrink, 
		vsti.wCurTotExp, vsti.wCurTotExp_Card, vsti.wDrinkToNextMonth, vsti.wDrinkToCash, vsti.wDrinkRemain, vsti.wExpRemain, vsti.wCommission, vsti.wCommissionCutoff, 
		vsti.wSettleCurrCode, vsti.wSettleFxRate, vsti.wSettleCommissionCutoff, vsti.wPaidAtMacau, vsti.wType, vsti.wStatus, vsti.wPaidCompNo, vsti.wVoidDate, vsti.wPaidDate,
		vsti.wVoidShift, vsti.wPaidShift, vsti.wVoidUpdBy, vsti.wPaidBy, vsti.wVoidUpdDt, vsti.wPaidDt, vsti.wUpdBy, vsti.wUpdDt, vsti.wSettleLineGrp, vsti.wVoidCompNo, vsti.wVoidDateTime,
		vsti.wRefSettleTranNo, vsti.wToAgentCodeIn, vsti.wCustomerRid, vsti.wRemark, vsti.wRemarkCancel, vsti.wCommissionCutoffHKD, vsti.wEliteMember  
		FROM arch.vwSettleTranInstant AS vsti WITH (nolock)
	),
	cteAllSettleTran AS (
		 SELECT wYearMth, wAgentCodeIn FROM dbo.eSettleTran AS est
		 UNION ALL
		 SELECT wYearMth, wAgentCodeIn FROM arch.vwSettleTran AS vst
	),
	cteData 
		AS(
			SELECT
				st.RowID, st.wCompNo, st.wCageCodeIn, st.wSettleTranNo, st.wYearMth, st.wDate, st.wCurDateTime, st.wShift, 
				st.wSettleType, st.wAgentCodeIn, st.wCurrCode,st.wFxRate, st.wC_Roll, st.wC_Comm, st.wC_Drink, 
				st.wS_Roll, st.wS_Comm, st.wS_Drink, st.wI_Roll, st.wI_Comm, st.wI_Drink, 
				st.wCI_Roll, st.wCI_Comm, st.wCI_Drink, st.wBFDrink, st.wBFDrinkDeduct, st.wBFExp, st.wBFExpDeduct, 
				st.wPenalty, st.wPenaltyDeduct, st.wCurTotComm, st.wCurTotDrink, st.wCurTotExp, st.wCurTotExp_Card,
				st.wDrinkToNextMonth, st.wDrinkToCash, st.wDrinkRemain, st.wExpRemain, st.wCommission, st.wCommissionCutoff, 
				st.wSettleCurrCode, st.wSettleFxRate, st.wSettleCommissionCutoff, st.wPaidAtMacau,
				(case when st.wType='VOID' then 'X' else st.wStatus end) as wStatus, 
				st.wPaidCompNo, 
				(case when st.wType='VOID' then st.wVoidDate  else st.wPaidDate end) as wPaidDate, 
				(case when st.wType='VOID' then st.wVoidShift else st.wPaidShift end) as wPaidShift, 
				(case when st.wType='VOID' then st.wVoidUpdBy else st.wPaidBy end) as wPaidBy, 
				(case when st.wType='VOID' then st.wVoidUpdDt else st.wPaidDt end) as wPaidDt, 
				st.wUpdBy, 
				st.wUpdDt, 
				st.wSettleLineGrp,
				(case when st.wType='VOID' then vu.wCName else u.wCName end) AS wPaidByCName,
				(case when st.wType='VOID' then v.wCName else c.wCName end)  AS wPaidCompCName,
				a.wAgentCode, a.wCName AS wAgentCName,
				st.wSettleLineGrp AS wLineGrp,
				a.wViewGrp,
				iou.wIOUAmt, a.wAgentCode_Display,
				st.wVoidCompNo ,
				v.wCName as wVoidCompCName,
				st.wVoidDate,
				st.wVoidDateTime ,
				st.wVoidShift,
				st.wVoidUpdBy,
				vu.wCName as wVoidByCName,
				st.wVoidUpdDt,
				st.wType,
				st.wRefSettleTranNo,
				st.wToAgentCodeIn,
				b.wAgentCode as wToAgentCode, b.wCName AS wToAgentCName	,
				(case when isnull(mthend.wCount,0)>=1 then 1 else 0 end) as wIsRunMonthEnd,
				-- Test
				-- '201301' as wLastCompShiftYearMth
				cast(lstP.wLastCompShiftYearMth AS VARCHAR(6)) as wLastCompShiftYearMth,
				c1.wLocationGrp AS wCompLocationGrp,
				st.wCustomerRid AS wCustomerRid,
				cust.wCustCName AS wRecByCName,
				st.wRemark AS wRemark,
				a.wEName as wAgentEName,
				ml.wTitle AS wLocationName,
				ml.wCode as wLocationEName,
				u.wName as wPaidByEName,
				c.wEName as wPaidCompEName,
				st.wRemarkCancel,
				st.wCommissionCutoffHKD
				,isnull(st.wEliteMember,'') as wEliteMember
				,mm.wEliteMemberName
			FROM
				cteAllSettleTranInstant st
			LEFT JOIN
				dbo.mAgent a ON st.wAgentCodeIn = a.wAgentCodeIn
			LEFT JOIN
				dbo.mAgent b ON st.wToAgentCodeIn = b.wAgentCodeIn
			LEFT JOIN
				dbo.mUsr u ON st.wPaidBy = u.RowID
			LEFT JOIN
				dbo.mUsr vu ON st.wVoidUpdBy = vu.RowID
			LEFT JOIN
				(
				SELECT
    				cait.wAgentCodeIn,
					SUM(CASE WHEN cait.wTranType IN ('IO','SO','CIO','PO') THEN 1 ELSE -1 END * cait.wAmount) AS wIOUAmt
				FROM
    				cteAllIOUTran cait
				GROUP BY
    				cait.wAgentCodeIn
				) AS iou ON iou.wAgentCodeIn = st.wAgentCodeIn
			LEFT JOIN
				dbo.mCompany c ON st.wPaidCompNo = c.wCompNo
			LEFT JOIN
				dbo.mCompany v ON st.wVoidCompNo = v.wCompNo
			LEFT JOIN
				dbo.mCompany c1 ON st.wCompNo = c1.wCompNo
			LEFT JOIN
				dbo.mCustomer cust ON st.wCustomerRid = cust.RowID
			LEFT JOIN 
				dbo.mLookUp ml ON c1.wLocation = ml.wCode and ml.wType ='COUNTRY'

			LEFT JOIN
				(
				SELECT wYearMth,
					wAgentCodeIn, 
					count(*) as wCount 
				FROM cteAllSettleTran 
				GROUP BY 
				wYearMth, wAgentCodeIn 
				) AS mthend on mthend.wAgentCodeIn =st.wAgentCodeIn and mthend.wYearMth=st.wYearMth 
			Left Join 
				(Select c.wLocationGrp, Max(sp.wYear+sp.wMonth) as wLastCompShiftYearMth
						From dbo.eCompShift e			
						inner join dbo.mSettlePeriod sp on sp.wCompNo= e.wCompNo And e.wDate between sp.wStartDate and sp.wEndDate
						inner join dbo.mCompany c on c.wCompNo = c.wCompNo
						Where e.wComplete =0
						Group by c.wLocationGrp
				) AS lstP on lstP.wLocationGrp = c1.wLocationGrp 

			Left Join
				(Select 'ROYALTY' as wEliteMemberType,
						N'尊貴卡' as wEliteMemberName
						) as mm on mm.wEliteMemberType=st.wEliteMember 
			)
		SELECT TOP 1 * FROM cteData 
			WHERE cteData.wSettleTranNo = @pSettleTranNo;
END
GO
