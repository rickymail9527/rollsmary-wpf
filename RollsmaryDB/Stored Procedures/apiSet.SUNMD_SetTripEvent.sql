SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[SUNMD_SetTripEvent] (
    /*
		SUN MD 1.5 SetTripEvent

		EXEC [apiSet].[SUNMD_SetTripEvent]  N'<DataSet><Record RowID="0" wAgentCodeIn="4000029818" wWholeDay="Y" wStartDateTime="2018-01-11 10:04:03.527967" wEndDateTime="2018-01-10 10:04:03.528967" wActivityTitle="Test" wRemark="備註" wActivityLocation="macau" wReminder="Y" wReminderDt="2018-01-10 10:04:03.528967" wTripRid="0" wExpCategory="" wStatus="A" wRegionCD="MFM"/></DataSet>',null,null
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
	   @sBeginTranCount INT		 = 0,
	   @sDocHandle		INT,
	   @sRecCount		INT		 = 0,
	   @sRuningIndex	INT		 = 1,
	   @sRowID		BIGINT	 = 0,
	   @sNow			DATETIME2	 = dbo.fnUTC8Now(),
	   @sRecordState	VARCHAR(1) = 'I';

    DECLARE
	   @pRtnActivitiesRid	 BIGINT = 0,
	   @pRtnTripRid		 BIGINT = 0,
	   @pRtnTripDtlRid		 BIGINT = 0,
	   @sCustomActivityXML AS XML,
	   @sAgentAvtivityXML AS	 XML;

    DECLARE @sTripCustomActivityRtn TABLE (RowID BIGINT);
    DECLARE @sAgentActivityRtn TABLE (RowID BIGINT);

    --SELECT RowID FROM @sAgentActivityRtn AS saar; RETURN;

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

    EXEC sys.sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

    SELECT
	   wRowNum = ROW_NUMBER() OVER (ORDER BY RowID),
	   *
    INTO #sDataSet_SUNMD_SetTripEvent
    FROM
	   OPENXML(@sDocHandle, 'DataSet/Record', 1)
	   WITH (	  RowID BIGINT,
			  wAgentCodeIn VARCHAR(14),
			  wActivityTitle NVARCHAR(50),
			  wActivityLocation NVARCHAR(50),
			  wStartDateTime DATETIME2,
			  wEndDateTime DATETIME2,
			  wRemark NVARCHAR(200),
			  wRegionCD VARCHAR(5),		--20180110 R#42308 OP#15731 修改API (API SUNMD API 更新, 由於 eTripCustomActivity 加新欄位 wRegion) 
			  --wUsrId VARCHAR(15),
			  wUsrRid BIGINT,  --OP#15450
			  wTripRid BIGINT,
			  wExpCategory NVARCHAR(20),
			  wWholeDay CHAR(1),
			  wReminder CHAR(1),
			  wReminderDt DATETIME2,
			  wStatus CHAR(1)
		   );

    BEGIN TRY
	   IF @sBeginTranCount = 0
	   BEGIN
		  BEGIN TRAN;
	   END;

	   SET @sCustomActivityXML = (   SELECT
								  RowID = ISNULL(sdsstd.RowID, 0),
								  sdsstd.wActivityTitle,
								  sdsstd.wActivityLocation,
								  wStatus = 'A',
								  wUpdBy = ISNULL(sdsstd.wUsrRid, 1000000000),
								  wUpdDt = @sNow,
								  sdsstd.wRemark,
								  sdsstd.wRegionCD,		-- R#42308 OP#15731 修改API (API SUNMD API 更新, 由於 eTripCustomActivity 加新欄位 wRegion)
								  RecordState = CASE sdsstd.wStatus WHEN 'T' THEN 'D' ELSE CASE WHEN ISNULL(etca.RowID, 0) = 0 THEN 'I' ELSE 'U' END END
							   FROM #sDataSet_SUNMD_SetTripEvent AS sdsstd
							   LEFT JOIN dbo.eTripCustomActivity AS etca ON etca.RowID = sdsstd.RowID
							  -- LEFT JOIN dbo.mUsr AS mu ON mu.wUsrId = sdsstd.wUsrId  --OP#15450 參考V2的[apiSet].[SUNMD_SetTrip]
							   FOR XML RAW('Record'), ROOT('DataSet')
						    );

	   --SELECT @sCustomActivityXML;

	   INSERT INTO @sTripCustomActivityRtn
	   EXEC spa.SetTripCustomActivity @pXML = @sCustomActivityXML, -- xml
	   @pMainCompNo = NULL, -- int
	   @pTestMode = 0, -- int
	   @pNonceToken = '', -- varchar(64)
	   @pReturnResultSet = 'Y', -- char(1)
	   @pErrCode = @pErrCode OUTPUT, -- int
	   @pErrMsg = @pErrMsg OUTPUT; -- nvarchar(200)

	   --SELECT * FROM @sTripCustomActivityRtn AS stcar; RETURN;

	   SET @sAgentAvtivityXML = (	  SELECT TOP 1
								 RowID = 0,
								 sdsstd.wAgentCodeIn,
								 wLocationGrp = ISNULL(lu.wTitle,'mac01'),
								 wFromType = 'MARY',
								 wTripRid = ISNULL(sdsstd.wTripRid, 0),
								 wTableName = 'eTripCustomActivity',
								 wTableRid = car.RowID,
								 sdsstd.wStartDateTime,
								 sdsstd.wEndDateTime,
								 wCreateDateTime = @sNow,
								 wCreateBy = ISNULL(sdsstd.wUsrRid, 1000000000),
								 wCreateSrc = 'apiSet.SUNMD_SetTripEvent',
								 wUpdBy = ISNULL(sdsstd.wUsrRid, 1000000000),
								 wUpdDt = @sNow,
								 sdsstd.wExpCategory,
								 sdsstd.wWholeDay,
								 sdsstd.wReminder,
								 sdsstd.wReminderDt,
								 sdsstd.wStatus,
								 RecordState = @sRecordState
							  FROM #sDataSet_SUNMD_SetTripEvent AS sdsstd
							  LEFT JOIN @sTripCustomActivityRtn AS car ON 1 = 1
							  --LEFT JOIN dbo.mUsr AS mu ON mu.wUsrId = sdsstd.wUsrId --OP#15450 參考V2的[apiSet].[SUNMD_SetTrip]
							  LEFT JOIN dbo.mLookUp lu ON lu.wType = 'CRM_REGION_MAP' AND lu.wActive = 'Y' AND lu.wCode = sdsstd.wRegionCD --2018-03-30 OP#17635
							  FOR XML RAW('Record'), ROOT('DataSet')
						   );

	   EXEC spa.SetProcessTripActionFlow
		  @pXML = @sAgentAvtivityXML,							-- xml
		  @pMainCompNo = NULL,							-- int
		  @pTestMode = 0,							-- int
		  @pNonceToken = '',						-- varchar(64)
		  @pReturnResultSet = 'N',					-- char(1)
		  @pRtnActivitiesRid = @pRtnActivitiesRid OUTPUT, -- bigint
		  @pRtnTripRid = @pRtnTripRid OUTPUT,			-- bigint
		  @pRtnTripDtlRid = @pRtnTripDtlRid OUTPUT,		-- bigint
		  @pErrCode = @pErrCode OUTPUT,				-- int
		  @pErrMsg = @pErrMsg OUTPUT; -- nvarchar(200)

	   SELECT stcar.RowID AS RowID FROM @sTripCustomActivityRtn AS stcar;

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

    EXEC sys.sp_xml_removedocument @sDocHandle;

END;
GO
