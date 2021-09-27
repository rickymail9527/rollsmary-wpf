SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCreditControl_AgentCredit]
(
	@pAgentCodeIn			VARCHAR(14), --Required
    @pLocationGrp			VARCHAR(15) = '', -- /mac01/php01
	@pStauts				CHAR(1) = 'O', -- Open | Close
    @pPageSize				INT = 20,
    @pPageNum				INT = 1
)
AS
BEGIN
	SET NOCOUNT ON;
    
    ;WITH cteAllCreditTran AS (
		SELECT RowID,wCompNo,wCageCodeIn,wCurDateTime,wAgentCodeIn,wType,wCreditDay,wCreditAmt,wCapitalAmt,wMthInterestAmt,wPercent,wGuarantorCodeIn
		,wCreateDate,wRemark,wUpdBy,wUpdDt,wCreditCapitalAmt,wStatus,wURemark,wMasterCasinoCreditAmt,wCashLoanAmt
		,wCreditAmtYellow,wCreditAmtForeign,wCreditYellow_Type,wCreditForeign_Type,wCreditAmtDiff,wCapitalAmtDiff
		,wMthInterestAmtDiff,wCreditCapitalAmtDiff,wMasterCasinoCreditAmtDiff,wCashLoanAmtDiff,wCreditAmtYellowDiff,wCreditAmtForeignDiff
		,wURemarkDiff,wCreditYellow_TypeDiff,wCreditForeign_TypeDiff,wIOUContractNo,wAuthBy,wLocationGrp,wCurrCode
		,wExpiryDateTime,wForeignCapitalAmt,wForeignCapitalAmtDiff,wFxRate			
		FROM dbo.eCreditTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID,wCompNo,wCageCodeIn,wCurDateTime,wAgentCodeIn,wType,wCreditDay,wCreditAmt,wCapitalAmt,wMthInterestAmt,wPercent,wGuarantorCodeIn
		,wCreateDate,wRemark,wUpdBy,wUpdDt,wCreditCapitalAmt,wStatus,wURemark,wMasterCasinoCreditAmt,wCashLoanAmt
		,wCreditAmtYellow,wCreditAmtForeign,wCreditYellow_Type,wCreditForeign_Type,wCreditAmtDiff,wCapitalAmtDiff
		,wMthInterestAmtDiff,wCreditCapitalAmtDiff,wMasterCasinoCreditAmtDiff,wCashLoanAmtDiff,wCreditAmtYellowDiff,wCreditAmtForeignDiff
		,wURemarkDiff,wCreditYellow_TypeDiff,wCreditForeign_TypeDiff,wIOUContractNo,wAuthBy,wLocationGrp,wCurrCode
		,wExpiryDateTime,wForeignCapitalAmt,wForeignCapitalAmtDiff,wFxRate		 
		FROM arch.vwCreditTran AS vct WITH (nolock) WHERE @pStauts = 'C'
	), cteCredit AS (
		SELECT
			ct.wCompNo
			,ct.wCageCodeIn
			,ct.wCurDateTime
			,ct.wAgentCodeIn
			,ct.wType
			,ct.wCreditDay
			,ct.wCreditAmt
			,ct.wCapitalAmt
			,ct.wMthInterestAmt
			,ct.wPercent
			,ct.wGuarantorCodeIn
			,ct.wCreateDate
			,ct.wRemark
			,ct.wUpdBy
			,ct.wUpdDt
			,ct.wCreditCapitalAmt
			,ct.wStatus
			,ct.wURemark
			,ct.wMasterCasinoCreditAmt
			,ct.wCashLoanAmt
			,ct.wCreditAmtYellow
			,ct.wCreditAmtForeign
			,ct.wCreditYellow_Type
			,ct.wCreditForeign_Type
			,ct.wCreditAmtDiff
			,ct.wCapitalAmtDiff
			,ct.wMthInterestAmtDiff
			,ct.wCreditCapitalAmtDiff
			,ct.wMasterCasinoCreditAmtDiff
			,ct.wCashLoanAmtDiff
			,ct.wCreditAmtYellowDiff
			,ct.wCreditAmtForeignDiff
			,ct.wURemarkDiff
			,ct.wCreditYellow_TypeDiff
			,ct.wCreditForeign_TypeDiff
			,ct.wIOUContractNo
			,ct.wAuthBy
			,ct.wLocationGrp
			,ct.wCurrCode
			,ct.wExpiryDateTime
			,ct.wForeignCapitalAmt
			,ct.wForeignCapitalAmtDiff
			,ct.wFxRate			
			,wUpdByCName = u.wCName
		FROM
			cteAllCreditTran ct
		LEFT JOIN
			mUsr u ON ct.wUpdBy = u.RowID
		WHERE
			ct.wAgentCodeIn = @pAgentCodeIn
		AND
			(@pLocationGrp = '' OR ct.wLocationGrp = @pLocationGrp)
		AND ct.wStatus = @pStauts
	), cteCnt AS (
		SELECT wCnt = COUNT(*) FROM cteCredit
	)
    
    SELECT
    	*
    FROM
    	cteCredit c, cteCnt cnt
    ORDER BY
    	c.wCurDateTime DESC
    OFFSET 
    	@pPageSize * (@pPageNum - 1) ROWS 
	FETCH NEXT 
    	@pPageSize ROWS ONLY
    
    
END





GO
