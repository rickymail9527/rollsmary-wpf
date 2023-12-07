SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetProcessFinanceAppsAccountInfo]
(
/*
	/****** Sample  ******/
	
	--  登入 --
	EXEC [spa].[SetProcessFinanceAppsAccountInfo]
	"SET_ACC_ACTION_HIST",
	N'{
		"wDialCode" : "853",
		"wTel"	: "66663300",
		"wAgentCodeIn": "1000010016",
		"wActionType": "APPS_LOGIN",
		"wActionStatus": "S",
		"wRefRid": 0
	}',"MACAU",
	0, "error", 0


	--  轉賬 --
	EXEC [spa].[SetProcessFinanceAppsAccountInfo]
	"SET_ACC_ACTION_HIST",
	N'{
		"wDialCode" : "853",
		"wTel"	: "66663300",
		"wAgentCodeIn": "1000010016",
		"wActionType": "APPS_TRANSFER",
		"wActionStatus": "S",
		"wRefRid": 0
	}',
	0, "error", 0

	--  重設登入密碼 --
	EXEC [spa].[SetProcessFinanceAppsAccountInfo]
	"SET_ACC_ACTION_HIST",
	N'{
		"wDialCode" : "853",
		"wTel"	: "66663300",
		"wAgentCodeIn": "1000010016",
		"wActionType": "RESET_LOGIN_PW",
		"wActionStatus": "S",
		"wRefRid": 0
	}',
	0, "error", 0

	--  密碼認證 --
	EXEC [spa].[SetProcessFinanceAppsAccountInfo]
	"SET_ACC_ACTION_HIST",
	N'{
		"wDialCode" : "853",
		"wTel"	: "66663300",
		"wAgentCodeIn": "1000010016",
		"wActionType": "PW_AUTH",
		"wActionStatus": "F",
		"wRefRid": 0
	}',
	0, "error", 0

	--  重設交易認證密碼 --
	EXEC [spa].[SetProcessFinanceAppsAccountInfo]
	"SET_ACC_ACTION_HIST",
	N'{
		"wDialCode" : "853",
		"wTel"	: "66663300",
		"wAgentCodeIn": "1000010016",
		"wActionType": "RESET_TRAN_PW",
		"wActionStatus": "F",
		"wRefRid": 0
	}',
	0, "error", 0
*/
	@pActionType			CHAR(30),
	@pJsonData				NVARCHAR(MAX),
	--@pAppType				VARCHAR(20), --2021 Add AppType -kim 
	@pErrCode				INT = 0 OUTPUT,
	@pErrMsg				NVARCHAR(200) = '' OUTPUT,
	@pReturnRID				BIGINT = 0 OUTPUT
)
AS

BEGIN
	SET NOCOUNT ON;

	DECLARE	@sDialCode			VARCHAR(5),
			@sTel				VARCHAR(20),
			@sAgentCodeIn		VARCHAR(14),
			@sActionType		VARCHAR(20),
			@sActionStatus		CHAR(1),
			@sRefRid			BIGINT

	DECLARE @sBeginTranCount	INT = 0,
	        @sMainCompNo		INT = 33;

	SET @sBeginTranCount = @@trancount;
	SET @pErrCode = 0;
	SET @pErrMsg = '';

	BEGIN TRY

		SELECT
			*
		INTO
			#sDataSet_ProcessFinanceAppsAccountInfo
		FROM OPENJSON(@pJsonData) 
		WITH (
				wRowID            BIGINT,
				wDialCode		  VARCHAR(5),
				wTel			  VARCHAR(20),
				wAgentCodeIn	  VARCHAR(14),
				wActionType		  VARCHAR(20),
				wActionStatus	  CHAR(1),
				wRefRid			  BIGINT
		)

		/* FinanceAppsAccountInfo - (SET_ACC_ACTION_HIST) */ 
		IF @pActionType = 'SET_ACC_ACTION_HIST' BEGIN

			/* Checking Parm */
			SELECT TOP (1) 
				@sDialCode = faai.wDialCode,
				@sTel = faai.wTel,
				@sActionType = faai.wActionType,
				@sActionStatus = faai.wActionStatus
			FROM #sDataSet_ProcessFinanceAppsAccountInfo faai
			

			IF ISNULL(@sDialCode, '') = '' OR ISNULL(@sTel, '') = '' OR ISNULL(@sActionType, '') = '' OR ISNULL(@sActionStatus, '') = '' BEGIN
				SET @pErrCode = 1000;
				SET @pErrMsg = 'ERR_REQUIRED_ATTR_MISSING';
				RAISERROR(@pErrMsg,16,1);
			END

			--ELSE IF (@sActionType = 'APPS_TRANSFER')
			--BEGIN
			--	IF (SELECT COUNT(fatdh.RowID) FROM SUNERP.dbo.FinanceAppsTransferDtlHist fatdh WHERE fatdh.AppsTransferHistRid = @sRefRid) <= 0
			--	BEGIN
			--		SET @pErrCode = 7017;
			--		SET @pErrMsg = 'ERR_REFRID_IS_NOT_EXIST';
			--		RAISERROR(@pErrMsg,16,1);
			--	END	
			--END


			EXEC [spa].[SetFinanceAppsAccountInfo] @pActionType = 'I',              -- char(1)
			                                       @pJsonData = @pJsonData,         -- nvarchar(max)
												   --@pAppType = @pAppType,			--2021 Add AppType -kim 
			                                       @pErrCode = @pErrCode OUTPUT,    -- int
			                                       @pErrMsg = @pErrMsg OUTPUT,      -- nvarchar(200)
			                                       @pReturnRID = @pReturnRID OUTPUT -- bigint


			/*								   
			DECLARE @sInsertJsonData NVARCHAR(MAX),
			        @sUpdateJsonData NVARCHAR(MAX)

			SET @sInsertJsonData = (
				SELECT * 
				FROM #sDataSet_ProcessFinanceAppsAccountInfo faai
				WHERE wRowID = 0
				FOR JSON PATH
			) 

			SET @sUpdateJsonData = (
				SELECT * 
				FROM #sDataSet_ProcessFinanceAppsAccountInfo faai
				WHERE wRowID > 0
				FOR JSON PATH
			) 

			EXEC [spa].[SetFinanceAppsAccountInfo] @pActionType = 'I',              -- char(1)
			                                       @pJsonData = @sInsertJsonData,   -- nvarchar(max)
			                                       @pErrCode = @pErrCode OUTPUT,    -- int
			                                       @pErrMsg = @pErrMsg OUTPUT,      -- nvarchar(200)
			                                       @pReturnRID = @pReturnRID OUTPUT -- bigint
			IF @pErrCode <> 0 BEGIN 
				RAISERROR(@pErrMsg,16,1);
			END 

			-- Update last login record of same device to 
			IF @sUpdateJsonDate IS NOT NULL BEGIN
				EXEC [spa].[SetFinanceAppsAccountInfo] @pActionType = 'U',              -- char(1)
													   @pJsonData = @sUpdateJsonData,   -- nvarchar(max)
													   @pErrCode = @pErrCode OUTPUT,    -- int
													   @pErrMsg = @pErrMsg OUTPUT,      -- nvarchar(200)
													   @pReturnRID = @pReturnRID OUTPUT -- bigint
			END
		*/

		END
		ELSE BEGIN
			SET @pErrCode = 8019;
			SET @pErrMsg = 'ERR_ACTIONTYPE';
			RAISERROR(@pErrMsg,16,1);
		END
		---------------------------------------
	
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
		
            IF ISNULL(@pErrCode, 0) = 0 BEGIN
                SET @pErrCode = 999;
            END
            SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);

			DECLARE @sErrMsg NVARCHAR(max) = @pErrMsg + '|' + @pActionType + '|' + @pJsonData
		
            IF @sBeginTranCount = 0 BEGIN
                IF @xstate <> 0
                    ROLLBACK;
					
                -- Write Log
                EXEC spa.WriteErrorLog 0, 0, 'DB', 'ERROR', @sProcedureName, @sErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
            END;
            ELSE
                THROW;
	 END CATCH;

	IF object_id('tempdb..#sDataSet_ProcessFinanceAppsAccountInfo') IS NOT NULL
		DROP TABLE #sDataSet_ProcessFinanceAppsAccountInfo

END

--SELECT '[SetProcessFinanceAppsAccountInfo]' , @pErrMsg, @pReturnRID
GO
