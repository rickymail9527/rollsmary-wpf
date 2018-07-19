SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE  [apiGet].[LIMO_GetLimoOrderMaxUpdDt]
(	
	/*
		版面：获取辅助Sync LIMO的車務信息到RollsMary，用於市場部的客戶追蹤

		DECLARE @sMaxUpdDt DATETIME
		EXEC [apiGet].[LIMO_GetLimoOrderMaxUpdDt] @sMaxUpdDt OUTPUT
		SELECT @sMaxUpdDt
	*/
	@pMaxUpdDt	DATETIME OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON
	
	SELECT @pMaxUpdDt = CONVERT(DATETIME,MAX(lo.wUpdDt))
	FROM dbo.eLimoOrder lo

	SET @pMaxUpdDt = ISNULL(@pMaxUpdDt,'1979-01-01 00:00:00.000') --因為Limo那邊為null為做處理，所以先默認為1979年
END
GO
