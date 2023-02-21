create PROCEDURE [spq].[GetAgentCardCreditTran_ByCardCodeIn]
	@pCardCodeIn varchar(14),
	@pYear varchar(4),
	@pMonth varchar(2)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT
		RowID,
		wCardCodeIn,
		wYear,
		wMonth,
		wCreditAmt,
		wUpdBy,
		wUpdDt
	FROM
		eAgentCardCreditTran		
	WHERE 
		wYear = @pYear
		and wMonth = @pMonth
		and wCardCodeIn = @pCardCodeIn
			
END