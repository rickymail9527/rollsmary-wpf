SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetSpecifyDinner] (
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
    DECLARE
	   @sThisTableName	VARCHAR(50) = 'eSpecifyDinner', -- For RowID
	   @sBeginTranCount INT		  = 0,
	   @sRecCount		INT		  = 0,
	   @sRuningIndex	INT		  = 1,
	   @sRowID		BIGINT	  = 0,
	   @sDocHandle		INT;

    DECLARE @sExistingDinnerCnt INT = 0;

    DECLARE @sReturnRowID TABLE (RowID BIGINT);

    --SELECT RowID from @sReturnRowID;     RETURN 

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

    --  mCurrency
    SELECT
	   wRowNum = ROW_NUMBER() OVER (ORDER BY RowID),
	   *
    INTO #sDataSet_SetSpecifyDinner
    FROM
	   OPENXML(@sDocHandle, 'DataSet/Record', 1)
	   WITH (	  RowID BIGINT,
			  wAgentCodeIn VARCHAR(14),
			  wTheme NVARCHAR(3000),
			  wRemark NVARCHAR(MAX),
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

	   WITH cteData AS
	   (
		  SELECT DISTINCT
			 ROW_NUMBER() OVER (PARTITION BY esd.wAgentCodeIn ORDER BY esd.wCurDateTime DESC, ect.wDateFrom DESC) AS RN,
			 esd.RowID,
			 esd.wTheme,
			 esd.wRemark,
			 esd.wAgentCodeIn,
			 ect.wContactStatus,
			 ect.RowID AS wRefRID,
			 ect.wUpdBy,
			 ect.wUpdDt
		  FROM dbo.eSpecifyDinner AS esd
		  INNER JOIN #sDataSet_SetSpecifyDinner AS sdsssd ON sdsssd.wAgentCodeIn = esd.wAgentCodeIn
		  LEFT JOIN CRM.dbo.eContactTranParticipant AS ectp ON ectp.wAgentCodeIn = esd.wAgentCodeIn
		  LEFT JOIN CRM.dbo.eContactTran AS ect ON ectp.wContactTranRid = ect.RowID
										   AND ect.wCategoryCd LIKE '%13%'
										   AND esd.wCurDateTime <= ect.wDateFrom
	   ),
		   cteTmpResult AS
	   (
		  SELECT
			 d.RowID,
			 d.wAgentCodeIn,
			 d.wTheme,
			 d.wRemark,
			 d.wContactStatus,
			 d.wRefRID,
			 d.wUpdBy,
			 d.wUpdDt
		  FROM cteData AS d
		  WHERE d.RN = 1
	   )
	   SELECT * INTO #sExistingDinner FROM cteTmpResult;

	   SELECT @sExistingDinnerCnt = COUNT(1)FROM #sExistingDinner AS sed;

	   IF @pActionType = 'I'
	   BEGIN
		  IF NOT EXISTS (SELECT 1 FROM #sExistingDinner AS sed WHERE ISNULL(sed.wContactStatus, '') = 'FINISHED')
			AND @sExistingDinnerCnt > 0
		  BEGIN
			 SET @pErrCode = 1;
			 RAISERROR('已有指定飯局', 16, 1);
		  END;

		  INSERT INTO dbo.eSpecifyDinner (	  wAgentCodeIn,
									  wTheme,
									  wRemark,
									  wStatus,
									  wCurDateTime,
									  wUpdBy,
									  wUpdDt
								   )
		  SELECT
			 -- Can use select dbo.fnGetAllFieldNameInTable('eSpecifyDinner','','Y','N','N','') to get below string
			 wAgentCodeIn,
			 wTheme,
			 wRemark,
			 'O' AS wStatus,
			 dbo.fnUTC8Now() AS wCurDateTime,
			 wUpdBy,
			 dbo.fnUTC8Now() AS wUpdDt
		  FROM #sDataSet_SetSpecifyDinner;

		  UPDATE sdsssd SET sdsssd.RowID = SCOPE_IDENTITY()FROM #sDataSet_SetSpecifyDinner AS sdsssd;
	   END;
	   ELSE IF @pActionType = 'U'
	   BEGIN
		  -- Comment field(s) not allow to update
		  -- For exmaple Here, wCashChip & wNNChip is not allowed to update
		  UPDATE dp
		  SET
			 -- Can use select dbo.fnGetAllFieldNameInTable('eSpecifyDinner','','N','N','Y','tmp') to get below string
			 wAgentCodeIn = tmp.wAgentCodeIn,
			 wTheme = tmp.wTheme,
			 wRemark = tmp.wRemark,
			 wStatus = tmp.wStatus,
			 wUpdBy = tmp.wUpdBy,
			 wUpdDt = dbo.fnUTC8Now()
		  FROM [dbo].[eSpecifyDinner] dp
		  INNER JOIN #sDataSet_SetSpecifyDinner tmp ON dp.RowID = tmp.RowID;
	   END;
	   ELSE IF @pActionType = 'D'
	   BEGIN
		  IF EXISTS (SELECT 1 FROM #sExistingDinner AS sed WHERE ISNULL(sed.wContactStatus, '') NOT IN ('', 'CANCELLED'))
		  BEGIN
			 SET @pErrCode = 1;
			 RAISERROR('指定飯局已有接觸', 16, 1);
		  END;

		  DELETE dp FROM [dbo].[eSpecifyDinner] dp INNER JOIN #sDataSet_SetSpecifyDinner tmp ON dp.RowID = tmp.RowID;
	   END;

	   IF @sBeginTranCount = 0
		 AND @@trancount > 0
	   BEGIN
		  COMMIT;
	   END;

	   -- Return RowID affected
	   SELECT RowID = RowID FROM #sDataSet_SetSpecifyDinner;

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

    EXEC sp_xml_removedocument @sDocHandle;

    IF OBJECT_ID('tempdb..#sDataSet_SetSpecifyDinner') IS NOT NULL
	   DROP TABLE #sDataSet_SetSpecifyDinner;
    IF OBJECT_ID('tempdb..#sExistingDinner') IS NOT NULL
	   DROP TABLE #sExistingDinner;

END;




GO
