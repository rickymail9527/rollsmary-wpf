SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetChipTranDtlTelebet] (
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

	DECLARE @sThisTableName			VARCHAR(50) = 'eChipTranDtlTelebet', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT,
			@sLoopStart				INT = 1,
			@sUpdDt					DATETIME2 = dbo.fnUTC8Now()

	DECLARE @sReturnRowID TABLE ( RowID BIGINT );
	--select * from @sReturnRowID RETURN;

	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	
	EXEC sys.sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

	SELECT wRowNum = ROW_NUMBER() OVER (
			ORDER BY RowID
			),
		*
	INTO #sDataSet
	FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			RowID BIGINT,
			wChipTranRid BIGINT,
			wTelebetTranRid BIGINT,
			wTelebetSessionID BIGINT
			);

	BEGIN TRY
	
	    IF @sBeginTranCount = 0 BEGIN
	    	BEGIN TRAN
	    END
		SET @sLoopStart = 1
		WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet))
		BEGIN
			EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
			
			INSERT INTO [dbo].[eChipTranDtlTelebet] (
				RowID,
				wChipTranRid,
				wTelebetTranRid,
				wTelebetSessionID
				)
			SELECT @sRowID,
				wChipTranRid,
				wTelebetTranRid,
				wTelebetSessionID
			FROM #sDataSet
			WHERE wRowNum = @sLoopStart
			Set @sLoopStart = @sLoopStart + 1
		END

		-- Return RowID affected
		SELECT
	    	RowID = RowID
	    FROM
	    	#sDataSet
	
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

GO
