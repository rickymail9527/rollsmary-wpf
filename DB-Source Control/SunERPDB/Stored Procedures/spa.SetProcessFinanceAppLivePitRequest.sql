SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetProcessFinanceAppLivePitRequest]
(
/*
	/****** Sample  ******/
	EXEC [spa].[SetProcessFinanceAppLivePitRequest]
	"SET_LIVE_RECORD",
	N'[{
		"wRowID" : 1,
		"wCompNo" : 10,
		"wCageCodeIn" : "1000000001",
		"wAgentCodeIn" : "1000031235",
		"wCustReferRID" : 1000049257,
		"wCustName" : "戶口姓名 A1",
		"wCustTel" : "26118000",
		"wTranType" : "PAYCOMM",
		"wResponseRemark" : "TEST 3",
		"wAppointmentCode" : "R2Y7H7",
		"wTitle" : "TEST AA",
		"wCurrCode" : "CNY",
		"wAmt" : "12",
		"wUpdBy" : 1000000000,
		"wLoginAgentCodeIn" :"1000000001"
	},{
		"wRowID" : 1,
		"wCompNo" : 10,
		"wCageCodeIn" : "1000000001",
		"wAgentCodeIn" : "1000031235",
		"wCustReferRID" : 1000049257,
		"wCustName" : "戶口姓名 A2",
		"wCustTel" : "26118000",
		"wTranType" : "PAYCOMM",
		"wResponseRemark" : "TEST 3",
		"wAppointmentCode" : "R2Y7H7",
		"wTitle" : "TEST AA",
		"wCurrCode" : "CNY",
		"wAmt" : "12",
		"wUpdBy" : 1000000000,
		"wLoginAgentCodeIn" :"1000000001"
	}]',
	0, "error",0,0

	EXEC [spa].[SetProcessFinanceAppLivePitRequest]
	"CANCEL_LIVE_RECORD",
	N'{
		"wRowID" : 7
	}',
	0, "error",0



*/
	@pActionType			CHAR(30), --
	@pJsonData				NVARCHAR(MAX),
	@pErrCode				INT = 0 OUTPUT,
	@pErrMsg				NVARCHAR(200) OUTPUT,
	@pReturnRID				BIGINT OUTPUT,
	@pReturnUUID			VARCHAR(34) OUTPUT
)
AS

BEGIN
	SET NOCOUNT ON;


	DECLARE @sBeginTranCount		INT = 0,
	        @sMainCompNo			INT = 33;

	DECLARE	@sRowID					BIGINT,
			@sDialCode				VARCHAR(5),
			@sTel					VARCHAR(20),
			@sAgentCodeIn			VARCHAR(14),
			@sCompNo				INT,
			@sIsReaded				CHAR(1),
			@sAcknowledge			CHAR(1),
			@sMessageId				VARCHAR(14)



	SET @sBeginTranCount = @@trancount;
	SET @pErrCode = 0;
	SET @pErrMsg = '';

	BEGIN TRY

		SELECT
			*
		INTO
			#sDataSet_FinanceAppLivePitRequestProcess
		FROM OPENJSON(@pJsonData) 
		WITH (
				wRowID				BIGINT,
				wQRCodeID			NVARCHAR(20),
				wCompNo				INT,
				wCageCodeIn			VARCHAR(14),
				wAgentCodeIn		VARCHAR(14),
				wCustReferRID		BIGINT,
				wCustName			NVARCHAR(50),
				wCustTel			VARCHAR(20),
				wTranType			VARCHAR(20),
				wResponseRemark		NVARCHAR(2000),
				wAppointmentCode	VARCHAR(14),
				wTitle				NVARCHAR(50),
				wCurrCode			VARCHAR(3),
				wAmt				NUMERIC(18, 4),
				wUpdBy				BIGINT,
				wUpdDT				DATETIME2(7),
				wLoginAgentCodeIn	VARCHAR(14),
				wUUID				VARCHAR(30)
		)



		---------------------------------------
		/* Checking */
		DECLARE @sNumOfInsert INT = 0, @sNumOfUpdate INT = 0, @sNumOfAgentCodein INT = 0;;

		-- insert or update in a single query  
		SET @sNumOfInsert = (SELECT COUNT(wRowID) FROM #sDataSet_FinanceAppLivePitRequestProcess WHERE wRowID = 0)
		SET @sNumOfUpdate = (SELECT COUNT(wRowID) FROM #sDataSet_FinanceAppLivePitRequestProcess WHERE wRowID <> 0)

		IF(@sNumOfInsert > 0 AND @sNumOfUpdate> 0)
		BEGIN
				SET @pErrCode = 7018;
				SET @pErrMsg = 'ERR_INVALID_INPUT';
				RAISERROR(@pErrMsg,16,1);
		END	

		-- check agent 
		SET @sNumOfAgentCodein = (SELECT COUNT(*) FROM #sDataSet_FinanceAppLivePitRequestProcess vr WHERE ISNULL(vr.wAgentCodeIn , '0') <> '0' AND vr.wAgentCodeIn <> '')
		IF(@sNumOfAgentCodein > 0)
		BEGIN
			IF(SELECT COUNT(*) FROM RollsMary.dbo.mAgent ma INNER JOIN #sDataSet_FinanceAppLivePitRequestProcess vr ON vr.wAgentCodeIn = ma.wAgentCodeIn) <> @sNumOfAgentCodein
			BEGIN
				SET @pErrCode = 4004;
				SET @pErrMsg = 'ERR_AGENT_NOT_FOUND';
				RAISERROR(@pErrMsg,16,1);
			END
		END

		-- check tran type
		IF(SELECT COUNT(*) FROM  #sDataSet_FinanceAppLivePitRequestProcess vr WHERE vr.wTranType <> 'PAYCOMM'		AND	 vr.wTranType <> 'DEPOSIT'		 AND
																					vr.wTranType <> 'CASHCHECKIN'	AND	 vr.wTranType <> 'MARKERCHECKIN' AND
																					vr.wTranType <> 'WITHDRAWAL') > 0
		BEGIN
				SET @pErrCode = 7018;
				SET @pErrMsg = 'ERR_INVALID_INPUT';
				RAISERROR(@pErrMsg,16,1);
		END	


		/* SetFinanceAppLivePitRequest - (SET_LIVE_RECORD) */ 

		IF @pActionType = 'SET_LIVE_RECORD' 
		BEGIN

			EXEC spa.SetFinanceAppLivePitRequest @pActionType = 'I',               -- char(1)
			                                     @pJsonData = @pJsonData,                -- nvarchar(max)
			                                     @pErrCode = @pErrCode OUTPUT,    -- int
			                                     @pErrMsg = @pErrMsg OUTPUT,      -- nvarchar(200)
			                                     @pReturnRID = @pReturnRID OUTPUT, -- bigint
												 @pReturnUUID = @pReturnUUID OUTPUT
	
		END

		/* SetFinanceAppLivePitRequest - (CANCEL_LIVE_RECORD) */ 
		ELSE IF  @pActionType = 'CANCEL_LIVE_RECORD' 
		BEGIN
			
			IF(SELECT Count(wUUID) FROM #sDataSet_FinanceAppLivePitRequestProcess) <= 0
			BEGIN
				SET @pErrCode = 1000;
				SET @pErrMsg = 'ERR_REQUIRED_ATTR_MISSING';
				RAISERROR(@pErrMsg,16,1);
			END	
			ELSE IF (SELECT Count(UUID) FROM SUNERP.dbo.FinanceAppLivePitRequest WHERE UUID = (SELECT TOP 1 wUUID FROM #sDataSet_FinanceAppLivePitRequestProcess)) <= 0
			BEGIN
				SET @pErrCode = 1006;
				SET @pErrMsg = 'ERR_RECORD_NOT_EXIST';
				RAISERROR(@pErrMsg,16,1);
			END	

			EXEC spa.SetFinanceAppLivePitRequest @pActionType = 'D',               -- char(1)
			                                     @pJsonData = @pJsonData,                -- nvarchar(max)
			                                     @pErrCode = @pErrCode OUTPUT,    -- int
			                                     @pErrMsg = @pErrMsg OUTPUT,      -- nvarchar(200)
			                                     @pReturnRID = @pReturnRID OUTPUT, -- bigint
												 @pReturnUUID = @pReturnUUID OUTPUT
	

		END
		/* SetFinanceAppLivePitRequest - (UPDATE_LIVE_RECORD) */ 
		ELSE IF  @pActionType = 'UPDATE_LIVE_RECORD' 
		BEGIN

		
			IF(SELECT Count(wRowID) FROM #sDataSet_FinanceAppLivePitRequestProcess) <= 0
			BEGIN
				SET @pErrCode = 1000;
				SET @pErrMsg = 'ERR_REQUIRED_ATTR_MISSING';
				RAISERROR(@pErrMsg,16,1);
			END	
			ELSE IF (SELECT COUNT(wRowID)
						FROM  SUNERP.dbo.FinanceAppLivePitRequest falpr
						INNER JOIN #sDataSet_FinanceAppLivePitRequestProcess  falprp ON falprp.wRowID = falpr.RowID) <= 0
			BEGIN
				SET @pErrCode = 1006;
				SET @pErrMsg = 'ERR_RECORD_NOT_EXIST';
				RAISERROR(@pErrMsg,16,1);
			END	

			EXEC spa.SetFinanceAppLivePitRequest @pActionType = 'U',               -- char(1)
			                                     @pJsonData = @pJsonData,                -- nvarchar(max)
			                                     @pErrCode = @pErrCode OUTPUT,    -- int
			                                     @pErrMsg = @pErrMsg OUTPUT,      -- nvarchar(200)
			                                     @pReturnRID = @pReturnRID OUTPUT, -- bigint
												 @pReturnUUID = @pReturnUUID OUTPUT
			
	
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
	 END CATCH;

	IF object_id('tempdb..#sDataSet_FinanceAppLivePitRequestProcess') IS NOT NULL
	DROP TABLE #sDataSet_FinanceAppLivePitRequestProcess

END

--SELECT '[SetProcessFinanceAppLivePitRequest]' , @pErrMsg, @pReturnRID


GO
