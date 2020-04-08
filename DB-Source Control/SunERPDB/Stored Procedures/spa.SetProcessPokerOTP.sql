SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessPokerOTP]
/*
*/
(
    @pPokerAgentRowID	    BIGINT,
	@pDialCode              VARCHAR(5),  
    @pTel                   VARCHAR(20),
	@pAction				VARCHAR(50),	--SET (Set OTP), CHECK (Check OTP / Captcha), UPDATE (Update Captcha)
	@pPassword				INT,
	@pCaptcha               VARCHAR(10),
    @pErrCode				INT = 0 OUTPUT,
    @pErrMsg				NVARCHAR(200) OUTPUT

)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
    	@sBeginTranCount		INT = 0,
		@sPokerOTPXML			XML,
		@sNow DATETIME2(7) = dbo.fnUTC8Now();

	--for dbml		
    /*
	DECLARE @dbml AS TABLE(
		RowID bigint
	)
	SELECT * FROM  @dbml
	RETURN 
	--	*/
	--dbml
	
	DECLARE @RtnResult TABLE (
		RequestID bigint not null,
		OneTimePassword int
	);
	
	/*
	SELECT *
	FROM @RtnResult;
	RETURN;
	--*/
	
	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
			IF @pAction = 'SET' BEGIN
				SET @sPokerOTPXML = (
					SELECT po.RowID,
						po.PokerAgentRID,
						po.DialCode,
						po.Tel,
						po.OTP,
						po.FailCount,
						'T' AS RecStatus,
						'EXPIRED' AS RecStage,
						po.UpdBy,
						@sNow AS UpdDT,
						po.CrtBy,
						po.CrtTimestamp,
						po.Captcha,
						'U' AS RecordState
					FROM dbo.PokerOTP AS po WHERE (po.PokerAgentRID = @pPokerAgentRowID OR po.PokerAgentRID =0) AND po.DialCode = @pDialCode AND po.Tel = @pTel 
					FOR XML RAW('Record'), ROOT('DataSet')
				) 	

				EXEC spa.SetPokerOTP @pXML = @sPokerOTPXML,                 -- xml
				                       @pMainCompNo = 10,             -- int
				                       @pTestMode = 0,               -- int
				                       @pNonceToken = '',            -- varchar(64)
				                       @pErrCode = @pErrCode OUTPUT, -- int
				                       @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

				declare @sPwd INT
				
				--Random Number (100000 to 999999)
				----------------------------------------------------------------------------------------
				DECLARE @Random INT;			
				DECLARE @sMinNo INT
				DECLARE @sMaxNo INT; 
				DECLARE @sRowID BIGINT;			
				SET @sMinNo = 100000 ---- The lowest random number
				SET @sMaxNo = 999999 ---- The highest random number
				SELECT @Random = ROUND(((@sMaxNo - @sMinNo -1) * RAND() + @sMinNo), 0)
				--------------------------------------------------------------------------

				EXEC spa.GetRowID 10, 'PokerOTP', @sRowID OUTPUT;  

				set @sPwd = @Random
		
				--IF (SELECT COUNT(1) FROM PokerOTP po WHERE (po.PokerAgentRID = @pPokerAgentRowID AND po.PokerAgentRID=0) AND po.DialCode = @pDialCode AND po.Tel = @pTel  AND po.CrtTimestamp BETWEEN DATEADD(HOUR,-3,@sNow) AND @sNow) >= 3 BEGIN
				--	SET @pErrCode = '1001';
				--	SET @pErrMsg = N'三小時內已超過驗證上限';
				--	RAISERROR (@pErrMsg, 16, 1);     
				--END
			
				--IF (SELECT COUNT(1) FROM PokerOTP po WHERE po.PokerAgentRID = 0 AND po.DialCode = @pDialCode AND po.Tel = @pTel AND po.UpdDT BETWEEN DATEADD(MINUTE,-2,@sNow) AND @sNow) >= 1 BEGIN
				--	SET @pErrCode = '422';
				--	SET @pErrMsg = N'Too many send code attempts. Please try again in 119 seconds.';
				--	RAISERROR (@pErrMsg, 16, 1);     
				--END
			
				
				SET @sPokerOTPXML = (
					SELECT @sRowID AS RowID,
						@pPokerAgentRowID AS PokerAgentRID,
						@pDialCode AS DialCode,
						@pTel AS Tel,
						@sPwd AS OTP,
						0 AS FailCount,
						'A' AS RecStatus,
						'PENDING' AS RecStage,
						0 AS UpdBy,
						@sNow AS UpdDT,
						0 AS CrtBy,
						@sNow AS CrtTimestamp,
						@pCaptcha AS Captcha,
						'I' AS RecordState
					FOR XML RAW('Record'), ROOT('DataSet')
				) 	
				EXEC spa.SetPokerOTP @pXML = @sPokerOTPXML,                 -- xml
				                       @pMainCompNo = 10,             -- int
				                       @pTestMode = 0,               -- int
				                       @pNonceToken = '',            -- varchar(64)
				                       @pErrCode = @pErrCode OUTPUT, -- int
				                       @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

				SELECT @sRowID AS RequestID,
				   @sPwd as OneTimePassword
			END
			ELSE IF @pAction = 'CHECK' BEGIN
				IF (SELECT COUNT(1) FROM dbo.PokerOTP AS po WHERE (po.PokerAgentRID = @pPokerAgentRowID OR po.PokerAgentRID =0) AND 
					po.DialCode = @pDialCode AND po.Tel = @pTel AND po.RecStatus = 'A') > 0
				BEGIN
					SELECT po.RowID AS RequestID,
						0 AS OneTimePassword
					FROM dbo.PokerOTP AS po WHERE (po.PokerAgentRID = @pPokerAgentRowID OR po.PokerAgentRID = 0) AND po.DialCode = @pDialCode AND po.Tel = @pTel 
					AND po.RecStatus = 'A' AND po.OTP = @pPassword AND (po.Captcha = '' OR po.Captcha = ISNULL(@pCaptcha,''))

					DECLARE @sFailCount INT, @sRecStatus CHAR(1), @sRecStage VARCHAR(10), @pIsCheckSuccess VARCHAR(10)

					SELECT 
						@sRowID = po.RowID,
						@sFailCount = IIF(po.OTP = @pPassword,po.FailCount,po.FailCount + 1),
						@sRecStatus = IIF(po.OTP = @pPassword AND (po.Captcha = '' OR po.Captcha = ISNULL(@pCaptcha,'')), 'T',IIF(po.FailCount + 1 = 3,'T',po.RecStatus)),
						@sRecStage = IIF(po.OTP = @pPassword AND (po.Captcha = '' OR po.Captcha = ISNULL(@pCaptcha,'')),'SUCCESS',IIF(po.FailCount + 1 = 3,'EXPIRED',po.RecStage))
					FROM dbo.PokerOTP AS po WHERE (po.PokerAgentRID = @pPokerAgentRowID OR po.PokerAgentRID = 0) AND po.DialCode = @pDialCode AND po.Tel = @pTel AND po.RecStatus = 'A'

					SET @sPokerOTPXML = (
						SELECT po.RowID,
							po.PokerAgentRID,
							po.OTP,
							@sFailCount AS FailCount,
							@sRecStatus AS RecStatus,
							@sRecStage AS RecStage,
							po.UpdBy,
							@sNow AS UpdDT,
							po.Captcha,
							po.CrtBy,
							po.CrtTimestamp,
							'U' AS RecordState
						FROM dbo.PokerOTP AS po WHERE po.PokerAgentRID = @pPokerAgentRowID AND po.Tel = @pTel AND po.RecStatus = 'A'
						FOR XML RAW('Record'), ROOT('DataSet')
					) 	

					EXEC spa.SetPokerOTP @pXML = @sPokerOTPXML,        -- xml
					                       @pMainCompNo = 10,            -- int
					                       @pTestMode = 0,               -- int
					                       @pNonceToken = '',            -- varchar(64)
					                       @pErrCode = @pErrCode OUTPUT, -- int
					                       @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

				END
			END IF @pAction = 'UPDATE' BEGIN
				IF(SELECT COUNT(1) FROM dbo.PokerOTP AS po WHERE (po.PokerAgentRID = @pPokerAgentRowID OR po.PokerAgentRID = 0) AND po.DialCode = @pDialCode 
					AND po.Tel = @pTel AND po.RecStatus = 'A') > 0 BEGIN

					SET @sPokerOTPXML = (
						SELECT po.RowID,
							po.PokerAgentRID,
							po.OTP,
							po.FailCount,
							po.RecStatus,
							po.RecStage,
							po.UpdBy,
							@sNow AS UpdDT,
							po.CrtBy,
							po.CrtTimestamp,
							@pCaptcha AS Captcha,
							'U' AS RecordState
						FROM dbo.PokerOTP AS po WHERE (po.PokerAgentRID = @pPokerAgentRowID OR po.PokerAgentRID = 0) AND po.DialCode = @pDialCode AND po.Tel = @pTel AND po.RecStatus = 'A'
						FOR XML RAW('Record'), ROOT('DataSet')
					) 	

					EXEC spa.SetPokerOTP @pXML = @sPokerOTPXML,        -- xml
					                       @pMainCompNo = 10,            -- int
					                       @pTestMode = 0,               -- int
					                       @pNonceToken = '',            -- varchar(64)
					                       @pErrCode = @pErrCode OUTPUT, -- int
					                       @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				END
			END
			
		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
    		COMMIT
		END


	

    END TRY
    BEGIN CATCH
		DECLARE 
        	@sErrorNum INT, 
            @sCatchErrorMessage NVARCHAR(4000), 
            @xstate INT,
            @sProcedureName VARCHAR(100),
            @sRtnCodeLog INT,
            @sErrMessageLog NVARCHAR(4000)
        
		SELECT 
        	@sErrorNum = ERROR_NUMBER(), 
            @sCatchErrorMessage = ERROR_MESSAGE(), 
            @xstate = XACT_STATE(), 
            @sProcedureName = OBJECT_NAME(@@PROCID)
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
            ROLLBACK;
		END
        
      
    END CATCH

END
GO
