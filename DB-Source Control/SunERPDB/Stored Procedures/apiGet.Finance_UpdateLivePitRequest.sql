SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_UpdateLivePitRequest]
(
		@pUUID					VARCHAR(30),
		@pActionType			CHAR(30) = 'CANCEL_LIVE_RECORD',
		@pErrCode				INT = 0 OUTPUT ,
		@pErrMsg				NVARCHAR(200) OUTPUT
	
	/*
	   Finance App
	   13.2 Cancel Live Pit Request  戶口交易-取消戶口交易服務

	   EXEC [apiGet].[Finance_UpdateLivePitRequest] '20200915091606777_9700_PIT','CANCEL_LIVE_RECORD', 0, 'err'
	*/
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE @pJsonData				NVARCHAR(MAX);

	DECLARE @pReturnRID				BIGINT,
			@pReturnUUID			VARCHAR(34);

	/* DBML*/
	--SELECT * FROM dbo.FinanceAppLivePitRequest falpr 

	SET @pJsonData =  (
		SELECT
			wUUID = @pUUID
		FOR JSON PATH
	);

	
	EXEC SUNERP.spa.SetProcessFinanceAppLivePitRequest @pActionType = @pActionType,                -- char(30)
	                                                   @pJsonData = @pJsonData,                 -- nvarchar(max)
	                                                   @pErrCode = @pErrCode OUTPUT,    -- int
	                                                   @pErrMsg = @pErrMsg OUTPUT,      -- nvarchar(200)
	                                                   @pReturnRID = @pReturnRID OUTPUT ,-- bigint
													   @pReturnUUID = @pReturnUUID OUTPUT

	--return
	SELECT *
	FROM dbo.FinanceAppLivePitRequest falpr 
	WHERE falpr.UUID = @pReturnUUID
	

END

GO
