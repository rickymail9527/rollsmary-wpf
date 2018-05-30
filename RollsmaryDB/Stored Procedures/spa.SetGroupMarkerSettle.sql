SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetGroupMarkerSettle] (
    @pXML		  XML,
    @pMainCompNo INT,
    @pRtnTable	  VARCHAR(1)	 = 'Y',
    @pNonceToken VARCHAR(64),
    @pErrCode	  INT		 = 0 OUTPUT,
    @pErrMsg	  NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE
	   @sThisTableName	VARCHAR(50) = 'eGroupMarkerSettle', -- For RowID
	   @sBeginTranCount INT		  = 0,
	   @sRowID		BIGINT	  = 0,
	   @sDocHandle		INT,
	   @sLoopStart		INT		  = 1,
	   @sUpdDt		DATETIME2	  = dbo.fnUTC8Now();

    DECLARE @sReturnRowID TABLE (RowID BIGINT);
    --SELECT * FROM @sReturnRowID;

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;


    SELECT
	   wRowNum = ROW_NUMBER() OVER (ORDER BY RowID),
	   *
    INTO #sDataSet_SetGroupMarkerSettle
    FROM
	   OPENXML(@sDocHandle, 'DataSet/Record', 1)
	   WITH (	  RunID BIGINT,
			  RowID BIGINT,
			  wCurDateTime DATETIME2,
			  wYearMth VARCHAR(6),
			  wLocationGrp VARCHAR(15),
			  wAgentCodeIn VARCHAR(14),
			  wCurrCode VARCHAR(3),
			  wRolling NUMERIC(18, 4),
			  wWinLoss NUMERIC(18, 4),
			  wTips NUMERIC(18, 4),
			  wSettleAmount NUMERIC(18, 4),
			  wCompSettleAmt NUMERIC(18, 4),
			  wGrpSettleAmt NUMERIC(18, 4),
			  wStatus CHAR(1),
			  wGuid VARCHAR(30),
			  wRollBackGuid VARCHAR(30),
			  wUpdBy BIGINT,
			  wUpdDt DATETIME2,
			  wAuthBy BIGINT,
			  RecordState VARCHAR(1)
		   );

    BEGIN TRY

	   IF @sBeginTranCount = 0
	   BEGIN
		  BEGIN TRAN;
	   END;

	   --Checking Can't Update when record status not 'O'
	   IF (	SELECT COUNT(*)
			FROM [dbo].[eGroupMarkerSettle] ct
			INNER JOIN #sDataSet_SetGroupMarkerSettle tmp ON ct.RowID = tmp.RowID
			WHERE tmp.RecordState = 'U' AND ct.wStatus <> 'O'
		 ) > 0
	   BEGIN
		  SET @pErrCode = 100;
		  SET @pErrMsg = N'記錄無法修改';
		  RAISERROR(@pErrMsg, 16, 1);
	   END;

	   -- Checking Duplicate Record
	   IF (
			SELECT COUNT(*)
			FROM [dbo].[eGroupMarkerSettle] ct
			INNER JOIN #sDataSet_SetGroupMarkerSettle tmp ON ct.wAgentCodeIn = tmp.wAgentCodeIn
												    AND ct.wYearMth = tmp.wYearMth
												    AND ct.wLocationGrp = tmp.wLocationGrp
												    AND ct.wCurrCode = tmp.wCurrCode
			WHERE tmp.RecordState = 'I' AND ct.wStatus <> 'T'
		 ) > 0
	   BEGIN
		  SET @pErrCode = 101;
		  SET @pErrMsg = N'記錄重覆';
		  RAISERROR(@pErrMsg, 16, 1);
	   END;

	   SET @sLoopStart = 1;
	   WHILE (@sLoopStart <= (SELECT COUNT(*)FROM #sDataSet_SetGroupMarkerSettle))
	   BEGIN

		  IF (SELECT RecordState FROM #sDataSet_SetGroupMarkerSettle WHERE wRowNum = @sLoopStart) = 'I'
		  BEGIN


			 EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;

			 UPDATE ds SET ds.RowID = @sRowID FROM #sDataSet_SetGroupMarkerSettle ds WHERE wRowNum = @sLoopStart;

			 INSERT INTO [dbo].[eGroupMarkerSettle] (   RowID,
											    wCurDateTime,
											    wYearMth,
											    wLocationGrp,
											    wAgentCodeIn,
											    wCurrCode,
											    wRolling,
											    wWinLoss,
											    wTips,
											    wSettleAmount,
											    wCompSettleAmt,
											    wGrpSettleAmt,
											    wStatus,
											    wGuid,
											    wRollBackGuid,
											    wUpdBy,
											    wUpdDt,
											    wAuthBy
											)
			 SELECT
				RowID,
				wCurDateTime,
				wYearMth,
				wLocationGrp,
				wAgentCodeIn,
				wCurrCode,
				wRolling,
				wWinLoss,
				wTips,
				wSettleAmount,
				wCompSettleAmt,
				wGrpSettleAmt,
				wStatus,
				wGuid,
				wRollBackGuid,
				wUpdBy,
				wUpdDt,
				wAuthBy
			 FROM #sDataSet_SetGroupMarkerSettle
			 WHERE wRowNum = @sLoopStart;

		  END;
		  ELSE IF (SELECT RecordState FROM #sDataSet_SetGroupMarkerSettle WHERE wRowNum = @sLoopStart) = 'U'
		  BEGIN

			 UPDATE ct
			 SET
				ct.wGuid = tmp.wGuid,
				ct.wRollBackGuid = tmp.wRollBackGuid,
				ct.wStatus = tmp.wStatus,
				ct.wUpdBy = tmp.wUpdBy,
				ct.wUpdDt = @sUpdDt,
				ct.wAuthBy = tmp.wAuthBy
			 FROM [dbo].[eGroupMarkerSettle] ct
			 INNER JOIN #sDataSet_SetGroupMarkerSettle tmp ON ct.RowID = tmp.RowID AND tmp.wRowNum = @sLoopStart;

		  END;
		  --RollBack Flow
		  ELSE IF (SELECT RecordState FROM #sDataSet_SetGroupMarkerSettle WHERE wRowNum = @sLoopStart) = 'R'
		  BEGIN

			 UPDATE ct
			 SET
				ct.wStatus = 'T',
				ct.wRollBackGuid = tmp.wRollBackGuid,
				ct.wUpdBy = tmp.wUpdBy,
				ct.wUpdDt = @sUpdDt,
				ct.wAuthBy = tmp.wAuthBy
			 FROM [dbo].[eGroupMarkerSettle] ct
			 INNER JOIN #sDataSet_SetGroupMarkerSettle tmp ON tmp.wRowNum = @sLoopStart AND ct.RowID = tmp.RowID;

			 --Insert Back Record when RollBack----------------------------------------------------------------------
			 EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;

			 INSERT INTO [dbo].[eGroupMarkerSettle] (   RowID,
											    wCurDateTime,
											    wYearMth,
											    wLocationGrp,
											    wAgentCodeIn,
											    wCurrCode,
											    wRolling,
											    wWinLoss,
											    wTips,
											    wSettleAmount,
											    wCompSettleAmt,
											    wGrpSettleAmt,
											    wStatus,
											    wGuid,
											    wRollBackGuid,
											    wUpdBy,
											    wUpdDt,
											    wAuthBy
											)
			 SELECT
				@sRowID AS RowID,
				ct.wCurDateTime,
				ct.wYearMth,
				ct.wLocationGrp,
				ct.wAgentCodeIn,
				ct.wCurrCode,
				ct.wRolling,
				ct.wWinLoss,
				ct.wTips,
				ct.wSettleAmount,
				ct.wCompSettleAmt,
				ct.wGrpSettleAmt,
				'O' AS wStatus,
				'' AS wGuid,
				'' AS wRollBackGuid,
				ct.wUpdBy,
				@sUpdDt,
				NULL AS wAuthBy
			 FROM [dbo].[eGroupMarkerSettle] ct
			 INNER JOIN #sDataSet_SetGroupMarkerSettle tmp ON tmp.wRowNum = @sLoopStart AND ct.RowID = tmp.RowID;

			 --Insert Back Dtl----------------------------------------------
			 DECLARE @sXMLStr NVARCHAR(MAX) = '';

			 DECLARE @sReturnRowID_DTL TABLE (RowID BIGINT);

			 SET @sXMLStr = (	SELECT
							    0 AS RowID,
							    @sRowID AS wRefRID,
							    egmsd.wCompNo,
							    egmsd.wCageCodeIn,
							    egmsd.wCurrCode,
							    egmsd.wRolling,
							    egmsd.wWinLoss,
							    egmsd.wTips,
							    egmsd.wSettleAmount,
							    egmsd.wCompSettleAmt,
							    egmsd.wGrpSettleAmt,
							    egmsd.wExtGrpProfitRate,
							    'I' AS RecordState
							FROM dbo.eGroupMarkerSettleDtl egmsd
							INNER JOIN #sDataSet_SetGroupMarkerSettle tmp ON tmp.wRowNum = @sLoopStart AND egmsd.wRefRID = tmp.RowID
							FOR XML RAW('Record'), ROOT('DataSet')
						 );

			 --SELECT @sXMLStr

			 INSERT INTO @sReturnRowID_DTL
			 EXEC [spa].[SetGroupMarkerSettleDtl] @pXML = @sXMLStr, @pMainCompNo = @pMainCompNo, @pNonceToken = @pNonceToken, @pErrCode = @pErrCode OUTPUT, @pErrMsg = @pErrMsg OUTPUT;

			 IF @pErrCode != 0
			 BEGIN
				RAISERROR(@pErrMsg, 16, 1);
			 END;


		  ----------------------------------------------------------------
		  END;

		  SET @sLoopStart = @sLoopStart + 1;

	   END;


	   -- Return RowID affected
	   IF @pRtnTable = 'Y'
	   BEGIN
		  SELECT RunID = RunID, RowID = RowID FROM #sDataSet_SetGroupMarkerSettle;
	   END;

	   IF @sBeginTranCount = 0 AND @@trancount > 0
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

	   IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1)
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

    EXEC sp_xml_removedocument @sDocHandle;
END;

GO
