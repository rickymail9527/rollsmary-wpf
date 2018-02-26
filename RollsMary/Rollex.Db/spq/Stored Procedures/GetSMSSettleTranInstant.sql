
CREATE PROCEDURE [spq].[GetSMSSettleTranInstant] (
	@pSettleTranNo varchar(20)
	)
AS
BEGIN
	SET NOCOUNT ON;

;WITH cteDs AS (
 SELECT
  wSettleTranNo , wCurrCode, sum(wComm) AS wComm, wTranType, wType
 FROM 
  dbo.eSettleTranInstantDtlSum WITH (NOLOCK)
 WHERE       
  wTranType = 'HD' 
  AND wSettleTranNo = @pSettleTranNo
 GROUP BY 
  wSettleTranNo, wCurrCode, wTranType, wType
)
SELECT
	st.RowID, st.wCompNo, st.wCageCodeIn, st.wSettleTranNo, st.wYearMth, st.wDate, st.wCurDateTime, st.wShift, 
	st.wSettleType, st.wAgentCodeIn, st.wCurrCode,st.wFxRate, st.wC_Roll, st.wC_Comm, st.wC_Drink, 
	st.wS_Roll, st.wS_Comm, st.wS_Drink, st.wI_Roll, st.wI_Comm, st.wI_Drink, 
	st.wCI_Roll, st.wCI_Comm, st.wCI_Drink, st.wBFDrink, st.wBFDrinkDeduct, st.wBFExp, st.wBFExpDeduct, 
	st.wPenalty, st.wPenaltyDeduct, st.wCurTotComm, st.wCurTotDrink, st.wCurTotExp, st.wCurTotExp_Card,
	st.wDrinkToNextMonth, st.wDrinkToCash, st.wDrinkRemain, st.wExpRemain, st.wCommission, st.wCommissionCutoff, 
	st.wSettleCurrCode, st.wSettleFxRate, st.wSettleCommissionCutoff, st.wPaidAtMacau,
	(CASE WHEN st.wType='VOID' THEN 'X' ELSE st.wStatus END) AS wStatus, 
	st.wPaidCompNo, 
	(CASE WHEN st.wType='VOID' THEN st.wVoidDate  ELSE st.wPaidDate END) AS wPaidDate, 
	(CASE WHEN st.wType='VOID' THEN st.wVoidShift ELSE st.wPaidShift END) AS wPaidShift, 
	(CASE WHEN st.wType='VOID' THEN st.wVoidUpdBy ELSE st.wPaidBy END) AS wPaidBy, 
	(CASE WHEN st.wType='VOID' THEN st.wVoidUpdDt ELSE st.wPaidDt END) AS wPaidDt, 
	st.wUpdBy, 
	st.wUpdDt, 
	st.wSettleLineGrp,
    (CASE WHEN st.wType='VOID' THEN vu.wCName ELSE u.wCName END) AS wPaidByCName,
	(CASE WHEN st.wType='VOID' THEN vu.wUsrId ELSE u.wUsrId END) AS wPaidByUsrId,
    (CASE WHEN st.wType='VOID' THEN v.wCName ELSE c.wCName END)  AS wPaidCompCName,
    a.wAgentCode, a.wCName AS wAgentCName,
    st.wSettleLineGrp AS wLineGrp,
	a.wViewGrp,
    iou.wIOUAmt, a.wAgentCode_Display,
	st.wVoidCompNo ,
	v.wCName AS wVoidCompCName,
	st.wVoidDate,
	st.wVoidDateTime ,
	st.wVoidShift,
	st.wVoidUpdBy,
	vu.wCName AS wVoidByCName,
	st.wVoidUpdDt,
	st.wType,
	st.wRefSettleTranNo,
	st.wToAgentCodeIn,
	b.wAgentCode AS wToAgentCode, b.wCName AS wToAgentCName	,
	(CASE WHEN ISNULL(mthend.wCount,0)>=1 THEN 1 ELSE 0 END) AS wIsRunMonthEnd,
	-- Test
	-- '201301' as wLastCompShiftYearMth
	CAST(lstP.wLastCompShiftYearMth AS NVARCHAR(6)) AS wLastCompShiftYearMth,
	c1.wLocationGrp AS wCompLocationGrp,
	st.wCustomerRid AS wCustomerRid,
	cust.wCustCName AS wRecByCName,
	st.wRemark AS wRemark,
	a.wEName AS wAgentEName,
	ml.wTitle AS wLocationName,
	ml.wCode AS wLocationEName,
	u.wName AS wPaidByEName,
	c.wEName AS wPaidCompEName,
	st.wRemarkCancel,
	st.wCommissionCutoffHKD
	,ISNULL(st.wEliteMember,'') AS wEliteMember
	,mm.wEliteMemberName
	--,(CASE WHEN st.wType='NORMAL' THEN
	--			ISNULL(s.wCommissionLst, dbo.FormatNumber(st.wCommissionCutoff,0,0)+' '+ISNULL(st.wSettleCurrCode,''))
	--		ELSE
	--			ISNULL(vo.wCommissionLst, dbo.FormatNumber(st.wCommissionCutoff,0,0)+' '+ISNULL(st.wSettleCurrCode,''))
	--		END
	--  ) AS wCommissionLst
	,ISNULL(s.wCommissionLst, dbo.FormatNumber(st.wCommissionCutoff,0,0)+' '+ISNULL(st.wSettleCurrCode,'')) AS wCommissionLst
	,ISNULL(st.wVoidAuthBy,st.wAuthBy) AS wAuthBy, ISNULL(vauth.wCName, auth.wCName) AS wAuthByCName,ISNULL(vauth.wUsrId, auth.wUsrId) AS wAuthByUsrId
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
	mLookup ml ON c1.wLocation = ml.wCode AND ml.wType ='COUNTRY'
LEFT JOIN
	mUsr auth ON st.wAuthBy = auth.RowID
LEFT JOIN
	mUsr vauth ON st.wVoidAuthBy = vauth.RowID
LEFT JOIN
	(
	SELECT wYearMth,
		wAgentCodeIn, 
		COUNT(*) AS wCount 
	FROM eSettleTran 
	GROUP BY 
	wYearMth, wAgentCodeIn 
	) AS mthend ON mthend.wAgentCodeIn =st.wAgentCodeIn AND mthend.wYearMth=st.wYearMth 
LEFT JOIN 
	(SELECT c.wLocationGrp, MAX(sp.wYear+sp.wMonth) AS wLastCompShiftYearMth
			FROM eCompShift e			
			INNER JOIN mSettlePeriod sp ON sp.wCompNo= e.wCompNo AND sp.wCageCodeIn = e.wCageCodeIn AND e.wDate BETWEEN sp.wStartDate AND sp.wEndDate
			INNER JOIN mCompany c ON c.wCompNo = c.wCompNo
			WHERE wComplete =0
			GROUP BY c.wLocationGrp
	) AS lstP ON lstP.wLocationGrp = c1.wLocationGrp 

LEFT JOIN
	(SELECT 'ROYALTY' AS wEliteMemberType,
			N'尊貴卡' AS wEliteMemberName
			) AS mm ON mm.wEliteMemberType=st.wEliteMember 
 CROSS APPLY (SELECT STUFF((SELECT '/' + dbo.FormatNumber(wComm,0,0)+' '+wCurrCode 
			FROM cteDs o WHERE o.wSettleTranNo = st.wSettleTranNo AND o.wTranType='HD' AND o.wType='NORMAL'
			 FOR XML PATH('')),1,1,'') AS wCommissionLst) s
 --CROSS APPLY (SELECT STUFF((SELECT '/' + dbo.FormatNumber(wComm*-1,0,0)+' '+wCurrCode 
	--		FROM cteDs o WHERE o.wSettleTranNo = st.wRefSettleTranNo AND o.wTranType='HD' AND o.wType='VOID'
	--		 FOR XML PATH('')),1,1,'') AS wCommissionLst) vo
	WHERE st.wSettleTranNo = @pSettleTranNo
END