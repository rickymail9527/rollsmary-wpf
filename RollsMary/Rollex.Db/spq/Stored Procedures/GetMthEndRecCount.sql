CREATE PROCEDURE [spq].[GetMthEndRecCount]
	/*
		exec spq.GetMthEndRecCount '', '201512', ''
	*/
	@pLocationGrp	VARCHAR(15),
	@pYearMth		VARCHAR(6),
	@pLineGrp		NVARCHAR(10)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sRowNum INT,
			@sCurrCode VARCHAR(3);

	SELECT @sRowNum = COUNT(RowId)
		FROM [dbo].[eSettleTran]
	WHERE (wLocationGrp In (Select wLocationGrp From mCompany Where wLocationGrp = @pLocationGrp Or @pLocationGrp = '')) AND
		  (wYearMth = @pYearMth) AND
		  (wSettleLineGrp = @pLineGrp)

	SELECT TOP 1 @sCurrCode = wCurrCode
	FROM [dbo].[mCompany]
	WHERE (wStatus = 'A') AND
		  (wLocationGrp = @pLocationGrp)
		
	SELECT @sRowNum AS RowNum,@sCurrCode AS wCurrCode
END
