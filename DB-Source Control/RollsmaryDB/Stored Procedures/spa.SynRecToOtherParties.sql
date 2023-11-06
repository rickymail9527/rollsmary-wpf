SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SynRecToOtherParties]
(
	/*
		DECLARE @sRtnErrCode INT = 0, @sRtnErrMsg NVARCHAR(200)=''
		--EXEC [spa].[SynRecToOtherParties] 10, 'AGENT', 1000010180, null, 'I' , @sRtnErrCode, @sRtnErrMsg
		EXEC [spa].[SynRecToOtherParties] 10, 'AGENT', 1000010180, null, 'U' , @sRtnErrCode, @sRtnErrMsg
		SELECT @sRtnErrCode, @sRtnErrMsg
		--------------------
		** Detail sample at Bottom
		--------------------
		-- 未move gei setting (mSysTab), 考慮?
		CENTROID_WEBAPI_ENDPOINT
		COMPLAINT_SUNPEOPLE_URL

		--2019-10-09 R#63448,OP#33889,[一熊API] suncitygroup/account/sync和apiSUN/V1/GetAgent 加月結身份
		--2019-10-12 OP#34339,[一熊API] suncitygroup/account/sync和apiSUN/V1/GetAgent 加月結身份API新增内容（欠M 100 天的label、新查數易的會籍日期、新查數易的級別日期、大額、高額、巨額）
		--2019-10-24 如果同會籍就拿現時會籍，如果不同會籍就拿當月一開始的身份,如果有null情況存在，則股東戶口為S01,不是股東戶口為N01 
		--2019-11-11 OP#34700, FEATURE [新會籍] apiSUN/V1 API 新增 MD和VIP 主-跟進人
		--2019-11-22 OP#34871,[新會籍] 欠M label 問題更新，参考sp:GetSMSAgentCreditLabel call fnGetDirectCreditAccAgentList
		--2019-11-28 OP#34846,OP#32175, 取最後等級用新錶SUNERP.dbo.AgentAccType
		--2019-12-02 如果json裡面嵌套了數據，要加多""，因為Queue那邊是要轉成Dictionary<string,string>的
		--2019-12-26 欠M100天包括壞賬和停M戶口
		--2020-01-03 OP#35685,壞賬或停M戶口Sync "arrears_100_days":"Y" 
		--2020-01-22_21:50:45 OP#36540.P1. arrears_100_days 扣除個人借貸(參考[spq].[GetAgentCreditLabel])
	*/

	@pCompMainNo	INT,
	@pActionName	VARCHAR(100),	-- AGENT, AGENT_CRM2015_ACCTUPDOWN, EXPENSE_INSTANT, USER 
	@pSyncRefRowID	BIGINT,  ---  data RowID
	@pSyncData		XML,  ---  sync using parameter data
	@pActionType	VARCHAR(10), -- I/U/D
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT,
	@pTestModel		INT = 0  --0 run  <> 0 TestModel
)
AS
BEGIN
	SET NOCOUNT ON;

	CREATE TABLE #sTmpSyncAgentList (
		 RowID BIGINT NOT NULL ,
		 wAgentCodeIn VARCHAR(14) NOT NULL ,
		 wAgentCode NVARCHAR(20) NULL ,
		 wAgentCode_Old NVARCHAR(20) NULL ,
		 wCName NVARCHAR(30) NULL ,
		 wEName NVARCHAR(40) NULL ,
		 wSex CHAR(1) NULL ,
		 wNationality VARCHAR(3) NULL ,
		 wBirthDate DATE NULL ,
		 wIDType VARCHAR(50) NULL ,
		 wIDNo VARCHAR(50) NULL ,
		 wStatus CHAR(1) NULL ,
		 wType VARCHAR(50) NULL ,
		 wUpdDt DATETIME2 NULL ,
		 wTel NVARCHAR(150) NULL ,
		 wCardNo VARCHAR(50) NULL ,
		 wCapitalAmt NUMERIC NULL ,
		 wAccountType VARCHAR(10) NULL ,
		 wAccountTypeName NVARCHAR(50) NULL ,
		 wLineGrp NVARCHAR(10) NULL ,
		 wViewGrp NVARCHAR(10) NULL ,
		 wBossTel NVARCHAR(MAX) NULL,
		 wIsActivatePoker CHAR(1) NULL		 
		);

	CREATE TABLE #sTmpSyncAgentList_AUTH (
		 RowID BIGINT NOT NULL ,
		 wAgentCodeIn VARCHAR(14) NOT NULL ,
		 wAgentCode NVARCHAR(20) NULL ,
		 wAgentCode_Old NVARCHAR(20) NULL ,
		 wCName NVARCHAR(30) NULL ,
		 wEName NVARCHAR(40) NULL ,
		 wSex CHAR(1) NULL ,
		 wNationality VARCHAR(3) NULL ,
		 wBirthDate DATE NULL ,
		 wIDType VARCHAR(50) NULL ,
		 wIDNo VARCHAR(50) NULL ,
		 wStatus CHAR(1) NULL ,
		 wType VARCHAR(50) NULL ,
		 wUpdDt DATETIME2 NULL ,
		 wTel NVARCHAR(150) NULL ,
		 wCardNo VARCHAR(50) NULL ,
		 wCapitalAmt NUMERIC NULL ,
		 wAccountType VARCHAR(10) NULL ,
		 wAccountTypeName NVARCHAR(50) NULL ,
		 wLineGrp NVARCHAR(10) NULL ,
		 wViewGrp NVARCHAR(10) NULL ,
		 wBossTel NVARCHAR(MAX) NULL
		);

	   DECLARE @sCurDateTime DATETIME2(7) = dbo.fnUTC8Now()

	   --CREATE TABLE #sMDAgentLst (
		  --wAgentCodeIn VARCHAR(14),
		  --wUpdDt	  DATETIME2(7)
	   --);

	   --用於算欠M, 查沒有壞賬的戶口List
	   CREATE TABLE #sNonBadDebtLst(
	   		wAgentCodeIn		VARCHAR(14),
	   );
	   
	   --用於算欠M不超過xx天
	   CREATE TABLE #sMarkerDownLineAgent(
	   		wAgentCodeIn		VARCHAR(14),
	   		wLvlAgentCodeIn		VARCHAR(14)
	   );
	   
	   --欠M多少天, 用於查是否"欠M大於等於100天"
	   CREATE TABLE #sIOUOverdue100DaysLst (
	   		wAgentCodeIn	VARCHAR(14)
	   );

	   --MD和VIP 主-跟進人
	   CREATE TABLE #sMainFollowerGroup (
	        wAgentCodeIn	VARCHAR(14) ,
	   		wMainFollowerGroup	VARCHAR(10),
			wMainFollower  NVARCHAR(50)
	   );
	   --MD和VIP_JSon 主-跟進人
	   CREATE TABLE #sAgentFollowerGroup (
	        wAgentCodeIn	VARCHAR(14) ,
	   		wMdMainFollowerGroup	NVARCHAR(max),
			wVipMainFollowerGroup  NVARCHAR(max)
	   );
	/* use for check parameter
		DECLARE @sErrStr NVARCHAR(100)
		SET @sErrStr = CAST(@pCompMainNo AS varchar) +'/'+CAST(@pActionName AS varchar) +'/'+CAST(@pSyncRefRowID AS varchar) +'/'+CAST(@pActionType AS varchar)
		EXEC spa.WriteErrorLog @pCompMainNo, @pCompMainNo, 'SynRecToOtherParties', @sErrStr, '', ''
	*/
	------------------------------------------
	DECLARE
		@sSyncUrl AS nvarchar(3000),
		@sApiName AS varchar(50) = '',
		@sDataXml AS XML,
        @sDataStr AS nvarchar(max) = '',
		@sSyncRefRowID BIGINT 

	DECLARE @sDocHandle INT    
		
	-- Start Process API
	BEGIN TRY	
		SET @pTestModel = ISNULL(@pTestModel, 0);
		SET @sSyncRefRowID = @pSyncRefRowID;
		EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pSyncData

		IF @pActionName IN ('AGENT','AGENT_IMMEDIATE') BEGIN
			DECLARE @sAgent_AgentCodeIn  VARCHAR(14), @sAgent_AgentCode NVARCHAR(20), @sAgent_UpLvlAgentCodeIn VARCHAR(14), @sAgent_AccountType NVARCHAR(15), @sAgent_CompNo INT
			DECLARE @sAgent_Type VARCHAR(50), @sAgent_AuthIdentity VARCHAR(10), @sAgent_Status CHAR(1), @sAgent_WrttenLang VARCHAR(50)
			DECLARE @sIsExist_TmpAgentList VARCHAR(1) = 'N'
			DECLARE @sCompNo INT, @sCompCName NVARCHAR(30), @sLocation VARCHAR(50)
			DECLARE @sPokerPassword VARCHAR(50)
			DECLARE @sAgent_MthEnd_AccountTypeName NVARCHAR(50) = '', @sAgent_MthEnd_AccountSubTypeName NVARCHAR(50) = '', @sAgent_MthEnd_AccountTypeCode VARCHAR(10) = '', @sCurPeriod VARCHAR(6)
			DECLARE @sAgent_Arreas_100_Days CHAR(1) = 'N',@sAgent_Membership_Due_DateTime DATETIME2,@sAgent_Membership__Level_DueDateTime  DATETIME2,
			        @sAgent_BigPlayer_1000 CHAR(1) = '' ,@sAgent_BigPlayer_3000 CHAR(1) = '', @sAgent_BigPlayer_5000 CHAR(1) = '';
		    DECLARE @sAgentMthEndAccountType VARCHAR(10) = '' , @sAgentCurAccountType VARCHAR(10) = '',
					@sLastUpdateAccountTypeFromDateTime DATETIME2(7), @sLastUpdateAccountTypeToDateTime DATETIME2(7), @sLastUpdateAccountType VARCHAR(10),
					@sSnapShotAccountType VARCHAR(10), @sMainCompNo INT = 95
            DECLARE @sMdMainFollowerGroup NVARCHAR(max) ,@sVipMainFollowerGroup NVARCHAR(max),@sAgentFollower NVARCHAR(max);

			-- Get Agent Info			
			SELECT m.*, ISNULL(pa.IsActivatePoker,'N') AS wIsActivatePoker,ISNULL(pa.ExcludePokerComm,'N') AS wExcludePokerComm,ISNULL(pa.IsPokerMNotic,'N') AS wIsPokerMNotic , pa.[Password] AS wPokerPassword
				INTO #sSyncAgentList
				FROM dbo.mAgent m
				LEFT JOIN SUNERP.dbo.PokerAgent AS pa ON m.wAgentCodeIn = pa.AgentCodeIn
				WHERE m.RowID = @sSyncRefRowID

			SELECT @sAgent_AgentCodeIn = ISNULL(wAgentCodeIn,''), @sAgent_AgentCode = ISNULL(wAgentCode,''), @sAgent_UpLvlAgentCodeIn = ISNULL(wUpLvlAgentCodeIn,''), @sAgent_AccountType = ISNULL(wAccountType,''), @sAgent_CompNo = sal.wCompNo,
				   @sAgent_Type = ISNULL(wType,''), @sAgent_AuthIdentity = ISNULL(wAuthIdentity,''), @sAgent_Status = ISNULL(sal.wStatus,''), @sAgent_WrttenLang = ISNULL(wWrittenLang, ''),
				   @sCompNo = ISNULL(mc.wCompNo,0), @sCompCName = ISNULL(mc.wCName,''), @sLocation = ISNULL(mc.wLocation,''), @sPokerPassword = wPokerPassword
				FROM #sSyncAgentList sal
				LEFT JOIN dbo.mCompany AS mc ON mc.wCompNo = sal.wCompNo

			--因為SUNERP.dbo.AgentAccTypeSnapshot是跟mSettlePeriod一樣的,在月底早上8點run
			SELECT @sCurPeriod = CONCAT(msp.wYear,msp.wMonth), @sLastUpdateAccountTypeFromDateTime = msp.wStartDateTime, @sLastUpdateAccountTypeToDateTime=msp.wEndDateTime
			FROM RollsMary.dbo.mSettlePeriod msp
			WHERE msp.wCompNo = @sMainCompNo AND
				  @sCurDateTime BETWEEN msp.wStartDateTime AND msp.wEndDateTime

			--2019-10-24 如果同會籍就拿現時會籍，如果不同會籍就拿當月一開始的身份,如果有null情況存在，則股東戶口為S01,不是股東戶口為N01
			SELECT @sSnapShotAccountType = aats.AccountType FROM SUNERP.dbo.AgentAccTypeSnapshot aats WHERE  AgentCodeIn = @sAgent_AgentCodeIn AND YearMth = @sCurPeriod

			--OP#34902,[新會籍] 一熊API 優化
			IF @sAgent_AccountType IN ('N01','S01','S02') OR @sSnapShotAccountType IS NULL
			BEGIN
				SET @sAgentMthEndAccountType = @sAgent_AccountType
			END
			ELSE
			BEGIN
				SELECT TOP 1 @sLastUpdateAccountType = eaatt.wAccountTypeTo
				FROM RollsMary.dbo.eAgentAccountTypeTranV2  eaatt
				WHERE eaatt.wAgentCodeIn = @sAgent_AgentCodeIn AND
				      eaatt.wUpdDt >= @sLastUpdateAccountTypeFromDateTime AND
					  eaatt.wUpdDt < @sLastUpdateAccountTypeToDateTime AND
					  (LEFT(eaatt.wAccountTypeTo,1) = LEFT(@sSnapShotAccountType,1))
					  AND eaatt.wRecStatus = 'A' --2019-11-28 加上过滤wRecStatus = 'A'
				ORDER BY eaatt.wUpdDt DESC

				SET @sAgentMthEndAccountType = ISNULL(@sLastUpdateAccountType,@sAgent_AccountType) --如果沒有直接用當前的
			END

			--2019-10-09 R#63448,OP#33889,[一熊API] suncitygroup/account/sync和apiSUN/V1/GetAgent 加月結身份
		   SELECT @sAgent_MthEnd_AccountTypeName = ISNULL(CASE WHEN CHARINDEX('-',mlu.wTitle) = 0 THEN ISNULL(mlu.wTitle,'') ELSE LEFT(mlu.wTitle,CHARINDEX('-',mlu.wTitle) - 1) END,''),
				  @sAgent_MthEnd_AccountSubTypeName = ISNULL(CASE WHEN  CHARINDEX('-',mlu.wTitle) = 0 THEN '' ELSE RIGHT(mlu.wTitle, LEN(mlu.wTitle) - CHARINDEX('-',mlu.wTitle)) END,''),
				  @sAgent_MthEnd_AccountTypeCode = ISNULL(@sAgentMthEndAccountType,'')
		        FROM   RollsMary.dbo.mLookUp mlu WHERE  mlu.wType = 'AGENT_ACCT_TYPE' AND mlu.wCode = @sAgentMthEndAccountType
		
             
			----2019-10-12 OP#34339,[一熊API] suncitygroup/account/sync和apiSUN/V1/GetAgent 加月結身份API新增内容（欠M100天的label、新查數易的會籍日期、新查數易的級別日期）
		 --  ;WITH cteAgentMembership AS (
			--	SELECT ea.wMemberDate,  ea.wLevelDate, ea.wUpdDt   
			--	       FROM dbo.eAgentAccountTypeTranV2 ea WHERE  ea.wAgentCodeIn = @sAgent_AgentCodeIn
			--	UNION  ALL
			--	SELECT NULL AS wMemberDate, NULL AS wLevelDate ,vaatt.wUpdDt 
			--	       FROM  arch.vwAgentAccountTypeTran AS vaatt WHERE  vaatt.wAgentCodeIn = @sAgent_AgentCodeIn
			--	UNION  ALL
			--	SELECT NULL AS wMemberDate, NULL AS wLevelDate ,eaatt.wUpdDt 
			--	       FROM  dbo.eAgentAccountTypeTran  AS eaatt WHERE  eaatt.wAgentCodeIn = @sAgent_AgentCodeIn		   
			--)
			--SELECT TOP 1 @sAgent_Membership_Due_DateTime = ams.wMemberDate, @sAgent_Membership__Level_DueDateTime = ams.wLevelDate FROM  cteAgentMembership ams ORDER BY wUpdDt DESC 
			SELECT TOP 1 @sAgent_Membership_Due_DateTime = aat.MemberDate , @sAgent_Membership__Level_DueDateTime = aat.LevelDate FROM SUNERP.dbo.AgentAccType aat WHERE aat.AgentCodeIn = @sAgent_AgentCodeIn
			
			--2019-12-26 欠M100天包括壞賬和停M戶口
		    --欠M100
		    --;WITH cteDirectCreditAccLst AS (
			--	SELECT ma.wAgentCodeIn
			--	FROM #sSyncAgentList sat
			--	INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = sat.wAgentCodeIn
			--	WHERE  ma.wIsDirectCreditAcc = 'Y'
			--),
			--cteBadDebtLst AS (
			--	SELECT mae.wAgentCodeIn
			--	FROM dbo.mAgentExt AS mae
			--	INNER JOIN cteDirectCreditAccLst cdca ON mae.wAgentCodeIn =  cdca.wAgentCodeIn
			--	WHERE ISNULL(mae.wCreditBlackList, '') = 'Y'
			--)
			--INSERT INTO #sNonBadDebtLst(wAgentCodeIn)
			--SELECT cdca.wAgentCodeIn 
			--	FROM cteDirectCreditAccLst AS cdca
			--	LEFT JOIN cteBadDebtLst cbd ON cdca.wAgentCodeIn = cbd.wAgentCodeIn
			--	WHERE cbd.wAgentCodeIn IS  NULL  --股東-- 除了信貸黑名單的股東

			;WITH cteDirectLevel AS (
				SELECT mal.wAgentCodeIn, sat.wAgentCodeIn AS wLvlAgentCodeIn, MAX(mal2.wAgentLevel) AS wDirectLevel
				FROM dbo.mAgentLevel mal
				INNER JOIN #sSyncAgentList sat ON sat.wAgentCodeIn = mal.wLvlAgentCodeIn
				INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = sat.wAgentCodeIn AND ma.wIsDirectCreditAcc = 'Y'
				INNER JOIN dbo.mAgentLevel mal2 ON mal.wAgentCodeIn = mal2.wAgentCodeIn AND ISNULL(mal2.wExpireYearMth,'') = ''
				INNER JOIN dbo.mAgent ma2 ON mal2.wLvlAgentCodeIn = ma2.wAgentCodeIn AND (ISNULL(ma2.wIsDirectCreditAcc,'N') = 'Y' OR ma2.wAgentLevel = 1)
				WHERE ISNULL(mal.wExpireYearMth,'') = '' 
				GROUP BY mal.wAgentCodeIn, sat.wAgentCodeIn
			)		
			--直接授信Agent的下線,排除其他直接授信或其下線...
			--2019-11-22 OP#34871,[新會籍] 欠M label 問題更新，参考sp:GetSMSAgentCreditLabel call fnGetDirectCreditAccAgentList
			INSERT INTO #sMarkerDownLineAgent(wAgentCodeIn, wLvlAgentCodeIn)
			SELECT dl.wAgentCodeIn, dl.wLvlAgentCodeIn
				FROM cteDirectLevel dl	
				INNER JOIN mAgentLevel mal ON dl.wAgentCodeIn = mal.wAgentCodeIn AND ISNULL(mal.wExpireYearMth,'') = '' AND (dl.wDirectLevel <= mal.wAgentLevel AND mal.wLvlAgentCodeIn = dl.wLvlAgentCodeIn)

			--欠M天數大於等於100
			;WITH cteAgent100DayLst AS (
			SELECT dla.wLvlAgentCodeIn AS wAgentCodeIn
				FROM dbo.mAgentIOU iou
				INNER JOIN #sMarkerDownLineAgent dla ON iou.wAgentCodeIn = dla.wAgentCodeIn
				WHERE (iou.wOutstanding - iou.wFreezeAmt > 0) AND iou.wOverdue = 'Y'
					  AND iou.wMType <> 'CH' --OP#36540.P1. arrears_100_days 扣除個人借貸(參考[spq].[GetAgentCreditLabel])
				GROUP BY dla.wLvlAgentCodeIn
				HAVING MAX(DATEDIFF(DAY, ISNULL(iou.wCheckOutDateTime, iou.wCurDateTime), @sCurDateTime) - ISNULL(iou.wCreditDay, 0) + 1) >= 100
			 UNION ALL 
			 SELECT  sal.wAgentCodeIn 
				FROM  #sSyncAgentList sal 
				INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = sal.wAgentCodeIn
				INNER JOIN dbo.mAgentExt mae ON mae.wAgentCodeIn = sal.wAgentCodeIn 
					AND  (( ISNULL(mae.wCreditBlackList,'') = 'Y' AND ma.wIsDirectCreditAcc = 'Y') OR  ISNULL(mae.wStopM,'') = 'Y' ) 
				)
				INSERT INTO #sIOUOverdue100DaysLst(wAgentCodeIn)
				SELECT DISTINCT wAgentCodeIn  FROM cteAgent100DayLst
			
			SELECT  @sAgent_Arreas_100_Days = IIF(iou.wAgentCodeIn IS NULL,'N','Y') 
			    FROM  #sIOUOverdue100DaysLst iou  
				WHERE iou.wAgentCodeIn = @sAgent_AgentCodeIn 		
						
            --MD和VIP 主-跟進人
			INSERT INTO #sMainFollowerGroup(wAgentCodeIn,wMainFollowerGroup,wMainFollower)
			SELECT maf.wAgentCodeIn,
				wDeptCode_CRM,
			    mt.wName +'-'+mu.wCName + N'(主)'AS mainFollower
			FROM dbo.mAgentFollow maf
				INNER JOIN mAgentFollowDtl mafd ON maf.RowID = mafd.wAgentFollowRid AND mafd.wStatus = 'A' AND mafd.wYearMth = ''
				INNER JOIN dbo.mDepartment md ON maf.wDeptRid = md.RowID  AND md.wActive = 'A'
				INNER JOIN dbo.mTeam mt ON maf.wTeamRid = mt.RowID AND mt.wStatus = 'A'
				INNER JOIN dbo.mUsr mu ON mafd.wUsrRid = mu.RowID AND mu.wStatus = 'ACTIVE'
				WHERE maf.wAgentCodeIn = @sAgent_AgentCodeIn AND maf.wStatus = 'A' AND maf.wYearMth = '' AND wDeptCode_CRM IN ('MD','VIP') AND mafd.wIsMainInCharge = 'Y'
            
			--2019-11-11 OP#34700, FEATURE [新會籍] apiSUN/V1 API 新增 MD和VIP 主-跟進人
			SET  @sMdMainFollowerGroup = ( SELECT wMainFollower AS mdMainFollwer FROM #sMainFollowerGroup WHERE wMainFollowerGroup = 'MD' FOR JSON PATH )
            SET  @sVipMainFollowerGroup= ( SELECT wMainFollower AS vipMainFollwer FROM #sMainFollowerGroup WHERE wMainFollowerGroup = 'VIP' FOR JSON PATH )
			INSERT INTO #sAgentFollowerGroup(wAgentCodeIn,wMdMainFollowerGroup,wVipMainFollowerGroup)
			SELECT @sAgent_AgentCodeIn,ISNULL(@sMdMainFollowerGroup,'[]'),ISNULL(@sVipMainFollowerGroup,'[]')
			SET  @sAgentFollower = (SELECT JSON_QUERY(wMdMainFollowerGroup) AS mdMainFollowerGroup , JSON_QUERY(wVipMainFollowerGroup) AS vipMainFollowerGroup FROM #sAgentFollowerGroup FOR JSON PATH)

			IF @sAgent_AgentCodeIn = '' BEGIN
				GOTO spExit;
			END

			TRUNCATE TABLE #sTmpSyncAgentList
			TRUNCATE TABLE #sTmpSyncAgentList_AUTH
		END

		-----------------------------
		/* For Agent Insert, Update */
		IF @pActionName IN ('AGENT','AGENT_IMMEDIATE')
		BEGIN
			
			/* Cancel Sync to UOApp at 2017/11/30
			/******************/
			-- Sync To UOAPP  (SYNC_UOAPP_URL, UOAPP_URL)
			SET @sSyncUrl = dbo.fnTrim(ISNULL((SELECT wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_UOAPP_URL'), ''))
			IF (@sAgent_Type IN ('AGENT', 'AUTH') AND @sAgent_AuthIdentity != 'MDBOSS') AND @sSyncUrl != '' BEGIN	-- MD Boss 幕老
				SET @sApiName = 'UOAppAgent';
				SET @sSyncUrl = @sSyncUrl + 'CustomerData/CustomerInformation';
				SET @pErrCode = 0
				SET @pErrMsg = ''			

				IF (@pActionType = 'I') BEGIN
					SET @sDataXml = (Select 
											m.wAgentCodeIn as acsid,
											m.wType as AgentType,
											m.wAgentCode as AgentCode,
											'' AS CardNo,
											m.wCName as AgentCName,
											m.wEName AS AgentEName,
											convert(varchar(1), m.wSex) AS Sex,
											m.wNationality AS Nationality,
											'' AS AccountTypeName,
											(CASE WHEN m.wBirthDate IS NULL THEN '' else convert(varchar(19), m.wBirthDate,120) END) AS BirthDate,
											'' AS Tel,
											m.wIDNo AS IdCardNo,
											m.wIDType AS IdCardType,
											'I' AS ActionType,
											(CASE WHEN m.wStatus = 'A' THEN 'A' ELSE 'D' END) AS Status
										FROM #sSyncAgentList m
										FOR XML PATH ('agent')
									)		
				END
				ELSE IF (@pActionType = 'U') BEGIN
					IF @sIsExist_TmpAgentList = 'N' BEGIN
						INSERT INTO #sTmpSyncAgentList ( RowID, wAgentCodeIn, wAgentCode, wAgentCode_Old, wCName, wEName, wSex, wNationality, wBirthDate, wIDType, wIDNo, wStatus, wType,
													 wUpdDt, wTel, wCardNo, wCapitalAmt, wAccountType, wAccountTypeName, wLineGrp, wViewGrp, wBossTel )
						EXEC spq.GetUOAPP_Agent 
							@pAgentCodeIn = @sAgent_AgentCodeIn, -- varchar(14)
							@pAgentCode = '', -- nvarchar(20)
							@pUpdDt = null -- datetime
						SET @sIsExist_TmpAgentList = 'Y';
					END

					SET @sDataXml = (Select
											m.wAgentCodeIn as acsid,
											m.wType as AgentType,
											m.wAgentCode as AgentCode,
											m.wCardNo AS CardNo,
											m.wCName as AgentCName,
											m.wEName AS AgentEName,
											convert(varchar(1), m.wSex) AS Sex,
											m.wNationality AS Nationality,
											m.wAccountTypeName AS AccountTypeName,
											(CASE WHEN m.wBirthDate IS NULL THEN '' else convert(varchar(19), m.wBirthDate,120) END) AS BirthDate,
											(CASE WHEN m.wLineGrp IN ('V','U','Q') OR m.wViewGrp IN ('JO') THEN '' ELSE m.wBossTel END) AS Tel,
											m.wIDNo AS IdCardNo,
											m.wIDType AS IdCardType,
											'U' AS ActionType,
											(CASE WHEN m.wStatus = 'A' THEN 'A' ELSE 'D' END) AS Status,
											(CASE WHEN ISNULL(m.wCapitalAmt, 0) >0 THEN 'Y' ELSE 'N' END) AS IsShareHolder
										FROM #sTmpSyncAgentList m
										FOR XML PATH ('agent')
									)		
				END

				SET @sDataStr= dbo.fn_XmlToJson(@sDataXml)
				IF @sDataStr <> ''
				BEGIN
					EXEC [spa].[WriteApiLog] 
									@pCompNo = @pCompMainNo,
									@pApiName = @sApiName,
									@pQueryStr = @sSyncUrl,
									@pPostData = @sDataStr,
									@pTranType = 'O',
									@pSrc = 'RollsMary',
									@pResponse = '',
									@pFailCnt = 0,
									@pReferRID = @sSyncRefRowID,
									@pStatus = 'O',
									@pActionDt = NULL,
									@pType = '',
									@pRtnCode = @pErrCode OUTPUT,
									@pErrMsg = @pErrMsg OUTPUT
				END
			END

			
			/******************/
			-- Sync To UOAPP (SYNC_UOAPP_URL, UOAPP_URL)
			-- Update Agent's Tel No to Auth's Tel (if Auth is Boss or Owner), GetUOAPP_Agent will get the BossorOwnerTel From mAgent Where wType = 'AUTH' AND wAuthIdentity IN ('BOSS','OWNER')
			SET @sSyncUrl = dbo.fnTrim(ISNULL((SELECT wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_UOAPP_URL'), '')) 
			IF (@sAgent_Type = 'AUTH' AND @sAgent_AuthIdentity IN ('BOSS','OWNER') AND @sAgent_AuthIdentity != 'MDBOSS') AND @sSyncUrl != '' BEGIN				
				--DECLARE @sTmpAgentRowID BIGINT
				SET @sApiName = 'UOAppAgent';
				SET @sSyncUrl = @sSyncUrl + 'CustomerData/CustomerInformation';
				SET @pErrCode = 0
				SET @pErrMsg = ''

				INSERT INTO #sTmpSyncAgentList_AUTH ( RowID, wAgentCodeIn, wAgentCode, wAgentCode_Old, wCName, wEName, wSex, wNationality, wBirthDate, wIDType, wIDNo, wStatus,
				                                  wType, wUpdDt, wTel, wCardNo, wCapitalAmt, wAccountType, wAccountTypeName, wLineGrp, wViewGrp, wBossTel )
					EXEC spq.GetUOAPP_Agent 
						@pAgentCodeIn = @sAgent_UpLvlAgentCodeIn, -- varchar(14)
						@pAgentCode = '', -- nvarchar(20)
						@pUpdDt = null -- datetime
			
				IF (SELECT COUNT(*) FROM #sTmpSyncAgentList_AUTH WHERE wStatus ='A') > 0 BEGIN			
					SET @sDataXml = (Select
											m.wAgentCodeIn as acsid,
											m.wType as AgentType,
											m.wAgentCode as AgentCode,
											m.wCardNo AS CardNo,
											m.wCName as AgentCName,
											m.wEName AS AgentEName,
											convert(varchar(1), m.wSex) AS Sex,
											m.wNationality AS Nationality,
											m.wAccountTypeName AS AccountTypeName,
											(CASE WHEN m.wBirthDate IS NULL THEN '' else convert(varchar(19), m.wBirthDate,120) END) AS BirthDate,
											(CASE WHEN m.wLineGrp IN ('V','U','Q') OR m.wViewGrp IN ('JO') THEN '' ELSE m.wBossTel END) AS Tel,
											m.wIDNo AS IdCardNo,
											m.wIDType AS IdCardType,
											'U' AS ActionType,
											(CASE WHEN m.wStatus = 'A' THEN 'A' ELSE 'D' END) AS Status
										FROM #sTmpSyncAgentList_AUTH m
										FOR XML PATH ('agent')
									)		
					SET @sDataStr= dbo.fn_XmlToJson(@sDataXml)
					IF @sDataStr <> ''
					BEGIN
						EXEC [spa].[WriteApiLog] 
										@pCompNo = @pCompMainNo,
										@pApiName = @sApiName,
										@pQueryStr = @sSyncUrl,
										@pPostData = @sDataStr,
										@pTranType = 'O',
										@pSrc = 'RollsMary',
										@pResponse = '',
										@pFailCnt = 0,
										@pReferRID = @sSyncRefRowID,
										@pStatus = 'O',
										@pActionDt = NULL,
										@pType = '',
										@pRtnCode = @pErrCode OUTPUT,
										@pErrMsg = @pErrMsg OUTPUT
					END
				END
			END
			*/
			            
			/******************/
			-- Sync To SUNAPP  (SUNAPP_URL)
			-- 一熊戶口同步（R#23405,OP#4682）
			SET @sSyncUrl = dbo.fnTrim(ISNULL((SELECT wValue FROM dbo.mSysTable WHERE wItemCode = 'SUNAPP_URL'), ''));
			IF (@sAgent_Type IN ('AGENT', 'AUTH') AND @sAgent_AuthIdentity != 'MDBOSS') AND @sSyncUrl != '' BEGIN
				DECLARE @sTmpTelDialCode VARCHAR(max), @sTmpTel VARCHAR(max), @sTmpSunBinding VARCHAR(max), @sTmpBindingSunAppTel NVARCHAR(300),@sTmpTelStatus NVARCHAR(max)
				DECLARE @cuTmpSunAppTel_RID INT, @cuTmpSunAppTel_Tel VARCHAR(500)
				SET @sApiName = CASE WHEN @pActionName = 'AGENT_IMMEDIATE' THEN 'SUNAppAgent_IMMEDIATE' ELSE 'SUNAppAgent' END ;
				SET @sSyncUrl = @sSyncUrl;
				SET @pErrCode = 0
				SET @pErrMsg = ''
				SET @sTmpTelDialCode = ''
				SET @sTmpTel = ''
				SET @sTmpSunBinding = ''
				SET @sTmpTelStatus = ''
				

				IF (@sAgent_Type IN ('AGENT', 'AUTH')) BEGIN
					-- Get mAgentExt-wBindingSunAppTe
					/*
					SET @sTmpBindingSunAppTel = ISNULL((SELECT wBindingSunAppTel FROM mAgentExt WHERE wBindingSunAppTel != '' AND wAgentCodeIn = @sAgent_AgentCodeIn AND wBindingSunAppTel LIKE '%[^a-zA-z]%'), '')
					IF @sTmpBindingSunAppTel != '' BEGIN
						--
						CREATE TABLE #TmpSyncSunAppTel(
							wRowID INT IDENTITY(1,1),
							wAgentCodeIn VARCHAR(14),
							wTel VARCHAR(500)
						)  
						CREATE NONCLUSTERED INDEX PI_Temp ON #TmpSyncSunAppTel (wAgentCodeIn, wTel)

						CREATE TABLE #sTmpSyncBindingTel  (
							wRowID INT IDENTITY(1,1),
							wRefRowID INT DEFAULT 0,
							wItem NVARCHAR(100),
							wDailCode INT DEFAULT 0,
							wTel VARCHAR(200),
						)
						--
						INSERT INTO #TmpSyncSunAppTel (wAgentCodeIn, wTel)
						VALUES(@sAgent_AgentCodeIn, @sTmpBindingSunAppTel)
							
						INSERT INTO #sTmpSyncBindingTel (wRefRowID, wItem)
						SELECT a.wRowID, a.wTel 
							FROM #TmpSyncSunAppTel a 
							WHERE a.wTel Not LIKE '%,%' 

						-- loop and records containing comma							
						DECLARE curAgent CURSOR FOR 
							SELECT a.wRowID, a.wTel 
							FROM #TmpSyncSunAppTel a 
							WHERE a.wTel LIKE '%,%' 
							ORDER BY a.wRowID
						OPEN curAgent
						FETCH NEXT FROM curAgent 
						INTO @cuTmpSunAppTel_RID, @cuTmpSunAppTel_Tel

						WHILE @@FETCH_STATUS = 0
						BEGIN
							INSERT INTO #sTmpSyncBindingTel (wRefRowID, wItem)
							SELECT @cuTmpSunAppTel_RID, b.item FROM dbo.fnSplit(@cuTmpSunAppTel_Tel, ',') AS b WHERE b.item != '' GROUP BY b.item
    
							FETCH NEXT FROM curAgent 
							INTO @cuTmpSunAppTel_RID, @cuTmpSunAppTel_Tel
						END
						CLOSE curAgent
						DEALLOCATE curAgent
						--
						UPDATE
							tel
						SET
							wDailCode = c.wDialCode
							,wTel = REPLACE(tel.wItem, CONCAT('+' , c.wDialCode),'')
						FROM 
							#sTmpSyncBindingTel tel
						LEFT JOIN
							dbo.mCountry c ON RIGHT(LEFT(wItem, LEN(c.wdialCode)+1), LEN(c.wdialCode)) = CAST(c.wDialCode AS VARCHAR(10))
						WHERE
							c.wCountryCode IS NOT NULL AND wItem NOT LIKE '%[^0-9/+]%'

						;WITH cteTel AS (
							SELECT wDailCode AS wDialCode,tel.wTel AS wTel
							FROM 
								#sTmpSyncBindingTel tel 
							--	#TmpSyncSunAppTel a 
							--INNER JOIN
							--	#sTmpSyncBindingTel tel ON a.wRowID = tel.wRefRowID 
							WHERE  wDailCode != 0
								AND LEN(tel.wTel) < 14
						)
						SELECT  
							@sTmpTelDialCode = (SELECT  CAST(t.wDialCode AS VARCHAR(10)) + ',' 
													FROM 
														(SELECT e.wDialCode FROM cteTel e) AS t FOR XML PATH('') 
												),
							@sTmpTel = (SELECT  CAST(t.wTel AS VARCHAR(15)) + ',' 
											FROM 
												(SELECT e.wTel FROM cteTel e) AS t FOR XML PATH('') 
										)
					END
					*/
				    ;WITH cteUsrSMSTel AS (
					    SELECT eust.wDialCode,eust.wTel,IIF(SUM(CASE WHEN  eust.wSMSGrp = 'TEL_GRP_APP' THEN 1 ELSE 0 END)>0,'Y','N') AS wSunBinding,
						       IIF(SUM(CASE WHEN  eust.wStatus = 'A' AND eust.wSMSGrp = 'TEL_GRP_APP' THEN 1 ELSE 0 END)>0,'A','T') AS wStatus
                        FROM dbo.eUsrSMSTel AS eust 
						WHERE eust.wAgentCodeIn = @sAgent_AgentCodeIn
						AND eust.wSMSGrp IN ('TEL_GRP_TEL','TEL_GRP_APP','TEL_GRP_OTHERS') 
						--AND eust.wStatus <> 'T' 
						GROUP BY  eust.wDialCode,eust.wTel
					)
					
					SELECT
					 @sTmpTelDialCode = (SELECT  CAST(cust.wDialCode as varchar(10)) + ',' 
					FROM 
						cteUsrSMSTel cust ORDER BY cust.wDialCode,cust.wTel FOR XML PATH('') 
					),
					@sTmpTel = (SELECT  cust.wTel  + ',' 
					FROM 
					cteUsrSMSTel cust ORDER BY cust.wDialCode,cust.wTel FOR XML PATH('')
					),
					@sTmpSunBinding = (SELECT  cust.wSunBinding  + ',' 
					FROM 
					cteUsrSMSTel cust ORDER BY cust.wDialCode,cust.wTel FOR XML PATH('')
					),
					@sTmpTelStatus = (SELECT  cust.wStatus  + ',' 
					FROM 
					cteUsrSMSTel cust ORDER BY cust.wDialCode,cust.wTel FOR XML PATH('')
					)


					/* 2018-03-14 Nick OP#17288 如果綁定APP號碼沒有入時,不射去一熊做綁定
					-- 取得tel
                    -- 格式telCode : 86,853
                    -- tel: 87654321,87654322
					;WITH cteAllUsrSMSTel AS (
						SELECT RowID, wAgentCodeIn, wCustomerRid, wType, wUserLineGrp, wDialCode, wTel, wSMSGrp, wManageLvlAgentCodeIn, wSeq 
						FROM dbo.eUsrSMSTel AS eust WITH (nolock)
						WHERE eust.wAgentCodeIn = @sAgent_AgentCodeIn
							AND eust.wSMSGrp IN ('TEL_GRP_OTHERS','TEL_GRP_TEL') 			
						-- UNION ALL
						-- SELECT RowID, wAgentCodeIn, wCustomerRid, wType, wUserLineGrp, wDialCode, wTel, wSMSGrp, wManageLvlAgentCodeIn, wSeq 
						-- FROM arch.vwUsrSMSTel AS vust WITH (nolock)
						-- WHERE vust.wAgentCodeIn = @sAgent_AgentCodeIn	
						-- 	AND vust.wSMSGrp IN ('TEL_GRP_OTHERS','TEL_GRP_TEL') 
					)
					SELECT  
						@sTmpTelDialCode = (SELECT  t.wDialCode + ',' 
												FROM 
													(SELECT e.wDialCode FROM cteAllUsrSMSTel e) AS t FOR XML PATH('') 
											),
						@sTmpTel = (SELECT  t.wTel + ',' 
										FROM 
											(SELECT e.wTel FROM cteAllUsrSMSTel e) AS t FOR XML PATH('') 
									)
					*/
				END

				IF (@pActionType = 'I') BEGIN
					SET @sDataStr = (SELECT 
											'create' AS [action],
											m.wAgentCodeIn as acsid,
											m.wType as agent_type,
											m.wAgentCodeIn as agent_code_in,
											m.wAgentCode_Old as old_agent_code,
											m.wAgentCode as agent_code,
											m.wCName as agent_cn_name,
											m.wEName AS agent_en_name,
											convert(varchar(1), m.wSex) AS sex,

											--OP#31912 改COL
											CASE WHEN  charindex('-',mlu.wTitle) = 0 THEN ISNULL(mlu.wTitle,'') ELSE left(mlu.wTitle,charindex('-',mlu.wTitle)-1) END as account_type_name,
											CASE WHEN  charindex('-',mlu.wTitle) = 0 THEN '' ELSE right(mlu.wTitle, len(mlu.wTitle)-charindex('-',mlu.wTitle)) END as account_subtype_name,
											m.wAccountType AS account_type_code,
											ISNULL(i.wValue, 'N') AS highly_valued,

											m.wNationality AS nationality,
											(CASE WHEN m.wBirthDate IS NULL THEN '' else convert(varchar(19), m.wBirthDate,120) END) AS birth_date,
											m.wIDNo AS id_card_no,
											m.wIDType AS id_card_type,
											'I' AS action_type,
											@sTmpTelDialCode AS tel_code,
											@sTmpTel AS tel,
											@sTmpSunBinding AS bindingSunApp,
											@sTmpTelStatus AS telStatus,
											[dbo].[fnCountryCodeToLangCode](m.wWrittenLang) AS SMS_Language,
											m.wStatus AS [status],
											@sCompNo AS company_no,
											@sCompCName AS company_name,
											@sLocation AS [location],
											m.wAccountType AS agent_tiers,
											m.wIsActivatePoker AS is_activate_poker,
											@sAgent_MthEnd_AccountTypeName AS mthend_account_type_name, --2019-10-09 R#63448,OP#33889,[一熊API] suncitygroup/account/sync和apiSUN/V1/GetAgent 加月結身份
											@sAgent_MthEnd_AccountSubTypeName AS mthend_account_subtype_name, --2019-10-09 R#63448,OP#33889,[一熊API] suncitygroup/account/sync和apiSUN/V1/GetAgent 加月結身份
											@sAgent_MthEnd_AccountTypeCode AS mthend_account_type_code, --2019-10-09 R#63448,OP#33889,[一熊API] suncitygroup/account/sync和apiSUN/V1/GetAgent 加月結身份
										    @sAgent_Arreas_100_Days AS arrears_100_days, --2019-10-12 OP#34339,[一熊API] suncitygroup/account/sync和apiSUN/V1/GetAgent 加月結身份API新增内容（欠M 100 天的label、新查數易的會籍日期、新查數易的級別日期、大額、高額、巨額）
											@sAgent_Membership_Due_DateTime AS membership_due_dateTime , --2019-10-12 OP#34339,[一熊API] suncitygroup/account/sync和apiSUN/V1/GetAgent 加月結身份API新增内容（欠M 100 天的label、新查數易的會籍日期、新查數易的級別日期、大額、高額、巨額）
											@sAgent_Membership__Level_DueDateTime AS membership_level_dueDateTime, --2019-10-12 OP#34339,[一熊API] suncitygroup/account/sync和apiSUN/V1/GetAgent 加月結身份API新增内容（欠M 100 天的label、新查數易的會籍日期、新查數易的級別日期、大額、高額、巨額）
											@sAgent_BigPlayer_1000 AS bigPlayer_1000, --2019-10-12 OP#34339,[一熊API] suncitygroup/account/sync和apiSUN/V1/GetAgent 加月結身份API新增内容（欠M 100 天的label、新查數易的會籍日期、新查數易的級別日期、大額、高額、巨額）
											@sAgent_BigPlayer_3000 AS bigPlayer_3000, --2019-10-12 OP#34339,[一熊API] suncitygroup/account/sync和apiSUN/V1/GetAgent 加月結身份API新增内容（欠M 100 天的label、新查數易的會籍日期、新查數易的級別日期、大額、高額、巨額）
                                            @sAgent_BigPlayer_5000 AS bigPlayer_5000, --2019-10-12 OP#34339,[一熊API] suncitygroup/account/sync和apiSUN/V1/GetAgent 加月結身份API新增内容（欠M 100 天的label、新查數易的會籍日期、新查數易的級別日期、大額、高額、巨額）
										    @sAgentFollower AS agentFollower
										FROM #sSyncAgentList m
										LEFT JOIN mlookup mlu on mlu.wType = 'AGENT_ACCT_TYPE' And mlu.wCode = m.wAccountType
										LEFT JOIN mAgentIdentity AS i ON i.wAgentCodeIn = m.wAgentCodeIn AND i.wType = 'HIGHLY_VALUED'
										for JSON PATH,WITHOUT_ARRAY_WRAPPER)
				END
				ELSE IF (@pActionType = 'U') BEGIN
					--IF @sIsExist_TmpAgentList = 'N' BEGIN
					--	INSERT INTO #sTmpSyncAgentList ( RowID, wAgentCodeIn, wAgentCode, wAgentCode_Old, wCName, wEName, wSex, wNationality, wBirthDate, wIDType, wIDNo, wStatus, wType,
					--								 wUpdDt, wTel, wCardNo, wCapitalAmt, wAccountType, wAccountTypeName, wLineGrp, wViewGrp, wBossTel )
					--	EXEC spq.GetUOAPP_Agent 
					--		@pAgentCodeIn = @sAgent_AgentCodeIn, -- varchar(14)
					--		@pAgentCode = '', -- nvarchar(20)
					--		@pUpdDt = null -- datetime
					--	SET @sIsExist_TmpAgentList = 'Y';
					--END

					SET @sDataStr = (SELECT 
											'update' AS [action],
											m.wAgentCodeIn as acsid,
											m.wType as agent_type,
											m.wAgentCodeIn as agent_code_in,
											m.wAgentCode_Old as old_agent_code,
											m.wAgentCode as agent_code,
											m.wCName as agent_cn_name,
											m.wEName AS agent_en_name,
											convert(varchar(1), m.wSex) AS sex,
											CASE WHEN  charindex('-',mlu.wTitle) = 0 THEN ISNULL(mlu.wTitle,'') ELSE left(mlu.wTitle,charindex('-',mlu.wTitle)-1) END as wAccountTypeName,
											CASE WHEN  charindex('-',mlu.wTitle) = 0 THEN '' ELSE right(mlu.wTitle, len(mlu.wTitle)-charindex('-',mlu.wTitle)) END as wAccountSubTypeName,
											ISNULL(i.wValue, 'N') AS wHighlyValued,
											m.wNationality AS nationality,
											(CASE WHEN m.wBirthDate IS NULL THEN '' else convert(varchar(19), m.wBirthDate,120) END) AS birth_date,
											m.wIDNo AS id_card_no,
											m.wIDType AS id_card_type,
											'U' AS action_type,
											@sTmpTelDialCode AS tel_code,
											@sTmpTel AS tel,
											@sTmpSunBinding AS bindingSunApp,
											@sTmpTelStatus AS telStatus,
											[dbo].[fnCountryCodeToLangCode](@sAgent_WrttenLang) AS SMS_Language,
											m.wStatus AS [status],
											@sCompNo AS company_no,
											@sCompCName AS company_name,
											@sLocation AS [location],
											m.wAccountType AS agent_tiers,
											m.wIsActivatePoker AS is_activate_poker,
											@sAgent_MthEnd_AccountTypeName AS mthend_account_type_name, --2019-10-09 R#63448,OP#33889,[一熊API] suncitygroup/account/sync和apiSUN/V1/GetAgent 加月結身份
											@sAgent_MthEnd_AccountSubTypeName AS mthend_account_subtype_name, --2019-10-09 R#63448,OP#33889,[一熊API] suncitygroup/account/sync和apiSUN/V1/GetAgent 加月結身份
											@sAgent_MthEnd_AccountTypeCode AS mthend_account_type_code, --2019-10-09 R#63448,OP#33889,[一熊API] suncitygroup/account/sync和apiSUN/V1/GetAgent 加月結身份
										    @sAgent_Arreas_100_Days AS arrears_100_days, --2019-10-12 OP#34339,[一熊API] suncitygroup/account/sync和apiSUN/V1/GetAgent 加月結身份API新增内容（欠M 100 天的label、新查數易的會籍日期、新查數易的級別日期）
											@sAgent_Membership_Due_DateTime AS membership_due_dateTime , --2019-10-12 OP#34339,[一熊API] suncitygroup/account/sync和apiSUN/V1/GetAgent 加月結身份API新增内容（欠M 100 天的label、新查數易的會籍日期、新查數易的級別日期）
											@sAgent_Membership__Level_DueDateTime AS membership_level_dueDateTime, --2019-10-12 OP#34339,[一熊API] suncitygroup/account/sync和apiSUN/V1/GetAgent 加月結身份API新增内容（欠M 100 天的label、新查數易的會籍日期、新查數易的級別日期）
										    @sAgent_BigPlayer_1000 AS bigPlayer_1000, --2019-10-12 OP#34339,[一熊API] suncitygroup/account/sync和apiSUN/V1/GetAgent 加月結身份API新增内容（欠M 100 天的label、新查數易的會籍日期、新查數易的級別日期、大額、高額、巨額）
											@sAgent_BigPlayer_3000 AS bigPlayer_3000, --2019-10-12 OP#34339,[一熊API] suncitygroup/account/sync和apiSUN/V1/GetAgent 加月結身份API新增内容（欠M 100 天的label、新查數易的會籍日期、新查數易的級別日期、大額、高額、巨額）
                                            @sAgent_BigPlayer_5000 AS bigPlayer_5000, --2019-10-12 OP#34339,[一熊API] suncitygroup/account/sync和apiSUN/V1/GetAgent 加月結身份API新增内容（欠M 100 天的label、新查數易的會籍日期、新查數易的級別日期、大額、高額、巨額）
										    @sAgentFollower AS agentFollower
										FROM #sSyncAgentList m
										LEFT JOIN mlookup mlu on mlu.wType = 'AGENT_ACCT_TYPE' And mlu.wCode = m.wAccountType
										LEFT JOIN mAgentIdentity AS i ON i.wAgentCodeIn = m.wAgentCodeIn AND i.wType = 'HIGHLY_VALUED'
										for JSON PATH,WITHOUT_ARRAY_WRAPPER)
				END

				--SET @sDataStr = dbo.fn_XmlToJson(@sDataXml)
				----2019-11-11 OP#34700, FEATURE [新會籍] apiSUN/V1 API 新增 MD和VIP 主-跟進人
				--SET @sDataStr = LEFT(@sDataStr,len(@sDataStr)-1)+',"agentFollower":[{ "mdMainFollowerGroup":'+CASE WHEN  ISNULL(@sMdMainFollowerGroup,'')='' 
				--THEN '[],"vipMainFollowerGroup":' ELSE @sMdMainFollowerGroup +',"vipMainFollowerGroup":' END + CASE WHEN  ISNULL(@sVipMainFollowerGroup,'')='' 
				--THEN '[]}]' ELSE  +@sVipMainFollowerGroup+'}]'END  +'}'

				----2021-03-02 OP#43046 暫停同步查數易APPS API
				--IF @sDataStr <> ''
				--BEGIN
				--	IF @pTestModel = 0 
				--	BEGIN 
				--		EXEC [spa].[WriteApiLog] 
				--						@pCompNo = @pCompMainNo,
				--						@pApiName = @sApiName,
				--						@pQueryStr = @sSyncUrl,
				--						@pPostData = @sDataStr,
				--						@pTranType = 'O',
				--						@pSrc = 'RollsMary',
				--						@pResponse = '',
				--						@pFailCnt = 0,
				--						@pReferRID = @sSyncRefRowID,
				--						@pStatus = 'O',
				--						@pActionDt = NULL,
				--						@pType = '',
				--						@pRtnCode = @pErrCode OUTPUT,
				--						@pErrMsg = @pErrMsg OUTPUT
				--	END
				--	ELSE
				--	BEGIN
				--		SELECT '##WriteApiLog Result',@pTestModel AS pTestModel, @sDataStr AS sDataStr, @sApiName AS sApiName;
				--	END
				--END
			END



					
			/*******************/
			-- Sync To Poker 一熊  OP#25936	
		/*
		
			SET @sSyncUrl= ISNULL((SELECT wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_POKER_AGENTPROFILE_SUNAPP_URL' ), '');	
				IF (@sAgent_Type IN ('AGENT') AND @sAgent_AuthIdentity != 'MDBOSS') AND @sSyncUrl != '' BEGIN	
				SET @sApiName = 'SUN_POKER';
				SET @sSyncUrl = @sSyncUrl+'/poke';
				SET @pErrCode = 0
				SET @pErrMsg = ''				
				SET @sDataXml = NULL
				SET @sDataStr = NULL
				

				IF (@pActionType = 'I') BEGIN
			
							--DECLARE @TelList AS VARCHAR(max);
							--SET @TelList= (SELECT  t.wTellist  + ','
							--FROM (SELECT '{"dial_code"="'+wDialCode+'","tel"="'+wTel+'"}'AS wtellist FROM dbo.eUsrSMSTel WHERE wSMSGrp='TEL_GRP_TEL' AND wAgentCodeIn=@sAgent_AgentCodeIn) AS t FOR XML PATH(''));
							/*
							SET @sDataStr = (SELECT '{"agent_code_in":"'+( CASE WHEN m.wType='AUTH' THEN M.wUpLvlAgentCodeIn ELSE m.wAgentCodeIn  END)
										+ '","team_agent_code_in":"' + mal.wAgentCodeIn
										+ '","agentType":"' + m.wType
										+ '","agent_type":"' + m.wAgentType
										+ '","agentCode":"' + m.wAgentCode
										+ '","agent_code_display":"' +m.wAgentCode_Display
										+ '","agent_code":"' +m.wAgentCode
										+ '","agent_code_old":"' + m.wAgentCode_Old
										+ '","agent_level":' + m.wAgentLevel
										+ ',"agentNickName":"' + m.wNickName
										+ '","account_type_name":"' + m.wAccountType
										+ '","agent_cname":"' + m.wCName
										+ '","agent_ename":"' + m.wEName
										+ '","poker_nick_name":"' + mae.wPokerNickName
										+ '","sex":"' + convert(varchar(1), m.wSex)
										+ '","id_type":"' +  m.wIDType 
										+ '","id_no":"' + m.wIDNo 
										+ '","birth_date":"' + (CASE WHEN m.wBirthDate IS NULL THEN '' else convert(varchar(19), m.wBirthDate,120) END)
										+ '","agent_create_datetime":"' + m.wCreateDate
										+ '","agent_update_datetime":"' + m.wUpdDt
										+ '","tel_list":[' + CASE WHEN DATALENGTH(@TelList) > 0  THEN LEFT(@TelList,len(@TelList)-1)  ELSE '' END   
										+ '],"location":"' + @sLocation
										+ '","language":"' + m.wLang1
										+ '","is_activate_poker":"' + mae.wIsActivatePoker
										+'"}'  
										FROM #sSyncAgentList m
										INNER JOIN dbo.mLookUp mlu ON mlu.wType = 'AGENT_ACCT_TYPE' AND mlu.wCode = m.wAccountType
										LEFT JOIN dbo.mAgentLevel mal ON m.wAgentCodeIn=mal.wAgentCodeIn AND MAL.wAgentLevel = 3
										LEFT JOIN dbo.mAgentExt mae ON mae.wAgentCodeIn=m.wAgentCodeIn)
							*/
							SET @sDataStr = (SELECT '{"scope":"'+ (CASE WHEN m.wAgentLevel = 3 THEN 'team' ELSE 'agent' END)
											+ '","action":"' + (CASE WHEN m.wStatus = 'A' THEN 'upsert' ELSE 'stop' END) 
											+ '","key":"' + m.wAgentCodeIn
											+ '"}'  
											FROM #sSyncAgentList m
											)
																					

					END	
												
											
				IF @sDataStr <> ''
				BEGIN
					EXEC [spa].[WriteApiLog] 
									@pCompNo = 10,
									@pApiName = 'SUN_POKER',
									@pQueryStr = @sSyncUrl,
									@pPostData = @sDataStr,
									@pTranType = 'O',
									@pSrc = 'MARY',
									@pResponse = '',
									@pFailCnt = 0,
									@pReferRID = @sSyncRefRowID,
									@pStatus = 'O',
									@pActionDt = NULL,
									@pType = '',
									@pRtnCode = @pErrCode OUTPUT,
									@pErrMsg = @pErrMsg OUTPUT
				END
			END
					   

			 IF (@pActionType = 'I' AND ISNULL(@sPokerPassword,'') <> '') BEGIN			
			/*******************/
			-- Sync To Poker 一熊  update_agent		

			SET @sSyncUrl= ISNULL((SELECT wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_POKER_AGENTPROFILE_SUNAPP_URL' ), '');	
				IF (@sAgent_Type IN ('AGENT') AND @sAgent_AuthIdentity != 'MDBOSS') AND @sSyncUrl != '' BEGIN	
				SET @sApiName = 'SUN_POKER';
				SET @sSyncUrl = @sSyncUrl+'/update_agent';
				SET @pErrCode = 0
				SET @pErrMsg = ''				
				SET @sDataXml = NULL
				SET @sDataStr = NULL
				

	
							--DECLARE @TelList AS VARCHAR(max);
							--SET @TelList= (SELECT  t.wTellist  + ','
							--FROM (SELECT '{"dial_code"="'+wDialCode+'","tel"="'+wTel+'"}'AS wtellist FROM dbo.eUsrSMSTel WHERE wSMSGrp='TEL_GRP_TEL' AND wAgentCodeIn=@sAgent_AgentCodeIn) AS t FOR XML PATH(''));
							/*
							SET @sDataStr = (SELECT '{"agent_code_in":"'+( CASE WHEN m.wType='AUTH' THEN M.wUpLvlAgentCodeIn ELSE m.wAgentCodeIn  END)
										+ '","team_agent_code_in":"' + mal.wAgentCodeIn
										+ '","agentType":"' + m.wType
										+ '","agent_type":"' + m.wAgentType
										+ '","agentCode":"' + m.wAgentCode
										+ '","agent_code_display":"' +m.wAgentCode_Display
										+ '","agent_code":"' +m.wAgentCode
										+ '","agent_code_old":"' + m.wAgentCode_Old
										+ '","agent_level":' + m.wAgentLevel
										+ ',"agentNickName":"' + m.wNickName
										+ '","account_type_name":"' + m.wAccountType
										+ '","agent_cname":"' + m.wCName
										+ '","agent_ename":"' + m.wEName
										+ '","poker_nick_name":"' + mae.wPokerNickName
										+ '","sex":"' + convert(varchar(1), m.wSex)
										+ '","id_type":"' +  m.wIDType 
										+ '","id_no":"' + m.wIDNo 
										+ '","birth_date":"' + (CASE WHEN m.wBirthDate IS NULL THEN '' else convert(varchar(19), m.wBirthDate,120) END)
										+ '","agent_create_datetime":"' + m.wCreateDate
										+ '","agent_update_datetime":"' + m.wUpdDt
										+ '","tel_list":[' + CASE WHEN DATALENGTH(@TelList) > 0  THEN LEFT(@TelList,len(@TelList)-1)  ELSE '' END   
										+ '],"location":"' + @sLocation
										+ '","language":"' + m.wLang1
										+ '","is_activate_poker":"' + mae.wIsActivatePoker
										+'"}'  
										FROM #sSyncAgentList m
										INNER JOIN dbo.mLookUp mlu ON mlu.wType = 'AGENT_ACCT_TYPE' AND mlu.wCode = m.wAccountType
										LEFT JOIN dbo.mAgentLevel mal ON m.wAgentCodeIn=mal.wAgentCodeIn AND MAL.wAgentLevel = 3
										LEFT JOIN dbo.mAgentExt mae ON mae.wAgentCodeIn=m.wAgentCodeIn)
							*/
							SET @sDataStr = (SELECT '{"agent_code_in":"' + m.wAgentCodeIn+ '"}'  
											FROM #sSyncAgentList m
											)
																									
												
											
				IF @sDataStr <> ''
				BEGIN
					EXEC [spa].[WriteApiLog] 
									@pCompNo = 10,
									@pApiName = 'SUN_POKER',
									@pQueryStr = @sSyncUrl,
									@pPostData = @sDataStr,
									@pTranType = 'O',
									@pSrc = 'MARY',
									@pResponse = '',
									@pFailCnt = 0,
									@pReferRID = @sSyncRefRowID,
									@pStatus = 'O',
									@pActionDt = NULL,
									@pType = '',
									@pRtnCode = @pErrCode OUTPUT,
									@pErrMsg = @pErrMsg OUTPUT
				END
			END
			END
			*/

			/*******************/
			-- Sync To SUNPBX  OP#23671					
			
			SET @sSyncUrl= ISNULL((SELECT wValue+'auth/sync' FROM dbo.mSysTable WHERE wItemCode = 'SYNC_AGENTFOLLOW_SUNPBX_URL' ), '');	
		
			IF (@sAgent_Type IN ('AGENT', 'AUTH') AND @sAgent_AuthIdentity != 'MDBOSS') AND @sSyncUrl != '' BEGIN	
				SET @sApiName = 'SUNPBX';
				SET @sSyncUrl = @sSyncUrl;
				SET @pErrCode = 0
				SET @pErrMsg = ''
				SET @sTmpTelDialCode = ''
				SET @sTmpTel = ''
				SET @sTmpSunBinding = ''
				SET @sDataXml = NULL
				SET @sDataStr = NULL
				

				IF (@sAgent_Type IN ('AGENT', 'AUTH')) BEGIN				
					;WITH cteUsrSMSTel AS (
					    SELECT eust.wDialCode,eust.wTel,IIF(SUM(CASE WHEN  eust.wSMSGrp = 'TEL_GRP_APP' THEN 1 ELSE 0 END)>0,'Y','N') AS wSunBinding
                        FROM dbo.eUsrSMSTel AS eust 
						WHERE eust.wAgentCodeIn = @sAgent_AgentCodeIn
						AND eust.wSMSGrp IN ('TEL_GRP_TEL','TEL_GRP_APP') 
						AND eust.wStatus <> 'T' 
						GROUP BY  eust.wDialCode,eust.wTel 
					)
					
					SELECT
					 @sTmpTelDialCode = (SELECT  CAST(cust.wDialCode as varchar(10)) + ',' 
					FROM 
						cteUsrSMSTel cust ORDER BY cust.wDialCode,cust.wTel FOR XML PATH('') 
					),
					@sTmpTel = (SELECT  cust.wTel  + ',' 
					FROM 
					cteUsrSMSTel cust ORDER BY cust.wDialCode,cust.wTel FOR XML PATH('')
					),
					@sTmpSunBinding = (SELECT  cust.wSunBinding  + ',' 
					FROM 
					cteUsrSMSTel cust ORDER BY cust.wDialCode,cust.wTel FOR XML PATH('')
					)
			
				END
				IF (@pActionType = 'I' OR @pActionType = 'U') BEGIN
			

					/*SET @sDataXml = (SELECT 
											m.wAgentCodeIn AS  agentCodeIn_Agent,
											m.wAgentCodeIn as agentCodeIn,
											m.wType as agentType,
											m.wAgentCode_Display AS agentCode_Display,
											m.wAgentCode_Old as agentCode_Old,
											m.wAgentCode as agentCode,
											m.wCName as agentCName,
											m.wEName AS agentEName,
											m.wNickName AS agentNickName,						
											m.wAgentCodeIn as acsid,
											convert(varchar(1), m.wSex) AS sex,
											ISNULL(mlu.wTitle,'') AS accountTypeName,
											m.wNationality AS nationality,
											(CASE WHEN m.wBirthDate IS NULL THEN '' else convert(varchar(19), m.wBirthDate,120) END) AS birthDate,
											left(@sTmpTelDialCode,len(@sTmpTelDialCode)-1)  AS telCode,									
											LEFT(@sTmpTel,LEN(@sTmpTel)-1)  AS telNum,
											left(@sTmpSunBinding,len(@sTmpSunBinding)-1) AS bindSunApp,
											@sLocation AS location
										FROM #sSyncAgentList m
										INNER JOIN dbo.mLookUp mlu ON mlu.wType = 'AGENT_ACCT_TYPE' AND mlu.wCode = m.wAccountType
										FOR XML PATH ('agent')
									)
									*/

							SET @sDataStr = (SELECT '{"agentCodeIn_Agent":"'+( CASE WHEN m.wType='AUTH' THEN M.wUpLvlAgentCodeIn ELSE m.wAgentCodeIn  END)
										+ '","agentCodeIn":"' + m.wAgentCodeIn
										+ '","agentType":"' + m.wType
										+ '","agentCode_Display":"' + m.wAgentCode_Display
										+ '","agentCode_Old":"' +m.wAgentCode
										+ '","agentCode":"' + m.wAgentCode
										+ '","agentCName":"' + m.wCName
										+ '","agentEName":"' + m.wEName
										+ '","agentNickName":"' + m.wNickName
										+ '","acsid":"' + m.wAgentCodeIn
										+ '","sex":"' + convert(varchar(1), m.wSex)
										+ '","accountTypeName":"' + (CASE WHEN  charindex('-',mlu.wTitle) = 0 THEN ISNULL(mlu.wTitle,'') ELSE left(mlu.wTitle,charindex('-',mlu.wTitle)-1) END)
										+ '","accountSubTypeName":"' + (CASE WHEN  charindex('-',mlu.wTitle) = 0 THEN '' ELSE right(mlu.wTitle, len(mlu.wTitle)-charindex('-',mlu.wTitle)) END)
										+ '","accountTypeName":"' + ISNULL(i.wValue, 'N')
										+ '","nationality":"' + m.wNationality
										+ '","birthDate":"' + (CASE WHEN m.wBirthDate IS NULL THEN '' else convert(varchar(19), m.wBirthDate,120) END)
										+ '","agentDialCode":"' +  CASE WHEN DATALENGTH(@sTmpTelDialCode) > 0  THEN LEFT(@sTmpTelDialCode,len(@sTmpTelDialCode)-1)  ELSE '' END 
										+ '","agentDialNum":"' + CASE WHEN DATALENGTH(@sTmpTel) > 0  THEN LEFT(@sTmpTel,len(@sTmpTel)-1)  ELSE '' END    
										+ '","bindSunApp":"' +  CASE WHEN DATALENGTH(@sTmpSunBinding) > 0  THEN LEFT(@sTmpSunBinding,len(@sTmpSunBinding)-1)  ELSE '' END   
										+ '","location":"' + @sLocation
										+'"}'  
										FROM #sSyncAgentList m
										LEFT JOIN mlookup mlu on mlu.wType = 'AGENT_ACCT_TYPE' And mlu.wCode = m.wAccountType
										LEFT JOIN mAgentIdentity AS i ON i.wAgentCodeIn = m.wAgentCodeIn AND i.wType = 'HIGHLY_VALUED')
					END	
										

			--	SET @sDataStr = dbo.fn_XmlToJson(@sDataXml)

					
											
				IF @sDataStr <> ''
				BEGIN
					EXEC [spa].[WriteApiLog] 
									@pCompNo = 10,
									@pApiName = 'SUNPBX',
									@pQueryStr = @sSyncUrl,
									@pPostData = @sDataStr,
									@pTranType = 'O',
									@pSrc = 'SUNPBX',
									@pResponse = '',
									@pFailCnt = 0,
									@pReferRID = @sSyncRefRowID,
									@pStatus = 'O',
									@pActionDt = NULL,
									@pType = 'SYNC',
									@pRtnCode = @pErrCode OUTPUT,
									@pErrMsg = @pErrMsg OUTPUT
				END
			END


			/******************/
			-- Sync To BTM (URL_BTM_AGENT_ACCOUNT_TYPE)
			-- BTM Agent AccountType 升降級
			SET @sSyncUrl = dbo.fnTrim(ISNULL((SELECT wValue FROM dbo.mSysTable WHERE wItemCode = 'URL_BTM_AGENT_ACCOUNT_TYPE'), ''))
			IF (SELECT COUNT(*) FROM #sSyncAgentList WHERE ISNULL(wType,'') IN ('AGENT')) > 0 AND @sSyncUrl != '' BEGIN
				SET @sApiName = 'BTMAgentAccType';
				SET @sSyncUrl = @sSyncUrl;
				SET @pErrCode = 0
				SET @pErrMsg = ''

				SELECT @sAgent_AgentCodeIn = ISNULL(wAgentCodeIn,''), @sAgent_AgentCode = ISNULL(wAgentCode,''), @sAgent_AccountType = ISNULL(wAccountType,''), @sAgent_CompNo = ISNULL(wCompNo, 0) FROM #sSyncAgentList;
				-- BTM Card
				SET @sDataStr = CONCAT('system_id=ACSRollex&license_key=42e1b32782cf58bc453499d5177c6c7d&agent_code_id=', @sAgent_AgentCodeIn, '&agent_code=', @sAgent_AgentCode, '&new_level=', @sAgent_AccountType, '&old_level=', @sAgent_AccountType);
				-- UAT &license_key=testing123456
				-- LIVE &license_key=42e1b32782cf58bc453499d5177c6c7d
				IF @sAgent_AgentCodeIn != '' BEGIN
					EXEC [spa].[WriteApiLog]
						@pCompNo = @sAgent_CompNo,
						@pApiName = @sApiName,
						--UAT
						--@pQueryStr = 'http://202.175.173.218:12288/rest/agent_level_change.php',
						--LIVE
						@pQueryStr = @sSyncUrl,
						@pPostData = @sDataStr,
						@pTranType = 'O',
						@pSrc = 'SQL',
						@pResponse = N'',
						@pFailCnt = 0,
						@pReferRID = @sAgent_AgentCodeIn,
						@pStatus = 'O',
						@pActionDt = NULL,
						@pType = '',
						@pRtnCode = @pErrCode OUTPUT,
						@pErrMsg = @pErrMsg OUTPUT
				END
			END


			/******************/
			-- Sync to CRM API (SYNC_CRM_URL)
			--SET @sSyncUrl = dbo.fnTrim(ISNULL((SELECT wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_CRM_URL'), ''))
			--IF (@sAgent_Type IN ('AGENT', 'AUTH') AND @sAgent_AuthIdentity != 'MDBOSS') AND @sSyncUrl != '' BEGIN
			--	DECLARE @sCRMLicKey AS varchar(40)
			--	DECLARE @sCRMAgentCodeIn AS varchar(14)
			--	SET @sApiName = 'CRM_API_' + 'AGENT';
			--	SET @sSyncUrl = @sSyncUrl
			--	SET @sCRMLicKey = ISNULL((SELECT wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_CRM_KEY'), '')
			--	SET @pErrCode = 0
			--	SET @pErrMsg = ''

			--	IF @sSyncUrl !='' AND @sCRMLicKey !=''
			--	BEGIN			
			--		SET @sCRMAgentCodeIn =(CASE WHEN @sAgent_Type = 'AUTH' THEN @sAgent_UpLvlAgentCodeIn ELSE @sAgent_AgentCodeIn END);
			--		SET @sSyncUrl = @sSyncUrl + '/api/updateAgent'+'?key='+@sCRMLicKey
			--		SET @sDataStr = '{"AgentId":"'+ @sCRMAgentCodeIn +'"}'

			--		EXEC [spa].[WriteApiLog] 
			--			@pCompNo = @pCompMainNo,
			--			@pApiName = @sApiName,
			--			@pQueryStr = @sSyncUrl,
			--			@pPostData = @sDataStr,
			--			@pTranType = 'O',
			--			@pSrc = 'MARY',
			--			@pResponse = '',
			--			@pFailCnt = 0,
			--			@pReferRID = @sCRMAgentCodeIn,
			--			@pStatus = 'O',
			--			@pActionDt = NULL,
			--			@pType = 'SYNC',
			--			@pRtnCode = @pErrCode OUTPUT,
			--			@pErrMsg = @pErrMsg OUTPUT
			--	END
			--END
			
			/******************/
			-- Sync To Smartsoft OtherLineGrp
			-- @2014-6-25 Insert mAgent to Smartsoft Push API
			-- (need not check isSyncFromQLine, because QLine Sync Agent to Rollex no use now)
			IF (@sAgent_Type IN ('AGENT', 'AUTH', 'STORE') AND @sAgent_AuthIdentity != 'MDBOSS') BEGIN
				SET @pErrCode = 0
				SET @pErrMsg = ''
				SET @sDataXml = NULL
				SET @sDataStr = NULL
				SELECT @sDataXml=
					(SELECT @pCompMainNo	AS pCompMainNo,
							'mAgent'		AS pTableName,
							@sSyncRefRowID	AS pRowId,
							@pActionType	AS pActionType,
							m.wLineGrp		AS pAgentLineGrp,
							(CASE WHEN @pActionType ='I' THEN 'DEFAULT' ELSE 'AGENTONLY' END) AS pSyncType,
							0				AS pIsPostNow
						FROM #sSyncAgentList m
					FOR XML RAW('Record'), ROOT('DataSet'))

					EXEC [spa].[SetQueProcs] 'SYOTHGRP', @sDataXml, @pErrCode OUTPUT, @pErrMsg OUTPUT
			END			
		END

		-----------------------------
		/* For CRM 2015 Agent Account UpDown */
		--ELSE IF @pActionName ='AGENT_CRM2015_ACCTUPDOWN'
		--BEGIN

		--	/******************/
		--	-- FOR CRM 2015
		--	SET @sApiName = 'CRM_API_' + 'AgentIDChange';
		--	SET @sSyncUrl = dbo.fnTrim(ISNULL((SELECT wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_CRM_URL'), ''))
		--	SET @sCRMLicKey = ISNULL((SELECT wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_CRM_KEY'), '')
		--	SET @pErrCode = 0
		--	SET @pErrMsg = ''

		--	IF @sSyncUrl !='' AND @sCRMLicKey !=''
		--	BEGIN			
		--		SET @SSyncUrl = @SSyncUrl + '/api/AgentIDChange' + '?key=' + @sCRMLicKey;
		--		--SET @sSyncRefRowID = ISNULL((SELECT wTranRID FROM OPENXML (@sDocHandle, '/AgentAcctUpDownRec',2) WITH (wTranRID BIGINT)), 0)

		--		SET @sDataXml = (SELECT 
		--								wAgentCodeIn AS RollexId, 
		--								wOldAccountType AS oldIdentity, 
		--								'0' AS oldIsShareHolder,
		--								wNewAccountType AS newIdentity,
		--								'0' AS newIsShareHolder,
		--								CONVERT(VARCHAR(19), wUpdDt, 120) AS changeDate
		--							FROM OPENXML (@sDocHandle, '/AgentAcctUpDownRec',2)
		--							WITH (wAgentCodeIn VARCHAR(14), wOldAccountType NVARCHAR(30), wNewAccountType NVARCHAR(30), wUpdDt DATETIME2)
		--							FOR 
		--							XML	PATH('magentacctupdown')
		--						);
				
		--		SET @sDataStr = dbo.fn_XmlToJson(@sDataXml)
		--		IF @sDataStr <> ''
		--		BEGIN
		--			EXEC [spa].[WriteApiLog] 
		--							@pCompNo = @pCompMainNo,
		--							@pApiName = @sApiName,
		--							@pQueryStr = @sSyncUrl,
		--							@pPostData = @sDataStr,
		--							@pTranType = 'O',
		--							@pSrc = 'MARY',
		--							@pResponse = '',
		--							@pFailCnt = 0,
		--							@pReferRID = @sSyncRefRowID,
		--							@pStatus = 'O',
		--							@pActionDt = NULL,
		--							@pType = 'SYNC',
		--							@pRtnCode = @pErrCode OUTPUT,
		--							@pErrMsg = @pErrMsg OUTPUT
		--		END
		--	END
		--END 

		-----------------------------
		/* For Settle Instant Sync Expense */
		--ELSE IF @pActionName ='EXPENSE_INSTANT'
		--BEGIN

		--	/******************/
		--	-- FOR CRM 2015		
		--	SET @sSyncUrl = dbo.fnTrim(ISNULL((SELECT wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_CRM_URL'), ''))
		--	SET @sCRMLicKey = ISNULL((SELECT wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_CRM_KEY'), '')
		--	SET @pErrCode = 0
		--	SET @pErrMsg = ''

		--	IF @sSyncUrl !='' AND @sCRMLicKey !=''
		--	BEGIN			
		--		SET @sApiName = 'CRM_API_' + 'Expense';
		--		SET @SSyncUrl = @SSyncUrl + '/api/updateExpense'+'?key=' + @sCRMLicKey;

		--		SET @sDataXml = (Select
		--								CAST(e.RowID AS VARCHAR(14)) as RollexId,
		--								e.wCompNo AS CompNo,
		--								e.wAgentCodeIn AS AgentId,
		--								convert(VARCHAR(19), e.wCurDateTime,120) AS ExpenseDate,
		--								e.wCurCode AS Currency,
		--								e.wAmount AS Amount,
		--								ISNULL(e.wRemark,'') AS Description,
		--								ISNULL(e.wVoucherNo,'') AS ReferenceNo
		--							FROM eExpTran e
		--							WHERE
		--								e.RowID=@sSyncRefRowID  
		--							FOR XML PATH ('expense')
		--						)
				
		--		SET @sDataStr = dbo.fn_XmlToJson(@sDataXml)
		--		IF @sDataStr <> ''
		--		BEGIN
		--			EXEC [spa].[WriteApiLog] 
		--							@pCompNo = @pCompMainNo,
		--							@pApiName = @sApiName,
		--							@pQueryStr = @sSyncUrl,
		--							@pPostData = @sDataStr,
		--							@pTranType = 'O',
		--							@pSrc = 'MARY',
		--							@pResponse = '',
		--							@pFailCnt = 0,
		--							@pReferRID = @sSyncRefRowID,
		--							@pStatus = 'O',
		--							@pActionDt = NULL,
		--							@pType = 'SYNC',
		--							@pRtnCode = @pErrCode OUTPUT,
		--							@pErrMsg = @pErrMsg OUTPUT
		--		END
		--	END	
		--	/* Cancel CRM2011 Old API at 20160323
		--		ELSE 
		--		/******************/
		--		-- FOR CRM 2011 
		--		BEGIN
		--			SET @sApiName = 'updateExpense';
		--			SET @sSyncUrl = '';
		--			SET @sDataStr = '';

		--			EXEC [spa].[WriteApiLog] 
		--							@pCompNo = @pCompMainNo,
		--							@pApiName = @sApiName,
		--							@pQueryStr = @sSyncUrl,
		--							@pPostData = @sDataStr,
		--							@pTranType = 'O',
		--							@pSrc = 'Rollex',
		--							@pResponse = '',
		--							@pFailCnt = 0,
		--							@pReferRID = @sSyncRefRowID,
		--							@pStatus = 'O',
		--							@pActionDt = NULL,
		--							@pType = '',
		--							@pRtnCode = @pErrCode OUTPUT,
		--							@pErrMsg = @pErrMsg OUTPUT				
		--		END
		--	*/
		--END

		-----------------------------
		/* For User Insert, Update, Delete */
		ELSE IF @pActionName ='USER'
		BEGIN
			SET @pErrCode = 0
			SET @pErrMsg = ''

			/* Cancel Sync to UOApp at 2017/11/30
			/******************/
			-- Sync To UOAPP  (SYNC_UOAPP_URL)
			SET @sApiName = 'UOAppInsUsr';
			SET @sSyncUrl = dbo.fnTrim(ISNULL((SELECT wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_UOAPP_URL'), '')) + 'UserAuth/UserInformation';
			SET @pErrCode = 0
			SET @pErrMsg = ''			
			
			IF @sSyncUrl !=''
			BEGIN		
				SET @sDataXml = (SELECT
										m.RowID AS acsid,
										m.wUsrId AS usrId,
										m.wDept AS groupCd,
										m.wCName AS Name,
										@pActionType AS ActionType,
										CASE WHEN m.wStatus = 'ACTIVE' THEN 'A'
												ELSE 'D'
										END AS Status
									FROM dbo.mUsr m
									WHERE
										m.RowID = @sSyncRefRowID
									FOR
										XML PATH('user')
								);

				SET @sDataStr= dbo.fn_XmlToJson(@sDataXml)
				IF @sDataStr <> ''
				BEGIN
					EXEC [spa].[WriteApiLog] 
									@pCompNo = @pCompMainNo,
									@pApiName = @sApiName,
									@pQueryStr = @sSyncUrl,
									@pPostData = @sDataStr,
									@pTranType = 'O',
									@pSrc = 'RollsMary',
									@pResponse = '',
									@pFailCnt = 0,
									@pReferRID = @sSyncRefRowID,
									@pStatus = 'O',
									@pActionDt = NULL,
									@pType = '',
									@pRtnCode = @pErrCode OUTPUT,
									@pErrMsg = @pErrMsg OUTPUT
				END			
			END
			*/
		END 	

		-----------------------------
		PRINT 'DONE'
	END TRY
	BEGIN CATCH
		DECLARE 
	        @sErrorNum INT, 
	        @sCatchErrorMessage NVARCHAR(4000), 
	        @sProcedureName VARCHAR(100),
	        @sRtnCodeLog INT,
	        @sErrMessageLog NVARCHAR(4000)	        
		SELECT 
	        @sErrorNum = ERROR_NUMBER(), 
	        @sCatchErrorMessage = ERROR_MESSAGE(), 
	        @sProcedureName = OBJECT_NAME(@@PROCID)
			
	    IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 999;
	    END
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
	    -- Write Log
	  	EXEC spa.WriteErrorLog @pCompMainNo, @pCompMainNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
		PRINT @sErrMessageLog
	END CATCH


spExit:
	EXEC sp_xml_removedocument @sDocHandle

	IF OBJECT_ID('tempdb..#sSyncAgentList') IS NOT NULL
		DROP TABLE #sSyncAgentList

	IF OBJECT_ID('tempdb..#sTmpSyncAgentList') IS NOT NULL
		DROP TABLE #sTmpSyncAgentList

	IF OBJECT_ID('tempdb..#sTmpSyncAgentList_AUTH') IS NOT NULL
		DROP TABLE #sTmpSyncAgentList_AUTH				

	IF OBJECT_ID('tempdb..#TmpSyncSunAppTel') IS NOT NULL
		DROP TABLE #TmpSyncSunAppTel		

	IF OBJECT_ID('tempdb..#sTmpSyncBindingTel') IS NOT NULL
		DROP TABLE #sTmpSyncBindingTel	

	IF OBJECT_ID('tempdb..#sNonBadDebtLst') IS NOT NULL
		 DROP TABLE #sNonBadDebtLst;

	IF OBJECT_ID('tempdb..#sMarkerDownLineAgent') IS NOT NULL
		DROP TABLE #sMarkerDownLineAgent;

	IF OBJECT_ID('tempdb..#sIOUOverdue100DaysLst') IS NOT NULL
		DROP TABLE #sIOUOverdue100DaysLst;

	IF OBJECT_ID('tempdb..#sMainFollowerGroup') IS NOT NULL
		DROP TABLE #sMainFollowerGroup;	

	IF OBJECT_ID('tempdb..#sAgentFollowerGroup') IS NOT NULL
		DROP TABLE #sAgentFollowerGroup;
						
END

/* Sample
-- AGENT
	DECLARE @sRtnErrCode INT = 0, @sRtnErrMsg NVARCHAR(200)=''
	--EXEC [spa].[SynRecToOtherParties] 10, 'AGENT', 1000010180, null, 'I' , @sRtnErrCode, @sRtnErrMsg
	EXEC [spa].[SynRecToOtherParties] 10, 'AGENT', 1000010180, null 'U' , @sRtnErrCode, @sRtnErrMsg
	SELECT @sRtnErrCode, @sRtnErrMsg
	
-- AGENT_CRM2015_ACCTUPDOWN
	DECLARE @sDataXml XML, @vDocHandle int
	SET @sDataXml = (
						SELECT
						'120087871' AS wAgentCodeIn,
						'abc' AS wOldAccountType,
						'cde' AS wNewAccountType,
						CONVERT(VARCHAR(19), GETDATE(), 120) AS wUpdDt
					FOR
						XML	PATH('AgentAcctUpDownRec')
					);

	DECLARE @vSync_ErrCode INT, @vSync_ErrMsg NVARCHAR(200)	
	EXEC [spa].[SynRecToOtherParties] 95, 'AGENT_CRM2015_ACCTUPDOWN', 12345678, @sDataXml, 'U', @vSync_ErrCode, @vSync_ErrMsg	

-- EXPENSE_INSTANT
	DECLARE @vSync_ErrCode INT, @vSync_ErrMsg NVARCHAR(200)	
	EXEC [spa].[SynRecToOtherParties] 95, 'EXPENSE_INSTANT', 10000000011934, NULL, 'I', @vSync_ErrCode, @vSync_ErrMsg	

-- USER
	DECLARE @vSync_ErrCode INT, @vSync_ErrMsg NVARCHAR(200)	
	EXEC [spa].[SynRecToOtherParties] 95, 'USER', 21000000010000, NULL, 'I', @vSync_ErrCode, @vSync_ErrMsg	
*/

/*  Checking
	-------------------
	SELECT * 
	FROM RollsMary_Sync.dbo.eAPILog 
	WHERE wApiName IN ('UOAppAgent', 'SUNAppAgent', 'BTMAgentAccType', 'CRM_API_AGENT' 
						, 'CRM_API_AgentIDChange'
						, 'CRM_API_Expense', 'updateExpense'
						, 'UOAppInsUsr'
					  )
			AND wCurDateTime > '2017/11/01 14:56'
	ORDER BY wCurDateTime Desc

	SELECT * 
	FROM RollsMary.dbo.eQueProcs
	WHERE  wProcsType = 'SYOTHGRP'
			AND wCrtDt > '2017/11/01 14:56'
	ORDER BY wCrtDt Desc
*/
GO
