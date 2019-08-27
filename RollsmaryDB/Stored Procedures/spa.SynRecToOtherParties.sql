SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SynRecToOtherParties]
(
	/*
		DECLARE @sRtnErrCode INT = 0, @sRtnErrMsg NVARCHAR(200)=''
		--EXEC [spa].[SynRecToOtherParties] 10, 'AGENT', 1000010180, null, 'I' , @sRtnErrCode, @sRtnErrMsg
		EXEC [spa].[SynRecToOtherParties] 10, 'AGENT', 1000010180, null 'U' , @sRtnErrCode, @sRtnErrMsg
		SELECT @sRtnErrCode, @sRtnErrMsg
		--------------------
		** Detail sample at Bottom
		--------------------
		-- 未move gei setting (mSysTab), 考慮?
		CENTROID_WEBAPI_ENDPOINT
		COMPLAINT_SUNPEOPLE_URL
	*/

	@pCompMainNo	INT,
	@pActionName	VARCHAR(100),	-- AGENT, AGENT_CRM2015_ACCTUPDOWN, EXPENSE_INSTANT, USER 
	@pSyncRefRowID	BIGINT,  ---  data RowID
	@pSyncData		XML,  ---  sync using parameter data
	@pActionType	VARCHAR(10), -- I/U/D
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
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
	
		SET @sSyncRefRowID = @pSyncRefRowID;
		EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pSyncData

		IF @pActionName IN ('AGENT','AGENT_IMMEDIATE') BEGIN
			DECLARE @sAgent_AgentCodeIn  VARCHAR(14), @sAgent_AgentCode NVARCHAR(20), @sAgent_UpLvlAgentCodeIn VARCHAR(14), @sAgent_AccountType NVARCHAR(15), @sAgent_CompNo INT
			DECLARE @sAgent_Type VARCHAR(50), @sAgent_AuthIdentity VARCHAR(10), @sAgent_Status CHAR(1), @sAgent_WrttenLang VARCHAR(50)
			DECLARE @sIsExist_TmpAgentList VARCHAR(1) = 'N'
			DECLARE @sCompNo INT, @sCompCName NVARCHAR(30), @sLocation VARCHAR(50)
			-- Get Agent Info			
			SELECT m.*, ISNULL(pa.IsActivatePoker,'N') AS wIsActivatePoker,ISNULL(pa.ExcludePokerComm,'N') AS wExcludePokerComm,ISNULL(pa.IsPokerMNotic,'N') AS wIsPokerMNotic
				INTO #sSyncAgentList
				FROM dbo.mAgent m
				LEFT JOIN SUNERP.dbo.PokerAgent AS pa ON m.wAgentCodeIn = pa.AgentCodeIn
				WHERE RowID = @sSyncRefRowID

			SELECT @sAgent_AgentCodeIn = ISNULL(wAgentCodeIn,''), @sAgent_AgentCode = ISNULL(wAgentCode,''), @sAgent_UpLvlAgentCodeIn = ISNULL(wUpLvlAgentCodeIn,''), @sAgent_AccountType = ISNULL(wAccountType,''), @sAgent_CompNo = sal.wCompNo,
					@sAgent_Type = ISNULL(wType,''), @sAgent_AuthIdentity = ISNULL(wAuthIdentity,''), @sAgent_Status = ISNULL(sal.wStatus,''), @sAgent_WrttenLang = ISNULL(wWrittenLang, ''),
					@sCompNo = ISNULL(mc.wCompNo,0), @sCompCName = ISNULL(mc.wCName,''), @sLocation = ISNULL(mc.wLocation,'')
				FROM #sSyncAgentList sal
				LEFT JOIN dbo.mCompany AS mc ON mc.wCompNo = sal.wCompNo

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
				DECLARE @sTmpTelDialCode VARCHAR(max), @sTmpTel VARCHAR(max), @sTmpSunBinding VARCHAR(max), @sTmpBindingSunAppTel NVARCHAR(300)
				DECLARE @cuTmpSunAppTel_RID INT, @cuTmpSunAppTel_Tel VARCHAR(500)
				SET @sApiName = CASE WHEN @pActionName = 'AGENT_IMMEDIATE' THEN 'SUNAppAgent_IMMEDIATE' ELSE 'SUNAppAgent' END ;
				SET @sSyncUrl = @sSyncUrl;
				SET @pErrCode = 0
				SET @pErrMsg = ''
				SET @sTmpTelDialCode = ''
				SET @sTmpTel = ''
				SET @sTmpSunBinding = ''
				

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
					SELECT
					 @sTmpTelDialCode = (SELECT  CAST(t.wDialCode as varchar(10)) + ',' 
					FROM 
						(SELECT e.wDialCode FROM dbo.eUsrSMSTel AS e WHERE e.wSMSGrp = 'TEL_GRP_TEL' AND e.wAgentCodeIn = @sAgent_AgentCodeIn) AS t FOR XML PATH('') 
					),
					@sTmpTel = (SELECT  t.wTel  + ',' 
					FROM 
					(SELECT e.wTel FROM dbo.eUsrSMSTel AS e WHERE e.wSMSGrp = 'TEL_GRP_TEL' AND e.wAgentCodeIn = @sAgent_AgentCodeIn) AS t FOR XML PATH('')
					),
					@sTmpSunBinding = (SELECT  t.wSunBinding  + ',' 
					FROM 
					(SELECT e.wSunBinding FROM dbo.eUsrSMSTel AS e WHERE e.wSMSGrp = 'TEL_GRP_TEL' AND e.wAgentCodeIn = @sAgent_AgentCodeIn) AS t FOR XML PATH('')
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
					SET @sDataXml = (SELECT 
											'create' AS [action],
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
											'I' AS action_type,
											@sTmpTelDialCode AS tel_code,
											@sTmpTel AS tel,
											@sTmpSunBinding AS bindingSunApp,
											[dbo].[fnCountryCodeToLangCode](m.wWrittenLang) AS SMS_Language,
											m.wStatus AS [status],
											@sCompNo AS company_no,
											@sCompCName AS company_name,
											@sLocation AS [location],
											m.wAccountType AS agent_tiers,
											m.wIsActivatePoker AS is_activate_poker
										FROM #sSyncAgentList m
										LEFT JOIN mlookup mlu on mlu.wType = 'AGENT_ACCT_TYPE' And mlu.wCode = m.wAccountType
										LEFT JOIN mAgentIdentity AS i ON i.wAgentCodeIn = m.wAgentCodeIn AND i.wType = 'HIGHLY_VALUED'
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

					SET @sDataXml = (SELECT 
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
											[dbo].[fnCountryCodeToLangCode](@sAgent_WrttenLang) AS SMS_Language,
											m.wStatus AS [status],
											@sCompNo AS company_no,
											@sCompCName AS company_name,
											@sLocation AS [location],
											m.wAccountType AS agent_tiers,
											m.wIsActivatePoker AS is_activate_poker
										FROM #sTmpSyncAgentList m
										LEFT JOIN mlookup mlu on mlu.wType = 'AGENT_ACCT_TYPE' And mlu.wCode = m.wAccountType
										LEFT JOIN mAgentIdentity AS i ON i.wAgentCodeIn = m.wAgentCodeIn AND i.wType = 'HIGHLY_VALUED'
										FOR XML PATH ('agent')
									)
				END

				SET @sDataStr = dbo.fn_XmlToJson(@sDataXml)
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



					
			/*******************/
			-- Sync To Poker 一熊  OP#25936	
			SET @sSyncUrl= ISNULL((SELECT wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_POKER_AGENTPROFILE_SUNAPP_URL' ), '');	
				IF (@sAgent_Type IN ('AGENT') AND @sAgent_AuthIdentity != 'MDBOSS') AND @sSyncUrl != '' AND (SELECT wIsActivatePoker FROM #sSyncAgentList)='Y' BEGIN	
				SET @sApiName = 'SUNAPP_POKER';
				SET @sSyncUrl = @sSyncUrl;
				SET @pErrCode = 0
				SET @pErrMsg = ''				
				SET @sDataXml = NULL
				SET @sDataStr = NULL
				

				IF (@pActionType = 'I' OR @pActionType = 'U') BEGIN
			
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
											+ '","is_poker_m_notic":"' + m.wIsPokerMNotic
											+ '","exclude_poker_comm":"' + m.wExcludePokerComm
											+ '"}'  
											FROM #sSyncAgentList m
											)
																					

					END	
												
											
				IF @sDataStr <> ''
				BEGIN
					EXEC [spa].[WriteApiLog] 
									@pCompNo = 10,
									@pApiName = 'SUNAPP_POKER',
									@pQueryStr = @sSyncUrl,
									@pPostData = @sDataStr,
									@pTranType = 'O',
									@pSrc = 'SUNAPP_POKER',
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
					SELECT
					 @sTmpTelDialCode = (SELECT  CAST(t.wDialCode as varchar(10)) +','
					FROM 
						(SELECT e.wDialCode FROM dbo.eUsrSMSTel AS e WHERE e.wSMSGrp = 'TEL_GRP_TEL' AND e.wAgentCodeIn = @sAgent_AgentCodeIn) AS t FOR XML PATH('') 
					),
					@sTmpTel = (SELECT  t.wTel  + ',' 
					FROM 
					(SELECT e.wTel FROM dbo.eUsrSMSTel AS e WHERE e.wSMSGrp = 'TEL_GRP_TEL' AND e.wAgentCodeIn = @sAgent_AgentCodeIn) AS t FOR XML PATH('')
					),
					@sTmpSunBinding = (SELECT  t.wSunBinding  + ',' 
					FROM 
					(SELECT e.wSunBinding FROM dbo.eUsrSMSTel AS e WHERE e.wSMSGrp = 'TEL_GRP_TEL' AND e.wAgentCodeIn = @sAgent_AgentCodeIn) AS t FOR XML PATH('')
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
