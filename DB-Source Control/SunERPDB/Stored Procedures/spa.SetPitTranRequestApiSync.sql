SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitTranRequestApiSync]
/*
	Description:
	************
	MARY選返邊條record射去帳房request
	
	Remarks: 
	********
	PitTranRequest_Api ->  RecStatus 唔係A 既就唔SYNC

	*/
	@pBaseJson			NVARCHAR(MAX),
	@pJson				NVARCHAR(MAX),
	@pIVRJson			NVARCHAR(MAX), -- added on 20/02/2020
	@pUpdBy				BIGINT, --  added on 21/02/2020
    @pMainCompNo		INT,
	@pIsReturnRID		CHAR(1) = 'Y',
    @pErrCode			INT = 0 OUTPUT,
    @pErrMsg			NVARCHAR(200) OUTPUT

AS
BEGIN
	SET NOCOUNT ON;
	DECLARE 
	@sBeginTranCount		INT = 0,
	@sJson					NVARCHAR(MAX),
	@sXML_PitTranRequest	XML,
	@sXML_PitTranRequestDtl XML,
	@sUUID					VARCHAR(30),
	@sIVRPwd				VARCHAR(500) = '', -- added on 20/02/2020
	@sRequestID				BIGINT = 0,
	@sTicketNo				VARCHAR(10),
	@sCompNo				INT,
	@sCageCodeIn			VARCHAR(14),
	@sTickType				VARCHAR(5),
	@sAgentCodeIn			VARCHAR(14),
	@sLoopStart				INT = 1,
	@sTestMode				INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@sNonceToken			VARCHAR(64),
	@sMaxSeqNo				INT = 1,
	@sCurrSeqNo				INT = 1,
	@sNow					DATETIME2(7) = dbo.fnUTC8Now();

	
	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);
	
	CREATE TABLE #sPitTranRequestApiRID(
		RowID				BIGINT
	);


	CREATE TABLE #sPitTranRequestRowID(
		RowNum				BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID				BIGINT
	);

	CREATE TABLE #sSetPitTranRequest (
		RowNum				BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID				BIGINT, 
		CompNo				INT, 
		CageCodeIn			VARCHAR(14), 
		TicketNumber		VARCHAR(10), 
		TickType			VARCHAR(5), 
		ReferTable			VARCHAR(30),
		ReferRID			BIGINT,
		AgentCodeIn			VARCHAR(14),
		CustType			VARCHAR(10), 
		CustReferRID		BIGINT, 
		CustName			NVARCHAR(50), 
		CustTel				VARCHAR(20), 
		TranType			VARCHAR(20), 
		RecStatus			CHAR(1), 
		RequestRemark		NVARCHAR(2000), 
		ResponseRemark		NVARCHAR(2000), 
		UUID				VARCHAR(30), 
		SettleUUID			VARCHAR(30), 
		IsIVR				CHAR(1),
		IVRPwd				VARCHAR(500),
		ImportRID			BIGINT,
		SeqNo				INT,
		FollowBy			BIGINT,
		AuthAgentCodeIn		VARCHAR(14), -- added on 12/02/2020
		IVRType				VARCHAR(20), -- added on 12/02/2020
		TableTranRID		BIGINT, -- added on 12/02/2020
		AppointmentCode		VARCHAR(14),  -- added on 12/02/2020
		SourceType			VARCHAR(15),
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7),
		-- InsertSeqNo			INT,
		RecordState			VARCHAR(1)
	);

	CREATE TABLE #sSetPitTranRequestInput(
		RowNum				BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID				BIGINT, 
		CompNo				INT, 
		CageCodeIn			VARCHAR(14), 
		TicketNumber		VARCHAR(10), 
		TickType			VARCHAR(5), 
		ReferTable			VARCHAR(30),
		ReferRID			BIGINT,
		AgentCodeIn			VARCHAR(14),
		CustType			VARCHAR(10), 
		CustReferRID		BIGINT, 
		CustName			NVARCHAR(50), 
		CustTel				VARCHAR(20), 
		TranType			VARCHAR(20), 
		RecStatus			CHAR(1), 
		RequestRemark		NVARCHAR(2000), 
		ResponseRemark		NVARCHAR(2000), 
		UUID				VARCHAR(30), 
		SettleUUID			VARCHAR(30), 
		IsIVR				CHAR(1),
		IVRPwd				VARCHAR(500),
		ImportRID			BIGINT,
		SeqNo				INT,
		FollowBy			BIGINT,
		AuthAgentCodeIn		VARCHAR(14), -- added on 12/02/2020
		IVRType				VARCHAR(20), -- added on 12/02/2020
		TableTranRID		BIGINT, -- added on 12/02/2020
		AppointmentCode		VARCHAR(14),  -- added on 12/02/2020
		SourceType			VARCHAR(15),
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7),
		InsertSeqNo			INT,
		RecordState			VARCHAR(1)
	)


	CREATE TABLE #sSetPitTranRequestDtl (
		RowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID				BIGINT, 
		PitTranRequestRID	BIGINT, 
		ShowType			VARCHAR(5),
		RollTranNo			VARCHAR(14), 
		RollType			VARCHAR(20),
		ReferNo				VARCHAR(15), 
		CurrCode			VARCHAR(3), 
		Amt					NUMERIC(18,4), 
		ToAgentCodeIn		VARCHAR(14),
		SettleUUID			VARCHAR(30), 
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7),
		RecordState			VARCHAR(1)
	);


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

	INSERT INTO #sPitTranRequestApiRID
	(
	    RowID
	)
	SELECT
		RowID
	FROM OPENJSON(@pJson) WITH (
		RowID			BIGINT '$.RowID'
	)

	-- Set @sIVRPwd
	SELECT 
	@sIVRPwd = IVRPwd,
	@sRequestID = RequestID
	FROM OPENJSON(@pIVRJson) 
	WITH (			 	  
		IVRPwd VARCHAR(500) '$.IVRPwd',
		RequestID	BIGINT '$.RequestID'		
	);

	-- find records in dbo.PitTranRequest_Api by joining RID from input param
	INSERT INTO #sSetPitTranRequest
	(
	    RowID,
	    CompNo,
	    CageCodeIn,
	    TicketNumber,
	    TickType,
	    ReferTable,
	    ReferRID,
	    AgentCodeIn,
	    CustType,
	    CustReferRID,
	    CustName,
	    CustTel,
	    TranType,
	    RecStatus,
	    RequestRemark,
	    ResponseRemark,
	    UUID,
	    SettleUUID,
	    IsIVR,
	    IVRPwd,
	    ImportRID,
	    SeqNo,
	    FollowBy,
		AuthAgentCodeIn,  -- added on 12/02/2020
		IVRType,  -- added on 12/02/2020
		TableTranRID,  -- added on 12/02/2020
		AppointmentCode,  -- added on 12/02/2020
		SourceType,
	    UpdBy,
	    UpdDT,
	    RecordState
	)
	SELECT 
		DISTINCT
		0 AS RowID,
		CompNo,
		CageCodeIn,
		TicketNumber,
		'B' AS TickType, -- #15 預約去帳房request的...全部都係優先 <--- sync當晒係B ticket
		'' AS ReferTable,  
		0 AS ReferRID,
		AgentCodeIn,
		CustType,
		CustReferRID,
		CustName,
		CustTel,
		ptra.TranType,
		'W' AS RecStatus,
		N'' AS RequestRemark,
		ResponseRemark,
		UUID,
		'' AS SettleUUID,
		CASE WHEN 
			@sIVRPwd <> '' THEN 'Y' 
		ELSE 
			CASE WHEN ptra.IVRPwd <> '' THEN 'Y'  ELSE 'N' END 
		END	AS IsIVR,
		CASE WHEN 
			@sIVRPwd <> '' THEN @sIVRPwd ELSE ptra.IVRPwd 
		END AS IVRPwd,
		ptra.RowID AS ImportRID,
		1 AS SeqNo,
		@pUpdBy AS FollowBy,
		CASE WHEN 
			@sIVRPwd <> '' THEN CAST(CustReferRID AS VARCHAR(14))
		ELSE ptra.AuthAgentCodeIn END AS AuthAgentCodeIn,
		CASE WHEN 
			@sIVRPwd <> '' THEN 'PITPAD' ELSE ptra.IVRType 
		END AS IVRType,  -- added on 12/02/2020
		ptra.TableTranRID AS TableTranRID,  -- added on 12/02/2020
		ptra.AppointmentCode AS AppointmentCode,  -- added on 12/02/2020
		'PITPAD' AS SourceType,
		@pUpdBy AS UpdBy, -- added on 21/02/2020
		@sNow AS UpdDT,
		'I' AS RecordState
	FROM dbo.PitTranRequest_Api ptra
	INNER JOIN #sPitTranRequestApiRID sptrar
		ON sptrar.RowID = ptra.RowID
	INNER JOIN RollsMary.dbo.mAgent ma 
		ON ptra.AgentCodeIn = ma.wAgentCodeIn AND ma.wStatus = 'A'



	-- update seqno 
	DECLARE @sCurrentSeqNo INT = 1,
			@sNoCardOperations CHAR(1) = 'N',
			@sCount INT;

	SELECT
	@sNoCardOperations = 'Y'
	FROM #sSetPitTranRequest
	WHERE TranType IN ('PAYCOMM','DEPOSIT','WITHDRAWAL','TRANSFER')

	SELECT 
	@sCurrentSeqNo = MAX(ssptr.SeqNo)
	FROM #sSetPitTranRequest ssptr
	
	SELECT 
	@sCount = COUNT(*)
	FROM #sSetPitTranRequest ssptr
	

	UPDATE ssptr
	SET 
	ssptr.SeqNo = CASE WHEN @sCount = 1 OR (@sNoCardOperations = 'N' AND @sCount > 1) THEN 1 
					ELSE @sCurrentSeqNo + 1 END,
	ssptr.TranType = 'CHECKIN' -- change to checkin after checking seqno
	FROM #sSetPitTranRequest ssptr
	WHERE TranType = ('CASHCHECKIN')

	SELECT 
	@sCurrentSeqNo = MAX(ssptr.SeqNo)
	FROM #sSetPitTranRequest ssptr

	UPDATE ssptr
	SET 
	ssptr.SeqNo = CASE WHEN @sCount = 1 THEN 1 
					 WHEN @sNoCardOperations = 'N' AND @sCount > 1 THEN 2
					ELSE @sCurrentSeqNo + 1 END,
	ssptr.TranType = 'CHECKIN' -- change to checkin after checking seqno
	FROM #sSetPitTranRequest ssptr
	WHERE TranType = ('MARKERCHECKIN')


	INSERT INTO #sSetPitTranRequestInput
	(
	    RowID,
	    CompNo,
	    CageCodeIn,
	    TicketNumber,
	    TickType,
	    ReferTable,
	    ReferRID,
	    AgentCodeIn,
	    CustType,
	    CustReferRID,
	    CustName,
	    CustTel,
	    TranType,
	    RecStatus,
	    RequestRemark,
	    ResponseRemark,
	    UUID,
	    SettleUUID,
	    IsIVR,
	    IVRPwd,
	    ImportRID,
	    SeqNo,
	    FollowBy,
	    AuthAgentCodeIn,
	    IVRType,
	    TableTranRID,
	    AppointmentCode,
		SourceType,
	    UpdBy,
	    UpdDT,
	    InsertSeqNo,
	    RecordState
	)
	SELECT
		ssptr.RowID,
		ssptr.CompNo,
		ssptr.CageCodeIn,
		ssptr.TicketNumber,
		ssptr.TickType,
		ssptr.ReferTable,
		ssptr.ReferRID,
		ssptr.AgentCodeIn,
		ssptr.CustType,
		ssptr.CustReferRID,
		ssptr.CustName,
		ssptr.CustTel,
		ssptr.TranType,
		ssptr.RecStatus,
		ssptr.RequestRemark,
		ssptr.ResponseRemark,
		ssptr.UUID,
		ssptr.SettleUUID,
		ssptr.IsIVR,
		ssptr.IVRPwd,
		ssptr.ImportRID,
		ssptr.SeqNo,
		ssptr.FollowBy,
		ssptr.AuthAgentCodeIn,
		ssptr.IVRType,
		ssptr.TableTranRID,
		ssptr.AppointmentCode,
		ssptr.SourceType,
		ssptr.UpdBy,
		ssptr.UpdDT,
		ROW_NUMBER() OVER (PARTITION BY ssptr.SeqNo ORDER BY ImportRID) AS InsertSeqNo,
		ssptr.RecordState
	FROM #sSetPitTranRequest ssptr

	--UPDATE ssptr
	--SET ssptr.InsertSeqNo = ROW_NUMBER() OVER (PARTITION BY SeqNo ORDER BY ImportRID) 
	--FROM #sSetPitTranRequest ssptr



	
	-- find Dtl data in dbo.PitTranRequest_Api by joining RID from input param
	INSERT INTO #sSetPitTranRequestDtl
	(
	    RowID,
	    PitTranRequestRID,
	    ShowType,
	    RollTranNo,
	    RollType,
	    ReferNo,
	    CurrCode,
	    Amt,
		ToAgentCodeIn,
	    SettleUUID,
	    UpdBy,
	    UpdDT,
	    RecordState
	)
	SELECT
		0 AS RowID,
	    ptra.RowID AS PitTranRequestRID,
	    ShowType,
	    '' AS RollTranNo,
	     CASE 
			WHEN ptra.TranType = 'CASHCHECKIN' THEN 'CHIPB'
			WHEN ptra.TranType = 'MARKERCHECKIN' THEN 'IOU'
			ELSE ''
		END AS RollType,
	    '' AS ReferNo,
	    CurrCode,
	    Amt,
		'' AS ToAgentCodeIn,
	    '' AS SettleUUID,
	    @pUpdBy AS UpdBy,
	    @sNow AS UpdDT,
	    'I' AS RecordState
	FROM dbo.PitTranRequest_Api ptra
	INNER JOIN #sPitTranRequestApiRID sptrar
		ON sptrar.RowID = ptra.RowID


	
	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
	BEGIN TRY


	IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
    END
		
		-- checking: RecStatus 唔係A 既就唔SYNC
		IF (
			SELECT 
			COUNT(*)
			FROM #sPitTranRequestApiRID sptrar
			INNER JOIN
			dbo.PitTranRequest_Api ptra
				ON sptrar.RowID = ptra.RowID
			WHERE
				ptra.RecStatus <> 'A'
			) > 0
		BEGIN
			SET @pErrCode = 1;
			SET @pErrMsg = N'預約記錄已提交/被取消, 所以不能提交';
			RAISERROR(@pErrMsg, 11, 1);
		END

	
		IF 
		(
			SELECT 
			COUNT(*)
			FROM dbo.PitTranRequest_Api ptra
			INNER JOIN #sPitTranRequestApiRID sptrar
				ON sptrar.RowID = ptra.RowID
			WHERE ptra.AgentCodeIn = ''
		) > 0 
		BEGIN
			SET @pErrCode = 2;
			SET @pErrMsg = N'沒有戶口及戶口名不能提交預約記錄';
			RAISERROR(@pErrMsg, 11, 1);
		END
		
		SET @sLoopStart = 1
		WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sSetPitTranRequestInput))
		BEGIN
			SELECT
            @sCurrSeqNo = ssptr.SeqNo 
			FROM #sSetPitTranRequestInput ssptr
			WHERE  RowNum = @sLoopStart

			-- assign @sTicketNo group by seqNo 
			IF @sLoopStart = 1 OR @sCurrSeqNo > @sMaxSeqNo BEGIN
				SELECT 
				@sCompNo = sdsptr.CompNo,
				@sCageCodeIn = sdsptr.CageCodeIn,
				@sTickType = 'PTR_' + sdsptr.TickType
				FROM #sSetPitTranRequestInput sdsptr
				WHERE sdsptr.RowNum = @sLoopStart
			
					SET @sUUID = RollsMary.dbo.fnGetGuid(@pMainCompNo,'PIT')
					SET @sTicketNo = ''
					exec [spa].[GetAutoGenRefNo] @sCompNo, @sCageCodeIn, '', @sTickType, @sTicketNo output;
				
				SET @sMaxSeqNo = @sCurrSeqNo;
			END

			SET @sXML_PitTranRequest = ''

			SELECT @sXML_PitTranRequest = (
				SELECT 
				sdsptr.RowID,
				sdsptr.CompNo,
				sdsptr.CageCodeIn,
				@sTicketNo  AS TicketNumber,
				sdsptr.TickType,
				sdsptr.ReferTable,
				sdsptr.ReferRID,
				sdsptr.AgentCodeIn,
				sdsptr.CustType,
				sdsptr.CustReferRID,
				sdsptr.CustName,
				sdsptr.CustTel,
				sdsptr.TranType,
				sdsptr.RecStatus,
				sdsptr.RequestRemark,
				sdsptr.ResponseRemark,
				@sUUID AS UUID,
				sdsptr.SettleUUID,
				sdsptr.IsIVR,
				sdsptr.IVRPwd,
				sdsptr.ImportRID,
				sdsptr.InsertSeqNo AS SeqNo,
				sdsptr.FollowBy,
				sdsptr.AuthAgentCodeIn,
				sdsptr.IVRType,
				sdsptr.TableTranRID,
				sdsptr.AppointmentCode,
				sdsptr.SourceType,
				sdsptr.UpdBy,
				sdsptr.UpdDT,
				sdsptr.RecordState
				FROM #sSetPitTranRequestInput sdsptr
				Where RowNum = @sLoopStart
				FOR XML RAW('Record'), ROOT('DataSet')
			
			)

			INSERT INTO #sPitTranRequestRowID(
				RowID
			)
			EXEC spa.SetPitTranRequest @pXML = @sXML_PitTranRequest,  -- xml
										@pMainCompNo = @pMainCompNo,   -- int
										@pTestMode = @sTestMode,       -- int
										@pIsReturnRID = 'Y',           -- char(1)
										@pNonceToken = @sNonceToken,   -- varchar(64)
										@pErrCode = @pErrCode OUTPUT, -- int
										@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		
		
			IF @pErrCode > 0
			BEGIN
				RAISERROR(@pErrMsg, 16, 1);
			END;

		

			-- update new RowID in Dtl temp table
			UPDATE ssptrd
			SET ssptrd.PitTranRequestRID = sptrr.RowID
			FROM #sSetPitTranRequestDtl ssptrd
			--INNER JOIN #sSetPitTranRequest ssptr
			--	ON ssptrd.PitTranRequestRID =  ssptr.ImportRID
			INNER JOIN 
			#sPitTranRequestRowID sptrr
				ON ssptrd.RowNum = sptrr.RowNum
			WHERE ssptrd.RowNum = @sLoopStart

			SET @sXML_PitTranRequestDtl = ''

			SELECT @sXML_PitTranRequestDtl = (
				SELECT 
				ssptrd.RowID,
				ssptrd.PitTranRequestRID,
				ssptrd.ShowType,
				ssptrd.RollTranNo,
				ssptrd.RollType,
				ssptrd.ReferNo,
				ssptrd.CurrCode,
				ssptrd.Amt,
				ssptrd.ToAgentCodeIn,
				ssptrd.SettleUUID,
				ssptrd.UpdBy,
				ssptrd.UpdDT,
				ssptrd.RecordState
				FROM #sSetPitTranRequestDtl ssptrd
				WHERE ssptrd.RowNum = @sLoopStart
				FOR XML RAW('Record'), ROOT('DataSet')
			)



			EXEC spa.SetPitTranRequestDtl @pXML = @sXML_PitTranRequestDtl, -- xml
											@pMainCompNo = @pMainCompNo,   -- int
											@pTestMode = @sTestMode,       -- int
											@pIsReturnRID = 'N',           -- char(1)
											@pNonceToken = @sNonceToken,   -- varchar(64)
											@pErrCode = @pErrCode OUTPUT,  -- int
											@pErrMsg = @pErrMsg OUTPUT     -- nvarchar(200)
		

		
			IF @pErrCode > 0
			BEGIN
				RAISERROR(@pErrMsg, 16, 1);
			END;

			Set @sLoopStart = @sLoopStart + 1
	
		END
		-- end of loop here 

		-- After all previous steps are done , update records in dbo.PitTranRequest_Api to 'C'
		-- SYNC 完要UPDATE dbo.PitTranRequest_Api 個STATUS 做 C

		DECLARE @sPitTranRequestApiJSONdata NVARCHAR(MAX) = 
		(
			SELECT 						
				ptra.RowID,
                ptra.CompNo,
                ptra.CageCodeIn,
                ptra.TicketNumber,
                ptra.CrtTimestamp,
                ptra.AgentCodeIn,
                ptra.CustType,
                ptra.CustReferRID,
                ptra.CustName,
                ptra.CustTel,
                ptra.TranType,
                'C' AS RecStatus,  -- update status to 'C'
                ptra.ResponseRemark,
                ptra.UUID,
                CASE WHEN @sIVRPwd <> '' THEN @sIVRPwd ELSE ptra.IVRPwd END AS IVRPwd,
                ptra.SeqNo,
                CASE WHEN @sIVRPwd <> '' THEN CAST(ptra.CustReferRID AS VARCHAR(14)) ELSE ptra.AuthAgentCodeIn END AS AuthAgentCodeIn,
                ptra.ImportRID,
				CASE WHEN @sIVRPwd <> '' THEN 'PITPAD' ELSE ptra.IVRType END AS IVRType,
                ptra.AppointmentDT,
                CASE WHEN @sRequestID <> 0 THEN @sRequestID ELSE ptra.RequestID END AS RequestID,
                ptra.TableTranRID,
                ptra.AppointmentCode,
                ptra.Title,
                ptra.AppointmentContent,
                ptra.ShowType,
                ptra.CurrCode,
                ptra.Amt,
				ptra.CancelReason, -- added on 08/04/2020 
				ptra.LoginAppAgentCodeIn,
                @pUpdBy AS UpdBy,
                @sNow AS UpdDT,
				'U' AS RecordState
			FROM dbo.PitTranRequest_Api ptra 
			INNER JOIN #sPitTranRequestApiRID sptrar
				ON ptra.RowID = sptrar.RowID
			FOR JSON AUTO, INCLUDE_NULL_VALUES
		);

		EXEC spa.SetPitTranRequest_Api @pBaseJson = @pBaseJson ,              -- nvarchar(max)
				                        @pJson = @sPitTranRequestApiJSONdata , -- nvarchar(max)
				                        @pMainCompNo = @pMainCompNo ,          -- int
				                        @pIsReturnRID = 'N' ,                  -- char(1)
				                        @pErrCode = @pErrCode OUTPUT ,         -- int
				                        @pErrMsg = @pErrMsg OUTPUT             -- nvarchar(200)
		IF @pErrCode > 0 BEGIN
			RAISERROR (@pErrMsg, 16, 1);
		END


		IF (@pIsReturnRID = 'Y') BEGIN
				SELECT
				RowID
				FROM #sPitTranRequestRowID
		END


		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
				IF @sTestMode = 1
					ROLLBACK;
				ELSE
					COMMIT;
		END


	END TRY
    BEGIN CATCH
		  DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000),
				@sErrorMessage		NVARCHAR(4000);
        
			SET @sErrorNum = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @sErrorMessage = CONCAT(@pErrMsg, @sCatchErrorMessage);
        IF (@pErrMsg = '')
		SET @pErrMsg = CONCAT(@pErrMsg, @sCatchErrorMessage);
		--SELECT @pErrMsg
		--PRINT @pErrMsg
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH


	IF OBJECT_ID('tempdb..#sPitTranRequestApiRID') IS NOT NULL
		DROP TABLE #sPitTranRequestApiRID
	IF OBJECT_ID('tempdb..#sPitTranRequestRowID') IS NOT NULL
		DROP TABLE #sPitTranRequestRowID
	
	IF OBJECT_ID('tempdb..#sSetPitTranRequest') IS NOT NULL
		DROP TABLE #sSetPitTranRequest
	IF OBJECT_ID('tempdb..#sSetPitTranRequestInput') IS NOT NULL
		DROP TABLE #sSetPitTranRequestInput
	IF OBJECT_ID('tempdb..#sSetPitTranRequestDtl') IS NOT NULL
		DROP TABLE #sSetPitTranRequestDtl

END
GO
