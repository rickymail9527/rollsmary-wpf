SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
    場面 > 賭場上下數佔成設定
*/
CREATE PROCEDURE [spa].[SetCompWinLossTranRatio] (
    @pXML		  XML,
    @pActionType CHAR(1), -- I/U/D
    @pMainCompNo INT,
    @pNonceToken VARCHAR(64),
    @pErrCode	  INT		 = 0 OUTPUT,
    @pErrMsg	  NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;
    --DECLARE @dbml AS TABLE (RowID BIGINT);
    --SELECT * FROM @dbml;
    --RETURN;

    DECLARE
	   @sThisTableName	VARCHAR(50) = 'eCompWinLossTranRatio', -- For RowID
	   @sBeginTranCount INT		  = 0,
	   @sRecCount		INT		  = 0,
	   @sRuningIndex	INT		  = 1,
	   @sRowID		BIGINT	  = 0,
	   @sDocHandle		INT;

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

    EXEC sys.sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

    -- Example: eChipTran
    SELECT
	   wRowNum = ROW_NUMBER() OVER (ORDER BY RowID),
	   *
    INTO #sDataSet_CompWinLossTranRatio
    FROM
	   OPENXML(@sDocHandle, 'DataSet/Record', 1)
	   WITH (	  RowID BIGINT,
			  wType VARCHAR(50),
			  wCode VARCHAR(50),
			  wRatio NUMERIC(18,2),
			  wYearMth VARCHAR(6),
			  wStatus CHAR(1),
			  wUpdBy BIGINT,
			  wUpdDt DATETIME2
		   );

    -- better don't put everything within try, for example
    -- getting mSysTable value
    -- getting currency, period, mCompany ...

    BEGIN TRY
	   -- Try to make the transaction scope as small as possible to reduce locking

	   IF @sBeginTranCount = 0
	   BEGIN
		  BEGIN TRAN;
	   END;

	   IF @pActionType = 'I'
	   BEGIN
		  -- Set RowID by Sequence
		  UPDATE #sDataSet_CompWinLossTranRatio SET RowID = 0;
		  SELECT @sRecCount = COUNT(*)FROM #sDataSet_CompWinLossTranRatio;
		  WHILE @sRuningIndex <= @sRecCount
		  BEGIN
			 EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;

			 UPDATE #sDataSet_CompWinLossTranRatio SET RowID = @sRowID WHERE wRowNum = @sRuningIndex;
			 SET @sRuningIndex = @sRuningIndex + 1;
		  END;

		  -- MAIN Logic here, example here is inserting dataset to eChipTran
		  INSERT INTO dbo.eCompWinLossTranRatio (   RowID,
										    wType,
										    wCode,
										    wRatio,
										    wYearMth,
										    wStatus,
										    wUpdBy,
										    wUpdDt
										)
		  SELECT
			 -- Can use dbo.fnGetAllFieldNameInTable('eChipTran','','N','N','N','') to get below string
			 -- Select  dbo.fnGetAllFieldNameInTable ('eCompWinLossTranRatio','','Y','N','N','')
			 RowID,
			 wType,
			 wCode,
			 wRatio,
			 wYearMth,
			 'A' AS wStatus,
			 wUpdBy,
			 wUpdDt
		  FROM #sDataSet_CompWinLossTranRatio;
	   END;
	   ELSE IF @pActionType = 'U'
	   BEGIN
		  -- Comment field(s) not allow to update
		  -- For exmaple Here, wCashChip & wNNChip is not allowed to update
		  UPDATE ecwltr
		  SET
			 -- Can use select dbo.fnGetAllFieldNameInTable('eCompWinLossTranRatio','','N','N','Y','tmp') to get below string
			 wType = tmp.wType,
			 wCode = tmp.wCode,
			 wRatio = tmp.wRatio,
			 wYearMth = tmp.wYearMth,
			 wUpdBy = tmp.wUpdBy,
			 wUpdDt = tmp.wUpdDt
		  FROM dbo.eCompWinLossTranRatio AS ecwltr
		  INNER JOIN #sDataSet_CompWinLossTranRatio tmp ON ecwltr.RowID = tmp.RowID;
	   END;
	   ELSE IF @pActionType = 'D'
	   BEGIN
		  UPDATE ecwltr
		  SET
			 -- Can use select dbo.fnGetAllFieldNameInTable('eCompWinLossTranRatio','','N','N','Y','tmp') to get below string
			 wStatus = 'T',
			 wUpdBy = tmp.wUpdBy,
			 wUpdDt = tmp.wUpdDt
		  FROM dbo.eCompWinLossTranRatio AS ecwltr
		  INNER JOIN #sDataSet_CompWinLossTranRatio tmp ON ecwltr.RowID = tmp.RowID;
	   END;

	   -- Return RowID affected
	   SELECT RowID = RowID FROM #sDataSet_CompWinLossTranRatio;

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

    EXEC sys.sp_xml_removedocument @sDocHandle;
END;
GO
