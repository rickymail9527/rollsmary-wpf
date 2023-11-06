CREATE PROCEDURE [spq].[GetCheckAgentCreditExpiryDate]
(
	
	@pAgentCodeIn varchar(14)
)
AS
--EXEC [spq].[GetCheckAgentCreditExpireDay] '1000049270'
--EXEC [spq].[GetCheckAgentCreditExpireDay] '7000019862'

BEGIN
	SET NOCOUNT ON;	

	DECLARE @sExpiryDay INT;
	SELECT @sExpiryDay = CONVERT(INT, wValue) FROM dbo.mSysTable WHERE wItemCode = 'DIRECTCREDITEXPIRYDAY' AND wType = 'SYS'

	SELECT TOP 1 
		@pAgentCodeIn AS wAgentCodeIn,
		--CASE WHEN 
		--	 DATEDIFF(DAY,ISNULL(ec.wCreditExpiryDate, DATEADD(day,@sExpiryDay,ec.wCurDateTime)),CONVERT(DATE,dbo.fnUTC8Now()) ) > 0 
		--THEN 'Y' ELSE 'N' END
		'N' AS wIsCreditExpire
	FROM 
		dbo.eCreditTran ec 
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