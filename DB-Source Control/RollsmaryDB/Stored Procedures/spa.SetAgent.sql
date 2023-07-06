SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****83- mAgent ****/
	CREATE PROCEDURE [spa].[SetAgent]
	(
	    @pXML		    XML,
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
	        @sThisTableName			VARCHAR(50) = 'mAgent', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT,

			@dXmlRowId BIGINT,
			@dXmlAgentCodeIn varchar(14),
			@dAgentLineGrp AS nvarchar(10),
			@dType AS varchar(50) ,
			@vXML					XML

	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
		--SELECT * FROM @sReturnRowID srri

	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';

	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	    --  mAgent
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wCompNo int,wCageCodeIn varchar(14),wAgentCode nvarchar(20),wSubCode nvarchar(5),
	                    wAgentCodeIn varchar(14),wCName nvarchar(50),wEName nvarchar(40),wNickName nvarchar(40),wSex char(1),
	                    wBirthDate date,wAddress nvarchar(200),wTel nvarchar(150),wTelSMS varchar(200),wTelSMS_Roll varchar(200),
	                    wIDType varchar(50),wIDNo varchar(50),wNationality varchar(50),wProvince varchar(50),wLang1 varchar(50),
	                    wLang2 varchar(50),wEmail nvarchar(50),wRemark nvarchar(500),wGroupRemark nvarchar(2000),wWebPassword varchar(64),
	                    wAgentLevel int,wUpLvlAgentCodeIn varchar(14),wIntroducerCodeIn varchar(14),wIntroducerCodeIn2 varchar(14),wIntroducerRemark nvarchar(200),
	                    wAllLevelAgentCodeIn varchar(200),wMemberCardNo varchar(50),wAuComm char(1),wAuStore char(1),wAuIOU char(1),
	                    wAuRoom char(1),wAuTicket char(1),wAuExp char(1),wAuStoreBook char(1),wAuOther char(1),
	                    wAuOtherRemark nvarchar(100),wRelateAgentCodeIn varchar(14),wAccountType varchar(10),wAccountType1 varchar(10),wCreateDate datetime2(7),
	                    wTerminateDate datetime2(7),wLineGrp nvarchar(50),wStatus char(1),wCurAgentCodeIn varchar(14),wCurAgentCode nvarchar(20),
	                    wType varchar(50),wUpdBy bigint,wUpdDt datetime2(7),wTelSMS_IOU varchar(200),wStoreLock char(1),
	                    wStoreNegative char(1),wSort1 nvarchar(20),wSort2 nvarchar(20),wSort3 nvarchar(20),wShareJoinDate datetime2(7),
	                    wIsShareGrp char(1),wShareLevel int,wStoreAmt numeric(18, 6),wStoreNoInt char(10),wTelSMS_Exp varchar(200),
	                    wSmsSingleRoom char(1),wTelOther varchar(200),wIntroducerStaff nvarchar(50),wAuthIdentity varchar(10),wCity nvarchar(20),
	                    wAuthBy bigint,wInternalRemark nvarchar(200),wGroupNo nvarchar(15),wAgentNo nvarchar(20),wAgentCode_Src nvarchar(20),
	                    wAgentCode_Old nvarchar(20),wShareGrp varchar(50),wAgentCode_Display nvarchar(30),wInternalUse char(1),wAcctType varchar(30),
	                    wAppliedBy nvarchar(30),wTitle nvarchar(30),wTitleOther nvarchar(30),wLastName nvarchar(30),wFirstName nvarchar(30),
	                    wPinyin nvarchar(30),wPhoneOthers nvarchar(30),wPhoneSameAsSms nvarchar(30),wSmsTested varchar(10),wWeibo nvarchar(30),
	                    wQQ varchar(30),wFacebook nvarchar(30),wOtherSocialMedia nvarchar(30),wPostalCode varchar(50),wStaffReferral nvarchar(30),
	                    wSpokenLang varchar(50),wSpokenOther varchar(50),wWrittenLang varchar(50),wContactMethod varchar(50),wHasNameCard bit,
	                    wDtCrt datetime2(7),wDtApproved datetime2(7),wCountry nvarchar(50),wTempAppId int,wPassptExpiry date,
	                    wApprovedby bigint,wCrtby bigint,wCanBeElite char(1),wIsInterestedInGoft char(1),wIsBindingMobileSunApps char(1),
	                    wIsNameCardProvided char(1),wOverseasVIPExp char(1),wOverseasVIPExpDtl nvarchar(50),wAgentType varchar(15),wLevelType varchar(50),
	                    wHoldStoreCashChip numeric(18, 6),wOperateAppsPwd varchar(64),wFailCnt smallint,wOperateAppsDeviceID varchar(64),wTelSMS_OpIntroducer varchar(200),
	                    wStoreNegativeAmt decimal(18, 4),wIVRPwd varchar(64),wOccupation nvarchar(50),wAssetsReport nvarchar(100),wOverseasTimes varchar(50),
	                    wOverseasArea nvarchar(200),wOverseasFrequency nvarchar(30),wOtherCageCredit nvarchar(50),wOtherCage nvarchar(200),wOtherCageType varchar(50),
	                    wPost nvarchar(50),wAuShopping char(1),wTelSMS_Foreign varchar(200),wCounty nvarchar(50),wIOUContractNo nvarchar(50),
	                    wCashIOUContractNo varchar(50),wRelation nvarchar(50),wRelativeName nvarchar(30),wRelativeDepartment nvarchar(50),wAgentCreateAmt nvarchar(20),
	                    wOperateBidPwd varchar(64),wPercentAgent nvarchar(20),wPercentPlayer nvarchar(20),wIsDirectCreditAcc char(1),wNoIVR char(10),
	                    wImportRid bigint,wFormNumber varchar(20),wViewGrp varchar(50),wWeChat nvarchar(30),wIDExpireDate date,
	                    wExpTerminate char(1),wExpAutoTransfer char(1),wSMS_Remark nvarchar(50),wWhatsapp varchar(50),wLine varchar(50),
	                    wExpireDatetime datetime2(7),wEliteMember varchar(15), wLvl2CreditContractNo varchar(50), wLineGrp_CompCName NVARCHAR(40), wGroupID NVARCHAR(20)
	    )

	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...

	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking

	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END

			PRINT @pActionType

			DECLARE @sCName_New NVARCHAR(30),
					@sCName_Old NVARCHAR(30),
					@sNickName_New NVARCHAR(40),
					@sNickName_old NVARCHAR(40)

			SELECT @sCName_Old =ma.wCName, @sNickName_old = ma.wNickName FROM dbo.mAgent ma
			INNER JOIN #sDataSet sds
				ON sds.wAgentCodeIn = ma.wAgentCodeIn
			 
			SELECT @sCName_New = sds.wCName, @sNickName_New = sds.wNickName FROM #sDataSet sds


			IF @pActionType in ('I', 'U') AND (@sCName_Old != @sCName_New OR @sNickName_old != @sNickName_New) BEGIN
				DECLARE @sAuthCheckCount INT,
						@sAgentCheckCount INT,
						@sXmlCheckCount INT

				-- Auth
				SELECT @sAuthCheckCount = COUNT(ma.wAgentCodeIn)
					FROM dbo.mAgent ma
					INNER JOIN #sDataSet ds 
						ON ma.wUpLvlAgentCodeIn = CASE WHEN ds.wType = 'AGENT' THEN ds.wAgentCodeIn ELSE ds.wUpLvlAgentCodeIn END
							AND ma.wAgentCodeIn != ds.wAgentCodeIn
					where (ds.wNickName = ma.wCName)
						AND ma.wNickName != ''
			
				-- Agent
				SELECT @sAgentCheckCount = COUNT(ma.wAgentCodeIn) 
					FROM dbo.mAgent ma
					INNER JOIN #sDataSet ds 
						ON ma.wAgentCodeIn = CASE WHEN ds.wType = 'AGENT' THEN ds.wAgentCodeIn ELSE ds.wUpLvlAgentCodeIn END
							AND ma.wAgentCodeIn != ds.wAgentCodeIn
					where (ds.wNickName = ma.wCName)
						AND ma.wNickName != ''

				-- 對自己
				SELECT @sXmlCheckCount = COUNT(ds.RowID) FROM #sDataSet ds WHERE ds.wNickName = ds.wCName


				IF (ISNULL(@sAuthCheckCount, 0) + ISNULL(@sAgentCheckCount, 0) + ISNULL(@sXmlCheckCount, 0)) > 0
				BEGIN
					SET @pErrCode = 1;
					RAISERROR (N'暱稱不能與[戶主]或[授權人]或[幕後老闆]或[幕佬 - MD提供] 其中一個名稱相同', 16, 1);
				END

				IF(@pActionType = 'U' AND (SELECT TOP 1 (CASE WHEN ISNULL(ma.wNationality,'') <> '' AND ISNULL(ds.wNationality,'') = '' THEN 'N' ELSE 'Y' END)
					FROM #sDataSet ds INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = ds.wAgentCodeIn) = 'N') BEGIN
					SET @pErrCode = 1;
					RAISERROR (N'國籍不正確', 16, 1);
				END

				IF @pActionType = 'I' AND EXISTS(
					SELECT 
						1 
					FROM 
						dbo.mAgentCategory ac 
					INNER JOIN
						#sDataSet ds ON ac.wType = 'RESERVED_ACC_NO' AND ds.wAgentCode_Old = ac.wValue AND (ac.wYearMth = '' OR ac.wYearMth >= FORMAT(dbo.fnUTC8Now(), 'yyyyMM'))
					WHERE
						ds.wType = 'AGENT' AND ds.wStatus = 'A'
					) BEGIN

					SET @pErrCode = 1;
					RAISERROR (N'戶口編號不能重用, 請使用其他戶口編號 ', 16, 1);
				END

				--special agent not allow update status
				IF ((SELECT TOP 1 IIF(mt.wStatus=tmp.wStatus,'Y','N') 
				FROM dbo.mAgent mt 
				INNER join #sDataSet tmp 
				ON mt.RowID = tmp.RowID 
				WHERE mt.wAgentCode_Old IN (
					'XX5922'
					,'ZZ28180'
					,'ZZ16184'
					,'XX21737'
					,'XX27175'
					,'JJ40670'
					)			
				)='N')
				BEGIN
					SET @pErrCode = 1;
					RAISERROR (N'戶口已鎖定', 16, 1);	
				END
	        END
					
	        IF @pActionType = 'I' BEGIN				
			
				-- get wLineGrp_CompCName (外團廳名, OP#15729)				
				DECLARE @sLineGrp_CompCName NVARCHAR(40), @sLineGrp nvarchar(10), @sType VARCHAR(50), @sCompNo INT, @sUpLvlAgentCodeIn varchar(14), @sGroupID NVARCHAR(20)
				SELECT @sLineGrp = wLineGrp, @sType = wType, @sCompNo = wCompNo, @sUpLvlAgentCodeIn = wUpLvlAgentCodeIn
					FROM #sDataSet

				SELECT @sGroupID = wGroupID
				FROM dbo.mAgent ma
				WHERE ma.wAgentCodeIn = @sUpLvlAgentCodeIn
				--
				SET @sLineGrp_CompCName = '';
				IF (@sLineGrp != '') BEGIN
					IF (@sType = 'AGENT') BEGIN
						SET @sLineGrp_CompCName = ISNULL((SELECT wCompCName_Agent FROM dbo.mCompanyLineGrp WHERE wExpireYearMth='' AND wLineGrp = @sLineGrp AND wCompNo = @sCompNo), '')
					END
					ELSE IF (@sType = 'AUTH') BEGIN
						SET @sLineGrp_CompCName = ISNULL((SELECT wLineGrp_CompCName FROM dbo.mAgent a WHERE a.wType='AGENT' AND a.wAgentCodeIn = @sUpLvlAgentCodeIn), '')
					END
				END
				UPDATE #sDataSet SET wLineGrp_CompCName = @sLineGrp_CompCName
				UPDATE #sDataSet SET wGroupID = ISNULL(@sGroupID,'')

				-- Set RowID by Sequence
				UPDATE #sDataSet SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataSet
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

					UPDATE #sDataSet SET RowID = @sRowID, wAgentCodeIn = @sRowID WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END    		        

				-- MAIN Logic here, example here is inserting dataset to mAgent
				INSERT INTO 
					[dbo].[mAgent](RowID,wCompNo,wCageCodeIn,wAgentCode,wSubCode,
	                    wAgentCodeIn,wCName,wEName,wNickName,wSex,
	                    wBirthDate,wAddress,wTel,wTelSMS,wTelSMS_Roll,
	                    wIDType,wIDNo,wNationality,wProvince,wLang1,
	                    wLang2,wEmail,wRemark,wGroupRemark,wWebPassword,
	                    wAgentLevel,wUpLvlAgentCodeIn,wIntroducerCodeIn,wIntroducerCodeIn2,wIntroducerRemark,
	                    wAllLevelAgentCodeIn,wMemberCardNo,wAuComm,wAuStore,wAuIOU,
	                    wAuRoom,wAuTicket,wAuExp,wAuStoreBook,wAuOther,
	                    wAuOtherRemark,wRelateAgentCodeIn,wAccountType,wAccountType1,wCreateDate,
	                    wTerminateDate,wLineGrp,wStatus,wCurAgentCodeIn,wCurAgentCode,
	                    wType,wUpdBy,wUpdDt,wTelSMS_IOU,wStoreLock,
	                    wStoreNegative,wSort1,wSort2,wSort3,wShareJoinDate,
	                    wIsShareGrp,wShareLevel,wStoreAmt,wStoreNoInt,wTelSMS_Exp,
	                    wSmsSingleRoom,wTelOther,wIntroducerStaff,wAuthIdentity,wCity,
	                    wAuthBy,wInternalRemark,wGroupNo,wAgentNo,wAgentCode_Src,
	                    wAgentCode_Old,wShareGrp,wAgentCode_Display,wInternalUse,wAcctType,
	                    wAppliedBy,wTitle,wTitleOther,wLastName,wFirstName,
	                    wPinyin,wPhoneOthers,wPhoneSameAsSms,wSmsTested,wWeibo,
	                    wQQ,wFacebook,wOtherSocialMedia,wPostalCode,wStaffReferral,
	                    wSpokenLang,wSpokenOther,wWrittenLang,wContactMethod,wHasNameCard,
	                    wDtCrt,wDtApproved,wCountry,wTempAppId,wPassptExpiry,
	                    wApprovedby,wCrtby,wCanBeElite,wIsInterestedInGoft,wIsBindingMobileSunApps,
	                    wIsNameCardProvided,wOverseasVIPExp,wOverseasVIPExpDtl,wAgentType,wLevelType,
	                    wHoldStoreCashChip,wOperateAppsPwd,wFailCnt,wOperateAppsDeviceID,wTelSMS_OpIntroducer,
	                    wStoreNegativeAmt,wIVRPwd,wOccupation,wAssetsReport,wOverseasTimes,
	                    wOverseasArea,wOverseasFrequency,wOtherCageCredit,wOtherCage,wOtherCageType,
	                    wPost,wAuShopping,wTelSMS_Foreign,wCounty,wIOUContractNo,
	                    wCashIOUContractNo,wRelation,wRelativeName,wRelativeDepartment,wAgentCreateAmt,
	                    wOperateBidPwd,wPercentAgent,wPercentPlayer,wIsDirectCreditAcc,wNoIVR,
	                    wImportRid,wFormNumber,wViewGrp,wWeChat,wIDExpireDate,
	                    wExpTerminate,wExpAutoTransfer,wSMS_Remark,wWhatsapp,wLine,
	                    wExpireDatetime,wEliteMember, wLvl2CreditContractNo, wLineGrp_CompCName, wGroupID)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('mAgent','','N','N','N','') to get below string
					RowID,wCompNo,wCageCodeIn,wAgentCode,wSubCode,
	                    wAgentCodeIn, ISNULL(wCName, ''),wEName,wNickName,wSex,
	                    wBirthDate,wAddress,wTel,wTelSMS,wTelSMS_Roll,
	                    wIDType,wIDNo,wNationality,wProvince,wLang1,
	                    wLang2,wEmail,wRemark,wGroupRemark,wWebPassword,
	                    wAgentLevel,wUpLvlAgentCodeIn,wIntroducerCodeIn,wIntroducerCodeIn2,wIntroducerRemark,
	                    wAllLevelAgentCodeIn,wMemberCardNo,wAuComm,wAuStore,wAuIOU,
	                    wAuRoom,wAuTicket,wAuExp,wAuStoreBook,wAuOther,
	                    wAuOtherRemark,wRelateAgentCodeIn,wAccountType,wAccountType1,wCreateDate,
	                    wTerminateDate,wLineGrp,wStatus,wCurAgentCodeIn,wCurAgentCode,
	                    wType,wUpdBy,wUpdDt,wTelSMS_IOU,wStoreLock,
	                    wStoreNegative,wSort1,wSort2,wSort3,wShareJoinDate,
	                    wIsShareGrp,wShareLevel,wStoreAmt,wStoreNoInt,wTelSMS_Exp,
	                    wSmsSingleRoom,wTelOther,wIntroducerStaff,wAuthIdentity,wCity,
	                    wAuthBy,wInternalRemark,wGroupNo,wAgentNo,wAgentCode_Src,
	                    wAgentCode_Old,wShareGrp,wAgentCode_Display,wInternalUse,wAcctType,
	                    wAppliedBy,wTitle,wTitleOther,wLastName,wFirstName,
	                    wPinyin,wPhoneOthers,wPhoneSameAsSms,wSmsTested,wWeibo,
	                    wQQ,wFacebook,wOtherSocialMedia,wPostalCode,wStaffReferral,
	                    wSpokenLang,wSpokenOther,wWrittenLang,wContactMethod,wHasNameCard,
	                    wDtCrt,wDtApproved,wCountry,wTempAppId,wPassptExpiry,
	                    wApprovedby,wCrtby,wCanBeElite,wIsInterestedInGoft,wIsBindingMobileSunApps,
	                    wIsNameCardProvided,wOverseasVIPExp,wOverseasVIPExpDtl,(CASE WHEN isnull(wAgentType, 'GAMBLERS') = 'AGENT' THEN wAgentType ELSE 'GAMBLERS' END),wLevelType,
	                    wHoldStoreCashChip,wOperateAppsPwd,wFailCnt,wOperateAppsDeviceID,wTelSMS_OpIntroducer,
	                    wStoreNegativeAmt,wIVRPwd,wOccupation,wAssetsReport,wOverseasTimes,
	                    wOverseasArea,wOverseasFrequency,wOtherCageCredit,wOtherCage,wOtherCageType,
	                    wPost,wAuShopping,wTelSMS_Foreign,wCounty,wIOUContractNo,
	                    wCashIOUContractNo,wRelation,wRelativeName,wRelativeDepartment,wAgentCreateAmt,
	                    wOperateBidPwd,wPercentAgent,wPercentPlayer,
						[dbo].[fnCheckIsDirectCreditAcc](wAgentCodeIn, wShareGrp, wShareLevel, wType, wAgentLevel, wIOUContractNo)  
						--(CASE WHEN ((wShareGrp IN ('AA', 'XX', 'ZZ', 'EO', 'JJ', 'XBD') AND wType = 'AGENT' AND wAgentLevel = 3) OR wIOUContractNo <> '') THEN 'Y' ELSE 'N' END)
						,wNoIVR,wImportRid,wFormNumber,wViewGrp,wWeChat,wIDExpireDate,
	                    wExpTerminate,wExpAutoTransfer,wSMS_Remark,wWhatsapp,wLine,
	                    wExpireDatetime,wEliteMember, wLvl2CreditContractNo, wLineGrp_CompCName, ISNULL(wGroupID, '')
				FROM
					#sDataSet

				------------------NEW AUTH SMS-------------------------------------------------------------------------------
				--DECLARE @sJsonSMSQueRequest NVARCHAR(4000), 
				--		@sXML_RelatedAgentSMSQue XML,
				--		@sSMSAgentCodeIn VARCHAR(14);
		
				--SET @sXML_RelatedAgentSMSQue =
				--(
				--	SELECT --TOP 1
				--		ROW_NUMBER() OVER(ORDER BY ds.wAgentCodeIn ASC) AS RowID,
				--		95								AS CompNo,
				--		'AGENT_NEW_AUTH'				AS SMSType,
				--		ds.wAgentCodeIn					AS ReferRID,
				--		''								AS UUID,
				--		N'{"pSMSType":"AGENT_NEW_AUTH","pAgentCodeIn":"'+ds.wAgentCodeIn+'","pUpdDT":"' + CAST(GETDATE() AS VARCHAR(50)) + N'","pAuthBy":"'+ds.wAuthBy+'","pUpdBy":"'+ds.wUpdBy+'"}'							AS JsonRequest,
				--		''								AS JsonContent,
				--		'O'								AS RecStatus,
				--		GETDATE()						AS CrtDT,
				--		0								AS CrtBy,
				--		GETDATE()						AS UpdDT,
				--		0								AS UpdBy,
				--		''								AS Response,
				--		5								AS Priority,
				--		GETDATE()						AS ActionDT
				--	FROM #sDataSet ds
				--	WHERE ds.wType = 'AUTH'
				--	FOR XML RAW('Record'), ROOT('DataSet')
				--);
		
				--EXEC SUNERP.spa.SetSMSQueProcs
				--	@pXML = @sXML_RelatedAgentSMSQue,
				--	@pActionType = 'I',
				--	@pMainCompNo = 99,
				--	@pTestMode = 0,
				--	@pIsReturnRID = 'N',
				--	@pNonceToken = '',
				--	@pErrCode = 0,
				--	@pErrMsg = '';
				------------------NEW AUTH SMS-------------------------------------------------------------------------------
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update

			IF ((SELECT TOP 1 IIF(mt.wStatus=tmp.wStatus,'Y','N') FROM dbo.mAgent mt inner join #sDataSet tmp ON mt.RowID = tmp.RowID )='N')
			BEGIN
			  DECLARE @sAgentStatusTableName	VARCHAR(50) = 'mAgentStatusLog',	  
					  @sAgentStatusRowID		BIGINT	  = 0;					 
 
			  EXEC spa.GetRowID @pMainCompNo, @sAgentStatusTableName, @sAgentStatusRowID OUTPUT;	  
			  	INSERT INTO dbo.mAgentStatusLog
					(
						RowID,
						wAgentCodeIn,
						wCompNo,
						wCageCodeIn,
						wStatus,
						wStatus_org,
						wAuthBy,
						wUpdBy,
						wUpdDt
					)
					SELECT @sAgentStatusRowID,
					tmp.wAgentCodeIn,
					tmp.wCompNo,
					tmp.wCageCodeIn,
					tmp.wStatus,
					mt.wStatus,
					tmp.wAuthBy,
					tmp.wUpdBy,
					tmp.wUpdDt
					 FROM #sDataSet tmp 
					INNER JOIN [dbo].[mAgent] mt ON tmp.wAgentCodeIn=mt.wAgentCodeIn
			END

				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('mAgent','','N','N','Y','tmp') to get below string
						wCompNo = tmp.wCompNo,wCageCodeIn = tmp.wCageCodeIn,wAgentCode = tmp.wAgentCode,wSubCode = tmp.wSubCode,--wAgentCodeIn = tmp.wAgentCodeIn,
	                    wCName = tmp.wCName,wEName = tmp.wEName,wNickName = tmp.wNickName,wSex = tmp.wSex,wBirthDate = tmp.wBirthDate,
	                    wAddress = tmp.wAddress,wTel = tmp.wTel,wTelSMS = tmp.wTelSMS,wTelSMS_Roll = tmp.wTelSMS_Roll,wIDType = tmp.wIDType,
	                    wIDNo = tmp.wIDNo,wNationality = tmp.wNationality,wProvince = tmp.wProvince,wLang1 = tmp.wLang1,wLang2 = tmp.wLang2,
	                    wEmail = tmp.wEmail,wRemark = tmp.wRemark,wGroupRemark = tmp.wGroupRemark,wWebPassword = tmp.wWebPassword,wAgentLevel = tmp.wAgentLevel,
	                    wUpLvlAgentCodeIn = tmp.wUpLvlAgentCodeIn,wIntroducerCodeIn = tmp.wIntroducerCodeIn,wIntroducerCodeIn2 = tmp.wIntroducerCodeIn2,wIntroducerRemark = tmp.wIntroducerRemark,wAllLevelAgentCodeIn = tmp.wAllLevelAgentCodeIn,
	                    wMemberCardNo = tmp.wMemberCardNo,wAuComm = tmp.wAuComm,wAuStore = tmp.wAuStore,wAuIOU = tmp.wAuIOU,wAuRoom = tmp.wAuRoom,
	                    wAuTicket = tmp.wAuTicket,wAuExp = tmp.wAuExp,wAuStoreBook = tmp.wAuStoreBook,wAuOther = tmp.wAuOther,wAuOtherRemark = tmp.wAuOtherRemark,
	                    wRelateAgentCodeIn = tmp.wRelateAgentCodeIn,wAccountType = tmp.wAccountType,wAccountType1 = tmp.wAccountType1,wCreateDate = tmp.wCreateDate,wTerminateDate = tmp.wTerminateDate,
	                    wLineGrp = tmp.wLineGrp,wStatus = tmp.wStatus,wCurAgentCodeIn = tmp.wCurAgentCodeIn,wCurAgentCode = tmp.wCurAgentCode,wType = tmp.wType,
	                    wUpdBy = tmp.wUpdBy,wUpdDt = tmp.wUpdDt,wTelSMS_IOU = tmp.wTelSMS_IOU,wStoreLock = tmp.wStoreLock,wStoreNegative = tmp.wStoreNegative,
	                    wSort1 = tmp.wSort1,wSort2 = tmp.wSort2,wSort3 = tmp.wSort3,wShareJoinDate = tmp.wShareJoinDate,wIsShareGrp = tmp.wIsShareGrp,
	                    wShareLevel = tmp.wShareLevel,wStoreAmt = tmp.wStoreAmt,wStoreNoInt = tmp.wStoreNoInt,wTelSMS_Exp = tmp.wTelSMS_Exp,wSmsSingleRoom = tmp.wSmsSingleRoom,
	                    wTelOther = tmp.wTelOther,wIntroducerStaff = tmp.wIntroducerStaff,wAuthIdentity = tmp.wAuthIdentity,wCity = tmp.wCity,wAuthBy = tmp.wAuthBy,
	                    wInternalRemark = tmp.wInternalRemark,wGroupNo = tmp.wGroupNo,wAgentNo = tmp.wAgentNo,wAgentCode_Src = tmp.wAgentCode_Src,wAgentCode_Old = tmp.wAgentCode_Old,
	                    wShareGrp = tmp.wShareGrp,wAgentCode_Display = tmp.wAgentCode_Display,wInternalUse = tmp.wInternalUse,wAcctType = tmp.wAcctType,wAppliedBy = tmp.wAppliedBy,
	                    wTitle = tmp.wTitle,wTitleOther = tmp.wTitleOther,wLastName = tmp.wLastName,wFirstName = tmp.wFirstName,wPinyin = tmp.wPinyin,
	                    wPhoneOthers = tmp.wPhoneOthers,wPhoneSameAsSms = tmp.wPhoneSameAsSms,wSmsTested = tmp.wSmsTested,wWeibo = tmp.wWeibo,wQQ = tmp.wQQ,
	                    wFacebook = tmp.wFacebook,wOtherSocialMedia = tmp.wOtherSocialMedia,wPostalCode = tmp.wPostalCode,wStaffReferral = tmp.wStaffReferral,wSpokenLang = tmp.wSpokenLang,
	                    wSpokenOther = tmp.wSpokenOther,wWrittenLang = tmp.wWrittenLang,wContactMethod = tmp.wContactMethod,wHasNameCard = tmp.wHasNameCard,wDtCrt = tmp.wDtCrt,
	                    wDtApproved = tmp.wDtApproved,wCountry = tmp.wCountry,wTempAppId = tmp.wTempAppId,wPassptExpiry = tmp.wPassptExpiry,wApprovedby = tmp.wApprovedby,
	                    wCrtby = tmp.wCrtby,wCanBeElite = tmp.wCanBeElite,wIsInterestedInGoft = tmp.wIsInterestedInGoft,wIsBindingMobileSunApps = tmp.wIsBindingMobileSunApps,wIsNameCardProvided = tmp.wIsNameCardProvided,
	                    wOverseasVIPExp = tmp.wOverseasVIPExp,wOverseasVIPExpDtl = tmp.wOverseasVIPExpDtl,wAgentType = tmp.wAgentType,wLevelType = tmp.wLevelType,wHoldStoreCashChip = tmp.wHoldStoreCashChip,
	                    wOperateAppsPwd = tmp.wOperateAppsPwd,wFailCnt = tmp.wFailCnt,wOperateAppsDeviceID = tmp.wOperateAppsDeviceID,wTelSMS_OpIntroducer = tmp.wTelSMS_OpIntroducer,wStoreNegativeAmt = tmp.wStoreNegativeAmt,
	                    wIVRPwd = tmp.wIVRPwd,wOccupation = tmp.wOccupation,wAssetsReport = tmp.wAssetsReport,wOverseasTimes = tmp.wOverseasTimes,wOverseasArea = tmp.wOverseasArea,
	                    wOverseasFrequency = tmp.wOverseasFrequency,wOtherCageCredit = tmp.wOtherCageCredit,wOtherCage = tmp.wOtherCage,wOtherCageType = tmp.wOtherCageType,wPost = tmp.wPost,
	                    wAuShopping = tmp.wAuShopping,wTelSMS_Foreign = tmp.wTelSMS_Foreign,wCounty = tmp.wCounty,wIOUContractNo = tmp.wIOUContractNo,wCashIOUContractNo = tmp.wCashIOUContractNo,
	                    wRelation = tmp.wRelation,wRelativeName = tmp.wRelativeName,wRelativeDepartment = tmp.wRelativeDepartment,wAgentCreateAmt = tmp.wAgentCreateAmt,wOperateBidPwd = tmp.wOperateBidPwd,
	                    wPercentAgent = tmp.wPercentAgent,wPercentPlayer = tmp.wPercentPlayer,
						wIsDirectCreditAcc = [dbo].[fnCheckIsDirectCreditAcc](tmp.wAgentCodeIn, tmp.wShareGrp, tmp.wShareLevel, tmp.wType, tmp.wAgentLevel, tmp.wIOUContractNo),
						--(CASE WHEN ((tmp.wShareGrp IN ('AA', 'XX', 'ZZ', 'EO', 'JJ', 'XBD') AND tmp.wType = 'AGENT' AND tmp.wAgentLevel = 3) OR tmp.wIOUContractNo <> '') THEN 'Y' ELSE 'N' END),
						wNoIVR = tmp.wNoIVR,wImportRid = tmp.wImportRid, wFormNumber = tmp.wFormNumber,wViewGrp = tmp.wViewGrp,wWeChat = tmp.wWeChat,wIDExpireDate = tmp.wIDExpireDate,wExpTerminate = tmp.wExpTerminate,
	                    wExpAutoTransfer = tmp.wExpAutoTransfer,wSMS_Remark = tmp.wSMS_Remark,wWhatsapp = tmp.wWhatsapp,wLine = tmp.wLine,wExpireDatetime = tmp.wExpireDatetime,
	                    wEliteMember = tmp.wEliteMember,
						wLvl2CreditContractNo =tmp.wLvl2CreditContractNo,
						ct.wGroupID = ISNULL(tmp.wGroupID, ct.wGroupID)
	            FROM
	            	[dbo].[mAgent] ct 
	            INNER JOIN
	            	#sDataSet tmp ON ct.RowID = tmp.RowID
	        END

			IF @pActionType IN('I','U','D') BEGIN
				SELECT @sRecCount = COUNT(*) FROM #sDataSet
				SET @sRuningIndex=1;
				DECLARE @dSyncUrl	AS nvarchar(3000);
				DECLARE @dSyncCRMUrl AS nvarchar(3000);			
				WHILE @sRuningIndex <= @sRecCount BEGIN
				    SET @dSyncUrl = NULL;
					SELECT @dType = wType,@dXmlRowId=RowID,@dAgentLineGrp = wLineGrp, @dXmlAgentCodeIn=wAgentCodeIn FROM #sDataSet WHERE wRowNum=@sRuningIndex;
					IF (@pActionType IN('I','U') AND @dType IN('AGENT','AUTH','STORE')) OR (@pActionType='D' AND @dType IN('AGENT','AUTH'))
					BEGIN
	        			--EXEC spa.SynRecToOthLineGrp
						--(
							/*
							@pCompMainNo	 = @pMainCompNo,
							@pTableName		 = 'mAgent',
							@pRowId			 = @dXmlRowId,
							@pActionType	 = @pActionType, -- I/U/D
							@pAgentLineGrp	 = @dAgentLineGrp,
							@pSyncType		 = 'AGENTONLY',  --'DEFAULT', 'PHOTOONLY', 'AGENTONLY'
							@pIsPostNow		 = 0,
							@pErrCode		 = @pErrCode OUTPUT,
							@pErrMsg		 = @pErrMsg OUTPUT
							*/
						--)
						SELECT TOP 1 @dSyncUrl = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_URL_' + @dAgentLineGrp;
					    IF @dSyncUrl IS NOT NULL
						BEGIN
							SELECT @vXML=
								(SELECT @pMainCompNo		AS pCompMainNo,
										'mAgent'		AS pTableName,
										@dXmlRowId		AS pRowId,
										@pActionType	AS pActionType,
										@dAgentLineGrp  AS pAgentLineGrp,
										'AGENTONLY'		AS pSyncType,
										0				AS pIsPostNow
								FOR XML RAW('Record'), ROOT('DataSet'))

							EXEC [spa].[SetQueProcs] 'SYOTHGRP', @vXML,@pErrCode OUTPUT, @pErrMsg OUTPUT
						END

						/*
						-- Sysc To CRM's API
						SELECT TOP 1 @dSyncCRMUrl = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_CRM_URL';
					    IF @dSyncCRMUrl IS NOT NULL
						BEGIN
							SELECT @vXML=
								(SELECT @pMainCompNo		AS pCompMainNo,
										'mAgent'			AS pTableName,
										@dXmlRowId			AS pRowId,
										@pActionType		AS pActionType
								FOR XML RAW('Record'), ROOT('DataSet'))

							EXEC [spa].[SetQueProcs] 'SYCRMGRP', @vXML,@pErrCode OUTPUT, @pErrMsg OUTPUT
						END
						*/
					-- Sysc To CRM's API
						/*
						set @dSyncCRMUrl =null
						SELECT TOP 1 @dSyncCRMUrl = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_CRM_URL';
					    IF @dSyncCRMUrl IS NOT NULL	
						BEGIN					
							declare @dCurDt					AS datetime = GETDATE(),
									@dCurYearMth			AS varchar(6),
									@dSettleExcludeLineGrp	AS nvarchar(40),									
									@dPushVerNo				AS nvarchar(100),
									@dCRMLicKey				AS varchar(40) = 'F0819B38847740A3A822D975CAA7E30A',
									@dApiName				AS varchar(50) = 'CRM_API_',
									@dDataXml				AS xml,								
									@dDataStr				AS nvarchar(max) = ''
							SET @dDataXml = (
									SELECT TOP 1 wAgentCodeIn as AgentId
									FROM dbo.mAgent WHERE RowID = @dXmlRowId
									FOR XML PATH ('magent')
								);
			
							SET @dSyncUrl = @dSyncCRMUrl + '/api/updateAgent'+'?key='+@dCRMLicKey	
							SET @dApiName = @dApiName + 'Agent'
							SET @dDataStr = @dDataStr + dbo.fn_UrlEncode(dbo.fn_XmlToJson(@dDataXml));				
							--SET @dDataStr = @dDataStr + '&action=' + @pActionType;

							EXEC [spa].[WriteApiLog] 
								@pCompNo = @pMainCompNo,
								@pApiName = @dApiName,
								@pQueryStr = @dSyncUrl,
								@pPostData = @dDataStr,
								@pTranType = 'O',
								@pSrc = 'MARY',
								@pResponse = '',
								@pFailCnt = 0,
								@pReferRID = @dXmlRowId,
								@pStatus = 'O',
								@pActionDt = NULL,
								@pType = 'SYNC',
								@pRtnCode = @pErrCode OUTPUT,
								@pErrMsg = @pErrMsg OUTPUT
						END
						*/
					END
					SET @sRuningIndex = @sRuningIndex + 1;
				END
				IF @pErrCode <> 0 RAISERROR (@pErrMsg, 16, 1);
			END

	        IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[mAgent] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	            SET @pErrCode = 1;
				RAISERROR ('Deleted operation is not allowed', 16, 1);
	        END

			-- Return RowID affected
			SELECT
	        	RowID = RowID
	        FROM
	        	#sDataSet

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

	    EXEC sp_xml_removedocument @sDocHandle
	END
GO
