SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetFinanceAppsAccountInfo]
(
/*
   Table: AgentBankLst (Insert/Update/Delete)

	--  登入 --
	EXEC [spa].[SetFinanceAppsAccountInfo]
	"I",
	N'{
		"wDialCode" : "853",
		"wTel"	: "66663300",
		"wAgentCodeIn": "1000010016",
		"wActionType": "APPS_LOGIN",
		"wActionStatus": "S",
		"wRefRid": 0
	}', "MACAU",
	0, "error",0


	--  轉賬 --
	EXEC [spa].[SetFinanceAppsAccountInfo]
	"I",
	N'{
		"wDialCode" : "853",
		"wTel"	: "66663300",
		"wAgentCodeIn": "1000010016",
		"wActionType": "APPS_TRANSFER",
		"wActionStatus": "S",
		"wRefRid": 0
	}',
	0, "error",0

	--  重設登入密碼 --
	EXEC [spa].[SetFinanceAppsAccountInfo]
	"I",
	N'{
		"wDialCode" : "853",
		"wTel"	: "66663300",
		"wAgentCodeIn": "1000010016",
		"wActionType": "RESET_LOGIN_PW",
		"wActionStatus": "S",
		"wRefRid": 0
	}',
	0, "error",0

	--  密碼認證 --
	EXEC [spa].[SetFinanceAppsAccountInfo]
	"I",
	N'{
		"wDialCode" : "853",
		"wTel"	: "66663300",
		"wAgentCodeIn": "1000010016",
		"wActionType": "PW_AUTH",
		"wActionStatus": "F",
		"wRefRid": 0
	}',
	0, "error",0

	--  重設交易認證密碼 --
	EXEC [spa].[SetFinanceAppsAccountInfo]
	"I",
	N'{
		"wDialCode" : "853",
		"wTel"	: "66663300",
		"wAgentCodeIn": "1000010016",
		"wActionType": "RESET_TRAN_PW",
		"wActionStatus": "F",
		"wRefRid": 0
	}',
	0, "error",0

*/
	@pActionType			CHAR(1), -- I/U/D
	@pJsonData				NVARCHAR(MAX),
	@pErrCode				INT = 0 OUTPUT ,
	@pErrMsg				NVARCHAR(200) OUTPUT,
	@pReturnRID				BIGINT OUTPUT
)
AS

BEGIN
	SET NOCOUNT ON;

	DECLARE @sBeginTranCount		INT = 0,
	        @sMainCompNo			INT = 33,
			@sNow                   DATETIME2 = dbo.fnUTC8Now()

	SET @sBeginTranCount = @@trancount;
	SET @pErrCode = 0;
	SET @pErrMsg = '';
	
	BEGIN TRY
		SELECT
			*
		INTO
			#sDataSet_FinanceAppsAccountInfo
		FROM OPENJSON(@pJsonData) 
		WITH (
				wRowID            BIGINT,
				--CrtTimestamp	  DATETIME2(7),
				wDialCode		  VARCHAR(5),
				wTel			  VARCHAR(20),
				wAgentCodeIn	  VARCHAR(14),
				wActionType		  VARCHAR(20),
				wActionStatus	  CHAR(1),
				wRefRid			  BIGINT,
				wAppType		  VARCHAR(20) 	--2021 Add AppType	
		)

		/* FinanceAppsAccountInfo - (Insert) */ 
		IF @pActionType = 'I' 
		BEGIN
			INSERT SUNERP.dbo.FinanceAppsAccountInfo
			(
				CrtTimestamp,
				DialCode,
				Tel,
				AgentCodeIn,
				ActionType,
				ActionStatus,
				RefRid,
				AppType
			)
			SELECT	@sNow AS CrtTimestamp,
					sdsabl.wDialCode AS DialCode,
					sdsabl.wTel AS Tel,
					sdsabl.wAgentCodeIn AS AgentCodeIn,
					sdsabl.wActionType AS ActionType,
					sdsabl.wActionStatus AS ActionStatus,
					sdsabl.wRefRid AS RefRid,
					sdsabl.wAppType AS AppType
			FROM #sDataSet_FinanceAppsAccountInfo sdsabl		

			SET @pReturnRID = (SELECT SCOPE_IDENTITY() AS RowID);
		END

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
	 END CATCH

	IF object_id('tempdb..#sDataSet_FinanceAppsAccountInfo') IS NOT NULL
		DROP TABLE #sDataSet_FinanceAppsAccountInfo

END

--SELECT '[SetFinanceAppsAccountInfo]' , @pErrMsg, @pReturnRID
GO
