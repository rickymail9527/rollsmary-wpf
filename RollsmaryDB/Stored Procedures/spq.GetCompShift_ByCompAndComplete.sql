SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Stored Procedure

CREATE PROCEDURE [spq].[GetCompShift_ByCompAndComplete]
(	
	@pCompNo int,
	@pComplete INT = 0
)
AS
BEGIN
SET NOCOUNT ON;
	DECLARE @sCompNoMain INT
	SET @pCompNo = ISNULL(@pCompNo,dbo.fnGetMainCompNo(null, 'mac01'));
	SET @pComplete = ISNULL(@pComplete,0)

	;WITH cteAllCompShift
	AS (
		SELECT RowID, wDate, wShift, wCompNo, wComplete
		FROM dbo.eCompShift AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wDate, wShift, wCompNo, wComplete
		FROM arch.vwCompShift AS vct WITH (nolock) 
	)
	SELECT TOP 1
        cs.wDate, cs.wShift
	FROM cteAllCompShift AS cs
	WHERE cs.wCompNo = @pCompNo AND cs.wComplete = @pComplete
END

GO
