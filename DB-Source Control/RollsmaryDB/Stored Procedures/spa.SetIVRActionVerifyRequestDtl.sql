SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetIVRActionVerifyRequestDtl] (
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
	   @sThisTableName	VARCHAR(50) = 'eIVRActionVerifyRequestDtl',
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
	   wRowNum = ROW_NUMBER() OVER (ORDER BY wSeqNo),
	   *
    INTO #sDataSet_SetIVRActionVerifyRequestDtl
    FROM
	   OPENXML(@sDocHandle, 'DataSet/Record', 1)
	   WITH ( RowID BIGINT,
			  wIVRActionVerifyRequestRid BIGINT, 
			  wSeqNo INT, 
			  wAgentCodeIn VARCHAR(14), 
			  wActionType VARCHAR(20), 
			  wCurrCode VARCHAR(3), 
			  wAmount NUMERIC(18,4), 
			  wRatio NUMERIC(18,4),
			  wTranGuid VARCHAR(30),
			  wSourceCurrCode VARCHAR(3),
			  wSourceAmount NUMERIC(18,4),
			  RecordState VARCHAR(1)
		   );
    BEGIN TRY
	   IF @sBeginTranCount = 0
	   BEGIN
		  BEGIN TRAN;
	   END;

	   IF EXISTS (SELECT 1 FROM #sDataSet_SetIVRActionVerifyRequestDtl WHERE RecordState = 'I')
	   BEGIN
		  -- Set RowID by Sequence
		  UPDATE #sDataSet_SetIVRActionVerifyRequestDtl SET RowID = 0 WHERE RecordState = 'I';

		  SELECT @sRecCount = COUNT(*)FROM #sDataSet_SetIVRActionVerifyRequestDtl;

		  WHILE @sRuningIndex <= @sRecCount
		  BEGIN
			 IF EXISTS (SELECT 1 FROM #sDataSet_SetIVRActionVerifyRequestDtl WHERE RecordState = 'I' AND wRowNum = @sRuningIndex)
			 BEGIN
				EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
				UPDATE #sDataSet_SetIVRActionVerifyRequestDtl SET RowID = @sRowID WHERE wRowNum = @sRuningIndex;
			 END;
			 SET @sRuningIndex = @sRuningIndex + 1;
		  END;

		  INSERT INTO dbo.eIVRActionVerifyRequestDtl (RowID, wIVRActionVerifyRequestRid, wSeqNo, wAgentCodeIn, wActionType, wCurrCode, wAmount, wRatio, wTranGuid, wSourceCurrCode, wSourceAmount)
		  SELECT
			 RowID,
			 wIVRActionVerifyRequestRid,
			 wSeqNo,
			 ISNULL(wAgentCodeIn,''),
			 wActionType,
			 wCurrCode,
			 ROUND(wAmount, 0),
			 wRatio,
			 ISNULL(wTranGuid,''),
			 ISNULL(wSourceCurrCode,''),
			 ISNULL(wSourceAmount,0)
		  FROM #sDataSet_SetIVRActionVerifyRequestDtl
		  WHERE RecordState = 'I';
	   END;

	   IF EXISTS (SELECT 1 FROM #sDataSet_SetIVRActionVerifyRequestDtl WHERE RecordState = 'U')
	   BEGIN
		  UPDATE iavrd
		  SET
			 wIVRActionVerifyRequestRid = tmp.wIVRActionVerifyRequestRid,
			 wSeqNo = tmp.wSeqNo,
			 wAgentCodeIn = ISNULL(tmp.wAgentCodeIn,''),
			 wActionType = tmp.wActionType,
			 wCurrCode = tmp.wCurrCode,
			 wAmount = ROUND(tmp.wAmount, 0),
			 wRatio = tmp.wRatio,
			 wTranGuid = ISNULL(tmp.wTranGuid,''),
			 wSourceCurrCode = ISNULL(tmp.wSourceCurrCode,''),
			 wSourceAmount = ISNULL(tmp.wSourceAmount,0)
		  FROM dbo.eIVRActionVerifyRequestDtl iavrd
		  INNER JOIN #sDataSet_SetIVRActionVerifyRequestDtl tmp ON iavrd.RowID = tmp.RowID
		  WHERE tmp.RecordState = 'U';
	   END;

	   IF EXISTS (SELECT 1 FROM #sDataSet_SetIVRActionVerifyRequestDtl WHERE RecordState = 'D')
	   BEGIN
		  DELETE iavrd
		  FROM dbo.eIVRActionVerifyRequestDtl iavrd
		  INNER JOIN #sDataSet_SetIVRActionVerifyRequestDtl tmp ON iavrd.RowID = tmp.RowID
		  WHERE tmp.RecordState = 'D';

		  DELETE tmp FROM #sDataSet_SetIVRActionVerifyRequestDtl tmp WHERE tmp.RecordState = 'D';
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
		  SELECT RowID FROM #sDataSet_SetIVRActionVerifyRequestDtl;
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

    IF OBJECT_ID('tempdb..#sDataSet_SetIVRActionVerifyRequestDtl') IS NOT NULL
	   DROP TABLE #sDataSet_SetIVRActionVerifyRequestDtl;
END;

GO
