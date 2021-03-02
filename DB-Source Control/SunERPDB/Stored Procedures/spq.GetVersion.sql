SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetVersion] (
	@pType VARCHAR(50),
	@pVersion VARCHAR(50)
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE
	@sType VARCHAR(50) = @pType,
	@sVersion VARCHAR(50) = @pVersion



	SET @sVersion = ISNULL(@sVersion, '')

	SELECT TOP 1 mv.RowID,
		mv.wVersion AS SysVersion,  -- result col name changed to avoid reserved words 
		mv.wForceUpdate AS ForceUpdate,
		mv.wType AS VerType  -- result col name changed to avoid reserved words 
	FROM RollsMary.dbo.mVersion mv
	WHERE (
			mv.wVersion = @sVersion
			OR @sVersion = ''
			)
		AND mv.wType = @sType
	ORDER BY mv.RowID DESC
END

GO
