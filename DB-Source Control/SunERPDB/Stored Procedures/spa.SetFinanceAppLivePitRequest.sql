SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetFinanceAppLivePitRequest]
(
/*
   Table: FinanceAppLivePitRequest (Insert/Update/Delete)

	EXEC [spa].[SetFinanceAppLivePitRequest]
	"I",
	N'[{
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


	EXEC [spa].[SetFinanceAppLivePitRequest]
	"U",
	N'{	
		"wRowID" : 28,
		"wCompNo" : 10,
		"wCageCodeIn" : "1000000001",
		"wAgentCodeIn" : "1000031235",
		"wCustReferRID" : 1000049257,
		"wCustName" : "戶口姓名 B",
		"wCustTel" : "26118000",
		"wTranType" : "PAYCOMM",
		"wResponseRemark" : "TEST 3",
		"wAppointmentCode" : "R2Y7H7",
		"wTitle" : "TEST AA",
		"wCurrCode" : "CNY",
		"wAmt" : "12",
		"wUpdBy" : 1000000000,
		"wLoginAgentCodeIn" :"1000000001"
	}',
	0, "error",0,0


*/
	@pActionType			CHAR(1), -- I/U/D
	@pJsonData				NVARCHAR(MAX),
	@pErrCode				INT = 0 OUTPUT ,
	@pErrMsg				NVARCHAR(200) OUTPUT,
	@pReturnRID				BIGINT OUTPUT,
	@pReturnUUID			VARCHAR(34) OUTPUT
)
AS

BEGIN
	SET NOCOUNT ON;
	

	DECLARE @sBeginTranCount		INT = 0,
	        @sMainCompNo			INT = 33;

	DECLARE	@alphabet				VARCHAR(26) = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ',
			@number					VARCHAR(10) = '0123456789',
			@pAppointmentCode		NVARCHAR(6),
			@sUUID					VARCHAR(30),
			@pQRCodeID				NVARCHAR(14)


	SET @sBeginTranCount = @@trancount;
	SET @pErrCode = 0;
	SET @pErrMsg = '';

	BEGIN TRY
		SELECT
			wRowNum = ROW_NUMBER() OVER(ORDER BY wCustReferRID), 
			*
		INTO
			#sDataSet_SetFinanceAppLivePitRequest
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


		/* FinanceAppsSMS - (Insert) */ 
		IF @pActionType = 'I' 
		BEGIN
			-- Prepare QRCodeID
			DECLARE @QRCodeIDCount INT = 1;

			WHILE (@QRCodeIDCount >= 1)
			BEGIN
				SET @pQRCodeID = (
					SELECT  
							SUBSTRING(@alphabet, CONVERT(INT, (ROUND((RAND() * (26 - 1)), 0) + 1)), 1) +
							SUBSTRING(@number, CONVERT(INT, (ROUND((RAND() * (10 - 1)), 0) + 1)), 1)   +
							SUBSTRING(@alphabet, CONVERT(INT, (ROUND((RAND() * (26 - 1)), 0) + 1)), 1) +
							SUBSTRING(@number, CONVERT(INT, (ROUND((RAND() * (10 - 1)), 0) + 1)), 1)   +
							SUBSTRING(@alphabet, CONVERT(INT, (ROUND((RAND() * (26 - 1)), 0) + 1)), 1) +
							SUBSTRING(@number, CONVERT(INT, (ROUND((RAND() * (10 - 1)), 0) + 1)), 1)   +
							SUBSTRING(@alphabet, CONVERT(INT, (ROUND((RAND() * (26 - 1)), 0) + 1)), 1) +
							SUBSTRING(@number, CONVERT(INT, (ROUND((RAND() * (10 - 1)), 0) + 1)), 1)   +
							SUBSTRING(@alphabet, CONVERT(INT, (ROUND((RAND() * (26 - 1)), 0) + 1)), 1) +
							SUBSTRING(@number, CONVERT(INT, (ROUND((RAND() * (10 - 1)), 0) + 1)), 1)   
				)
				
				SET @QRCodeIDCount = (SELECT COUNT(*) FROM dbo.FinanceAppLivePitRequest falpr WHERE falpr.QRCodeID = @pQRCodeID)
			END




			-- Start
			DECLARE @sRunIndex INT = 1, @sSunRunCnt INT = 0;
			SELECT @sRunIndex = 1 , @sSunRunCnt = COUNT(*) FROM #sDataSet_SetFinanceAppLivePitRequest 

			SET @sUUID = RollsMary.dbo.fnGetGuid(97,'PIT')

			WHILE @sRunIndex <= @sSunRunCnt
			BEGIN
				DECLARE @repeatedNumCount INT = 1;

				WHILE (@repeatedNumCount >= 1)
				BEGIN
					SET @pAppointmentCode = (
						SELECT  
							SUBSTRING(@alphabet, CONVERT(INT, (ROUND((RAND() * (26 - 1)), 0) + 1)), 1) +
							SUBSTRING(@number, CONVERT(INT, (ROUND((RAND() * (10 - 1)), 0) + 1)), 1)   +
							SUBSTRING(@alphabet, CONVERT(INT, (ROUND((RAND() * (26 - 1)), 0) + 1)), 1) +
							SUBSTRING(@number, CONVERT(INT, (ROUND((RAND() * (10 - 1)), 0) + 1)), 1)   +
							SUBSTRING(@alphabet, CONVERT(INT, (ROUND((RAND() * (26 - 1)), 0) + 1)), 1) +
							SUBSTRING(@number, CONVERT(INT, (ROUND((RAND() * (10 - 1)), 0) + 1)), 1)   
					)
				
					SET @repeatedNumCount = (SELECT COUNT(*) FROM dbo.FinanceAppLivePitRequest falpr WHERE falpr.AppointmentCode = @pAppointmentCode)
				END


				INSERT dbo.FinanceAppLivePitRequest
				(
					QRCodeID,
					CompNo,
					CageCodeIn,
					AgentCodeIn,
					CustReferRID,
					CustName,
					CustTel,
					TranType,
					ResponseRemark,
					AppointmentCode,
					Title,
					CurrCode,
					Amt,
					UpdBy,
					UpdDT,
					RecStatus,
					UUID,
					LoginAgentCodeIn
				)	
				SELECT 	
					@pQRCodeID AS QRCodeID,
					falpr.wCompNo,
					falpr.wCageCodeIn,
					falpr.wAgentCodeIn,
					falpr.wCustReferRID,
					falpr.wCustName,
					falpr.wCustTel,
					falpr.wTranType,
					falpr.wResponseRemark,
					@pAppointmentCode,
					falpr.wTitle,
					falpr.wCurrCode,
					falpr.wAmt,
					falpr.wUpdBy,
					dbo.fnUTC8Now(),
					'A',
					@sUUID AS UUID,
					wLoginAgentCodeIn
				FROM #sDataSet_SetFinanceAppLivePitRequest falpr
				WHERE falpr.wRowNum = @sRunIndex 

			SET @sRunIndex = @sRunIndex + 1
			END

			SET @pReturnUUID = @sUUID;

	
		END
		/* FinanceAppLivePitRequest - (Update) */ 
		ELSE IF  @pActionType = 'U' 
		BEGIN
			DECLARE @sUpdateRunIndex INT = 1, @sUpdateRunCnt INT = 0;
			SELECT @sUpdateRunIndex = 1 , @sUpdateRunCnt = COUNT(*) FROM #sDataSet_SetFinanceAppLivePitRequest 

			WHILE @sUpdateRunIndex <= @sUpdateRunCnt
			BEGIN
				/* Update start */
				DECLARE @sRowID BIGINT;

				SET @sRowID = (SELECT TOP 1 falpr.wRowID FROM #sDataSet_SetFinanceAppLivePitRequest falpr WHERE falpr.wRowNum = @sUpdateRunIndex)


				UPDATE dbo.FinanceAppLivePitRequest 
				SET	
					CompNo = falpr.wCompNo,
					CageCodeIn = falpr.wCageCodeIn,
					AgentCodeIn = falpr.wAgentCodeIn,
					CustReferRID = falpr.wCustReferRID,
					CustName = falpr.wCustName,
					CustTel = falpr.wCustTel,
					TranType = falpr.wTranType,
					ResponseRemark = falpr.wResponseRemark,
					Title = falpr.wTitle,
					CurrCode = falpr.wCurrCode,
					Amt = falpr.wAmt,
					UpdBy = falpr.wUpdBy,
					UpdDT = dbo.fnUTC8Now()
				FROM #sDataSet_SetFinanceAppLivePitRequest falpr
				WHERE RowID = @sRowID AND falpr.wRowID = @sRowID
				/* Update end */

				SET @pReturnUUID = (SELECT TOP 1 UUID FROM  dbo.FinanceAppLivePitRequest WHERE  RowID = @sRowID )

	

				SET @sUpdateRunIndex = @sUpdateRunIndex + 1
			END

		END
		/* FinanceAppLivePitRequest - (Delete) */ 
		ELSE IF  @pActionType = 'D' 
		BEGIN
			SET @pReturnUUID = (SELECT TOP 1 falpr.wUUID FROM #sDataSet_SetFinanceAppLivePitRequest falpr)

		
			UPDATE dbo.FinanceAppLivePitRequest
			SET RecStatus= 'T'
			WHERE UUID = @pReturnUUID;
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

	IF object_id('tempdb..#sDataSet_SetFinanceAppLivePitRequest') IS NOT NULL
	DROP TABLE #sDataSet_SetFinanceAppLivePitRequest

END

--SELECT '[SetFinanceAppLivePitRequest]' , @pErrMsg, @pReturnRID


GO
