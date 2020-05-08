SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[CheckOperateGameSite]
(
	/*
	版面:營運場地記錄	
	Remark: 用於檢查OperateDtl中是否已綁定場地 		@   function
	
	DECLARE @pReturn BIT 
	EXEC [spq].[CheckOperateGameSite] '265',@pReturn OUTPUT
	SELECT @pReturn
	*/	
	@pGameSite VARCHAR(30),
    @pReturn AS	BIT OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;			
	SET @pReturn = 0;

		IF ISNULL(@pGameSite,'')<>'' BEGIN

			SELECT @pReturn = COUNT(RowID) FROM dbo.eOperateTranDtl WHERE wGameSite = @pGameSite

		END
		
	RETURN
END






GO
