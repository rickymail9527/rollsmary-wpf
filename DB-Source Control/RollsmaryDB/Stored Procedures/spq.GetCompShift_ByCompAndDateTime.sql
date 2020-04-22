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

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pDateTime)
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheCompShift VARCHAR(1);

	SET @sTable = 'eCompShift';
	SET @sDateTime = @pDateTime;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheCompShift OUTPUT; 

	;WITH cteAllCompShift
	AS (
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp 
		FROM dbo.eCompShift AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp 
		FROM arch.vwCompShift AS vct WITH (nolock) WHERE @sUseArcheCompShift = 'Y'
	)
	SELECT TOP 1 RowID, wCompNo, wCageCodeIn, wDate, wShift, wStartDateTime, wEndDateTime, wComplete, wUpdBy, wUpdDt, wLineGrp 
		FROM cteAllCompShift
		WHERE wCompNo = @pCompNo AND wStartDateTime <= @pDateTime AND @pDateTime <= ISNULL(wEndDateTime, dbo.fnUTC8Now()) AND wLineGrp = '';
END
GO
