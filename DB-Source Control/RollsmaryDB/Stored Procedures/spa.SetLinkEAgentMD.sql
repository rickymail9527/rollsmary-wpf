SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetLinkEAgentMD] (
    @pAgentCodeIn VARCHAR(14)	  = '',
    @pIDNo	   VARCHAR(50)	  = '',
    @pMainCompNo  INT,
    @pTryRun	   VARCHAR(1)	  = 'Y',
    @pErrCode	   INT		  = 0 OUTPUT,
    @pErrMsg	   NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;

    --SELECT * FROM dbo.eAgentMD AS eam WHERE 1 = 0;
    --RETURN;

    DECLARE
	   @sThisTableName	VARCHAR(50) = 'eAgentMD', -- For RowID
	   @sBeginTranCount INT		  = 0,
	   @sRecCount		INT		  = 0,
	   @sRuningIndex	INT		  = 1,
	   @sRowID		BIGINT	  = 0,
	   @sDocHandle		INT,
	   @sRefNo		VARCHAR(30) = '';

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

    SELECT *
    INTO #sAgentMD
    FROM dbo.eAgentMD AS eam
    WHERE eam.wIDNo = @pIDNo
		AND ISNULL(@pIDNo, '') <> ''
		AND eam.wStatus <> 'D'
		AND ISNULL(eam.wAgentCodeIn, '') = '';

    BEGIN TRY
	   -- Try to make the transaction scope as small as possible to reduce locking

	   IF @sBeginTranCount = 0
	   BEGIN
		  BEGIN TRAN;
	   END;

	   IF (@pTryRun = 'N')
	   BEGIN
		  IF (SELECT COUNT(1)FROM #sAgentMD AS sam) = 0
		  BEGIN
			 SET @pErrCode = 1002;
			 SET @pErrMsg = N'沒有相關紀錄';

			 RAISERROR(@pErrMsg, 16, 1);
		  END;
		  ELSE IF EXISTS (SELECT 1 FROM #sAgentMD AS sam WHERE sam.wStatus = 'P')
		  BEGIN
			 SET @pErrCode = 1003;
			 SET @pErrMsg = N'已有未批核紀錄';

			 RAISERROR(@pErrMsg, 16, 1);
		  END;

		  IF EXISTS (SELECT 1 FROM dbo.eAgentMD AS eam WHERE eam.wAgentCodeIn = @pAgentCodeIn AND eam.wStatus <> 'D')
		  BEGIN
			 SET @pErrCode = 1001;
			 SET @pErrMsg = N'已有紀錄';

			 RAISERROR(@pErrMsg, 16, 1);
		  END;

		  UPDATE eam
		  SET
			 eam.wRefNo = CONCAT(@pAgentCodeIn, '-', CAST(eam.wEditCount AS VARCHAR(10))),
			 eam.wAgentCodeIn = @pAgentCodeIn
		  FROM dbo.eAgentMD AS eam
		  WHERE eam.wIDNo = @pIDNo
			   AND eam.wStatus <> 'D';
	   END;
	   ELSE
	   BEGIN
		  IF (SELECT COUNT(1)FROM #sAgentMD AS sam) = 0
		  BEGIN
			 SET @pErrCode = 1002;
			 SET @pErrMsg = N'沒有相關紀錄';

			 RAISERROR(@pErrMsg, 16, 1);
		  END;
	   END;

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
	   --EXEC spa.WriteErrorLog
		  --@pMainCompNo,
		  --@pMainCompNo,
		  --@sProcedureName,
		  --@pErrMsg,
		  --@sRtnCodeLog OUTPUT,
		  --@sErrMessageLog OUTPUT;
    END CATCH;

    IF OBJECT_ID('tempdb..#sAgentMD') IS NOT NULL
	   DROP TABLE #sAgentMD;
END;


GO
