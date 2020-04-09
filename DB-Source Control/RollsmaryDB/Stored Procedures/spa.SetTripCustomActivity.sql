SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetTripCustomActivity] (
    /*
			exec [spa].[SetTripCustomActivity] N'<DataSet><Record RowID="0" wActivityTitle="SUM_SetTripEventtest" wActivityLocation="mac01" wStatus="A" wUpdBy="0" wUpdDt="2018-01-10T10:25:13.6732578" wRemark="備註" wRegionCD="MNL" RecordState="I" /></DataSet>',10,0,NULL,'N',NULL,NULL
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
	   @sThisTableName	VARCHAR(50) = 'eTripCustomActivity',
	   @sBeginTranCount INT		  = 0,
	   @sDocHandle		INT,
	   @sRecCount		INT		  = 0,
	   @sRuningIndex	INT		  = 1,
	   @sRowID		BIGINT	  = 0,
	   @sNow			DATETIME2	  = dbo.fnUTC8Now();

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

    SELECT
	   wRowNum = ROW_NUMBER() OVER (ORDER BY wUpdDt),
	   *
    INTO #sDataSet_SetTripCustomActivity
    FROM
	   OPENXML(@sDocHandle, 'DataSet/Record', 1)
	   WITH (	  RowID BIGINT,
			  wActivityTitle NVARCHAR(50),
			  wActivityLocation NVARCHAR(50),
			  wStatus CHAR(1),
			  wUpdBy BIGINT,
			  wUpdDt DATETIME2,
			  wRemark NVARCHAR(500),
			  wRegionCD VARCHAR(5),		-- 20180110 R#42308 OP#15731 修改API (API SUNMD API 更新, 由於 eTripCustomActivity 加新欄位 wRegion)
			  RecordState VARCHAR(1)
		   );
    BEGIN TRY
	   IF @sBeginTranCount = 0
	   BEGIN
		  BEGIN TRAN;
	   END;

	   --SELECT * from   #sDataSet_SetTripCustomActivity

	   IF EXISTS (SELECT 1 FROM #sDataSet_SetTripCustomActivity WHERE RecordState = 'I')
	   BEGIN
		  -- Set RowID by Sequence
		  UPDATE #sDataSet_SetTripCustomActivity SET RowID = 0 WHERE RecordState = 'I';

		  SELECT @sRecCount = COUNT(*)FROM #sDataSet_SetTripCustomActivity;

		  WHILE @sRuningIndex <= @sRecCount
		  BEGIN
			 IF EXISTS (SELECT 1 FROM #sDataSet_SetTripCustomActivity WHERE RecordState = 'I' AND wRowNum = @sRuningIndex)
			 BEGIN
				EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
				UPDATE #sDataSet_SetTripCustomActivity SET RowID = @sRowID WHERE wRowNum = @sRuningIndex;
			 END;
			 SET @sRuningIndex = @sRuningIndex + 1;
		  END;

		  --SELECT * FROM #sDataSet_SetTripCustomActivity AS sdsstca;

		  INSERT INTO dbo.eTripCustomActivity
		  	   ( RowID,
		  		wActivityTitle,
		  		wActivityLocation,
		  		wStatus,
		  		wUpdBy,
		  		wUpdDt,
		  		wRemark,
				wRegionCD )
		  SELECT
			 RowID,
			 wActivityTitle,
			 wActivityLocation,
			 wStatus,
			 wUpdBy,
			 @sNow,
			 wRemark,
			 wRegionCD
		  FROM #sDataSet_SetTripCustomActivity
		  WHERE RecordState = 'I';
	   END;

	   IF EXISTS (SELECT 1 FROM #sDataSet_SetTripCustomActivity WHERE RecordState = 'U')
	   BEGIN
		  UPDATE aa_t
		  SET
			 wActivityTitle = tmp.wActivityTitle,
			 wActivityLocation = tmp.wActivityLocation,
			 wStatus = tmp.wStatus,
			 wUpdBy = tmp.wUpdBy,
			 wUpdDt = @sNow,
			 wRemark = tmp.wRemark,
			 wRegionCD = tmp.wRegionCD
		  FROM dbo.eTripCustomActivity aa_t
		  INNER JOIN #sDataSet_SetTripCustomActivity tmp ON aa_t.RowID = tmp.RowID
		  WHERE tmp.RecordState = 'U';
	   END;

	   IF EXISTS (SELECT 1 FROM #sDataSet_SetTripCustomActivity WHERE RecordState = 'D')
	   BEGIN
		  --;THROW 70002, 'Deleted operation is not allowed', 1;
		  UPDATE aa_t
		  SET
			 wStatus = 'T',
			 wUpdBy = tmp.wUpdBy,
			 wUpdDt = @sNow
		  FROM dbo.eTripCustomActivity aa_t
		  INNER JOIN #sDataSet_SetTripCustomActivity tmp ON aa_t.RowID = tmp.RowID
		  WHERE tmp.RecordState = 'D';
	   END;

	   IF @sBeginTranCount = 0
		 AND @@trancount > 0
	   BEGIN
		  COMMIT;
	   END;

	   IF @pReturnResultSet = 'Y'
	   BEGIN
		  SELECT RowID FROM #sDataSet_SetTripCustomActivity;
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

	   PRINT (@sCatchErrorMessage);

	   IF ISNULL(@pErrCode, 0) = 0
	   BEGIN
		  SET @pErrCode = 999;
	   END;
	   SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

	   IF @sBeginTranCount = 0
	   BEGIN
		  -- transaction created within this sp
		  IF (   @xstate = 1
			    OR @xstate = -1
			)
		  BEGIN
			ROLLBACK;
		  END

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
		  RAISERROR(@pErrMsg, 16, 1);
	   END


    END CATCH;

    EXEC sp_xml_removedocument @sDocHandle;

    IF OBJECT_ID('tempdb..#sDataSet_SetTripCustomActivity') IS NOT NULL
	   DROP TABLE #sDataSet_SetTripCustomActivity;
END;






GO
