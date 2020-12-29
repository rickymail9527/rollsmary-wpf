SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAgentBal] (
	@pAgentCodeIn	VARCHAR(14), 
	@pCompNo		INT = -1,
	@pCurrCode		VARCHAR(3) = '' 
	)
	/*
	exec [spq].[GetAgentBal] '1000048634', -1, ''
	*/
AS
BEGIN
	SET NOCOUNT ON;

	SELECT 
		wAgentCodeIn
		,wCompNo
		,wCurrCode
		,SUM(wStoreCashChip) AS wStoreCashChip
		,SUM(wMthInterestAmt) AS wMthInterestAmt
		,SUM(wCapitalAmt) AS wCapitalAmt
		,SUM(wForeignCapitalAmt) AS wForeignCapitalAmt
		,SUM(wFreezeAmt) AS wFreezeAmt
		,SUM(wYellowAmt) AS wYellowAmt
		,SUM(wOperateAmt) AS wOperateAmt
		,SUM(wHoldChipAmt) AS wHoldChipAmt
		,SUM(wStoreChip) AS wStoreChip
	FROM 
		mAgentBal 
	WHERE 
		wAgentCodeIn = @pAgentCodeIn 
	AND 
		(ISNULL(@pCurrCode,'') = '' OR wCurrCode = @pCurrCode)
	AND
		(@pCompNo = -1 OR wCompNo = @pCompNo)  
	GROUP BY wAgentCodeIn,wCompNo,wCurrCode

END
GO
