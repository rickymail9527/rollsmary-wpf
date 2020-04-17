SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTelebetTranListCount] (
	/*
		exec [spq].[GetTelebetTranListCount] 30
		Remark:用於顯示RollsMary MainPage 最下面的e城結算提示燈的數字
	*/
	@pCompNo AS INT
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT COUNT(1) AS RecCount,
		   MAX(tt.UpdDT) AS UpdDt
	FROM dbo.TelebetTran tt WITH(NOLOCK)
	WHERE tt.CompNo = @pCompNo AND 
		  tt.SysStage = '308'
END
GO
