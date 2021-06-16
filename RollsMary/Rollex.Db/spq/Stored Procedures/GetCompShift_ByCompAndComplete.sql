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
	SELECT TOP 1
        cs.wDate, cs.wShift
	FROM eCompShift AS cs
	WHERE cs.wCompNo = @pCompNo AND cs.wComplete = @pComplete
END