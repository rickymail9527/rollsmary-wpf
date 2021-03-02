SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetMDContactNotesDtl] (
    /*
		版面:	場面管理->客戶接待確認->MD駐場接觸;MD原跟進接觸
		Remark:
		declare  @pErrMsg NVARCHAR(200) 
		exec  [spa].[SetMDContactNotesDtl] N'<DataSet><Record wCategory="MD_VISFATOR" wTitle="預約進場(安排住宿)" wOption="BOOKIN_ACCOM" wSeqNo="1" wValue="Y" wMDContactNotesRid="10000000010010"/>
			<Record wCategory="MD_VISFATOR" wTitle="預約進場(安排交通)" wOption="BOOKIN_TRAFFIC" wSeqNo="2" wValue="Y" RecordState ="U"  wMDContactNotesRid="10000000010010"/>
			<Record wCategory="MD_VISFATOR" wTitle="自行來澳" wOption="COMETO_AU_OWN" wSeqNo="3" wValue="Y" RecordState ="U"  wMDContactNotesRid="10000000010010"/>
			<Record wCategory="MD_TRANFOLLOW" wTitle="跟進人未接電話" wOption="FOLLOW_MISSEDCALL" wSeqNo="2" wValue="Y" RecordState ="U" wMDContactNotesRid="10000000010010"/>
			<Record wCategory="MD_TRANFOLLOW" wTitle="見面交代" wOption="MEET_EXPLAIN" wSeqNo="3" wValue="N" RecordState ="U" wMDContactNotesRid="10000000010010"/>
			<Record wCategory="MD_SERCOUNTER" wTitle="服務簡介" wOption="SERVICE_BRIEF" wSeqNo="2" wValue="Y" RecordState ="U" wMDContactNotesRid="10000000010010"/>
			<Record wCategory="MD_SERCOUNTER" wTitle="活動配套簡介" wOption="ENVENT_BRIEF" wSeqNo="3" wValue="Y" RecordState ="U" wMDContactNotesRid="10000000010010"/>
			<Record wCategory="MD_SERCOUNTER" wTitle="送贈餐飲/煙酒果盤" wOption="PRESENT_GIFT" wSeqNo="4" wValue="Y" RecordState ="U" wMDContactNotesRid="10000000010010"/></DataSet>',10,0,NULL,'N',null,@pErrMsg  output
		select @pErrMsg

*/
    @pXML			  XML,
    @pMainCompNo	  INT,
    @pTestMode		  INT		 = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken	  VARCHAR(64),
    @pReturnResultSet CHAR(1)		 = 'N',
    @pErrCode		  INT		 = 0 OUTPUT,
    @pErrMsg		  NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

    ----------result set-----------
    --DECLARE @sResultSet TABLE (
    --  RowID  BIGINT
    --)     
    --SELECT * FROM @sResultSet; RETURN
    ---------end result set--------

    DECLARE
	   @sThisTableName	VARCHAR(50) = 'eMDContactNotesDtl',
	   @sBeginTranCount INT		  = 0,
	   @sDocHandle		INT,
	   @sRecCount		INT		  = 0,
	   @sRuningIndex	INT		  = 1,
	   @sRowID		BIGINT	  = 0,
	   @sNow			DATETIME2	  = dbo.fnUTC8Now();

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

    EXEC sys.sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

    SELECT
	   wRowNum = ROW_NUMBER() OVER (ORDER BY RowID),
	   wDupRN = ROW_NUMBER() OVER (PARTITION BY wMDContactNotesRid, wCategory, wOption, RecordState ORDER BY RowID),
	   *
    INTO #sDataSet_SetMDContactNotesDtl
    FROM
	   OPENXML(@sDocHandle, 'DataSet/Record', 1)
	   WITH (	  RowID BIGINT,
			  wMDContactNotesRid BIGINT,
			  wCategory VARCHAR(30),
			  wOption VARCHAR(30),
			  wValue VARCHAR(30),
			  RecordState VARCHAR(1)
		   );

    BEGIN TRY
	   IF @sBeginTranCount = 0
	   BEGIN
		  BEGIN TRAN;
	   END;

	   -- Log Duplicate Record
	   /*
	   	BEGIN
	   			  DECLARE @contextInfo VARCHAR(128);
	   			  SELECT @contextInfo = CAST(CONTEXT_INFO() AS VARCHAR(128));
	   	
	   			  IF EXISTS (   SELECT 1
	   						 FROM #sDataSet_SetMDContactNotesDtl emnd
	   						 WHERE emnd.RecordState = 'I'
	   						 GROUP BY emnd.wMDContactNotesRid,
	   								emnd.wCategory,
	   								emnd.wOption
	   						 HAVING COUNT(1) > 1
	   					  )
	   			  BEGIN
	   				 DECLARE @sLogInfo VARCHAR(200) = 'Duplicate Insert Record from [' + @contextInfo + ']';
	   	
	   				 EXEC spa.RmTempDb_WriteLog 0, 0, N'spa.SetMDContactNotesDtl', @sLogInfo, 0, '';
	   			  END;
	   		   END;
	   */

	   IF EXISTS (SELECT 1 FROM #sDataSet_SetMDContactNotesDtl WHERE RecordState = 'I')
	   BEGIN
		  -- Remove Duplicate Input Data
		  DELETE #sDataSet_SetMDContactNotesDtl WHERE wDupRN <> 1 AND RecordState = 'I';

		  -- Set RowID by Sequence
		  UPDATE #sDataSet_SetMDContactNotesDtl SET RowID = 0 WHERE RecordState = 'I';

		  SELECT @sRecCount = COUNT(*)FROM #sDataSet_SetMDContactNotesDtl;

		  WHILE @sRuningIndex <= @sRecCount
		  BEGIN
			 IF EXISTS (SELECT 1 FROM #sDataSet_SetMDContactNotesDtl WHERE RecordState = 'I' AND wRowNum = @sRuningIndex)
			 BEGIN
				EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
				UPDATE #sDataSet_SetMDContactNotesDtl SET RowID = @sRowID WHERE wRowNum = @sRuningIndex;
			 END;
			 SET @sRuningIndex = @sRuningIndex + 1;
		  END;

		  DELETE dtl
		  FROM dbo.eMDContactNotesDtl AS dtl
		  INNER JOIN #sDataSet_SetMDContactNotesDtl AS d ON dtl.wMDContactNotesRid = d.wMDContactNotesRid
												  AND d.wOption = dtl.wOption
												  AND d.wCategory = dtl.wCategory
		  WHERE d.RecordState = 'I';

		  INSERT INTO dbo.eMDContactNotesDtl (	 RowID,
										 wMDContactNotesRid,
										 wCategory,
										 wOption,
										 wValue
									  )
		  SELECT
			 RowID,
			 wMDContactNotesRid,
			 wCategory,
			 wOption,
			 wValue
		  FROM #sDataSet_SetMDContactNotesDtl
		  WHERE RecordState = 'I';

	   END;

	   IF EXISTS (SELECT 1 FROM #sDataSet_SetMDContactNotesDtl WHERE RecordState = 'U')
	   BEGIN
		  UPDATE edtl
		  SET edtl.wValue = dtl.wValue
		  FROM #sDataSet_SetMDContactNotesDtl AS dtl
		  INNER JOIN dbo.eMDContactNotesDtl AS edtl ON dtl.wMDContactNotesRid = edtl.wMDContactNotesRid
											  AND dtl.wCategory = edtl.wCategory
											  AND dtl.wOption = edtl.wOption;

	   END;

	   IF EXISTS (SELECT 1 FROM #sDataSet_SetMDContactNotesDtl WHERE RecordState = 'D')
	   BEGIN
		  --;THROW 70002, 'Deleted operation is not allowed', 1;
		  SET @pErrCode = 1;
		  RAISERROR('Deleted operation is not allowed', 16, 1);
	   END;

	   IF @sBeginTranCount = 0
		 AND @@trancount > 0
	   BEGIN
		  IF @pTestMode = 1
			 ROLLBACK;
		  ELSE
			 COMMIT;
	   END;

	   -- Return RowID List
	   IF @pReturnResultSet = 'Y'
	   BEGIN
		  SELECT RowID FROM #sDataSet_SetMDContactNotesDtl;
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

	   SET @sErrorNum = ERROR_NUMBER();
	   SET @pErrCode = ERROR_NUMBER();
	   SET @sCatchErrorMessage = ERROR_MESSAGE();
	   SET @xstate = XACT_STATE();
	   SET @sProcedureName = OBJECT_NAME(@@PROCID);

	   IF ISNULL(@pErrCode, 0) = 0
	   BEGIN
		  SET @pErrCode = 70001;
	   END;

	   SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);

	   IF @sBeginTranCount = 0
	   BEGIN
		  IF @xstate != 0
			 ROLLBACK;

		  -- Write Log
		  EXEC spa.WriteErrorLog
			 @pMainCompNo,
			 @pMainCompNo,
			 @sProcedureName,
			 @pErrMsg,
			 @sRtnCodeLog OUTPUT,
			 @sErrMessageLog OUTPUT;
	   END;
	   ELSE
		  THROW;

    END CATCH;

    EXEC sys.sp_xml_removedocument @sDocHandle;
    IF OBJECT_ID('tempdb..#sDataSet_SetMDContactNotesDtl') IS NOT NULL
	   DROP TABLE #sDataSet_SetMDContactNotesDtl;

END;
GO
