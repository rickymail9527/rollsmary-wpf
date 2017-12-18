CREATE PROCEDURE [spq].[GetCompShift_ByCompAndDateTime]
(
	@pCompNo	AS int,
	@pDateTime	AS datetime2(7)
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT TOP 1 RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp 
		FROM dbo.eCompShift 
		WHERE wCompNo = @pCompNo AND wStartDateTime <= @pDateTime AND @pDateTime <= ISNULL(wEndDateTime, dbo.fnUTC8Now()) AND wLineGrp = '';
END
