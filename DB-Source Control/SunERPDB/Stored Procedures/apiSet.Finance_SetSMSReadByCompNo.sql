SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[Finance_SetSMSReadByCompNo]
(
	@pDialCode 			VARCHAR(5) = '',
	@pTel	  			VARCHAR(20) = '',		
	@pCompNo			INT = 0,
	@pAppType			VARCHAR(20),
	@pErrCode			INT				OUTPUT,
    @pErrMsg			NVARCHAR(200)	OUTPUT

	/*
	   Finance App
	   10.9 Set SMS As Read By CompNo 訊息功能-設置已讀訊息 (按場館)

	   EXEC [apiSet].[Finance_SetSMSReadByCompNo]  '853' , '66663300', 10,'', 0,''
	*/
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE @pJsonData				NVARCHAR(MAX),
			@pTotalUnread			BIGINT,
			@pUnreadRowID			BIGINT;

	DECLARE @pReturnRID BIGINT;

	------------------
	/* Checking Parm */
	IF ISNULL(@pDialCode,'') = '' OR ISNULL(@pTel,'') = '' OR ISNULL(@pCompNo,'') = ''
	BEGIN
		SET @pErrCode = 1000;
		SET @pErrMsg = 'ERR_REQUIRED_ATTR_MISSING';
		RAISERROR(@pErrMsg,16,1);
	END	
	ELSE IF (SELECT COUNT(mc.wCompNo) FROM RollsMary.dbo.mCompany mc WHERE mc.wCompNo = @pCompNo OR @pCompNo IN (9990, 9991, 9992, 9994)) < 1
	BEGIN
		SET @pErrCode = 9042;
		SET @pErrMsg = 'ERR_COMPNO_NOT_EXISTS';
		RAISERROR(@pErrMsg,16,1);
	END	
	------------------
	--/* DBML*/
	--SELECT TOP 1 RowID,
 --          DialCode,
 --          Tel,
 --          CompNo,
 --          CrtTimestamp,
 --          MessageId,
 --          IsReaded,
 --          Acknowledge,
 --          ReadDT,
 --          AcknowledgeDT 
	--FROM dbo.FinanceAppsSMS fasms 
	--RETURN	
	------------------
	SET @pJsonData =  (
		SELECT
			wDialCode = @pDialCode,
			wTel = @pTel,
			wCompNo = @pCompNo,
			wIsReaded = 'Y',
			wReadDT = dbo.fnUTC8Now()	
		FOR JSON PATH
	);


	 EXEC SUNERP.spa.SetProcessFinanceAppsSMS @pActionType = 'UPDATE_SMS_AS_READ_BY_COMPNO',               -- char(30)
	                                          @pJsonData = @pJsonData,                -- nvarchar(max)
											  @pAppType = @pAppType,
	                                          @pErrCode = @pErrCode OUTPUT,    -- int
	                                          @pErrMsg = @pErrMsg OUTPUT,      -- nvarchar(200)
	                                          @pReturnRID = @pReturnRID OUTPUT -- bigint

	------------------
	SELECT TOP 1 RowID,
           DialCode,
           Tel,
           CompNo,
           CrtTimestamp,
           MessageId,
           IsReaded,
           Acknowledge,
           ReadDT,
           AcknowledgeDT 
	FROM dbo.FinanceAppsSMS fasms 
	WHERE (fasms.DialCode = @pDialCode  OR ISNULL(@pDialCode,'') = '')
		   AND (fasms.Tel = @pTel OR ISNULL(@pTel,'') = '')  
		   AND (fasms.CompNo = @pCompNo OR ISNULL(@pCompNo,'') = '' OR ISNULL(@pCompNo,0) = 0)    


	IF object_id('tempdb..#sDataSet_FinanceAppsSMS') IS NOT NULL
	DROP TABLE #sDataSet_FinanceAppsSMS

END


GO
