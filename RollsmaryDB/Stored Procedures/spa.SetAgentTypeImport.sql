SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetAgentTypeImport] (
    @pXML		  XML,
    @pMainCompNo INT,
    @pErrCode	  INT		 = 0 OUTPUT,
    @pErrMsg	  NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
	   @sThisTableName	VARCHAR(50) = 'eAgentTypeImport', -- For RowID
	   @sBeginTranCount INT		  = 0,
	   @sRecCount		INT		  = 0,
	   @sRuningIndex	INT		  = 1,
	   @sRowID		BIGINT	  = 0,
	   @sRecordRowID		BIGINT	  = 0,
	   @sDocHandle		INT,
	   @sLoopStart		INT		  = 1,
	   @sUpdDt		DATETIME2	  = dbo.fnUTC8Now(),
	   @pUpdBy		BIGINT;

    DECLARE @sReturnRowID TABLE (RowID BIGINT);

    SET @sBeginTranCount = @@trancount;

    SELECT @pErrCode = 0, @pErrMsg = '';

    EXEC sys.sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

    --  eAgentTypeImport
    SELECT
	   wRowNum = ROW_NUMBER() OVER (ORDER BY wAgentCodeIn),
	   *
    INTO #sATIDataSet
    FROM
	   OPENXML(@sDocHandle, 'DataSet/Record', 1)
	   WITH (	  wAgentCodeIn VARCHAR(14),
			  wAgentCode_Old NVARCHAR(20),
			  wCName NVARCHAR(30),
			  wAgentType_Org VARCHAR(15),
			  wAgentType_New VARCHAR(15),
			  wUpdDt DATETIME2,
			  wUpdBy BIGINT,
			  wBatchNo VARCHAR(30),
			  RecordState VARCHAR(1)
		   );

    -- Get param from select dbo.fnGetAllFieldNameInTable('eAgentTypeImport','','Y','N','N','')
    -- better don't put everything within try, for example
    -- getting mSysTable value
    BEGIN TRY
	   -- Try to make the transaction scope as small as possible to reduce locking
	   IF @sBeginTranCount = 0
	   BEGIN
		  BEGIN TRAN;
	   END;

	   SET @sLoopStart = 1;

	   WHILE (@sLoopStart <= (SELECT COUNT(*)FROM #sATIDataSet))
	   BEGIN
		  IF (SELECT RecordState FROM #sATIDataSet WHERE wRowNum = @sLoopStart) = 'I'
		  BEGIN
			 --EXEC spa.GetRowId @pMainCompNo,
			 --	@sThisTableName,
			 --	@sRowID OUTPUT

			 INSERT INTO dbo.eAgentTypeImport (   wAgentCodeIn,
										   wAgentCode_Old,
										   wCName,
										   wAgentType_Org,
										   wAgentType_New,
										   wUpdDt,
										   wUpdBy,
										   wBatchNo)
			 SELECT
				wAgentCodeIn,
				wAgentCode_Old,
				wCName,
				wAgentType_Org,
				wAgentType_New,
				@sUpdDt AS wUpdDt,
				wUpdBy,
				wBatchNo
			 FROM #sATIDataSet
			 WHERE wRowNum = @sLoopStart;

			 SET @sRecordRowID = SCOPE_IDENTITY();
			 SET @pUpdBy = (SELECT TOP 1 wUpdBy FROM #sATIDataSet WHERE wRowNum = @sLoopStart);

		  END;
		  ELSE IF (SELECT RecordState FROM #sATIDataSet WHERE wRowNum = @sLoopStart) = 'U'
		  BEGIN
			 -- Comment field(s) not allow to update
			 -- For exmaple Here, wCashChip & wNNChip is not allowed to update
			 UPDATE cwl
			 SET -- Can use select dbo.fnGetAllFieldNameInTable('eAgentTypeImport','','N','N','Y','tmp') to get below string
				cwl.wAgentCodeIn = tmp.wAgentCodeIn,
				cwl.wAgentCode_Old = tmp.wAgentCode_Old,
				cwl.wCName = tmp.wCName,
				cwl.wAgentType_Org = tmp.wAgentType_Org,
				cwl.wAgentType_New = tmp.wAgentType_New,
				cwl.wUpdDt = tmp.wUpdDt,
				cwl.wBatchNo = tmp.wBatchNo,
				cwl.wUpdDt = @sUpdDt
			 FROM dbo.eAgentTypeImport cwl
			 INNER JOIN #sATIDataSet tmp ON tmp.wRowNum = @sLoopStart
									  AND cwl.RowID = tmp.RowID;

			SET @sRecordRowID = (SELECT RowID FROM #sATIDataSet tmp WHERE tmp.wRowNum = @sLoopStart);
			SET @pUpdBy = (SELECT TOP 1 wUpdBy FROM #sATIDataSet WHERE wRowNum = @sLoopStart);

		  END;
		  ELSE IF (SELECT RecordState FROM #sATIDataSet WHERE wRowNum = @sLoopStart) = 'D'
		  BEGIN
			 DELETE cwl
			 FROM dbo.eAgentTypeImport cwl
			 INNER JOIN #sATIDataSet tmp ON tmp.wRowNum = @sLoopStart
									  AND cwl.RowID = tmp.RowID;
		  END;

		  SET @sLoopStart = @sLoopStart + 1;

		  -- Send AGENTMDFOLLOWUPD SMS
			EXEC spa.GetRowID @pMainCompNo, 'eQueProcs', @sRowID OUTPUT;
			 INSERT INTO dbo.eQueProcs (	 RowID,
									 wCompNo,
									 wProcsType,
									 wSpName,
									 wSpParam,
									 wStatus,
									 wCrtDt,
									 wCrtBy,
									 wUpdDt,
									 wUpdBy
								  )
			 SELECT
				@sRowID,
				@pMainCompNo,
				'MDAGENTIDENTITYBATCHUPDATE',
				'spq.GetSMSAgentTypeImport',
				'@pRowID=''' + CAST(@sRecordRowID AS VARCHAR(14)) + '''',
				'O',
				@sUpdDt,
				@pUpdBy,
				@sUpdDt,
				@pUpdBy;



	   END;

	   -- Return RowID affected
	   --SELECT  RowID = RowID
	   --FROM    #sATIDataSet

	   IF @sBeginTranCount = 0
		 AND @@trancount > 0
	   BEGIN
		  COMMIT;
	   END;
    END TRY
    BEGIN CATCH
	   DECLARE
		  @sErrorNum		  INT,
		  @sCatchErrorMessage NVARCHAR(4000),
		  @xstate			  INT,
		  @sProcedureName	  VARCHAR(100),
		  @sRtnCodeLog		  INT,
		  @sErrMessageLog	  NVARCHAR(4000);

	   SELECT
		  @sErrorNum = ERROR_NUMBER(),
		  @sCatchErrorMessage = ERROR_MESSAGE(),
		  @xstate = XACT_STATE(),
		  @sProcedureName = OBJECT_NAME(@@PROCID);

	   IF ISNULL(@pErrCode, 0) = 0
	   BEGIN
		  SET @pErrCode = 999;
	   END;

	   SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

	   IF @sBeginTranCount = 0
		 AND (   @xstate = 1
			    OR @xstate = -1
			)
	   BEGIN
		  -- transaction created within this sp
		  ROLLBACK;
	   END;

	   -- Write Log
	   EXEC spa.WriteErrorLog
		  @pMainCompNo,
		  @pMainCompNo,
		  @sProcedureName,
		  @pErrMsg,
		  @sRtnCodeLog OUTPUT,
		  @sErrMessageLog OUTPUT;
    END CATCH;

    EXEC sys.sp_xml_removedocument @sDocHandle;
    IF OBJECT_ID('tempdb..#sATIDataSet') IS NOT NULL
	   DROP TABLE #sATIDataSet;
END;





GO
