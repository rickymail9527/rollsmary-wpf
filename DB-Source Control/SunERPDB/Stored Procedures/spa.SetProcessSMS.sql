SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessSMS]
(	/*FROM  Wcf.cs->InvokeInsertMultiLangeSMS*/
	@pSmsXML		XML,
	@pSmsMsgXML		XML,
	@pSmsTelDtlXML	XML,
	@pActionType	CHAR(1), -- I/U/D
	@pMainCompNo	INT,
	@pNonceToken	VARCHAR(64), 
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sRtnCodeLog INT,
	        @sErrMessageLog NVARCHAR(4000)

	DECLARE
	    @sThisTableName			VARCHAR(50) = 'SMS', -- For RowID
		@sMsgTableName			VARCHAR(50) = 'SMSMessage', -- For RowID
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
		@sRecTelCount			INT = 0,
		@sRecMsgCnt				INT = 0,
		@sRuningMsgIndex		INT = 1,
	    @sRuningIndex			INT = 1,
		@sRuningTelIndex		INT = 1,

		@sMsgRowId				BIGINT = 0,
	    @sRowID					BIGINT = 0,
	    @sDocSmsHandle			INT,
		@sDocMsgHandle			INT,
		@sDocSmsTelDtlHandle		INT;

	DECLARE @pRowID			bigint,
			@pMessage		nvarchar(MAX),
			@pMsgMessage	nvarchar(MAX),
			@pMsgLang		varchar(5),
			@pUpdBy			bigint,
			@pStatus		varchar(2),
			@pRoomId		smallint,
			@pCompNo		int,
			@pCageCodeIn    bigint,
			@pType			varchar(50),
			@pReferRid		bigint,
			@pSendGrp		varchar(1000),
			@pReAgentCodeIn varchar(1000),
			@pLineGrp		nvarchar(10),
			@pIsSentUpLvl	char(1),
			@pAgentLevel	smallint,
			@pCRMTel		varchar(500),
			@pSendType		VARCHAR(10),
			@dLocationGrp	varchar(15) = '',
			@dOpStatusSMS	varchar(5) = '0', @dOpRowId	bigint, @dOpDate date, @dOpCompNo int, @dOpMainDailySeqNo int = 0,
			@sdRefRowId		bigint, @sdSendDateTime datetime2, @sdStatus varchar(5), @sdAppsID varchar(50), @sdAppsStatus char(1), @sdAppReadStatus char(1), @sdSendSMS varchar(1),
			@sdSMSProvider  varchar(10), @sdTel varchar(500), @sdAgentCodeIn varchar(14), @sdLang varchar(5), @sdOutputFlag varchar(1),
			@cRecipient		varchar(1000), @cRowId int, @csItem varchar(8000),@cSMSDtlItem varchar(8000),
			@tUseAppNotify	char(1), @tSetInternal AS nvarchar(1),
			@sSMSDtlTel VARCHAR(500),@sSMSDtlLang VARCHAR(5),
			@pActionDt datetime2(7);

	DECLARE @sSMSGrp varchar(50), @sIsUOSMS char(1), @sIsUOApp char(1), @sIsIntApp char(1), @sIsSunPeople char(1), @sIsSunPeopleID char(1), @sSender VARCHAR(50), @sIsExpiredSMS CHAR(1),
			@sRefUUID VARCHAR(30), @sExtraPostData NVARCHAR(4000)
				  
	DECLARE @dMsgtbl TABLE(
		wRowNum	   INT ,
		wRefRowID  bigint              NULL,
		wLang      varchar(5)          NULL DEFAULT(''),
		wMessage   nvarchar(MAX)      NULL
	);

	DECLARE  @dSmsTbl  AS TABLE(
		wRowNum INT ,
		RowID bigint,wCompNo int,wCageCodeIn varchar(14),wDate date,wCurDateTime datetime2(7),
	    wShift char(10),wSendGrp varchar(1000),wMessage nvarchar(MAX),wSendDateTime datetime2(7),wType varchar(50),
	    wLineGrp nvarchar(10),wStatus char(1),wUpdBy bigint,wUpdDt datetime2(7),wRelatedAgentCodeIn varchar(1000),
	    wRoomId smallint,wIsSentUpLvl char(1),wBatchNo varchar(20),wAgentLevel smallint,wReferRid bigint,
	    wActionDt datetime2(7), wCRMTel varchar(500), wSendType VARCHAR(10), wSender VARCHAR(50), wIsExpiredSMS CHAR(1), wRefUUID VARCHAR(30),
		wExtraPostData NVARCHAR(4000)
	);

	DECLARE  @dSmsTelDtlTbl  AS TABLE(
		wRowNum	INT ,wLang VARCHAR(5),wTelNo VARCHAR(500), wAgentCodeIn VARCHAR(1000)
		,wSMSGrp varchar(50), wIsUOSMS char(1), wIsUOApp char(1), wIsIntApp char(1), wIsSunPeople char(1), wIsSunPeopleID char(1)
	);

	DECLARE  @dSunTbl TABLE(        
		RowID            bigint              NULL,
		wRefRowID        bigint              NULL,
		wAgentCodeIn     varchar(14)         NULL,
		wTel             varchar(500)        NULL,
		wSendDateTime    datetime2           NULL,
		wStatus          varchar(5)          NULL,
		wTranID          varchar(1000)       NULL,
		wReportDateTime  datetime2           NULL,
		wDoneDateTime    datetime2           NULL,
		wLang            varchar(5)          NULL,
		wSeqNo           varchar(20)         NULL,
		wAppsID          varchar(50)         NULL,
		wAppsStatus      char(1)             NULL,
		wAppReadStatus   char(1)             NULL,
		wSendSMS         varchar(1)          NULL,
		wSMSProvider     varchar(10)         NULL,
		wOutputFlag      varchar(1)          NULL
	);

	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	EXEC sys.sp_xml_preparedocument @sDocSmsHandle OUTPUT, @pSmsXML;
	EXEC sys.sp_xml_preparedocument @sDocMsgHandle OUTPUT, @pSmsMsgXML;
	EXEC sys.sp_xml_preparedocument @sDocSmsTelDtlHandle OUTPUT, @pSmsTelDtlXML;
	/*
	CREATE TABLE #tmpSkipAgent(
		wAgentCodeIn varchar(14)
	)
	
	--INSERT INTO #tmpSkipAgent( wAgentCodeIn)VALUES('')
	INSERT INTO #tmpSkipAgent( wAgentCodeIn)VALUES('1000047061')

	--*/
	INSERT INTO @dMsgtbl(wRowNum, wRefRowID, wLang, wMessage)
		(SELECT ROW_NUMBER() OVER(ORDER BY wLang), wRefRowID, wLang, wMessage
			FROM OPENXML (@sDocMsgHandle, 'DataSet/Record', 1)
			WITH (wRefRowID bigint,wLang varchar(5),wMessage nvarchar(MAX))
		);

	INSERT INTO @dSmsTbl(wRowNum, RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wSendGrp, wMessage, wSendDateTime, wType, wLineGrp, wStatus, wUpdBy, wUpdDt
		,wRelatedAgentCodeIn, wRoomId, wIsSentUpLvl, wBatchNo, wAgentLevel, wReferRid, wActionDt, wCRMTel, wSendType, wSender, wIsExpiredSMS, wRefUUID, wExtraPostData)
		(SELECT ROW_NUMBER() OVER(ORDER BY wCurDateTime), RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wSendGrp, wMessage, wSendDateTime, wType, wLineGrp, wStatus
			,wUpdBy, wUpdDt, wRelatedAgentCodeIn, wRoomId, wIsSentUpLvl, wBatchNo, wAgentLevel, wReferRid, wActionDt, wCRMTel, wSendType, wSender, wIsExpiredSMS, wRefUUID, wExtraPostData
			FROM OPENXML (@sDocSmsHandle, 'DataSet/Record', 1)
			WITH (RowID bigint,wCompNo int,wCageCodeIn varchar(14),wDate date,wCurDateTime datetime2(7),
				wShift char(1),wSendGrp varchar(1000),wMessage nvarchar(MAX),wSendDateTime datetime2(7),wType varchar(50),
				wLineGrp nvarchar(10),wStatus char(1),wUpdBy bigint,wUpdDt datetime2(7),wRelatedAgentCodeIn varchar(1000),
				wRoomId smallint,wIsSentUpLvl char(1),wBatchNo varchar(20),wAgentLevel smallint,wReferRid bigint,
				wActionDt datetime2(7), wCRMTel varchar(500), wSendType VARCHAR(10), wSender VARCHAR(50), wIsExpiredSMS CHAR(1), wRefUUID VARCHAR(30), wExtraPostData NVARCHAR(4000))
		);

	INSERT INTO @dSmsTelDtlTbl(wRowNum, wLang, wTelNo, wAgentCodeIn, wSMSGrp, wIsUOSMS, wIsUOApp, wIsIntApp, wIsSunPeople, wIsSunPeopleID)
		(SELECT ROW_NUMBER() OVER(ORDER BY wLang), wLang, wTelNo, wAgentCodeIn, wSMSGrp, wIsUOSMS, wIsUOApp, wIsIntApp, wIsSunPeople, wIsSunPeopleID
			FROM OPENXML (@sDocSmsTelDtlHandle, 'DataSet/Record', 1)
			WITH (wLang VARCHAR(5),wTelNo VARCHAR(500), wAgentCodeIn VARCHAR(1000), wSMSGrp varchar(50), wIsUOSMS char(1), wIsUOApp char(1), wIsIntApp char(1), wIsSunPeople char(1), wIsSunPeopleID char(1))
		);
	SELECT TOP 1 @tSetInternal = wValue FROM RollsMary.dbo.mSysTable WHERE wItemCode = 'USE_SUNCITY_SMS_API';
	/*
	DELETE smsT
	FROM @dSmsTbl smsT
	INNER JOIN #tmpSkipAgent sa ON smsT.wSendGrp LIKE '%'+sa.wAgentCodeIn +'%'

	DELETE smsTD
	FROM @dSmsTelDtlTbl smsTD
	INNER JOIN #tmpSkipAgent sa ON smsTD.wAgentCodeIn = sa.wAgentCodeIn
	--*/
	BEGIN TRY
		SELECT @sRecCount = COUNT(1) FROM @dSmsTbl;
		SELECT @sRecMsgCnt = COUNT(1) FROM @dMsgtbl;
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
		WHILE @sRuningIndex <= @sRecCount BEGIN ---  eSms list 循環
		
			SET @dOpStatusSMS = '0';
			EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;

			SELECT @pRowID = RowID, @pMessage = wMessage, @pUpdBy = wUpdBy, @pStatus = wStatus, @pRoomId = wRoomId, @pCompNo = wCompNo, @pType = wType, @pReferRid = wReferRid
				,@pSendGrp = wSendGrp, @pLineGrp = wLineGrp, @pReAgentCodeIn = wRelatedAgentCodeIn, @pCRMTel = wCRMTel, @pIsSentUpLvl = wIsSentUpLvl, @pAgentLevel = wAgentLevel
				,@pSendType = wSendType, @pCageCodeIn = wCageCodeIn, @pActionDt = wActionDt, @sSender = wSender, @sIsExpiredSMS = wIsExpiredSMS, @sRefUUID = wRefUUID
				,@sExtraPostData = wExtraPostData
				FROM @dSmsTbl WHERE wRowNum = @sRuningIndex;

			--IF EXISTS(SELECT TOP 1 1
			--	FROM dbo.SMS AS s
			--	WHERE s.RefUUID = @sRefUUID
			--		  AND s.SendGrp = @pSendGrp
			--		  AND s.Type = @pType)
			--BEGIN
			--	EXEC spa.WriteErrorLog 99, 99, 'DB', 'PROCESSSMS', 'spa.SetProcessSMS', 'SMS count > 0', @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
			--	 CONTINUE;
			--END;

			--EXEC spa.WriteErrorLog 99, 99, 'DB', 'PROCESSSMS', 'spa.SetProcessSMS', 'SMS count = 0', @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT

			IF ISNULL(@pCageCodeIn,'') = '' BEGIN
				SELECT TOP 1 @pCageCodeIn = mc.wCageCodeIn FROM RollsMary.dbo.mCage mc WHERE mc.wCompNo = @pCompNo AND mc.wStatus = 'A' ORDER BY mc.wCageCode
			END
						
			WHILE @sRuningMsgIndex <= @sRecMsgCnt BEGIN  -- eSMSMessage list 循環
				EXEC spa.GetRowID @pMainCompNo, @sMsgTableName, @sMsgRowId OUTPUT;
				SELECT @pMsgLang = wLang, @pMsgMessage = wMessage FROM @dMsgtbl WHERE wRowNum = @sRuningMsgIndex;
				INSERT INTO dbo.SMSMessage (RowID, RefRowID, Lang, Message) VALUES (@sMsgRowId, @sRowID, @pMsgLang, @pMsgMessage);
				SET @sRuningMsgIndex = @sRuningMsgIndex + 1;
			END

			-- Add Update User
			IF CHARINDEX('<wUpdByCName>', @pMessage) > 0
				SELECT TOP 1 @pMessage = REPLACE(@pMessage, '<wUpdByCName>', wUsrId + ' ' + wCName) FROM RollsMary.dbo.mUsr WHERE RowID = @pUpdBy;

			-- For Operate Tran Only (Get Status SMS status and 場次, Update 場次), Status = 'Q' Send SMS			
			IF @pStatus = 'Q' AND @pType LIKE 'SMS_OPERATE_%' AND @pReferRid IS NOT NULL
			BEGIN
				SELECT @dOpRowId = NULL, @dOpDate = NULL, @dOpCompNo = NULL, @dOpMainDailySeqNo = NULL;
				SELECT TOP 1 @dOpRowId = otd.RowID, @dOpDate = otd.wDate, @dOpCompNo = otd.wCompNo, @dOpMainDailySeqNo = otd.wMainDailySeqNo 
					FROM RollsMary.dbo.eOperateTranDtl AS otd
					     INNER JOIN RollsMary.dbo.eOperateTranComp AS otc ON otd.wOperateTranRID = otc.wOperateTranRID
						 INNER JOIN RollsMary.dbo.mOperateComp AS oc ON otc.wOperateCompRID = oc.RowID
					WHERE oc.wMain = 1 AND otd.RowID = @pReferRid;
				IF @dOpRowId IS NOT NULL 
				BEGIN
					IF ISNULL(@dOpMainDailySeqNo, 0) = 0
					BEGIN
						SELECT @dLocationGrp = ISNULL(wLocationGrp, '') FROM RollsMary.dbo.mCompany WHERE wCompNo = @dOpCompNo;						
						EXEC RollsMary.spa.GetOperateDtlSeqNo
						--(
							@pDate			= @dOpDate,
							@pLocationGrp	= @dLocationGrp,
							@rtn			= @dOpMainDailySeqNo OUTPUT;
						--)
						UPDATE RollsMary.dbo.eOperateTranDtl SET wMainDailySeqNo = @dOpMainDailySeqNo WHERE RowID = @dOpRowId;
					END

					IF CHARINDEX('<txtDailySeqNo>', @pMessage) > 0
						SET @pMessage = REPLACE(@pMessage, '<txtDailySeqNo>', N'是日場次: 第' + CAST(@dOpMainDailySeqNo AS varchar(20)) + N'場');
				END
				ELSE
				BEGIN
					IF CHARINDEX('<txtDailySeqNo>', @pMessage) > 0
						SET @pMessage = REPLACE(@pMessage, '<txtDailySeqNo>', '');
				END
			END

			-- Add Room ID
			IF ISNULL(@pRoomId, 0) = 0 BEGIN
				-- Default Company wRoomID
				SELECT TOP 1 @pRoomId = wRoomId FROM RollsMary.dbo.mCompany WHERE wCompNo = @pCompNo;

            	-- Routing wRoomID for special SMS type
                IF @pType = 'SMS_STORE' OR  @pType = 'SMS_TRANSFER_CENTRE' BEGIN
                	SET @pRoomId = 102;
				END
                ELSE IF @pType = 'SMS_ROLLDAILY' OR @pType = 'SMS_MONTHLYINT' OR @pType = 'SMS_IOUWARN' BEGIN
                	SET @pRoomId = 31;
                END
				ELSE IF @pType = 'SMS_ONETIME_PW' BEGIN
					SET @pRoomId = 80;
				END
                --
            END

			DECLARE @sIndexStartM INT
			DECLARE @sIndexEndM INT
			DECLARE @sIndexStartUM INT
			DECLARE @sIndexEndUM INT
			DECLARE @sMaskMessage NVARCHAR(max) = @pMessage
			DECLARE @sUnMaskMessage NVARCHAR(max) = @pMessage
			DECLARE @sMaskNameTag NVARCHAR(100)
			DECLARE @sMaskName NVARCHAR(100)
			DECLARE @sUnMaskNameTag NVARCHAR(100)
			DECLARE @sUnMaskName NVARCHAR(100)
			
			WHILE @sMaskMessage LIKE N'%&*&%' OR @sMaskMessage LIKE N'%&#&%' BEGIN
			
				SET @sMaskNameTag = ''
				SET @sMaskName = ''
				SET @sUnMaskNameTag = ''
				SET @sUnMaskName = ''
				
				IF @sMaskMessage LIKE N'%&*&%' BEGIN
				SET @sIndexStartM = CHARINDEX('&*&',@sMaskMessage)
				SET @sIndexEndM = CHARINDEX('&*&',@sMaskMessage, @sIndexStartM+3)
				SET @sMaskNameTag = SUBSTRING(@sMaskMessage,@sIndexStartM,((@sIndexEndM+3) - @sIndexStartM))
				SET @sMaskName = SUBSTRING(@sMaskMessage,@sIndexStartM+3,(@sIndexEndM - (@sIndexStartM+3)))
				END
				
				IF @sMaskMessage LIKE N'%&#&%' BEGIN
				SET @sIndexStartUM = CHARINDEX('&#&',@sUnMaskMessage)
				SET @sIndexEndUM = CHARINDEX('&#&',@sUnMaskMessage, @sIndexStartUM+3)
				SET @sUnMaskNameTag = SUBSTRING(@sUnMaskMessage,@sIndexStartUM,((@sIndexEndUM+3) - @sIndexStartUM))
				SET @sUnMaskName = SUBSTRING(@sUnMaskMessage,@sIndexStartUM+3,(@sIndexEndUM - (@sIndexStartUM+3)))
				END 
				
				SET @sMaskMessage = REPLACE(@sMaskMessage,@sMaskNameTag,@sMaskName)
				SET @sMaskMessage = REPLACE(@sMaskMessage,@sUnMaskNameTag,'')
				SET @sUnMaskMessage = REPLACE(@sUnMaskMessage,@sUnMaskNameTag,@sUnMaskName)
				SET @sUnMaskMessage = REPLACE(@sUnMaskMessage,@sMaskNameTag,'')
			
			
			END

			INSERT INTO dbo.SMS (RowID, CompNo, CageCodeIn, Date, CurDateTime, Shift, SendGrp, Message, SendDateTime, Type, LineGrp, RecStatus, UpdBy, UpdDt
				,RelatedAgentCodeIn, RoomId, IsSentUpLvl, BatchNo, AgentLevel, ReferRid, ActionDt, SendType, RefUUID, Sender)
				SELECT @sRowID, @pCompNo, @pCageCodeIn, wDate, wCurDateTime, wShift, @pSendGrp, @sUnMaskMessage, wSendDateTime, @pType, wLineGrp, @pStatus, @pUpdBy, wUpdDt
					,wRelatedAgentCodeIn, @pRoomId, wIsSentUpLvl, wBatchNo, wAgentLevel, @pReferRid, wActionDt, @pSendType, @sRefUUID, @sSender
				FROM @dSmsTbl WHERE wRowNum = @sRuningIndex;
	
			IF @pStatus = 'Q' OR @pStatus = 'R'
			BEGIN
				SET @dOpStatusSMS = 
					CASE WHEN @pType LIKE 'SMS_OPERATE_OPEN%' OR @pType LIKE 'SMS_FOREGIN_OPEN%' OR @pType LIKE 'SMS_BPLAY_OPEN%' OR @pType LIKE 'SMS_FBPLAY_OPEN%' THEN '1'
						 WHEN @pType LIKE 'SMS_OPERATE_CLOSE%' OR @pType LIKE 'SMS_FOREGIN_CLOSE%' OR @pType LIKE 'SMS_BPLAY_CLOSE%' OR @pType LIKE 'SMS_FBPLAY_CLOSE%' THEN '2'
						 WHEN @pType LIKE 'SMS_OPERATE_SETTLE_CU%' OR @pType LIKE 'SMS_FOREGIN_SETTLE_CU%' OR @pType LIKE 'SMS_BPLAY_SETTLE_CU%' OR @pType LIKE 'SMS_BPLAY_SETTLE_CU%' THEN '3'
						 ELSE '0'
					END;
				-- For Operate Tran Only (upodate Status SMS status)
				IF @pType LIKE 'SMS_OPERATE_%' AND @pReferRid IS NOT NULL
					UPDATE RollsMary.dbo.eOperateTranDtl SET wStatusSMS = (CASE WHEN CAST(wStatusSMS AS int) < CAST(@dOpStatusSMS AS int) THEN @dOpStatusSMS ELSE wStatusSMS END) 
						WHERE RowID = @pReferRid;

				-- For Foregin Tran Only (upodate Status SMS status) 
				IF @pType LIKE 'SMS_FOREGIN_%' AND @pReferRid IS NOT NULL
					UPDATE RollsMary.dbo.eForeignTranDtl SET wStatusSMS = (CASE WHEN CAST(wStatusSMS AS int) < CAST(@dOpStatusSMS AS int) THEN @dOpStatusSMS ELSE wStatusSMS END) 
						WHERE RowID = @pReferRid;

				-- For BPlay Tran Only (upodate Status SMS status)
				IF @pType LIKE 'SMS_BPLAY_%' AND @pReferRid IS NOT NULL
					UPDATE RollsMary.dbo.eBPlayTranDtl SET wStatusSMS = (CASE WHEN CAST(wStatusSMS AS int) < CAST(@dOpStatusSMS AS int) THEN @dOpStatusSMS ELSE wStatusSMS END) 
						WHERE RowID = @pReferRid;

				-- For FBPlay Tran Only (upodate Status SMS status) 
				IF @pType LIKE 'SMS_FBPLAY_%' AND @pReferRid IS NOT NULL
					UPDATE RollsMary.dbo.eFBPlayTranDtl SET wStatusSMS = (CASE WHEN CAST(wStatusSMS AS int) < CAST(@dOpStatusSMS AS int) THEN @dOpStatusSMS ELSE wStatusSMS END) 
						WHERE RowID = @pReferRid;

				-- For SpecialSMS Only (update Status SMS status) 
				IF @pType = 'SMS_DAILY_ACCOUNT' AND @pReferRid IS NOT NULL
					UPDATE RollsMary.dbo.eSpecialSMS SET wStatus = 'S', wSendDateTime = dbo.fnUTC8Now() WHERE RowID = @pReferRid;

				IF @pType = 'SMS_MD_TRIP' AND @pReferRid IS NOT NULL
				BEGIN
					INSERT INTO RollsMary.dbo.eTripSMSTraceLog(wTripRid, wTripDtlRid,wInfoType,wPriority,wIsNew,wMsg,wSMSRid)
					SELECT tst.wTripRid, tst.wTripDtlRid,tst.wInfoType,tst.wPriority,tst.wIsNew,tst.wMsg,@sRowID
					FROM RollsMary.dbo.eTripSMSTrace tst
					WHERE tst.wTripRid = @pReferRid

					UPDATE RollsMary.dbo.eTripSMSTrace
					SET wIsNew = 'N'
					WHERE wTripRid = @pReferRid
                END
					
				
								
				DECLARE curSend CURSOR FOR 
				SELECT item, RowId FROM dbo.fnSplit(@pSendGrp, ';') WHERE item <> '' ORDER BY RowId
				OPEN curSend 
				FETCH NEXT FROM curSend INTO @cRecipient, @cRowId
				WHILE @@FETCH_STATUS = 0 BEGIN					
					SELECT @sdRefRowId = @sRowID, @sdStatus = (CASE WHEN @pStatus = 'R' THEN 'R' ELSE 'O' END), @sdSendDateTime = GETDATE(), @sdAppsID = '', @sdAppsStatus = '', @sdAppReadStatus = '', @sdSendSMS = 'Y'
						,@pRowID = NULL, @sdAgentCodeIn = NULL, @sdTel = NULL, @sdOutputFlag = '2';

	        		SELECT TOP 1 @pRowID = a.RowID, @pRoomId = (CASE WHEN a.wSmsSingleRoom = 'Y' THEN 100 ELSE @pRoomId END), @sdAgentCodeIn = a.wAgentCodeIn, @sdLang = a.wWrittenLang
					--Remark By Thomas For Not Use Agent Tel
						--,@sdTel = CASE WHEN @pType = 'SMS_TABLEROLL' THEN ISNULL(a.wTelSMS_Roll, '')  --轉碼號碼
						--			WHEN @pType IN ('SMS_IOU', 'SMS_IOURTN', 'SMS_IOU_FOREIGN', 'SMS_IOURTN_FOREIGN', 'SMS_IOU_OPERATE', 'SMS_IOURTN_OPERATE') THEN ISNULL(a.wTelSMS_IOU, '') --借貸號碼
						--			WHEN @pType LIKE 'SMS_OPERATE_%' THEN ISNULL((SELECT TOP 1 wTelSMS 
						--														FROM dbo.mOperateCompDtl 
						--														WHERE wAgentCodeIn = @cRecipient 
						--															  AND wOperateCompRID = (SELECT item FROM dbo.fnSplit(@pReAgentCodeIn, ';') 
						--																						WHERE item <> '' AND RowId = @cRowId))
						--														 , ISNULL(a.wTelSMS_OpIntroducer, '')) -- 營運來貨人Tel號碼
						--			ELSE ISNULL(wTelSMS, '') -- 存款號碼
						--		  END	
						----------------------------------------------------					
						FROM RollsMary.dbo.mAgent AS a WHERE a.wAgentCodeIn = @cRecipient;

					IF @pRowID IS NOT NULL
					BEGIN
						IF @pType LIKE 'SMS_OPERATE_%'   -- 營運股東Tel號碼
						BEGIN
							SELECT TOP 1 @sdSendSMS = wSendSMS, @sdOutputFlag = '2', @tUseAppNotify = wUseAppNotify
								FROM RollsMary.dbo.mOperateCompDtl 
								WHERE wAgentCodeIn = @cRecipient
									  AND wOperateCompRID = (SELECT item FROM dbo.fnSplit(@pReAgentCodeIn, ';') WHERE item <> '' AND RowId = @cRowId);

							IF @tUseAppNotify = 'Y'  --插入数据
							BEGIN
								EXEC spa.SetSMSDtl
								--(
									@pRefRowID        = @sdRefRowId,
									@pAgentCodeIn     = @sdAgentCodeIn,
									@pTel             = '',
									@pSendDateTime    = @sdSendDateTime,
									@pStatus          = @sdStatus,
									@pTranID          = NULL,
									@pReportDateTime  = NULL,
									@pDoneDateTime    = NULL,
									@pLang            = @sdLang,
									@pSeqNo           = NULL,
									@pAppsID          = 'RollexOperate',
									@pAppsStatus      = 'Q',
									@pAppReadStatus   = 'N',
									@pSendSMS         = 'N',
									@pOutputFlag      = '',
									@pSMSProvider     = @sdSMSProvider,
									@pSender		  = @sSender,
									@pIsExpiredSMS    = @sIsExpiredSMS,
									@pExtraPostData   = @sExtraPostData,
	
									@pMainCompNo	  = @pMainCompNo,
									@pResend		  = 'N',
									@pErrCode		  = @pErrCode OUTPUT,
									@pErrMsg		  = @pErrMsg OUTPUT;
								--);
							END	
						END					
					END
					ELSE
					BEGIN
						SET @sdTel = ISNULL(@cRecipient, '');
						-- use Suncity API for telNo in mSysTable
						IF @tSetInternal = 'Y'
							SET @sdSMSProvider = (CASE WHEN 
													(SELECT STUFF((SELECT ',' + wValue
														FROM RollsMary.dbo.mSysTable
														WHERE wItemCode IN ('OVERSEA_STAFF_SMS','OVERSEA_MANAGE_TOURSMS','FOREIGN_MANAGE_MARKER_SMS','MARKETING_STAFF_SMS')
															  AND wType IN ('SYS', 'SYS_SMS','COMP_CTRL')
														ORDER BY RowID FOR XML PATH('')), 1, 0, '+853-66660003')) LIKE '%'+  @sdTel +'%' THEN 'INT' 
												 ELSE @sdSMSProvider END);
					END

					-- Tel# formatting depends on SMS provider
					IF (SELECT TOP 1 wValue FROM RollsMary.dbo.mSysTable WHERE wItemCode = 'SMS_PROVIDER') = 'UO'
					BEGIN
						
						--Remark By Thomas For Not Use Agent Tel
						-- 在 TEL 的國家區號後面加上 '-'
						--;WITH c AS (
						--	SELECT REPLACE(@sdTel, '+'+ CAST(wDialCode AS varchar(20)), '+'+ CAST(wDialCode AS varchar(20)) + '-') AS tel, CAST(wDialCode AS varchar(20)) AS dialcode
						--		,ROW_NUMBER() OVER(ORDER BY wDialCode) AS wRowNum
						--		FROM dbo.mCountry WHERE @sdTel LIKE '%+'+ CAST(wDialCode AS varchar(10)) +'%'
						--	UNION ALL
						--	SELECT REPLACE(c.tel, '+'+ y.dialcode, '+'+ y.dialcode + '-') AS tel , c.dialcode, y.wRowNum 
						--		FROM (SELECT CAST(wDialCode AS varchar(20)) AS dialcode, ROW_NUMBER() OVER(ORDER BY wDialCode) AS wRowNum  
						--				FROM dbo.mCountry WHERE @sdTel LIKE '%+'+ CAST(wDialCode AS varchar(10)) +'%') AS y 
						--			 INNER JOIN c ON y.wRowNum = c.wRowNum -1
						--)
						--SELECT @sdTel = REPLACE(REPLACE(tel, '--', '-'), ' ', '') FROM c WHERE LEN(tel) = (SELECT MAX(LEN(tel)) FROM c) GROUP BY tel;

						IF (@pLineGrp = 'F' AND @pType IN ('SMS_IOU', 'SMS_IOURTN', 'SMS_ROLLING_CASH', 'SMS_TABLEROLL')) 
							OR (@pLineGrp = 'Q' AND @pType IN ('SMS_ROLLING_CASH', 'SMS_TABLEROLL'))
							INSERT INTO @dSunTbl (wRefRowID, wAgentCodeIn, wTel, wSendDateTime, wStatus, wLang, wAppsID, wAppsStatus, wAppReadStatus, wSendSMS, wSMSProvider, wOutputFlag)
								SELECT TOP 1 @sdRefRowId, @sdAgentCodeIn, REPLACE(wTel, ' ', ''), @sdSendDateTime, @sdStatus, @sdLang, @sdAppsID, @sdAppsStatus, @sdAppReadStatus
									,@sdSendSMS, wOutput, @sdOutputFlag
									FROM RollsMary.dbo.mSMSManageTel WHERE wType = 'OtherLine' AND wLineGrp = @pLineGrp AND ISNULL(wTel, '') <> '';

						-- Suncity Copy & SMS RoomId Setting
						IF (SELECT TOP 1 wValue FROM RollsMary.dbo.mSysTable WHERE wItemCode = 'COMPANY_GROUP_ID') = 'SUNCITY'
						BEGIN
							-- 因為業務發展部既電話係要 睇agent咁問CRM拎, 所以coding做
							IF @pType IN ('SMS_CUSTWINLOSS_EXIT', 'SMS_CUSTWINLOSS_OPEN')
							BEGIN
								-- send to Cage Staff (the sendGrp Get From spqGetSMSCustWinLoss-wCompStaffTel at Client Side, so Add "[INTERNAL]" for this, 
                                -- IF "[INTERNAL]" exist, this is internal sms (but now this must be Internal SMS
								IF @pSendGrp LIKE '%[INTERNAL]%'
									SELECT @pSendGrp = REPLACE(@pSendGrp, '[INTERNAL]', ''), @sdTel = REPLACE(@sdTel, '[INTERNAL]', '')
										,@sdSMSProvider = CASE WHEN @tSetInternal = 'Y' THEN 'INT' ELSE @sdSMSProvider END;

								IF ISNULL(@pCRMTel, '') <> ''
									INSERT INTO @dSunTbl (wRefRowID, wAgentCodeIn, wTel, wSendDateTime, wStatus, wLang, wAppsID, wAppsStatus, wAppReadStatus, wSendSMS, wSMSProvider, wOutputFlag)
										VALUES (@sdRefRowId, @sdAgentCodeIn, @pCRMTel, @sdSendDateTime, @sdStatus, @sdLang, @sdAppsID, @sdAppsStatus, @sdAppReadStatus
											,@sdSendSMS, (CASE WHEN @tSetInternal = 'Y' THEN 'INT' ELSE @sdSMSProvider END), @sdOutputFlag);
							END
							
							--OP#1176 and change to use new tel table for "MANAGE"
							-- if wIsSentUpLvl='Y', then only send wAgentLevel=3 's SMS, if 'N', then send the base level sms
							--IF @pType IN ('SMS_TABLEROLL', 'SMS_IOU', 'SMS_IOURTN', 'SMS_IOU_FOREIGN', 'SMS_IOURTN_FOREIGN', 'SMS_IOU_OPERATE', 'SMS_IOURTN_OPERATE',
							--	'SMS_ROLLING_CASH','SMS_ROLLING_CASH_RTN') AND (ISNULL(@pIsSentUpLvl, 'N') = 'N' OR ISNULL(@pAgentLevel, 0) IN (3, 99))
							IF @pType IN ('SMS_IOU', 'SMS_IOURTN', 'SMS_IOU_FOREIGN', 'SMS_IOURTN_FOREIGN', 'SMS_IOU_OPERATE', 'SMS_IOURTN_OPERATE',
								'SMS_ROLLING_CASH','SMS_ROLLING_CASH_RTN') AND (ISNULL(@pIsSentUpLvl, 'N') = 'N' OR ISNULL(@pAgentLevel, 0) IN (3, 99))
							BEGIN
								-- send to Cage Staff
								IF @pType NOT IN ('SMS_IOU', 'SMS_IOURTN', 'SMS_ROLLING_CASH', 'SMS_ROLLING_CASH_RTN') OR @pAgentLevel = 99
									INSERT INTO @dSunTbl (wRefRowID, wAgentCodeIn, wTel, wSendDateTime, wStatus, wLang, wAppsID, wAppsStatus, wAppReadStatus, wSendSMS, wSMSProvider, wOutputFlag)
										SELECT TOP 1 @sdRefRowId, @sdAgentCodeIn, REPLACE(wSmsStaffCage, ' ', ''), @sdSendDateTime, @sdStatus, @sdLang, @sdAppsID, @sdAppsStatus
											,@sdAppReadStatus, @sdSendSMS, (CASE WHEN @tSetInternal = 'Y' THEN 'INT' ELSE @sdSMSProvider END), @sdOutputFlag
											FROM RollsMary.dbo.mCompany WHERE wCompNo = @pCompNo;

								-- send to Management Group if Foreign Marker SMS
								IF @pType IN ('SMS_IOU_FOREIGN', 'SMS_IOURTN_FOREIGN')
									INSERT INTO @dSunTbl (wRefRowID, wAgentCodeIn, wTel, wSendDateTime, wStatus, wLang, wAppsID, wAppsStatus, wAppReadStatus, wSendSMS, wSMSProvider, wOutputFlag)
										SELECT TOP 1 @sdRefRowId, @sdAgentCodeIn, REPLACE(wValue, ' ', ''), @sdSendDateTime, @sdStatus, @sdLang, @sdAppsID, @sdAppsStatus
											,@sdAppReadStatus, @sdSendSMS, (CASE WHEN @tSetInternal = 'Y' THEN 'INT' ELSE @sdSMSProvider END), @sdOutputFlag
											FROM RollsMary.dbo.mSysTable WHERE wItemCode = 'FOREIGN_MANAGE_MARKER_SMS';
							END

							SET @pRoomId = CASE WHEN @pType IN ('SMS_ROLLDAILY','SMS_MONTHLYINT','SMS_IOUWARN') THEN 15
												WHEN @pType = 'SMS_STORE' THEN 102
												WHEN @pType LIKE 'SMS_OPERATE_%' THEN (CASE WHEN @pType = 'SMS_OPERATE_SETTLE_CU' OR @pType LIKE '%#INTRO%' THEN 31 ELSE 28 END)
												WHEN @pType LIKE 'SMS_FOREIGN_%' THEN 22
												ELSE @pRoomId END;

							IF @pType = 'SMS_OPERATE_SETTLE_CU' OR (@pType LIKE 'SMS_OPERATE_%' AND @pType LIKE '%#INTRO%')
								SET @pType = REPLACE(@pType, '#INTRO', '');

							IF @pType IN ('SMS_BECOMESHAREHOLDER', 'SMS_CAPITAL_S','SMS_CAPITAL_C')
								INSERT INTO @dSunTbl (wRefRowID, wAgentCodeIn, wTel, wSendDateTime, wStatus, wLang, wAppsID, wAppsStatus, wAppReadStatus, wSendSMS, wSMSProvider, wOutputFlag)
									SELECT TOP 1 @sdRefRowId, @sdAgentCodeIn, REPLACE(wValue, ' ', ''), @sdSendDateTime, @sdStatus, @sdLang, @sdAppsID, @sdAppsStatus
										,@sdAppReadStatus, @sdSendSMS, (CASE WHEN @tSetInternal = 'Y' THEN 'INT' ELSE @sdSMSProvider END), @sdOutputFlag
										FROM RollsMary.dbo.mSysTable WHERE wItemCode = 'SHARE_CHANGE_MANAGE_SMS';
										
						END
						UPDATE dbo.SMS SET RoomId = ISNULL(@pRoomId, RoomId) WHERE RowID = @sRowID
					END

					--INSERT eSMSDtl
					IF @pType LIKE 'SMS_OPERATE_%'
					BEGIN
						--Tel
						IF ISNULL(@sdTel,'') = ''
						BEGIN
							SELECT  @sdTel = '+'+ eus.wDialCode +'-'+ eus.wTel 
								FROM Rollsmary.dbo.eUsrSMSTel eus INNER JOIN 
									Rollsmary.dbo.mUsrSMSGroup mus ON mus.wSMSGrp = eus.wSMSGrp AND mus.wType = eus.wType 
								WHERE eus.wAgentCodeIn = @sdAgentCodeIn AND mus.wSMSType = @pType AND eus.wStatus <> 'T';
						END
						EXEC spa.SetSMSDtl
						--(
							@pRefRowID        = @sdRefRowId,
							@pAgentCodeIn     = @sdAgentCodeIn,
							@pTel             = @sdTel,
							@pSendDateTime    = @sdSendDateTime,
							@pStatus          = @sdStatus,
							@pTranID          = NULL,
							@pReportDateTime  = NULL,
							@pDoneDateTime    = NULL,
							@pLang            = @sdLang,
							@pSeqNo           = NULL,
							@pAppsID          = @sdAppsID,
							@pAppsStatus      = @sdAppsStatus,
							@pAppReadStatus   = @sdAppReadStatus,
							@pSendSMS         = @sdSendSMS,
							@pOutputFlag	  = @sdOutputFlag,
							@pSMSProvider     = @sdSMSProvider,
							@pSender		  = @sSender,
							@pIsExpiredSMS    = @sIsExpiredSMS,
							@pExtraPostData   = @sExtraPostData,
								
							@pMainCompNo	  = @pMainCompNo,
							@pResend		  = 'N',
							@pErrCode		  = @pErrCode OUTPUT,
							@pErrMsg		  = @pErrMsg OUTPUT;
						--);
					END
					ELSE
					BEGIN
					--Remark By Thomas For Not Use Agent Tel
						-- Send Sms one Tel by one Tel because of embeding Serial number to message content
						--DECLARE curSignal CURSOR FOR 
						--SELECT item FROM dbo.fnSplit(@sdTel, ',') WHERE item <> ''
						--OPEN curSignal 
						--FETCH NEXT FROM curSignal INTO @csItem
						--WHILE @@FETCH_STATUS = 0 BEGIN
						--	SET @sdTel = @csItem;
						--	IF @pType LIKE '%SMS_BPLAY%'
						--	BEGIN
						--		IF @tSetInternal = 'Y' AND (SELECT COUNT(1) FROM dbo.mSMSManageTel WHERE wType = 'BPlay' AND wOutput = 'INT' AND wTel LIKE '%'+ @csItem +'%') > 0
						--			SET @sdSMSProvider = 'INT';
						--	END

						--	IF ISNULL(@pAgentLevel, 0) <> 99
						--		EXEC [spa].[SetSMSDtl]
						--		--(
						--			@pRefRowID        = @sdRefRowId,
						--			@pAgentCodeIn     = @sdAgentCodeIn,
						--			@pTel             = @csItem,
						--			@pSendDateTime    = @sdSendDateTime,
						--			@pStatus          = @sdStatus,
						--			@pTranID          = NULL,
						--			@pReportDateTime  = NULL,
						--			@pDoneDateTime    = NULL,
						--			@pLang            = @sdLang,
						--			@pSeqNo           = NULL,
						--			@pAppsID          = @sdAppsID,
						--			@pAppsStatus      = @sdAppsStatus,
						--			@pAppReadStatus   = @sdAppReadStatus,
						--			@pSendSMS         = @sdSendSMS,
						--			@pOutputFlag	  = @sdOutputFlag,
						--			@pSMSProvider     = @sdSMSProvider,
	
						--			@pMainCompNo	  = @pMainCompNo,
						--			@pErrCode		  = @pErrCode OUTPUT,
						--			@pErrMsg		  = @pErrMsg OUTPUT;
						--		--);

    		--				FETCH NEXT FROM curSignal INTO @csItem
						--END 
						--CLOSE curSignal
						--DEALLOCATE curSignal
					---------------------------------------------------------------------------
						
						IF ((SELECT COUNT(*) FROM @dSmsTelDtlTbl WHERE  ISNULL(wAgentCodeIn,'') = '' OR wAgentCodeIn = @sdAgentCodeIn OR wAgentCodeIn = @cRecipient) > 0 ) BEGIN 
							SELECT @sRecTelCount = COUNT(1), @sRuningTelIndex = 1 FROM @dSmsTelDtlTbl WHERE ISNULL(wAgentCodeIn,'') = '' OR  wAgentCodeIn = @sdAgentCodeIn OR wAgentCodeIn = @cRecipient;
							WHILE @sRuningTelIndex <= @sRecTelCount BEGIN  
								SELECT @sSMSDtlLang = a.wLang, @sSMSDtlTel = a.wTelNo, @sSMSGrp = a.wSMSGrp, @sIsIntApp = a.wIsIntApp, 
										@sIsUOApp = a.wIsUOApp, @sIsUOSMS = a.wIsUOSMS, @sIsSunPeople = a.wIsSunPeople, @sIsSunPeopleID = a.wIsSunPeopleID FROM 
									(SELECT ROW_NUMBER() OVER(ORDER BY wLang) AS wRowNum, wLang, wTelNo, wSMSGrp, wIsUOSMS, wIsUOApp, wIsIntApp, wIsSunPeople, wIsSunPeopleID 
										FROM @dSmsTelDtlTbl WHERE  ISNULL(wAgentCodeIn,'') = '' OR  wAgentCodeIn = @sdAgentCodeIn OR wAgentCodeIn = @cRecipient) AS a 
									WHERE a.wRowNum = @sRuningTelIndex;
							
								;WITH c AS (
									SELECT REPLACE(@sSMSDtlTel, '+'+ CAST(wDialCode AS varchar(20)), '+'+ CAST(wDialCode AS varchar(20)) + '-') AS tel, CAST(wDialCode AS varchar(20)) AS dialcode
										,ROW_NUMBER() OVER(ORDER BY wDialCode) AS wRowNum
									FROM RollsMary.dbo.mCountry WHERE @sSMSDtlTel LIKE '%+'+ CAST(wDialCode AS varchar(10)) +'%'
									UNION ALL
									SELECT REPLACE(c.tel, '+'+ y.dialcode, '+'+ y.dialcode + '-') AS tel , c.dialcode, y.wRowNum 
									FROM (SELECT CAST(wDialCode AS varchar(20)) AS dialcode, ROW_NUMBER() OVER(ORDER BY wDialCode) AS wRowNum  
											FROM RollsMary.dbo.mCountry WHERE @sdTel LIKE '%+'+ CAST(wDialCode AS varchar(10)) +'%') AS y 
											INNER JOIN c ON y.wRowNum = c.wRowNum -1
									)
								SELECT @sSMSDtlTel = REPLACE(REPLACE(c.tel, '--', '-'), ' ', '') FROM c WHERE LEN(c.tel) = (SELECT MAX(LEN(c.tel)) FROM c) GROUP BY c.tel;
									DECLARE cuTelDtl CURSOR FOR 
									SELECT item FROM dbo.fnSplit(@sSMSDtlTel, ',') WHERE item <> ''
									OPEN cuTelDtl 
									FETCH NEXT FROM cuTelDtl INTO @cSMSDtlItem
									WHILE @@FETCH_STATUS = 0 BEGIN
										SET @sSMSDtlTel = @cSMSDtlItem;
										IF @pType LIKE '%SMS_BPLAY%' BEGIN
												IF @tSetInternal = 'Y' AND (SELECT COUNT(1) FROM RollsMary.dbo.mSMSManageTel WHERE wType = 'BPlay' AND wOutput = 'INT' AND wTel LIKE '%'+ @cSMSDtlItem +'%') > 0 BEGIN
													SET @sdSMSProvider = 'INT';
												END
										END

										DECLARE @sUsrSMS_UOStatus varchar(1) = 'T'
										DECLARE @sUsrAPP_UOStatus varchar(1) = 'T'
										DECLARE @sUsrSMS_SCStatus VARCHAR(1) = 'T'

										DECLARE @sIntAPP_SCStatus varchar(1) = 'T'
										DECLARE @sSunPeople_Status varchar(1) = 'T'
										DECLARE @sUsrSMS_SAStatus varchar(1) = 'T'
										DECLARE @sSunPeopleID_Status varchar(1) = 'T'

										IF ISNULL(@pAgentLevel, 0) <> 99 or @pSendType = 'CUST' BEGIN

											SET @sdSMSProvider = ''

											--- @sUsrSMS_UOStatus='Y' - Send SMS
											SELECT 
												@sUsrSMS_UOStatus = (CASE WHEN count(*) > 0 THEN euss.wStatus ELSE 'T' END)
											FROM 
												Rollsmary.dbo.eUsrSMSGroupSet euss INNER JOIN SUNERP.dbo.UsrSMSGroup mus ON mus.SMSGrp = euss.wSMSGrp
											WHERE 
												mus.FlowType = 'AGENT'
												AND euss.wAgentCodeIn = @sdAgentCodeIn
												AND euss.wOutputType = 'SMS_UO'
												AND mus.SMSType = @pType
											GROUP BY euss.wStatus

											/*
											--- @sUsrAPP_UOStatus='Y' - Send UO APP
											SELECT 
												@sUsrAPP_UOStatus = (CASE WHEN count(*) > 0 THEN euss.wStatus ELSE 'A' END)
											FROM 
												Rollsmary.dbo.eUsrSMSGroupSet euss INNER JOIN SUNERP.dbo.UsrSMSGroup mus ON mus.SMSGrp = euss.wSMSGrp
											WHERE 
												mus.FlowType = 'AGENT'
												AND euss.wAgentCodeIn = @sdAgentCodeIn
												AND euss.wOutputType = 'APP_UO'
												AND mus.SMSType = @pType
											GROUP BY euss.wStatus

											SELECT
												@sUsrSMS_SCStatus  = (CASE WHEN count(*) > 0 THEN euss.wStatus ELSE 'T' END)
											FROM 
												Rollsmary.dbo.eUsrSMSGroupSet euss INNER JOIN SUNERP.dbo.UsrSMSGroup mus ON mus.SMSGrp = euss.wSMSGrp
											WHERE 
												mus.FlowType = 'AGENT'
												AND euss.wAgentCodeIn = @sdAgentCodeIn
												AND euss.wOutputType = 'SMS_SC'
												AND mus.SMSType = @pType
											GROUP BY euss.wStatus
											*/
											--2024/01/16 SMS moved to RSAPP no need check +86 number
											--IF @sUsrSMS_SCStatus = 'A' AND @cSMSDtlItem like '%+86%' BEGIN
											--	SET @sUsrSMS_UOStatus = 'T'
											--END 
																																
											--- Send SMS	
											IF @sUsrSMS_UOStatus != 'A' And @sUsrAPP_UOStatus != 'A' AND @pSendType = 'AGENT'
												SET @sdSendSMS = 'N';

											/*
											-- Special for this 華哥Tel No not recevice Rolling Cash SMS (20151219 marco)
											IF @cSMSDtlItem like N'%852-96963300%' And @pType In ('SMS_ROLLING_CASH','SMS_ROLLING_CASH_RTN') BEGIN																							
												SET @sdSendSMS = 'N';
											END

											-- Special for Cel test app, only send sunapps
											IF @cSMSDtlItem like N'%853-62231122%' BEGIN
												--IF (SELECT TOP 1 eus.wSeq FROM Rollsmary.dbo.eUsrSMSTel eus WHERE eus.wAgentCodeIn = @sdAgentCodeIn AND eus.wDialCode = '853' AND eus.wTel = '62231122') = 50 BEGIN
													SET @sdSendSMS = 'N';
													SET @sUsrAPP_UOStatus = 'A';
												--END
											END
											*/
											IF @pStatus = 'R' BEGIN
												SET @sdSendSMS = 'N';
											END

											--- Set AppsID
											IF @sUsrAPP_UOStatus != 'A'
												SET @sdAppsID = '';

											--- Send SMS And Push UO App can select both											
											SET @sdOutputFlag = (CASE WHEN @sUsrSMS_UOStatus = 'A' And @sUsrAPP_UOStatus = 'A' THEN '2'	-- SNS + Push App
																	  WHEN @sUsrSMS_UOStatus = 'A' THEN '0'		-- SMS
																	  WHEN @sUsrAPP_UOStatus = 'A' THEN '1'		-- Push App																	  
																 ELSE '3' END)

											DECLARE @sSMSUOSend varchar(1)
											--SET @sSMSUOSend = CASE WHEN @pType = 'SMS_ONETIME_PW' AND @cSMSDtlItem like '%+86%' THEN 'N' ELSE @sdSendSMS END
											SET @sSMSUOSend = @sdSendSMS
											SET @sSMSUOSend = CASE WHEN @cSMSDtlItem like '%+86%' AND @pType <> 'SMS_ONETIME_PW' THEN 'N' ELSE @sdSendSMS END

											IF (@sdOutputFlag IN ('1','3')) BEGIN
												SET @sSMSUOSend = 'N';
											END

											--OP#44930 [SMS][Sunpeople MSG] 加入新訊息類型"保密玩"
											--'TABLEROLL','PITTRAN_TABLEROLL'
											IF @sSMSUOSend = 'Y' AND @pType IN ('TABLEROLL','PITTRAN_TABLEROLL') 
											BEGIN																								
												SELECT @sSMSUOSend = CASE WHEN ert.wIsHiddenPlay = 'Y' THEN 'N' ELSE @sSMSUOSend END 
												FROM sunerp.dbo.PitTran pt 
												INNER JOIN Rollsmary.dbo.eRollTran ert
												ON pt.RollTranNo = ert.wTranNo
												AND pt.AgentCodeIn = ert.wAgentCodeIn
												WHERE pt.RowID = @pReferRid
											END

											--OP#530 欠M信息
											IF @pType IN ('IOUWARN_V2')
											BEGIN
												SET @sSMSUOSend = 'Y'
											END



											------------------------
												EXEC spa.SetSMSDtl
								--(
												@pRefRowID        = @sdRefRowId,
												@pAgentCodeIn     = @sdAgentCodeIn,
												@pTel             = @cSMSDtlItem,
												@pSendDateTime    = @sdSendDateTime,
												@pStatus          = @sdStatus,
												@pTranID          = NULL,
												@pReportDateTime  = NULL,
												@pDoneDateTime    = NULL,
												@pLang            = @sSMSDtlLang,
												@pSeqNo           = NULL,
												@pAppsID          = @sdAppsID,
												@pAppsStatus      = @sdAppsStatus,
												@pAppReadStatus   = @sdAppReadStatus,
												@pSendSMS         = @sSMSUOSend,
												@pOutputFlag	  = @sdOutputFlag,
												@pSMSProvider     = @sdSMSProvider,
												@pSender		  = @sSender,
												@pIsExpiredSMS    = @sIsExpiredSMS,
												@pExtraPostData   = @sExtraPostData,
	
												@pMainCompNo	  = @pMainCompNo,
												@pResend		  = 'N',
												@pErrCode		  = @pErrCode OUTPUT,
												@pErrMsg		  = @pErrMsg OUTPUT;
														--);

											/*
											--OP#5763 20161207
											IF @sUsrAPP_UOStatus = 'A' AND @pSendType <> 'CUST' AND @pSendType <> 'MANUAL' AND (@pType NOT LIKE 'SMS_CRM_%') BEGIN
												SET @sdSMSProvider = 'SUNSMS'
												SET @sdSendSMS = 'Y';
												EXEC spa.SetSMSDtl
												@pRefRowID        = @sdRefRowId,
												@pAgentCodeIn     = @sdAgentCodeIn,
												@pTel             = @cSMSDtlItem,
												@pSendDateTime    = @sdSendDateTime,
												@pStatus          = @sdStatus,
												@pTranID          = NULL,
												@pReportDateTime  = NULL,
												@pDoneDateTime    = NULL,
												@pLang            = @sSMSDtlLang,
												@pSeqNo           = NULL,
												@pAppsID          = @sdAppsID,
												@pAppsStatus      = @sdAppsStatus,
												@pAppReadStatus   = @sdAppReadStatus,
												@pSendSMS         = @sdSendSMS,
												@pOutputFlag	  = @sdOutputFlag,
												@pSMSProvider     = @sdSMSProvider,
	
												@pMainCompNo	  = @pMainCompNo,
												@pResend		  = 'N',
												@pErrCode		  = @pErrCode OUTPUT,
												@pErrMsg		  = @pErrMsg OUTPUT;
											END

											--IF @sUsrSMS_SCStatus = 'A' AND @cSMSDtlItem like '%+86%' BEGIN --2020/7/10 封+86 唔出SMS, 所以like 改做not like
											IF @sUsrSMS_SCStatus = 'A' AND @cSMSDtlItem NOT LIKE '%+86%' BEGIN
												SET @sdSMSProvider = 'SMS_SC'
												SET @sdSendSMS = 'Y';
												EXEC [spa].[SetSMSDtl]
												@pRefRowID        = @sdRefRowId,
												@pAgentCodeIn     = @sdAgentCodeIn,
												@pTel             = @cSMSDtlItem,
												@pSendDateTime    = @sdSendDateTime,
												@pStatus          = @sdStatus,
												@pTranID          = NULL,
												@pReportDateTime  = NULL,
												@pDoneDateTime    = NULL,
												@pLang            = @sSMSDtlLang,
												@pSeqNo           = NULL,
												@pAppsID          = @sdAppsID,
												@pAppsStatus      = @sdAppsStatus,
												@pAppReadStatus   = @sdAppReadStatus,
												@pSendSMS         = @sdSendSMS,
												@pOutputFlag	  = @sdOutputFlag,
												@pSMSProvider     = @sdSMSProvider,
	
												@pMainCompNo	  = @pMainCompNo,
												@pResend		  = 'N',
												@pErrCode		  = @pErrCode OUTPUT,
												@pErrMsg		  = @pErrMsg OUTPUT;
											END
											*/
										END
										ELSE BEGIN
											IF(ISNULL(@sdAgentCodeIn,'') = '' AND @pType IN ('PITTRAN_CHECKIN', 'PITTRAN_CHECKOUT')) BEGIN
												SELECT @sdAgentCodeIn = pt.AgentCodeIn FROM dbo.PitTran AS pt WHERE pt.RowID = @pReferRid
											END

											--- @sUsrSMS_UOStatus='Y' - Send SMS
											SET @sUsrSMS_UOStatus = @sIsUOSMS
											SET @sUsrAPP_UOStatus = @sIsUOApp
											SET @sIntAPP_SCStatus = 'N'--@sIsIntApp  --OP#5914
											SET @sSunPeople_Status = @sIsSunPeople
											SET @sSunPeopleID_Status = @sIsSunPeopleID

											--SELECT @sSunPeople_Status, @sSunPeopleID_Status

											--SELECT 
											--	@sUsrSMS_UOStatus = euss.wStatus
											--FROM 
											--	dbo.eUsrSMSGroupSet euss 
											--INNER JOIN dbo.mUsrSMSGroup mus ON mus.wSMSGrp = euss.wSMSGrp
											--INNER JOIN dbo.eUsrSMSTel eus ON mus.wSMSGrp = eus.wSMSGrp AND eus.wType = mus.wType
											--WHERE 
											--	mus.wType = @pSendType
											--	AND euss.wOutputType = 'SMS_UO'
											--	AND mus.wSMSType = @pType
											--	--AND @cSMSDtlItem LIKE N'%'+eus.wDialCode + '-'+eus.wTel+'%'
											--	AND @cSMSDtlItem = '+' + eus.wDialCode + '-'+eus.wTel
											--GROUP BY euss.wStatus

											----- @sIntAPP_SCStatus='Y' - Send UO APP
											--SELECT 
											--	@sUsrAPP_UOStatus = euss.wStatus
											--FROM 
											--	dbo.eUsrSMSGroupSet euss 
											--INNER JOIN dbo.mUsrSMSGroup mus ON mus.wSMSGrp = euss.wSMSGrp
											--INNER JOIN dbo.eUsrSMSTel eus ON mus.wSMSGrp = eus.wSMSGrp AND eus.wType = mus.wType
											--WHERE 
											--	mus.wType = @pSendType
											--	AND euss.wOutputType = 'APP_UO'
											--	AND mus.wSMSType = @pType
											--	--AND @cSMSDtlItem LIKE N'%'+eus.wDialCode + '-'+eus.wTel+'%'
											--	AND @cSMSDtlItem = '+' + eus.wDialCode + '-'+eus.wTel
											--GROUP BY euss.wStatus
											
											--SELECT 
											--	@sIntAPP_SCStatus = euss.wStatus
											--FROM 
											--	dbo.eUsrSMSGroupSet euss 
											--INNER JOIN dbo.mUsrSMSGroup mus ON mus.wSMSGrp = euss.wSMSGrp
											--INNER JOIN dbo.eUsrSMSTel eus ON mus.wSMSGrp = eus.wSMSGrp AND eus.wType = mus.wType
											--WHERE 
											--	mus.wType = @pSendType
											--	AND euss.wOutputType = 'APP_SC'
											--	AND mus.wSMSType = @pType
											--	--AND @cSMSDtlItem LIKE N'%'+eus.wDialCode + '-'+eus.wTel+'%'
											--	AND @cSMSDtlItem = '+' + eus.wDialCode + '-'+eus.wTel
											--GROUP BY euss.wStatus
																					
											--- Send SMS	
											IF @sUsrSMS_UOStatus != 'A' And @sUsrAPP_UOStatus != 'A'
												SET @sdSendSMS = 'N';

											/*
											-- Special for this 華哥Tel No not recevice Rolling Cash SMS (20151219 marco)
											IF @cSMSDtlItem like N'%852-96963300%' And @pType In ('SMS_ROLLING_CASH','SMS_ROLLING_CASH_RTN') BEGIN																							
												SET @sdSendSMS = 'N';
											END
											*/
											IF @pStatus = 'R' BEGIN
												SET @sdSendSMS = 'N';
											END

											--- Set AppsID
											IF @sUsrAPP_UOStatus != 'A'
												SET @sdAppsID = '';

											--- Send SMS And Push UO App can select both											
											SET @sdOutputFlag = (CASE WHEN @sUsrSMS_UOStatus = 'A' And @sUsrAPP_UOStatus = 'A' THEN '2'	-- SNS + Push App
																	  WHEN @sUsrSMS_UOStatus = 'A' THEN '0'		-- SMS
																	  WHEN @sUsrAPP_UOStatus = 'A' THEN '1'		-- Push App																	  
																 ELSE '2' END)

											------------------------
											IF (ISNULL(@sSunPeople_Status,'') <> 'A' AND ISNULL(@sSunPeopleID_Status,'') <> 'A')
											BEGIN
												SET @sdSMSProvider = 'UO'
												SET @sSMSUOSend = CASE WHEN @cSMSDtlItem like '%+86%' THEN 'N' ELSE @sdSendSMS END

													EXEC spa.SetSMSDtl
								--(
													@pRefRowID        = @sdRefRowId,
													@pAgentCodeIn     = @sdAgentCodeIn,
													@pTel             = @cSMSDtlItem,
													@pSendDateTime    = @sdSendDateTime,
													@pStatus          = @sdStatus,
													@pTranID          = NULL,
													@pReportDateTime  = NULL,
													@pDoneDateTime    = NULL,
													@pLang            = @sSMSDtlLang,
													@pSeqNo           = NULL,
													@pAppsID          = @sdAppsID,
													@pAppsStatus      = @sdAppsStatus,
													@pAppReadStatus   = @sdAppReadStatus,
													@pSendSMS         = @sSMSUOSend,
													@pOutputFlag	  = @sdOutputFlag,
													@pSMSProvider     = @sdSMSProvider,
													@pSender		  = @sSender,
													@pIsExpiredSMS    = @sIsExpiredSMS,
													@pExtraPostData   = @sExtraPostData,
	
													@pMainCompNo	  = @pMainCompNo,
													@pResend		  = 'N',
													@pErrCode		  = @pErrCode OUTPUT,
													@pErrMsg		  = @pErrMsg OUTPUT;
											END
														--);

								--			IF @sIntAPP_SCStatus = 'A' BEGIN
								--				SET @sdSMSProvider = 'INT'
								--				SET @sdSendSMS = 'Y';
								--				EXEC [spa].[SetSMSDtl]
								----(
								--				@pRefRowID        = @sdRefRowId,
								--				@pAgentCodeIn     = @sdAgentCodeIn,
								--				@pTel             = @cSMSDtlItem,
								--				@pSendDateTime    = @sdSendDateTime,
								--				@pStatus          = @sdStatus,
								--				@pTranID          = NULL,
								--				@pReportDateTime  = NULL,
								--				@pDoneDateTime    = NULL,
								--				@pLang            = @sSMSDtlLang,
								--				@pSeqNo           = NULL,
								--				@pAppsID          = @sdAppsID,
								--				@pAppsStatus      = @sdAppsStatus,
								--				@pAppReadStatus   = @sdAppReadStatus,
								--				@pSendSMS         = @sdSendSMS,
								--				@pOutputFlag	  = @sdOutputFlag,
								--				@pSMSProvider     = @sdSMSProvider,
	
								--				@pMainCompNo	  = @pMainCompNo,
								--				@pResend		  = 'N',
								--				@pErrCode		  = @pErrCode OUTPUT,
								--				@pErrMsg		  = @pErrMsg OUTPUT;
								--			END
											/*
											IF @sSunPeople_Status = 'A' BEGIN												
												-- Check if using Article V2 instead of Sunpeople
												IF EXISTS (SELECT 1 FROM Rollsmary.dbo.mSysTable AS mst WHERE mst.wItemCode = 'SUNPEOPLE_SMS_VIA_ARTICLE_V2' AND @pType = mst.wValue)
												BEGIN
												    SET @sdSMSProvider = 'ARTICLE_V2'
												END
												ELSE
												BEGIN
												    SET @sdSMSProvider = 'SUNPPL'
												END
												
												SET @sdSendSMS = 'Y';
												SET @cSMSDtlItem = REPLACE(REPLACE(@cSMSDtlItem, '-', ''), '+', '')
												EXEC spa.SetSMSDtl
								--(
												@pRefRowID        = @sdRefRowId,
												@pAgentCodeIn     = @sdAgentCodeIn,
												@pTel             = @cSMSDtlItem,
												@pSendDateTime    = @sdSendDateTime,
												@pStatus          = @sdStatus,
												@pTranID          = NULL,
												@pReportDateTime  = NULL,
												@pDoneDateTime    = NULL,
												@pLang            = @sSMSDtlLang,
												@pSeqNo           = NULL,
												@pAppsID          = @sdAppsID,
												@pAppsStatus      = @sdAppsStatus,
												@pAppReadStatus   = @sdAppReadStatus,
												@pSendSMS         = @sdSendSMS,
												@pOutputFlag	  = @sdOutputFlag,
												@pSMSProvider     = @sdSMSProvider,
												@pSender		  = @sSender,
												@pIsExpiredSMS    = @sIsExpiredSMS,
												@pExtraPostData   = @sExtraPostData,
	
												@pMainCompNo	  = @pMainCompNo,
												@pResend		  = 'N',
												@pErrCode		  = @pErrCode OUTPUT,
												@pErrMsg		  = @pErrMsg OUTPUT;
											END
											IF @sSunPeopleID_Status = 'A' BEGIN
												-- Check if using Article V2 instead of Sunpeople
												IF EXISTS (SELECT 1 FROM Rollsmary.dbo.mSysTable AS mst WHERE mst.wItemCode = 'SUNPEOPLE_SMS_VIA_ARTICLE_V2' AND @pType = mst.wValue)
												BEGIN
												    SET @sdSMSProvider = 'ARTICLE_V2_ID'
												END
												ELSE
												BEGIN
												    SET @sdSMSProvider = 'SUNPPL_ID'
												END
												
												SET @sdSendSMS = 'Y';
												SET @cSMSDtlItem = REPLACE(REPLACE(@cSMSDtlItem, '-', ''), '+', '')
												EXEC spa.SetSMSDtl
								--(
												@pRefRowID        = @sdRefRowId,
												@pAgentCodeIn     = @sdAgentCodeIn,
												@pTel             = @cSMSDtlItem,
												@pSendDateTime    = @sdSendDateTime,
												@pStatus          = @sdStatus,
												@pTranID          = NULL,
												@pReportDateTime  = NULL,
												@pDoneDateTime    = NULL,
												@pLang            = @sSMSDtlLang,
												@pSeqNo           = NULL,
												@pAppsID          = @sdAppsID,
												@pAppsStatus      = @sdAppsStatus,
												@pAppReadStatus   = @sdAppReadStatus,
												@pSendSMS         = @sdSendSMS,
												@pOutputFlag	  = @sdOutputFlag,
												@pSMSProvider     = @sdSMSProvider,
												@pSender		  = @sSender,
												@pIsExpiredSMS    = @sIsExpiredSMS,
												@pExtraPostData   = @sExtraPostData,
	
												@pMainCompNo	  = @pMainCompNo,
												@pResend		  = 'N',
												@pErrCode		  = @pErrCode OUTPUT,
												@pErrMsg		  = @pErrMsg OUTPUT;
											END
											--OP#5763 20161207
											IF @sUsrAPP_UOStatus = 'A' AND @pType = 'AGENT_LOGIN' BEGIN --sf app login sms
												SET @sdSMSProvider = 'SUNSMS'
												SET @sdSendSMS = 'Y';
												EXEC spa.SetSMSDtl
												@pRefRowID        = @sdRefRowId,
												@pAgentCodeIn     = @sdAgentCodeIn,
												@pTel             = @cSMSDtlItem,
												@pSendDateTime    = @sdSendDateTime,
												@pStatus          = @sdStatus,
												@pTranID          = NULL,
												@pReportDateTime  = NULL,
												@pDoneDateTime    = NULL,
												@pLang            = @sSMSDtlLang,
												@pSeqNo           = NULL,
												@pAppsID          = @sdAppsID,
												@pAppsStatus      = @sdAppsStatus,
												@pAppReadStatus   = @sdAppReadStatus,
												@pSendSMS         = @sdSendSMS,
												@pOutputFlag	  = @sdOutputFlag,
												@pSMSProvider     = @sdSMSProvider,
	
												@pMainCompNo	  = @pMainCompNo,
												@pResend		  = 'N',
												@pErrCode		  = @pErrCode OUTPUT,
												@pErrMsg		  = @pErrMsg OUTPUT;
												
												--EXEC [spa].[SetSMSDtl]
												--@pRefRowID        = @sdRefRowId,
												--@pAgentCodeIn     = @sdAgentCodeIn,
												--@pTel             = @cSMSDtlItem,
												--@pSendDateTime    = @sdSendDateTime,
												--@pStatus          = @sdStatus,
												--@pTranID          = NULL,
												--@pReportDateTime  = NULL,
												--@pDoneDateTime    = NULL,
												--@pLang            = @sSMSDtlLang,
												--@pSeqNo           = NULL,
												--@pAppsID          = @sdAppsID,
												--@pAppsStatus      = @sdAppsStatus,
												--@pAppReadStatus   = @sdAppReadStatus,
												--@pSendSMS         = @sdSendSMS,
												--@pOutputFlag	  = @sdOutputFlag,
												--@pSMSProvider     = @sdSMSProvider,
	
												--@pMainCompNo	  = @pMainCompNo,
												--@pResend		  = 'N',
												--@pErrCode		  = @pErrCode OUTPUT,
												--@pErrMsg		  = @pErrMsg OUTPUT;
											END
											*/
										END
										
    									FETCH NEXT FROM cuTelDtl INTO @cSMSDtlItem
									END 
									CLOSE cuTelDtl
									DEALLOCATE cuTelDtl

								SET @sRuningTelIndex = @sRuningTelIndex + 1;
							END
							
						END
						/*
						DECLARE curSuncity CURSOR FOR 
						SELECT wRefRowID, wAgentCodeIn, wTel, wSendDateTime, wStatus, wLang, wAppsID, wAppsStatus, wAppReadStatus, wSendSMS, wSMSProvider, wOutputFlag FROM @dSunTbl
						OPEN curSuncity 
						FETCH NEXT FROM curSuncity INTO @sdRefRowId, @sdAgentCodeIn, @sdTel, @sdSendDateTime, @sdStatus, @sdLang, @sdAppsID, @sdAppsStatus, @sdAppReadStatus, @sdSendSMS, @sdSMSProvider, @sdOutputFlag
						WHILE @@FETCH_STATUS = 0 BEGIN
						SET @sdLang = CASE WHEN isnull(@sdLang,'') = '' THEN 'HKG' ELSE @sdLang END;
							EXEC spa.SetSMSDtl
							--(
								@pRefRowID        = @sdRefRowId,
								@pAgentCodeIn     = @sdAgentCodeIn,
								@pTel             = @sdTel,
								@pSendDateTime    = @sdSendDateTime,
								@pStatus          = @sdStatus,
								@pTranID          = NULL,
								@pReportDateTime  = NULL,
								@pDoneDateTime    = NULL,
								@pLang            = @sdLang,
								@pSeqNo           = NULL,
								@pAppsID          = @sdAppsID,
								@pAppsStatus      = @sdAppsStatus,
								@pAppReadStatus   = @sdAppReadStatus,
								@pSendSMS         = @sdSendSMS,
								@pOutputFlag	  = @sdOutputFlag,
								@pSMSProvider     = @sdSMSProvider,
								@pSender		  = @sSender,
								@pIsExpiredSMS    = @sIsExpiredSMS,
								@pExtraPostData   = @sExtraPostData,
	
								@pMainCompNo	  = @pMainCompNo,
								@pResend		  = 'N',
								@pErrCode		  = @pErrCode OUTPUT,
								@pErrMsg		  = @pErrMsg OUTPUT;
							--);

    						FETCH NEXT FROM curSuncity INTO @sdRefRowId, @sdAgentCodeIn, @sdTel, @sdSendDateTime, @sdStatus, @sdLang, @sdAppsID, @sdAppsStatus, @sdAppReadStatus, @sdSendSMS, @sdSMSProvider, @sdOutputFlag
						END 
						CLOSE curSuncity
						DEALLOCATE curSuncity
						*/
					END
    				FETCH NEXT FROM curSend INTO @cRecipient, @cRowId
				END 
				CLOSE curSend
				DEALLOCATE curSend				
			END

			UPDATE dbo.SMS SET CompNo = ISNULL(@pCompNo, CompNo), SendGrp = ISNULL(@pSendGrp, SendGrp), Message = ISNULL(@sUnMaskMessage, Message), Type = ISNULL(@pType, Type)
				,LineGrp = ISNULL(@pLineGrp, LineGrp), RecStatus = ISNULL(@pStatus, RecStatus), UpdBy = ISNULL(@pUpdBy, UpdBy)
				,RelatedAgentCodeIn = ISNULL(@pReAgentCodeIn, RelatedAgentCodeIn), RoomId = ISNULL(@pRoomId, RoomId), IsSentUpLvl = ISNULL(@pIsSentUpLvl, IsSentUpLvl)
				,AgentLevel = ISNULL(@pAgentLevel, AgentLevel), ReferRid = ISNULL(@pReferRid, ReferRid), SendType = ISNULL(@pSendType, SendType)			
				WHERE RowID = @sRowID;

			SET @sRuningIndex = @sRuningIndex + 1;
		END

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
	    END
	END TRY
	BEGIN CATCH
		DECLARE 
	        @sErrorNum INT, 
	        @sCatchErrorMessage NVARCHAR(4000), 
	        @xstate INT,
	        @sProcedureName VARCHAR(100)
	        
		SELECT 
	        @sErrorNum = ERROR_NUMBER(), 
	        @sCatchErrorMessage = ERROR_MESSAGE(), 
	        @xstate = XACT_STATE(), 
	        @sProcedureName = OBJECT_NAME(@@PROCID)
			
	    IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 999;
	    END
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END
	        
	    -- Write Log
	  	EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
	
	EXEC sys.sp_xml_removedocument @sDocSmsHandle;
	EXEC sys.sp_xml_removedocument @sDocMsgHandle;
	EXEC sys.sp_xml_removedocument @sDocSmsTelDtlHandle;
END









GO
