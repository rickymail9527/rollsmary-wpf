SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetMDContactNotes] (
    /*
		版面:	場面管理->客戶接待確認->MD駐場接觸;MD原跟進接觸
		Remark:
		declare  @pErrMsg NVARCHAR(200) 
		--exec  [spa].[SetMDContactNotes] N'<DataSet><Record RowID="10000000010020" wPlaceNotifyTranRid="10000000010202" wRollTranNo="" wRollTranRID="10000000010509" wCName="林柏晟" wEName="LIN PO-CHEN" wAgentCode_Display="(ZU) 208組 888D" wAgentType="AGENT" wFieldIdentity="AGENT" wCompNo="10" wType="P" wAgentCodeIn="1600031718" wInDateTime="2017-01-24 09:33:42.863000" wDescrption="" wAmount="240000.0000" wCurDateTime="2017-01-24 09:33:42.863000" wTravelPeriodFromDt="2017-01-24 09:33:42.863000" wTravelPeriodToDt="2017-02-24 09:33:42.863000" wCreateBy="100000010010" wCreateCName="lego" wUpdDt="2017-01-24 09:33:42.863000" wConfirmBy="0" wContactRemark="" wOnSiteContactBy="100000010010" wFollowBy="100000010010" wUpdBy="100000010010" RecordState ="U"/></DataSet>',10,0,NULL,'N',null,@pErrMsg  output
		exec  [spa].[SetMDContactNotes] N'<DataSet><Record wRollTranNo="10000000011038" wAgentType="AGENT" wFieldIdentity="" wAuthIdentity="AGENT" wContactRemark="" wOnSiteRemark="123123" wOnSiteContactBy="1000000124" wFollowBy="0" wUpdBy="1000000124" wUpdDt="2018-07-26T18:32:34.5013320" wIsValid="N" wMDAgentType="AGENT" RecordState="I"/></DataSet>',10,0,NULL,'Y',null,@pErrMsg  output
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
	   @sThisTableName	VARCHAR(50) = 'eMDContactNotes',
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
	   *
    INTO #sDataSet_SetMDContactNotes
    FROM
	   OPENXML(@sDocHandle, 'DataSet/Record', 1)
	   WITH (	  RowID BIGINT,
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
			  wIsAbsent	CHAR(1),
			  wAbsentRemark	NVARCHAR(3800),
			  RecordState VARCHAR(1)
		   );

    BEGIN TRY
	   IF @sBeginTranCount = 0
	   BEGIN
		  BEGIN TRAN;
	   END;

	   IF EXISTS (SELECT 1 FROM #sDataSet_SetMDContactNotes WHERE RecordState = 'I')
	   BEGIN
		  -- Set RowID by Sequence
		  UPDATE #sDataSet_SetMDContactNotes SET RowID = 0 WHERE RecordState = 'I';

		  SELECT @sRecCount = COUNT(*)FROM #sDataSet_SetMDContactNotes;

		  WHILE @sRuningIndex <= @sRecCount
		  BEGIN
			 IF EXISTS (SELECT 1 FROM #sDataSet_SetMDContactNotes WHERE RecordState = 'I' AND wRowNum = @sRuningIndex)
			 BEGIN
				EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
				UPDATE #sDataSet_SetMDContactNotes SET RowID = @sRowID WHERE wRowNum = @sRuningIndex;
			 END;
			 SET @sRuningIndex = @sRuningIndex + 1;
		  END;

		  DELETE md
		  FROM dbo.eMDContactNotes AS md
		  INNER JOIN #sDataSet_SetMDContactNotes AS data ON md.wRollTranNo = data.wRollTranNo;

		  INSERT INTO dbo.eMDContactNotes (   RowID,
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
			 ISNULL(wAuthIdentity,''),
			 (CASE WHEN (ISNULL(wFollowBy, 0) = 0) THEN 'N' ELSE wIsValid END),
			 wMDAgentType,
			 IIF(ISNULL(wOnSiteContactBy, 0) <> 0,  @sNow, NULL),
			 wFollowInputType,
			 wOnSiteContactInputType,
			 ISNULL(wIsValidGPS, ''),
			 wRefRID,
			 wRefTable,
			 ISNULL(wIsAbsent, 'N'),
			 ISNULL(wAbsentRemark, '')
		  FROM #sDataSet_SetMDContactNotes
		  WHERE RecordState = 'I';

		 --For SUNERP SMS, resend hold sms
		--;WITH cteSMSQueProcs AS (
		--	SELECT ROW_NUMBER() OVER (ORDER BY qp.CrtDT) AS RowNum, qp.RowID
		--  FROM #sDataSet_SetMDContactNotes sdssmn
		--  INNER JOIN SUNERP.dbo.PitTran AS pt ON sdssmn.wRollTranNo = pt.RollTranNo
		--  INNER JOIN SUNERP.dbo.SMSQueProcs qp ON qp.ReferRID = pt.RowID AND qp.RecStatus IN ('H','O', 'E') AND qp.SMSType IN ('PITTRAN', 'PITTRAN_TRIP')  
		--  WHERE ISNULL(sdssmn.wOnSiteContactBy, 0) <> 0 OR (sdssmn.wIsAbsent = 'N' AND ISNULL(sdssmn.wFollowBy, 0) <> 0)
		--)
		--UPDATE qp SET
		--	RecStatus = 'O', 
		--	UpdDT = DATEADD(SECOND, RowNum * 20, dbo.fnUTC8Now()),
		--	ActionDT = DATEADD(SECOND, RowNum * 20, dbo.fnUTC8Now())
		--FROM cteSMSQueProcs cqp 
		--INNER JOIN SUNERP.dbo.SMSQueProcs qp ON cqp.RowID = qp.RowID

		/*
		CREATE TABLE #tmpApiLog ( 
			wTableRowID    bigint
		)

		INSERT INTO #tmpApiLog(
			wTableRowID
		)
		  SELECT
			esl.wTableRowID
		  FROM #sDataSet_SetMDContactNotes sdssmn
		  INNER JOIN dbo.eRollTran ert ON sdssmn.wRollTranNo = ert.wTranNo
		  INNER JOIN dbo.eSMSHoldLog esl ON esl.wTableName = 'eRollTran' AND esl.wTableRowID = ert.RowID AND esl.wStatus = 'O'
		  WHERE RecordState = 'I'
		  GROUP BY wTableRowID


		  --SELECT * FROM #tmpApiLog;

		  --new send sms logic
		  DECLARE 
			@wRowID	bigint

		DECLARE cusorMDCNApiLog CURSOR FORWARD_ONLY
		  FOR
		  SELECT wTableRowID
		  FROM #tmpApiLog tal

		  OPEN cusorMDCNApiLog

		  FETCH NEXT FROM cusorMDCNApiLog INTO 
			@wRowID


		WHILE (@@FETCH_STATUS = 0)
		BEGIN
			DECLARE @vXML XML;
			SELECT @vXML = (SELECT 
					ISNULL(@pMainCompNo,99) AS wCompNo, 
					'HOLDSMS' AS wProcsType, 
					'spa.SetHoldSMSToAPILog' AS wSpName, 
					@sNow AS wUpdDt,
					@sNow AS wCrtDt,
					'@pTableRowID=' + CONVERT(VARCHAR(255),@wRowID)  + ',@pCompNo=' + CONVERT(VARCHAR(255),ISNULL(@pMainCompNo,99)) 
					+ ',@pIsExpired=''N'''
					+ ', @pErrCode=@pErrCode OUTPUT, @pErrMsg=@pErrMsg OUTPUT' AS wSpParam,
					NULL AS wUpdBy
			FOR XML RAW('Record'), ROOT('DataSet'));

			EXEC [spa].[SetQueProcs] 'HOLDSMS',@vXML,@pErrCode OUTPUT, @pErrMsg OUTPUT

			FETCH NEXT FROM cusorMDCNApiLog INTO 
			@wRowID

		END

		  CLOSE cusorMDCNApiLog
		  DEALLOCATE cusorMDCNApiLog
		  */

--		  DECLARE 
--			@cSMSHoldLogRowID	bigint,
--			@cCompNo			int, 
--			@cApiName 			VARCHAR(50), 
--			@cQueryStr 			NVARCHAR(500), 
--			@cPostData 			NVARCHAR(4000), 
--			@cTranType 			VARCHAR(1), 
--			@cSrc 				VARCHAR(10), 
--			@cResponse 			NVARCHAR(500), 
--			@cFailCnt 			INT, 
--			@cReferRID 			BIGINT, 
--			@cStatus 			VARCHAR(1),
--			@cActionDt			DATETIME2,
--			@cType				VARCHAR(10)

--		  DECLARE cuApiLog CURSOR FORWARD_ONLY
--		  FOR
--		  SELECT wSMSHoldLogRowID,
--			wCompNo,
--		  	wApiName,
--			wQueryStr,
--			wPostData,
--			wTranType,
--			wSrc,
--			wResponse,
--			wFailCnt,
--			wReferRID,
--			wStatus,
--			wActionDt,
--			wType
--		  FROM #tmpApiLog tal
		  
--		  OPEN cuApiLog
		  
--		  FETCH NEXT
--		  FROM cuApiLog
--		  INTO 
--			@cSMSHoldLogRowID,
--			@cCompNo,
--		  	@cApiName,
--			@cQueryStr,
--			@cPostData,
--			@cTranType,
--			@cSrc,
--			@cResponse,
--			@cFailCnt,
--			@cReferRID,
--			@cStatus,
--			@cActionDt,
--			@cType
		  
--		  WHILE (@@FETCH_STATUS = 0)
--		  BEGIN
--			SET @sCustName = ''
--			SET @sAgentType = ''

--			 SELECT
--				@sCustName = ecwlt.wCustName,
--				@sAgentType = IIF(ecwlt.wAgentType = 'AGENT', N'代理', N'玩家'),
--				@sSMSType = es.wType
--			 FROM dbo.eSMSDtl AS esd
--			 INNER JOIN dbo.eSMS AS es ON es.RowID = esd.wRefRowID
--			 INNER JOIN dbo.eCustWinLossTran AS ecwlt ON ecwlt.RowID = es.wReferRid
--			 WHERE es.wType IN ('SMS_CUSTWINLOSS_OPEN', 'SMS_CUSTWINLOSS_EXIT', 'SMS_CUSTWINLOSS_GAMBLERS_TRIP_V2')
--				  AND esd.RowID = @cReferRID;

--			DECLARE @sOrgCustWLAgentType nvarchar(50)
--			DECLARE @sNewCustWLAgentType nvarchar(50)
--			DECLARE @sOrgCustWLCustName nvarchar(50)
--			DECLARE @sNewCustWLCustName nvarchar(50)
--			DECLARE @sWLAgentTypeStartIndex int, @sWLAgentTypeEndIndex int
--			DECLARE @sWLCustNameStartIndex int, @sWLCustNameEndIndex int

--			IF @sSMSType IN ('SMS_CUSTWINLOSS_OPEN', 'SMS_CUSTWINLOSS_EXIT') BEGIN
--				SELECT @sWLAgentTypeStartIndex = CHARINDEX(N'本場身份', @cPostData)
--				SELECT @sWLAgentTypeEndIndex = CHARINDEX(N'系統身份', @cPostData)
--				SELECT @sOrgCustWLAgentType = SUBSTRING(@cPostData, @sWLAgentTypeStartIndex, @sWLAgentTypeEndIndex-@sWLAgentTypeStartIndex)

--				SET @sNewCustWLAgentType = N'本場身份：' + @sAgentType + (CASE WHEN @sOrgCustWLAgentType LIKE N'%(股東)%' THEN N'(股東)' ELSE '' END) +'
--'
--				SET @cPostData = replace(@cPostData,@sOrgCustWLAgentType,@sNewCustWLAgentType)

--				SELECT @sWLCustNameStartIndex = CHARINDEX(N'客人名稱', @cPostData)
--				SELECT @sWLCustNameEndIndex = CHARINDEX(N'特徵', @cPostData)
--				SELECT @sOrgCustWLCustName = SUBSTRING(@cPostData, @sWLCustNameStartIndex, @sWLCustNameEndIndex-@sWLCustNameStartIndex)

--				SET @sNewCustWLCustName = N'客人名稱：' + @sCustName +'
--'
--				SET @cPostData = replace(@cPostData,@sOrgCustWLCustName,@sNewCustWLCustName)
--			END 
--			ELSE IF @sSMSType = 'SMS_CUSTWINLOSS_GAMBLERS_TRIP_V2' BEGIN
--				SELECT @sWLCustNameStartIndex = CHARINDEX(N'客人名稱', @cPostData)
--				SELECT @sWLCustNameEndIndex = CHARINDEX(N'需求', @cPostData)
--				SELECT @sOrgCustWLCustName = SUBSTRING(@cPostData, @sWLCustNameStartIndex, @sWLCustNameEndIndex-@sWLCustNameStartIndex)

--				SET @sNewCustWLCustName = N'客人名稱：' + @sCustName +'
--'
--				SET @cPostData = replace(@cPostData,@sOrgCustWLCustName,@sNewCustWLCustName)
--			END

--		  	EXEC [spa].[WriteApiLog]
--				@pCompNo = @cCompNo,
--				@pApiName = @cApiName,
--				@pQueryStr = @cQueryStr,
--				@pPostData = @cPostData,
--				@pTranType = @cTranType,
--				@pSrc = @cSrc,
--				@pResponse = @cResponse,
--				@pFailCnt = @cFailCnt,
--				@pReferRID = @cReferRID,
--				@pStatus = @cStatus,
--				@pActionDt = @cActionDt,
--				@pType = @cType,
--				@pRtnCode = @pErrCode OUTPUT,
--				@pErrMsg = @pErrMsg OUTPUT;
				
--			IF @pErrCode = 0 BEGIN
--				UPDATE esl SET esl.wStatus = 'C', esl.wUpdDt = @sNow
--				FROM dbo.eSMSHoldLog esl
--				WHERE esl.RowID = @cSMSHoldLogRowID
--			END
		  
--		  	fetch next from cuApiLog into 
--					@cSMSHoldLogRowID,
--					@cCompNo,
--		  			@cApiName,
--					@cQueryStr,
--					@cPostData,
--					@cTranType,
--					@cSrc,
--					@cResponse,
--					@cFailCnt,
--					@cReferRID,
--					@cStatus,
--					@cActionDt,
--					@cType
--		  END

--		  CLOSE cuApiLog

--		  DEALLOCATE cuApiLog
	   END;

	   IF EXISTS (SELECT 1 FROM #sDataSet_SetMDContactNotes WHERE RecordState = 'U')
	   BEGIN
		  UPDATE md
		  SET
			 md.wRollTranNo = ds.wRollTranNo,
			 md.wAgentType = ds.wAgentType,
			 md.wFieldIdentity = ds.wFieldIdentity,
			 md.wContactRemark = ISNULL(ds.wContactRemark, md.wContactRemark),
			 md.wOnSiteContactBy = ISNULL(ds.wOnSiteContactBy, md.wOnSiteContactBy),
			 md.wFollowBy = ISNULL(ds.wFollowBy, md.wFollowBy),
			 --md.wFollowDt = ISNULL(ds.wFollowDt, md.wFollowDt),--IIF(ISNULL(ds.wFollowBy, 0) <> 0 AND md.wFollowDt IS NULL, IIF(ISNULL(ds.wFollowDt, '') = '', @sNow, ds.wFollowDt), NULL),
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
		  FROM dbo.eMDContactNotes AS md
		  INNER JOIN #sDataSet_SetMDContactNotes AS ds ON ds.RowID = md.RowID
		  WHERE ds.RecordState = 'U';
	   END;

	   IF EXISTS (SELECT 1 FROM #sDataSet_SetMDContactNotes WHERE RecordState = 'D')
	   BEGIN
		  --;THROW 70002, 'Deleted operation is not allowed', 1;
		  SET @pErrCode = 1;
		  RAISERROR('Deleted operation is not allowed', 16, 1);
	   END;

	   --For SUNERP SMS, resend hold sms
	   IF EXISTS (SELECT 1 FROM #sDataSet_SetMDContactNotes WHERE RecordState IN ('I', 'U'))
	   BEGIN			
			;WITH cteSMSQueProcs AS (
				SELECT ROW_NUMBER() OVER (ORDER BY qp.CrtDT) AS RowNum, qp.RowID
			  FROM #sDataSet_SetMDContactNotes sdssmn
			  INNER JOIN dbo.eMDContactNotes AS md ON md.RowID = sdssmn.RowID
			  INNER JOIN SUNERP.dbo.PitTran AS pt ON md.wRollTranNo = pt.RollTranNo
			  INNER JOIN SUNERP.dbo.SMSQueProcs qp ON qp.ReferRID = pt.RowID AND qp.RecStatus IN ('H','O', 'E') AND qp.SMSType IN ('PITTRAN', 'PITTRAN_TRIP')  
			  WHERE ISNULL(md.wOnSiteContactBy, 0) <> 0 OR (md.wIsAbsent = 'N' AND ISNULL(md.wFollowBy, 0) <> 0)
			)
			UPDATE qp SET
				RecStatus = 'O', 
				UpdDT = DATEADD(SECOND, RowNum * 20, dbo.fnUTC8Now()),
				ActionDT = DATEADD(SECOND, RowNum * 20, dbo.fnUTC8Now())
			FROM cteSMSQueProcs cqp 
			INNER JOIN SUNERP.dbo.SMSQueProcs qp ON cqp.RowID = qp.RowID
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
