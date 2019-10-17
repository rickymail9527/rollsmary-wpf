SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Stored Procedure

CREATE PROCEDURE [spa].[SetWinLoss_PLACE_Offline] (
	/*
		版面: 場面app
	*/
	@pXML XML,
	@pActionType CHAR(1), -- I/U/D
	@pMainCompNo INT,
	@pNonceToken VARCHAR(64),
	@pOfflineParamUpdateXML	XML OUTPUT,
	@pOfflineRIDMappingXML XML OUTPUT,
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sBeginTranCount INT = 0
	DECLARE @sTempRID BIGINT = - 1
	------------
	DECLARE @sRollTranRowID BIGINT
	DECLARE @sCustWinLossRowID BIGINT
	DECLARE @sCompNo INT
	DECLARE @sCageCodeIn VARCHAR(14)
	DECLARE @sRollTranNo VARCHAR(14)
	DECLARE @sDate DATETIME
	DECLARE @sCustName NVARCHAR(30)
	DECLARE @sIDNo VARCHAR(30)
	DECLARE @sIDType VARCHAR(30)
	DECLARE @sIsCertification CHAR(1)
	DECLARE @sCapitalRemark NVARCHAR(1000)
	DECLARE @sLeaveRemark NVARCHAR(200)
	DECLARE @sCustRemark NVARCHAR(200)
	DECLARE @sLikeRemark NVARCHAR(200)
	DECLARE @sStartTime DATETIME2(7)
	DECLARE @sEndTime DATETIME2(7)
	DECLARE @sWinLoss NUMERIC(18, 4)
	DECLARE @sTableCodeIn VARCHAR(14)
	DECLARE @sRealStartTime DATETIME2(7)
	DECLARE @sRealEndTime DATETIME2(7)
	DECLARE @sStatus CHAR(1)
	DECLARE @sRemark NVARCHAR(200)
	DECLARE @sUpdBy BIGINT
	DECLARE @sUpdDt DATETIME2(7)
	DECLARE @sCapitalAmt NUMERIC(18, 4)
	DECLARE @sCustomerRowID BIGINT
	DECLARE @sRollingAmt NUMERIC(18, 4)
	DECLARE @sBatchNo VARCHAR(14)
	DECLARE @sCurrCode VARCHAR(3)
	DECLARE @sFxRate NUMERIC(12, 6)
	DECLARE @sOperateType VARCHAR(5)
	DECLARE @sPlayType VARCHAR(10)
	DECLARE @sRouteUsrID VARCHAR(50)
	DECLARE @sRouteSessionID VARCHAR(50)
	DECLARE @sAgentType VARCHAR(15)
	DECLARE @sAgentCodeIn VARCHAR(14)
	DECLARE @sAgentNickName	NVARCHAR(80)
	DECLARE @sFeatureRemark NVARCHAR(200)
	DECLARE @sGroup VARCHAR(10)
	DECLARE @sDocHandle INT
	DECLARE @sCurrRate NUMERIC(12, 6)
	DECLARE @sShiftDateTime DATETIME2(7)
	DECLARE @sShift CHAR(1)
	DECLARE @sSettleYearMth VARCHAR(6)
	DECLARE @sChipCode VARCHAR(10)
	DECLARE @sAgentStaffName NVARCHAR(50)
	DECLARE @sAgentStaffName_ORI NVARCHAR(50)
	DECLARE @sPeriodCodeIn VARCHAR(14)
	DECLARE @sSeatID INT
	DECLARE @sRelateCustWLTranRID BIGINT
	DECLARE @sXMLStr NVARCHAR(MAX)
	DECLARE @sIsShareGame CHAR(1)
	DECLARE @sIsGambleTableUp CHAR(1)
	DECLARE @sGambleTableUpAmt NUMERIC(18,4)
	DECLARE @sPotentialSMS CHAR(1)
	DECLARE @sSeatType VARCHAR(5)
	DECLARE @sOccupiedTable CHAR(1)
	DECLARE @sGunterLogin VARCHAR(30)
	DECLARE @sGunterPassword VARCHAR(30)
	DECLARE @sSMSRemark nvarchar(200), @sShowSMSRemark char(1)

	DECLARE @sTelbSessionID BIGINT

	DECLARE @sTripRid BIGINT,
			@sThisTableName VARCHAR(200) = 'eTripDtl',
			@sTripDtlRid BIGINT,
			@sLoactionGrp VARCHAR(15)	

	DECLARE @sIsRollTranAdded BIT = 0
	DECLARE @sTmpShiftDate DATE

	--20171010 客人詳細 新修改 
    DECLARE	@sIpadWinLoss NUMERIC(18,4),
			@sIpadStatus CHAR(1),
			@sIpadEndTime datetime2,
			@sIpadRemark NVARCHAR(800),
			@sIpadCapitalRemark NVARCHAR(2000),
			@sIpadLeaveRemark NVARCHAR(400)

	DECLARE @sMDAgentType NVARCHAR(15),
			@sOpenSMSStatus CHAR(1)

	DECLARE @wGuid VARCHAR(30)

	Create table #sAgentSet
	(
		wAgentCodeIn varchar(14)
	);

	CREATE TABLE #sDataSet_OfflineRIDMapping (
		RowID BIGINT ,
		wHeadTranDtlRID BIGINT ,
		wTailTranDtlRID BIGINT ,
		wTableName VARCHAR(50) ,
		wOfflineRID BIGINT ,
		wMappingStr VARCHAR(50) ,
		wOnlineRID BIGINT,
		wIsDeleted CHAR(1)
		);
	DECLARE @sRtnXML AS XML;

	BEGIN TRY
		 -- SELECT @sCustWinLossRowID AS wCustWinLossRowID
		SET @sBeginTranCount = @@trancount;

		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN
		END

		/*----------
		Get XML data
		-----------*/
		EXEC sp_xml_preparedocument @sDocHandle OUTPUT,
			@pXML

		SELECT *
		INTO #sSetWinLossDataSet
		FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
				RowID BIGINT,
				wCompLocation VARCHAR(50),
				wCompLocationGrp VARCHAR(15),
				wCompNo INT,
				wCageCodeIn VARCHAR(14),
				wRollTranNo VARCHAR(14),
				wDate DATE,
				wCustName NVARCHAR(30),
				wIDNo VARCHAR(30),
				wIsCertification CHAR(1),
				wIDType VARCHAR(30),
				wCapitalAmt NUMERIC(18, 4),
				wCapitalRemark NVARCHAR(1000),
				wLeaveRemark NVARCHAR(200),
				wCustRemark NVARCHAR(200),
				wLikeRemark NVARCHAR(200),
				wStartTime DATETIME2(7),
				wEndTime DATETIME2(7),
				wWinLoss NUMERIC(18, 4),
				wWinLossHKD NUMERIC(31, 10),
				wTableCodeIn VARCHAR(14),
				wRealStartTime DATETIME2(7),
				wCurrCode VARCHAR(3),
				wFxRate NUMERIC(12, 6),
				wOperateType VARCHAR(5),
				wPlayType VARCHAR(10),
				wRealEndTime DATETIME2(7),
				wStatus CHAR(1),
				wRemark NVARCHAR(200),
				wUpdBy BIGINT,
				wUpdDt DATETIME2(7),
				wAgentCodeIn VARCHAR(14),
				wAgentCode NVARCHAR(20),
				wCardCode NVARCHAR(5),
				wLineGrp NVARCHAR(10),
				wViewGrp VARCHAR(50),
				wAgentCName NVARCHAR(30),
				wAgentEName NVARCHAR(40),
				wAgentNickName	NVARCHAR(80),
				wCreateDate DATETIME2(7),
				wAccountType VARCHAR(10),
				wSort1 NVARCHAR(20),
				wSort2 NVARCHAR(20),
				wSort3 NVARCHAR(20),
				wMthInterestAmt NUMERIC(38, 6),
				wShareAmt NUMERIC(18, 4),
				wStoreCashChip NUMERIC(38, 6),
				wCustomerRid BIGINT,
				wAgentStaffName NVARCHAR(50),
				wUpdByCName NVARCHAR(30),
				wCompCName NVARCHAR(30),
				wRollingAmt NUMERIC(18, 4),
				wBatchNo VARCHAR(14),
				wAgentCode_Display NVARCHAR(30),
				wTableName NVARCHAR(30),
				wRoomCName NVARCHAR(50),
				wEliteCodeIn VARCHAR(14),
				wIsOperateTran CHAR(1),
				wOperateTranDtlRID BIGINT,
				wOpStatusOperate VARCHAR(5),
				wOpStatusPlace VARCHAR(5),
				wOpAmount NUMERIC(18, 4),
				wOpRolling NUMERIC(18, 4),
				wOpWinLoss NUMERIC(18, 4),
				wRouteUsrID VARCHAR(50),
				wRouteSessionID VARCHAR(50),
				wRefNoBPlay VARCHAR(200),
				wBPlaySeqNo INT,
				wAgentType VARCHAR(15),
				wChipCode VARCHAR(10),
				wSeatID INT,
				wRelateCustWLTranRID BIGINT,
				wIsShareGame CHAR(1),
				wIsGambleTableUp CHAR(1),
				wGambleTableUpAmt NUMERIC(18,4),
				wPotentialSMS CHAR(1),
				wSeatType VARCHAR(5),
				wOccupiedTable CHAR(1),
				wGunterLogin VARCHAR(30),
				wGunterPassword VARCHAR(30),
				wSMSRemark nvarchar(200),
				wShowSMSRemark char(1),
				
				--20171010 客人詳細 新修改
				wIpadWinLoss NUMERIC(18,4),
				wIpadStatus CHAR(1),
				wIpadEndTime datetime2,
				wIpadRemark NVARCHAR(800),
				wIpadCapitalRemark NVARCHAR(2000),
				wIpadLeaveRemark NVARCHAR(400),

				wMDAgentType NVARCHAR(15),
				wOpenSMSStatus CHAR(1),
				wGuid VARCHAR(30)
				)

		SELECT TOP 1 @sCustomerRowID = ds.wCustomerRid,
			@sAgentCodeIn = ds.wAgentCodeIn,
			@sAgentNickName = ds.wAgentNickName,
			@sFeatureRemark = ds.wCustRemark,
			@sCurrCode = ds.wCurrCode,
			@sSettleYearMth = LEFT(CONVERT(VARCHAR, ds.wDate, 112), 6),
			@sChipCode = ds.wChipCode,
			@sAgentStaffName = ds.wAgentStaffName,
			@sBatchNo = ds.wBatchNo,
			/*---------
			eCustWinLoss
			----------*/
			@sCustWinLossRowID = ds.RowID,
			@sCompNo = ds.wCompNo,
			@sCageCodeIn = ds.wCageCodeIn,
			@sRollTranNo = ds.wRollTranNo,
			@sDate = ds.wDate,
			@sCustName = ds.wCustName,
			@sIDNo = ds.wIDNo,
			@sIsCertification = ds.wIsCertification,
			@sIDType = ds.wIDType,
			@sCapitalRemark = ds.wCapitalRemark,
			@sLeaveRemark = ds.wLeaveRemark,
			@sCustRemark = ds.wCustRemark,
			@sLikeRemark = ds.wLikeRemark,
			@sStartTime = ds.wStartTime,
			@sEndTime = ds.wEndTime,
			@sWinLoss = ds.wWinLoss,
			@sTableCodeIn = ds.wTableCodeIn,
			@sRealStartTime = ds.wRealStartTime,
			@sRealEndTime = ds.wRealEndTime,
			@sStatus = ds.wStatus,
			@sRemark = ds.wRemark,
			@sUpdBy = ds.wUpdBy,
			@sUpdDt = ds.wUpdDt,
			@sCapitalAmt = ds.wCapitalAmt,
			@sCustomerRowID = ds.wCustomerRid,
			@sRollingAmt = ds.wRollingAmt,
			@sBatchNo = ds.wBatchNo,
			@sCurrCode = ds.wCurrCode,
			@sFxRate = ds.wFxRate,
			@sOperateType = ds.wOperateType,
			@sPlayType = ds.wPlayType,
			@sRouteUsrID = ds.wRouteUsrID,
			@sRouteSessionID = ds.wRouteSessionID,
			@sAgentType = ds.wAgentType,
			@sSeatID = ds.wSeatID,
			@sSeatType = ds.wSeatType,
			@sOccupiedTable = ds.wOccupiedTable,
			@sGunterLogin = ds.wGunterLogin,
			@sGunterPassword = ds.wGunterPassword,

			/*-------
			eRollTran
			--------*/
			@sChipCode = ds.wChipCode,
			@sRelateCustWLTranRID = ds.wRelateCustWLTranRID,
			@sIsShareGame = wIsShareGame,
			@sIsGambleTableUp = wIsGambleTableUp,
			@sGambleTableUpAmt = wGambleTableUpAmt,
			@sPotentialSMS = wPotentialSMS,
			@sSMSRemark = wSMSRemark,
			@sShowSMSRemark = wShowSMSRemark,

			--20171010 客人詳細 新修改
			@sIpadWinLoss = ds.wIpadWinLoss,
			@sIpadRemark = ds.wIpadRemark,
			@sIpadStatus = ds.wIpadStatus,
			@sIpadEndTime = ds.wIpadEndTime,
			@sIpadCapitalRemark = ds.wIpadCapitalRemark,
			@sIpadLeaveRemark = ds.wIpadLeaveRemark,
			@sMDAgentType = ds.wMDAgentType,
			@sOpenSMSStatus = ds.wOpenSMSStatus,
			@wGuid = ds.wGuid
		FROM #sSetWinLossDataSet ds

		DECLARE @sLogTraceTime NVARCHAR(MAX), @sLogTracePrevTime DATETIME2, @sLogTraceCurTime DATETIME2, @sLogTraceBeginTranTime DATETIME2, @sLogTraceDuration numeric(12,3), @sLogStartTime datetime
		DECLARE @sLogRtnCode int, @sLogErrMsg nvarchar(2000)
		--DECLARE @sProcessGuid uniqueidentifier
		--SET @sProcessGuid=newid()

		/* Trace Time */
		set @sLogStartTime =getdate()
		SET @sLogTraceCurTime = @sLogStartTime
		SET @sLogTraceTime = ' Begin of SP (' + @sAgentCodeIn + ',' + CAST(@sCustWinLossRowID AS varchar(20)) + ') : ' 
							+ CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + char(13) + char(10) -- trace time

		CREATE TABLE #sMDAgentLst
		(
		  wAgentCodeIn VARCHAR(14) ,
		  wUpdDt DATETIME2(7)
		);

		INSERT INTO #sMDAgentLst (wAgentCodeIn, wUpdDt) EXEC RollsMary.spq.GetMDAgentLst;

		-- Check SeatID
		IF (ISNULL(@sTableCodeIn, '') != '') 
		BEGIN
			IF (SELECT COUNT(ecwlt.RowID) FROM RollsMary_Offline.dbo.eCustWinLossTran ecwlt
				INNER JOIN RollsMary_Offline.dbo.eCustWinLossDtl ecwld
					ON ecwld.wCustWinLossTranRID = ecwlt.RowID
				WHERE 
					ecwlt.RowID != @sCustWinLossRowID
					AND ecwlt.wSeatType = @sSeatType
					AND ecwlt.wTableCodeIn = @sTableCodeIn
					AND ecwld.wSeatID = @sSeatID
					AND ecwlt.wStatus = 'O') > 0
			BEGIN 
				SET @pErrCode = 1
				SET @pErrMsg = N'這位置已有客人, 請重新選擇'
				RAISERROR (@pErrMsg, 11, 1)
			END 
		END

		IF (@sIsCertification = 'Y' AND (ISNULL(@sIDNo, '') = '' OR ISNULL(@sIDType, '') = ''))
		BEGIN
			SET @pErrCode = 1
			SET @pErrMsg = N'如實名登記, 必須填入ID號碼, 證件類型'
			RAISERROR (@pErrMsg, 11, 1)
		END

		IF (SELECT DATEDIFF(SECOND, ecwlt.wUpdDt, @sUpdDt) FROM  RollsMary_Offline.dbo.eCustWinLossTran ecwlt WHERE ecwlt.RowID = @sCustWinLossRowID) <> 0 AND @pActionType = 'U'
		BEGIN
			SET @pErrCode = 1
			SET @pErrMsg = N'系統偵測到有數據更新, 請重新進入版面';
			RAISERROR (@pErrMsg, 11, 1);	
		END
		/*2018-08-08 OP#20990  
		   1. 入場時間< 離場時間 < 現在時間
		   2. 截更時間< 離場時間 < 現在時間
		   1 同 2 都要CHECK
        */
		IF (ISNULL(@sEndTime, '') <> '' AND @sEndTime < @sStartTime)
		BEGIN
			SET @pErrCode = 1
			SET @pErrMsg = N'離場時間不能早於開場時間';
			RAISERROR (@pErrMsg, 11, 1)
		END

		IF (ISNULL(@sEndTime, '') <> '' AND @sEndTime < (SELECT TOP 1 wEndDateTime FROM RollsMary.dbo.ePlaceShift where wCompNo = @sCompNo AND wCageCodeIn = @sCageCodeIn AND wDate = @sDate))
		BEGIN
			SET @pErrCode = 1
			SET @pErrMsg = N'離場時間不可少於上一次截更時間';
			RAISERROR (@pErrMsg, 11, 1)
		END

	   --IF (ISNULL(@sEndTime, '') <> '' AND RollsMary.dbo.fnUTC8Now() <  @sEndTime)
	   --BEGIN
	   --   SET @pErrCode = 1
		  --SET @pErrMsg = N'離場時間不能大於現在的時間';
		  --RAISERROR (@pErrMsg, 11, 1)
	   --END
		

		IF (@sUpdDt IS NULL)
		BEGIN
			SET @sUpdDt = dbo.fnUTC8Now();
			
			UPDATE sswlds SET sswlds.wUpdDt = @sUpdDt
			FROM #sSetWinLossDataSet sswlds
		END
		

		--IF @sStatus = 'C' 
		--BEGIN
		--	IF(SELECT COUNT(1) FROM #sMDAgentLst sml WHERE sml.wAgentCodeIn = @sAgentCodeIn) > 0 
		--	BEGIN
		--		DECLARE @sMDFollowBy bigint = 0, @sMDOnSiteContactBy bigint = 0

		--		SELECT @sMDFollowBy = emn.wFollowBy, @sMDOnSiteContactBy = emn.wOnSiteContactBy FROM dbo.eMDContactNotes emn WHERE emn.wRollTranNo = @sRollTranNo

		--		IF ISNULL(@sMDFollowBy,0) = 0 AND ISNULL(@sMDOnSiteContactBy,0) = 0 
		--		BEGIN
		--			SET @pErrCode = 1
		--			SET @pErrMsg = N'市場部未做接觸確認'
		--			RAISERROR (@pErrMsg, 11, 1)
		--		END
		--	END
		--END

		/*-------------
		Update Customer
		--------------*/
		IF @pActionType = 'I'
			OR @pActionType = 'U'
		BEGIN
			-- 跟返Login果個, 睇返XML pass入黎
			--SELECT TOP 1 @sCompNo = wCompNo,
			--	@sCageCodeIn = wCageCodeIn--ISNULL(@sCageCodeIn,wCageCodeIn)
			--FROM eRollTran
			--WHERE wTranNo = @sRollTranNo

			IF (
					ISNULL(@sCustName, '') <> ''
					AND ISNULL(@sAgentCodeIn, '') <> ''
					)
			BEGIN
				SET @sCustName = LTRIM(RTRIM(ISNULL(@sCustName, '')))
				SET @sTempRID = - 1

				SELECT TOP 1 @sTempRID = RowID,
					--@sIDNo = wIDNo,
					@sCustName = wCustCName
				FROM RollsMary.dbo.mCustomer
				WHERE wAgentCodeIn = @sAgentCodeIn
					AND wCustCName = @sCustName
					AND wStatus = 'A'
					AND (
						ISNULL(@sGroup, '') = ''
						OR wGroup = @sGroup
						)
				ORDER BY wUpdDt DESC

				IF ISNULL(@sCustomerRowID,0) <> @sTempRID BEGIN
					SET @sCustomerRowID = @sTempRID
				END
			
				IF @sTempRID <> - 1
				BEGIN
					UPDATE mCustomer WITH (ROWLOCK)
					SET wIDNo = @sIDNo,
						wFeatureRemark = @sFeatureRemark,
						wLikeRemark = @sLikeRemark,
						wIsCertification = @sIsCertification,
						wIDType = @sIDType,
						wUpdDt = DATEADD(hour, 8, GETUTCDATE())
					WHERE 
						--wAgentCodeIn = @sAgentCodeIn
						--AND wCustCName = @sCustName
						--AND wStatus = 'A'
						--AND (
						--	ISNULL(@sGroup, '') = ''
						--	OR wGroup = @sGroup
						--	)
						RowID = @sTempRID
						AND (wIDNo <> @sIDNo
						OR wIsCertification <> @sIsCertification
						OR isnull(wIDType,'') <> @sIDType
						OR wFeatureRemark <> @sFeatureRemark
						OR wLikeRemark <> @sLikeRemark
						)

					/* Trace Time */
					SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
					SET @sLogTraceTime = @sLogTraceTime +' Update mCustomer Line448 (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

				END
				ELSE
				BEGIN
					EXEC spa.GetRowID_Offline @sCompNo,
						'mCustomer',
						@sCustomerRowID OUTPUT;

					SET @sXMLStr = (
							SELECT *
							FROM (
								SELECT @sCustomerRowID AS RowID, -- bigint
									@sCompNo AS wCompNo, -- int
									@sCageCodeIn AS wCageCodeIn, -- varchar
									@sAgentCodeIn AS wAgentCodeIn, -- varchar
									@sCustName AS wCustCName, -- nvarchar
									'CUST' AS wType, -- varchar
									@sFeatureRemark AS wFeatureRemark, -- nvarchar
									@sLikeRemark AS wLikeRemark, -- nvarchar
									@sIDNo AS wIDNo, -- varchar
									@sIsCertification AS wIsCertification, --char
									'A' AS wStatus, -- char		
									'' AS wGroup, -- varchar			
									@sUpdBy AS wUpdBy, -- bigint
									DATEADD(hour, 8, GETUTCDATE()) AS wUpdDt, -- datetime2		
									N'' AS wCustEName, -- nvarchar
									N'' AS wNickName, -- nvarchar					
									N'' AS wAddress, -- nvarchar
									N'' AS wOccupation, -- nvarchar
									N'' AS wPost, -- nvarchar
									'' AS wSex, -- char
									NULL AS wBirthDate, -- date
									N'' AS wBirthNationality, -- nvarchar
									@sIDType AS wIDType, -- varchar
									N'' AS wIDNationality, -- nvarchar								
									'' AS wEliteCodeIn, -- varchar					
									NULL AS wImportRid, -- bigint
									'' AS wIsTelbet, -- char
									'' AS wTelbCustomerID, -- varchar
									'' AS wTelbPw, -- varchar
									'' AS wTelbSMS, -- varchar
									'' AS wTelbCreditType, -- varchar
									0 AS wTelbCredit, -- numeric
									NULL AS wTelbExpireDate, -- date
									'' AS wTelbCurrCode, -- char
									'' AS wTelbWrittenLang -- varchar												
								) AS tempXML
							FOR XML RAW('Record'),
								ROOT('DataSet')
							)

					EXEC [spa].[SetCustomer] @sXMLStr,
						'I',
						@pMainCompNo,
						@pNonceToken,
						'N',
						@sCustomerRowID OUTPUT,
						@pErrCode OUTPUT,
						@pErrMsg OUTPUT

					/* Trace Time */
					SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
					SET @sLogTraceTime = @sLogTraceTime +' Insert mCustomer Line551 (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

				END
			END


			-----update wNickName of mAgent
			SET @sXMLStr = (
			SELECT ma.RowID, ma.wCompNo, ma.wCageCodeIn, ma.wAgentCode, ma.wSubCode, ma.wAgentCodeIn, ma.wCName, ma.wEName,
					ma.wSex, ma.wBirthDate, ma.wAddress, ma.wTel, ma.wTelSMS, ma.wTelSMS_Roll, ma.wIDType, ma.wIDNo,
					ma.wNationality, ma.wProvince, ma.wLang1, ma.wLang2, ma.wEmail, ma.wRemark, ma.wGroupRemark, ma.wWebPassword,
					ma.wAgentLevel, ma.wUpLvlAgentCodeIn, ma.wIntroducerCodeIn, ma.wIntroducerCodeIn2, ma.wIntroducerRemark,
					ma.wAllLevelAgentCodeIn, ma.wMemberCardNo, ma.wAuComm, ma.wAuStore, ma.wAuIOU, ma.wAuRoom, ma.wAuTicket,
					ma.wAuExp, ma.wAuStoreBook, ma.wAuOther, ma.wAuOtherRemark, ma.wRelateAgentCodeIn, ma.wAccountType,
					ma.wAccountType1, ma.wCreateDate, ma.wTerminateDate, ma.wLineGrp, ma.wStatus, ma.wCurAgentCodeIn,
					ma.wCurAgentCode, ma.wType, ma.wTelSMS_IOU, ma.wStoreLock, ma.wStoreNegative, ma.wSort1,
					ma.wSort2, ma.wSort3, ma.wShareJoinDate, ma.wIsShareGrp, ma.wShareLevel, ma.wStoreAmt, ma.wStoreNoInt,
					ma.wTelSMS_Exp, ma.wSmsSingleRoom, ma.wTelOther, ma.wIntroducerStaff, ma.wAuthIdentity, ma.wCity, ma.wAuthBy,
					ma.wInternalRemark, ma.wGroupNo, ma.wAgentNo, ma.wAgentCode_Src, ma.wAgentCode_Old, ma.wShareGrp,
					ma.wAgentCode_Display, ma.wInternalUse, ma.wAcctType, ma.wAppliedBy, ma.wTitle, ma.wTitleOther, ma.wLastName,
					ma.wFirstName, ma.wPinyin, ma.wPhoneOthers, ma.wPhoneSameAsSms, ma.wSmsTested, ma.wWeibo, ma.wQQ, ma.wFacebook,
					ma.wOtherSocialMedia, ma.wPostalCode, ma.wStaffReferral, ma.wSpokenLang, ma.wSpokenOther, ma.wWrittenLang,
					ma.wContactMethod, ma.wHasNameCard, ma.wDtCrt, ma.wDtApproved, ma.wCountry, ma.wTempAppId, ma.wPassptExpiry,
					ma.wApprovedby, ma.wCrtby, ma.wCanBeElite, ma.wIsInterestedInGoft, ma.wIsBindingMobileSunApps,
					ma.wIsNameCardProvided, ma.wOverseasVIPExp, ma.wOverseasVIPExpDtl, ma.wAgentType, ma.wLevelType,
					ma.wHoldStoreCashChip, ma.wOperateAppsPwd, ma.wFailCnt, ma.wOperateAppsDeviceID, ma.wTelSMS_OpIntroducer,
					ma.wStoreNegativeAmt, ma.wIVRPwd, ma.wOccupation, ma.wAssetsReport, ma.wOverseasTimes, ma.wOverseasArea,
					ma.wOverseasFrequency, ma.wOtherCageCredit, ma.wOtherCage, ma.wOtherCageType, ma.wPost, ma.wAuShopping,
					ma.wTelSMS_Foreign, ma.wCounty, ma.wIOUContractNo, ma.wCashIOUContractNo, ma.wRelation, ma.wRelativeName,
					ma.wRelativeDepartment, ma.wAgentCreateAmt, ma.wOperateBidPwd, ma.wPercentAgent, ma.wPercentPlayer,
					ma.wIsDirectCreditAcc, ma.wNoIVR, ma.wImportRid, ma.wFormNumber, ma.wViewGrp, ma.wWeChat, ma.wIDExpireDate,
					ma.wExpTerminate, ma.wExpAutoTransfer, ma.wSMS_Remark, ma.wWhatsapp, ma.wLine, ma.wExpireDatetime,
					ma.wEliteMember, ma.wOthersIDType, ma.wTelebetCurrCode, ma.wIsSysTelbPw, ma.wTelbCashType,
					ma.wLvl2CreditContractNo,
					wNickName = @sAgentNickName, -- update wNickName
					wUpdBy = @sUpdBy, 
					wUpdDt = @sUpdDt,
					ma.wGroupID
				FROM RollsMary.dbo.mAgent ma WITH (NOLOCK)
				WHERE ma.wAgentCodeIn = @sAgentCodeIn AND ma.wNickName <> @sAgentNickName
				FOR XML RAW('Record'), ROOT('DataSet'))

				IF (ISNULL(@sXMLStr,'')!='')
				BEGIN
					INSERT INTO #sAgentSet 
					EXEC spa.SetAgent @pXML = @sXMLStr, -- xml
						@pActionType = 'U', -- char(1)
						@pMainCompNo = @pMainCompNo, -- int
						@pNonceToken = @pNonceToken, -- varchar(64)
						@pErrCode = @pErrCode OUT, -- int
						@pErrMsg = @pErrMsg OUT -- nvarchar(200)

					IF (@pErrCode != 0)
					BEGIN
						RAISERROR (@pErrMsg, 11, 1)
					END

					/* Trace Time */
					SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
					SET @sLogTraceTime = @sLogTraceTime +' Update Agent NickName Line570 (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

				END	 


		END;

		WITH cteAllWriteRollTran AS (
			SELECT ert.RowID, ert.wCompNo, ert.wCageCodeIn, ert.wTranNo, ert.wDate, ert.wShift, ert.wInDateTime, ert.wOutDateTime, ert.wCounter, ert.wRollCount, ert.wChipCode,
				ert.wAgentCodeIn, ert.wCurrCode, ert.wCardCode, ert.wRolling, ert.wRollingKey, ert.wCustWinLoss, ert.wStatus, ert.wStatus_Place, ert.wStatus_SMS, ert.wPeriodCodeIn,
				ert.wUpdBy, ert.wUpdDt, ert.wAgentStaffName, ert.wSettleInstantTranNo, ert.wIsOperateTran, ert.wIsGrpFirst, ert.wIsCageFirst, ert.wFxRate, ert.wIsPotentialAgent,
				ert.wPotentialFollowUpBy, ert.wPotentialFollowUpDt, ert.wTableType, ert.wRefNoOperate, ert.wRefNoForeign, ert.wRefNoBPlay, ert.wShowType, ert.wTelbSessionID,
				ert.wCustType, ert.wPlayType, ert.wIsSCGunner, ert.wPointSettleType, ert.wTableCheckOutAmt, ert.wTips, ert.wWinLoss, ert.wGuid, ert.wArchive,ert.wIsSkipNation,
				ert.wSettleCurrCode
			FROM RollsMary_Offline.dbo.eRollTran ert WITH (NOLOCK)
		), cteAllReadRollTran AS (
			SELECT ert.RowID, ert.wCompNo, ert.wCageCodeIn, ert.wTranNo, ert.wDate, ert.wShift, ert.wInDateTime, ert.wOutDateTime, ert.wCounter, ert.wRollCount, ert.wChipCode,
				ert.wAgentCodeIn, ert.wCurrCode, ert.wCardCode, ert.wRolling, ert.wRollingKey, ert.wCustWinLoss, ert.wStatus, ert.wStatus_Place, ert.wStatus_SMS, ert.wPeriodCodeIn,
				ert.wUpdBy, ert.wUpdDt, ert.wAgentStaffName, ert.wSettleInstantTranNo, ert.wIsOperateTran, ert.wIsGrpFirst, ert.wIsCageFirst, ert.wFxRate, ert.wIsPotentialAgent,
				ert.wPotentialFollowUpBy, ert.wPotentialFollowUpDt, ert.wTableType, ert.wRefNoOperate, ert.wRefNoForeign, ert.wRefNoBPlay, ert.wShowType, ert.wTelbSessionID,
				ert.wCustType, ert.wPlayType, ert.wIsSCGunner, ert.wPointSettleType, ert.wTableCheckOutAmt, ert.wTips, ert.wWinLoss, ert.wGuid, ert.wArchive,ert.wIsSkipNation,
				ert.wSettleCurrCode 
			FROM RollsMary.dbo.eRollTran ert WITH (NOLOCK)
			LEFT JOIN cteAllWriteRollTran wrt ON wrt.wTranNo = ert.wTranNo
			WHERE wrt.wTranNo IS NULL
		), cteAllRollTran AS (
			SELECT * FROM cteAllWriteRollTran
			UNION ALL
			SELECT * FROM cteAllReadRollTran
		)
		SELECT * INTO #sAllRollTran FROM cteAllRollTran;

		/*----------
		Get Fx Rate
		-----------*/
		IF @pActionType = 'I'
		BEGIN
			SET @sCurrRate = 1

			SELECT @sCurrRate = cp.wFxRate
			FROM RollsMary.dbo.mCurrencyPeriod AS cp
			WHERE cp.wCurrCode = @sCurrCode
				AND cp.wToCurrCode = 'HKD'

			UPDATE #sSetWinLossDataSet
			SET wFxRate = @sCurrRate

			/*--------------
			Insert eRollTran
			---------------*/
			IF (@sRollTranNo = '-1')
			BEGIN
				
				IF ((SELECT COUNT(*) FROM RollsMary_Offline.dbo.eCompShift WHERE wCageCodeIn = @sCageCodeIn AND wComplete = 0) > 0)
					BEGIN
						SELECT TOP 1 @sShiftDateTime = wDate,
							@sShift = wShift
						FROM RollsMary_Offline.dbo.eCompShift
						WHERE wCageCodeIn = @sCageCodeIn
							AND wComplete = 0
						ORDER BY wDate ASC,
							wShift DESC
					END
				ELSE
					BEGIN
						SELECT TOP 1 @sShiftDateTime = wDate,
							@sShift = wShift
						FROM RollsMary.dbo.eCompShift
						WHERE wCageCodeIn = @sCageCodeIn
							AND wComplete = 0
						ORDER BY wDate ASC,
							wShift DESC
					END;

				IF ((SELECT COUNT(*) FROM RollsMary_Offline.dbo.mSettlePeriod sp WHERE wYear + wMonth = @sSettleYearMth) > 0)
					BEGIN
						SELECT TOP 1 @sPeriodCodeIn = wPeriodCodeIn
						FROM RollsMary_Offline.dbo.mSettlePeriod sp
						WHERE wYear + wMonth = @sSettleYearMth
					END
				ELSE
					BEGIN
						SELECT TOP 1 @sPeriodCodeIn = wPeriodCodeIn
						FROM RollsMary.dbo.mSettlePeriod sp
						WHERE wYear + wMonth = @sSettleYearMth;
					END

				--if ( mChip.Where(q => q.wCompNo == row.wCompNo && q.wCurrCodeRelate.Contains((row.wCurrCode ?? "HKD"))).Any()) {
				--    _chipCode = this.ObjectContext.mChip.Where(q => q.wCompNo == row.wCompNo && q.wCurrCodeRelate.Contains((row.wCurrCode ?? "HKD"))).FirstOrDefault().wChipCode ?? "";
				--}								

				IF EXISTS(SELECT RowID 
						  FROM #sAllRollTran sart
						  WHERE wCompNo = @sCompNo
							AND wCageCodeIn = @sCageCodeIn
							AND wAgentCodeIn = @sAgentCodeIn
							AND wDate = @sDate
							AND wStatus = 'O')
				BEGIN
					SELECT @sRollTranNo = wTranNo,
					@sRollTranNo = wTranNo
					FROM #sAllRollTran rt WITH (NOLOCK) 
					WHERE wCompNo = @sCompNo
						AND wCageCodeIn = @sCageCodeIn
						AND wAgentCodeIn = @sAgentCodeIn
						AND wDate = @sDate
						AND wStatus = 'O'	
				END
				ELSE
				BEGIN
					EXEC spa.GetRowID_Offline @sCompNo,
						'eRollTran',
						@sRollTranRowID OUTPUT;
						
					SET @sTmpShiftDate = ISNULL(@sShiftDateTime, DATEADD(hour, 8, GETUTCDATE()));
						
					INSERT INTO RollsMary_Offline.dbo.eRollTran (
						RowID,
						wCompNo,
						wCageCodeIn,
						wTranNo,
						wDate,
						wShift,
						wInDateTime,
						wOutDateTime,
						wCounter,
						wRollCount,
						wChipCode,
						wAgentCodeIn,
						wCurrCode,
						wCardCode,
						wRolling,
						wRollingKey,
						wCustWinLoss,
						wStatus,
						wStatus_Place,
						wStatus_SMS,
						wPeriodCodeIn,
						wUpdBy,
						wUpdDt,
						wAgentStaffName,
						wSettleInstantTranNo,
						wIsOperateTran,
						wIsGrpFirst,
						wIsCageFirst,
						wFxRate,
						wIsPotentialAgent,
						wPotentialFollowUpBy,
						wPotentialFollowUpDt,
						wTableType,
						wRefNoOperate,
						wRefNoForeign,
						wRefNoBPlay,
						wShowType,
						wTelbSessionID,
						wCustType,
						wPlayType,
						wSettleCurrCode
						)
					VALUES (
						@sRollTranRowID, -- RowID - bigint
						@sCompNo, -- wCompNo - int
						@sCageCodeIn, -- wCageCodeIn - varchar
						CAST(@sRollTranRowID AS VARCHAR(max)), -- wTranNo - varchar
						ISNULL(@sShiftDateTime, DATEADD(hour, 8, GETUTCDATE())), -- wDate - date
						@sShift, -- wShift - char
						@sStartTime, -- wInDateTime - datetime2
						NULL, -- wOutDateTime - datetime2
						'1', -- wCounter - varchar
						'0', -- wRollCount - varchar
						@sChipCode, -- wChipCode - varchar
						@sAgentCodeIn, -- wAgentCodeIn - varchar
						ISNULL(@sCurrCode, 'HKD'), -- wCurrCode - varchar
						N'', -- wCardCode - nvarchar
						0, -- wRolling - numeric
						0, -- wRollingKey - numeric
						NULL, -- wCustWinLoss - numeric
						'O', -- wStatus - char
						NULL, -- wStatus_Place - char
						NULL, -- wStatus_SMS - char
						@sPeriodCodeIn, -- wPeriodCodeIn - char
						@sUpdBy, -- wUpdBy - bigint
						DATEADD(hour, 8, GETUTCDATE()), -- wUpdDt - datetime2
						@sAgentStaffName, -- wAgentStaffName - nvarchar
						'', -- wSettleInstantTranNo - varchar
						'', -- wIsOperateTran - char
						'N', -- wIsGrpFirst - char
						'N', -- wIsCageFirst - char
						@sCurrRate, -- wFxRate - numeric
						'', -- wIsPotentialAgent - char
						0, -- wPotentialFollowUpBy - bigint
						NULL, -- wPotentialFollowUpDt - datetime2
						'', -- wTableType - varchar
						'', -- wRefNoOperate - varchar
						'', -- wRefNoForeign - varchar
						'', -- wRefNoBPlay - varchar
						'', -- wShowType - varchar
						NULL, -- wTelbSessionID - varchar
						'N', -- wCustType - char
						'', -- wPlayType - varchar
						ISNULL(@sCurrCode, 'HKD')
						)
						--InsertERollTranSync(_rt, false);
						SET @sRollTranNo = CAST(@sRollTranRowID AS VARCHAR(MAX))

					--Offline Tran Dtl Row Mapping
					INSERT INTO #sDataSet_OfflineRIDMapping
					(
					    RowID,
						wHeadTranDtlRID ,
						wTailTranDtlRID ,
					    wTableName,
					    wOfflineRID,
					    wMappingStr,
					    wOnlineRID,
					    wIsDeleted
					)
					VALUES
					(   0,  -- RowID - bigint
						0 , -- wHeadTranDtlRID - bigint
						0 , -- wTailTranDtlRID - bigint
					    'eRollTran', -- wTableName - varchar(50)
					    @sRollTranRowID,  -- wOfflineRID - bigint
					    @sRollTranRowID, -- wMappingStr - varchar(50)
					    0,  -- wOnlineRID - bigint
					    'Y'  -- wIsDeleted - char(1)
					    );
					--End Offline Tran Dtl Row Mapping

					--New eRollTran is created
					SET @sIsRollTranAdded = 1;
					
						/* Trace Time */
						SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
						SET @sLogTraceTime = @sLogTraceTime +' Insert eRollTran Line727 (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

				END			
			END
			ELSE
			BEGIN
				IF EXISTS (
						SELECT RowID
						FROM #sAllRollTran rt
						WHERE (wTranNo = @sRollTranNo)
						)
				BEGIN
					SELECT @sAgentStaffName_ORI = wAgentStaffName
					FROM #sAllRollTran rt
					WHERE wTranNo = @sRollTranNo

					IF @sAgentStaffName_ORI <> @sAgentStaffName
					BEGIN
						UPDATE RollsMary_Offline.dbo.eRollTran
						SET wAgentStaffName = @sAgentStaffName
						WHERE wTranNo = @sRollTranNo
							--SET @sAgentStaffName = @sAgentStaffName_ORI
							--_roll.wAgentStaffName = row.wAgentStaffName;
							--UpdateERollTranSync(_roll, false);
					END
				END
			END

			IF @sCustName = ''
			BEGIN
				SELECT @sBatchNo = CAST(@sCustWinLossRowID AS VARCHAR(max)),
				@sRelateCustWLTranRID = @sCustWinLossRowID
			END

			EXEC spa.GetRowID_Offline @sCompNo,
				'eCustWinLossTran',
				@sCustWinLossRowID OUTPUT;
			SET @sXMLStr = (
					SELECT *
					FROM (
						SELECT @sCustWinLossRowID AS RowID, -- bigint
							@sCompNo AS wCompNo, -- int
							@sCageCodeIn AS wCageCodeIn, -- varchar
							@sRollTranNo AS wRollTranNo, -- varchar
							@sDate AS wDate, -- date
							@sCustName AS wCustName, -- nvarchar
							@sIDNo AS wIDNo, --varchar
							@sIsCertification AS wIsCertification, -- char
							@sIDType AS wIDType, --varchar
							@sCapitalRemark AS wCapitalRemark, -- nvarchar
							@sLeaveRemark AS wLeaveRemark, -- nvarchar
							@sCustRemark AS wCustRemark, -- nvarchar
							@sLikeRemark AS wLikeRemark, -- nvarchar
							@sStartTime AS wStartTime, -- datetime2
							@sEndTime AS wEndTime, -- datetime2
							@sWinLoss AS wWinLoss, -- numeric
							@sTableCodeIn AS wTableCodeIn, -- varchar
							@sRealStartTime AS wRealStartTime, -- datetime2
							@sRealEndTime AS wRealEndTime, -- datetime2
							@sStatus AS wStatus, -- char
							@sRemark AS wRemark, -- nvarchar
							@sUpdBy AS wUpdBy, -- bigint
							@sUpdDt AS wUpdDt, -- datetime2
							@sCapitalAmt AS wCapitalAmt, -- numeric
							@sCustomerRowID AS wCustomerRid, -- bigint
							@sRollingAmt AS wRollingAmt, -- numeric
							@sBatchNo AS wBatchNo, -- varchar
							@sCurrCode AS wCurrCode, -- char
							@sCurrRate AS wFxRate, -- numeric
							@sOperateType AS wOperateType, -- varchar
							@sPlayType AS wPlayType, -- varchar
							@sRouteUsrID AS wRouteUsrID, -- varchar
							@sRouteSessionID AS wRouteSessionID, -- varchar
							@sAgentType AS wAgentType, -- varchar
							@sSeatID AS wSeatID,
							@sRelateCustWLTranRID AS wRelateCustWLTranRID, 
							@sIsShareGame AS wIsShareGame,
							@sIsGambleTableUp AS wIsGambleTableUp,
							@sGambleTableUpAmt AS wGambleTableUpAmt,
							@sPotentialSMS AS wPotentialSMS,
							@sSeatType AS wSeatType,
							@sOccupiedTable AS wOccupiedTable,
							@sGunterLogin AS wGunterLogin,
							@sGunterPassword AS wGunterPassword,
							@sSMSRemark as wSMSRemark,
							@sShowSMSRemark AS wShowSMSRemark,
							@sAgentStaffName AS wAgentStaffName,
							@sAgentNickName AS wAgentNickName,
							@sIpadWinLoss AS wIpadWinLoss,
							@sIpadRemark  AS wIpadRemark,
							@sIpadStatus AS wIpadStatus,
							@sIpadEndTime AS wIpadEndTime,
							@sIpadCapitalRemark AS wIpadCapitalRemark,
							@sIpadLeaveRemark AS wIpadLeaveRemark,
							@sMDAgentType AS wMDAgentType,
							@sOpenSMSStatus AS wOpenSMSStatus,
							@wGuid AS wGuid,
							wAgentCodeIn = @sAgentCodeIn							
						) AS tempXML
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)

			 -- check if a existing trip should extend to cover this custwinlosstran (Trip enddate + 24hrs)
			 IF NOT EXISTS (   SELECT 1
						    FROM RollsMary.dbo.eTrip AS et
						    WHERE et.wAgentCodeIn = @sAgentCodeIn
								AND ISNULL(@sRealStartTime, @sStartTime)
								BETWEEN et.wStartDateTime AND et.wEndDateTime
						)
			 BEGIN
				DECLARE @sTripXML NVARCHAR(MAX),
					   @pFlowGuid UNIQUEIDENTIFIER = NEWID();

				SET @sTripXML = (   SELECT TOP 1
								    et.RowID,
								    et.wAgentCodeIn,
								    et.wTripTitle,
								    et.wLocationGrp,
								    et.wStartDateTime,
								    DATEADD(HOUR, 24, et.wEndDateTime) AS wEndDateTime,
								    et.wType,
								    et.wTripType,
								    et.wRemark,
								    et.wStatus,
								    et.wCreateDateTime,
								    et.wCreateBy,
								    @sUpdBy AS wUpdBy,
								    @sUpdDt AS wUpdDt,
								    'U' AS RecordState
								FROM RollsMary.dbo.eTrip AS et
								WHERE et.wAgentCodeIn = @sAgentCodeIn
									 AND ISNULL(@sRealStartTime, @sStartTime)
									 BETWEEN et.wEndDateTime AND DATEADD(HOUR, 24, et.wEndDateTime)
									 AND et.wStatus <> 'T'
								FOR XML RAW('Record'), ROOT('DataSet')
							 );

				EXEC spa.SetTrip
				    @pXML = @sTripXML,		   -- xml
				    @pMainCompNo = @pMainCompNo,  -- int
				    @pFlowGuid = @pFlowGuid,		   -- uniqueidentifier
				    @pTestMode = 0,			   -- int
				    @pNonceToken = '',		   -- varchar(64)
				    @pReturnResultSet = 'N',	   -- char(1)
				    @pErrCode = @pErrCode OUTPUT, -- int
				    @pErrMsg = @pErrMsg OUTPUT; -- nvarchar(200)

				/* Trace Time */
				SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
				SET @sLogTraceTime = @sLogTraceTime +' SetTrip Line868 (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time


			 END;
			 ----------------------------------------------------------------------------------------------------------------------
			EXEC [spa].[SetCustWinLossTran_Offline] @sXMLStr,
				'I',
				@pMainCompNo,
				@pNonceToken,
				@sRtnXML OUTPUT,
				@pErrCode OUTPUT,
				@pErrMsg OUTPUT

			--Offline Tran Dtl Row Mapping
			EXEC sp_xml_preparedocument @sDocHandle OUTPUT,@sRtnXML;

			INSERT INTO #sDataSet_OfflineRIDMapping
			(
			    RowID,
				wHeadTranDtlRID ,
				wTailTranDtlRID ,
			    wTableName,
			    wOfflineRID,
			    wMappingStr,
			    wOnlineRID,
			    wIsDeleted
			)
			SELECT	RowID ,
			        wHeadTranDtlRID ,
					wTailTranDtlRID ,
					wTableName ,
					wOfflineRID ,
					wMappingStr ,
					wOnlineRID,
					'Y'
			FROM OPENXML(@sDocHandle, 'DataSet/Record',1)
			WITH(RowID BIGINT,wHeadTranDtlRID BIGINT,wTailTranDtlRID BIGINT,wTableName VARCHAR(50),wOfflineRID BIGINT,wMappingStr VARCHAR(50), wOnlineRID BIGINT, wIsDeleted CHAR(1));
			--End Offline Tran Dtl Row Mapping

				--mAgent _agent = ObjectContext.mAgent.Where(q => q.wAgentCodeIn == row.wAgentCodeIn).FirstOrDefault();
				--SyncRecToOtherLineGrp(row, row.RowID, "I", (_agent != null) ? _agent.wLineGrp : string.Empty);
				-------------
				/* Trace Time */
				SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
				SET @sLogTraceTime = @sLogTraceTime +' SetCustWinLossTran Line896 (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

		END

		IF @pActionType = 'U'
		BEGIN
			SET @sXMLStr = (
					SELECT *
					FROM (
						SELECT RowID = @sCustWinLossRowID,
							wCompNo = @sCompNo, -- int
							wCageCodeIn = @sCageCodeIn, -- varchar
							wRollTranNo = @sRollTranNo, -- varchar
							wDate = @sDate, -- date
							wCustName = @sCustName, -- nvarchar
							wIDNo = @sIDNo, -- nvarchar
							wIsCertification = @sIsCertification, --char
							wIDType = @sIDType, --varchar
							wCapitalRemark = @sCapitalRemark, -- nvarchar
							wLeaveRemark = @sLeaveRemark, -- nvarchar
							wCustRemark = @sCustRemark, -- nvarchar
							wLikeRemark = @sLikeRemark, -- nvarchar
							wStartTime = @sStartTime, -- datetime2
							wEndTime = @sEndTime, -- datetime2
							wWinLoss = @sWinLoss, -- numeric
							wTableCodeIn = @sTableCodeIn, -- varchar
							wRealStartTime = @sRealStartTime, -- datetime2
							wRealEndTime = @sRealEndTime, -- datetime2
							wStatus = @sStatus, -- char
							wRemark = @sRemark, -- nvarchar
							wUpdBy = @sUpdBy, -- bigint
							wUpdDt = @sUpdDt, -- datetime2
							wCapitalAmt = @sCapitalAmt, -- numeric
							wCustomerRid = @sCustomerRowID, -- bigint
							wRollingAmt = @sRollingAmt, -- numeric
							wBatchNo = @sBatchNo, -- varchar
							wCurrCode = @sCurrCode, -- char
							wFxRate = @sFxRate, -- numeric
							wOperateType = @sOperateType, -- varchar
							wPlayType = @sPlayType, -- varchar
							wRouteUsrID = @sRouteUsrID, -- varchar
							wRouteSessionID = @sRouteSessionID, -- varchar
							wAgentType = @sAgentType, -- varchar
							@sSeatID AS wSeatID,
							wRelateCustWLTranRID = @sRelateCustWLTranRID,
							wIsShareGame = @sIsShareGame,
							wIsGambleTableUp = @sIsGambleTableUp,
							wGambleTableUpAmt = @sGambleTableUpAmt,
							wPotentialSMS = @sPotentialSMS,
							wSeatType = @sSeatType,
							wOccupiedTable = @sOccupiedTable,
							wGunterLogin = @sGunterLogin,
							wGunterPassword = @sGunterPassword,
							wSMSRemark = @sSMSRemark,
							wShowSMSRemark = @sShowSMSRemark,
							@sAgentStaffName AS wAgentStaffName,
							@sAgentNickName AS wAgentNickName,
							@sIpadWinLoss AS wIpadWinLoss,
							@sIpadRemark  AS wIpadRemark,
							@sIpadStatus AS wIpadStatus,
							@sIpadEndTime AS wIpadEndTime,
							@sIpadCapitalRemark AS wIpadCapitalRemark,
							@sIpadLeaveRemark AS wIpadLeaveRemark,
							@sMDAgentType AS wMDAgentType,
							@sOpenSMSStatus AS wOpenSMSStatus,
							wAgentCodeIn = @sAgentCodeIn
						) AS tempXML
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)

			EXEC [spa].[SetCustWinLossTran_Offline] @sXMLStr,
				'U',
				@pMainCompNo,
				@pNonceToken,
				@sRtnXML OUTPUT,
				@pErrCode OUTPUT,
				@pErrMsg OUTPUT

			/* Trace Time */
			SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
			SET @sLogTraceTime = @sLogTraceTime +' SetCustWinLossTran Line975 (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

			IF @sStatus = 'C' 
			BEGIN
				--客人離場
				UPDATE ecwls 
				SET wStatus = 'C', ecwls.wEndDt = @sUpdDt
				FROM RollsMary_Offline.dbo.eCustWinLossStaff ecwls
				WHERE ecwls.wStatus = 'O' AND ecwls.wCustWinLossTranRID = @sCustWinLossRowID

				/* Trace Time */
				SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
				SET @sLogTraceTime = @sLogTraceTime +' Update eCustWinLossStaff Line987 (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

				--電投客人現場遊戲記錄 OP#6540
				IF (
					SELECT COUNT(1)
					FROM dbo.eTelebetFundTran etft
					WHERE etft.wType = 'WIN_LOSS'
						AND etft.wActionType = 'LIVE_PLAY_EXIT'
						AND etft.wTranNo = @sCustWinLossRowID
				) = 0
				BEGIN
					SELECT @sTelbSessionID = ert.wTelbSessionID 
					FROM dbo.eRollTran ert
					WHERE ert.wTranNo = @sRollTranNo

					IF (ISNULL(@sTelbSessionID, 0) <= 0)
						AND (
							(
								SELECT COUNT(1)
								FROM dbo.mCustomer mc
								WHERE mc.RowID = @sCustomerRowID
									AND mc.wIsTelbet = 'Y'
								) = 1
							)
					BEGIN
						DECLARE @sCustBalCnt INT
						DECLARE @sCustWinLossBal NUMERIC(18, 4)

						SELECT @sCustBalCnt = count(*)
						FROM dbo.eTelebetCustBal etcb
						WHERE etcb.wType = 'LIVE_WIN_LOSS'
							AND etcb.wCustomerRid = @sCustomerRowID
							AND etcb.wCurrCode = @sCurrCode

						SELECT @sCustWinLossBal = etcb.wAmount
						FROM dbo.eTelebetCustBal etcb
						WHERE etcb.wType = 'LIVE_WIN_LOSS'
							AND etcb.wCustomerRid = @sCustomerRowID
							AND etcb.wCurrCode = @sCurrCode

						INSERT INTO dbo.eTelebetFundTran
						(
							wType,
							wActionType,
							wCurDateTime,
							wCustomerRid,
							wCurrCode,
							wAmount,
							wTotSetAmt,
							wCompanyCode,
							wSessionID,
							wTranNo,
							wRemark,
							wUpdDt,
							wTelbBPlayRatio,
							wRollingAmt
						)
						VALUES
						(
							'LIVE_WIN_LOSS', -- wType - varchar
							'LIVE_PLAY_EXIT', -- wActionType - varchar
							dbo.fnUTC8Now(), -- wCurDateTime - datetime2
							@sCustomerRowID, -- wCustomerRid - bigint
							@sCurrCode, -- wCurrCode - varchar
							ISNULL(@sWinLoss, 0), -- wAmount - numeric
							isnull(@sCustWinLossBal, 0) + @sWinLoss, -- wTotSetAmt - numeric
							'', -- wCompanyCode - varchar
							NULL, -- wSessionID - bigint
							@sCustWinLossRowID, -- wTranNo - bigint
							N'', -- wRemark - nvarchar
							dbo.fnUTC8Now(), -- wUpdDt - datetime2
							0,
							ISNULL(@sRollingAmt, 0)
						)

						/* Trace Time */
						SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
						SET @sLogTraceTime = @sLogTraceTime +' Insert eTelebetFundTran Line1064 (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

						IF (@sCustBalCnt = 0)
						BEGIN
							INSERT INTO dbo.eTelebetCustBal
							(
								wType,
								wAgentCodeIn,
								wCustomerRid,
								wCurrCode,
								wAmount,
								wUpdDt
							)
							VALUES
							(
								'LIVE_WIN_LOSS', -- wType - varchar
								@sAgentCodeIn, -- wAgentCodeIn - varchar
								@sCustomerRowID, -- wCustomerRid - bigint
								@sCurrCode, -- wCurrCode - varchar
								@sWinLoss, -- wAmount - numeric
								dbo.fnUTC8Now() -- wUpdDt - datetime2
							)

							/* Trace Time */
							SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
							SET @sLogTraceTime = @sLogTraceTime +' Insert eTelebetCustBal Line1089 (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

						END 
						ELSE IF (@sCustBalCnt = 1)
						BEGIN
							UPDATE etcb
							SET etcb.wAmount = etcb.wAmount + @sWinLoss,
								etcb.wUpdDt = dbo.fnUTC8Now()
							--SELECT *
							FROM dbo.eTelebetCustBal etcb
							WHERE etcb.wType = 'LIVE_WIN_LOSS'
								AND etcb.wCustomerRid = @sCustomerRowID
								AND etcb.wCurrCode = @sCurrCode

							/* Trace Time */
							SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
							SET @sLogTraceTime = @sLogTraceTime +' Update eTelebetCustBal Line1105 (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

						END
					END
				END
			END

			UPDATE RollsMary_Offline.dbo.eRollTran
			SET wAgentStaffName = @sAgentStaffName -- nvarchar
			WHERE wTranNo = @sRollTranNo AND ISNULL(wAgentStaffName,'') <> ISNULL(@sAgentStaffName,'')

			/* Trace Time */
			SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
			SET @sLogTraceTime = @sLogTraceTime +' Update eRollTran wAgentStaffName Line1118 (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

				--mAgent _agent = ObjectContext.mAgent.Where(q => q.wAgentCodeIn == row.wAgentCodeIn).FirstOrDefault();
				--    SyncRecToOtherLineGrp(row, row.RowID, "U", (_agent != null) ? _agent.wLineGrp : string.Empty);
				--UPDATE  #sSetWinLossDataSet SET wUpdDt = DATEADD(hour, 8, GETUTCDATE())
		END

		IF @pActionType = 'D'
		BEGIN
			IF ISNULL(@sCustWinLossRowID, - 1) > 0
			BEGIN
				SET @sXMLStr = (
					SELECT *
					FROM (
						SELECT RowID = @sCustWinLossRowID,
							wCompNo = @sCompNo, -- int
							wCageCodeIn = @sCageCodeIn, -- varchar
							wRollTranNo = @sRollTranNo, -- varchar
							wDate = @sDate, -- date
							wCustName = @sCustName, -- nvarchar
							wIDNo = @sIDNo, -- nvarchar
							wIsCertification = @sIsCertification, --char
							wIDType = @sIDType, --varchar
							wCapitalRemark = @sCapitalRemark, -- nvarchar
							wLeaveRemark = @sLeaveRemark, -- nvarchar
							wCustRemark = @sCustRemark, -- nvarchar
							wLikeRemark = @sLikeRemark, -- nvarchar
							wStartTime = @sStartTime, -- datetime2
							wEndTime = @sEndTime, -- datetime2
							wWinLoss = @sWinLoss, -- numeric
							wTableCodeIn = @sTableCodeIn, -- varchar
							wRealStartTime = @sRealStartTime, -- datetime2
							wRealEndTime = @sRealEndTime, -- datetime2
							wStatus = @sStatus, -- char
							wRemark = @sRemark, -- nvarchar
							wUpdBy = @sUpdBy, -- bigint
							wUpdDt = @sUpdDt, -- datetime2
							wCapitalAmt = @sCapitalAmt, -- numeric
							wCustomerRid = @sCustomerRowID, -- bigint
							wRollingAmt = @sRollingAmt, -- numeric
							wBatchNo = @sBatchNo, -- varchar
							wCurrCode = @sCurrCode, -- char
							wFxRate = @sFxRate, -- numeric
							wOperateType = @sOperateType, -- varchar
							wPlayType = @sPlayType, -- varchar
							wRouteUsrID = @sRouteUsrID, -- varchar
							wRouteSessionID = @sRouteSessionID, -- varchar
							wAgentType = @sAgentType, -- varchar
							@sSeatID AS wSeatID,
							wRelateCustWLTranRID = @sRelateCustWLTranRID,
							wIsShareGame = @sIsShareGame,
							wIsGambleTableUp = @sIsGambleTableUp,
							wGambleTableUpAmt = @sGambleTableUpAmt,
							wPotentialSMS = @sPotentialSMS,
							wSeatType = @sSeatType,
							wOccupiedTable = @sOccupiedTable,
							wGunterLogin = @sGunterLogin,
							wGunterPassword = @sGunterPassword,
							wSMSRemark = @sSMSRemark,
							wShowSMSRemark = @sShowSMSRemark,
							@sAgentStaffName AS wAgentStaffName,
							@sAgentNickName AS wAgentNickName,
							@sIpadWinLoss AS wIpadWinLoss,
							@sIpadRemark  AS wIpadRemark,
							@sIpadStatus AS wIpadStatus,
							@sIpadEndTime AS wIpadEndTime,
							@sIpadCapitalRemark AS wIpadCapitalRemark,
							@sIpadLeaveRemark AS wIpadLeaveRemark
						) AS tempXML
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)

				EXEC [spa].[SetCustWinLossTran_Offline] @sXMLStr,
					'D',
					@pMainCompNo,
					@pNonceToken,
					@sRtnXML OUTPUT,
					@pErrCode OUTPUT,
					@pErrMsg OUTPUT

				/* Trace Time */
				SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
				SET @sLogTraceTime = @sLogTraceTime +' SetCustWinLossTran Line1200 (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time


				--放到[spa].[SetCustWinLossTran]裡面作刪除操作 20170819
				--DELETE
				--FROM dbo.eCustWinLossTran
				--WHERE RowID = @sCustWinLossRowID

				--DELETE
				--FROM dbo.eCustWinLossRemark
				--WHERE wCustWinLossTranRID = @sCustWinLossRowID

				--DECLARE @sFollowStaffXMLStr xml, @sRtnRowID bigint
				--	SET @sFollowStaffXMLStr = (
				--SELECT *
				--FROM (
				--	SELECT ecwls.RowID AS RowID,
				--	ecwls.wCustWinLossTranRID AS wCustWinLossTranRID,
				--	ecwls.wOperateTranDtlRID AS wOperateTranDtlRID,
				--	ecwls.wFollowBy AS wFollowBy,
				--	ecwls.wStartDt AS wStartDt,
				--	ecwls.wEndDt AS wEndDt,
				--	'D' as wStatus,
				--	ecwls.wUpdDt AS wUpdDt,
				--	ecwls.wAuthBy AS wAuthBy
				--	FROM eCustWinLossStaff ecwls
				--	WHERE ecwls.wCustWinLossTranRID = @sCustWinLossRowID
				--	) AS tempXML
				--FOR XML RAW('Record'),
				--	ROOT('DataSet')
				--)

				--EXEC [spa].[SetCustWinLossStaff] @sFollowStaffXMLStr,
				--'U',
				--@pMainCompNo,
				--@pNonceToken,
				--@sRtnRowID OUTPUT,			
				--@pErrCode OUTPUT,
				--@pErrMsg OUTPUT
			END
					/* eCustWinLossTran _data = this.ObjectContext.eCustWinLossTran.Where(q => q.RowID == row.RowID).FirstOrDefault();
            DeleteECustWinLossTran(_data);
            mAgent _agent = ObjectContext.mAgent.Where(q => q.wAgentCodeIn == row.wAgentCodeIn).FirstOrDefault();
            SyncRecToOtherLineGrp(row, row.RowID, "d", (_agent != null) ? _agent.wLineGrp : string.Empty);
			*/
		END

		-- begin update eTripSMSTrace
		-- OP#16169 生成activity/生成, sunpeople 的行程/旅程 的MD Agent 限制拿掉 2018-01-29
		-- 去掉MD Agent限制 --市場部的戶口轉碼卡離場的時候需要update eTripSMSTrace的數據 #36728 2017-08-30
		--IF (SELECT COUNT(1) FROM dbo.fnGetMDAgentLst() WHERE wAgentCodeIn = @sAgentCodeIn) > 0
		--BEGIN

		--RollsMary 3.5 Alfred Commented out
		/*
		DECLARE @sTripXMLStr NVARCHAR(MAX) -- 

		SELECT @sTripXMLStr = ( SELECT @sAgentCodeIn AS wAgentCodeIn,'eCustWinLossTran' AS wTableName, IIF(cwltrl.RowID IS  NULL,@sCustWinLossRowID, cwlt.wRelateCustWLTranRID) AS wTableRid,'MARY' AS wFromType,  
								IIF(cwltrl.RowID IS  NULL,ISNULL(cwlt.wRealStartTime,@sStartTime), ISNULL(cwltrl.wRealStartTime,cwltrl.wStartTime)) AS wStartDateTime,  
								IIF(cwltrl.RowID IS  NULL ,ISNULL(cwlt.wRealEndTime,@sEndTime),ISNULL(cwltrl.wRealEndTime,cwltrl.wEndTime)) AS wEndDateTime, 
									'A' AS wStatus,@pActionType AS RecordState,
								@sUpdBy AS wUpdBy, @sUpdDt AS wUpdDt,  'spa.SetWinLoss_PLACE' AS wCreateSrc, @sCompNo AS wCompNo
								FROM dbo.eCustWinLossTran AS cwlt  LEFT JOIN
									dbo.eCustWinLossTran  AS cwltrl ON cwlt.wRelateCustWLTranRID = cwltrl.RowID
								WHERE cwlt.RowID = @sCustWinLossRowID
						FOR XML RAW('Record'),ROOT('DataSet'))

		EXEC [spa].[SetProcessTripActionFlow] @sTripXMLStr,0,0,'','N','','','',@pErrCode OUTPUT,@pErrMsg OUTPUT

		/* Trace Time */
		SET @sLogTracePrevTime = @sLogTraceCurTime; SET @sLogTraceCurTime = getdate(); SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
		SET @sLogTraceTime = @sLogTraceTime +' SetProcessTripActionFlow Line1268 (END) : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) + ' , Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15)) + char(13) + char(10) -- trace time

		IF ISNULL(@pErrMsg,'') <> ''
		BEGIN
			RAISERROR(@pErrMsg, 11, 1);
		END
		*/


		--END
		--end update eTripSMSTrace

		-- Start Alfred Offline Output 20180314
		IF @sIsRollTranAdded = 1
		BEGIN
			SET @pOfflineParamUpdateXML = (
			SELECT *
			FROM (
			SELECT CAST('eRollTran' AS VARCHAR(50)) AS wTableName,
			@sRollTranNo AS RowID, 
			@sTmpShiftDate AS wDate
			) cteData
			FOR XML RAW('Record'), ROOT('DataSet'));
		END;
		-- End Alfred Offline Output 20180314

		-- Start Offline Tran Dtl Row Mapping Output 20180424
		IF @pActionType = 'I'
		BEGIN
			SET @pOfflineRIDMappingXML = (
				SELECT sdsorm.RowID ,
						sdsorm.wHeadTranDtlRID ,
						sdsorm.wTailTranDtlRID ,
						sdsorm.wTableName ,
						sdsorm.wOfflineRID ,
						sdsorm.wMappingStr ,
						sdsorm.wOnlineRID,
						sdsorm.wIsDeleted
				FROM #sDataSet_OfflineRIDMapping sdsorm
				FOR XML RAW('Record'), ROOT('DataSet')
			);
		END;
		-- End Offline Tran Dtl Row Mapping Output 20180424

		IF @sBeginTranCount = 0
			AND @@trancount > 0
		BEGIN
			COMMIT
		END

		SELECT @sCustWinLossRowID AS wCustWinLossRowID
	END TRY

	BEGIN CATCH
		DECLARE @sErrorNum INT,
			@sCatchErrorMessage NVARCHAR(4000),
			@xstate INT,
			@sProcedureName VARCHAR(100),
			@sRtnCodeLog INT,
			@sErrMessageLog NVARCHAR(4000)

		SELECT @sErrorNum = ERROR_NUMBER(),
			@sCatchErrorMessage = ERROR_MESSAGE(),
			@xstate = XACT_STATE(),
			@sProcedureName = OBJECT_NAME(@@PROCID)

		IF ISNULL(@pErrCode, 0) = 0
		BEGIN
			SET @pErrCode = 999;
		END

		SET @pErrMsg = CONCAT (
				@pErrMsg,
				CHAR(10),
				'(',
				@sErrorNum,
				') ',
				@sCatchErrorMessage
				);


		IF @sBeginTranCount = 0
			AND (
				@xstate = 1
				OR @xstate = - 1
				)
		BEGIN
			-- transaction created within this sp
			ROLLBACK;
		END

		-- Write Log
		EXEC spa.WriteErrorLog @pMainCompNo,
			@pMainCompNo,
			@sProcedureName,
			@pErrMsg,
			@sRtnCodeLog OUTPUT,
			@sErrMessageLog OUTPUT
	END CATCH

	EXEC sp_xml_removedocument @sDocHandle

	IF OBJECT_ID('tempdb..#sAgentSet') IS NOT NULL
		DROP TABLE #sAgentSet;
	IF OBJECT_ID('tempdb..#sMDAgentLst') IS NOT NULL
	   DROP TABLE #sMDAgentLst; 
	IF OBJECT_ID('tempdb..#sAllRollTran') IS NOT NULL
		DROP TABLE #sAllRollTran;
    IF OBJECT_ID('tempdb..#sDataSet_OfflineRIDMapping') IS NOT NULL
      DROP TABLE #sDataSet_OfflineRIDMapping;

	/* Trace Time */
	SET @sLogTracePrevTime = @sLogStartTime;
	SET @sLogTraceCurTime = getdate();
	SET @sLogTraceDuration = DATEDIFF(ms, @sLogTracePrevTime, @sLogTraceCurTime) * 0.001;
	SET @sLogTraceTime = 'Total Duration (s):' + CAST(@sLogTraceDuration AS VARCHAR(15))
							+ (CASE WHEN @sLogTraceBeginTranTime IS NOT NULL THEN ' , Update Duration (s):' + CAST((DATEDIFF(ms, @sLogTraceBeginTranTime, @sLogTraceCurTime) * 0.001) AS VARCHAR(15)) ELSE '' END) + char(13) + char(10)
							+ @sLogTraceTime +' resultHandle : ' + CAST(convert(varchar(30), @sLogTraceCurTime,121) AS varchar(100)) -- trace time
	--BEGIN TRY
	--	exec spa.RmTempDb_WriteLog 0, 0,N'spa.SetWinLoss_PLACE', @sLogTraceTime, @sLogRtnCode output, @sLogErrMsg output
	--END TRY
	--BEGIN CATCH
	--END CATCH
END





GO
