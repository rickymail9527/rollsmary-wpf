
CREATE PROCEDURE [spa].[SetTeamTargetSet] (
	@pXML XML,
	@pMainCompNo INT,
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) = '' OUTPUT
	)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	SET FMTONLY OFF;

	DECLARE @sThisTableName			VARCHAR(50) = 'eTeamTarget', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT,
			@sLoopStart				INT = 1,
			@sUpdDt					DATETIME2 = dbo.fnUTC8Now()

	DECLARE @sReturnRowID TABLE ( RowID BIGINT );

	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	
	EXEC sys.sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

	SELECT wRowNum = ROW_NUMBER() OVER (
			ORDER BY RowID
			),
		*
	INTO #sDataSet_SetTeamTargetSet
	FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			RowID BIGINT,
			wDeptRid BIGINT,
			wTeamRid BIGINT,
			wYearMth VARCHAR(6),
			wType VARCHAR(30),
			wTarget DECIMAL(18, 4),
			wStatus	CHAR(1),
			wUpdBy BIGINT,
			RecordState VARCHAR(1)
			);

	BEGIN TRY
	
	    IF @sBeginTranCount = 0 BEGIN
	    	BEGIN TRAN
	    END
		SET @sLoopStart = 1
		WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetTeamTargetSet))
		BEGIN
			IF ( SELECT RecordState FROM #sDataSet_SetTeamTargetSet WHERE wRowNum = @sLoopStart ) = 'I'
			BEGIN

				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

				--EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT					
				INSERT INTO [dbo].[eTeamTarget] (
					RowID,
					wCurDateTime,
					wDeptRid,
					wTeamRid,
					wYearMth,
					wType,
					wTarget,
					wStatus,
					wUpdBy,
					wUpdDt
					)
				SELECT @sRowID,
					dbo.fnUTC8Now(),
					wDeptRid,
					wTeamRid,
					wYearMth,
					wType,
					wTarget,
					wStatus,
					wUpdBy,
					@sUpdDt
				FROM #sDataSet_SetTeamTargetSet
				WHERE wRowNum = @sLoopStart
			END
			ELSE IF ( SELECT RecordState FROM #sDataSet_SetTeamTargetSet WHERE wRowNum = @sLoopStart ) = 'U'
			BEGIN
				UPDATE ct
				SET ct.wType = tmp.wType,
					ct.wTarget = tmp.wTarget,
					ct.wUpdBy = tmp.wUpdBy,
					ct.wUpdDt = dbo.fnUTC8Now()
				FROM [dbo].[eTeamTarget] ct
				INNER JOIN #sDataSet_SetTeamTargetSet tmp
					ON tmp.wRowNum = @sLoopStart
						AND ct.RowID = tmp.RowID

			END
			ELSE IF ( SELECT RecordState FROM #sDataSet_SetTeamTargetSet WHERE wRowNum = @sLoopStart ) = 'D'
			BEGIN
				-- DELETE = Set wStatus to 'T'

				UPDATE ct
				SET ct.wStatus = 'T',
					ct.wUpdBy = tmp.wUpdBy,
					ct.wUpdDt = dbo.fnUTC8Now()
				FROM [dbo].[eTeamTarget] ct
				INNER JOIN #sDataSet_SetTeamTargetSet tmp
					ON tmp.wRowNum = @sLoopStart
						AND ct.RowID = tmp.RowID

			END

			Set @sLoopStart = @sLoopStart + 1
		END

		-- Return RowID affected
		SELECT
	    	RowID = RowID
	    FROM
	    	#sDataSet_SetTeamTargetSet
	
	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	    	COMMIT
	    END
		
	END TRY
	BEGIN CATCH
		DECLARE 
			@sErrorNum INT, 
		    @sCatchErrorMessage NVARCHAR(4000), 
		    @xstate INT,
		    @sProcedureName VARCHAR(100),
		    @sRtnCodeLog INT,
		    @sErrMessageLog NVARCHAR(4000)
		
		SELECT 
			@sErrorNum = ERROR_NUMBER(), 
		    @sCatchErrorMessage = ERROR_MESSAGE(), 
		    @xstate = XACT_STATE(), 
		    @sProcedureName = OBJECT_NAME(@@PROCID)
		
		IF ISNULL(@pErrCode, 0) = 0 BEGIN
			SET @pErrCode = 999;
		END
		SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
		IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
		    ROLLBACK;
		END
		
		-- Write Log
		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
	
	EXEC sys.sp_xml_removedocument @sDocHandle;
END;