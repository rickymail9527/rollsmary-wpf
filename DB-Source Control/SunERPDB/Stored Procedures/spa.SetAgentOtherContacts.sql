SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetAgentOtherContacts]
	@pJson			NVARCHAR(MAX),
    @pMainCompNo	INT,
	@pUpdBy			BIGINT,
	@sTestMode		INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
	--DECLARE @sResult TABLE(
	--	AffectedRecordCount INT
	--)
	--SELECT * FROM @sResult; RETURN
	SET NOCOUNT ON;
	DECLARE @sBeginTranCount INT = 0,
			@sTotalPendingUpdatedRecords INT,
			@sLoopStart INT = 1,
			@sUpdDt DATETIME2(7) = dbo.fnUTC8Now(),
			@sRowID BIGINT,
			@sAgentCodeIn VARCHAR(14),
			@sFullName NVARCHAR(100),
			@sDialCode VARCHAR(5), 
			@sTel VARCHAR(20),
			@sCountryCode CHAR(3),
			@sRelation VARCHAR(30),
			@sRecordStatus CHAR(1)
	DECLARE @sDataSet_SetAgentOtherContacts TABLE(
			RowNum INT,
			RowID BIGINT,
			AgentCodeIn VARCHAR(14),
			FullName NVARCHAR(100),
			DialCode VARCHAR(5),
			Tel VARCHAR(20),
			CountryCode CHAR(3),
			Relation VARCHAR(30),
			RecordStatus CHAR(1) 
	)
	
	INSERT INTO @sDataSet_SetAgentOtherContacts(
		RowNum,
		RowID,
		AgentCodeIn,
		FullName,
		DialCode,
		Tel,
		CountryCode,
		Relation,
		RecordStatus
	)
	SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
            RowID,
			AgentCodeIn,
			FullName,
			DialCode,
			Tel,
			CountryCode,
			Relation,
			RecordStatus
    FROM OPENJSON(@pJson) WITH (
	RowID BIGINT '$.RowID', 
	AgentCodeIn VARCHAR(14) '$.AgentCodeIn',
	FullName NVARCHAR(100) '$.FullName',
	DialCode VARCHAR(5) '$.DialCode',
	Tel VARCHAR(20) '$.Tel',
	CountryCode CHAR(3) '$.CountryCode',
	Relation VARCHAR(30) '$.Relation',
	RecordStatus CHAR(1) '$.RecordStatus')

	SELECT @sTotalPendingUpdatedRecords = COUNT(1) FROM @sDataSet_SetAgentOtherContacts
	
    BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
			BEGIN TRAN
		END
		WHILE (@sLoopStart <= @sTotalPendingUpdatedRecords)
		BEGIN
			SELECT
				@sRowID = RowID,
				@sAgentCodeIn = AgentCodeIn,
				@sFullName = FullName,
				@sDialCode = DialCode, 
				@sTel = Tel,
				@sCountryCode = CountryCode,
				@sRelation = Relation,
				@sRecordStatus = RecordStatus
			FROM
				@sDataSet_SetAgentOtherContacts 
			WHERE 
				RowNum = @sLoopStart
			IF @sRecordStatus = 'I' BEGIN
				EXEC spa.GetRowID @pMainCompNo, 'AgentOtherContacts', @sRowID OUTPUT;
				INSERT INTO dbo.AgentOtherContacts
					(
						RowID,
						AgentCodeIn,
						FullName,
						DialCode,
						Tel,
						CountryCode,
						Relation,
						RecStatus,
						CrtTimestamp,
						CrtBy,
						UpdDt,
						UpdBy
					)
					SELECT
						@sRowID,
						@sAgentCodeIn,
						@sFullName,
						@sDialCode, 
						@sTel,
						@sCountryCode,
						@sRelation,
						'A',
						@sUpdDt,
						@pUpdBy,
						@sUpdDt,
						@pUpdBy
			END
			ELSE IF @sRecordStatus = 'U' BEGIN
											
				UPDATE 
					dbo.AgentOtherContacts
				SET
					AgentCodeIn = @sAgentCodeIn,
					FullName = @sFullName,
					DialCode = @sDialCode,
					Tel = @sTel,
					CountryCode = @sCountryCode,
					Relation = @sRelation,
					UpdBy = @pUpdBy,
					UpdDT = @sUpdDt
				WHERE 
					RowID = @sRowID
				AND
					RecStatus = 'A'
			END
			ELSE IF @sRecordStatus = 'D' BEGIN
											
				UPDATE 
					apr
				SET
					RecStatus = 'T'
				FROM 
					dbo.AgentOtherContacts apr
				WHERE 
					apr.RowID = @sRowID
			END
			Set @sLoopStart = @sLoopStart + 1
		END

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
			IF @sTestMode = 1
			BEGIN
				ROLLBACK;
			END
			ELSE
			BEGIN
				COMMIT;
			END
		END
		SELECT COUNT(1) AS AffectedRecordCount FROM @sDataSet_SetAgentOtherContacts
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
