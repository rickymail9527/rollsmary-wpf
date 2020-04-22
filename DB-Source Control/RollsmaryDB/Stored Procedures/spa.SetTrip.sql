SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetTrip] (
    @pXML			  XML,
    @pMainCompNo	  INT,
	@pFlowGuid      UNIQUEIDENTIFIER,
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
	   @sThisTableName	VARCHAR(50) = 'eTrip',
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
    INTO #sDataSet_SetTrip
    FROM
	   OPENXML(@sDocHandle, 'DataSet/Record', 1)
	   WITH (	  RowID BIGINT,
			  wAgentCodeIn VARCHAR(14),
			  wTripTitle NVARCHAR(30),
			  wLocationGrp VARCHAR(15),
			  wStartDateTime DATETIME2,
			  wEndDateTime DATETIME2,
			  wType VARCHAR(10),
			  wTripType VARCHAR(10),
			  wRemark NVARCHAR(200),
			  wStatus CHAR(1),
			  wCreateDateTime DATETIME2,
			  wCreateBy BIGINT,
			  wUpdBy BIGINT,
			  wUpdDt DATETIME2,
			  RecordState VARCHAR(1)
		   );
    BEGIN TRY
	   IF @sBeginTranCount = 0
	   BEGIN
		  BEGIN TRAN;
	   END;

	   EXEC [util].[WriteFlowLog] @pFlowGuid, @pXML, '[spa].[SetTrip]_pXML';

	   IF EXISTS (SELECT 1 FROM #sDataSet_SetTrip WHERE RecordState = 'I')
	   BEGIN
		  -- Set RowID by Sequence
		  UPDATE #sDataSet_SetTrip SET RowID = 0 WHERE RecordState = 'I';

		  SELECT @sRecCount = COUNT(*)FROM #sDataSet_SetTrip;

		  WHILE @sRuningIndex <= @sRecCount
		  BEGIN
			 IF EXISTS (SELECT 1 FROM #sDataSet_SetTrip WHERE RecordState = 'I' AND wRowNum = @sRuningIndex)
			 BEGIN
				EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
				UPDATE #sDataSet_SetTrip SET RowID = @sRowID WHERE wRowNum = @sRuningIndex;
			 END;
			 SET @sRuningIndex = @sRuningIndex + 1;
		  END;

		  INSERT INTO dbo.eTrip (	  RowID,
								  wAgentCodeIn,
								  wTripTitle,
								  wLocationGrp,
								  wStartDateTime,
								  wEndDateTime,
								  wType,
								  wTripType,
								  wRemark,
								  wStatus,
								  wCreateDateTime,
								  wCreateBy,
								  wUpdBy,
								  wUpdDt
							   )
		  SELECT
			 RowID,
			 wAgentCodeIn,
			 wTripTitle,
			 wLocationGrp,
			 wStartDateTime,
			 wEndDateTime,
			 wType,
			 wTripType,
			 wRemark,
			 wStatus,
			 wCreateDateTime,
			 ISNULL(wCreateBy,wUpdBy),
			 wUpdBy,
			 @sNow
		  FROM #sDataSet_SetTrip
		  WHERE RecordState = 'I';
	   END;

	   IF EXISTS (SELECT 1 FROM #sDataSet_SetTrip WHERE RecordState = 'U')
	   BEGIN
		  UPDATE t_t
		  SET
			 wAgentCodeIn = tmp.wAgentCodeIn,
			 wTripTitle = tmp.wTripTitle,
			 wLocationGrp = tmp.wLocationGrp,
			 wStartDateTime = tmp.wStartDateTime,
			 wEndDateTime = tmp.wEndDateTime,
			 wType = tmp.wType,
			 wTripType = tmp.wTripType,
			 wRemark = tmp.wRemark,
			 wStatus = tmp.wStatus,
			 wCreateDateTime = tmp.wCreateDateTime,
			 wCreateBy = tmp.wCreateBy,
			 wUpdBy = tmp.wUpdBy,
			 wUpdDt = @sNow
		  FROM dbo.eTrip t_t
		  INNER JOIN #sDataSet_SetTrip tmp ON t_t.RowID = tmp.RowID
		  WHERE tmp.RecordState = 'U';
	   END;

	   IF EXISTS (SELECT 1 FROM #sDataSet_SetTrip WHERE RecordState = 'D')
	   BEGIN
		  --;THROW 70002, 'Deleted operation is not allowed', 1;
		  UPDATE t_t
		  SET
			 wStatus = 'T',
			 wUpdDt = @sNow
		  FROM dbo.eTrip t_t
		  INNER JOIN #sDataSet_SetTrip tmp ON t_t.RowID = tmp.RowID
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
		  SELECT RowID FROM #sDataSet_SetTrip;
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
    IF OBJECT_ID('tempdb..#sDataSet_SetTrip') IS NOT NULL
	   DROP TABLE #sDataSet_SetTrip;
END;

GO
