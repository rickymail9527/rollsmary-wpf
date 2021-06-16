SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRemittanceTranExchangeCount]

/*
	exec [spq].[GetRemittanceTranExchangeCount] 70, '7000000001'
	*/

	@pCompNo		INT,
	@pCageCodeIn	varchar(14)
AS
BEGIN

	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE 	
	@sCompNo		INT = @pCompNo,
	@sCageCodeIn	varchar(14) = @pCageCodeIn

	/*
	DECLARE @sResult TABLE
	(
		RequestCount INT
	)
	--*/


	SELECT COUNT(RowID) AS ExchangeCount
	FROM dbo.RemittanceTranExchange
	WHERE RecStatus IN ('A', 'R')
	--AND CompNo = @sCompNo 
	AND CageCodeIn = @sCageCodeIn



END



GO
