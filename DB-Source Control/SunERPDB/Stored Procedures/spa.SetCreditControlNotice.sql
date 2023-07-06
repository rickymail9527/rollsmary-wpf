SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCreditControlNotice]
    /*
	Description:
	************
	This SP is used to insert or update dbo.CreditControlNotice

	Remarks: 
	********
	DECLARE @pErrCode INT,
        @pErrMsg NVARCHAR(200);
		EXEC [spa].[SetCreditControlNotice] N'{"TestMode":0,"NonceToken":""}',N'{"RowID":0,"CompNo":80,"CageCodeIn":"8000000001","CrtTimestamp":"","AgentCodeIn":"1000010180","NoticeGrp":"=bw5Rk","Notice":"99","NoticeDate":"2019-09-25","ApprovalRemark":"","ApprovalStatus":"P","ApprovedBy":10000000019783,"UpdBy":10000000019783,"UpdDt":"","RecordState":"I"}', 80, 'Y', 
	@pErrCode output,@pErrMsg OUTPUT

	
	*/
    @pBaseJson NVARCHAR(MAX),
    @pJson NVARCHAR(MAX),
    @pMainCompNo INT,
    @pIsReturnRID CHAR(1) = 'Y',
    @pErrCode INT = 0 OUTPUT,
    @pErrMsg NVARCHAR(200) OUTPUT
AS
BEGIN

    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

    DECLARE @sBeginTranCount INT = 0,
            @sThisTableName VARCHAR(50) = 'CreditControlNotice', -- For RowID
			@sTotalRequestedRecords INT,
            @sRowID BIGINT = 0,
			@sApprovalStatus CHAR(1),
			@sSupervisorSuggestion NVARCHAR(1000),
			@sPresidentSuggestion NVARCHAR(1000),
			@sRecordState CHAR(1),
			@sIsStateUpdate BIT,
			@sIsSuggestionUpdate BIT,
			@sUUID VARCHAR(30),
			@sXML_SMSQue        XML  = NULL,
			@sJsonSMSQueRequest NVARCHAR(4000),
			@sMainCompNo INT,
			@sUpdBy BIGINT,
            @sLoopStart INT = 1,
            @sUpdDt DATETIME2(7) = dbo.fnUTC8Now(),
            @sTestMode INT = 0,                                  -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
            @sNonceToken VARCHAR(64);                            -- added on 28/08/2019


    DECLARE @BaseJsonDataTable TABLE
    (
        TestMode INT,
        NonceToken VARCHAR(64)
    );

    DECLARE @vDataSet_SetCreditControlNotice TABLE
    (
        wRowNum BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID BIGINT,
        CompNo INT,
        CageCodeIn VARCHAR(14),
        CrtTimestamp DATETIME2(7),
        AgentCodeIn VARCHAR(14),
        NoticeGrp VARCHAR(10),
        Notice NVARCHAR(MAX),
        NoticeDate DATE,
        ApprovalRemark NVARCHAR(1000),
        ApprovalStatus CHAR(1),
        ApprovedBy BIGINT,
        UpdBy BIGINT,
        UpdDT DATETIME2(7),
		NoticeTitle VARCHAR(30),
		ApproverSuggestion NVARCHAR(1000),
		SupervisorSuggestion NVARCHAR(1000),
		SupervisorStatus CHAR(1),
		PresidentSuggestion NVARCHAR(1000),
		RecType	varchar(15),
        RecordState CHAR(1)
    );

	DECLARE @ApprovalStatusList TABLE
    (
        ApprovalStatus CHAR(1)
    );

	INSERT INTO @ApprovalStatusList
	(
	    ApprovalStatus
	)
	VALUES
	('P'),
	('S'),
	('C')

    -- insert baseJson and Json into temp tables 

    INSERT INTO @BaseJsonDataTable
    (
        TestMode,
        NonceToken
    )
    SELECT TestMode,
           NonceToken
    FROM
        OPENJSON(@pBaseJson)
        WITH
        (
            TestMode INT '$.TestMode',
            NonceToken VARCHAR(64) '$.NonceToken'
        );

    IF EXISTS (SELECT 1 FROM @BaseJsonDataTable b)
    BEGIN
        SELECT TOP 1
               @sTestMode = ISNULL(b.TestMode, 0),
               @sNonceToken = ISNULL(b.NonceToken, '')
        FROM @BaseJsonDataTable b;
    END;


    INSERT INTO @vDataSet_SetCreditControlNotice
    (
        RowID,
        CompNo,
        CageCodeIn,
        CrtTimestamp,
        AgentCodeIn,
        NoticeGrp,
        Notice,
        NoticeDate,
        ApprovalRemark,
        ApprovalStatus,
        ApprovedBy,
        UpdBy,
        UpdDT,
		NoticeTitle,
		ApproverSuggestion,
		SupervisorSuggestion,
		SupervisorStatus,
		PresidentSuggestion,
		RecType,
        RecordState
    )
    SELECT RowID,
           CompNo,
           CageCodeIn,
           CrtTimestamp,
           AgentCodeIn,
           NoticeGrp,
           Notice,
           NoticeDate,
           ApprovalRemark,
           ApprovalStatus,
           ApprovedBy,
           UpdBy,
           UpdDt,
		   NoticeTitle,
		   ApproverSuggestion,
		   SupervisorSuggestion,
		   SupervisorStatus,
		   PresidentSuggestion,
		   RecType,
           RecordState
    FROM
        OPENJSON(@pJson)
        WITH
        (
            RowID					BIGINT '$.RowID',
            CompNo					INT '$.CompNo',
            CageCodeIn				VARCHAR(14) '$.CageCodeIn',
            CrtTimestamp			DATETIME2(7) '$.CrtTimestamp',
            AgentCodeIn				VARCHAR(14) '$.AgentCodeIn',
            NoticeGrp				VARCHAR(10) '$.NoticeGrp',
            Notice					NVARCHAR(MAX) '$.Notice',
            NoticeDate				DATE '$.NoticeDate',
            ApprovalRemark			NVARCHAR(1000) '$.ApprovalRemark',
            ApprovalStatus			CHAR(1) '$.ApprovalStatus',
            ApprovedBy				BIGINT '$.ApprovedBy',
            UpdBy					BIGINT '$.UpdBy',
            UpdDt					DATETIME2(7) '$.UpdDt',
			NoticeTitle				VARCHAR(30) '$.NoticeTitle',
			ApproverSuggestion		NVARCHAR(1000) '$.ApproverSuggestion',
			SupervisorSuggestion	NVARCHAR(1000) '$.SupervisorSuggestion',
			SupervisorStatus		CHAR(1) '$.SupervisorStatus',
			PresidentSuggestion		NVARCHAR(1000) '$.PresidentSuggestion',
			RecType					VARCHAR(15) '$.RecType',
            RecordState				CHAR(1) '$.RecordState'
        );
	SELECT @sTotalRequestedRecords = COUNT(1) FROM @vDataSet_SetCreditControlNotice


    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg = '';

    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        -- loop here
        SET @sLoopStart = 1;
        WHILE (@sLoopStart <= @sTotalRequestedRecords)
        BEGIN
			SET @sIsStateUpdate = 0
			SELECT 
				@sRowID = RowID, 
				@sApprovalStatus = ApprovalStatus, 
				@sMainCompNo = CompNo,
				@sUpdBy = UpdBy,
				@sSupervisorSuggestion = SupervisorSuggestion,
				@sPresidentSuggestion = PresidentSuggestion,
				@sRecordState = RecordState
                FROM @vDataSet_SetCreditControlNotice
                WHERE wRowNum = @sLoopStart

            IF @sRecordState = 'I'
            BEGIN
				SET @sIsStateUpdate = 1
                EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;


                INSERT INTO dbo.CreditControlNotice
                (
                    RowID,
                    CompNo,
                    CageCodeIn,
                    CrtTimestamp,
                    AgentCodeIn,
                    NoticeGrp,
                    Notice,
                    NoticeDate,
                    ApprovalRemark,
                    ApprovalStatus,
                    ApprovedBy,
                    UpdBy,
                    UpdDT,
					NoticeTitle,
				    ApproverSuggestion,
				    SupervisorSuggestion,
				    SupervisorStatus,
				    PresidentSuggestion,
					RecType
                )
                SELECT @sRowID,
                       CompNo,
                       CageCodeIn,
                       @sUpdDt AS CrtTimestamp,
                       AgentCodeIn,
                       NoticeGrp,
                       Notice,
                       NoticeDate,
                       ApprovalRemark,
                       ApprovalStatus,
                       ApprovedBy,
                       UpdBy,
                       @sUpdDt AS UpdDT,
					   NoticeTitle,
					   ApproverSuggestion,
					   SupervisorSuggestion,
					   SupervisorStatus,
					   PresidentSuggestion,
					   RecType
                FROM @vDataSet_SetCreditControlNotice
                WHERE wRowNum = @sLoopStart;

                UPDATE @vDataSet_SetCreditControlNotice
                SET RowID = @sRowID
                WHERE wRowNum = @sLoopStart;

				
            END;
            ELSE IF @sRecordState = 'U'
            BEGIN
				SET @sIsStateUpdate = 0
				SET @sIsSuggestionUpdate = 0
				SELECT
					@sIsStateUpdate = CASE WHEN ccn.ApprovalStatus <> @sApprovalStatus THEN 1 ELSE 0 END,
					@sIsSuggestionUpdate = CASE WHEN (@sSupervisorSuggestion IS NOT NULL AND @sSupervisorSuggestion <> '' AND ccn.SupervisorSuggestion <> @sSupervisorSuggestion) OR (@sPresidentSuggestion IS NOT NULL AND @sPresidentSuggestion <> '' AND ccn.PresidentSuggestion <> @sPresidentSuggestion) THEN 1 ELSE 0 END
				FROM 
					dbo.CreditControlNotice ccn
				WHERE
					ccn.RowID = @sRowID
					

                UPDATE ccn
                SET NoticeGrp = tmp.NoticeGrp,
                    Notice = tmp.Notice,
                    NoticeDate = tmp.NoticeDate,
                    ApprovalRemark = tmp.ApprovalRemark,
                    ApprovalStatus = tmp.ApprovalStatus,
                    ApprovedBy = tmp.ApprovedBy,
                    UpdBy = tmp.UpdBy,
                    UpdDT = @sUpdDt,
					NoticeTitle = tmp.NoticeTitle,
					ApproverSuggestion = tmp.ApproverSuggestion,
					SupervisorSuggestion = tmp.SupervisorSuggestion,
					SupervisorStatus = tmp.SupervisorStatus,
					PresidentSuggestion = tmp.PresidentSuggestion,
					ccn.RecType = tmp.RecType
                FROM dbo.CreditControlNotice ccn
                    INNER JOIN @vDataSet_SetCreditControlNotice tmp
                        ON tmp.wRowNum = @sLoopStart
                           AND tmp.RowID = ccn.RowID;


            END;
            ELSE IF @sRecordState = 'D'
            BEGIN

                SET @pErrCode = 1;
                RAISERROR('Deleted operation is not allowed', 16, 1);
            END;
			
			EXEC [spa].[SetCreditControlNoticeChange] @pMainCompNo = @pMainCompNo,             -- int
			                                        @pRowID = @sRowID,                  -- bigint
													@pUUID = @sUUID OUTPUT,
			                                        @pErrCode = @pErrCode OUTPUT, -- int
			                                        @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)			

			
			IF (@sIsStateUpdate = 1 AND @sApprovalStatus IN ('P', 'A', 'R', 'S', 'C'))
			BEGIN
				--  SetSMSQueProcs 
				SET @sJsonSMSQueRequest =
				(
					SELECT 'CREDIT_CONTROL_NOTICE' 			  AS pSMSType,
							ccc.AgentCodeIn                   AS pAgentCodeIn,
							@sRowID							  AS pRowID,
							@sUUID                            AS pUUID,
							NULL                              AS pRefNoBPlay,
							NULL                              AS pCageCName,
							NULL                              AS pCageEName,
							ccc.CompNo                        AS pCompNo,
							ccc.CageCodeIn                    AS pCageCodeIn,
							ccc.UpdBy                         AS pUpdBy
					FROM dbo.CreditControlNotice AS ccc
					WHERE ccc.RowID = @sRowID
					FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES
				);

				SET @sXML_SMSQue =
				(
					SELECT 
						0                                 AS RowID,
						@sMainCompNo                      AS CompNo,
						'CREDIT_CONTROL_NOTICE' 		  AS SMSType,
						@sRowID                           AS ReferRID,
						@sUUID                            AS UUID,
						@sJsonSMSQueRequest               AS JsonRequest,
						''                                AS JsonContent,
						'O'                               AS RecStatus,
						@sUpdDt                             AS CrtDT,
						@sUpdBy                           AS CrtBy,
						@sUpdDt                             AS UpdDT,
						@sUpdBy                           AS UpdBy,
						''                                AS Response,
						5                                 AS Priority,
						@sUpdDt                             AS ActionDT
					FOR XML RAW('Record'), ROOT('DataSet')
				);

				EXEC spa.SetSMSQueProcs @pXML = @sXML_SMSQue,
										@pActionType = 'I',
										@pMainCompNo = @sMainCompNo,
										@pTestMode = 0,
										@pIsReturnRID = 'N',
										@pNonceToken = '',
										@pErrCode = @pErrCode OUTPUT,
										@pErrMsg = @pErrMsg OUTPUT;
			END
            SET @sLoopStart = @sLoopStart + 1;

        END;

        -- Return RowID affected
        IF (@pIsReturnRID = 'Y')
        BEGIN
            SELECT RowID
            FROM @vDataSet_SetCreditControlNotice;
        END;

		



		--SYNC to SUNPPL
		IF EXISTS (SELECT 1 FROM @vDataSet_SetCreditControlNotice WHERE RecordState IN ('I','U'))
		BEGIN
			DECLARE @sPendingCnt INT,
			@pTimeStamp DATETIME2,
			@sURL NVARCHAR(1000),
			@sPostData NVARCHAR(MAX),                
            @sAPILogRtnCode INT,
            @sAPILogErrMsg NVARCHAR(200);

			SET @sURL = (SELECT TOP(1) wValue FROM RollsMary.dbo.mSysTable WHERE wItemCode = 'ASSISTANTMONITORSUMMARY_SUNPEOPLE_URL_V2');

			SELECT TOP 1 @pTimeStamp = ccn.UpdDT FROM dbo.CreditControlNotice ccn ORDER BY ccn.UpdDT DESC
            -- Old
			--SELECT @sPendingCnt = COUNT(1) FROM dbo.CreditControlNotice ccn WHERE ccn.ApprovalStatus = 'P'

			--;WITH cteAppover AS (
			--	SELECT mu.wADAccount
			--	FROM dbo.Approver a
			--	INNER JOIN RollsMary.dbo.mUsr mu
			--	ON a.UserID = mu.RowID
			--	WHERE a.GroupType = 'CREDITNOTICE'
			--	AND a.RecStatus = 'A'
			--	AND mu.wStatus = 'ACTIVE'
			--)

			--SELECT * 
			--INTO #sApprover
			--FROM cteAppover


			;WITH cteNoticeCount AS (
				SELECT 
					asl.ApprovalStatus,
					CASE WHEN asl.ApprovalStatus = 'P' THEN 'APPROVER' ELSE CASE WHEN asl.ApprovalStatus = 'S' THEN 'SUPERVISOR' ELSE 'PRESIDENT' END END AS ApproverType,
					SUM(CASE WHEN ccn.RowID IS NULL THEN 0 ELSE 1 END) AS PendingCnt
				FROM @ApprovalStatusList asl
				LEFT JOIN dbo.CreditControlNotice ccn
					ON ccn.ApprovalStatus = asl.ApprovalStatus
				GROUP BY asl.ApprovalStatus
			),		
			cteAppover AS (
				SELECT 
					mu.wADAccount,
					PendingCnt
				FROM dbo.Approver a
				INNER JOIN RollsMary.dbo.mUsr mu
					ON a.UserID = mu.RowID
				INNER JOIN cteNoticeCount cnc
					ON cnc.ApproverType = a.ApproverType
				WHERE 
					a.GroupType = 'CREDITNOTICEV2'
					AND a.RecStatus = 'A'
					AND mu.wStatus = 'ACTIVE'
			)

			SELECT * 
			INTO #sApprover
			FROM cteAppover c
			WHERE c.wADAccount <> ''
			
			IF EXISTS(SELECT COUNT(1) FROM #sApprover)
			BEGIN
				-- Old
				--SELECT  @sPostData = CONCAT(
				--	'{', 
				--		'"token":"4f022cc8c8b0cb221f4082b7cb2d750a",',
				--		'"timestamp":"', FORMAT(DATEADD(HOUR, DATEDIFF(HOUR, GETDATE(), GETUTCDATE()), @pTimeStamp), 'yyyy-MM-dd HH:mm:ss.fffffff'), '",', -- utc
				--		'"affectedUsers":', CONCAT('[', STUFF((SELECT CONCAT(',', '{', '"adAccount":"', wADAccount , '","function":"', 'EXAMINE', '","value":', CONVERT(VARCHAR, @sPendingCnt), '}') FROM #sApprover FOR XML PATH('')), 1, 1, N''), ']'), 
				--	'}'
				--);
				BEGIN -- Insert Into dbo.eAssistantMonitorSummary
					DECLARE @sFunction VARCHAR(50) = 'EXAMINE';

					BEGIN -- Update existing records
						UPDATE eams
						SET eams.wCount = sd.PendingCnt,
							eams.wUpdDT = @pTimeStamp
						FROM Rollsmary.dbo.eAssistantMonitorSummary         AS eams
						INNER JOIN #sApprover AS sd
							ON sd.wADAccount = eams.wADAccount
							   AND @sFunction = eams.wFunction;
					END

					BEGIN -- Insert new record
						INSERT INTO Rollsmary.dbo.eAssistantMonitorSummary
						(
							wADAccount,
							wFunction,
							wCount
						)
						SELECT sd.wADAccount,
							   @sFunction,
							   sd.PendingCnt
						FROM #sApprover AS sd
						WHERE NOT EXISTS
						(
							SELECT 1
							FROM Rollsmary.dbo.eAssistantMonitorSummary AS eams
							WHERE eams.wADAccount = sd.wADAccount
								  AND eams.wFunction = @sFunction
						);
					END					
				END
				
				SELECT  @sPostData = CONCAT(
					'{', 
						'"token":"4f022cc8c8b0cb221f4082b7cb2d750a",',
						'"timestamp":"', FORMAT(DATEADD(HOUR, DATEDIFF(HOUR, GETDATE(), GETUTCDATE()), @pTimeStamp), 'yyyy-MM-dd HH:mm:ss.fffffff'), '",', -- utc --#39044  Sunepopele 角標推送的timestamp 統一改成UTC+0
						'"affectedUsers":', CONCAT('[', STUFF((SELECT CONCAT(',', '{', '"adAccount":"', wADAccount , '","function":"', 'EXAMINE', '","value":', CONVERT(VARCHAR, PendingCnt), '}') FROM #sApprover FOR XML PATH('')), 1, 1, N''), ']'), 
					'}'
				);
				
				EXEC RollsMary.spa.WriteApiLog @pCompNo = 95, @pApiName = 'CRM_Api_SunPeopleAssistantMonitorSummary', @pQueryStr = @sURL, @pPostData = @sPostData, @pTranType = 'O', @pSrc = 'MARY', @pResponse = N'', @pFailCnt = 0, @pReferRID = 0, @pStatus = 'O', @pActionDt = NULL, @pType = 'SYNC', @pRtnCode = @sAPILogRtnCode OUTPUT, @pErrMsg = @sAPILogErrMsg OUTPUT;
			END
         			
		END	



        IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            IF @sTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END;

    END TRY
    BEGIN CATCH
        DECLARE @sErrorNum INT,
                @sCatchErrorMessage NVARCHAR(4000),
                @xstate INT,
                @sProcedureName VARCHAR(100),
                @sRtnCodeLog INT,
                @sErrMessageLog NVARCHAR(4000),
                @sErrorMessage NVARCHAR(4000);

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

            -- Write Log
            EXEC spa.WriteErrorLog @pMainCompNo,
                                   @pMainCompNo,
                                   'DB',
                                   'ERROR',
                                   @sProcedureName,
                                   @sErrorMessage,
                                   @sRtnCodeLog OUTPUT,
                                   @sErrMessageLog OUTPUT;
        END;
        ELSE
            THROW;
    END CATCH;



END;





GO
