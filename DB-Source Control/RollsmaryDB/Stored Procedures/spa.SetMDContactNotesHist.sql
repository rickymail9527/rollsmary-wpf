SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetMDContactNotesHist] (
/*
		版面:	場面管理->客戶接待確認->MD駐場接觸;MD原跟進接觸
		Remark:
		declare  @pErrMsg NVARCHAR(200) 
		exec  [spa].[SetMDContactNotesHist] N'<DataSet><Record wRollTranNo="10000000011038" wAgentType="AGENT" wFieldIdentity="" wAuthIdentity="AGENT" wContactRemark="" wOnSiteRemark="123123" wOnSiteContactBy="1000000124" wFollowBy="0" wUpdBy="1000000124" wUpdDt="2018-07-26T18:32:34.5013320" wIsValid="N" wMDAgentType="AGENT" RecordState="I"/></DataSet>',10,0,NULL,'Y',null,@pErrMsg  output
		select @pErrMsg
*/
    @pXML			  XML,
    @pMainCompNo	  INT,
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
	   @sThisTableName	VARCHAR(50) = 'eMDContactNotesHist',
	   @sBeginTranCount INT		  = 0,
	   @sDocHandle		INT,
	   @sRecCount		INT		  = 0,
	   @sRuningIndex	INT		  = 1,
	   @sRowID		BIGINT	  = 0,
	   @sNow			DATETIME2	  = dbo.fnUTC8Now();

    DECLARE
	   @sCustName	 NVARCHAR(50) = '',
	   @sAgentType NVARCHAR(50) = '',
	   @sSMSType varchar(50) = '';

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

    SELECT
	   wRowNum = ROW_NUMBER() OVER (ORDER BY RowID),
	   wSeqNo = 0,
	   *
    INTO #sDataSet_SetMDContactNotes
    FROM
	   OPENXML(@sDocHandle, 'DataSet/Record', 1)
	   WITH (	  RowID BIGINT,
	          wMDContactNotesRid BIGINT,
			  wRollTranNo VARCHAR(14),
			  wAgentType VARCHAR(15),
			  wFieldIdentity VARCHAR(15),
			  wContactRemark NVARCHAR(3800),
			  wOnSiteContactBy BIGINT,
			  wFollowBy BIGINT,
			  wFollowDt DATETIME2,
			  wUpdBy BIGINT,
			  wUpdDt DATETIME2,
			  wOnSiteRemark NVARCHAR(3800),
			  wAuthIdentity VARCHAR(15),
			  wIsValid CHAR(1),
			  wMDAgentType VARCHAR(15),
			  wFollowInputType VARCHAR(20),
			  wOnSiteContactInputType VARCHAR(20),
			  wIsValidGPS CHAR(1),
			  wRefRID BIGINT,
			  wRefTable VARCHAR(50),
			  wIsAbsent CHAR(1),
			  wAbsentRemark NVARCHAR(3800),
			  RecordState VARCHAR(1)
		   );

    BEGIN TRY
	   IF @sBeginTranCount = 0
	   BEGIN
		  BEGIN TRAN;
	   END;

	   IF EXISTS (SELECT 1 FROM #sDataSet_SetMDContactNotes WHERE RecordState = 'I')
	   BEGIN
	      DECLARE @sSeqNo INT;
		  
		  -- Set RowID by Sequence
		  UPDATE #sDataSet_SetMDContactNotes SET RowID = 0 WHERE RecordState = 'I';

		  SELECT @sRecCount = COUNT(*)FROM #sDataSet_SetMDContactNotes;

		  WHILE @sRuningIndex <= @sRecCount
		  BEGIN
			 IF EXISTS (SELECT 1 FROM #sDataSet_SetMDContactNotes WHERE RecordState = 'I' AND wRowNum = @sRuningIndex)
			 BEGIN
			    SELECT @sSeqNo = ISNULL(MAX(md.wSeqNo),0) + 1 FROM dbo.eMDContactNotesHist AS md
		        INNER JOIN #sDataSet_SetMDContactNotes AS data ON md.wRollTranNo = data.wRollTranNo AND data.wRowNum = @sRuningIndex;

				EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
				UPDATE #sDataSet_SetMDContactNotes SET RowID = @sRowID,wSeqNo = @sSeqNo  WHERE wRowNum = @sRuningIndex;
			 END;
			 SET @sRuningIndex = @sRuningIndex + 1;
		  END;

		  --DELETE md
		  --FROM dbo.eMDContactNotesHist AS md
		  --INNER JOIN #sDataSet_SetMDContactNotes AS data ON md.wRollTranNo = data.wRollTranNo;

		  INSERT INTO dbo.eMDContactNotesHist (   RowID,
		                               wMDContactNotesRid,
									   wRollTranNo,
									   wAgentType,
									   wFieldIdentity,
									   wContactRemark,
									   wOnSiteContactBy,
									   wFollowBy,
									   wFollowDt,
									   wUpdBy,
									   wUpdDt,
									   wOnSiteRemark,
									   wAuthIdentity,
									   wIsValid,
									   wMDAgentType,
									   wOnSiteContactDt,
									   wSeqNo,
									   wFollowInputType,
									   wOnSiteContactInputType,
									   wIsValidGPS,
									   wRefRID,
									   wRefTable,
									   wIsAbsent,
									   wAbsentRemark
								    )
		  SELECT
			 RowID,
			 wMDContactNotesRid,
			 wRollTranNo,
			 wAgentType,
			 wFieldIdentity,
			 ISNULL(wContactRemark, ''),
			 ISNULL(wOnSiteContactBy, 0),
			 ISNULL(wFollowBy, 0),
			 IIF(ISNULL(wFollowBy, 0) <> 0, IIF(ISNULL(wFollowDt, '') = '', @sNow, wFollowDt), NULL),
			 wUpdBy,
			 wUpdDt,
			 ISNULL(wOnSiteRemark, ''),
			 wAuthIdentity,
			 (CASE WHEN (ISNULL(wFollowBy, 0) = 0) THEN 'N' ELSE wIsValid END),
			 wMDAgentType,
			 IIF(ISNULL(wOnSiteContactBy, 0) <> 0,  @sNow, NULL),
			 wSeqNo,
			 wFollowInputType,
			 wOnSiteContactInputType,
			 ISNULL(wIsValidGPS,''),
			 wRefRID,
		     wRefTable,
			 ISNULL(wIsAbsent, 'N'),
			 ISNULL(wAbsentRemark, '')
		  FROM #sDataSet_SetMDContactNotes
		  WHERE RecordState = 'I';

	   END;

	   IF EXISTS (SELECT 1 FROM #sDataSet_SetMDContactNotes WHERE RecordState = 'U')
	   BEGIN
		  SELECT @sSeqNo = ISNULL(MAX(md.wSeqNo),0) FROM dbo.eMDContactNotesHist AS md;
		  UPDATE md
		  SET
			 --md.wRollTranNo = ds.wRollTranNo,
             --md.wMDContactNotesRid = ds.wMDContactNotesRid,
			 md.wAgentType = ds.wAgentType,
			 md.wFieldIdentity = ds.wFieldIdentity,
			 md.wContactRemark = ISNULL(ds.wContactRemark, md.wContactRemark),
			 md.wOnSiteContactBy = ISNULL(ds.wOnSiteContactBy, md.wOnSiteContactBy),
			 md.wFollowBy = ISNULL(ds.wFollowBy, md.wFollowBy),
			 md.wFollowDt = IIF(ISNULL(md.wFollowDt,'') = '', (IIF(ISNULL(ds.wFollowBy, 0) <> 0,@sNow, NULL)),md.wFollowDt),
			 md.wUpdBy = ds.wUpdBy,
			 md.wUpdDt = ds.wUpdDt,
			 md.wOnSiteRemark = ISNULL(ds.wOnSiteRemark, md.wOnSiteRemark),
			 md.wAuthIdentity = ds.wAuthIdentity,
			 md.wIsValid = IIF(md.wIsValid = 'Y', 'Y', (CASE WHEN (ISNULL(ds.wFollowBy, 0) = 0) THEN 'N' ELSE ds.wIsValid END)),
			 md.wMDAgentType = ds.wMDAgentType,
			 md.wOnSiteContactDt = IIF(ISNULL(md.wOnSiteContactBy,'') = '', (IIF(ISNULL(ds.wOnSiteContactBy, 0) <> 0,@sNow, NULL)),md.wOnSiteContactDt),
			 md.wFollowInputType = ds.wFollowInputType,
		     md.wOnSiteContactInputType = ds.wOnSiteContactInputType,
			 md.wIsValidGPS = ISNULL(ds.wIsValidGPS,''),
			 md.wIsAbsent = ISNULL(ds.wIsAbsent, md.wIsAbsent),
		     md.wAbsentRemark = ISNULL(ds.wAbsentRemark, md.wAbsentRemark)
		  FROM dbo.eMDContactNotesHist AS md
		  INNER JOIN #sDataSet_SetMDContactNotes AS ds ON ds.RowID = md.wMDContactNotesRid
		  WHERE md.wSeqNo = @sSeqNo AND ds.RecordState = 'U';
	   END;

	   IF EXISTS (SELECT 1 FROM #sDataSet_SetMDContactNotes WHERE RecordState = 'D')
	   BEGIN
		  --;THROW 70002, 'Deleted operation is not allowed', 1;
		  SET @pErrCode = 1;
		  RAISERROR('Deleted operation is not allowed', 16, 1);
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
		  SELECT RowID FROM #sDataSet_SetMDContactNotes;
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
		  THROW;

    END CATCH;

    EXEC sp_xml_removedocument @sDocHandle;
    IF OBJECT_ID('tempdb..#sDataSet_SetMDContactNotes') IS NOT NULL
	   DROP TABLE #sDataSet_SetMDContactNotes;
END;



GO
