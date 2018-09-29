CREATE PROCEDURE [spq].[GetCreditTran_Queue]
	@pRowId	BIGINT,
	@pAgentCodeIn VARCHAR(14),
	@pStatus VARCHAR(1)
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
	BEGIN TRANSACTION;

	SELECT [RowID]
		  ,[wCompNo]
		  ,[wCageCodeIn]
		  ,[wCurDateTime]
		  ,[wAgentCodeIn]
		  ,[wType]
		  ,[wCreditDay]
		  ,[wCreditAmt]
		  ,[wCapitalAmt]
		  ,[wMthInterestAmt]
		  ,[wPercent]
		  ,[wGuarantorCodeIn]
		  ,[wCreateDate]
		  ,[wRemark]
		  ,[wUpdBy]
		  ,[wUpdDt]
		  ,[wCreditCapitalAmt]
		  ,[wStatus]
		  ,[wURemark]
		  ,[wMasterCasinoCreditAmt]
		  ,[wCashLoanAmt]
		  ,[wCreditAmtYellow]
		  ,[wCreditAmtForeign]
		  ,[wCreditYellow_Type]
		  ,[wCreditForeign_Type]
		  ,[wCreditAmtDiff]
		  ,[wCapitalAmtDiff]
		  ,[wMthInterestAmtDiff]
		  ,[wCreditCapitalAmtDiff]
		  ,[wMasterCasinoCreditAmtDiff]
		  ,[wCashLoanAmtDiff]
		  ,[wCreditAmtYellowDiff]
		  ,[wCreditAmtForeignDiff]
		  ,[wURemarkDiff]
		  ,[wCreditYellow_TypeDiff]
		  ,[wCreditForeign_TypeDiff]
		  ,[wIOUContractNo]
		  ,[wAuthBy]
		  ,[wLocationGrp]
		  ,[wCurrCode]
		  ,[wExpiryDateTime]
		  ,[wForeignCapitalAmt]
		  ,[wForeignCapitalAmtDiff]
		  ,[wFxRate]
	  FROM [dbo].[eCreditTran]
	  WHERE (@pRowId IS NULL OR RowID = @pRowId)
		AND (@pAgentCodeIn IS NULL OR wAgentCodeIn = @pAgentCodeIn)
		AND (@pStatus IS NULL OR wStatus = @pStatus)

	  COMMIT;
END
