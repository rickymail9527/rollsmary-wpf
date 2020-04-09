SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[fnCheckIsDirectCreditAcc]
(
	-- Add the parameters for the function here
	@pAgentCodeIn	NVARCHAR(14),
	@pShareGrp		NVARCHAR(10),
	@pShareLevel	INT,
	@pType			VARCHAR(50),
	@pAgentLevel	INT,
	@pIOUContractNo VARCHAR(50)
)
RETURNS CHAR(1)
AS
BEGIN
	-- Declare the return variable here
	DECLARE @sIsDirectCreditAcc CHAR(1)
	DECLARE @sCapitalAmt DECIMAL(18, 4)

	-- Get Agent Capital amount.
	SELECT @sCapitalAmt = SUM(ISNULL(ab.wCapitalAmt, 0) + ISNULL(ab.wForeignCapitalAmt, 0))
	FROM mAgentBal ab
	WHERE ab.wAgentCodeIn = @pAgentCodeIn
	GROUP BY ab.wAgentCodeIn

	/*Remark by mark 2016-08-22 OP#3676
	IF (@pShareLevel > 1)
	BEGIN 
		set @sIsDirectCreditAcc = 'N'
	END
	ELSE
	BEGIN
	*/
		-- Add the T-SQL statements to compute the return value here
		--SET @sIsDirectCreditAcc = CASE WHEN (
		--				(
		--					@pShareGrp IN ('AA', 'XX', 'ZZ', 'EO', 'JJ', 'XBD')
		--					AND @pType = 'AGENT'
		--					AND @pAgentLevel = 3
		--					)
		--				OR @pIOUContractNo <> ''
		--				OR @sCapitalAmt > 0
		--				) THEN 'Y' ELSE 'N' END

		-- OP#9361, only check @pIOUContractNo
		SET @sIsDirectCreditAcc = CASE WHEN @pIOUContractNo <> '' THEN 'Y' ELSE 'N' END

	--END

	-- Return the result of the function
	RETURN @sIsDirectCreditAcc

END
GO
