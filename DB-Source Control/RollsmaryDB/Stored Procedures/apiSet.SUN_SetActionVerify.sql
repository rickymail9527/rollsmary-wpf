SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[SUN_SetActionVerify]
(
/*
	1.1 Set Play Actions:  RollsMary.WebAPI.SUN/apiSUN/v1/ActionVerify

	EXEC [apiSet].[SUN_SetActionVerify] 100001,'S','' ,''
*/ 
	@pGuid VARCHAR(200),
	@pRequestRid BIGINT,
	@pResult VARCHAR(1),
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(1000) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	SET @pErrCode = 1;
	SET @pErrMsg = '';
	IF NOT EXISTS(SELECT 1 FROM dbo.eIVRActionVerifyRequest WHERE RowID = @pRequestRid AND wGuid = @pGuid)
	BEGIN
	  SET @pErrCode = 0;
	  SET @pErrMsg = 'Error: RequestId Not Found';
	 RETURN 0;
	END
	
	UPDATE dbo.eIVRActionVerifyRequest 
	SET wStatus = @pResult, wUpdDt = dbo.fnUTC8Now() 
	WHERE  RowID = @pRequestRid AND wGuid = @pGuid
END

GO
