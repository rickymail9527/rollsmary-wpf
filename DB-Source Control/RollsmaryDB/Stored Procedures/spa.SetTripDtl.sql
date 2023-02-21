SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetTripDtl] (
    @pXML			  XML,
    @pMainCompNo	  INT,
	@pFlowGuid      UNIQUEIDENTIFIER = NULL,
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
   -- DECLARE @sResultSet TABLE (
   --   RowID  BIGINT,
	  --RecordState VARCHAR(1)
   -- )     
   -- SELECT * FROM @sResultSet; RETURN
    ---------end result set--------

    DECLARE
	   @sThisTableName	VARCHAR(50) = 'eTripDtl',
	   @sBeginTranCount INT		  = 0,
	   @sDocHandle		INT,
	   @sRecCount		INT		  = 0,
	   @sRuningIndex	INT		  = 1,
	   @sRowID		BIGINT	  = 0,
	   @sRecRepeat		INT = 0, --Check是否重複
	   @sNow			DATETIME2	  = dbo.fnUTC8Now();

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
    PRINT ('KKKKK');
    PRINT (@sBeginTranCount);
    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

    SELECT
	   wRowNum = ROW_NUMBER() OVER (ORDER BY wUpdDt),
	   *
    INTO #sDataSet_SetTripDtl
    FROM
	   OPENXML(@sDocHandle, 'DataSet/Record', 1)
	   WITH (	  RowID BIGINT,
			  wTripRid BIGINT,
			  wTableName VARCHAR(30),
			  wTableRid BIGINT,
			  wStatus CHAR(1),
			  wUpdBy BIGINT,
			  wUpdDt DATETIME2,
			  wAgentActivitiesRid BIGINT,
			  RecordState VARCHAR(1)
		   );
    BEGIN TRY
	   IF @sBeginTranCount = 0
	   BEGIN
		  BEGIN TRAN;
	   END;
	   


	   	EXEC [util].[WriteFlowLog] @pFlowGuid,@pXML,'SetTripDtl_pXML'

	   IF EXISTS (SELECT 1 FROM #sDataSet_SetTripDtl WHERE RecordState = 'I')
	   BEGIN
		  -- Set RowID by Sequence
		  UPDATE #sDataSet_SetTripDtl SET RowID = 0 WHERE RecordState = 'I';

		  SELECT @sRecCount = COUNT(*)FROM #sDataSet_SetTripDtl;

		  WHILE @sRuningIndex <= @sRecCount
		  BEGIN
			 IF EXISTS (SELECT 1 FROM #sDataSet_SetTripDtl WHERE RecordState = 'I' AND wRowNum = @sRuningIndex)
			 BEGIN
				--DB有wStatus = 'A'直接改wStatus, 不新增
				IF EXISTS(SELECT 1 FROM dbo.eTripDtl AS dtl INNER JOIN 
										#sDataSet_SetTripDtl AS ds ON dtl.wTripRid = ds.wTripRid AND dtl.wTableName = ds.wTableName AND dtl.wTableRid = ds.wTableRid  AND dtl.wAgentActivitiesRid = ds.wAgentActivitiesRid
										 WHERE ds.RecordState = 'I' AND ds.wRowNum = @sRuningIndex  AND ds.wStatus = 'A')
				BEGIN
					UPDATE ds SET ds.wStatus = 'A',RowID = dtl.RowID, ds.RecordState = 'U' FROM dbo.eTripDtl AS dtl INNER JOIN 
										#sDataSet_SetTripDtl AS ds ON dtl.wTripRid = ds.wTripRid AND dtl.wTableName = ds.wTableName AND dtl.wTableRid = ds.wTableRid  AND dtl.wAgentActivitiesRid = ds.wAgentActivitiesRid
										 WHERE ds.RecordState = 'I' AND ds.wRowNum = @sRuningIndex  AND ds.wStatus = 'A';
				END
				--DB有wStatus = 'T'直接改wStatus, 不新增
				ELSE IF EXISTS(SELECT 1 FROM dbo.eTripDtl AS dtl INNER JOIN 
										#sDataSet_SetTripDtl AS ds ON dtl.wTripRid = ds.wTripRid AND dtl.wTableName = ds.wTableName AND dtl.wTableRid = ds.wTableRid  AND dtl.wAgentActivitiesRid = ds.wAgentActivitiesRid
										 WHERE ds.RecordState = 'I' AND ds.wRowNum = @sRuningIndex AND dtl.wStatus = 'T' AND ds.wStatus = 'A')
				BEGIN
					UPDATE ds SET ds.wStatus = 'A',RowID = dtl.RowID, ds.RecordState = 'U' FROM dbo.eTripDtl AS dtl INNER JOIN 
										#sDataSet_SetTripDtl AS ds ON dtl.wTripRid = ds.wTripRid AND dtl.wTableName = ds.wTableName AND dtl.wTableRid = ds.wTableRid  AND dtl.wAgentActivitiesRid = ds.wAgentActivitiesRid
										 WHERE ds.RecordState = 'I' AND ds.wRowNum = @sRuningIndex AND dtl.wStatus = 'T' AND ds.wStatus = 'A';
				END
				ELSE
				BEGIN
					EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
					UPDATE #sDataSet_SetTripDtl SET RowID = @sRowID WHERE wRowNum = @sRuningIndex;
				END
			 END;
			 SET @sRuningIndex = @sRuningIndex + 1;
		  END;

		  INSERT INTO dbo.eTripDtl (	 RowID,
								 wTripRid,
								 wTableName,
								 wTableRid,
								 wStatus,
								 wUpdBy,
								 wUpdDt,
								 wAgentActivitiesRid
							  )
		  SELECT
			 RowID,
			 wTripRid,
			 wTableName,
			 wTableRid,
			 wStatus,
			 wUpdBy,
			 wUpdDt,
			 wAgentActivitiesRid
		  FROM #sDataSet_SetTripDtl
		  WHERE RecordState = 'I' AND ISNULL(wAgentActivitiesRid,0) <> 0;
	   END;

	   IF EXISTS (SELECT 1 FROM #sDataSet_SetTripDtl WHERE RecordState = 'U')
	   BEGIN
		  UPDATE td_t
		  SET
			 wTripRid = tmp.wTripRid,
			 wTableName = tmp.wTableName,
			 wTableRid = tmp.wTableRid,
			 wStatus = tmp.wStatus,
			 wUpdBy = tmp.wUpdBy,
			 wUpdDt = @sNow,
			 wAgentActivitiesRid = tmp.wAgentActivitiesRid
		  FROM dbo.eTripDtl td_t
		  INNER JOIN #sDataSet_SetTripDtl tmp ON td_t.RowID = tmp.RowID
		  WHERE tmp.RecordState = 'U' AND ISNULL(tmp.wAgentActivitiesRid,0) <> 0;
	   END;

	   IF EXISTS (SELECT 1 FROM #sDataSet_SetTripDtl WHERE RecordState = 'D')
	   BEGIN
		  --;THROW 70002, 'Deleted operation is not allowed', 1;
		  UPDATE td_t
		  SET
			 wStatus = 'T',
			 wUpdDt = @sNow,
			 td_t.wUpdBy = tmp.wUpdBy
		  FROM dbo.eTripDtl td_t
		  INNER JOIN #sDataSet_SetTripDtl tmp ON (td_t.wTripRid = tmp.wTripRid AND td_t.wTableName = tmp.wTableName AND td_t.wTableRid = tmp.wTableRid) OR td_t.RowID = tmp.RowID
		  WHERE tmp.RecordState = 'D';
	   END;

	   WITH rRepeat AS(
		 SELECT dtl.wTableName, dtl.wTableRid,dtl.wAgentActivitiesRid,COUNT(*) AS wRecord
			FROM dbo.eTripDtl dtl INNER JOIN
				   #sDataSet_SetTripDtl tmp ON dtl.wTableName = tmp.wTableName AND dtl.wTableRid = tmp.wTableRid
			WHERE dtl.wStatus = 'A'
			GROUP BY dtl.wTableName, dtl.wTableRid,dtl.wAgentActivitiesRid
	   )
	   SELECT @sRecRepeat = COUNT(*)
			FROM rRepeat WHERE wRecord > 1;

		IF @sRecRepeat > 0
		BEGIN
			DECLARE @sAgentActivitiesRid INT;
			WITH rRepeat AS(
			 SELECT dtl.wTableName, dtl.wTableRid,dtl.wAgentActivitiesRid,COUNT(*) AS wRecord
				FROM dbo.eTripDtl dtl INNER JOIN
					  #sDataSet_SetTripDtl tmp ON dtl.wTableName = tmp.wTableName AND dtl.wTableRid = tmp.wTableRid
				WHERE dtl.wStatus = 'A'
				GROUP BY dtl.wTableName, dtl.wTableRid,dtl.wAgentActivitiesRid
		   )
		   SELECT @sAgentActivitiesRid = wAgentActivitiesRid
				FROM rRepeat WHERE wRecord > 1;

			SET @pErrMsg = CONCAT(N'Error:重覆設置了eTripDtl多個wStatus=A(同一wTableName, wTableRid,wAgentActivitiesRid)',',@sAgentActivitiesRid=',@sAgentActivitiesRid );
			--EXEC [util].[WriteFlowLog] @pFlowGuid,@pXML,'SetTripDtl',@pErrMsg

			RAISERROR(@pErrMsg,16,1);
		END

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
		  SELECT RowID,RecordState FROM #sDataSet_SetTripDtl;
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
		  RAISERROR(@pErrMsg,16,1);
	   END

    END CATCH;

    EXEC sp_xml_removedocument @sDocHandle;
    IF OBJECT_ID('tempdb..#sDataSet_SetTripDtl') IS NOT NULL
	   DROP TABLE #sDataSet_SetTripDtl;
END;

GO
