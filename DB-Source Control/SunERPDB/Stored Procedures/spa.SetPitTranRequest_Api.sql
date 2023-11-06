SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetPitTranRequest_Api]

	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
    @pMainCompNo	INT,
	@pIsReturnRID	CHAR(1) = 'Y',
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
	
--	SET NOCOUNT ON;
--   DECLARE
--	 @pBaseJson		NVARCHAR(MAX) = N'{"TestMode":0,"NonceToken":""}',
--	 @pJson			NVARCHAR(MAX) = N'{"RowID":0,"CompNo":80,"CageCodeIn":"8000000001","TicketNumber":"A0206","AgentCodeIn":"1000031235","CustType":"OWNER","CustReferRID":1000049257,"CustName":"\u6236\u53e3\u59d3\u540d A","CustTel":"26118000","TranType":"DEPOSIT","RecStatus":"M","ResponseRemark":"Testing ??","UUID":"20181213145139190_8000_PIT","IVRPwd":"112121","SeqNo":1,"AuthAgentCodeIn":"1000031235","ImportRID":1,"IVRType":"","AppointmentDT":"","RequestID":0,"TableTranRID":80000000010026,"AppointmentCode":"R2Y7H7","Title":"\u51fa\u4f63\u6a19\u984c","AppointmentContent":"\u51fa\u4f63","ShowType":"A","CurrCode":"HKD","Amt":20,"CancelReason":"","UpdBy":36000000010000,"UpdDT":"","RecordState":"I"}',
--   @pMainCompNo	INT = 80,
--	 @pIsReturnRID	CHAR(1) = 'Y',
--	 @pErrCode		INT = 0 ,
--   @pErrMsg		NVARCHAR(200) 
	DECLARE @sBeginTranCount INT = 0,
			@sLoopStart INT = 1,
			@sRowID	BIGINT = 0,	
			@sThisTableName VARCHAR(50) = 'PitTranRequest_Api', --generating RowID
			@sTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sUpdDt DATETIME2(7) = dbo.fnUTC8Now(),
			@sNonceToken VARCHAR(64)

	DECLARE @sIsAppointmentDTChange CHAR(1) = 'N', 
			@sAppointmentDT DATETIME2(7)

	CREATE TABLE #sDataSet_PitTranRequest_Api(
			RowNum				BIGINT IDENTITY(1, 1) PRIMARY KEY,
			RowID				BIGINT, 
			CompNo				INT, 
			CageCodeIn			VARCHAR(14), 
			TicketNumber		VARCHAR(10), 
			AgentCodeIn			VARCHAR(14),
			CustType			VARCHAR(10), 
			CustReferRID		BIGINT, 
			CustName			NVARCHAR(50), 
			CustTel				VARCHAR(20), 
			TranType			VARCHAR(20), 
			RecStatus			CHAR(1), 
			ResponseRemark		NVARCHAR(2000), 
			UUID				VARCHAR(30), 			
			IVRPwd				VARCHAR(500),
			SeqNo				INT,		
			AuthAgentCodeIn		varchar(14),
			ImportRID			BIGINT,
			IVRType				VARCHAR(10), -- added on 20/02/2020
			AppointmentDT		datetime2(7),
			RequestID			BIGINT,
			TableTranRID		BIGINT,
			AppointmentCode		varchar(14),
			Title				NVARCHAR(50),
			AppointmentContent	NVARCHAR(500), 
			ShowType			varchar(5),
			CurrCode			VARCHAR(3), 
			Amt					NUMERIC(18,4),
			CancelReason		NVARCHAR(2000), -- added on 08/04/2020
			LoginAppAgentCodeIn VARCHAR(14), --查數易登入戶口 OP38294
			UpdBy				BIGINT, 
			UpdDT				DATETIME2(7),
			RecordState			VARCHAR(1)
	)
	CREATE TABLE #baseInputDatatable(
			TestMode INT, 
			NonceToken VARCHAR(64),	
			LastUpdDT DATETIME2(7)
	)
	INSERT INTO #baseInputDatatable(
			TestMode, 
			NonceToken,
			LastUpdDT
	)
	SELECT TestMode, NonceToken , @sUpdDt AS LastUpdDT
		FROM OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT '$.TestMode', 
			NonceToken VARCHAR(64) '$.NonceToken'			
		);

	IF EXISTS(SELECT 1 FROM #baseInputDatatable b)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(b.TestMode, 0),
				@sNonceToken = ISNULL(b.NonceToken, '')
			FROM #baseInputDatatable b
		END

		INSERT INTO #sDataSet_PitTranRequest_Api ( RowID,
		                                           CompNo,
		                                           CageCodeIn,
		                                           TicketNumber,
		                                           AgentCodeIn,
		                                           CustType,
		                                           CustReferRID,
		                                           CustName,
		                                           CustTel,
		                                           TranType,
		                                           RecStatus,
		                                           ResponseRemark,
		                                           UUID,
		                                           IVRPwd,
		                                           SeqNo,
		                                           AuthAgentCodeIn,
		                                           ImportRID,
												   IVRType, -- added on 20/02/2020
		                                           AppointmentDT,
		                                           RequestID,
		                                           TableTranRID,
		                                           AppointmentCode,
		                                           Title,
		                                           AppointmentContent,
		                                           ShowType,
		                                           CurrCode,
		                                           Amt,
												   CancelReason, -- added on 08/04/2020
												   LoginAppAgentCodeIn,
		                                           UpdBy,
		                                           UpdDT,
		                                           RecordState)

	SELECT  
		    RowID,
			CompNo,
			CageCodeIn,
			TicketNumber,
			AgentCodeIn,
			CustType,
			CustReferRID,
			CustName,
			CustTel,
			TranType,
			RecStatus,
			ResponseRemark,
			UUID,
			IVRPwd,
			SeqNo,
			AuthAgentCodeIn,
			ImportRID,
			IVRType, -- added on 20/02/2020
			AppointmentDT,
			RequestID,
			TableTranRID,
			AppointmentCode,
			Title,
			AppointmentContent,
			ShowType,
			CurrCode,
			Amt,
			CancelReason, -- added on 08/04/2020
			LoginAppAgentCodeIn,
			UpdBy,
			UpdDT,
			RecordState
	FROM
		   OPENJSON(@pJson)
			   WITH (
				   RowID				BIGINT		'$.RowID' ,
				   CompNo				INT			'$.CompNo' ,
				   CageCodeIn			VARCHAR(14) '$.CageCodeIn' ,
				   TicketNumber			VARCHAR(10) '$.TicketNumber' ,								 
				   AgentCodeIn			VARCHAR(14) '$.AgentCodeIn' ,
				   CustType				VARCHAR(10) '$.CustType' ,
				   CustReferRID			BIGINT		'$.CustReferRID' ,
				   CustName				NVARCHAR(50) '$.CustName' ,
				   CustTel				VARCHAR(20) '$.CustTel' ,
				   TranType				VARCHAR(20) '$.TranType' ,
				   RecStatus			CHAR(1)		'$.RecStatus' ,				 
				   ResponseRemark		NVARCHAR(2000) '$.ResponseRemark' ,
				   UUID					VARCHAR(30) '$.UUID' ,			  
				   IVRPwd				VARCHAR(500) '$.IVRPwd' ,
				   SeqNo				INT			'$.SeqNo' ,				  
				   AuthAgentCodeIn		VARCHAR(14) '$.AuthAgentCodeIn' ,
				   ImportRID			BIGINT		'$.ImportRID' ,
				   IVRType				VARCHAR(10) '$.IVRType' , -- added on 20/02/2020
				   AppointmentDT		DATETIME2(7) '$.AppointmentDT' ,
				   RequestID			BIGINT		'$.RequestID',
				   TableTranRID			BIGINT		'$.TableTranRID',
				   AppointmentCode		VARCHAR(14) '$.AppointmentCode',
				   Title				NVARCHAR(50) '$.Title',
				   AppointmentContent	NVARCHAR(500) '$.AppointmentContent',
				   ShowType				VARCHAR(5)	 '$.ShowType',
				   CurrCode				NVARCHAR(50) '$.CurrCode',
				   Amt					NUMERIC(18,4) '$.Amt',
				   CancelReason			NVARCHAR(2000) '$.CancelReason', -- added on 08/04/2020
				   LoginAppAgentCodeIn	VARCHAR(14) '$.LoginAppAgentCodeIn' ,
				   UpdBy				BIGINT		  '$.UpdBy',
				   UpdDT				DATETIME2(7) '$.UpdDT',
				   RecordState			CHAR(1)		'$.RecordState' 
				   );


	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
		   @pErrMsg = '';	
    BEGIN TRY
	  IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END
	  SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_PitTranRequest_Api))
			BEGIN
				IF (SELECT RecordState FROM #sDataSet_PitTranRequest_Api WHERE RowNum = @sLoopStart) = 'I' BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					INSERT INTO dbo.PitTranRequest_Api ( 
													 RowID,
					                                 CompNo,
					                                 CageCodeIn,
					                                 TicketNumber,
					                                 CrtTimestamp,
					                                 AgentCodeIn,
					                                 CustType,
					                                 CustReferRID,
					                                 CustName,
					                                 CustTel,
					                                 TranType,
					                                 RecStatus,
					                                 ResponseRemark,
					                                 UUID,
					                                 IVRPwd,
					                                 SeqNo,
					                                 AuthAgentCodeIn,
					                                 ImportRID,
													 IVRType, -- added on 20/02/2020
					                                 AppointmentDT,
					                                 RequestID,
					                                 TableTranRID,
					                                 AppointmentCode,
					                                 Title,
					                                 AppointmentContent,
					                                 ShowType,
					                                 CurrCode,
					                                 Amt,
													 CancelReason, -- added on 08/04/2020
													 LoginAppAgentCodeIn,
					                                 UpdBy ,
					                                 UpdDT )
					SELECT
                        @sRowID,                        
                        CompNo,
                        CageCodeIn,
                        TicketNumber,
						@sUpdDt,
						AgentCodeIn,
                        CustType,
                        CustReferRID,
                        CustName,
                        CustTel,
                        TranType,
                        RecStatus,
                        ResponseRemark,
                        UUID,
						IVRPwd,
						SeqNo,
						AuthAgentCodeIn,
						ImportRID,
						IVRType, -- added on 20/02/2020
						AppointmentDT,
						RequestID,
						TableTranRID,
						AppointmentCode,
						Title,
						AppointmentContent,
						ShowType,
						CurrCode,
						Amt,
						CancelReason, -- added on 08/04/2020
						LoginAppAgentCodeIn,
                        UpdBy,
                        @sUpdDt
					FROM
						#sDataSet_PitTranRequest_Api 
					WHERE 
						RowNum = @sLoopStart

						UPDATE #sDataSet_PitTranRequest_Api SET RowID = @sRowID WHERE RowNum = @sLoopStart
				END
				ELSE IF (SELECT RecordState FROM #sDataSet_PitTranRequest_Api where RowNum = @sLoopStart) = 'U' BEGIN						
					SELECT @sIsAppointmentDTChange = CASE WHEN ptrapi.AppointmentDT <> tmp.AppointmentDT THEN 'Y' ELSE 'N' END
					FROM dbo.PitTranRequest_Api ptrapi
					INNER JOIN #sDataSet_PitTranRequest_Api tmp 
						ON tmp.RowNum = @sLoopStart 
						AND tmp.RowID = ptrapi.RowID

					UPDATE 
						ptrapi
					SET 
						TicketNumber = tmp.TicketNumber,
						AgentCodeIn = tmp.AgentCodeIn,
						CustType = tmp.CustType,
						CustReferRID = tmp.CustReferRID,
						CustName = tmp.CustName,
						CustTel = tmp.CustTel,
						TranType = tmp.TranType,
						RecStatus = tmp.RecStatus,						
						ResponseRemark = tmp.ResponseRemark,						
						IVRPwd = tmp.IVRPwd,
						SeqNo = tmp.SeqNo,
						ImportRID = tmp.ImportRID,
						AuthAgentCodeIn = tmp.AuthAgentCodeIn,
						IVRType = tmp.IVRType,
						AppointmentDT = tmp.AppointmentDT,
						RequestID = tmp.RequestID,
						TableTranRID = tmp.TableTranRID,
						AppointmentCode = tmp.AppointmentCode,
						Title = tmp.Title,
						AppointmentContent = tmp.AppointmentContent,
						ShowType = tmp.ShowType,
						CurrCode = tmp.CurrCode,
						Amt = tmp.Amt,
						CancelReason = tmp.CancelReason, -- added on 08/04/2020
						ptrapi.LoginAppAgentCodeIn = ISNULL(tmp.LoginAppAgentCodeIn, ptrapi.LoginAppAgentCodeIn),
						UpdBy = tmp.UpdBy, 
						UpdDt = @sUpdDt
					FROM dbo.PitTranRequest_Api ptrapi
					INNER JOIN #sDataSet_PitTranRequest_Api tmp 
						ON tmp.RowNum = @sLoopStart 
						AND tmp.RowID = ptrapi.RowID

				END
				ELSE IF (SELECT RecordState FROM #sDataSet_PitTranRequest_Api where RowNum = @sLoopStart) = 'D' BEGIN
					
        			-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
					SET @pErrCode = 1;
					RAISERROR ('Deleted operation is not allowed', 16, 1);

				END

				IF (SELECT RecordState FROM #sDataSet_PitTranRequest_Api where RowNum = @sLoopStart) = 'I' OR @sIsAppointmentDTChange = 'Y' BEGIN

					SELECT @sRowID = RowID, @sAppointmentDT = AppointmentDT FROM #sDataSet_PitTranRequest_Api where RowNum = @sLoopStart

					DELETE sqp
					FROM sunerp.dbo.SMSQueProcs sqp WHERE SMSType = 'PIT_REQUEST_API' AND ReferRID = @sRowID
					
					DECLARE @sJsonSMSQueRequest NVARCHAR(4000), 
							@sXML_RelatedAgentSMSQue XML;
					
					SET @sJsonSMSQueRequest
						= N'{"pSMSType":"PIT_REQUEST_API","pRowID":"' + CAST(@sRowID AS VARCHAR(20)) + N'"}';
					
					SET @sXML_RelatedAgentSMSQue =
					(
						SELECT --TOP 1
							0								AS RowID,
							95								AS CompNo,
							'PIT_REQUEST_API'				AS SMSType,
							@sRowID							AS ReferRID,
							''								AS UUID,
							@sJsonSMSQueRequest				AS JsonRequest,
							''								AS JsonContent,
							'O'								AS RecStatus,
							GETDATE()						AS CrtDT,
							0								AS CrtBy,
							GETDATE()						AS UpdDT,
							0								AS UpdBy,
							''								AS Response,
							5								AS Priority,
							@sAppointmentDT					AS ActionDT
						FOR XML RAW('Record'), ROOT('DataSet')
					);
					
					EXEC spa.SetSMSQueProcs
						@pXML = @sXML_RelatedAgentSMSQue,
						@pActionType = 'I',
						@pMainCompNo = 99,
						@pTestMode = 0,
						@pIsReturnRID = 'N',
						@pNonceToken = '',
						@pErrCode = 0,
						@pErrMsg = '';

				END

				Set @sLoopStart = @sLoopStart + 1
				
			
			END
			-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT RowID, UUID
			FROM #sDataSet_PitTranRequest_Api
		END
		

       IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @sTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END
	END TRY
    BEGIN CATCH

        DECLARE
            @sErrorNum          INT,
            @sCatchErrorMessage NVARCHAR(4000),
            @xstate             INT,
            @sProcedureName     VARCHAR(100),
            @sRtnCodeLog        INT,
            @sErrMessageLog     NVARCHAR(4000),
			@sErrorMessage		NVARCHAR(4000);

        SET @sErrorNum = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;
       SET @sErrorMessage = CONCAT(@pErrMsg, @sCatchErrorMessage);
            IF (@pErrMsg = '')
			SET @pErrMsg = CONCAT(@pErrMsg, @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0
        BEGIN
            IF @xstate <> 0
                ROLLBACK;
            PRINT @pErrMsg;
            -- Write Log
            EXEC spa.WriteErrorLog  @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName,  @sErrorMessage,  @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;


        END;
        ELSE
            THROW;
    END CATCH;
	IF OBJECT_ID('tempdb..#sDataSet_PitTranRequest_Api') IS NOT NULL 
		DROP TABLE #sDataSet_PitTranRequest_Api
	IF OBJECT_ID('tempdb..#baseInputDatatable') IS NOT NULL 
		DROP TABLE #baseInputDatatable
END
GO
