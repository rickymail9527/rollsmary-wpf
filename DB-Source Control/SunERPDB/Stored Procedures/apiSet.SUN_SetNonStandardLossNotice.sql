SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiSet].[SUN_SetNonStandardLossNotice]
(   
	  @pJson			NVARCHAR(MAX),
	  @pMainCompNo		INT,
	  @pExecutedBy		BIGINT,
	  @pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	  --@pNonceToken VARCHAR(64) ,
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
SET NOCOUNT ON
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

        ----------result set-----------
		--DECLARE @sResultSet TABLE (
		--  RowID  BIGINT
		--)     
		--SELECT * FROM @sResultSet; RETURN
		---------end result set--------

		DECLARE @sUpdateAllowed BIT
		DECLARE @sUsrID VARCHAR(15)
		SELECT @sUsrID = wUsrId FROM RollsMary.dbo.mUsr WHERE RowID = @pExecutedBy
		IF ISNULL(@sUsrID, '') <> ''
		BEGIN
			DECLARE @sFunctionPermission TABLE
			(
				ParentCd VARCHAR(40),
				FunctionCd VARCHAR(40),
				FuncNamespace VARCHAR(100),
				ActionType VARCHAR(15),
				DllName VARCHAR(30),
				Sort INT,
				ChkStaffCard CHAR(1),
				ChkActionCode CHAR(1),
				ChkAuthStaffCard CHAR(1),
				ChkAuthActionCode CHAR(1),
				ChkIVR CHAR(1),
				IsKeepLog CHAR(1),
				RoleRid BIGINT,
				CompNo INT,
				CageCodeIn VARCHAR(14),
				RoleCd VARCHAR(15),
				RoleFuncStatus CHAR(1),
				CrtBy BIGINT,
				CrtDt DATETIME2,
				UpdBy BIGINT,
				UpdDt DATETIME2,
				ReqAgentLock CHAR(1)
			)

			INSERT INTO
				@sFunctionPermission
			EXEC spq.GetRoleFunctionList @sUsrID, ''

			IF EXISTS(SELECT 1 FROM @sFunctionPermission WHERE FunctionCd = 'NON_STANDARD_LOSS_NOTICE' AND ActionType = 'UPDATE')
			BEGIN
				SET @sUpdateAllowed = 1
			END
		END
		IF @sUpdateAllowed <> 1
		BEGIN
			SET @pErrCode = 201;
			SET @pErrMsg = 'The user does not has permikssion to create, update and delete records.';
			RETURN;
		END

		DECLARE  @sBeginTranCount	INT = 0

		
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';

		DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )

		--SELECT RowID from @sReturnRowID
		--RETURN
		
		--SELECT
		--	@sCARowID = RowID,
		--	@sCACreditTranID = CreditTranID,
		--	@sCARefNo = RefNo,
		--	@sCAAgentCodeIn = AgentCodeIn,
		--	@sCAType = Type,
		--	@sCAAppliedAmount = AppliedAmount,
		--	@sCACurrCode = CurrCode,
		--	@sCAAppliedReason = AppliedReason,
		--	@sCAPermanentArea = PermanentArea
		--FROM    
		--	OPENJSON(@pJson)		
		--WITH (
		--	RowID BIGINT,
		--	CreditTranID BIGINT,
		--	RefNo VARCHAR(30),
		--	AgentCodeIn VARCHAR(14),
		--	RecStatus CHAR(1),
		--	Type VARCHAR(10),
		--	AppliedAmount NUMERIC(18,4),
		--	CurrCode VARCHAR(3),
		--	AppliedReason NVARCHAR(MAX),
		--	PermanentArea VARCHAR(20))	

	DECLARE @sDataSet_SetNonStandardLossNotice TABLE(
			RowNum INT,
			RowID BIGINT,
			CompNo INT,
			AgentCodeIn VARCHAR(14), 
			Title NVARCHAR(200),
			Reason NVARCHAR(4000),
			RecType VARCHAR(50),
			RecDate DATE,
			RecordState CHAR(1),
			IsSubmitted BIT
	)
	INSERT INTO @sDataSet_SetNonStandardLossNotice(
		RowNum,
		RowID,
		CompNo,
		AgentCodeIn, 
		Title,
		Reason,
		RecType,
		RecDate,
		RecordState,
		IsSubmitted
	)
	SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY AgentCodeIn ),
			RowID,
            CompNo,
			ISNULL(AgentCodeIn, ''), 
			ISNULL(Title, ''),
			ISNULL(Reason, ''),
			ISNULL(RecType, ''),
			RecDate,
			RecordState,
			IsSubmitted
    FROM OPENJSON(@pJson) WITH (
		RowID BIGINT '$.rowID', 
		CompNo INT '$.compNo', 
		AgentCodeIn VARCHAR(14) '$.agentCodeIn', 
		Title NVARCHAR(200) '$.title', 
		Reason NVARCHAR(4000) '$.reason', 
		RecType VARCHAR(50) '$.recType', 
		RecDate DATE '$.recDate',
		RecordState CHAR(1) '$.recordState',
		IsSubmitted BIT '$.isSubmitted'
	)

	DECLARE @sNotAllowedToUpdatedOrDeletedRecords VARCHAR(MAX) = NULL

	SELECT 
		@sNotAllowedToUpdatedOrDeletedRecords = ISNULL(@sNotAllowedToUpdatedOrDeletedRecords, '') + '[' + CAST(req.RowID AS VARCHAR(15)) + ': ' + nsln.RefNo + '],' 
	FROM 
		@sDataSet_SetNonStandardLossNotice req 
	INNER JOIN 
		dbo.NonStandardLossNotice nsln 
	ON 
		req.RowID = nsln.RowID 
	AND 
		nsln.RecStatus = 'T' 
	AND 
		req.RecordState = 'U'
	IF @sNotAllowedToUpdatedOrDeletedRecords IS NOT NULL
	BEGIN
		SELECT @sNotAllowedToUpdatedOrDeletedRecords = SUBSTRING(@sNotAllowedToUpdatedOrDeletedRecords, 0, len(@sNotAllowedToUpdatedOrDeletedRecords))
	    SET @pErrCode = 202;
        SET @pErrMsg = @sNotAllowedToUpdatedOrDeletedRecords + ' already is/are deleted so it/they cannot be updated.';
		RETURN;
	END

	SELECT 
		@sNotAllowedToUpdatedOrDeletedRecords = ISNULL(@sNotAllowedToUpdatedOrDeletedRecords, '') + '[' + CAST(req.RowID AS VARCHAR(15)) + ': ' + nsln.RefNo + '],' 
	FROM 
		@sDataSet_SetNonStandardLossNotice req 
	INNER JOIN 
		dbo.NonStandardLossNotice nsln 
	ON 
		req.RowID = nsln.RowID 
	AND 
		nsln.RecStatus <> 'P' 
	AND 
		req.RecordState = 'D'
	IF @sNotAllowedToUpdatedOrDeletedRecords IS NOT NULL
	BEGIN
		SELECT @sNotAllowedToUpdatedOrDeletedRecords = SUBSTRING(@sNotAllowedToUpdatedOrDeletedRecords, 0, len(@sNotAllowedToUpdatedOrDeletedRecords))
	    SET @pErrCode = 203;
        SET @pErrMsg = @sNotAllowedToUpdatedOrDeletedRecords + ' already is/are not pending so it/they cannot be deleted.';
		RETURN;
	END

	DECLARE  @sThisTableName	VARCHAR(50) = 'NonStandardLossNotice', -- For RowID
		@sTotalPendingUpdatedRecords INT,
		@sLoopStart INT = 1,
		@sNow				DATETIME2 = dbo.fnUTC8Now(),
		@sXML_SMSQue             XML = NULL,
		@sJsonSMSQueRequest      NVARCHAR(4000);

	SELECT @sTotalPendingUpdatedRecords = COUNT(1) FROM @sDataSet_SetNonStandardLossNotice

	DECLARE @sRowID BIGINT,
			@sRefNo VARCHAR(30),
			@sCompNo INT,
			@sAgentCodeIn VARCHAR(14), 
			@sTitle NVARCHAR(200),
			@sReason NVARCHAR(4000),
			@sRecType VARCHAR(50),
			@sRecDate DATE,
			@sRecordState CHAR(1),
			@sIsSubmitted BIT,
			@sOriginalRecStatus CHAR(1)

    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;
		WHILE (@sLoopStart <= @sTotalPendingUpdatedRecords)
		BEGIN
			SELECT
					@sRowID = RowID,
					@sCompNo = CompNo, 
					@sAgentCodeIn = AgentCodeIn,
					@sTitle = Title,
					@sReason = Reason,
					@sRecType = RecType,
					@sRecDate = RecDate,
					@sRecordState = RecordState,
					@sIsSubmitted = IsSubmitted
				FROM
					@sDataSet_SetNonStandardLossNotice 
				WHERE 
					RowNum = @sLoopStart

			IF @sRecordState = 'I' BEGIN
				EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
				EXEC SUNERP.spa.GetAutoGenRefNo @pCompNo = @pMainCompNo,
												@pCageCodeIn = '',
													  @pLocationGrp = '',
													  @pType = 'NSLN',
													  @rtn = @sRefNo OUTPUT;
													  
				INSERT INTO dbo.NonStandardLossNotice
					(
						RowID,
						CompNo,
						AgentCodeIn, 
						RefNo,
						Title,
						Reason,
						RecType,
						RecDate,
						RecStatus,
						CrtTimestamp,
						CrtBy,
						UpdDT,
						UpdBy,
						SubmittedDT
					)
					VALUES
					(
						@sRowID,
						@sCompNo,
						@sAgentCodeIn, 
						@sRefNo,
						@sTitle,
						@sReason,
						@sRecType,
						@sRecDate,
						CASE @sIsSubmitted WHEN 1 THEN 'A' ELSE 'P' END,
						@sNow,
						@pExecutedBy,
						@sNow,
						@pExecutedBy,
						CASE @sIsSubmitted WHEN 1 THEN @sNow ELSE NULL END
					)
			END
			ELSE IF @sRecordState = 'U' BEGIN
				SELECT 
					@sOriginalRecStatus = RecStatus 
				FROM 
					dbo.NonStandardLossNotice nsln WITH (HOLDLOCK)
				WHERE 
					nsln.RowID = @sRowID
				AND 
					nsln.RecStatus <> 'T'

				IF @sOriginalRecStatus = 'P'
				BEGIN
					UPDATE 
						nsln
					SET
						CompNo = @sCompNo,
						AgentCodeIn = @sAgentCodeIn,
						Title = @sTitle,
						Reason = @sReason,
						RecType = @sRecType,
						RecDate = @sRecDate,
						RecStatus = CASE @sIsSubmitted WHEN 1 THEN 'A' ELSE RecStatus END,
						UpdBy = @pExecutedBy,
						UpdDT = @sNow,
						SubmittedDT = CASE @sIsSubmitted WHEN 1 THEN @sNow ELSE SubmittedDT END
					FROM 
						dbo.NonStandardLossNotice nsln
					WHERE 
						nsln.RowID = @sRowID
					AND 
						nsln.RecStatus <> 'T'
				END
				ELSE IF @sOriginalRecStatus = 'A'
				BEGIN
					UPDATE 
						nsln
					SET
						Reason = @sReason,
						UpdBy = @pExecutedBy,
						UpdDT = @sNow,
						SubmittedDT = CASE @sIsSubmitted WHEN 1 THEN @sNow ELSE SubmittedDT END
					FROM 
						dbo.NonStandardLossNotice nsln
					WHERE 
						nsln.RowID = @sRowID
				END

			END
			ELSE IF @sRecordState = 'D' BEGIN
				UPDATE 
						nsln
					SET
						RecStatus = 'T',
						UpdBy = @pExecutedBy,
						UpdDT = @sNow,
						SubmittedDT = CASE @sIsSubmitted WHEN 1 THEN @sNow ELSE SubmittedDT END
					FROM 
						dbo.NonStandardLossNotice nsln
					WHERE 
						nsln.RowID = @sRowID
					AND 
						nsln.RecStatus = 'P'
			END
			INSERT INTO 
				@sReturnRowID
			VALUES
				(@sRowID)
			IF @sIsSubmitted = 1
			BEGIN
				SET @sJsonSMSQueRequest =
				(
					SELECT 'NSLN_SUBMISSION'                                      AS pSMSType,
						   nsln.AgentCodeIn                                            AS pAgentCodeIn,
						   nsln.RowID                                                  AS pRowID,
						   NULL                                                    AS pUUID,
						   NULL                                                      AS pRefNoBPlay,
						   NULL                                                      AS pCageCName,
						   NULL                                                      AS pCageEName,
						   @pMainCompNo                                              AS pCompNo,
						   ''                                                        AS pCageCodeIn,
						   nsln.UpdBy                                                  AS pUpdBy,
						   IIF(@sOriginalRecStatus = 'A', 1, 0) AS pIsResubmitted
					FROM dbo.NonStandardLossNotice AS nsln
					WHERE nsln.RowID = @sRowID
					FOR JSON AUTO, WITHOUT_ARRAY_WRAPPER, INCLUDE_NULL_VALUES
				);

				SET @sXML_SMSQue =
				(
					SELECT --TOP 1
						0                    AS RowID,
						@pMainCompNo         AS CompNo,
						'NSLN_SUBMISSION' AS SMSType,
						@sRowID              AS ReferRID,
						''               AS UUID,
						@sJsonSMSQueRequest  AS JsonRequest,
						''                   AS JsonContent,
						'O'                  AS RecStatus,
						@sNow            AS CrtDT,
						@pExecutedBy       AS CrtBy,
						@sNow            AS UpdDT,
						@pExecutedBy       AS UpdBy,
						''                   AS Response,
						5                    AS Priority,
						@sNow            AS ActionDT
					FOR XML RAW('Record'), ROOT('DataSet')
				);

				EXEC spa.SetSMSQueProcs @pXML = @sXML_SMSQue,
										@pActionType = 'I',
										@pMainCompNo = @pMainCompNo,
										@pTestMode = 0,
										@pIsReturnRID = 'N',
										@pNonceToken = '',
										@pErrCode = @pErrCode OUTPUT,
										@pErrMsg = @pErrMsg OUTPUT;
			END
			Set @sLoopStart = @sLoopStart + 1
		END
		--EXEC [spa].[SetNonStandardLossNoticeChange]
		--	@pMainCompNo	= @pMainCompNo,
		--	@pRowID  = @sRowID,
		--	@pIsStateUpdate = @sIsStateUpdate,
		--	@pUUID = @sUUID,
		--	@pErrCode = @pErrCode OUTPUT,
		--	@pErrMsg = @pErrMsg OUTPUT
		IF @pErrCode > 0
		BEGIN
			RAISERROR(@pErrMsg, 16, 1);
		END;
		--IF (@sIsStateUpdate = 1)
		--BEGIN
		--	IF @vUserXML IS NOT NULL AND @vFigureXML IS NOT NULL
		--	BEGIN
		--		EXEC RollsMary.spa.SUNMD_SetAssistantMonitorSummary @pUserXML   = @vUserXML,
		--															@pFigureXML = @vFigureXML,
		--															@pTimeStamp = @sNow;
		--	END


		--	IF @pErrCode > 0
		--	BEGIN
		--		RAISERROR(@pErrMsg, 16, 1);
		--	END;
		--END;
        IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
			BEGIN
                COMMIT;
			END
        END;
		SELECT * FROM @sReturnRowID
    END TRY
    BEGIN CATCH
        DECLARE @sErrorNum INT,
                @sCatchErrorMessage NVARCHAR(4000),
				@sProcedureName VARCHAR(100),
                @sRtnCodeLog INT,
				@sErrMessageLog NVARCHAR(4000),
                @xstate INT;
                
		SET @sProcedureName = OBJECT_NAME(@@PROCID);
        SET @sErrorNum = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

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
                                   @pErrMsg,
                                   @sRtnCodeLog OUTPUT,
                                   @sErrMessageLog OUTPUT;
        END;
        ELSE
            THROW;
    END CATCH;
END

GO
