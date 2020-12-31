CREATE PROCEDURE [spq].[GetChipIntTmpCount]
	@pYear 					VARCHAR(4), 
	@pMonth 				VARCHAR(2), 
	@pLineGrp 				NVARCHAR(10), 
	@pLocationGrp 			VARCHAR(15),
	@pCount 				INT OUTPUT
AS
BEGIN
	SELECT @pCount = COUNT(*) FROM eChipIntTmp 
	WHERE wYear = @pYear AND wMonth = @pMonth AND wInterest > 0 AND wIsDividend = 'Y' 
		AND wUserLineGrp = @pLineGrp AND (@pLineGrp = '' OR wLocationGrp = @pLocationGrp)
END
