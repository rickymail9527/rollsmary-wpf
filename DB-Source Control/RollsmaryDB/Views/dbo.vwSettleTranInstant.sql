SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE View [dbo].[vwSettleTranInstant] 
AS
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
	cast(lstP.wLastCompShiftYearMth as nvarchar(6)) as wLastCompShiftYearMth,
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
	,(case when st.wType='NORMAL' then
				isnull(s.wCommissionLst, dbo.FormatNumber(st.wCommissionCutoff,0,1)+' '+isnull(st.wSettleCurrCode,''))
			else
				isnull(vo.wCommissionLst, dbo.FormatNumber(st.wCommissionCutoff,0,1)+' '+isnull(st.wSettleCurrCode,''))
			end
	  ) as wCommissionLst
FROM
	eSettleTranInstant st
LEFT JOIN
	mAgent a ON st.wAgentCodeIn = a.wAgentCodeIn
LEFT JOIN
	mAgent b ON st.wToAgentCodeIn = b.wAgentCodeIn
LEFT JOIN
	mUsr u ON st.wPaidBy = u.RowID
LEFT JOIN
	mUsr vu ON st.wVoidUpdBy = vu.RowID
LEFT JOIN
	(
    SELECT
    	wAgentCodeIn,
        SUM(CASE WHEN wTranType IN ('IO','SO','CIO') THEN 1 ELSE -1 END * wAmount) AS wIOUAmt
    FROM
    	eIOUTran
    GROUP BY
    	wAgentCodeIn
    ) AS iou ON iou.wAgentCodeIn = st.wAgentCodeIn
LEFT JOIN
	mCompany c ON st.wPaidCompNo = c.wCompNo
LEFT JOIN
	mCompany v ON st.wVoidCompNo = v.wCompNo
LEFT JOIN
	mCompany c1 ON st.wCompNo = c1.wCompNo
LEFT JOIN
	mCustomer cust ON st.wCustomerRid = cust.RowID
LEFT JOIN 
	mLookup ml ON c1.wLocation = ml.wCode and ml.wType ='COUNTRY'

LEFT JOIN
	(
	SELECT wYearMth,
		wAgentCodeIn, 
		count(*) as wCount 
	FROM eSettleTran 
	GROUP BY 
	wYearMth, wAgentCodeIn 
	) AS mthend on mthend.wAgentCodeIn =st.wAgentCodeIn and mthend.wYearMth=st.wYearMth 
Left Join 
	(Select c.wLocationGrp, Max(sp.wYear+sp.wMonth) as wLastCompShiftYearMth
			From eCompShift e			
			inner join mSettlePeriod sp on sp.wCompNo= e.wCompNo And e.wDate between sp.wStartDate and sp.wEndDate
			inner join mCompany c on c.wCompNo = c.wCompNo
			Where wComplete =0
			Group by c.wLocationGrp
	) AS lstP on lstP.wLocationGrp = c1.wLocationGrp 

Left Join
	(Select 'ROYALTY' as wEliteMemberType,
			N'尊貴卡' as wEliteMemberName
			) as mm on mm.wEliteMemberType=st.wEliteMember 
 cross apply (select stuff((select '/' + dbo.FormatNumber(wCommCutOff,0,1)+' '+wCurrCode 
			from eSettleTranInstantDtlSum o where o.wSettleTranNo = st.wSettleTranNo and o.wTranType='H' and o.wType='NORMAL'
			 for xml path('')),1,1,'') as wCommissionLst) s
 cross apply (select stuff((select '/' + dbo.FormatNumber(wCommCutOff*-1,0,1)+' '+wCurrCode 
			from eSettleTranInstantDtlSum o where o.wSettleTranNo = st.wRefSettleTranNo and o.wTranType='H' and o.wType='VOID'
			 for xml path('')),1,1,'') as wCommissionLst) vo



GO
