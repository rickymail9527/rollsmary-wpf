--REGION Data Manipulation
/* relate method if add field
	spa.mAgentInsert, spa.mAgentUpdate
	dbo.vwAgent, dbo.spqGetAgentByAgentCode, dbo.spqNewAgentCodeList	
	util.spzCreateAgentSeq
*/
CREATE PROCEDURE [spa].[SetAgentInsert_SyncProc]
	/* 戶口>戶口列表 */
	@pAgentRID		BIGINT,
    @pRtnCode		INT OUTPUT,
	@pErrMessage	NVARCHAR(2000) OUTPUT
AS 
SET NOCOUNT ON 
SET XACT_ABORT ON  
	
BEGIN TRY

    DECLARE @sProc VARCHAR(50) = 'spa.SetAgentInsert_SyncProc'
	DECLARE @sSyncUOAppUrl nvarchar(max)
	DECLARE	@sApiName AS varchar(50)

	----------------------------------------------------
	-- Get Agent Record Data
	DECLARE @RowID BIGINT, @wCompNo INT, @wType VARCHAR(50), @wAuthIdentity VARCHAR(10)
	
	SELECT @wCompNo = wCompNo, @wType = wType, @wAuthIdentity = wAuthIdentity
	FROM mAgent
	WHERE RowID = @pAgentRID
			
	BEGIN TRANSACTION

	/************************************************/
	-- Sync to UOApp (Agent or Auth)
	/************************************************/	
	IF (@wType IN ('AGENT', 'AUTH')) BEGIN
		SET @sApiName = 'UOAppAgent'
		SET @sSyncUOAppUrl = ISNULL((SELECT wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_UOAPP_URL'), '') + 'CustomerData/CustomerInformation';

		EXEC [spa].[WriteApiLog] 
					@pCompNo = @wCompNo,
					@pApiName = @sApiName,
					@pQueryStr = @sSyncUOAppUrl,
					@pPostData = N'',
					@pTranType = 'O',
					@pSrc = 'RollsMary',
					@pResponse = N'',
					@pFailCnt = 0,
					@pReferRID = @pAgentRID,
					@pStatus = 'O',
					@pActionDt = NULL,
					@pType = '',
					@pRtnCode = @pRtnCode OUTPUT,
					@pErrMsg = @pErrMessage OUTPUT	
	END

	/************************************************/
	-- Sync to UOApp (Update Agent's Tel No to Auth's Tel if Auth is Boss or Owner)
	/************************************************/	
	IF (@wType = 'AUTH' AND @wAuthIdentity IN ('BOSS', 'OWNER')) BEGIN
		SET @sApiName = 'UOAppAgent'
		EXEC [spa].[WriteApiLog] 
					@pCompNo = @wCompNo,
					@pApiName = @sApiName,
					@pQueryStr = @sSyncUOAppUrl,
					@pPostData = N'',
					@pTranType = 'O',
					@pSrc = 'RollsMary',
					@pResponse = N'',
					@pFailCnt = 0,
					@pReferRID = @pAgentRID,
					@pStatus = 'O',
					@pActionDt = NULL,
					@pType = '',
					@pRtnCode = @pRtnCode OUTPUT,
					@pErrMsg = @pErrMessage OUTPUT	
	END

	COMMIT
	
	/*
		
		-- Boss Tel
		;WITH cteLineGrpOutside AS (
		SELECT 
    		wLineGrp
		FROM
    		mCompanyLineGrp clg
		WHERE
    		clg.wExpireYearMth = '' and wLineGrp != ''
		GROUP BY
    		wLIneGrp
		), cteBossAndOwnerTel AS (
			SELECT
    			a.wAgentCodeIn,
    			wBossTel = isnull((
    				SELECT STUFF((
					SELECT ',' + ISNULL(wTel, '')
    				FROM dbo.mAgent WITH(NOLOCK)
        			WHERE wType = 'AUTH' AND wAuthIdentity IN ('BOSS','OWNER') AND wStatus='A' AND wAgentCode=a.wAgentCode
					FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, '')
				),'')
			FROM 
				dbo.mAgent a WITH (NOLOCK)
			LEFT JOIN
    			cteLineGrpOutside lgo ON a.wLineGrp = lgo.wLineGrp
			WHERE 
				(a.wType = 'AGENT') AND (a.wAgentLevel >= 2) AND (a.wIsShareGrp != 'Y')
			AND
    			lgo.wLineGrp IS NULL
		) ,cteView 
		AS(
			SELECT  
					a.RowID, a.wAgentCodeIn, a.wAgentCode, a.wAgentCode_Old, a.wCName, a.wEName, a.wSex, a.wNationality, 
					a.wBirthDate, a.wIDType, a.wIDNo, a.wStatus, a.wType, a.wUpdDt, a.wTel, ac.wCardNo, ct.wCapitalAmt,
					a.wAccountType,
					ISNULL(mLookUp.wTitle, N'') as wAccountTypeName,
					a.wLineGrp, wViewGrp = ISNULL(a.wViewGrp, ''),
					isnull(aBoss.wBossTel,'') as wBossTel
			FROM    dbo.mAgent AS a LEFT OUTER JOIN
					dbo.eCreditTran AS ct ON ct.wStatus = 'O' AND ct.wCapitalAmt > 0 AND 
					ct.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN
					dbo.mAgentCard AS ac ON a.wAgentCodeIn = ac.wAgentCodeIn AND ac.wStatus = 'A' AND ac.wType = 30
			LEFT JOIN
				cteBossAndOwnerTel aBoss ON a.wAgentCodeIn = aBoss.wAgentCodeIn
			LEFT JOIN
				mLookUp on mLookUp.wCode = a.wAccountType
			WHERE          (a.wType IN ('AGENT', 'AUTH')) AND (a.wAgentLevel >= 2) AND (a.wIsShareGrp <> 'Y') AND mLookUp.wType = 'AGENT_ACCT_TYPE'
		)
   		SELECT TOP 1 RowID, wAgentCodeIn, wAgentCode, wAgentCode_Old, wCName, wEName, wSex, wNationality, wBirthDate, wIDType, wIDNo, wStatus, wType, wUpdDt, wTel, wCardNo, wCapitalAmt
			,wAccountType, wAccountTypeName, wLineGrp, wViewGrp, wBossTel
		INTO #uoApp_Agent
		FROM cteView 
		WHERE 
			(wAgentCode = @wAgentCode AND wStatus = 'A' AND wType = 'AGENT') 
		ORDER BY wAgentCode;

		IF (SELECT COUNT(*) FROM #uoApp_Agent) > 0 BEGIN
			SET @zDataStr = ''

			-- Sync To UOApp
			SET @zDataXml = (Select 
								m.wAgentCodeIn as acsid,
								m.wType as AgentType,
								m.wAgentCode as AgentCode,
								m.wCardNo AS CardNo,
								m.wCName as AgentCName,
								m.wEName AS AgentEName,
								convert(varchar(1), m.wSex) AS Sex,
								m.wNationality AS Nationality,
								m.wAccountTypeName AS AccountTypeName,
								CASE WHEN m.wBirthDate IS NULL THEN '' else convert(varchar(19), m.wBirthDate,120) END AS BirthDate,
								CASE WHEN m.wLineGrp IN ('V', 'U', 'Q') OR m.wViewGrp IN ('JO') THEN '' ELSE m.wBossTel END AS Tel,
								m.wIDNo AS IdCardNo,
								m.wIDType AS IdCardType,
								'U' AS ActionType,
								CASE WHEN m.wStatus = 'A' THEN 'A' ELSE 'D' END AS Status,
								CASE WHEN m.wCapitalAmt > 0 THEN 'Y' ELSE 'N' END AS IsShareHolder
								FROM 
								#uoApp_Agent m
								FOR XML PATH ('agent')
							)
			SET @zDataStr= dbo.fn_XmlToJson(@zDataXml)
			EXEC [spa].[WriteApiLog] 
							@pCompNo = @wCompNo,
							@pApiName = @zApiName,
							@pQueryStr = @zSyncUOUrl,
							@pPostData = @zDataStr,
							@pTranType = 'O',
							@pSrc = 'RollsMary',
							@pResponse = '',
							@pFailCnt = 0,
							@pReferRID = @zSyncRefRowID,
							@pStatus = 'O',
							@pActionDt = NULL,
							@pType = '',
							@pRtnCode = @zErrCode OUTPUT,
							@pErrMsg = @zErrMsg OUTPUT
        END

		-- Insert mAgent to Smartsoft Push API
		SET @zDataXml = NULL
		SET @zDataStr = NULL
		SELECT @zDataXml=
			(SELECT @pRowCompNo		AS pCompMainNo,
					'mAgent'		AS pTableName,
					@zSyncRefRowID	AS pRowId,
					'I'				AS pActionType,
					@wLineGrp		AS pAgentLineGrp,
					'DEFAULT'		AS pSyncType,
					0				AS pIsPostNow
			FOR XML RAW('Record'), ROOT('DataSet'))
		
		EXEC [spa].[SetQueProcs] 'SYOTHGRP', @zDataXml,@zErrCode OUTPUT, @zErrMsg OUTPUT
		------------------------------------------------------------------------------------------------

	
	--Tran Log
	DECLARE @sAgentLogNewXml XML;
	SELECT @sAgentLogNewXml = 
	   (SELECT a.* 
			FROM [dbo].[mAgent] AS a 
			WHERE RowID = @RowID
			FOR XML RAW('Record'), ROOT('DataSet'));

	EXEC [spa].[ProcessTranLog] 'mAgent', @RowID, 'I', @sAgentLogNewXml, NULL, @pRtnCode OUTPUT, @pErrMessage OUTPUT;

    IF @wType = 'agent'
	   BEGIN
		  -- check if reserved rows is enough for adding mAgentLevel records 
		  SET @vAgentLevelRowTot = 1 + (SELECT
									    COUNT(*)
								  FROM mAgentLevel
								  WHERE wAgentCodeIn = @wUpLvlAgentCodeIn
								    AND wExpireYearMth = '')
		  IF @vAgentLevelRowTot > @vAgentLevelRowReserved
			 BEGIN
				EXEC dbo.spaGetRowID @pRowCompNo, 'mAgentLevel', @vAgentLevelRowTot, @vAgentLevelRowID OUTPUT
				SET @vAgentLevelRowID -= @vAgentLevelRowTot - 1
			 END
		  -- add records to mAgentLevel for Upper Level
		  INSERT INTO mAgentLevel (
				    RowID,
				    wAgentCodeIn,
				    wAgentLevel,
				    wLvlAgentCodeIn,
				    wEffectYearMth,
				    wExpireYearMth,
				    wType,
				    wIsShareGrp,
				    wShareLevel,
                    wGroupHasCapital
                    )
		  SELECT
			    ROW_NUMBER() OVER (ORDER BY wAgentLevel) + @vAgentLevelRowID - 1,
			    @wAgentCodeIn,
			    wAgentLevel,
			    wLvlAgentCodeIn,
			    @vCurrYearMth,
			    N'',
			    N'AGENT',
			    wIsShareGrp,
			    wShareLevel,
                wGroupHasCapital
		  FROM mAgentLevel
		  WHERE wAgentCodeIn = @wUpLvlAgentCodeIn AND wExpireYearMth = ''

          DECLARE @sGroupHasCapital BIT = 0

          SELECT @sGroupHasCapital = wGroupHasCapital FROM mAgentLevel WHERE wAgentCodeIn = @wUpLvlAgentCodeIn AND wAgentCodeIn = wLvlAgentCodeIn AND wExpireYearMth = ''
		  -- add record to mAgentLevel for Current Level
		  INSERT INTO mAgentLevel (
				    RowID,
				    wAgentCodeIn,
				    wAgentLevel,
				    wLvlAgentCodeIn,
				    wEffectYearMth,
				    wExpireYearMth,
				    wType,
				    wIsShareGrp,
				    wShareLevel, 
                    wGroupHasCapital
                    )
		  VALUES (@vAgentLevelRowID + @vAgentLevelRowReserved - 1, @wAgentCodeIn, CAST(@wAgentLevel AS INT), @wAgentCodeIn, @vCurrYearMth, N'',
			    N'AGENT', @wIsShareGrp, @wShareLevel, @sGroupHasCapital)

		  -- add record to Settlement Item Set 
		  -- (no need to create commission setting if agent level is 1 or is share group)
		  SET @vPeriodCodeIn = CAST(@wCompNo AS VARCHAR(2)) + '_' + @vCurrYearMth + '_00'
		  IF (@wAgentLevel != 1
		  AND @wIsShareGrp != 'Y')
			 BEGIN
				EXEC spa.SettleItemSetCreate @pRtnCode OUTPUT, @pErrMessage, @pRowCompNo, @vPeriodCodeIn, @wAgentCodeIn, @wUpdBy, @wUpdDt
			 END
		  --select @wAgentCode, @wAgentLevel, @wIsShareGrp, @pRowCompNo, @vPeriodCodeIn, @wAgentCodeIn, @wUpdBy, @wUpdDt	

		  -- add record to Settlement Item Level
		  -- check if reserved rows is enough for adding eSettleItemSetLevel records		
		  IF @vAgentLevelRowTot > @vAgentLevelRowReserved
			 BEGIN
				EXEC dbo.spaGetRowID @pRowCompNo, 'eSettleItemSetLevel', @vAgentLevelRowTot, @vSettleSetLevelRowID OUTPUT
				SET @vSettleSetLevelRowID -= @vAgentLevelRowTot - 1
			 END
		  INSERT INTO eSettleItemSetLevel
		  (
				    RowID,
				    wAgentCodeIn,
				    wLvlAgentCodeIn,
				    wAgentLevel,
				    wEffectYearMth,
				    wExpireYearMth,
				    wType,
				    wIsShareGrp,
				    wShareLevel)
		  SELECT
			    ROW_NUMBER() OVER (ORDER BY wAgentLevel) + @vSettleSetLevelRowID - 1,
			    wAgentCodeIn,
			    wLvlAgentCodeIn,
			    wAgentLevel,
			    @vCurrYearMth,
			    N'',
			    wType,
			    wIsShareGrp,
			    wShareLevel
		  FROM mAgentLevel
		  WHERE
		  wAgentCodeIn = @wAgentCodeIn
	   AND wLvlAgentCodeIn <> ''
		  ORDER BY
				 wAgentLevel


		-- UPDATE AgentLevel Staging table
        DECLARE @sAgentLevelRtnMsg VARCHAR(200)
		EXEC spaUpdLevListSummary @wAgentCodeIn, @sAgentLevelRtnMsg
		

	   END
       
	--UPDATE AgentCodeIn First
	UPDATE #sDataSet_SetUsrSMSTel_Tmp SET wAgentCodeIn = @wAgentCodeIn
	UPDATE #sDataSet_SetUsrSMSGroupSet_Tmp SET wAgentCodeIn = @wAgentCodeIn
	
	--SELECT * FROM #sDataSet_SetUsrSMSTel_Tmp
	--SELECT * FROM #sDataSet_SetUsrSMSGroupSet_Tmp

	IF (SELECT COUNT(1) FROM #sDataSet_SetUsrSMSTel_Tmp) > 0 
	BEGIN
		SET @pUsrSMSTel = (SELECT * FROM #sDataSet_SetUsrSMSTel_Tmp FOR XML RAW('Record'), ROOT('DataSet') );

  		-- Update eUsrSMSTel             
		EXEC spa.SetUsrSMSTel @pUsrSMSTel,@pRowCompNo,NULL,@pRtnCode OUTPUT,@pErrMessage OUTPUT,'N'     

	END

	IF (SELECT COUNT(1) FROM #sDataSet_SetUsrSMSGroupSet_Tmp) > 0 
	BEGIN
		SET @pUsrSMSGroupSet = (SELECT * FROM #sDataSet_SetUsrSMSGroupSet_Tmp FOR XML RAW('Record'), ROOT('DataSet') );

		-- Update eUsrSMSGroupSet             
		EXEC spa.SetUsrSMSGroupSet @pUsrSMSGroupSet,@pRowCompNo,NULL,@pRtnCode OUTPUT,@pErrMessage OUTPUT,'N' 
    END

	COMMIT

	/************************************************/
	-- send Email when create agent
    DECLARE @sRecipients VARCHAR(MAX)
    DECLARE @sSubject NVARCHAR(100)
    DECLARE @sMessage NVARCHAR(200)
    BEGIN TRY
	   SELECT
			@sRecipients = wValue
	   FROM mSysTable
	   WHERE wItemCode = 'NOTIFY_AG_CHG'
		AND wType = 'EMAIL'
	   IF @sRecipients != ''
	  AND ISNULL(@wAuthIdentity, '') != 'ASSISTANT'
	  AND ISNULL(@wAuthIdentity, '') != 'BOSS'
		  BEGIN
			 SET @sSubject = N'新開戶口 ' + @wAgentCode
			 SET @sMessage = N'新開戶口 : (' + @wAgentCode + N') ' + @wCName
			 EXEC msdb.dbo.sp_send_dbmail 'SUNCITY', @recipients = @sRecipients,
			 @subject = @sSubject,
			 @body = @sMessage,
			 @body_format = 'TEXT';
		  END
    END TRY
    BEGIN CATCH
    END CATCH
    /************************************************/

	/************************************************/
	-- BTM Agent AccountType
    IF @wType = 'AGENT' BEGIN
		DECLARE 
			@sPostData NVARCHAR(500),
			@sURLBTM NVARCHAR(200)

		SELECT @sURLBTM = wValue FROM mSysTable WHERE wItemCode = 'URL_BTM_AGENT_ACCOUNT_TYPE';
		-- BTM Card
        SET @sPostData = CONCAT('system_id=ACSRollex&license_key=42e1b32782cf58bc453499d5177c6c7d&agent_code_id=', @wAgentCodeIn, '&agent_code=', @wAgentCode, '&new_level=', @wAccountType, '&old_level=', @wAccountType);
		-- UAT &license_key=testing123456
		-- LIVE &license_key=42e1b32782cf58bc453499d5177c6c7d
        EXEC [spa].[WriteApiLog]
			@pCompNo = @wCompNo,
			@pApiName = N'BTMAgentAccType',
			--UAT
			--@pQueryStr = 'http://202.175.173.218:12288/rest/agent_level_change.php',
			--LIVE
			@pQueryStr = @sURLBTM,
			@pPostData = @sPostData,
			@pTranType = 'O',
			@pSrc = 'SQL',
			@pResponse = N'',
			@pFailCnt = 0,
			@pReferRID = @wAgentCodeIn,
			@pStatus = 'O',
			@pActionDt = NULL,
			@pType = ''
	/************************************************/
	END

	/*************************************************/
	/******* Sync to CRM API                         */
	/************************************************/
	IF @wType IN ('AGENT', 'AUTH') BEGIN
		declare @dAgentCodeIn varchar(14)
		declare @dSyncCRMUrl nvarchar(3000)
		declare @dSyncUrl nvarchar(3000)		
		declare @dXmlRowId bigint
		declare @pErrCode int
		declare @pErrMsg  nvarchar(200)
		declare @pActionType varchar(1)
		declare @dCurDt					AS datetime = GETDATE(),
				@dCurYearMth			AS varchar(6),
				@dSettleExcludeLineGrp	AS nvarchar(40),									
				@dPushVerNo				AS nvarchar(100),
				@dCRMLicKey				AS varchar(40) = '',
				@dApiName				AS varchar(50) = 'CRM_API_',
				@dDataXml				AS xml,								
				@dDataStr				AS nvarchar(max) = ''
		set @dXmlRowId=@RowID
		set @dSyncCRMUrl =null
		set @pErrCode =0
		set @pErrMsg =''
		set @pActionType='A'
		set @dSyncCRMUrl =null
		set @dCRMLicKey  =null
		SELECT TOP 1 @dSyncCRMUrl = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_CRM_URL';
		SELECT TOP 1 @dCRMLicKey = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_CRM_KEY';
		IF @dSyncCRMUrl IS NOT NULL	and @dCRMLicKey is not null
		BEGIN
			if @wType='AUTH'
			begin
				Select Top 1 
					@dAgentCodeIn = wAgentCodeIn,
					@dXmlRowId = RowID 
				from 
					dbo.mAgent 
				where wAgentCode =@wAgentCode 
					and wType='AGENT' 
					and wStatus ='A'
			end				
			else			 				
				SET @dAgentCodeIn=@wAgentCodeIn;

			--SELECT TOP 1 @dAgentCodeIn=wAgentCodeIn FROM dbo.mAgent WHERE RowID = @dXmlRowId
			
			SET @dSyncUrl = @dSyncCRMUrl + '/api/updateAgent'+'?key='+@dCRMLicKey	
			SET @dApiName = @dApiName + 'Agent'
			--SET @dDataStr = 'AgentId='+@dAgentCodeIn
			SET @dDataStr = '{"AgentId":"'+@dAgentCodeIn+'"}'				
			EXEC [spa].[WriteApiLog] 
				@pCompNo = @pRowCompNo,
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
	END
	/**********************************************************/
	--Tran Log
	DECLARE @sAgentLogNewXml XML;
	SELECT @sAgentLogNewXml = 
	   (SELECT a.* 
			FROM [dbo].[mAgent] AS a 
			WHERE RowID = @RowID
			FOR XML RAW('Record'), ROOT('DataSet'));

	 EXEC [spa].[ProcessTranLog] 'mAgent', @RowID, 'I', @sAgentLogNewXml, NULL, @pRtnCode OUTPUT, @pErrMessage OUTPUT;

	/**********************************************************/
	-- @2014-6-25 Insert mAgent to Smartsoft Push API
	IF @wType IN('AGENT','AUTH','STORE') AND @pIsSyncOthLineGrp = 1
	BEGIN
	   EXEC spa.SynRecToOthLineGrp
		--(
			@pCompMainNo	 = @pRowCompNo,
			@pTableName		 = 'mAgent',
			@pRowId			 = @RowID,
			@pActionType	 = 'I', -- I/U/D
			@pAgentLineGrp	 = @wLineGrp,
			@pSyncType		 = 'AGENTONLY',  --'DEFAULT', 'PHOTOONLY', 'AGENTONLY'
			@pIsPostNow		 = 0,
			@pErrCode		 = @pRtnCode OUTPUT,
			@pErrMsg		 = @pErrMessage OUTPUT
		--)
	END
	IF @pRtnCode <> 0 RAISERROR (@pErrMessage, 16, 1);

    SET @pRtnCode = 0
    SET @pErrMessage = 'OK'

    /* RESULT */
	select a.RowID, a.wCompNo, a.wCageCodeIn, a.wAgentCode, a.wGroupNo, a.wAgentNo, a.wAgentCode_Src, a.wAgentCode_Old, 
		a.wShareGrp, a.wAgentCode_Display, a.wSubCode, a.wAgentCodeIn, a.wCName, a.wEName, a.wNickName, a.wSex, 
		a.wBirthDate, a.wAddress, a.wTel, a.wTelSMS, a.wTelSMS_Roll, a.wIDType, a.wOthersIDType, a.wIDNo, a.wIDExpireDate, a.wNationality, a.wProvince, a.wLang1, 
		a.wLang2, a.wEmail, a.wRemark, a.wGroupRemark, a.wWebPassword, a.wAgentLevel, a.wUpLvlAgentCodeIn, a.wIntroducerCodeIn, 
		a.wIntroducerCodeIn2, a.wIntroducerRemark, a.wAllLevelAgentCodeIn, a.wMemberCardNo, a.wAuComm, a.wAuStore, a.wAuIOU, 
		a.wAuRoom, a.wAuTicket, a.wAuExp, a.wAuStoreBook, a.wAuShopping, a.wAuOther, a.wAuOtherRemark, a.wRelateAgentCodeIn, a.wAccountType, 
		a.wAccountType1, a.wCreateDate, a.wTerminateDate, a.wLineGrp, a.wStatus, a.wCurAgentCodeIn, a.wCurAgentCode, a.wType, 
		a.wUpdBy, a.wUpdDt, a.wTelSMS_IOU, a.wStoreLock, a.wStoreNegative, a.wSort1, a.wSort2, a.wSort3, a.wShareJoinDate, 
		a.wIsShareGrp, a.wShareLevel, a.wStoreAmt, a.wStoreNoInt, a.wTelSMS_Exp, a.wSmsSingleRoom, a.wTelOther, a.wIntroducerStaff,
		a.wAcctType,a.wAppliedBy,a.wTitle,a.wTitleOther,a.wLastName,
		a.wFirstName,a.wPinyin,a.wPhoneOthers,a.wPhoneSameAsSms ,
		a.wSmsTested ,a.wWeibo,a.wWeChat,a.wQQ,a.wFacebook,a.wSMS_Remark,a.wWhatsapp,a.wLine,a.wOtherSocialMedia,
		a.wPostalCode,a.wStaffReferral,a.wSpokenLang,a.wSpokenOther,a.wWrittenLang,
		a.wContactMethod ,a.wHasNameCard,a.wCrtby,
		a.wApprovedby,a.wCountry, a.wDtCrt,a.wPassptExpiry,a.wDtApproved,
		a.wCanBeElite,a.wIsInterestedInGoft,a.wIsBindingMobileSunApps,a.wIsNameCardProvided,a.wOverseasVIPExp,a.wOverseasVIPExpDtl,
		a.wRelation, a.wRelativeName, a.wRelativeDepartment,
		a.wAgentType,a.wLevelType,a.wHoldStoreCashChip,a.wStoreNegativeAmt,
		a.wExpTerminate, a.wExpAutoTransfer, a.wEliteMember, a.wViewGrp
        FROM [dbo].[mAgent] as a 
		where RowID = @RowID



    set @pRtnCode = 0
    set @pErrMessage = 'OK'
    EXEC sp_xml_removedocument @vDocHandle
	*/
    RETURN 0
        
end try

begin catch
    If @@trancount <> 0 rollback tran

	/*
	BEGIN /* Prepare Login Info */
    declare @vLogInfo nvarchar(max)
    set @vLogInfo = 
        '<SessionInfo: ' + fns.ToString(@pSessionInfo) + '>'
        + '<RowID:' + fns.ToString(@RowID) + '>'
		+ '<wCompNo:' + fns.ToString(@wCompNo) + '>'
		+ '<wCageCodeIn:' + fns.ToString(@wCageCodeIn) + '>'
		+ '<wGroupNo:' + fns.ToString(@wGroupNo) + '>'
		+ '<wAgentNo:' + fns.ToString(@wAgentNo) + '>'
		+ '<wAgentCode:' + fns.ToString(@wAgentCode) + '>'
		+ '<wAgentCode_Src:' + fns.ToString(@wAgentCode_Src) + '>'
		+ '<wAgentCode_Old:' + fns.ToString(@wAgentCode_Old) + '>'
		+ '<wAgentCode_Display:' + fns.ToString(@wAgentCode_Display) + '>'
		+ '<wShareGrp:' + fns.ToString(@wShareGrp) + '>'
		+ '<wSubCode:' + fns.ToString(@wSubCode) + '>'
		+ '<wAgentCodeIn:' + fns.ToString(@wAgentCodeIn) + '>'
		+ '<wCName:' + fns.ToString(@wCName) + '>'
		+ '<wEName:' + fns.ToString(@wEName) + '>'
		+ '<wNickName:' + fns.ToString(@wNickName) + '>'
		+ '<wSex:' + fns.ToString(@wSex) + '>'
		+ '<wBirthDate:' + fns.ToString(@wBirthDate) + '>'
		+ '<wAddress:' + fns.ToString(@wAddress) + '>'
		+ '<wTel:' + fns.ToString(@wTel) + '>'
		+ '<wTelSMS:' + fns.ToString(@wTelSMS) + '>'
		+ '<wTelSMS_Roll:' + fns.ToString(@wTelSMS_Roll) + '>'
		+ '<wIDType:' + fns.ToString(@wIDType) + '>'
		+ '<wOthersIDType:' + fns.ToString(@wOthersIDType) + '>'
		+ '<wIDNo:' + fns.ToString(@wIDNo) + '>'
		+ '<wIDExpireDate:' + fns.ToString(@wIDExpireDate) + '>'
		+ '<wNationality:' + fns.ToString(@wNationality) + '>'
		+ '<wProvince:' + fns.ToString(@wProvince) + '>'
		+ '<wLang1:' + fns.ToString(@wLang1) + '>'
		+ '<wLang2:' + fns.ToString(@wLang2) + '>'
		+ '<wEmail:' + fns.ToString(@wEmail) + '>'
		+ '<wRemark:' + fns.ToString(@wRemark) + '>'
		+ '<wGroupRemark:' + fns.ToString(@wGroupRemark) + '>'
		+ '<wWebPassword:' + fns.ToString(@wWebPassword) + '>'
		+ '<wAgentLevel:' + fns.ToString(@wAgentLevel) + '>'
		+ '<wUpLvlAgentCodeIn:' + fns.ToString(@wUpLvlAgentCodeIn) + '>'
		+ '<wIntroducerCodeIn:' + fns.ToString(@wIntroducerCodeIn) + '>'
		+ '<wIntroducerCodeIn2:' + fns.ToString(@wIntroducerCodeIn2) + '>'
		+ '<wIntroducerRemark:' + fns.ToString(@wIntroducerRemark) + '>'
		+ '<wAllLevelAgentCodeIn:' + fns.ToString(@wAllLevelAgentCodeIn) + '>'
		+ '<wMemberCardNo:' + fns.ToString(@wMemberCardNo) + '>'
		+ '<wAuComm:' + fns.ToString(@wAuComm) + '>'
		+ '<wAuStore:' + fns.ToString(@wAuStore) + '>'
		+ '<wAuIOU:' + fns.ToString(@wAuIOU) + '>'
		+ '<wAuRoom:' + fns.ToString(@wAuRoom) + '>'
		+ '<wAuTicket:' + fns.ToString(@wAuTicket) + '>'
		+ '<wAuExp:' + fns.ToString(@wAuExp) + '>'
		+ '<wAuStoreBook:' + fns.ToString(@wAuStoreBook) + '>'
		+ '<wAuShopping:' + fns.ToString(@wAuShopping) + '>'
		+ '<wAuOther:' + fns.ToString(@wAuOther) + '>'
		+ '<wAuOtherRemark:' + fns.ToString(@wAuOtherRemark) + '>'
		+ '<wRelateAgentCodeIn:' + fns.ToString(@wRelateAgentCodeIn) + '>'
		+ '<wAccountType:' + fns.ToString(@wAccountType) + '>'
		+ '<wAccountType1:' + fns.ToString(@wAccountType1) + '>'
		+ '<wCreateDate:' + fns.ToString(@wCreateDate) + '>'
		+ '<wTerminateDate:' + fns.ToString(@wTerminateDate) + '>'
		+ '<wLineGrp:' + fns.ToString(@wLineGrp) + '>'
		+ '<wStatus:' + fns.ToString(@wStatus) + '>'
		+ '<wCurAgentCodeIn:' + fns.ToString(@wCurAgentCodeIn) + '>'
		+ '<wCurAgentCode:' + fns.ToString(@wCurAgentCode) + '>'
		+ '<wType:' + fns.ToString(@wType) + '>'
		+ '<wUpdBy:' + fns.ToString(@wUpdBy) + '>'
		+ '<wUpdDt:' + fns.ToString(@wUpdDt) + '>'
		+ '<wTelSMS_IOU:' + fns.ToString(@wTelSMS_IOU) + '>'
		+ '<wStoreLock:' + fns.ToString(@wStoreLock) + '>'
		+ '<wStoreNegative:' + fns.ToString(@wStoreNegative) + '>'
		+ '<wSort1:' + fns.ToString(@wSort1) + '>'
		+ '<wSort2:' + fns.ToString(@wSort2) + '>'
		+ '<wSort3:' + fns.ToString(@wSort3) + '>'
		+ '<wShareJoinDate:' + fns.ToString(@wShareJoinDate) + '>'
		+ '<wIsShareGrp:' + fns.ToString(@wIsShareGrp) + '>'
		+ '<wShareLevel:' + fns.ToString(@wShareLevel) + '>'
		+ '<wStoreAmt:' + fns.ToString(@wStoreAmt) + '>'
		+ '<wStoreNoInt:' + fns.ToString(@wStoreNoInt) + '>'
		+ '<wTelSMS_Exp:' + fns.ToString(@wTelSMS_Exp) + '>'
		+ '<wSmsSingleRoom:' + fns.ToString(@wSmsSingleRoom) + '>'
		+ '<wTelOther:' + fns.ToString(@wTelOther) + '>'
		+ '<wIntroducerStaff:' + fns.ToString(@wIntroducerStaff) + '>'
		+ '<wCity:' + fns.ToString(@wCity) + '>'
		+ '<wAuthBy:' + fns.ToString(@wAuthBy) + '>'
		+ '<wAcctType:' + fns.ToString(@wAcctType) + '>'
		+ '<wAppliedBy:' + fns.ToString(@wAppliedBy) + '>'
		+ '<wTitle:' + fns.ToString(@wTitle) + '>'
		+ '<wTitleOther:' + fns.ToString(@wTitleOther) + '>'
		+ '<wPinyin:' + fns.ToString(@wPinyin) + '>'
		+ '<wPhoneOthers:' + fns.ToString(@wPhoneOthers) + '>'
		+ '<wPhoneSameAsSms:' + fns.ToString(@wPhoneSameAsSms) + '>'
		+ '<wSmsTested:' + fns.ToString(@wSmsTested) + '>'
		+ '<wWeibo:' + fns.ToString(@wWeibo) + '>'
		+ '<wWeChat:' + fns.ToString(@wWeChat) + '>'
		+ '<wQQ:' + fns.ToString(@wQQ) + '>'
		+ '<wFacebook:' + fns.ToString(@wFacebook) + '>'
		+ '<wSMS_Remark:' + fns.ToString(@wSMS_Remark) + '>'
		+ '<wWhatsapp:' + fns.ToString(@wWhatsapp) + '>'
		+ '<wLine:' + fns.ToString(@wLine) + '>'
		+ '<wOtherSocialMedia:' + fns.ToString(@wOtherSocialMedia) + '>'
		+ '<wPostalCode:' + fns.ToString(@wPostalCode) + '>'
		+ '<wCounty:' + fns.ToString(@wCounty) + '>'
		+ '<wStaffReferral:' + fns.ToString(@wStaffReferral) + '>'
		+ '<wSpokenLang:' + fns.ToString(@wSpokenLang) + '>'
		+ '<wSpokenOther:' + fns.ToString(@wSpokenOther) + '>'
		+ '<wWrittenLang:' + fns.ToString(@wWrittenLang) + '>'
		+ '<wContactMethod:' + fns.ToString(@wContactMethod) + '>'
		+ '<wHasNameCard:' + fns.ToString(@wHasNameCard) + '>'
		+ '<wCrtby:' + fns.ToString(@wCrtby) + '>'
		+ '<wApprovedby:' + fns.ToString(@wApprovedby) + '>'
		+ '<wCountry:' + fns.ToString(@wCountry) + '>'
		+ '<wPassptExpiry:' + fns.ToString(@wPassptExpiry) + '>'
		+ '<wDtCrt:' + fns.ToString(@wDtCrt) + '>'
		+ '<wDtApproved:' + fns.ToString(@wDtApproved) + '>'
		+ '<wCanBeElite:' + fns.ToString(@wCanBeElite) + '>'
		+ '<wIsInterestedInGoft:' + fns.ToString(@wIsInterestedInGoft) + '>'
		+ '<wIsBindingMobileSunApps:' + fns.ToString(@wIsBindingMobileSunApps) + '>'
		+ '<wIsNameCardProvided:' + fns.ToString(@wIsNameCardProvided) + '>'
		+ '<wOverseasVIPExp:' + fns.ToString(@wOverseasVIPExp) + '>'
		+ '<wOverseasVIPExpDtl:' + fns.ToString(@wOverseasVIPExpDtl) + '>'
		+ '<wRelation:' + fns.ToString(@wRelation) + '>'
		+ '<wRelativeName:' + fns.ToString(@wRelativeName) + '>'
		+ '<wRelativeDepartment:' + fns.ToString(@wRelativeDepartment) + '>'
		+ '<wAgentType:' + fns.ToString(@wAgentType) + '>'
		+ '<wLevelType:' + fns.ToString(@wLevelType) + '>'
		+ '<wHoldStoreCashChip:' + fns.ToString(@wHoldStoreCashChip) + '>'
		+ '<wStoreNegativeAmt:' + fns.ToString(@wStoreNegativeAmt) + '>'
		+ '<wOccupation:' + fns.ToString(@wOccupation) + '>'
		+ '<wPost:' + fns.ToString(@wPost) + '>'
		+ '<wAssetsReport:' + fns.ToString(@wAssetsReport) + '>'
		+ '<wOverseasTimes:' + fns.ToString(@wOverseasTimes) + '>'
		+ '<wOverseasArea:' + fns.ToString(@wOverseasArea) + '>'
		+ '<wOverseasFrequency:' + fns.ToString(@wOverseasFrequency) + '>'
		+ '<wOtherCageCredit:' + fns.ToString(@wOtherCageCredit) + '>'
		+ '<wOtherCage:' + fns.ToString(@wOtherCage) + '>'
		+ '<wOtherCageType:' + fns.ToString(@wOtherCageType) + '>'
		+ '<wAgentCreateAmt:' + fns.ToString(@wAgentCreateAmt) + '>'
		+ '<wPercentAgent:' + fns.ToString(@wPercentAgent) + '>'
		+ '<wPercentPlayer:' + fns.ToString(@wPercentPlayer) + '>'
        + '<wIsDirectCreditAcc:' + fns.ToString(@wIsDirectCreditAcc) + '>'
        + '<wNoIVR:' + fns.ToString(@wNoIVR) + '>'
        + '<wImportRid:' + fns.ToString(@wImportRid) + '>'
		+ '<wFormNumber:' + fns.ToString(@wFormNumber) + '>'
		+ '<wExpTerminate:' + fns.ToString(@wExpTerminate) + '>'
		+ '<wExpAutoTransfer:' + fns.ToString(@wExpAutoTransfer) + '>'
		+ '<wEliteMember:' + fns.ToString(@wEliteMember) + '>'
		+ '<wViewGrp:' + fns.ToString(@wViewGrp) + '>'
		+ '<wTelebetCurrCode:' + fns.ToString(@wTelebetCurrCode) + '>'
		+ '<wIsSysTelbPw:' + fns.ToString(@wIsSysTelbPw) + '>'
		+ '<wTelbCashType:' + fns.ToString(@wTelbCashType) + '>'
		
	END

    set @pRtnCode = -1
	exec spa.WriteErrorLog @pRowCompNo, @wCompNo, @vProc, @vLogInfo, @pRtnCode output, @pErrMessage output

	EXEC sp_xml_removedocument @vDocHandle
	EXEC sp_xml_removedocument @vDocHandle_UsrSMSTel 
	EXEC sp_xml_removedocument @vDocHandle_UsrSMSGroupSet 
	*/
    RETURN -1

END CATCH
--ENDREGION