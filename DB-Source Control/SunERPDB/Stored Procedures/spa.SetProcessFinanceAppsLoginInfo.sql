SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetProcessFinanceAppsLoginInfo]
(
	/*
		API Table
		Remark:密碼登入

		Exec [spa].[SetProcessFinanceAppsLoginInfo] 'UPDATE_LOGIN_INFO' ,
		N'{"TestMode":0,"NonceToken":"","LastUpdDT":""}',
		N'{"DialCode":"852","Tel":"96054052","AgentCodeIn":"10000000015883","AppsPassword":"","AppsPrivatePassword":"","RecordState":"U","NeedSpecialOTP":"Y"}',
		97, 0 , '0'


	*/
	@pActionType			CHAR(30), --
	@pBaseJson				NVARCHAR(MAX),--TestMode,NonceToken & LastUpdDT
	@pJsonData				NVARCHAR(MAX),
	@pMainCompNo			 INT,  	  
	@pErrCode				INT = 0 OUTPUT,
	@pErrMsg				NVARCHAR(200) OUTPUT
)
AS

BEGIN
	SET NOCOUNT ON;


	DECLARE @sBeginTranCount		INT = 0,
	        @sMainCompNo			INT = 33;


	SET @sBeginTranCount = @@trancount;
	SET @pErrCode = 0;
	SET @pErrMsg = '';

	BEGIN TRY
		----//dbml
		--SELECT * FROM dbo.FinanceAppsLoginInfo fali
		--RETURN	 

		CREATE TABLE #sDataSet_SetFinanceAppsLoginRQData(
			DialCode		VARCHAR(5),
			Tel				VARCHAR(20),
			AgentCodeIn		VARCHAR(14),
			NeedSpecialOTP  NVARCHAR(1),
			InactiveLogout	VARCHAR(1),
			NeedAuth		VARCHAR(1)
		); 

		INSERT #sDataSet_SetFinanceAppsLoginRQData
		(
		    DialCode,
		    Tel,
		    AgentCodeIn,
		    NeedSpecialOTP,
			InactiveLogout,
			NeedAuth
		)
		SELECT  
			 DialCode,
		    Tel,
		    AgentCodeIn,
		    NeedSpecialOTP,
			InactiveLogout,
			NeedAuth
		FROM OPENJSON(@pJsonData) 
		WITH (
			DialCode		VARCHAR(5),
			Tel				VARCHAR(20),
			AgentCodeIn		VARCHAR(14),
			NeedSpecialOTP  NVARCHAR(1),
			InactiveLogout	VARCHAR(1),
			NeedAuth		VARCHAR(1)
		);

		IF (SELECT COUNT(faai.Tel) 
			FROM dbo.FinanceAppsLoginInfo faai 
			INNER JOIN #sDataSet_SetFinanceAppsLoginRQData rqdata ON  rqdata.DialCode = faai.DialCode AND rqdata.Tel = faai.Tel) <1
		BEGIN
			SET @pErrCode = 1006;
			SET @pErrMsg = 'ERR_RECORD_NOT_EXIST';
			RAISERROR(@pErrMsg,16,1);
		END	


	
		/* SetFinanceAppsLoginInfo - (UPDATE_LOGIN_INFO) */ 

		IF @pActionType = 'UPDATE_LOGIN_INFO' 
		BEGIN
			
			EXEC SUNERP.spa.SetFinanceAppsLoginInfo @pBaseJson = @pBaseJson,             -- nvarchar(max)
			                                        @pJson = @pJsonData,                 -- nvarchar(max)
			                                        @pMainCompNo = @pMainCompNo,             -- int
			                                        @pErrCode = @pErrCode OUTPUT, -- int
			                                        @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			
		END

		SELECT * FROM dbo.FinanceAppsLoginInfo faai 
		INNER JOIN #sDataSet_SetFinanceAppsLoginRQData rqdata ON rqdata.DialCode = faai.DialCode AND rqdata.Tel = faai.Tel


		------------------------------------------------------------------------------------------------------
		
    END TRY
	BEGIN CATCH
			DECLARE @sErrorNum			INT,
					@sCatchErrorMessage NVARCHAR(4000),
					@xstate				INT,
					@sProcedureName		VARCHAR(100),
					@sRtnCodeLog		INT,
					@sErrMessageLog		NVARCHAR(4000);
        
            SET  @sErrorNum = ERROR_NUMBER();
            SET	 @sCatchErrorMessage = ERROR_MESSAGE();
			SET	 @xstate = XACT_STATE();
            SET  @sProcedureName = OBJECT_NAME(@@PROCID);
		
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
            SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);
		
            IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate <> 0
                        ROLLBACK;
		
                    -- Write Log
                    EXEC spa.WriteErrorLog 0, 0, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;
	 END CATCH;


END

--SELECT '[SetProcessFinanceAppsLoginInfo]' , @pErrMsg


GO
