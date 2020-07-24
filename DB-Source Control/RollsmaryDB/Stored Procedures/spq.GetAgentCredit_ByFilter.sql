SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentCredit_ByFilter]
(
	@pRowID			AS BIGINT,
	@pAgentCodeIn	AS VARCHAR(14),
	@pDateFrom		AS datetime2 = NULL,
	@pDateTo		AS datetime2 = NULL,
	@pStatus		AS CHAR(1)
)
AS
BEGIN
	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pDateFrom)
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchCreditTran VARCHAR(1),
				@sUseArchIOUPenaltySet VARCHAR(1);

		SET @sTable = 'eCreditTran';
		SET @sDateTime = @pDateFrom;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchCreditTran OUTPUT;	--varchar(1)

		SET @sTable = 'eIOUPenaltySet';
		SET @sDateTime = @pDateFrom;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchIOUPenaltySet OUTPUT;	--varchar(1)
	;WITH cteAllIOUPenaltySet AS (
	   SELECT RowID, wAgentCodeIn, wAgentCodeIn_Share, wAgentCodeIn_Group, wCreditDay, wCreditDay_Share, wPenaltyRate, wPenaltyRate_Share,
	   wCompNo, wType, wStatus 
	   FROM dbo.eIOUPenaltySet AS eips
	   UNION ALL
	   SELECT RowID, wAgentCodeIn, wAgentCodeIn_Share, wAgentCodeIn_Group, wCreditDay, wCreditDay_Share, wPenaltyRate, wPenaltyRate_Share,
	   wCompNo, wType, wStatus  FROM arch.vwIOUPenaltySet AS vips WHERE @sUseArchIOUPenaltySet = 'Y'
	),
	cteAllCreditTran AS (
		SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wAgentCodeIn, wType, wCreditAmt, wCashLoanAmt, wCapitalAmt, wCreditCapitalAmt,
		wMthInterestAmt, wMasterCasinoCreditAmt, wGuarantorCodeIn, wCreateDate, wRemark, wStatus, wUpdBy, wUpdDt, wURemark,
		wCreditAmtYellow, wCreditAmtForeign, wCreditForeign_Type, wCreditYellow_Type, wCreditAmtDiff, wCapitalAmtDiff, 
		wMthInterestAmtDiff, wCreditCapitalAmtDiff, wMasterCasinoCreditAmtDiff, wCashLoanAmtDiff, wCreditAmtYellowDiff, 
		wCreditAmtForeignDiff, wURemarkDiff, wCreditYellow_TypeDiff, wCreditForeign_TypeDiff, wIOUContractNo, wAuthBy,
		wLocationGrp, wCurrCode, wExpiryDateTime, wForeignCapitalAmt, wForeignCapitalAmtDiff, wCreditDay,
		wPercent,wShareDate,wCreditExpiryDate,wExtGrpCreditAmt,wExtGrpCreditAmtDiff FROM dbo.eCreditTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wCurDateTime, wAgentCodeIn, wType, wCreditAmt, wCashLoanAmt, wCapitalAmt, wCreditCapitalAmt,
		wMthInterestAmt, wMasterCasinoCreditAmt, wGuarantorCodeIn, wCreateDate, wRemark, wStatus, wUpdBy, wUpdDt, wURemark,
		wCreditAmtYellow, wCreditAmtForeign, wCreditForeign_Type, wCreditYellow_Type, wCreditAmtDiff, wCapitalAmtDiff, 
		wMthInterestAmtDiff, wCreditCapitalAmtDiff, wMasterCasinoCreditAmtDiff, wCashLoanAmtDiff, wCreditAmtYellowDiff, 
		wCreditAmtForeignDiff, wURemarkDiff, wCreditYellow_TypeDiff, wCreditForeign_TypeDiff, wIOUContractNo, wAuthBy,
		wLocationGrp, wCurrCode, wExpiryDateTime, wForeignCapitalAmt, wForeignCapitalAmtDiff, wCreditDay,
		wPercent,wShareDate,wCreditExpiryDate,wExtGrpCreditAmt,wExtGrpCreditAmtDiff FROM arch.vwCreditTran AS vct WITH (nolock) WHERE @sUseArchCreditTran = 'Y'
	)
	SELECT ct.RowID, ct.wCompNo, ct.wCageCodeIn, ct.wCurDateTime, ct.wAgentCodeIn, ct.wType, 
		wCreditDay = ISNULL(ps.wCreditDay,0), ct.wCreditAmt, wCashLoanAmt = ISNULL(ct.wCashLoanAmt,0),
		ct.wCapitalAmt, 
		ISNULL(ct.wCreditCapitalAmt,0) AS wCreditCapitalAmt,
		ISNULL(ct.wMthInterestAmt,0) AS wMthInterestAmt,
		ISNULL(agBal.wStoreCashChip,0) AS wStoreCashChip,
		ISNULL(ct.wMasterCasinoCreditAmt,0) as wMasterCasinoCreditAmt,
		isnull(ps.wPenaltyRate,0) as wPercent, ct.wGuarantorCodeIn, 
		ct.wCreateDate, ct.wRemark, ct.wStatus, ct.wUpdBy, ct.wUpdDt, ct.wURemark,
		ct.wCreditAmtYellow, ct.wCreditAmtForeign, 
		a.wAgentCode, a.wCName, a.wEName, a.wAllLevelAgentCodeIn, a.wLineGrp, a.wViewGrp, a.wIsDirectCreditAcc,
		u.wCName AS wUserCName, a.wAgentCode_Display,
		ct.wCreditForeign_Type, ct.wCreditYellow_Type,
		ct.wCreditAmtDiff, ct.wCapitalAmtDiff, ct.wMthInterestAmtDiff, ct.wCreditCapitalAmtDiff, ct.wMasterCasinoCreditAmtDiff,
		ct.wCashLoanAmtDiff, ct.wCreditAmtYellowDiff, ct.wCreditAmtForeignDiff,
		ct.wURemarkDiff, ct.wCreditYellow_TypeDiff, ct.wCreditForeign_TypeDiff,
		ct.wIOUContractNo, ct.wAuthBy,
		ct.wLocationGrp, ct.wCurrCode, ct.wExpiryDateTime, ISNULL(ct.wForeignCapitalAmt,0) AS wForeignCapitalAmt, ISNULL(ct.wForeignCapitalAmtDiff,0) AS wForeignCapitalAmtDiff
	FROM cteAllCreditTran ct
	INNER JOIN dbo.mAgent a ON ct.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN dbo.mUsr u WITH (NOLOCK) ON ct.wUpdBy = u.RowID
	LEFT JOIN
		(Select DISTINCT v.wAgentCodeIn, 
			(CASE WHEN i.wAgentCodeIn is not null THEN i.wCreditDay 
				  WHEN s.wAgentCodeIn_Share is not null THEN s.wCreditDay_Share  
				  WHEN g.wAgentCodeIn_Group is not null THEN g.wCreditDay ELSE 0 END) as wCreditDay,  
			(CASE WHEN i.wAgentCodeIn is not null THEN i.wPenaltyRate 
				  WHEN s.wAgentCodeIn_Share is not null THEN s.wPenaltyRate_Share  
				  WHEN g.wAgentCodeIn_Group is not null THEN g.wPenaltyRate ELSE 0 END) as wPenaltyRate	
			from mAgentLevel v 
			Left join 
				(Select wAgentCodeIn_Group, wCreditDay, wPenaltyRate from cteAllIOUPenaltySet s 
					INNER JOIN mCompany mc ON s.wCompNo = mc.wCompNo AND mc.wLocationGrp = 'mac01' Where s.wType='D' And s.wStatus='O') g 
				 on g.wAgentCodeIn_Group=v.wLvlAgentCodeIn
			Left Join 
				(Select wAgentCodeIn, wCreditDay, wPenaltyRate from cteAllIOUPenaltySet s 
					INNER JOIN mCompany mc ON s.wCompNo = mc.wCompNo AND mc.wLocationGrp = 'mac01' Where s.wType ='I' And s.wStatus='O') i 
				 on i.wAgentCodeIn=v.wAgentCodeIn 
			Left Join 
				(Select wAgentCodeIn_Share, wCreditDay_Share, wPenaltyRate_Share from cteAllIOUPenaltySet s 
					INNER JOIN mCompany mc ON s.wCompNo = mc.wCompNo AND mc.wLocationGrp = 'mac01' Where s.wType ='D' And s.wStatus='O' And s.wAgentCodeIn_Share !='') s 
				 on s.wAgentCodeIn_Share=v.wAgentCodeIn 
			Where v.wExpireYearMth =''  And (g.wAgentCodeIn_Group is not null or i.wAgentCodeIn is not null or 
				s.wAgentCodeIn_Share is not null)) ps on ps.wAgentCodeIn = ct.wAgentCodeIn	
	LEFT join 
	(select wAgentCodeIn,sum(wStoreCashChip * ISNULL(mcp.wFxRate, 1)) as wStoreCashChip,
		sum(wMthInterestAmt * ISNULL(mcp.wFxRate, 1)) as wMthInterestAmt,
		sum(wCapitalAmt * ISNULL(mcp.wFxRate, 1)) as wCapitalAmt,sum(wYellowAmt * ISNULL(mcp.wFxRate, 1)) as wYellowAmt
		FROM mAgentBal ma
		LEFT JOIN (SELECT * FROM dbo.fnGetCurrList('', 'HKD', '', '', '')) AS mcp ON ma.wCurrCode = mcp.wCurr
		group by wAgentCodeIn) agBal on ct.wAgentCodeIn = agBal.wAgentCodeIn  
	WHERE (ct.RowID = @pRowID OR ISNULL(@pRowID, 0) = 0)
		  AND (ct.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn, '') = '')
		  AND (ct.wStatus = @pStatus OR ISNULL(@pStatus,'') = '')
		  AND (ct.wCurDateTime >= @pDateFrom OR @pDateFrom IS NULL)
		  AND (ct.wCurDateTime <= @pDateTo OR @pDateTo IS NULL)
	ORDER BY ct.wCurDateTime DESC;
END
GO
