SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE FUNCTION [dbo].[fnGetCashCustByAgent]
(
	-- Add the parameters for the function here
	@pAgentCodeIn VARCHAR(14)

)
RETURNS VARCHAR(1)
AS
BEGIN
	DECLARE @sIsCashCustomer VARCHAR(1) = 'Y'

	;WITH cteAgent AS (
		SELECT ma.wAgentCodeIn, 
		ma.wIsDirectCreditAcc
		FROM dbo.mAgentLevel mal 
		INNER JOIN dbo.mAgent ma
		ON mal.wLvlAgentCodeIn = ma.wAgentCodeIn
		WHERE mal.wAgentCodeIn = @pAgentCodeIn 
		AND mal.wExpireYearMth = ''
	), cteCapital AS (
		SELECT ma.wAgentCodeIn, 
		SUM(ISNULL(mab.wCapitalAmt,0)) AS wCapitalAmt 
		FROM cteAgent ma
		LEFT JOIN dbo.mAgentBal mab
		ON ma.wAgentCodeIn = mab.wAgentCodeIn
		AND mab.wCapitalAmt > 0	
		GROUP BY ma.wAgentCodeIn
	), cteCredit AS (
		SELECT ma.wAgentCodeIn, 
		SUM(ISNULL(ect.wCreditAmt,0) + ISNULL(ect.wCreditCapitalAmt,0)) AS wCreditAmt
		FROM cteAgent ma
		LEFT JOIN dbo.eCreditTran ect
		ON ma.wAgentCodeIn = ect.wAgentCodeIn
		AND ect.wStatus = 'O'
		GROUP BY ma.wAgentCodeIn
	)

	SELECT @sIsCashCustomer = 'N'
	FROM cteAgent ma
	INNER JOIN cteCapital cp
	ON ma.wAgentCodeIn = cp.wAgentCodeIn
	INNER JOIN cteCredit ct
	ON ma.wAgentCodeIn = ct.wAgentCodeIn
	WHERE ma.wIsDirectCreditAcc = 'Y'
	OR wCapitalAmt > 0
	OR ct.wCreditAmt > 0

	RETURN @sIsCashCustomer;

END
GO
