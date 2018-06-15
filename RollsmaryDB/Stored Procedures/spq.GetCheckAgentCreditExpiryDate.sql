SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCheckAgentCreditExpiryDate]
(
	
	@pAgentCodeIn varchar(14)
)
AS
--EXEC [spq].[GetCheckAgentCreditExpiryDate] '1000010180'
--EXEC [spq].[GetCheckAgentCreditExpiryDate] '7000019862'

BEGIN
	SET NOCOUNT ON;	

	DECLARE @sExpiryDay INT;
	SELECT @sExpiryDay = CONVERT(INT, wValue) FROM dbo.mSysTable WHERE wItemCode = 'DIRECTCREDITEXPIRYDAY' AND wType = 'SYS'

	;WITH cteAllCreditTran AS (
		SELECT RowID, wAgentCodeIn, wStatus, wCreditAmtDiff, wCreditCapitalAmtDiff, wURemarkDiff, wCreditAmtYellowDiff, wCreditYellow_TypeDiff,
		wCreditAmtForeignDiff, wCreditForeign_TypeDiff, wMasterCasinoCreditAmtDiff, wCashLoanAmtDiff, wCurDateTime
		FROM dbo.eCreditTran AS ect WITH (nolock)
		-- UNION ALL
		-- SELECT RowID, wAgentCodeIn, wStatus, wCreditAmtDiff, wCreditCapitalAmtDiff, wURemarkDiff, wCreditAmtYellowDiff, wCreditYellow_TypeDiff,
		-- wCreditAmtForeignDiff, wCreditForeign_TypeDiff, wMasterCasinoCreditAmtDiff, wCashLoanAmtDiff, wCurDateTime 
		-- FROM arch.vwCreditTran AS vct WITH (nolock)
	)
	SELECT TOP 1 
		@pAgentCodeIn AS wAgentCodeIn,
		--CASE WHEN 
		--	 DATEDIFF(DAY,ISNULL(ec.wCreditExpiryDate, DATEADD(day,@sExpiryDay,ec.wCurDateTime)),CONVERT(DATE,dbo.fnUTC8Now()) ) > 0 
		--THEN 'Y' ELSE 'N' END
		'N' AS wIsCreditExpire
	FROM 
		cteAllCreditTran ec 
	LEFT JOIN 
		dbo.mAgent ma 
	ON 
		ma.wAgentCodeIn = ec.wAgentCodeIn AND ISNULL(ma.wIsDirectCreditAcc,'N')  ='Y'
	 WHERE 
		ec.wAgentCodeIn = @pAgentCodeIn 
	AND 
		ec.wStatus = 'O' 
	AND 
	(
		wCreditAmtDiff != 0 
	OR 
		wCreditCapitalAmtDiff != 0
	OR 
		ISNULL(wURemarkDiff,'') != ''
	OR 
		wCreditAmtYellowDiff != 0
	OR 
		ISNULL(wCreditYellow_TypeDiff,'')!=''
	OR 
		wCreditAmtForeignDiff != 0
	OR 
		ISNULL(wCreditForeign_TypeDiff,'') != ''
	OR 
		wMasterCasinoCreditAmtDiff != 0
	OR 
		wCashLoanAmtDiff != 0)
	 
	 ORDER BY wCurDateTime DESC
END

GO
