SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[SUNMD_SetAppointDinner] (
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
	   @sBeginTranCount INT		  = 0,
	   @sDocHandle		INT;

    DECLARE @sReturnRowID TABLE (RowID BIGINT);

    --SELECT RowID from @sReturnRowID
    --RETURN 

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

    --  mCurrency
    SELECT
	   wRowNum = ROW_NUMBER() OVER (ORDER BY RowID),
	   *
    INTO #sDataSet_SUNMD_SetAppointDinner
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

	   SET @pXML = (   SELECT
					   0 AS RowID,
					   sdsssd.wAgentCodeIn,
					   sdsssd.wTheme,
					   sdsssd.wRemark,
					   'O' AS wStatus,
					   sdsssd.wUpdBy,
					   dbo.fnUTC8Now() AS wUpdDt
				    FROM #sDataSet_SUNMD_SetAppointDinner AS sdsssd
				    FOR XML RAW('Record'), ROOT('DataSet')
				);

	   EXEC spa.SetSpecifyDinner
		  @pXML = @pXML,			  -- xml
		  @pActionType = 'I',		  -- char(1)
		  @pMainCompNo = @pMainCompNo,  -- int
		  @pNonceToken = '',		  -- varchar(64)
		  @pErrCode = @pErrCode OUTPUT, -- int
		  @pErrMsg = @pErrMsg OUTPUT; -- nvarchar(200)

	   IF @pErrCode > 0
	   BEGIN
		  RAISERROR(@pErrMsg, 16, 1);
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
	   EXEC spa.WriteErrorLog
		  @pMainCompNo,
		  @pMainCompNo,
		  @sProcedureName,
		  @pErrMsg,
		  @sRtnCodeLog OUTPUT,
		  @sErrMessageLog OUTPUT;
    END CATCH;

    EXEC sp_xml_removedocument @sDocHandle;

    IF OBJECT_ID('tempdb..#sDataSet_SUNMD_SetAppointDinner') IS NOT NULL
	   DROP TABLE #sDataSet_SUNMD_SetAppointDinner;
END;

GO
