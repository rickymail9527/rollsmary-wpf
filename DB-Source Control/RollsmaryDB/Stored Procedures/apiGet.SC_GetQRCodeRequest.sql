SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [apiGet].[SC_GetQRCodeRequest] (
	@pGuid VARCHAR(30),
	@pCheckStatus CHAR(1) = 'Y'
	)
AS
BEGIN
	/*
		版面：RollsMary.WebAPI.SC > SC_GetQRCodeRequest
		如果 CheckStatus = 'Y' 要檢查REQUESTID 是否已經使用
		如果用左就RETURN REQUESTID 未用就RETURN 0
	*/
	SET NOCOUNT ON;


	IF	ISNULL(@pCheckStatus,'Y') = 'Y'
	BEGIN
		SELECT CASE WHEN aat.RowID IS NULL THEN 0
			WHEN aat.wStatus = 'O' THEN 0 ELSE qr.wRequestId 
			END AS wRequestId
		FROM dbo.eQRCodeToken qr
		LEFT JOIN dbo.eApiAuthTran aat
		ON qr.wRequestId = aat.RowID 
		WHERE qr.wGuid = @pGuid
	END
	ELSE
	BEGIN
		SELECT qr.wRequestId
		FROM dbo.eQRCodeToken qr
		WHERE qr.wGuid = @pGuid
	END
		
END



GO
