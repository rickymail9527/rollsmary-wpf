SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE VIEW [dbo].[vwAgentCredit] 
AS

SELECT 
	ct.RowID, ct.wCompNo, ct.wCageCodeIn, ct.wCurDateTime, ct.wAgentCodeIn, ct.wType, 
    wCreditDay = ISNULL(ps.wCreditDay,0), ct.wCreditAmt, wCashLoanAmt = ISNULL(ct.wCashLoanAmt,0),
	ct.wCapitalAmt, --ISNULL(agBal.wCapitalAmt,0) AS wCapitalAmtGrp,
	ISNULL(ct.wCreditCapitalAmt,0) AS wCreditCapitalAmt,
	ISNULL(ct.wMthInterestAmt,0) AS wMthInterestAmt,
    --ISNULL(agBal.wMthInterestAmt,0) AS wMthInterestAmt,
	ISNULL(agBal.wStoreCashChip,0) AS wStoreCashChip,
	ISNULL(ct.wMasterCasinoCreditAmt,0) AS wMasterCasinoCreditAmt,
	ISNULL(ps.wPenaltyRate,0) AS wPercent, ct.wGuarantorCodeIn, 
	ct.wCreateDate, ct.wRemark, ct.wStatus, ct.wUpdBy, ct.wUpdDt, ct.wURemark,
    ct.wCreditAmtYellow, ct.wCreditAmtForeign, 
    a.wAgentCode, a.wCName, a.wEName, a.wAllLevelAgentCodeIn, a.wLineGrp, a.wViewGrp, a.wIsDirectCreditAcc,
    u.wCName AS wUserCName, a.wAgentCode_Display,
	ct.wCreditForeign_Type, ct.wCreditYellow_Type,
	ct.wCreditAmtDiff, ct.wCapitalAmtDiff, ct.wMthInterestAmtDiff, ct.wCreditCapitalAmtDiff, ct.wMasterCasinoCreditAmtDiff,
	ct.wCashLoanAmtDiff, ct.wCreditAmtYellowDiff, ct.wCreditAmtForeignDiff,
    ct.wURemarkDiff, ct.wCreditYellow_TypeDiff, ct.wCreditForeign_TypeDiff,
	ct.wIOUContractNo, ct.wAuthBy,
    ct.wLocationGrp, ct.wCurrCode,ct.wFxRate, ct.wExpiryDateTime, ISNULL(ct.wForeignCapitalAmt,0) AS wForeignCapitalAmt, ISNULL(ct.wForeignCapitalAmtDiff,0) AS wForeignCapitalAmtDiff
FROM
	eCreditTran ct
INNER JOIN
	mAgent a ON ct.wAgentCodeIn = a.wAgentCodeIn
LEFT JOIN
	mUsr u WITH (NOLOCK) ON ct.wUpdBy = u.RowID
LEFT JOIN
	(SELECT DISTINCT v.wAgentCodeIn, 
		(CASE WHEN i.wAgentCodeIn IS NOT NULL THEN i.wCreditDay 
			  WHEN s.wAgentCodeIn_Share IS NOT NULL THEN s.wCreditDay_Share  
			  WHEN g.wAgentCodeIn_Group IS NOT NULL THEN g.wCreditDay ELSE 0 END) AS wCreditDay,  
		(CASE WHEN i.wAgentCodeIn IS NOT NULL THEN i.wPenaltyRate 
			  WHEN s.wAgentCodeIn_Share IS NOT NULL THEN s.wPenaltyRate_Share  
			  WHEN g.wAgentCodeIn_Group IS NOT NULL THEN g.wPenaltyRate ELSE 0 END) AS wPenaltyRate	
		FROM mAgentLevel v 
		LEFT JOIN 
			(SELECT wAgentCodeIn_Group, wCreditDay, wPenaltyRate FROM eIOUPenaltySet s 
				INNER JOIN mCompany mc ON s.wCompNo = mc.wCompNo AND mc.wLocationGrp = 'mac01' WHERE s.wType='D' AND s.wStatus='O'  AND s.wAgentCodeIn_Share ='') g 
			 ON g.wAgentCodeIn_Group=v.wLvlAgentCodeIn
		LEFT JOIN 
			(SELECT wAgentCodeIn, wCreditDay, wPenaltyRate FROM eIOUPenaltySet s 
				INNER JOIN mCompany mc ON s.wCompNo = mc.wCompNo AND mc.wLocationGrp = 'mac01' WHERE s.wType ='I' AND s.wStatus='O') i 
			 ON i.wAgentCodeIn=v.wAgentCodeIn 
		LEFT JOIN 
			(SELECT wAgentCodeIn_Share, wCreditDay_Share, wPenaltyRate_Share FROM eIOUPenaltySet s 
				INNER JOIN mCompany mc ON s.wCompNo = mc.wCompNo AND mc.wLocationGrp = 'mac01' WHERE s.wType ='D' AND s.wStatus='O' AND s.wAgentCodeIn_Share !='') s 
			 ON s.wAgentCodeIn_Share=v.wAgentCodeIn 
		WHERE v.wExpireYearMth =''  AND (g.wAgentCodeIn_Group IS NOT NULL OR i.wAgentCodeIn IS NOT NULL OR 
			s.wAgentCodeIn_Share IS NOT NULL)) ps ON ps.wAgentCodeIn = ct.wAgentCodeIn	
LEFT JOIN 
	  (SELECT wAgentCodeIn,SUM(wStoreCashChip * ISNULL(mcp.wFxRate, 1)) AS wStoreCashChip,
	  SUM(wMthInterestAmt * ISNULL(mcp.wFxRate, 1)) AS wMthInterestAmt,
	  SUM(wCapitalAmt * ISNULL(mcp.wFxRate, 1)) AS wCapitalAmt,SUM(wYellowAmt * ISNULL(mcp.wFxRate, 1)) AS wYellowAmt
      FROM mAgentBal ma
	  LEFT JOIN (
			SELECT *
			FROM dbo.fnGetCurrList('', 'HKD', '', '', '')
			) mcp
			ON ma.wCurrCode = mcp.wCurr

	   GROUP BY wAgentCodeIn)
       agBal ON ct.wAgentCodeIn = agBal.wAgentCodeIn





GO
