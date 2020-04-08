SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetApprover]

	/*DECLARE @pErrCode INT,
        @pErrMsg NVARCHAR(200);
	EXEC spa.SetApprover @pJson = N'[{"AgentCodeIn":"10000048718", 
		"RecStatus":"A",
		"CrtBy":10000010124,
		"UpdBy":10000010124,
		"RecordState":"U"},
		{"AgentCodeIn":"10000040000", 
		"RecStatus":"A",
		"CrtBy":10000010444,
		"Remark":"",
		"UpdBy":10000010444,
		"UpdDT":"2019-10-03 15:12:39.1609705",
		"RecordState":"U"}]',      
                           @pBaseJson = N'{"TestMode":0,"NonceToken":"ABCD"}',                 -- nvarchar(max)
                           @pMainCompNo = 80,             -- int
						   @pIsReturnRID = 'Y',
                           @pErrCode = @pErrCode OUTPUT, -- int
                           @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)*/
	@pJson			NVARCHAR(MAX),
    @pMainCompNo	INT,
	@pUpdBy			BIGINT,
	@sTestMode		INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
	
	SET NOCOUNT ON;
	DECLARE @sBeginTranCount INT = 0,
			@sTotalPendingUpdatedRecords INT,
			@sLoopStart INT = 1,
			@sUpdDt DATETIME2(7) = dbo.fnUTC8Now(),
			@sRowID BIGINT,
			@sGroupType VARCHAR(20), 
			@sUserID BIGINT,
			@sRecStatus CHAR(1),
			@sApproverType VARCHAR(20),
			@sRecordState CHAR(1),
			@sAffectedRecordCount INT = 0
	DECLARE @sDataSet_SetApprover TABLE(
			RowNum INT,
			RowID BIGINT,
			GroupType VARCHAR(20), 
			UserID BIGINT,
			RecStatus CHAR(1),
			ApproverType VARCHAR(20),
			RecordState CHAR(1) 
	)
	
	INSERT INTO @sDataSet_SetApprover(
		RowNum,
		RowID,
		GroupType, 
		UserID,
		RecStatus,
		ApproverType,
		RecordState
	)
	SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
            RowID,
			GroupType, 
			UserID,
			RecStatus,
			ApproverType,
			RecordState
    FROM OPENJSON(@pJson) WITH (
	RowID BIGINT '$.RowID', 
	GroupType VARCHAR(20) '$.GroupType',
	UserID BIGINT '$.UserID',
	RecStatus CHAR '$.RecStatus',
	ApproverType VARCHAR(20) '$.ApproverType',
	RecordState CHAR(1) '$.RecordState')
	
	DECLARE @sDuplicatedUserIDs VARCHAR(MAX) = NULL

	SELECT 
		@sDuplicatedUserIDs = ISNULL(@sDuplicatedUserIDs, '') + '[' + CAST(tmp.UserID AS VARCHAR(15)) + ': ' + tmp.GroupType + '],' 	
	FROM 
		@sDataSet_SetApprover tmp
	INNER JOIN
		dbo.Approver apr
	ON
		tmp.UserID = apr.UserID
	AND
		tmp.GroupType = apr.GroupType
	WHERE 
		tmp.RowID <> apr.RowID
	AND
		tmp.RecStatus = 'A'
	AND
		apr.RecStatus = 'A'

	IF @sDuplicatedUserIDs IS NOT NULL
	BEGIN
		SELECT @sDuplicatedUserIDs = SUBSTRING(@sDuplicatedUserIDs, 0, len(@sDuplicatedUserIDs))
	    SET @pErrCode = 201;
        SET @pErrMsg = @sDuplicatedUserIDs + ' already exist(s).';
		RETURN;
	END

	SELECT @sTotalPendingUpdatedRecords = COUNT(1) FROM @sDataSet_SetApprover
	
    BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
			BEGIN TRAN
		END
		WHILE (@sLoopStart <= @sTotalPendingUpdatedRecords)
		BEGIN
			SELECT
				@sRowID = RowID,
				@sGroupType = GroupType, 
				@sUserID = UserID,
				@sRecStatus = RecStatus,
				@sApproverType = ApproverType,
				@sRecordState = RecordState
			FROM
				@sDataSet_SetApprover 
			WHERE 
				RowNum = @sLoopStart
			IF @sRecordState = 'I' BEGIN
				INSERT INTO dbo.Approver
					(
						GroupType, 
						UserID,
						RecStatus,
						UpdDt,
						UpdBy,
						ApproverType
					)
					SELECT
						@sGroupType, 
						@sUserID,
						@sRecStatus,
						@sUpdDt,
						@pUpdBy,
						@sApproverType
					WHERE
						NOT EXISTS (SELECT 1 FROM dbo.Approver apr WITH (HOLDLOCK) WHERE apr.GroupType = @sGroupType)
					
				IF NOT EXISTS(SELECT 1 FROM dbo.Approver WHERE GroupType = @sGroupType AND UserID = @sUserID)
				BEGIN
					INSERT INTO dbo.Approver
					(
						GroupType, 
						UserID,
						RecStatus,
						UpdDt,
						UpdBy,
						ApproverType
					)
					SELECT
						@sGroupType, 
						@sUserID,
						@sRecStatus,
						@sUpdDt,
						@pUpdBy,
						@sApproverType
				END

			END
			ELSE IF @sRecordState = 'U' BEGIN
											
				UPDATE 
					apr
				SET
					RecStatus = @sRecStatus,
					UpdBy = @pUpdBy,
					UpdDT = @sUpdDt,
					ApproverType = @sApproverType
				FROM 
					dbo.Approver apr
				WHERE 
					apr.RowID = @sRowID

			END

			IF @sRecordState IN ('I', 'U')
			BEGIN
				INSERT INTO dbo.ApproverActionLog
				(
				    ApproverRID,
				    GroupType,
				    UserID,
				    RecStatus,
				    UpdDt,
				    UpdBy,
				    ApproverType
				)
				SELECT
					RowID,
					GroupType,
					UserID,
					RecStatus,
					UpdDt,
					UpdBy,
					ApproverType
				FROM
					dbo.Approver
				WHERE
					GroupType = @sGroupType AND UserID = @sUserID
			END
			Set @sLoopStart = @sLoopStart + 1
		END

		IF EXISTS(SELECT 1 FROM @sDataSet_SetApprover WHERE GroupType = 'CREDITAPPLICATION')
		BEGIN
			DECLARE @vTeamMembers TABLE(wADAccount VARCHAR(40) PRIMARY KEY);
			DECLARE @vFigureXML     XML,
					@vUserXML       XML

			INSERT INTO @vTeamMembers( wADAccount )
			SELECT mu.wADAccount
			FROM RollsMary.dbo.mUsr mu WITH(NOLOCK)
			INNER JOIN @sDataSet_SetApprover dsa
			ON mu.RowID = dsa.UserID AND GroupType = 'CREDITAPPLICATION'
			WHERE mu.wStatus <> 'DELETED'
			AND NULLIF(mu.wADAccount, '') IS NOT NULL;
			IF EXISTS (SELECT 1 FROM @vTeamMembers)
			BEGIN
				SET @vUserXML = (SELECT wADAccount FROM @vTeamMembers FOR XML RAW('Record'), ROOT('DataSet'));
				SET @vFigureXML = (SELECT wFunction = 'APPROVAL' FOR XML RAW('Record'), ROOT('DataSet'));
				IF @vUserXML IS NOT NULL AND @vFigureXML IS NOT NULL
				BEGIN
					EXEC RollsMary.spa.SUNMD_SetAssistantMonitorSummary @pUserXML   = @vUserXML,
																		@pFigureXML = @vFigureXML,
																		@pTimeStamp = @sUpdDt;
				END
			END
		END
		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
			IF @sTestMode = 1
			BEGIN
				ROLLBACK;
				SET @sAffectedRecordCount = 0
			END
			ELSE
			BEGIN
				COMMIT;
			END
		END
		SELECT COUNT(1) AS AffectedRecordCount FROM @sDataSet_SetApprover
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
       SET @sErrorMessage = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
            IF (@pErrMsg = '')
			SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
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
END
GO
