SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCompShift_ByCompAndDateTime]
(
	@pCompNo	AS int,
	@pDateTime	AS datetime2(7)
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sUseArch VARCHAR(1)
	SELECT @sUseArch = dbo.fnGetUseArch(@pDateTime)

	;WITH cteAllCompShift
	AS (
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp 
		FROM dbo.eCompShift AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp 
		FROM arch.vwCompShift AS vct WITH (nolock) WHERE @sUseArch = 'Y'
	)
	SELECT TOP 1 RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp 
		FROM cteAllCompShift
		WHERE wCompNo = @pCompNo AND wStartDateTime <= @pDateTime AND @pDateTime <= ISNULL(wEndDateTime, dbo.fnUTC8Now()) AND wLineGrp = '';
END
GO
