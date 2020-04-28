SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessSMS]
(	/*
		FROM  Wcf.cs->InvokeInsertMultiLangeSMS
		版面:營運Menu下所有有關發送SMS的
    */
	@pSmsXML		XML,
	@pSmsMsgXML		XML,
	@pSmsTelDtlXML	XML,
	@pKeyValueXML	XML,
	@pSMSDtlKeyValueXML XML,
	@pActionType	CHAR(1), -- I/U/D
	@pMainCompNo	INT,
	@pNonceToken	VARCHAR(64), 
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE
	    @sThisTableName			VARCHAR(50) = 'eSMS', -- For RowID
		@sMsgTableName			VARCHAR(50) = 'eSMSMessage', -- For RowID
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
		@sDocSmsTelDtlHandle    INT,
		@sDocKeyValueHandle     INT


	DECLARE @pRowID			bigint,
			@pMessage		nvarchar(4000),
			@pMsgMessage	nvarchar(4000),
			@pMsgLang		varchar(5),
			@pUpdBy			bigint,
			@pStatus		varchar(2),
			@pRoomId		smallint,
			@pCompNo		int,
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
			@pDefaultMainCompNo INT,
			@pCompShiftDate DATE,
			@pSmsStaffCage VARCHAR(800),
			@pSectionNo INT,
			@dOpStatusSMS	varchar(5) = '0', @dOpRowId	bigint, @dOpDate date, @dOpCompNo int, @dOpMainDailySeqNo int = 0,
			@sdRefRowId		bigint, @sdSendDateTime datetime2, @sdStatus varchar(5), @sdAppsID varchar(50), @sdAppsStatus char(1), @sdAppReadStatus char(1), @sdSendSMS varchar(1),
			@sdSMSProvider  varchar(10), @sdTel varchar(500), @sdAgentCodeIn varchar(14), @sdLang varchar(5), @sdOutputFlag varchar(1), @sIsSunPeople char(1),
			@cRecipient		varchar(1000), @cRowId int, @csItem varchar(8000),@cSMSDtlItem varchar(8000),
			@tUseAppNotify	char(1), @tSetInternal AS nvarchar(1),
			@sSMSDtlTel VARCHAR(500),@sSMSDtlLang VARCHAR(5)
				  
	DECLARE @dMsgtbl TABLE(
		wRowNum	   INT ,
		wRefRowID  bigint              NULL,
		wLang      varchar(5)          NULL DEFAULT(''),
		wMessage   nvarchar(4000)      NULL
	);

	DECLARE  @dSmsTbl  AS TABLE(
		wRowNum INT ,
		RowID bigint,wCompNo int,wCageCodeIn varchar(14),wDate date,wCurDateTime datetime2(7),
	    wShift char(10),wSendGrp varchar(1000),wMessage nvarchar(4000),wSendDateTime datetime2(7),wType varchar(50),
	    wLineGrp nvarchar(10),wStatus char(1),wUpdBy bigint,wUpdDt datetime2(7),wRelatedAgentCodeIn varchar(1000),
	    wRoomId smallint,wIsSentUpLvl char(1),wBatchNo varchar(20),wAgentLevel smallint,wReferRid bigint,
	    wActionDt datetime2(7), wCRMTel varchar(500), wSendType VARCHAR(10),wLocationGrp VARCHAR(15),
		sDefaultMainCompNo INT ,wCompShiftDate DATE,wSmsStaffCage VARCHAR(800),wSectionNo INT
	);

	DECLARE  @dSmsTelDtlTbl  AS TABLE(
		wRowNum	INT ,wLang VARCHAR(5),wTelNo VARCHAR(500), wAgentCodeIn VARCHAR(1000),wIsSunPeople char(1)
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

	DECLARE  @dKeyValue TABLE(
	    wTableName   NVARCHAR(30),
	    wKey	NVARCHAR(100),
		wValue  NVARCHAR(3000),
		wValue1 VARCHAR(100),
		wValue2 VARCHAR(100)	
	)

	DECLARE  @dAgent TABLE(        
		RowID            BIGINT              NULL,
		wAgentCodeIn     VARCHAR(14)         NULL,
		wSmsSingleRoom   CHAR(1)             NULL,
		wWrittenLang     VARCHAR(50)           NULL
	);

	DECLARE  @dCountry TABLE(
	    WDialCode  VARCHAR(100)
	);

	DECLARE  @dAgentUOStatus TABLE(
	    wAgentCodeIn  VARCHAR(14),
		wUsrSMS_UOStatus VARCHAR(1),
		wUsrAPP_UOStatus VARCHAR(1)
	);

	DECLARE  @dSendTypeUOStatus TABLE(
	    wSMSDtlItem VARCHAR(8000),
		wUsrSMS_UOStatus VARCHAR(1),
		wUsrAPP_UOStatus VARCHAR(1),
		wIntAPP_SCStatus VARCHAR(1)
	);

	DECLARE  @dUsr TABLE(
	    RowID  BIGINT NULL,
	    wMessage NVARCHAR(4000)
	);

	DECLARE  @dSysTable TABLE(
	    wItemCode VARCHAR(50) NULL,
	    wValue NVARCHAR(3000)
	);


	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	EXEC sp_xml_preparedocument @sDocSmsHandle OUTPUT, @pSmsXML;
	EXEC sp_xml_preparedocument @sDocMsgHandle OUTPUT, @pSmsMsgXML;
	EXEC sp_xml_preparedocument @sDocSmsTelDtlHandle OUTPUT, @pSmsTelDtlXML;
	EXEC sp_xml_preparedocument @sDocKeyValueHandle OUTPUT, @pKeyValueXML;
	
	INSERT INTO @dMsgtbl(wRowNum, wRefRowID, wLang, wMessage)
		(SELECT ROW_NUMBER() OVER(ORDER BY wLang), wRefRowID, wLang, wMessage
			FROM OPENXML (@sDocMsgHandle, 'DataSet/Record', 1)
			WITH (wRefRowID bigint,wLang varchar(5),wMessage nvarchar(4000))
		);

	INSERT INTO @dSmsTbl(wRowNum, RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wSendGrp, wMessage, wSendDateTime, wType, wLineGrp, wStatus, wUpdBy, wUpdDt
		,wRelatedAgentCodeIn, wRoomId, wIsSentUpLvl, wBatchNo, wAgentLevel, wReferRid, wActionDt, wCRMTel, wSendType,wLocationGrp,sDefaultMainCompNo,wCompShiftDate,wSmsStaffCage,wSectionNo)
		(SELECT ROW_NUMBER() OVER(ORDER BY wCurDateTime), RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wSendGrp, wMessage, wSendDateTime, wType, wLineGrp, wStatus
			,wUpdBy, wUpdDt, wRelatedAgentCodeIn, wRoomId, wIsSentUpLvl, wBatchNo, wAgentLevel, wReferRid, wActionDt, wCRMTel, wSendType,wLocationGrp,sDefaultMainCompNo,wCompShiftDate,wSmsStaffCage,wSectionNo
			FROM OPENXML (@sDocSmsHandle, 'DataSet/Record', 1)
			WITH (RowID bigint,wCompNo int,wCageCodeIn varchar(14),wDate date,wCurDateTime datetime2(7),
				wShift char(1),wSendGrp varchar(1000),wMessage nvarchar(4000),wSendDateTime datetime2(7),wType varchar(50),
				wLineGrp nvarchar(10),wStatus char(1),wUpdBy bigint,wUpdDt datetime2(7),wRelatedAgentCodeIn varchar(1000),
				wRoomId smallint,wIsSentUpLvl char(1),wBatchNo varchar(20),wAgentLevel smallint,wReferRid bigint,
				wActionDt datetime2(7), wCRMTel varchar(500), wSendType VARCHAR(10),wLocationGrp VARCHAR(15),
				sDefaultMainCompNo INT ,wCompShiftDate DATE,wSmsStaffCage VARCHAR(800),wSectionNo INT));

	INSERT INTO @dSmsTelDtlTbl(wRowNum, wLang, wTelNo, wAgentCodeIn, wIsSunPeople)
		(SELECT ROW_NUMBER() OVER(ORDER BY wLang), wLang, wTelNo, wAgentCodeIn, wIsSunPeople
			FROM OPENXML (@sDocSmsTelDtlHandle, 'DataSet/Record', 1)
			WITH (wLang VARCHAR(5),wTelNo VARCHAR(500), wAgentCodeIn VARCHAR(1000), wIsSunPeople CHAR(1))
		);

	INSERT INTO @dKeyValue(wTableName, wKey, wValue, wValue1, wValue2)
		(SELECT wTableName, wKey, wValue, wValue1, wValue2
			FROM OPENXML (@sDocKeyValueHandle, 'DataSet/Record', 1)
			WITH (wTableName NVARCHAR(30), wKey VARCHAR(100), wValue NVARCHAR(3000), wValue1 VARCHAR(100), wValue2 VARCHAR(100))
		);

	INSERT INTO @dAgent(RowID, wAgentCodeIn, wSmsSingleRoom, wWrittenLang)
		(SELECT DISTINCT wValue, wKey, wValue1, wValue2
			FROM @dKeyValue
			WHERE wTableName = 'mAgent'
		);

    INSERT INTO @dCountry(WDialCode)
	    (SELECT DISTINCT mc.wDialCode FROM dbo.mCountry mc
		)

	INSERT INTO @dAgentUOStatus(wAgentCodeIn, wUsrSMS_UOStatus, wUsrAPP_UOStatus)
	    (SELECT DISTINCT wKey, wValue, wValue1
		    FROM @dKeyValue
			WHERE wTableName = 'AgentCodeIn_UOStatus'
		)

	INSERT INTO @dSendTypeUOStatus(wSMSDtlItem, wUsrSMS_UOStatus, wUsrAPP_UOStatus, wIntAPP_SCStatus)
	    (SELECT DISTINCT wKey, wValue, wValue1, wValue2
		    FROM @dKeyValue
			WHERE wTableName = 'SendType_UOStatus'
		)

	INSERT INTO @dUsr(RowID, wMessage)
		(SELECT DISTINCT wKey, wValue
			FROM @dKeyValue
			WHERE wTableName = 'mUsr'
		);

	INSERT INTO @dSysTable ( wItemCode, wValue )
		(SELECT DISTINCT wKey, wValue
			FROM @dKeyValue
			WHERE wTableName = 'mSysTable'
		);


	SELECT TOP 1 @tSetInternal = wValue FROM @dSysTable WHERE wItemCode = 'USE_SUNCITY_SMS_API';
	BEGIN TRY
		SELECT @sRecCount = COUNT(1) FROM @dSmsTbl;
		SELECT @sRecMsgCnt = COUNT(1) FROM @dMsgtbl;
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
		WHILE @sRuningIndex <= @sRecCount BEGIN ---  eSms list 循環
		
			SET @dOpStatusSMS = '0';
			EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT;

			SELECT @pRowID = RowID, @pMessage = wMessage, @pUpdBy = wUpdBy, @pStatus = wStatus, @pRoomId = wRoomId, @pCompNo = wCompNo, @pType = wType, @pReferRid = wReferRid
				,@pSendGrp = wSendGrp, @pLineGrp = wLineGrp, @pReAgentCodeIn = wRelatedAgentCodeIn, @pCRMTel = wCRMTel, @pIsSentUpLvl = wIsSentUpLvl, @pAgentLevel = wAgentLevel
				,@pSendType = wSendType, @dLocationGrp= wLocationGrp,@pDefaultMainCompNo=sDefaultMainCompNo,@pCompShiftDate=wCompShiftDate,@pSmsStaffCage=wSmsStaffCage,@pSectionNo = wSectionNo
				FROM @dSmsTbl WHERE wRowNum = @sRuningIndex;
						
			WHILE @sRuningMsgIndex <= @sRecMsgCnt BEGIN  -- eSMSMessage list 循環
				EXEC spa.GetRowId @pMainCompNo, @sMsgTableName, @sMsgRowId OUTPUT;
				SELECT @pMsgLang = wLang, @pMsgMessage = wMessage FROM @dMsgtbl WHERE wRowNum = @sRuningMsgIndex;
				INSERT INTO [dbo].[eSMSMessage] (RowID, wRefRowID, wLang, wMessage) VALUES (@sMsgRowId, @sRowID, @pMsgLang, @pMsgMessage);
				SET @sRuningMsgIndex = @sRuningMsgIndex + 1;
			END

			-- Add Update User
			IF CHARINDEX('<wUpdByCName>', @pMessage) > 0
				SELECT TOP 1 @pMessage = wMessage FROM @dUsr WHERE RowID = @pUpdBy;

			-- For Operate Tran Only (Get Status SMS status and 場次, Update 場次), Status = 'Q' Send SMS
			IF @pStatus = 'Q' AND @pType LIKE 'SMS_OPERATE_%' AND @pReferRid IS NOT NULL
			BEGIN
				SELECT @dOpRowId = NULL, @dOpDate = NULL, @dOpCompNo = NULL, @dOpMainDailySeqNo = NULL;
				--OP#4531 改為每場有可以轉變佔成比例 Updated On 2016-10-21
				SELECT TOP 1 @dOpRowId = otd.RowID, @dOpDate = otd.wDate, @dOpCompNo = otd.wCompNo, @dOpMainDailySeqNo = otd.wMainDailySeqNo 
					FROM dbo.eOperateTranDtl AS otd
					     INNER JOIN dbo.eOperateTranComp AS otc ON otd.wOperateTranRID = otc.wOperateTranRID AND otd.RowID = otc.wOperateTranDtlRID
						 INNER JOIN dbo.mOperateComp AS oc ON otc.wOperateCompRID = oc.RowID
					WHERE oc.wMain = 1 AND otd.RowID = @pReferRid;
				IF @dOpRowId IS NOT NULL 
				BEGIN
					IF ISNULL(@dOpMainDailySeqNo, 0) = 0
					BEGIN
						--SELECT @dLocationGrp = ISNULL(wLocationGrp, '') FROM dbo.mCompany WHERE wCompNo = @dOpCompNo;						
						EXEC [spa].[GetOperateDtlSeqNo]						
							@pDate			= @dOpDate,
							@pLocationGrp	= @dLocationGrp,
							@rtn			= @dOpMainDailySeqNo OUTPUT
						
						UPDATE dbo.eOperateTranDtl SET wMainDailySeqNo = @dOpMainDailySeqNo WHERE RowID = @dOpRowId;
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



			INSERT INTO dbo.eSMS (RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wSendGrp, wMessage, wSendDateTime, wType, wLineGrp, wStatus, wUpdBy, wUpdDt
				,wRelatedAgentCodeIn, wRoomId, wIsSentUpLvl, wBatchNo, wAgentLevel, wReferRid, wActionDt, wSendType)
				SELECT @sRowID, @pCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, @pSendGrp, @pMessage, wSendDateTime, @pType, wLineGrp, @pStatus, @pUpdBy, wUpdDt
					,wRelatedAgentCodeIn, @pRoomId, wIsSentUpLvl, wBatchNo, wAgentLevel, @pReferRid, wActionDt, @pSendType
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
				BEGIN
					UPDATE dbo.eOperateTranDtl SET wStatusSMS = (CASE WHEN CAST(wStatusSMS AS int) < CAST(@dOpStatusSMS AS int) THEN @dOpStatusSMS ELSE wStatusSMS END) 
						WHERE RowID = @pReferRid;

					--營運Lst中wStatusSMS 需要分局 2017-04-18
					IF ISNULL(@pSectionNo,0) > 0
					BEGIN
						UPDATE otds 
						SET otds.wStatusSMS = (CASE WHEN CAST(otds.wStatusSMS AS int) < CAST(@dOpStatusSMS AS int) THEN @dOpStatusSMS ELSE otds.wStatusSMS END)
						FROM dbo.eOperateTranDtlSection otds
                        WHERE wOperateTranDtlRID = @pReferRid AND wSectionNo = @pSectionNo
					END

					--如果是結算的話，eOperateTranDtl和eOperateTranDtlSection中的wStatusSMS都得Set為結算 --2017-04-18
					IF @pType LIKE 'SMS_OPERATE_SETTLE_CU%'
					BEGIN
						DECLARE @sOperateTranRID BIGINT
						SELECT @sOperateTranRID = wOperateTranRID
						FROM dbo.eOperateTranDtl
						WHERE RowID = @pReferRid

						UPDATE otd
						SET otd.wStatusSMS = '3'
						FROM dbo.eOperateTranDtl otd
						WHERE otd.wOperateTranRID = @sOperateTranRID
						
						UPDATE otds
						SET otds.wStatusSMS = '3'
						FROM dbo.eOperateTranDtlSection otds
						WHERE otds.wOperateTranRID = @sOperateTranRID 	
					END
				END
								
				DECLARE curSend CURSOR FOR 
				SELECT item, RowId FROM dbo.fnSplit(@pSendGrp, ';') WHERE ISNULL(item, '') <> '' ORDER BY RowId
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
						--																						WHERE ISNULL(item, '') <> '' AND RowId = @cRowId))
						--														 , ISNULL(a.wTelSMS_OpIntroducer, '')) -- 營運來貨人Tel號碼
						--			ELSE ISNULL(wTelSMS, '') -- 存款號碼
						--		  END	
						----------------------------------------------------					
						FROM @dAgent AS a WHERE a.wAgentCodeIn = @cRecipient;

					IF @pRowID IS NOT NULL
					BEGIN
						IF @pType LIKE 'SMS_OPERATE_%'   -- 營運股東Tel號碼
						BEGIN
							SELECT TOP 1 @sdSendSMS = wSendSMS, @sdOutputFlag = '2', @tUseAppNotify = wUseAppNotify
								FROM dbo.mOperateCompDtl 
								WHERE wAgentCodeIn = @cRecipient
									  AND wOperateCompRID = (SELECT item FROM dbo.fnSplit(@pReAgentCodeIn, ';') WHERE ISNULL(item, '') <> '' AND RowId = @cRowId);

							IF @tUseAppNotify = 'Y'  --插入数据
							BEGIN
								EXEC [spa].[SetSMSDtl]
								--(
								    @pKeyValueXML     = @pSMSDtlKeyValueXML,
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
	
									@pMainCompNo	  = @pMainCompNo,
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
														FROM @dSysTable
														WHERE wItemCode IN ('OVERSEA_STAFF_SMS','OVERSEA_MANAGE_TOURSMS','FOREIGN_MANAGE_MARKER_SMS','MARKETING_STAFF_SMS')
															  --AND wType IN ('SYS', 'SYS_SMS','COMP_CTRL') --這部分已經放到RollsMary-->OP_GetValue_SetProcessSMS
														--ORDER BY RowID FOR XML PATH('')), 1, 0, '+853-66660003')) LIKE '%'+  @sdTel +'%' THEN 'INT'
														FOR XML PATH('')), 1, 0, '+853-66660003')) LIKE '%'+  @sdTel +'%' THEN 'INT' 
												 ELSE @sdSMSProvider END);
					END

					-- Tel# formatting depends on SMS provider
					IF (SELECT TOP 1 wValue FROM @dSysTable WHERE wItemCode = 'SMS_PROVIDER') = 'UO'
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
						
						-- Suncity Copy & SMS RoomId Setting
						IF (SELECT TOP 1 wValue FROM @dSysTable WHERE wItemCode = 'COMPANY_GROUP_ID') = 'SUNCITY'
						BEGIN
							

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
										FROM @dSysTable WHERE wItemCode = 'SHARE_CHANGE_MANAGE_SMS';
										
						END
						UPDATE dbo.eSMS SET wRoomId = ISNULL(@pRoomId, wRoomId) WHERE dbo.eSMS.RowID = @sRowID
					END

					--INSERT eSMSDtl
					/*carey comment this code for rollex, not use in rollsmary
					IF @pType LIKE 'SMS_OPERATE_%'
					BEGIN
						--Tel
						IF ISNULL(@sdTel,'') = ''
						BEGIN
							SELECT @sdTel = wValue
								FROM @dKeyValue
								WHERE wTableName = 'eUsrSMSTel'
						END
						EXEC [spa].[SetSMSDtl]
						--(
						    @pKeyValueXML     = @pSMSDtlKeyValueXML,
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
								
							@pMainCompNo	  = @pMainCompNo,
							@pErrCode		  = @pErrCode OUTPUT,
							@pErrMsg		  = @pErrMsg OUTPUT;
						--);
					END
					ELSE*/
					BEGIN
					--Remark By Thomas For Not Use Agent Tel
						-- Send Sms one Tel by one Tel because of embeding Serial number to message content
						--DECLARE curSignal CURSOR FOR 
						--SELECT item FROM dbo.fnSplit(@sdTel, ',') WHERE ISNULL(item, '') <> ''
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
								SELECT @sSMSDtlLang = a.wLang, @sSMSDtlTel = a.wTelNo, @sIsSunPeople = a.wIsSunPeople FROM 
									(SELECT ROW_NUMBER() OVER(ORDER BY wLang) AS wRowNum, wLang, wTelNo, wIsSunPeople FROM @dSmsTelDtlTbl WHERE  ISNULL(wAgentCodeIn,'') = '' OR  wAgentCodeIn = @sdAgentCodeIn OR wAgentCodeIn = @cRecipient) AS a 
									WHERE a.wRowNum = @sRuningTelIndex;
							
								;WITH c AS (
									SELECT REPLACE(@sSMSDtlTel, '+'+ CAST(wDialCode AS varchar(20)), '+'+ CAST(wDialCode AS varchar(20)) + '-') AS tel, CAST(wDialCode AS varchar(20)) AS dialcode
										,ROW_NUMBER() OVER(ORDER BY wDialCode) AS wRowNum
									FROM @dCountry WHERE @sSMSDtlTel LIKE '%+'+ CAST(wDialCode AS varchar(10)) +'%'
									UNION ALL
									SELECT REPLACE(c.tel, '+'+ y.dialcode, '+'+ y.dialcode + '-') AS tel , c.dialcode, y.wRowNum 
									FROM (SELECT CAST(wDialCode AS varchar(20)) AS dialcode, ROW_NUMBER() OVER(ORDER BY wDialCode) AS wRowNum  
											FROM @dCountry WHERE @sdTel LIKE '%+'+ CAST(wDialCode AS varchar(10)) +'%') AS y 
											INNER JOIN c ON y.wRowNum = c.wRowNum -1
									)
								SELECT @sSMSDtlTel = REPLACE(REPLACE(tel, '--', '-'), ' ', '') FROM c WHERE LEN(tel) = (SELECT MAX(LEN(tel)) FROM c) GROUP BY tel;
									DECLARE cuTelDtl CURSOR FOR 
									SELECT item FROM dbo.fnSplit(@sSMSDtlTel, ',') WHERE ISNULL(item, '') <> ''
									OPEN cuTelDtl 
									FETCH NEXT FROM cuTelDtl INTO @cSMSDtlItem
									WHILE @@FETCH_STATUS = 0 BEGIN
										SET @sSMSDtlTel = @cSMSDtlItem;					

										DECLARE @sUsrSMS_UOStatus varchar(1) = 'A'
										DECLARE @sUsrAPP_UOStatus varchar(1) = 'A'
										DECLARE @sIntAPP_SCStatus varchar(1) = 'A'

										DECLARE @sUATSendSunPeople char(1) = 'T'
										SELECT TOP 1 @sUATSendSunPeople = mlu.wActive FROM dbo.mLookUp mlu WHERE mlu.wType = 'OPERATESMS_TEST' AND mlu.wCode = 'UAT_SUNPEOPLE'

										IF ISNULL(@pAgentLevel, 0) <> 99 or @pSendType = 'CUST' BEGIN

											--- @sUsrSMS_UOStatus='Y' - Send SMS
											--SELECT 
											--	@sUsrSMS_UOStatus = (CASE WHEN count(*) > 0 THEN euss.wStatus ELSE 'A' END)
											--FROM 
											--	dbo.eUsrSMSGroupSet euss INNER JOIN dbo.mUsrSMSGroup mus ON mus.wSMSGrp = euss.wSMSGrp
											--WHERE 
											--	mus.wType = 'AGENT'
											--	AND euss.wAgentCodeIn = @sdAgentCodeIn
											--	AND euss.wOutputType = 'SMS_UO'
											--	AND mus.wSMSType = @pType
											--GROUP BY euss.wStatus

											--- @sUsrAPP_UOStatus='Y' - Send UO APP
											--SELECT 
											--	@sUsrAPP_UOStatus = (CASE WHEN count(*) > 0 THEN euss.wStatus ELSE 'A' END)
											--FROM 
											--	dbo.eUsrSMSGroupSet euss INNER JOIN dbo.mUsrSMSGroup mus ON mus.wSMSGrp = euss.wSMSGrp
											--WHERE 
											--	mus.wType = 'AGENT'
											--	AND euss.wAgentCodeIn = @sdAgentCodeIn
											--	AND euss.wOutputType = 'APP_UO'
											--	AND mus.wSMSType = @pType
											--GROUP BY euss.wStatus

											--- @sUsrSMS_UOStatus='Y' - Send SMS
											--- @sUsrAPP_UOStatus='Y' - Send UO APP
											SELECT TOP 1 @sUsrSMS_UOStatus = wUsrSMS_UOStatus, @sUsrAPP_UOStatus = wUsrAPP_UOStatus
											FROM @dAgentUOStatus
											WHERE wAgentCodeIn = @sdAgentCodeIn
																					
											--- Send SMS	
											IF @sUsrSMS_UOStatus != 'A' And @sUsrAPP_UOStatus != 'A' AND @pSendType = 'AGENT'
												SET @sdSendSMS = 'N';

	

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
												EXEC [spa].[SetSMSDtl]
								--(
								                @pKeyValueXML     = @pSMSDtlKeyValueXML,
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
												@pErrCode		  = @pErrCode OUTPUT,
												@pErrMsg		  = @pErrMsg OUTPUT;
														--);

												IF @sUATSendSunPeople = 'Y' BEGIN
													SET @sdSMSProvider = 'SUNPPL'
													SET @sdSendSMS = 'Y';
													SET @cSMSDtlItem = REPLACE(REPLACE(@cSMSDtlItem, '-', ''), '+', '')
													DECLARE @sSunPeopleGrp varchar(50) = '=bw5AD'
													SET @sSunPeopleGrp = CASE WHEN (@cSMSDtlItem = '=bw5AC' OR @cSMSDtlItem = '=bw5AF' OR @cSMSDtlItem = '=bw5AG' OR @cSMSDtlItem = '=bw5AH') THEN @cSMSDtlItem ELSE '=bw5AD' END;
													EXEC [spa].[SetSMSDtl]
								--(
													@pKeyValueXML     = @pSMSDtlKeyValueXML,
													@pRefRowID        = @sdRefRowId,
													@pAgentCodeIn     = @sdAgentCodeIn,
													@pTel             = @sSunPeopleGrp,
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
													@pErrCode		  = @pErrCode OUTPUT,
													@pErrMsg		  = @pErrMsg OUTPUT;
												END
										END
										ELSE BEGIN
											--- @sUsrSMS_UOStatus='Y' - Send SMS
											SET @sUsrSMS_UOStatus = 'A'
											SET @sUsrAPP_UOStatus = 'A'
											SET @sIntAPP_SCStatus = 'A'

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

											SELECT TOP 1 @sUsrSMS_UOStatus = wUsrSMS_UOStatus, @sUsrAPP_UOStatus = wUsrAPP_UOStatus, @sIntAPP_SCStatus = wIntAPP_SCStatus
											FROM @dSendTypeUOStatus
																					
											--- Send SMS	
											IF @sUsrSMS_UOStatus != 'A' And @sUsrAPP_UOStatus != 'A'
												SET @sdSendSMS = 'N';

											-- Special for this 華哥Tel No not recevice Rolling Cash SMS (20151219 marco)
											IF @cSMSDtlItem like N'%852-96963300%' And @pType In ('SMS_ROLLING_CASH','SMS_ROLLING_CASH_RTN') BEGIN																							
												SET @sdSendSMS = 'N';
											END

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
											SET @sdSMSProvider = 'UO'
											IF ISNULL(@sIsSunPeople,'') <> 'A' --@sIsSunPeople = 'A' 即表示要send manage sms for sunpeople opsman   R#39820 營運管理 層訊息發送到OPSMAN
											BEGIN
												EXEC [spa].[SetSMSDtl]
								--(
								                @pKeyValueXML     = @pSMSDtlKeyValueXML,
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
												@pErrCode		  = @pErrCode OUTPUT,
												@pErrMsg		  = @pErrMsg OUTPUT;
														--);
											END
											ELSE
											BEGIN
												SET @sdSMSProvider = 'SUNPPL_OPSMAN' --2017-11-15 R#39820,營運管理層訊息發送到OpsMAN（營運幫SunPeople）
												SET @sdSendSMS = 'Y';
												SET @cSMSDtlItem = REPLACE(REPLACE(@cSMSDtlItem, '-', ''), '+', '')
												EXEC [spa].[SetSMSDtl]
								--(
												@pKeyValueXML     = @pSMSDtlKeyValueXML,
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
												@pErrCode		  = @pErrCode OUTPUT,
												@pErrMsg		  = @pErrMsg OUTPUT;
											END

											IF @sIntAPP_SCStatus = 'A' BEGIN
												SET @sdSMSProvider = 'INT'
												SET @sdSendSMS = 'Y';
												EXEC [spa].[SetSMSDtl]
								--(
								                @pKeyValueXML     = @pSMSDtlKeyValueXML,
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
												@pErrCode		  = @pErrCode OUTPUT,
												@pErrMsg		  = @pErrMsg OUTPUT;
											END

											IF @sUATSendSunPeople = 'Y' BEGIN
												SET @cSMSDtlItem = REPLACE(REPLACE(@cSMSDtlItem, '-', ''), '+', '') --2017-05-10,Candy反映UAT營運收不到管理層信息，發現寫到eSMSDtl的沒有SMSProvider='SUNPPL',只是多了一條'INT'，因此修改，先Replate再去判斷
												--管理層傳進的@cSMSDtlItem為 "+=bw5AE"
												IF @cSMSDtlItem = '=bw5AC' OR @cSMSDtlItem = '=bw5AF' OR @cSMSDtlItem = '=bw5AG' OR @cSMSDtlItem = '=bw5AH' OR @cSMSDtlItem = '=bw5AE'
												SET @sdSMSProvider = 'SUNPPL'
												SET @sdSendSMS = 'Y';
												--SET @cSMSDtlItem = REPLACE(REPLACE(@cSMSDtlItem, '-', ''), '+', '') --2017-05-10,Candy反映UAT營運收不到管理層信息，發現寫到eSMSDtl的沒有SMSProvider='SUNPPL',只是多了一條'INT'，因此修改，先Replate再去判斷
												EXEC [spa].[SetSMSDtl]
								--(
												@pKeyValueXML     = @pSMSDtlKeyValueXML,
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
												@pErrCode		  = @pErrCode OUTPUT,
												@pErrMsg		  = @pErrMsg OUTPUT;
											END

										END
										
    									FETCH NEXT FROM cuTelDtl INTO @cSMSDtlItem
									END 
									CLOSE cuTelDtl
									DEALLOCATE cuTelDtl

								SET @sRuningTelIndex = @sRuningTelIndex + 1;
							END
							
						END

						DECLARE curSuncity CURSOR FOR 
						SELECT wRefRowID, wAgentCodeIn, wTel, wSendDateTime, wStatus, wLang, wAppsID, wAppsStatus, wAppReadStatus, wSendSMS, wSMSProvider, wOutputFlag FROM @dSunTbl
						OPEN curSuncity 
						FETCH NEXT FROM curSuncity INTO @sdRefRowId, @sdAgentCodeIn, @sdTel, @sdSendDateTime, @sdStatus, @sdLang, @sdAppsID, @sdAppsStatus, @sdAppReadStatus, @sdSendSMS, @sdSMSProvider, @sdOutputFlag
						WHILE @@FETCH_STATUS = 0 BEGIN
						SET @sdLang = CASE WHEN isnull(@sdLang,'') = '' THEN 'HKG' ELSE @sdLang END;
							EXEC [spa].[SetSMSDtl]
							--(
							    @pKeyValueXML     = @pSMSDtlKeyValueXML,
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
	
								@pMainCompNo	  = @pMainCompNo,
								@pErrCode		  = @pErrCode OUTPUT,
								@pErrMsg		  = @pErrMsg OUTPUT;
							--);

    						FETCH NEXT FROM curSuncity INTO @sdRefRowId, @sdAgentCodeIn, @sdTel, @sdSendDateTime, @sdStatus, @sdLang, @sdAppsID, @sdAppsStatus, @sdAppReadStatus, @sdSendSMS, @sdSMSProvider, @sdOutputFlag
						END 
						CLOSE curSuncity
						DEALLOCATE curSuncity

					END
    				FETCH NEXT FROM curSend INTO @cRecipient, @cRowId
				END 
				CLOSE curSend
				DEALLOCATE curSend				
			END

			UPDATE dbo.eSMS SET wCompNo = ISNULL(@pCompNo, wCompNo), wSendGrp = ISNULL(@pSendGrp, wSendGrp), wMessage = ISNULL(@pMessage, wMessage), wType = ISNULL(@pType, wType)
				,wLineGrp = ISNULL(@pLineGrp, wLineGrp), wStatus = ISNULL(@pStatus, wStatus), wUpdBy = ISNULL(@pUpdBy, wUpdBy)
				,wRelatedAgentCodeIn = ISNULL(@pReAgentCodeIn, wRelatedAgentCodeIn), wRoomId = ISNULL(@pRoomId, wRoomId), wIsSentUpLvl = ISNULL(@pIsSentUpLvl, wIsSentUpLvl)
				,wAgentLevel = ISNULL(@pAgentLevel, wAgentLevel), wReferRid = ISNULL(@pReferRid, wReferRid), wSendType = ISNULL(@pSendType, wSendType)			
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
	        @sProcedureName VARCHAR(100),
	        @sRtnCodeLog INT,
	        @sErrMessageLog NVARCHAR(4000)
	        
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
	  	EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
	
	EXEC sp_xml_removedocument @sDocSmsHandle;
	EXEC sp_xml_removedocument @sDocMsgHandle;
	EXEC sp_xml_removedocument @sDocSmsTelDtlHandle;
END
GO
