SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetFinanceAppsPitRequest]
(
/*
   Table: FinanceAppsPitRequest (Insert/Update/Delete)

	DECLARE @pErrCode INT,
			@pErrMsg NVARCHAR(200),
			@pReturnUUID VARCHAR(30);

	EXEC SUNERP.spa.SetFinanceAppsPitRequest @pActionType = 'I',                 -- char(1)
	                                         @pJsonData = N'[{
																"wQRCodeID":"AAAAA",
																"wRequestType":"234234",
																"wCreateAgentCodeIn":"234234",
																"wCreateDialCode":"234234",
																"wCreateTel":"234234",
																"wTitle":"234234",
																"wCompNo":"234234",
																"wCageCodeIn":"234234",
																"wCrtTimestamp":"",
																"wAgentCodeIn":"234234",
																"wAgentName":"234234",
																"wCustReferRID":"234234",
																"wCustName":"234234",
																"wCustTel":"234234",
																"wLoginAppAgentCodeIn":"234234",
																"wTranType":"234234",
																"wSeqNo":"234234",
																"wTableTranRID":"234234",
																"wShowType":"234234",
																"wCurrCode":"234234",
																"wAmt":"234234",
																"wResponseRemark":"234234",
																"wAppointmentCode":"234234",
																"wAppointmentDT":"",
																"wRequestID":"234234",
																"wAuthAgentCodeIn":"234234",
																"wIVRType":"234234",
																"wIVRPwd":"234234",
																"wUUID":"234234",
																"wTicketNumber":"234234",
																"wRecStatus":"234234",
																"wUpdBy":"234234"
															}, {
																"wQRCodeID":"BBBBB",
																"wRequestType":"435345",
																"wCreateAgentCodeIn":"435345",
																"wCreateDialCode":"435345",
																"wCreateTel":"435345",
																"wTitle":"435345",
																"wCompNo":"435345",
																"wCageCodeIn":"435345",
																"wCrtTimestamp":"",
																"wAgentCodeIn":"435345",
																"wAgentName":"435345",
																"wCustReferRID":"435345",
																"wCustName":"435345",
																"wCustTel":"435345",
																"wLoginAppAgentCodeIn":"435345",
																"wTranType":"435345",
																"wSeqNo":"435345",
																"wTableTranRID":"435345",
																"wShowType":"435345",
																"wCurrCode":"435345",
																"wAmt":"435345",
																"wResponseRemark":"435345",
																"wAppointmentCode":"435345",
																"wAppointmentDT":"",
																"wRequestID":"435345",
																"wAuthAgentCodeIn":"435345",
																"wIVRType":"435345",
																"wIVRPwd":"435345",
																"wUUID":"435345",
																"wTicketNumber":"435345",
																"wRecStatus":"435345",
																"wUpdBy":"435345"
															}]',                  -- nvarchar(max)
	                                         @pErrCode = @pErrCode OUTPUT,      -- int
	                                         @pErrMsg = @pErrMsg OUTPUT,        -- nvarchar(200)
											 @pReturnRID = 1, 
	                                         @pReturnUUID = @pReturnUUID OUTPUT -- varchar(30)

*/
	@pActionType			CHAR(1), -- I/U/D
	@pJsonData				NVARCHAR(MAX),
	@pErrCode				INT = 0 OUTPUT ,
	@pErrMsg				NVARCHAR(200) OUTPUT,
	@pReturnRID				BIGINT OUTPUT,
	@pReturnUUID			VARCHAR(30) OUTPUT
)
AS

BEGIN
	SET NOCOUNT ON;
	

	DECLARE @sBeginTranCount		INT = 0,
	        @sMainCompNo			INT = 33;
	
	DECLARE @sUUID					VARCHAR(30);

	SET @sBeginTranCount = @@trancount;
	SET @pErrCode = 0;
	SET @pErrMsg = '';

	BEGIN TRY
		SELECT
			wRowNum = ROW_NUMBER() OVER(ORDER BY wUUID), 
			*
		INTO
			#sDataSet_SetFinanceAppsPitRequest
		FROM OPENJSON(@pJsonData) 
		WITH (
				wRowID				BIGINT,
				wQRCodeID			NVARCHAR(20),
				wRequestType		NVARCHAR(20),
				wCreateAgentCodeIn	VARCHAR(14),
				wCreateDialCode		VARCHAR(5),
				wCreateTel			VARCHAR(20),
				wTitle				NVARCHAR(50),
				wCompNo				INT,
				wCageCodeIn			VARCHAR(14),
				--wCrtTimestamp		DATETIME2(7),
				wAgentCodeIn		VARCHAR(14),
				wAgentName			NVARCHAR(100),
				--wCustType			VARCHAR(10),
				wCustReferRID		BIGINT,
				wCustName			NVARCHAR(50),
				wCustTel			VARCHAR(20),
				wLoginAppAgentCodeIn VARCHAR(14),
				wTranType			VARCHAR(20),
				wSeqNo				INT,
				wTableTranRID		BIGINT,
				wShowType			VARCHAR(5),
				wCurrCode			VARCHAR(3),
				wAmt				NUMERIC(18, 4),
				wResponseRemark		NVARCHAR(2000),
				wAppointmentCode	VARCHAR(14),
				wAppointmentDT		DATETIME2(7),
				wRequestID			BIGINT,
				wAuthAgentCodeIn	VARCHAR(14),
				wIVRType			VARCHAR(10),
				wIVRPwd				VARCHAR(64),
				wUUID				VARCHAR(30),
				wImportUUID			VARCHAR(30),
				wTicketNumber		VARCHAR(10),
				wRecStatus			CHAR(1),
				wUpdBy				BIGINT
		)

		/* FinanceAppsPitRequest - (Insert) */ 
		IF @pActionType = 'I' 
		BEGIN
			
			SET @sUUID = RollsMary.dbo.fnGetGuid(97,'PIT')

			INSERT SUNERP.dbo.FinanceAppsPitRequest
			(
				QRCodeID,
				RequestType,
				CreateAgentCodeIn,
				CreateDialCode,
				CreateTel,
				Title,
				CompNo,
				CageCodeIn,
				CrtTimestamp,
				AgentCodeIn,
				AgentName,
				CustType,
				CustReferRID,
				CustName,
				CustTel,
				LoginAppAgentCodeIn,
				TranType,
				SeqNo,
				TableTranRID,
				ShowType,
				CurrCode,
				Amt,
				ResponseRemark,
				AppointmentCode,
				AppointmentDT,
				RequestID,
				AuthAgentCodeIn,
				IVRType,
				IVRPwd,
				UUID,
				ImportUUID,
				TicketNumber,
				RecStatus,
				UpdBy,
				UpdDT
			)	
			SELECT 	
				sdssfapr.wQRCodeID,
				sdssfapr.wRequestType,
				sdssfapr.wCreateAgentCodeIn,
				sdssfapr.wCreateDialCode,
				sdssfapr.wCreateTel,
				sdssfapr.wTitle,
				sdssfapr.wCompNo,
				sdssfapr.wCageCodeIn,
				dbo.fnUTC8Now(),
				sdssfapr.wAgentCodeIn,
				sdssfapr.wAgentName,
				(CASE WHEN ma.RowID IS NULL 
					  THEN 'OTHER' 
			     ELSE CASE WHEN ISNULL(ma.wAuthIdentity, '') IN ('OWNER', 'BOSS', '') 
					      THEN ISNULL(ma.wAuthIdentity, '') 
						  ELSE 'AUTH' 
						  END  
				 END),
				sdssfapr.wCustReferRID,
				sdssfapr.wCustName,
				sdssfapr.wCustTel,
				sdssfapr.wLoginAppAgentCodeIn,
				sdssfapr.wTranType,
				sdssfapr.wSeqNo,
				sdssfapr.wTableTranRID,
				sdssfapr.wShowType,
				sdssfapr.wCurrCode,
				sdssfapr.wAmt,
				sdssfapr.wResponseRemark,
				sdssfapr.wAppointmentCode,
				sdssfapr.wAppointmentDT,
				sdssfapr.wRequestID,
				sdssfapr.wAuthAgentCodeIn,
				sdssfapr.wIVRType,
				sdssfapr.wIVRPwd,
				@sUUID,
				sdssfapr.wImportUUID,
				sdssfapr.wTicketNumber,
				'A',
				sdssfapr.wUpdBy,
				dbo.fnUTC8Now()
			FROM #sDataSet_SetFinanceAppsPitRequest sdssfapr
				LEFT JOIN RollsMary.dbo.mAgent ma
					ON sdssfapr.wCustReferRID = ma.RowID


			SET @pReturnUUID = @sUUID;
		END
		/* FinanceAppsPitRequest - (Update) */ 
		ELSE IF  @pActionType = 'U' 
		BEGIN

			UPDATE SUNERP.dbo.FinanceAppsPitRequest 
			SET 
				CreateAgentCodeIn = sdssfapr.wCreateAgentCodeIn,
				CreateDialCode = sdssfapr.wCreateDialCode,
				CreateTel = sdssfapr.wCreateTel,
				Title = sdssfapr.wTitle,
				CompNo = sdssfapr.wCompNo,
				CageCodeIn = sdssfapr.wCageCodeIn,
				AgentCodeIn = sdssfapr.wAgentCodeIn,
				AgentName = sdssfapr.wAgentName,
				CustType = (CASE WHEN ma.RowID IS NULL THEN 'OTHER' ELSE CASE WHEN ISNULL(ma.wAuthIdentity, '') IN ('OWNER', 'BOSS', '') THEN ISNULL(ma.wAuthIdentity, '') ELSE 'AUTH' END END),
				CustReferRID = sdssfapr.wCustReferRID,
				CustName = sdssfapr.wCustName,
				CustTel = sdssfapr.wCustTel,
				LoginAppAgentCodeIn = sdssfapr.wLoginAppAgentCodeIn,
				TranType = sdssfapr.wTranType,
				SeqNo = sdssfapr.wSeqNo,
				TableTranRID = sdssfapr.wTableTranRID,
				ShowType = sdssfapr.wShowType,
				CurrCode = sdssfapr.wCurrCode,
				Amt = sdssfapr.wAmt,
				ResponseRemark = sdssfapr.wResponseRemark,
				AppointmentCode = sdssfapr.wAppointmentCode,
				AppointmentDT = sdssfapr.wAppointmentDT,
				AuthAgentCodeIn = sdssfapr.wAuthAgentCodeIn,
				UpdBy = ISNULL(sdssfapr.wUpdBy, 100000001),
				UpdDT = dbo.fnUTC8Now()
			FROM #sDataSet_SetFinanceAppsPitRequest sdssfapr
				LEFT JOIN RollsMary.dbo.mAgent ma
						ON sdssfapr.wCustReferRID = ma.RowID
			WHERE FinanceAppsPitRequest.RowID = sdssfapr.wRowID


			SET @pReturnUUID = (SELECT TOP 1 fapr.UUID FROM SUNERP.dbo.FinanceAppsPitRequest fapr INNER JOIN #sDataSet_SetFinanceAppsPitRequest sfapr ON fapr.RowID = sfapr.wRowID);

		END
		/* FinanceAppsPitRequest - (Delete) */ 
		ELSE IF  @pActionType = 'D' 
		BEGIN
			
			UPDATE dbo.FinanceAppsPitRequest
			SET RecStatus= 'T'
			FROM #sDataSet_SetFinanceAppsPitRequest sdssfapr
			WHERE UUID = sdssfapr.wUUID;

			SET @pReturnUUID = (SELECT TOP 1 wUUID FROM #sDataSet_SetFinanceAppsPitRequest sdssfapr);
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
                    EXEC SUNERP.spa.WriteErrorLog 0, 0, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;
	 END CATCH

	IF object_id('tempdb..#sDataSet_SetFinanceAppsPitRequest') IS NOT NULL
	DROP TABLE #sDataSet_SetFinanceAppsPitRequest

END

--SELECT '[SetFinanceAppsPitRequest]' , @pErrMsg


GO
