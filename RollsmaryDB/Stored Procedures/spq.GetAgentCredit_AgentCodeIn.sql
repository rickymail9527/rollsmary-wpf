SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE  [spq].[GetAgentCredit_AgentCodeIn] 
	/*  Be called SUN API GetAgentMDWinLoss */
	@pAgentCodeIn	VARCHAR(14),
	@pLineGrp		NVARCHAR(10),
	@Type			NVARCHAR(10)
AS
BEGIN
	SET NOCOUNT ON;

	Declare @FromDate Datetime;
	Declare @ToDate	Datetime;
	Set @FromDate = DATEADD(mm, DATEDIFF(mm, 0, DATEADD(MONTH, -3, GETDATE())), 0);
	Set @ToDate = GETDATE();

	DECLARE @sUseArch VARCHAR(1)
	SELECT @sUseArch = dbo.fnGetUseArch(@FromDate)

	;WITH cteAllCreditTran AS (
		SELECT RowID, wCageCodeIn, wAgentCodeIn, wCreditAmt, wCashLoanAmt, wCapitalAmt, wCreditCapitalAmt, wMthInterestAmt,
		wUpdDt, wMasterCasinoCreditAmt, wRemark, wCreditAmtForeign, wIOUContractNo, wForeignCapitalAmt, wCurrCode, wStatus,
		wCreateDate, wUpdBy, wURemark, wCurDateTime 
		FROM dbo.eCreditTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wCageCodeIn, wAgentCodeIn, wCreditAmt, wCashLoanAmt, wCapitalAmt, wCreditCapitalAmt, wMthInterestAmt,
		wUpdDt, wMasterCasinoCreditAmt, wRemark, wCreditAmtForeign, wIOUContractNo, wForeignCapitalAmt, wCurrCode, wStatus,
		wCreateDate, wUpdBy, wURemark, wCurDateTime  
		FROM arch.vwCreditTran AS vct WITH (nolock) WHERE @sUseArch = 'Y'
	), cteAllCreditTranPreset AS (
		SELECT RowID, wCreditTranRefRID, wRemark FROM dbo.eCreditTranPreset AS ectp WITH (nolock)
		UNION ALL
		SELECT RowID, wCreditTranRefRID, wRemark FROM arch.vwCreditTranPreset AS vctp WITH (nolock) WHERE @sUseArch = 'Y'
	)
	SELECT ct.RowID,ct.wCageCodeIn,ct.wAgentCodeIn,
			/*wCreditDay = ISNULL(ps.wCreditDay,0),*/ ct.wCreditAmt, wCashLoanAmt = ISNULL(ct.wCashLoanAmt,0),
			ct.wCapitalAmt,	ISNULL(ct.wCreditCapitalAmt,0) AS wCreditCapitalAmt,
			ISNULL(ct.wMthInterestAmt,0) AS wMthInterestAmt,u.wCName AS wUserCName,
			ISNULL(agBal.wStoreCashChip,0) AS wStoreCashChip,ct.wUpdDt,
			ISNULL(ct.wMasterCasinoCreditAmt,0) AS wMasterCasinoCreditAmt,
			/*ISNULL(ps.wPenaltyRate,0) AS wPercent,*/
			CASE WHEN ectp.RowID IS NULL THEN ISNULL(ct.wRemark, '') ELSE ISNULL(ectp.wRemark, '') END as wRemark,  
			ISNULL(ct.wURemark, '') as wURemark, ISNULL(ct.wCreditAmtForeign,0) AS wCreditAmtForeign, 
			a.wAgentCode, a.wCName,	ct.wIOUContractNo, ISNULL(ct.wForeignCapitalAmt,0) AS wForeignCapitalAmt
			,ct.wCurrCode, ct.wStatus, ct.wCreateDate AS wSetAmtDate
	FROM
		cteAllCreditTran ct
	INNER JOIN
		dbo.mAgent a ON ct.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN
		dbo.mUsr u WITH (NOLOCK) ON ct.wUpdBy = u.RowID
	LEFT JOIN  
		cteAllCreditTranPreset ectp ON ectp.wCreditTranRefRID = ct.RowID
	--INNER JOIN
	--	(SELECT DISTINCT v.wAgentCodeIn, 
	--		(CASE WHEN i.wAgentCodeIn IS NOT NULL THEN i.wCreditDay 
	--			  WHEN s.wAgentCodeIn_Share IS NOT NULL THEN s.wCreditDay_Share  
	--			  WHEN g.wAgentCodeIn_Group IS NOT NULL THEN g.wCreditDay ELSE 0 END) AS wCreditDay,  
	--		(CASE WHEN i.wAgentCodeIn IS NOT NULL THEN i.wPenaltyRate 
	--			  WHEN s.wAgentCodeIn_Share IS NOT NULL THEN s.wPenaltyRate_Share  
	--			  WHEN g.wAgentCodeIn_Group IS NOT NULL THEN g.wPenaltyRate ELSE 0 END) AS wPenaltyRate	
	--		FROM mAgentLevel v 
	--		LEFT JOIN 
	--			(SELECT wAgentCodeIn_Group, wCreditDay, wPenaltyRate FROM eIOUPenaltySet s 
	--				INNER JOIN mCompany mc ON s.wCompNo = mc.wCompNo AND mc.wLocationGrp = 'mac01' WHERE s.wType='D' AND s.wStatus='O' AND ISNULL(s.wAgentCodeIn_Share,'') = '') g 
	--			 ON g.wAgentCodeIn_Group=v.wLvlAgentCodeIn
	--		LEFT JOIN 
	--			(SELECT wAgentCodeIn, wCreditDay, wPenaltyRate FROM eIOUPenaltySet s 
	--				INNER JOIN mCompany mc ON s.wCompNo = mc.wCompNo AND mc.wLocationGrp = 'mac01' WHERE s.wType ='I' AND s.wStatus='O') i 
	--			 ON i.wAgentCodeIn=v.wAgentCodeIn 
	--		LEFT JOIN 
	--			(SELECT wAgentCodeIn_Share, wCreditDay_Share, wPenaltyRate_Share FROM eIOUPenaltySet s 
	--				INNER JOIN mCompany mc ON s.wCompNo = mc.wCompNo AND mc.wLocationGrp = 'mac01' WHERE s.wType ='D' AND s.wStatus='O' AND ISNULL(s.wAgentCodeIn_Share,'') <> '') s 
	--			 ON s.wAgentCodeIn_Share=v.wLvlAgentCodeIn 
	--		WHERE v.wExpireYearMth =''  AND (g.wAgentCodeIn_Group IS NOT NULL OR i.wAgentCodeIn IS NOT NULL OR 
	--			s.wAgentCodeIn_Share IS NOT NULL)
	--			ORDER BY v.wAgentLevel DESC) ps ON ps.wAgentCodeIn = ct.wAgentCodeIn
	LEFT JOIN 
		  (SELECT wAgentCodeIn,SUM(wStoreCashChip * ISNULL(mcp.wFxRate, 1)) AS wStoreCashChip,
		  SUM(wMthInterestAmt * ISNULL(mcp.wFxRate, 1)) AS wMthInterestAmt,
		  SUM(wCapitalAmt * ISNULL(mcp.wFxRate, 1)) AS wCapitalAmt,SUM(wYellowAmt * ISNULL(mcp.wFxRate, 1)) AS wYellowAmt
		  FROM dbo.mAgentBal ma
		  LEFT JOIN (
				SELECT *
				FROM dbo.fnGetCurrList('', 'HKD', '', '', '')
				) mcp
				ON ma.wCurrCode = mcp.wCurr
		   WHERE ma.wAgentCodeIn = @pAgentCodeIn 
		   GROUP BY wAgentCodeIn)
		   agBal ON ct.wAgentCodeIn = agBal.wAgentCodeIn
	WHERE (ct.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '') AND
		  (@pLineGrp = '' OR a.wLineGrp = @pLineGrp OR a.wViewGrp = @pLineGrp) 
		  AND ((@Type <> 'MD') 
		  OR(@Type = 'MD' 
			  AND (
				  ct.wStatus = 'O'
				  OR (
					ct.wStatus = 'C'
					AND ISNULL(ct.wCurDateTime, ct.wCreateDate) >= @FromDate 
					AND ISNULL(ct.wCurDateTime, ct.wCreateDate) <= @ToDate
				  )
			  )
		  ))
	ORDER BY ct.wStatus DESC, ct.wCurDateTime DESC
END

GO
