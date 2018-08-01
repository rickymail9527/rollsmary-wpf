SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[SUNMD_EditActivity] (
    /*
		SUN MD 1.6 EditActivity

		EXEC [apiSet].[SUNMD_EditActivity]
	*/
    @pXML AS  XML,
    @pErrCode INT		   = 0 OUTPUT,
    @pErrMsg  NVARCHAR(200) = '' OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

    DECLARE
	   @sBeginTranCount	  INT	  = 0,
	   @sDocHandle		  INT,
	   @sRecCount		  INT	  = 0,
	   @sRuningIndex	  INT	  = 1,
	   @sRowID		  BIGINT	  = 0,
	   @sNow			  DATETIME2 = dbo.fnUTC8Now(),
	   @pRtnActivitiesRid BIGINT	  = 0,
	   @pRtnTripRid	  BIGINT	  = 0,
	   @pRtnTripDtlRid	  BIGINT	  = 0;

    DECLARE @sRtn TABLE (RowID BIGINT);

    --SELECT RowID FROM @sRtn AS sr; RETURN;

    SELECT @pErrCode = 0, @pErrMsg = '';

    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

    SELECT
	   wRowNum = ROW_NUMBER() OVER (ORDER BY RowID),
	   *
    INTO #sDataSet_SetTrip
    FROM
	   OPENXML(@sDocHandle, 'DataSet/Record', 1)
	   WITH (	  RowID BIGINT,
			  wReminder CHAR(1),
			  wReminderDt DATETIME2,
			  wTripRid BIGINT,
			  wUsrRid BIGINT
		   );

    BEGIN TRY
	   IF @sBeginTranCount = 0
	   BEGIN
		  BEGIN TRAN;
	   END;

	   --SET @pXML = (   SELECT TOP 1
	   --	   eaa.RowID,
	   --	   eaa.wAgentCodeIn,
	   --	   eaa.wLocationGrp,
	   --	   eaa.wFromType,
	   --	   eaa.wTableName,
	   --	   eaa.wTableRid,
	   --	   eaa.wStartDateTime,
	   --	   eaa.wEndDateTime,
	   --	   eaa.wStatus,
	   --	   eaa.wCreateDateTime,
	   --	   eaa.wCreateBy,
	   --	   eaa.wCreateSrc,
	   --	   wUpdBy = ISNULL(mu.RowID, 1000000000),
	   --	   wUpdDt = @sNow,
	   --	   eaa.wExpCategory,
	   --	   eaa.wWholeDay,
	   --	   sdsst.wReminder,
	   --	   sdsst.wReminderDt,
	   --	   RecordState = 'U'
	   --    FROM eAgentActivities AS eaa
	   --    INNER JOIN #sDataSet_SetTrip AS sdsst ON sdsst.RowID = eaa.RowID
	   --    LEFT JOIN mUsr AS mu ON mu.wUsrId = sdsst.wUsrId
	   --    FOR XML RAW('Record'), ROOT('DataSet')
	   --);

	   --EXEC spa.SetAgentActivities
	   --@pXML = @pXML,			  -- xml
	   --@pMainCompNo = NULL,		  -- int
	   --@pTestMode = 0,			  -- int
	   --@pNonceToken = '',		  -- varchar(64)
	   --@pReturnResultSet = 'N',	  -- char(1)
	   --@pErrCode = @pErrCode OUTPUT, -- int
	   --@pErrMsg = @pErrMsg OUTPUT; -- nvarchar(200)

	   SET @pXML = (   SELECT TOP 1
					   eaa.RowID,
					   eaa.wAgentCodeIn,
					   eaa.wLocationGrp,
					   eaa.wFromType,
					   sdsst.wTripRid,
					   eaa.wTableName,
					   eaa.wTableRid,
					   eaa.wStartDateTime,
					   eaa.wEndDateTime,
					   eaa.wStatus,
					   eaa.wCreateDateTime,
					   eaa.wCreateBy,
					   eaa.wCreateSrc,
					   wUpdBy = ISNULL(sdsst.wUsrRid,1000000000) ,
					   wUpdDt = @sNow,
					   eaa.wExpCategory,
					   eaa.wWholeDay,
					   sdsst.wReminder,
					   sdsst.wReminderDt,
					   RecordState = 'U'
				    FROM eAgentActivities AS eaa
				    INNER JOIN #sDataSet_SetTrip AS sdsst ON sdsst.RowID = eaa.RowID
				    --LEFT JOIN mUsr AS mu ON mu.wUsrId = sdsst.wUsrId
				    FOR XML RAW('Record'), ROOT('DataSet')
				);

	   EXEC spa.SetProcessTripActionFlow
		  @pXML = @pXML,							-- xml
		  @pMainCompNo = NULL,						-- int
		  @pTestMode = 0,							-- int
		  @pNonceToken = '',						-- varchar(64)
		  @pReturnResultSet = 'N',					-- char(1)
		  @pRtnActivitiesRid = @pRtnActivitiesRid OUTPUT, -- bigint
		  @pRtnTripRid = @pRtnTripRid OUTPUT,			-- bigint
		  @pRtnTripDtlRid = @pRtnTripDtlRid OUTPUT,		-- bigint
		  @pErrCode = @pErrCode OUTPUT,				-- int
		  @pErrMsg = @pErrMsg OUTPUT; -- nvarchar(200)   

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

	   PRINT (@sCatchErrorMessage);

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
	   EXEC spa.WriteErrorLog 0, 0, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
    END CATCH;

    EXEC sp_xml_removedocument @sDocHandle;

END;



GO
