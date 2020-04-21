SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCheckAgentCreditExpireDay]
(
	
	@pAgentCodeIn varchar(14)
)
AS
--EXEC [spq].[GetCheckAgentCreditExpireDay] '1000049270'
--EXEC [spq].[GetCheckAgentCreditExpireDay] '7000019862'

BEGIN
	SET NOCOUNT ON;
	DECLARE @sCurDateTime AS DATETIME2
	SELECT 
		TOP 1 @sCurDateTime = wCurDateTime 
	FROM 
		dbo.eCreditTran 
	WHERE 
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
		wCashLoanAmtDiff != 0
	AND 
		wAgentCodeIn = @pAgentCodeIn
	ORDER BY wCurDateTime DESC 

	SELECT TOP 1 
		@pAgentCodeIn AS wAgentCodeIn,
		--CASE WHEN 
		--	ma.wAgentCodeIn IS NOT NULL AND DATEDIFF(DAY,DATEADD(DAY,wCreditExpireDay,CONVERT(DATE,@sCurDateTime)),CONVERT(DATE,dbo.fnUTC8Now()) ) > 0 
		--THEN
		--	'Y'
		--ELSE 
		--	'N'
		--END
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
	 
	 ORDER BY wCurDateTime DESC
END
GO
