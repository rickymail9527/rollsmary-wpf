SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_UpdateLivePitRequest]
(
		@pUUID					VARCHAR(30),
		@pActionType			CHAR(30) = '',
		@pErrCode				INT = 0 OUTPUT ,
		@pErrMsg				NVARCHAR(200) OUTPUT
	
	/*
	   Finance App
	   13.2 Cancel Live Pit Request  戶口交易-取消戶口交易服務

	   EXEC [apiGet].[Finance_UpdateLivePitRequest] '20200924102929250_9700_PIT','CANCEL_PIT_RECORD', 0, 'err'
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
	--SELECT * FROM dbo.FinanceAppsPitRequest falpr 
	--return

	SET @pJsonData =  (
		SELECT
			wUUID = @pUUID
		FOR JSON PATH
	);

	IF (SELECT COUNT(fapr.RowID) FROM dbo.FinanceAppsPitRequest fapr WHERE fapr.RequestType = 'LIVE' AND fapr.UUID = @pUUID) < 1
	BEGIN
		SET @pErrCode = 1006;
		SET @pErrMsg = 'ERR_RECORD_NOT_EXIST';
		RAISERROR(@pErrMsg,16,1);
	END	

	EXEC SUNERP.spa.SetProcessFinanceAppsPitRequest @pActionType = @pActionType,                 -- char(30)
	                                                @pJsonData =  @pJsonData,                  -- nvarchar(max)
	                                                @pErrCode = @pErrCode OUTPUT,      -- int
	                                                @pErrMsg = @pErrMsg OUTPUT,        -- nvarchar(200)
	                                                @pReturnRID = @pReturnRID OUTPUT,  -- bigint
	                                                @pReturnUUID = @pReturnUUID OUTPUT -- varchar(30)

	----return
	SELECT *
	FROM dbo.FinanceAppsPitRequest falpr 
	WHERE falpr.UUID = @pReturnUUID
	

END

GO
