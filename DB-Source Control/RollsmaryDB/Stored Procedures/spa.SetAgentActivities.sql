SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetAgentActivities] (
    /*
			DECLARE @xml XML, @pErrMsg nvarchar(200),@pFlowGuid      UNIQUEIDENTIFIER = NEWID();
	SET @xml = CONVERT(XML,N'<DataSet><Record RowID="10000000010003" wAgentCodeIn="1000010181" wFromType="CRM" wLocationGrp="" wTableName="eBooking" wTableRid="10000000003681" wStartDateTime="2017-08-28T00:00:00" 
	wEndDateTime="2017-09-29T00:00:00" wStatus="A" wCreateDateTime="2017-10-25T09:30:00" wCreateBy="1" wCreateSrc="demo" wUpdBy="1" wUpdDt="2017-08-28T10:00:00" RecordState="U"/></DataSet>')
		EXEC [spa].[SetAgentActivities] @xml,10,@pFlowGuid ,0,'','N','',@pErrMsg output
	SELECT @pErrMsg

		SELECT COUNT(*) FROM [dbo].[eAgentActivities]
		DECLARE @xml XML, @pErrMsg nvarchar(200),@pFlowGuid      UNIQUEIDENTIFIER = NEWID();
	SET @xml = CONVERT(XML,N'<DataSet><Record RowID="0" wAgentCodeIn="1000010181" wLocationGrp="mac01" wFromType="CRM" wTableName="eBooking" wTableRid="10000000003681" wStartDateTime="2017-08-31" wEndDateTime="2017-09-07" 
					wStatus="A"   wCreateSrc="demo"  wUpdBy="1" wUpdDt="2017-8-28 10:00" RecordState="I" wExpCategory=""/></DataSet>')
	EXEC [spa].[SetAgentActivities] @xml,10,@pFlowGuid,0 ,'','N','',@pErrMsg output
	SELECT @pErrMsg
	SELECT COUNT(*) FROM [dbo].[eAgentActivities]
	*/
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
	   @sThisTableName	VARCHAR(50) = 'eAgentActivities',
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
    INTO #sDataSet_SetAgentActivities
    FROM
	   OPENXML(@sDocHandle, 'DataSet/Record', 1)
	   WITH (	  RowID BIGINT,
			  wAgentCodeIn VARCHAR(14),
			  wLocationGrp VARCHAR(15),
			  wFromType VARCHAR(10),
			  wTableName VARCHAR(30),
			  wTableRid BIGINT,
			  wStartDateTime DATETIME2,
			  wEndDateTime DATETIME2,
			  wStatus CHAR(1),
			  wCreateDateTime DATETIME2,
			  wCreateBy BIGINT,
			  wCreateSrc NVARCHAR(100),
			  wUpdBy BIGINT,
			  wUpdDt DATETIME2,
			  wExpCategory NVARCHAR(20),
			  wWholeDay CHAR(1),
			  wReminder CHAR(1),
			  wReminderDt DATETIME2,
			  RecordState VARCHAR(1)
		   );
    BEGIN TRY
	   IF @sBeginTranCount = 0
	   BEGIN
		  BEGIN TRAN;
	   END;

	   --SELECT * from   #sDataSet_SetAgentActivities
	   	EXEC [util].[WriteFlowLog] @pFlowGuid, @pXML, '[spa].[SetAgentActivities]';

	   IF EXISTS (SELECT 1 FROM #sDataSet_SetAgentActivities WHERE RecordState = 'I')
	   BEGIN
		  --PRINT ('1.1 EXIST');
		  -- Set RowID by Sequence
		  UPDATE #sDataSet_SetAgentActivities SET RowID = 0 WHERE RecordState = 'I';

		  SELECT @sRecCount = COUNT(*)FROM #sDataSet_SetAgentActivities;

		  WHILE @sRuningIndex <= @sRecCount
		  BEGIN
			 IF EXISTS (SELECT 1 FROM #sDataSet_SetAgentActivities WHERE RecordState = 'I' AND wRowNum = @sRuningIndex)
			 BEGIN
				EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
				UPDATE #sDataSet_SetAgentActivities SET RowID = @sRowID WHERE wRowNum = @sRuningIndex;
			 END;
			 SET @sRuningIndex = @sRuningIndex + 1;
		  END;

		  INSERT INTO dbo.eAgentActivities (   RowID,
									    wAgentCodeIn,
									    wLocationGrp,
									    wFromType,
									    wTableName,
									    wTableRid,
									    wStartDateTime,
									    wEndDateTime,
									    wStatus,
									    wCreateDateTime,
									    wCreateBy,
									    wCreateSrc,
									    wUpdBy,
									    wUpdDt,
									    wExpCategory,
									    wWholeDay,
									    wReminder,
									    wReminderDt
									)
		  SELECT
			 RowID,
			 wAgentCodeIn,
			 wLocationGrp,
			 wFromType,
			 wTableName,
			 wTableRid,
			 wStartDateTime,
			 wEndDateTime,
			 wStatus,
			 ISNULL(wCreateDateTime,@sNow),
			 ISNULL(wCreateBy,wUpdBy),
			 wCreateSrc,
			 wUpdBy,
			 @sNow,
			 ISNULL(wExpCategory,''),
			 ISNULL(wWholeDay,0),
			 ISNULL(wReminder,''),
			 wReminderDt
		  FROM #sDataSet_SetAgentActivities
		  WHERE RecordState = 'I';
	   END;

	   IF EXISTS (SELECT 1 FROM #sDataSet_SetAgentActivities WHERE RecordState = 'U')
	   BEGIN
		  UPDATE aa_t
		  SET
			 wAgentCodeIn = tmp.wAgentCodeIn,
			 wLocationGrp = tmp.wLocationGrp,
			 wFromType = tmp.wFromType,
			 wTableName = tmp.wTableName,
			 wTableRid = tmp.wTableRid,
			 wStartDateTime = tmp.wStartDateTime,
			 wEndDateTime = tmp.wEndDateTime,
			 wStatus = tmp.wStatus,
			 wCreateDateTime = tmp.wCreateDateTime,
			 --wCreateBy = tmp.wCreateBy,
			 wCreateSrc = tmp.wCreateSrc,
			 wUpdBy = tmp.wUpdBy,
			 wUpdDt = @sNow,
			 wExpCategory = tmp.wExpCategory,
			 wWholeDay = tmp.wWholeDay,
			 wReminder = tmp.wReminder,
			 wReminderDt = tmp.wReminderDt
		  FROM dbo.eAgentActivities aa_t
		  INNER JOIN #sDataSet_SetAgentActivities tmp ON aa_t.RowID = tmp.RowID
		  WHERE tmp.RecordState = 'U';
	   END;

	   IF EXISTS (SELECT 1 FROM #sDataSet_SetAgentActivities WHERE RecordState = 'D')
	   BEGIN
		  --;THROW 70002, 'Deleted operation is not allowed', 1;
		  UPDATE aa_t
		  SET wStatus = 'T'
		  FROM dbo.eAgentActivities aa_t
		  INNER JOIN #sDataSet_SetAgentActivities tmp ON aa_t.RowID = tmp.RowID
		  WHERE tmp.RecordState = 'D';
	   END;

	   IF @sBeginTranCount = 0
		 AND @@trancount > 0
	   BEGIN
		  COMMIT;
	   END;

	   IF @pReturnResultSet = 'Y'
	   BEGIN
		  SELECT RowID FROM #sDataSet_SetAgentActivities;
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
	   BEGIN
		  -- transaction created within this sp
		  if   (   @xstate = 1
			    OR @xstate = -1
			)
		  BEGIN
			 ROLLBACK;
		  END

				 -- Write Log
		   EXEC spa.WriteErrorLog
			  @pMainCompNo,
			  @pMainCompNo,
			  @sProcedureName,
			  @pErrMsg,
			  @sRtnCodeLog OUTPUT,
			  @sErrMessageLog OUTPUT;
	   END
	   ELSE
	   BEGIN
		   RAISERROR(@pErrMsg, 16, 1);
	   END


	
    END CATCH;

    EXEC sp_xml_removedocument @sDocHandle;

    IF OBJECT_ID('tempdb..#sDataSet_SetAgentActivities') IS NOT NULL
	   DROP TABLE #sDataSet_SetAgentActivities;
END;

GO
