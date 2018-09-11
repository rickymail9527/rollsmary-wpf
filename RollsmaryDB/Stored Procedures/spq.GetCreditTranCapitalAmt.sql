SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCreditTranCapitalAmt]
	@pAgentCodeIn VARCHAR(14),
	@pCurrCode CHAR(3),
	@pStatus CHAR(1)
AS
BEGIN
	SET NOCOUNT ON

	;WITH cteAllCreditTran AS (
		SELECT RowID, wAgentCodeIn, wCapitalAmt, wCapitalAmtDiff, wCurrCode, wStatus, wCurDateTime, wForeignCapitalAmt, wForeignCapitalAmtDiff
		FROM dbo.eCreditTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wCapitalAmt, wCapitalAmtDiff, wCurrCode, wStatus, wCurDateTime, wForeignCapitalAmt, wForeignCapitalAmtDiff 
		FROM arch.vwCreditTran AS vct WITH (nolock) WHERE ISNULL(@pStatus, '') = 'C'
	)
	SELECT [wAgentCodeIn]
		  ,[wCapitalAmt]
		  ,[wCapitalAmtDiff]
		  ,[wCurrCode]
		  ,[wForeignCapitalAmt]
		  ,[wForeignCapitalAmtDiff]
	  FROM cteAllCreditTran
	  WHERE wCurrCode = @pCurrCode
		AND wAgentCodeIn = @pAgentCodeIn
		AND wStatus = @pStatus
	  ORDER BY cteAllCreditTran.wCurDateTime DESC
END

GO
