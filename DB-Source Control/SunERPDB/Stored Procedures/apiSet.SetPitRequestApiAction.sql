SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[SetPitRequestApiAction]
	/*
	 -- 1. TickType分A/B --> 以accountType分, B-->黑卡, 會優先
	 -- 2. OP #35688 帳房出碼判斷新增

	***************************************************************************
	*/
	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
    @pMainCompNo	INT,
	@pIsReturnRID	CHAR(1) = 'Y',
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT

AS
BEGIN


--DECLARE
--	  @pBaseJson		NVARCHAR(MAX) =  N'{"TestMode":0,"NonceToken":""}' ,
--	  @pJson			NVARCHAR(MAX) =  N'[{"RowID":0,"CompNo":80,"CageCodeIn":"8000000001","AgentCodeIn":"1000031235","CustReferRID":1000049257,"CustName":"戶口姓名 B","CustTel":"26118000","TranType":"DEPOSIT","RecStatus":"A","ResponseRemark":"Testing","IVRPwd":"","SeqNo":"1","ImportRID":100,"AppointmentDT":"2020-02-29T02:30:00Z","RequestID":0,"TableTranRID":1000020029,"AppointmentCode":"R2Y7H7","Title":"存款標題","AppointmentContent":"存款","CurrCode":"HKD","Amt":40000,"UpdBy":36000000010000,"UpdDT":"2019-04-10T10:58:00Z"},{"RowID":0,"CompNo":80,"CageCodeIn":"8000000001","AgentCodeIn":"1000031235","CustReferRID":1000049257,"CustName":"戶口姓名 B","CustTel":"26118000","TranType":"PAYCOMM","RecStatus":"A","ResponseRemark":"Testing","IVRPwd":"11111","SeqNo":"2","ImportRID":101,"AppointmentDT":"2020-02-29T02:30:00Z","RequestID":0,"TableTranRID":1000020030,"AppointmentCode":"R2Y7H7","Title":"出佣標題","AppointmentContent":"出佣","CurrCode":"HKD","Amt":5000,"UpdBy":36000000010000,"UpdDT":"2019-04-10T10:58:00Z"},{"RowID":0,"CompNo":80,"CageCodeIn":"8000000001","AgentCodeIn":"1000031235","CustReferRID":1000049257,"CustName":"戶口姓名 B","CustTel":"26118000","TranType":"PAYCOMM","RecStatus":"A","ResponseRemark":"Testing","IVRPwd":"11111","SeqNo":"2","ImportRID":102,"AppointmentDT":"2020-02-29T02:30:00Z","RequestID":0,"TableTranRID":0,"AppointmentCode":"R2Y7H7","Title":"出佣標題","AppointmentContent":"出佣","CurrCode":"HKD","Amt":5000,"CancelReason":"","LoginAppAgentCodeIn":"","UpdBy":36000000010000,"UpdDT":"2019-04-10T10:58:00Z"}]',
--    @pMainCompNo	INT = 80,
--	  @pIsReturnRID	CHAR(1) = 'Y',
--    @pErrCode		INT = 0 ,
--    @pErrMsg		NVARCHAR(200) 


	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
		SET NOCOUNT ON;
	DECLARE
    	@sBeginTranCount		INT = 0,
		@sRowID					BIGINT = 0,
        @sLoopStart				INT = 1,
		@sUpdDt					DATETIME2(7) = dbo.fnUTC8Now(),
		@sUUID					VARCHAR(30),
		@sTicketNo				VARCHAR(10),
		@sCompNo				INT,
		@sCageCodeIn			VARCHAR(14),
		@sTickType				VARCHAR(10),
		@sAgentCodeIn			VARCHAR(14),
		@sTestMode				INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
		@sNonceToken			VARCHAR(64),
		@sXML_TableTran			XML,
		@sRtnTableTranRID		BIGINT
	
	/*
	DECLARE @sResult TABLE
	(
		RowID  BIGINT,
		UUID   VARCHAR(30)
	)
	*/


	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);

	CREATE TABLE #sDataSet_SetPitRequest_Api(
        RowID				BIGINT, 
		CompNo				INT, 
		CageCodeIn			VARCHAR(14), 
		--TicketNumber		VARCHAR(10), -- added on 14/11/2019
		AgentCodeIn			VARCHAR(14),
		--CustType			VARCHAR(10), 自己判
		CustReferRID		BIGINT, 
		CustName			NVARCHAR(50), 
		CustTel				VARCHAR(20), 
		TranType			VARCHAR(20), 
		RecStatus			CHAR(1), 
		ResponseRemark		NVARCHAR(2000), 
		IVRPwd				VARCHAR(64),
		SeqNo				INT,
		--AuthAgentCodeIn		varchar(14), 自己判
		ImportRID			BIGINT,
		IVRType				VARCHAR(10), -- added on 20/02/2020
		AppointmentDT		datetime2(7),
		RequestID			BIGINT,
		TableTranRID		BIGINT, 
		AppointmentCode		varchar(14), 
		Title				NVARCHAR(50),
		AppointmentContent	NVARCHAR(500), 
		CurrCode			VARCHAR(3), 
		Amt					NUMERIC(18,4),	
		LoginAppAgentCodeIn VARCHAR(14),
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7)
    );

	CREATE TABLE #sPitRequestList (
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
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
		IVRPwd				varchar(500),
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
		LoginAppAgentCodeIn VARCHAR(14),
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7),
		RecordState			VARCHAR(1)
	)

	CREATE TABLE #sRtnTableTranRID (
	ROWID BIGINT
	)


	CREATE TABLE #sPitTranRequestRID (
		RowID			BIGINT,
		UUID			VARCHAR(30)
	)

	-- insert baseJson and Json into temp tables 
	INSERT INTO @BaseJsonDataTable
	(
	    TestMode,
	    NonceToken
	)
	SELECT
		TestMode,
		NonceToken
	FROM OPENJSON(@pBaseJson) 
	WITH (			 	  
		TestMode INT '$.TestMode', 
		NonceToken VARCHAR(64) '$.NonceToken'			
	);

	IF EXISTS(SELECT 1 FROM @BaseJsonDataTable b)
	BEGIN
		SELECT TOP 1 
			@sTestMode = ISNULL(b.TestMode, 0),
			@sNonceToken = ISNULL(b.NonceToken, '')
		FROM @BaseJsonDataTable b
	END


	INSERT INTO #sDataSet_SetPitRequest_Api ( RowID ,
	                                          CompNo ,
	                                          CageCodeIn ,
	                                          AgentCodeIn ,
	                                          CustReferRID ,
	                                          CustName ,
	                                          CustTel ,
	                                          TranType ,
	                                          RecStatus ,
	                                          ResponseRemark ,
	                                          IVRPwd ,
	                                          SeqNo ,
	                                          ImportRID ,
											  IVRType, -- added on 20/02/2020
	                                          AppointmentDT ,
	                                          RequestID ,
	                                          TableTranRID ,
	                                          AppointmentCode ,
	                                          Title ,
	                                          AppointmentContent ,
	                                          CurrCode ,
	                                          Amt ,
											  LoginAppAgentCodeIn,
	                                          UpdBy ,
	                                          UpdDT )
		SELECT  RowID ,
				CompNo ,
				CageCodeIn ,
				AgentCodeIn ,
				CustReferRID ,
				CustName ,
				CustTel ,
				TranType ,
				RecStatus ,
				ResponseRemark ,
				IVRPwd ,
				SeqNo ,
				ImportRID ,
				IVRType, -- added on 20/02/2020
				AppointmentDT ,
				RequestID ,
				TableTranRID ,
				AppointmentCode ,
				Title ,
				AppointmentContent ,
				CurrCode ,
				Amt ,
				LoginAppAgentCodeIn,
				UpdBy ,
				UpdDT
		FROM
		   OPENJSON(@pJson)
			   WITH ( RowID					BIGINT		'$.RowID' ,
					  CompNo				INT			'$.CompNo' ,
					  CageCodeIn			VARCHAR(14) '$.CageCodeIn' ,
					  AgentCodeIn			VARCHAR(14) '$.AgentCodeIn' ,
					  CustReferRID			BIGINT		'$.CustReferRID' ,
					  CustName				NVARCHAR(50) '$.CustName' ,
					  CustTel				VARCHAR(20) '$.CustTel' ,
					  TranType				VARCHAR(20) '$.TranType' ,
					  RecStatus				CHAR(1)		'$.RecStatus' ,
					  ResponseRemark		NVARCHAR(2000) '$.ResponseRemark' ,
					  IVRPwd				VARCHAR(64) '$.IVRPwd' ,	
					  SeqNo					INT			'$.SeqNo' ,					
					  ImportRID				BIGINT		'$.ImportRID' ,
					  IVRType				VARCHAR(10) '$.IVRType' , -- added on 20/02/2020
					  AppointmentDT			DATETIME2(7) '$.AppointmentDT' ,
					  RequestID				BIGINT		'$.RequestID' ,
					  TableTranRID			BIGINT		'$.TableTranRID' ,
					  AppointmentCode		VARCHAR(14) '$.AppointmentCode' ,
					  Title					NVARCHAR(50) '$.Title' ,
					  AppointmentContent	NVARCHAR(500) '$.AppointmentContent' ,				  
					  CurrCode				VARCHAR(3)	'$.CurrCode' ,
					  Amt					NUMERIC(18, 4) '$.Amt' ,
					  LoginAppAgentCodeIn	VARCHAR(14) '$.LoginAppAgentCodeIn' ,
					  UpdBy					BIGINT		'$.UpdBy' ,
					  UpdDT					DATETIME2(7) '$.UpdDT' )

			
	SELECT TOP 1 @sAgentCodeIn = AgentCodeIn FROM #sDataSet_SetPitRequest_Api
    

	


	SET @sUUID = RollsMary.dbo.fnGetGuid(@pMainCompNo,'PIT')
	INSERT INTO #sPitRequestList ( RowID ,
	                               CompNo ,
	                               CageCodeIn ,
	                               TicketNumber ,
	                               AgentCodeIn ,
	                               CustType ,
	                               CustReferRID ,
	                               CustName ,
	                               CustTel ,
	                               TranType ,
	                               RecStatus ,
	                               ResponseRemark ,
	                               UUID ,
	                               IVRPwd ,
	                               SeqNo ,
	                               AuthAgentCodeIn ,
	                               ImportRID ,
								   IVRType, -- added on 20/02/2020
	                               AppointmentDT ,
	                               RequestID ,
	                               TableTranRID ,
	                               AppointmentCode ,
	                               Title ,
	                               AppointmentContent ,
	                               ShowType ,
	                               CurrCode ,
	                               Amt ,
								   CancelReason, -- added on 08/04/2020
								   LoginAppAgentCodeIn,
	                               UpdBy ,
	                               UpdDT ,
	                               RecordState )
	SELECT 
		vdsspr.RowID,
		vdsspr.CompNo,
		vdsspr.CageCodeIn,
		'',
		vdsspr.AgentCodeIn,
		CASE WHEN ISNULL(ma.wAuthIdentity, '') IN ('OWNER', 'BOSS', '') THEN ISNULL(ma.wAuthIdentity, '') ELSE 'AUTH' END,
		vdsspr.CustReferRID,
		vdsspr.CustName,
		vdsspr.CustTel,
		vdsspr.TranType,
		vdsspr.RecStatus,
		vdsspr.ResponseRemark,
		@sUUID,
		'',
		vdsspr.SeqNo,
		'',
		vdsspr.ImportRID,
		'',
		vdsspr.AppointmentDT,
		0,
		vdsspr.TableTranRID,
		vdsspr.AppointmentCode,
		vdsspr.Title,
		vdsspr.AppointmentContent,
		'A',
		vdsspr.CurrCode,
		vdsspr.Amt,
		N'', -- added on 08/04/2020
		vdsspr.LoginAppAgentCodeIn,
		vdsspr.UpdBy,
		@sUpdDT,
		'I' 
	FROM #sDataSet_SetPitRequest_Api vdsspr
	INNER JOIN RollsMary.dbo.mAgent ma
		ON vdsspr.CustReferRID = ma.RowID
	WHERE vdsspr.RowID = 0

	UNION ALL

	SELECT 
		ptrapi.RowID,
		ptrapi.CompNo,
		ptrapi.CageCodeIn,
		ptrapi.TicketNumber,
		ptrapi.AgentCodeIn,
		ptrapi.CustType,
		ptrapi.CustReferRID,
		ptrapi.CustName,
		ptrapi.CustTel,
		vdsspr.TranType,
		vdsspr.RecStatus,
		vdsspr.ResponseRemark,
		ptrapi.UUID,
		ptrapi.IVRPwd,
		vdsspr.SeqNo,
		ptrapi.AuthAgentCodeIn,
		vdsspr.ImportRID,
		ptrapi.IVRType, -- added on 20/02/2020
		vdsspr.AppointmentDT,
		ptrapi.RequestID,
		vdsspr.TableTranRID,
		vdsspr.AppointmentCode,
		vdsspr.Title,
		vdsspr.AppointmentContent,
		ptrapi.ShowType,
		vdsspr.CurrCode,
		vdsspr.Amt,
		ptrapi.CancelReason, -- added on 08/04/2020
		vdsspr.LoginAppAgentCodeIn,
		vdsspr.UpdBy,
		@sUpdDT,
		'U' 
	FROM #sDataSet_SetPitRequest_Api vdsspr
	INNER JOIN dbo.PitTranRequest_Api ptrapi 
		ON vdsspr.RowID = ptrapi.RowID
	WHERE vdsspr.RowID != 0

	-- Update 戶主 一熊無戶主data問題
	UPDATE sprl 
	SET 
		sprl.CustReferRID = ma.RowID,
		sprl.CustType = 'OWNER'
	FROM #sPitRequestList sprl
	INNER JOIN RollsMary.dbo.mAgent ma
		ON ma.wUpLvlAgentCodeIn = sprl.AgentCodeIn
		AND ma.wType = 'AUTH'
		AND ma.wAuthIdentity = 'OWNER'
		AND ma.wStatus = 'A'
		AND ma.wCName = sprl.CustName
	WHERE 
		sprl.RowID = 0
		AND sprl.AgentCodeIn = CAST(sprl.CustReferRID AS VARCHAR(14))
	
	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
		   @pErrMsg = '';	

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
		
			SELECT TOP 1 @sCompNo = sprl.CompNo, @sCageCodeIn = sprl.CageCodeIn, @sTickType = 'PTRAPI' FROM #sPitRequestList sprl
		
			SET @sUUID = RollsMary.dbo.fnGetGuid(@pMainCompNo,'PIT')
			SET @sTicketNo = ''
			exec [spa].[GetAutoGenRefNo] @sCompNo, @sCageCodeIn, '', @sTickType, @sTicketNo output;
			

			SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sPitRequestList))
			BEGIN

			-- call [spa].[SetTableTran] 進行BK台
			SET @sXML_TableTran = '';

			SELECT @sXML_TableTran = (
				SELECT
					0 AS RowID,
					CompNo AS wCompNo,
					CAST(TableTranRID AS VARCHAR(14)) AS wTableCodeIn,
					@sUpdDt AS wCurDateTime,
					@sAgentCodeIn AS wAgentCodeIn,
					CustName AS wCustName,
					AppointmentDT AS wBookDateTime,
					NULL AS wBookDateTimeTo,
					AppointmentDT AS wInDateTime,
					NULL AS wOutDateTime,
					NULL AS wCapital,
					NULL AS wRemark,
					'O' AS wStatus,
					UpdBy AS wUpdBy,
					@sUpdDt AS wUpdDt,
					NULL AS wCurrCode,
					NULL AS wFxRate			
				FROM #sPitRequestList 
				WHERE wRowNum = @sLoopStart AND TableTranRID != 0
				FOR XML RAW('Record'), ROOT('DataSet')
			);

			IF @sXML_TableTran IS NOT NULL BEGIN
			INSERT INTO #sRtnTableTranRID
			(
			    ROWID
			)
			EXEC RollsMary.spa.SetTableTran @pXML = @sXML_TableTran,                 -- xml
			                                @pActionType = 'I',           -- char(1)
			                                @pMainCompNo = @pMainCompNo , -- int
			                                @pNonceToken = '',            -- varchar(64)
			                                @pErrCode = @pErrCode OUTPUT, -- int
			                                @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			
			IF @pErrCode > 0
			BEGIN
				RAISERROR(@pErrMsg, 16, 1);
			END;
			
			SET @sRtnTableTranRID = ''
			SELECT @sRtnTableTranRID = ROWID
			FROM #sRtnTableTranRID

			UPDATE sprl 		
			SET TableTranRID = @sRtnTableTranRID
			FROM #sPitRequestList sprl
			WHERE sprl.wRowNum = @sLoopStart

			END

				DECLARE @sRequestJSONdata NVARCHAR(MAX) = 
				(
					SELECT 						
						sprl.RowID,
						sprl.CompNo,
						sprl.CageCodeIn,
						CASE WHEN sprl.RecordState = 'I' THEN @sTicketNo ELSE sprl.TicketNumber END AS TicketNumber,
						sprl.AgentCodeIn,
						sprl.CustType,
						sprl.CustReferRID,
						sprl.CustName,
						sprl.CustTel,
						sprl.TranType,
						sprl.RecStatus,
						sprl.ResponseRemark,
						ISNULL(sprl.UUID, @sUUID) AS UUID,
						sprl.IVRPwd,
						sprl.SeqNo,
						sprl.AuthAgentCodeIn,
						sprl.ImportRID,	
						sprl.IVRType, -- added on 20/02/2020
						sprl.AppointmentDT,
						sprl.RequestID,
						sprl.TableTranRID,
						sprl.AppointmentCode,
						sprl.Title,
						sprl.AppointmentContent,
						sprl.ShowType,
						sprl.CurrCode,
						sprl.Amt,
						sprl.CancelReason, -- added on 08/04/2020
						sprl.LoginAppAgentCodeIn,
						sprl.UpdBy,
						sprl.UpdDT,
						sprl.RecordState 
					FROM #sPitRequestList sprl 
					WHERE wRowNum = @sLoopStart
				FOR JSON AUTO, INCLUDE_NULL_VALUES,  WITHOUT_ARRAY_WRAPPER 
				);

				INSERT INTO #sPitTranRequestRID	(RowID, UUID)
				EXEC spa.SetPitTranRequest_Api @pBaseJson = @pBaseJson ,             -- nvarchar(max)
				                               @pJson = @sRequestJSONdata ,                 -- nvarchar(max)
				                               @pMainCompNo = @pMainCompNo ,             -- int
				                               @pIsReturnRID = @pIsReturnRID ,           -- char(1)
				                               @pErrCode = @pErrCode OUTPUT , -- int
				                               @pErrMsg = @pErrMsg OUTPUT     -- nvarchar(200)
				
			
				IF @pErrCode > 0 BEGIN
					RAISERROR (@pErrMsg, 16, 1);
				END
				SELECT @sRowID = sptrr.RowID FROM #sPitTranRequestRID sptrr
								
				Set @sLoopStart = @sLoopStart + 1
	
			END
			
	   IF @pIsReturnRID = 'Y' BEGIN
	   SELECT RowID, UUID  FROM #sPitTranRequestRID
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
        	@sErrorNum INT, 
            @sCatchErrorMessage NVARCHAR(4000), 
            @xstate INT,
            @sProcedureName VARCHAR(100),
            @sRtnCodeLog INT,
            @sErrMessageLog NVARCHAR(4000),
			@sErrorMessage		NVARCHAR(4000);
        
		    SET @sErrorNum = ERROR_NUMBER(); 
            SET @sCatchErrorMessage = ERROR_MESSAGE(); 
            SET @xstate = XACT_STATE(); 
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @sErrorMessage = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
        IF (@pErrMsg = '')
		SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		PRINT @pErrMsg
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
			THROW
    END CATCH
		   
	IF OBJECT_ID('tempdb..#sPitRequestList') IS NOT NULL 
		DROP TABLE #sPitRequestList

	IF OBJECT_ID('tempdb..#sPitTranRequestRID') IS NOT NULL 
		DROP TABLE #sPitTranRequestRID
	
	IF OBJECT_ID('tempdb..#sDataSet_SetPitRequest_Api') IS NOT NULL 
		DROP TABLE #sDataSet_SetPitRequest_Api
	
	IF OBJECT_ID('tempdb..#sRtnTableTranRID') IS NOT NULL 
		DROP TABLE #sRtnTableTranRID


END


GO
