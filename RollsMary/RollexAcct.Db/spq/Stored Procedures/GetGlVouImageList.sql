CREATE PROCEDURE [spq].[GetGlVouImageList]
	@pVouId int,
	@pVouDtlId int
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @count INT = 0
	SELECT @count = COUNT(*)
	FROM dbo.GlVouImage as gi
	WHERE gi.wVouDtlId = @pVouDtlId
	IF @count <= 0 BEGIN
		SELECT  RowID ,
				wVouId ,
				wVouDtlId ,
				wImageId ,
				wData ,
				wUpdBy ,
				wUpdDt	 
		FROM dbo.GlVouImage as gi
		WHERE gi.wVouId = @pVouId
	END
	ELSE BEGIN
		SELECT  RowID ,
				wVouId ,
				wVouDtlId ,
				wImageId ,
				wData ,
				wUpdBy ,
				wUpdDt	 
		FROM dbo.GlVouImage as gi
		WHERE gi.wVouDtlId = @pVouDtlId
	END
END
