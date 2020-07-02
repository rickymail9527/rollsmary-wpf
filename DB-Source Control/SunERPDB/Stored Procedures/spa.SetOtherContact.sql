SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetOtherContact]
	-- Add the parameters for the stored procedure here
	/*
		DECLARE @pErrCode INT, @pErrMsg NVARCHAR(200);
		EXEC spa.SetOtherDeptContact

		@pBaseJson = N'{"TestMode":0,"NonceToken":"ABCD"}',
		@pJson = N'[{
			"RowID": 0,
			"AgentCodeIn":"1000010180", 
			"CompNo": "10",
			"Location": "",
			"Remark":"Test Again",
			"RecDate":"2019-11-20 11:01:12.3110974",
			"ContactBy": "1000000124",
			"UpdBy": "1000000124",
			"RecStatus":"A",
			"RecordState":"I"			
			}]',
		@pMainCompNo = 10,
        @pErrCode = @pErrCode OUTPUT, -- int
        @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		*/

	@pBaseJson NVARCHAR(MAX),
	@pJson NVARCHAR(MAX),
	@pMainCompNo INT,
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	IF @pjson IS NULL
		BEGIN
			RETURN;
		END

	DECLARE @sBeginTranCount INT = 0,
			@sLoopStart INT = 1,
			@sTestMode INT = 0,
			@sThisTableName VARCHAR(50) = 'OtherContact',
			@sUpdDt DATETIME2 = dbo.fnUTC8Now(),
			@sNonceToken VARCHAR(64),
			@sRowID BIGINT = 0,
			@sMainCompNo INT = 0,
			@sCompNo INT = 0

	IF @pMainCompNo = 0 BEGIN
		SET @sMainCompNo = 99
	END ELSE BEGIN
		SET @sMainCompNo = @pMainCompNo
	END

	CREATE TABLE #baseInputDatatable (			
			TestMode INT,
			NonceToken NVARCHAR(200)
	)

	INSERT INTO #baseInputDatatable
	(
	    TestMode,
	    NonceToken
	)
	SELECT * FROM OPENJSON(@pBaseJson) WITH (			 	  
			TestMode INT '$.TestMode', 
			NonceToken VARCHAR(64) '$.NonceToken'			
		);

	CREATE TABLE #sDataSet_SetOtherDeptContact (
			RowNum INT,
			RowID BIGINT,
			AgentCodeIn VARCHAR(14),
			CompNo INT,
			Location NVARCHAR(200),
			Remark NVARCHAR(4000),
			RecDate DATETIME2(7),
			ContactBy BIGINT,
			UpdBy BIGINT,
			RecordState CHAR(1),
			RecStatus CHAR(1)
	)

	IF EXISTS(SELECT 1 FROM #baseInputDatatable b)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(b.TestMode, 0),
				@sNonceToken = ISNULL(b.NonceToken, '')
			FROM #baseInputDatatable b
		END
		INSERT INTO #sDataSet_SetOtherDeptContact
		(
			RowNum,
			RowID,
			AgentCodeIn,
			CompNo,
			Location,
			Remark,
			RecDate,
			ContactBy,
			UpdBy,
			RecordState,
			RecStatus
		)
		SELECT RowNum = ROW_NUMBER() OVER ( ORDER BY AgentCodeIn ),
			*
		FROM OPENJSON(@pJson) WITH (
			RowID			BIGINT			'$.RowID',
			AgentCodeIn		VARCHAR(14)		'$.AgentCodeIn',
			CompNo			INT				'$.CompNo',
			Location		NVARCHAR(200)	'$.Location',
			Remark			NVARCHAR(4000)	'$.Remark',
			RecDate			DATETIME2(7)	'$.RecDate',
			ContactBy		BIGINT			'$.ContactBy',
			UpdBy			BIGINT			'$.UpdBy',
			RecordState		CHAR			'$.RecordState',
			RecStatus		CHAR			'$.RecStatus'
		)

	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
				BEGIN TRAN
				END
		
	----------------------------------- Checking -------------------------------------
	IF EXISTS (SELECT 1 FROM #sDataSet_SetOtherDeptContact)
	BEGIN
		
		IF NOT EXISTS (SELECT 1 FROM #sDataSet_SetOtherDeptContact sdss
					INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = sdss.AgentCodeIn
					WHERE ma.wAgentCodeIn = sdss.AgentCodeIn)
		BEGIN
			SET @pErrCode=201;
		    SET @pErrMsg=N'AgentCodeIn is not valid';
		    RETURN;
		    END
		
		--SELECT @sCompNo = CompNo FROM #sDataSet_SetOtherDeptContact
		--IF NOT EXISTS (SELECT 1 FROM #sDataSet_SetOtherDeptContact sdss
		--			INNER JOIN RollsMary.dbo.mCage mc ON mc.wCompNo = sdss.CompNo
		--			WHERE sdss.CompNo <> 0 AND mc.wCompNo = sdss.CompNo)
		--BEGIN
		--	SET @pErrCode=202;
		--    SET @pErrMsg=N'CompNo is not valid';
		--    RETURN;
		--    END
	END

	----------------------------------------------------------------------------------

		SET @sLoopStart = 1

		WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetOtherDeptContact sdssodc)) BEGIN
			IF (SELECT RecordState FROM #sDataSet_SetOtherDeptContact sdssodc WHERE sdssodc.RowNum = @sLoopStart) = 'I' BEGIN
				EXEC spa.GetRowId @sMainCompNo, @sThisTableName, @sRowID OUTPUT				
				INSERT INTO dbo.OtherContact
				(
				    RowID,
				    AgentCodeIn,
				    CompNo,
				    Location,
				    Remark,
				    RecDate,
				    ContactBy,
				    RecStatus,
				    CrtTimestamp,
				    CrtBy,
				    UpdDT,
				    UpdBy
				)
				SELECT
					@sRowID,
					AgentCodeIn,
					CompNo,
					Location,
					Remark,
					RecDate,
					ContactBy,
					RecStatus,
					@sUpdDt AS CrtTimestamp,
					UpdBy AS CrtBy,
					@sUpdDt AS UpdDT,
					UpdBy
				FROM #sDataSet_SetOtherDeptContact sdssodc
				WHERE sdssodc.RowNum = @sLoopStart

				UPDATE #sDataSet_SetOtherDeptContact SET RowID = @sRowID WHERE RowNum = @sLoopStart

			END
			ELSE IF (SELECT RecordState FROM #sDataSet_SetOtherDeptContact sdssodc WHERE sdssodc.RowNum = @sLoopStart) = 'U' BEGIN
				UPDATE
					oc
				SET
					oc.AgentCodeIn = sdssodc.AgentCodeIn,
					oc.CompNo = sdssodc.CompNo,
					oc.Location = sdssodc.Location,
					oc.Remark = sdssodc.Remark,
					oc.RecDate = sdssodc.RecDate,
					oc.ContactBy = sdssodc.ContactBy,
					oc.RecStatus = sdssodc.RecStatus,
					oc.UpdBy = sdssodc.UpdBy,
					oc.UpdDT = @sUpdDt
				FROM dbo.OtherContact oc
				INNER JOIN #sDataSet_SetOtherDeptContact sdssodc
					ON oc.RowID = sdssodc.RowID
				WHERE oc.RowID = sdssodc.RowID
			END
			ELSE IF (SELECT RecordState FROM #sDataSet_SetOtherDeptContact sdssodc WHERE sdssodc.RowNum = @sLoopStart) = 'D' BEGIN
				UPDATE 
					oc2
				SET 
					oc2.RecStatus = 'T',
					oc2.UpdBy = sdssodc.UpdBy,
					oc2.UpdDT = @sUpdDT
				FROM dbo.OtherContact oc2
				INNER JOIN #sDataSet_SetOtherDeptContact sdssodc
					ON sdssodc.RowID = oc2.RowID
				WHERE oc2.RowID = sdssodc.RowID
			END
			Set @sLoopStart = @sLoopStart + 1
		END

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
			IF @sTestMode = 1
				ROLLBACK;
			ELSE
				COMMIT;
		END

		-- Return RowID affected
		IF (SELECT COUNT(1) FROM #sDataSet_SetOtherDeptContact sdssodc WHERE sdssodc.RecordState = 'I') > 0 BEGIN
				SELECT RowID FROM #sDataSet_SetOtherDeptContact sdssodc
				WHERE sdssodc.RecordState = 'I'
			END
			ELSE BEGIN
				SELECT RowID FROM #sDataSet_SetOtherDeptContact sdssodc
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

	IF OBJECT_ID('tempdb..#baseInputDatatable') IS NOT NULL
        DROP TABLE #baseInputDatatable

	IF OBJECT_ID('tempdb..#sDataSet_SetOtherDeptContact') IS NOT NULL
        DROP TABLE #sDataSet_SetOtherDeptContact

END
GO
