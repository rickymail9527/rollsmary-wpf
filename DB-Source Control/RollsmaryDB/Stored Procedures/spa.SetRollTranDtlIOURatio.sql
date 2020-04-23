SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetRollTranDtlIOURatio] (
    @pXML			  XML,
    @pMainCompNo	  INT,
    @pTestMode		  INT		 = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken	  VARCHAR(64),
    @pReturnResultSet CHAR(1) = 'N',
    @pErrCode		  INT = 0 OUTPUT,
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
	   @sThisTableName	VARCHAR(50) = 'eRollTranDtlIOURatio',
	   @sBeginTranCount INT		  = 0,
	   @sDocHandle		INT,
	   @sRecCount		INT		  = 0,
	   @sRuningIndex	INT		  = 1,
	   @sRowID			BIGINT	  = 0,
	   @sNow			DATETIME2	  = dbo.fnUTC8Now();

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

    SELECT
	   wRowNum = ROW_NUMBER() OVER (ORDER BY RecordState),
	   *
    INTO #sDataSet_SetRollTranDtlIOURatio
    FROM
	   OPENXML(@sDocHandle, 'DataSet/Record', 1)
	   WITH ( RowID			BIGINT,
			  wReferRID		BIGINT,
			  wRollTypeCode	VARCHAR(5),
			  wIOURefNo		VARCHAR(15),
			  wRatio		NUMERIC(12,6),
			  wAmount		NUMERIC(18,4),
			  wArchive		VARCHAR(1),
			  RecordState	VARCHAR(1)
		   );
    BEGIN TRY
	   IF @sBeginTranCount = 0
	   BEGIN
		  BEGIN TRAN;
	   END;

	   IF EXISTS (SELECT 1 FROM #sDataSet_SetRollTranDtlIOURatio WHERE RecordState = 'I')
	   BEGIN
		  -- Set RowID by Sequence
		  UPDATE #sDataSet_SetRollTranDtlIOURatio SET RowID = 0 WHERE RecordState = 'I';

		  SELECT @sRecCount = COUNT(*)FROM #sDataSet_SetRollTranDtlIOURatio;

		  WHILE @sRuningIndex <= @sRecCount
		  BEGIN
			 IF EXISTS (SELECT 1 FROM #sDataSet_SetRollTranDtlIOURatio WHERE RecordState = 'I' AND wRowNum = @sRuningIndex)
			 BEGIN
				EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
				UPDATE #sDataSet_SetRollTranDtlIOURatio SET RowID = @sRowID WHERE wRowNum = @sRuningIndex;
			 END;
			 SET @sRuningIndex = @sRuningIndex + 1;
		  END;

		  INSERT INTO dbo.eRollTranDtlIOURatio (RowID, wReferRID, wRollTypeCode, wIOURefNo, wRatio, wAmount, wArchive)
		  SELECT RowID, wReferRID, wRollTypeCode, wIOURefNo, wRatio, wAmount, ISNULL(wArchive,'N')
		  FROM #sDataSet_SetRollTranDtlIOURatio
		  WHERE RecordState = 'I';
	   END;

	   IF EXISTS (SELECT 1 FROM #sDataSet_SetRollTranDtlIOURatio WHERE RecordState = 'U')
	   BEGIN
		  UPDATE ertdir
		  SET
			 wReferRID = tmp.wReferRID,
			 wRollTypeCode = tmp.wRollTypeCode,
			 wIOURefNo = tmp.wIOURefNo,
			 wRatio = tmp.wRatio,
			 wAmount = tmp.wAmount,
			 wArchive = ISNULL(tmp.wArchive,'N')
		  FROM dbo.eRollTranDtlIOURatio ertdir
		  INNER JOIN #sDataSet_SetRollTranDtlIOURatio tmp ON t_t.RowID = tmp.RowID
		  WHERE tmp.RecordState = 'U';
	   END;

	   IF EXISTS (SELECT 1 FROM #sDataSet_SetRollTranDtlIOURatio WHERE RecordState = 'D')
	   BEGIN
		  DELETE ertdir
		  FROM dbo.eRollTranDtlIOURatio ertdir
		  INNER JOIN #sDataSet_SetRollTranDtlIOURatio tmp ON t_t.RowID = tmp.RowID
		  WHERE tmp.RecordState = 'D';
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
		  SELECT RowID FROM #sDataSet_SetRollTranDtlIOURatio;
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
	   BEGIN
		  RAISERROR(@pErrMsg, 16,1);
	   END

    END CATCH;

    EXEC sp_xml_removedocument @sDocHandle;
    IF OBJECT_ID('tempdb..#sDataSet_SetRollTranDtlIOURatio') IS NOT NULL
	   DROP TABLE #sDataSet_SetRollTranDtlIOURatio;
END;
GO
