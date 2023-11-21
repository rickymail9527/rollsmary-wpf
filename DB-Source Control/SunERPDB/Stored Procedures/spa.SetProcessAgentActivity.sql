SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessAgentActivity]
/*
*/
(
			@pRefRowID					BIGINT='',
			@pProcessCode				VARCHAR(50)='',	
			@pErrCode					INT = 0 OUTPUT,
			@pErrMsg					NVARCHAR(200) OUTPUT

)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
    	@sBeginTranCount		INT = 0,
		@sNow DATETIME2(7) = dbo.fnUTC8Now(),
		@sAgentActivityJson NVARCHAR(MAX);

	--for dbml		
    /*
	DECLARE @dbml AS TABLE(
		RowID bigint
	)
	SELECT * FROM  @dbml
	RETURN 
	--	*/
	--dbml
	
	/*
	SELECT *
	FROM @RtnResult;
	RETURN;*/



	DECLARE 
		@sRowID BIGINT,
		@sCrtTimestamp DATETIME2(7),
		@sAgentCodeIn VARCHAR(14),
		@sRefTable VARCHAR(50),
		@sRefRID BIGINT,
		@sRecSource VARCHAR(50),
		@sActivityType VARCHAR(20),
		@sSubType VARCHAR(20),
		@sTitle NVARCHAR(100),
		@sSubTitle NVARCHAR(200),
		@sRemark NVARCHAR(4000),
		@sStartDate DATE,
		@sEndDate DATE,
		@sStartTimestamp DATETIME2(7),
		@sEndTimestamp DATETIME2(7),
		@sUpdDt DATETIME2(7),
		@sRecStatus VARCHAR(20),
		@sShowStatus VARCHAR(20),
		@sLastUpdDt DATETIME2(7) =  dbo.fnUTC8Now(),
		@sRecordState CHAR(1)

	CREATE TABLE #tmpAgentActivity(
		RowID BIGINT,
		CrtTimestamp DATETIME2(7),
		AgentCodeIn VARCHAR(14),
		RefTable VARCHAR(50),
		RefRID BIGINT,
		RecSource VARCHAR(50),
		ActivityType VARCHAR(20),
		SubType VARCHAR(20),
		Title NVARCHAR(100),
		SubTitle NVARCHAR(200),
		Remark NVARCHAR(4000),
		StartDate DATE,
		EndDate DATE,
		StartTimestamp DATETIME2(7),
		EndTimestamp DATETIME2(7),
		UpdDt DATETIME2(7),
		RecStatus VARCHAR(20),
		ShowStatus VARCHAR(20),
		LastUpdDt DATETIME2(7),
		RecordState CHAR(1)
	)
			
	DECLARE @sLangCd VARCHAR(10) = 'zh-TW'

	SET @sRowID = 0;

	BEGIN TRY
			IF @pProcessCode = 'CONTACT_MD' 
			BEGIN --CONTACT_MD
				--SELECT 'CONTACT_MD'
				SET @sRefTable = 'eMDContactNotes'
				SET @sRefRID = @pRefRowID
				SET @sRecSource = 'RollsMary'
				SET @sActivityType = 'CONTACT'
				SET @sSubType = 'MD'
				SET @sTitle = N'接觸｜市場拓展部'
				SET @sRecStatus = 'A'
				SET @sShowStatus = 'CLOSED'
				SET @sRecordState = 'I'

				--IF (SELECT COUNT(1) FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID) > 0
				--BEGIN 
				--	--SET @sRecordState = 'U'
				--	SELECT @sRowID = aa.RowID FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID
				--	INSERT INTO #tmpAgentActivity
				--	(
				--	    RowID,
				--	    RecordState
				--	)
				--	VALUES(
				--		@sRowID,
				--		'D'
				--	)
				--END

				/*
				***CONTACT_MD_SUBTITLE***
				戶口姓名: {AgentName}\n 
				客人身份: {AgentType}\n  
				接觸時間: {ContactDateTime}    <<???
				完成時間: {FinalContactDateTime}   << 唔要

				***CONTACT_MD_REMARK***
				戶口姓名: {AgentName}
				本場接觸身份: {AgentType}
				在場客人: {AuthIdentity}
				暱稱: {NickName}
				本金: {CapitalAmt}萬{CapitalCurrCode}
				上下數: {WinLossAmt}HKD{WinLossCurrCode}  << 唔要
				轉碼數: {RollingAmt}萬{RollingCurrCode} << 唔要
				入場時間: {StartDateTime}
				離場時間: {EndDateTime}   << 唔要
				到訪原因: {MD_VISFATOR}
				轉介原跟進人: {MD_TRANFOLLOW}
				服務接觸: {MD_SERCOUNTER}
				交換通訊: {MD_SWITCHEDCOMM}
				MD駐場接觸簡報: {OnSiteRemark}
				MD原跟進接觸簡報: {ContactRemark}
				*/
				DECLARE @CONTACT_MD_AgentName NVARCHAR(100),
						@CONTACT_MD_AgentType NVARCHAR(100),
						@CONTACT_MD_OnSiteContactDtStr NVARCHAR(100),
						@CONTACT_MD_FollowDtStr NVARCHAR(100),
						@CONTACT_MD_OnSiteContactBy BIGINT,
						@CONTACT_MD_FollowBy BIGINT,
						@CONTACT_MD_AuthIdentity NVARCHAR(100),
						@CONTACT_MD_NickName NVARCHAR(100),
						@CONTACT_MD_CapitalAmt NVARCHAR(100),
						@CONTACT_MD_CapitalCurrCode NVARCHAR(100),
						@CONTACT_MD_WinLossAmt NVARCHAR(100),
						@CONTACT_MD_WinLossCurrCode NVARCHAR(100),
						@CONTACT_MD_RollingAmt NVARCHAR(100),
						@CONTACT_MD_RollingCurrCode NVARCHAR(100),
						@CONTACT_MD_StartDateTime NVARCHAR(100),
						@CONTACT_MD_EndDateTime NVARCHAR(100),
						@CONTACT_MD_MD_VISFATOR NVARCHAR(1000),
						@CONTACT_MD_MD_TRANFOLLOW NVARCHAR(1000),
						@CONTACT_MD_MD_SERCOUNTER NVARCHAR(1000),
						@CONTACT_MD_MD_SWITCHEDCOMM NVARCHAR(1000),
						@CONTACT_MD_OnSiteRemark NVARCHAR(1000),
						@CONTACT_MD_ContactRemark NVARCHAR(1000),
						@CONTACT_MD_FollowDt DATETIME2(7),
						@CONTACT_MD_OnSiteContactDt DATETIME2(7)

				SELECT ma.wAgentCodeIn AS AgentCodeIn, ma.wCName AS AgentName, emcn.wAgentType AS AgentType, emcn.wOnSiteContactDt AS OnSiteContactDt,emcn.wFollowDt AS FollowDt, emcn.wAuthIdentity AS AuthIdentity, 
					ISNULL(maboss.wNickName,IIF(emcn.wAuthIdentity = 'OWNER',ma.wNickName,'')) AS NickName, ert.wRollingKey AS CapitalAmt, ert.wRolling AS RollingAmt, ert.wCustWinLoss AS WinLossAmt, ert.wCurrCode AS CurrCode,
					ert.wInDateTime AS StartDateTime, ert.wOutDateTime AS EndDateTime, emcn.wOnSiteRemark AS OnSiteRemark, emcn.wContactRemark AS ContactRemark, emcn.wUpdDt, emcn.wOnSiteContactBy,emcn.wFollowBy
				INTO #tmpCONTACT_MD
				FROM RollsMary.dbo.eMDContactNotes AS emcn
				INNER JOIN RollsMary.dbo.eRollTran AS ert ON ert.wTranNo = emcn.wRollTranNo
				INNER JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = ert.wAgentCodeIn
				LEFT JOIN RollsMary.dbo.mAgent AS maboss ON maboss.wUpLvlAgentCodeIn = ma.wAgentCodeIn AND emcn.wAuthIdentity = 'MDBOSS' AND maboss.wStatus = 'A' AND maboss.wType = 'AUTH'
				WHERE emcn.RowID = @pRefRowID

				SELECT 
					@sAgentCodeIn = tcm.AgentCodeIn,
					@sStartDate = tcm.StartDateTime,
					@sStartTimestamp = tcm.StartDateTime,
					@sEndDate = tcm.EndDateTime,
					@sEndTimestamp = tcm.EndDateTime,
					@sCrtTimestamp = tcm.wUpdDt,
					@sUpdDt = tcm.wUpdDt,
					@CONTACT_MD_AgentName = tcm.AgentName,
					@CONTACT_MD_AgentType = (CASE WHEN tcm.AgentType = 'AGENT' THEN N'代理' ELSE N'玩家' END),
					@CONTACT_MD_OnSiteContactDtStr = FORMAT(tcm.OnSiteContactDt, 'yyyy-MM-dd HH:mm'),
					@CONTACT_MD_OnSiteContactDt = tcm.OnSiteContactDt,
					@CONTACT_MD_FollowDtStr = FORMAT(tcm.FollowDt, 'yyyy-MM-dd HH:mm'),
					@CONTACT_MD_FollowDt = tcm.FollowDt,
					@CONTACT_MD_AuthIdentity = (CASE WHEN AuthIdentity = '' THEN N'沒有' 
													WHEN AuthIdentity = 'AUTH' THEN N'授權人'
													WHEN AuthIdentity = 'AGENT' THEN N'戶主'
													WHEN AuthIdentity = 'BOSS' THEN N'幕後老闆'
													WHEN AuthIdentity = 'MDBOSS' THEN N'幕佬-MD提供'
													ELSE N'客人' END),
					@CONTACT_MD_NickName = ISNULL(tcm.NickName,''),
					@CONTACT_MD_CapitalAmt = tcm.CapitalAmt,
					@CONTACT_MD_CapitalCurrCode = tcm.CurrCode,
					@CONTACT_MD_WinLossAmt = (CASE WHEN tcm.WinLossAmt > 0 THEN N'客上 ' + CAST(tcm.WinLossAmt AS VARCHAR(25)) 
																						WHEN tcm.WinLossAmt < 0 THEN N'客下 ' + CAST(tcm.WinLossAmt * -1 AS VARCHAR(25)) 
																						ELSE N'和 0' END),
					@CONTACT_MD_WinLossCurrCode = tcm.CurrCode,
					@CONTACT_MD_RollingAmt = tcm.RollingAmt,
					@CONTACT_MD_RollingCurrCode  = tcm.CurrCode,
					@CONTACT_MD_StartDateTime = FORMAT(tcm.StartDateTime, 'yyyy-MM-dd HH:mm'),
					@CONTACT_MD_EndDateTime = FORMAT(tcm.EndDateTime, 'yyyy-MM-dd HH:mm'),
					@CONTACT_MD_MD_VISFATOR = '',
					@CONTACT_MD_MD_TRANFOLLOW = '',
					@CONTACT_MD_MD_SERCOUNTER = '',
					@CONTACT_MD_MD_SWITCHEDCOMM = '',
					@CONTACT_MD_OnSiteRemark = tcm.OnSiteRemark,
					@CONTACT_MD_ContactRemark = tcm.ContactRemark,
					@CONTACT_MD_OnSiteContactBy = tcm.wOnSiteContactBy,
					@CONTACT_MD_FollowBy = tcm.wFollowBy
				FROM #tmpCONTACT_MD AS tcm

				SELECT @CONTACT_MD_MD_VISFATOR = STRING_AGG(mlu.wTitle, ' | ')
				FROM RollsMary.dbo.eMDContactNotes AS emcn
				INNER JOIN RollsMary.dbo.eMDContactNotesDtl AS emcnd ON emcn.RowID = emcnd.wMDContactNotesRid AND emcnd.wCategory = 'MD_VISFATOR' AND emcnd.wValue = 'Y'
				INNER JOIN RollsMary.dbo.mLookUp AS mlu ON mlu.wType = emcnd.wCategory AND emcnd.wOption = mlu.wCode
				WHERE emcn.RowID = @pRefRowID
				GROUP BY emcnd.wCategory

				SELECT @CONTACT_MD_MD_TRANFOLLOW = STRING_AGG(mlu.wTitle, ' | ')
				FROM RollsMary.dbo.eMDContactNotes AS emcn
				INNER JOIN RollsMary.dbo.eMDContactNotesDtl AS emcnd ON emcn.RowID = emcnd.wMDContactNotesRid AND emcnd.wCategory = 'MD_TRANFOLLOW' AND emcnd.wValue = 'Y'
				INNER JOIN RollsMary.dbo.mLookUp AS mlu ON mlu.wType = emcnd.wCategory AND emcnd.wOption = mlu.wCode
				WHERE emcn.RowID = @pRefRowID
				GROUP BY emcnd.wCategory

				SELECT @CONTACT_MD_MD_SERCOUNTER = STRING_AGG(mlu.wTitle, ' | ')
				FROM RollsMary.dbo.eMDContactNotes AS emcn
				INNER JOIN RollsMary.dbo.eMDContactNotesDtl AS emcnd ON emcn.RowID = emcnd.wMDContactNotesRid AND emcnd.wCategory = 'MD_SERCOUNTER' AND emcnd.wValue = 'Y'
				INNER JOIN RollsMary.dbo.mLookUp AS mlu ON mlu.wType = emcnd.wCategory AND emcnd.wOption = mlu.wCode
				WHERE emcn.RowID = @pRefRowID
				GROUP BY emcnd.wCategory

				SELECT @CONTACT_MD_MD_SWITCHEDCOMM = STRING_AGG(mlu.wTitle, ' | ')
				FROM RollsMary.dbo.eMDContactNotes AS emcn
				INNER JOIN RollsMary.dbo.eMDContactNotesDtl AS emcnd ON emcn.RowID = emcnd.wMDContactNotesRid AND emcnd.wCategory = 'MD_SWITCHEDCOMM' AND emcnd.wValue = 'Y'
				INNER JOIN RollsMary.dbo.mLookUp AS mlu ON mlu.wType = emcnd.wCategory AND emcnd.wOption = mlu.wCode
				WHERE emcn.RowID = @pRefRowID
				GROUP BY emcnd.wCategory

				--SELECT * FROM #tmpCONTACT_MD
				--SET @sSubTitle = N'戶口姓名: ' + @CONTACT_MD_AgentName + '\n' + 
				--N'客人身份: ' + @CONTACT_MD_AgentType + '\n' +  
				--N'接觸時間: ' + @CONTACT_MD_OnSiteContactDt + '\n' +
				----N'完成時間: ' + @CONTACT_MD_FinalContactDateTime + '\n' +
				--''

				--SET @sRemark = N'戶口姓名: ' + @CONTACT_MD_AgentName  + '\n' +
				--N'本場接觸身份: ' + @CONTACT_MD_AgentType + '\n' +
				--N'在場客人: ' + @CONTACT_MD_AuthIdentity + '\n' +
				--CASE WHEN @CONTACT_MD_NickName <> '' THEN (N'暱稱: ' + @CONTACT_MD_NickName + '\n') ELSE '' END +
				--N'本金: ' + @CONTACT_MD_CapitalAmt + N'萬' + @CONTACT_MD_CapitalCurrCode + '\n' +
				----(CASE WHEN ISNULL(@CONTACT_MD_EndDateTime,'') = '' THEN '' ELSE N'上下數: ' + @CONTACT_MD_WinLossAmt + N'萬' + @CONTACT_MD_WinLossCurrCode + '\n' END) + 
				----(CASE WHEN ISNULL(@CONTACT_MD_EndDateTime,'') = '' THEN '' ELSE N'轉碼數: '+ @CONTACT_MD_RollingAmt + N'萬' + @CONTACT_MD_RollingCurrCode + '\n' END) +
				--N'入場時間: ' + @CONTACT_MD_StartDateTime + '\n' + 
				----(CASE WHEN ISNULL(@CONTACT_MD_EndDateTime,'') = '' THEN '' ELSE N'離場時間: ' + @CONTACT_MD_EndDateTime + '\n' END) +
				--(CASE WHEN @CONTACT_MD_MD_VISFATOR <> '' THEN N'到訪原因: ' + @CONTACT_MD_MD_VISFATOR + '\n' ELSE '' END) +
				--(CASE WHEN @CONTACT_MD_MD_TRANFOLLOW <> '' THEN N'轉介原跟進人: ' + @CONTACT_MD_MD_TRANFOLLOW + '\n' ELSE '' END) +
				--(CASE WHEN @CONTACT_MD_MD_SERCOUNTER <> '' THEN N'服務接觸: ' + @CONTACT_MD_MD_SERCOUNTER + '\n' ELSE '' END) +
				--(CASE WHEN @CONTACT_MD_MD_SWITCHEDCOMM <> '' THEN N'交換通訊: ' + @CONTACT_MD_MD_SWITCHEDCOMM + '\n' ELSE '' END) +
				--(CASE WHEN @CONTACT_MD_OnSiteRemark <> '' THEN N'MD駐場接觸簡報: ' + @CONTACT_MD_OnSiteRemark + '\n' ELSE '' END) +
				--(CASE WHEN @CONTACT_MD_ContactRemark <> '' THEN N'MD原跟進接觸簡報: ' + @CONTACT_MD_ContactRemark ELSE '' END) +
				--''
				IF (ISNULL(@CONTACT_MD_FollowBy,0) <> 0) BEGIN
					SET @sTitle = N'原跟進接觸 | 市場拓展部' 

					SET @sStartDate = @CONTACT_MD_FollowDt
					SET @sStartTimestamp = @CONTACT_MD_FollowDt
					SET @sEndDate = @CONTACT_MD_FollowDt
					SET @sEndTimestamp = @CONTACT_MD_FollowDt
					SET @sCrtTimestamp = @CONTACT_MD_FollowDt
					SET @sUpdDt = @CONTACT_MD_FollowDt

					IF (SELECT COUNT(1) FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID AND @sTitle = aa.Title) > 0
					BEGIN 
						--SET @sRecordState = 'U'
						SELECT @sRowID = aa.RowID FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID AND @sTitle = aa.Title

						INSERT INTO #tmpAgentActivity
						(
						    RowID,
						    CrtTimestamp,
						    AgentCodeIn,
						    RefTable,
						    RefRID,
						    RecSource,
						    ActivityType,
						    SubType,
						    Title,
						    SubTitle,
						    Remark,
						    StartDate,
						    EndDate,
						    StartTimestamp,
						    EndTimestamp,
						    UpdDt,
						    RecStatus,
						    ShowStatus,
							LastUpdDt,
						    RecordState
						)
						VALUES
						(   @sRowID,             -- RowID - bigint
						    SYSDATETIME(), -- CrtTimestamp - datetime2(7)
						    '',            -- AgentCodeIn - varchar(14)
						    '',            -- RefTable - varchar(50)
						    0,             -- RefRID - bigint
						    '',            -- RecSource - varchar(50)
						    '',            -- ActivityType - varchar(20)
						    '',            -- SubType - varchar(20)
						    N'',           -- Title - nvarchar(100)
						    N'',           -- SubTitle - nvarchar(200)
						    N'',           -- Remark - nvarchar(4000)
						    GETDATE(),     -- StartDate - date
						    GETDATE(),     -- EndDate - date
						    SYSDATETIME(), -- StartTimestamp - datetime2(7)
						    SYSDATETIME(), -- EndTimestamp - datetime2(7)
						    SYSDATETIME(), -- UpdDt - datetime2(7)
						    '',            -- RecStatus - varchar(20)
						    '',            -- ShowStatus - varchar(20)
							 SYSDATETIME(), -- UpdDt - datetime2(7)
						    'D'             -- RecordState - char(1)
					    )
					END

					/*
					客人身份: 代理{AP類型}\n 
					接觸時間: 2019/11/11 08:00:00 {接觸時間}
					本場接觸身份: 代理 {本場接觸身份}\n 
					在場客人: 戶主 {在場客人}\n 
					服務接觸: 約見 | 行程安排 | 服務簡介 {服務接觸}\n 
					交換通率: 派卡片 | 微信WeChat{交換通訊}\n 
					MD原跟進接觸簡報: 備註:PS在場招待 {MD原跟進接觸簡報}
					*/

					SET @sSubTitle = N'戶口姓名: ' + @CONTACT_MD_AgentName + '\n' + 
						N'客人身份: ' + @CONTACT_MD_AgentType + '\n' +  
						N'接觸時間: ' + @CONTACT_MD_FollowDtStr + '\n' +
						''
					SET @sRemark = N'客人身份: ' + @CONTACT_MD_AgentType + '\n' +  
						N'接觸時間: ' + @CONTACT_MD_FollowDtStr + '\n' +
						N'本場接觸身份: ' + @CONTACT_MD_AgentType + '\n' +
						N'在場客人: ' + @CONTACT_MD_AuthIdentity + '\n' +
						(CASE WHEN @CONTACT_MD_MD_SERCOUNTER <> '' THEN N'服務接觸: ' + @CONTACT_MD_MD_SERCOUNTER + '\n' ELSE '' END) +
						(CASE WHEN @CONTACT_MD_MD_SWITCHEDCOMM <> '' THEN N'交換通訊: ' + @CONTACT_MD_MD_SWITCHEDCOMM + '\n' ELSE '' END) +
						(CASE WHEN @CONTACT_MD_ContactRemark <> '' THEN N'MD原跟進接觸簡報: ' + @CONTACT_MD_ContactRemark ELSE '' END) +
						''
					INSERT INTO #tmpAgentActivity
					(
					    RowID,
					    CrtTimestamp,
					    AgentCodeIn,
					    RefTable,
					    RefRID,
					    RecSource,
					    ActivityType,
					    SubType,
					    Title,
					    SubTitle,
					    Remark,
					    StartDate,
					    EndDate,
					    StartTimestamp,
					    EndTimestamp,
					    UpdDt,
					    RecStatus,
					    ShowStatus,
						LastUpdDt,
					    RecordState
					)
					VALUES
					(   
						0,
					    @sCrtTimestamp,
					    @sAgentCodeIn,
					    @sRefTable,
					    @sRefRID,
					    @sRecSource,
					    @sActivityType,
					    @sSubType,
					    @sTitle,
					    @sSubTitle,
					    @sRemark,
					    @sStartDate,
					    @sEndDate,
					    @sStartTimestamp,
					    @sEndTimestamp,
					    @sUpdDt,
					    @sRecStatus,
					    @sShowStatus,
						@sLastUpdDt,
					    'I'
					 )
				END

				IF (ISNULL(@CONTACT_MD_OnSiteContactBy,0) <> 0) BEGIN
					SET @sTitle = N'註場接觸｜市場拓展部' 
					SET @sStartDate = @CONTACT_MD_OnSiteContactDt
					SET @sStartTimestamp = @CONTACT_MD_OnSiteContactDt
					SET @sEndDate = @CONTACT_MD_OnSiteContactDt
					SET @sEndTimestamp = @CONTACT_MD_OnSiteContactDt
					SET @sCrtTimestamp = @CONTACT_MD_OnSiteContactDt
					SET @sUpdDt = @CONTACT_MD_OnSiteContactDt

					IF (SELECT COUNT(1) FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID AND @sTitle = aa.Title) > 0
					BEGIN 
						--SET @sRecordState = 'U'
						SELECT @sRowID = aa.RowID FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID AND @sTitle = aa.Title
						INSERT INTO #tmpAgentActivity
						(
						    RowID,
						    RecordState
						)
						VALUES(
							@sRowID,
							'D'
						)
					END

					/*
					客人身份: 代理{AP類型}\n 
					接觸時間: 2019/11/11 08:00:00 {接觸時間}
					本場接觸身份: 代理 {本場接觸身份}\n 
					在場客人: 戶主 {在場客人}\n 
					到訪原因: WALK-IN | 預約進場(安排住宿) {到訪原因/途徑}\n 
					轉介原跟進人: 見面交代 {轉介原跟進}/n 
					服務接觸: 約見 | 行程安排 | 服務簡介 {服務接觸}\n 
					交換通率: 派卡片 | 微信WeChat{交換通訊}\n 
					MD駐場接觸簡報: 誰在場:戶主童總誰在打:戶主 籌碼分佈:戶主全打 備註:PS在場招待 與場面身份判定一致 {MD駐場接觸簡報}\n
					*/

					SET @sSubTitle = N'戶口姓名: ' + @CONTACT_MD_AgentName + '\n' + 
						N'客人身份: ' + @CONTACT_MD_AgentType + '\n' +  
						N'接觸時間: ' + @CONTACT_MD_OnSiteContactDtStr + '\n' +
						''
					SET @sRemark = N'客人身份: ' + @CONTACT_MD_AgentType + '\n' +  
						N'接觸時間: ' + @CONTACT_MD_OnSiteContactDtStr + '\n' +
						N'本場接觸身份: ' + @CONTACT_MD_AgentType + '\n' +
						N'在場客人: ' + @CONTACT_MD_AuthIdentity + '\n' +
						(CASE WHEN @CONTACT_MD_MD_VISFATOR <> '' THEN N'到訪原因: ' + @CONTACT_MD_MD_VISFATOR + '\n' ELSE '' END) +
						(CASE WHEN @CONTACT_MD_MD_TRANFOLLOW <> '' THEN N'轉介原跟進人: ' + @CONTACT_MD_MD_TRANFOLLOW + '\n' ELSE '' END) +
						(CASE WHEN @CONTACT_MD_MD_SERCOUNTER <> '' THEN N'服務接觸: ' + @CONTACT_MD_MD_SERCOUNTER + '\n' ELSE '' END) +
						(CASE WHEN @CONTACT_MD_MD_SWITCHEDCOMM <> '' THEN N'交換通訊: ' + @CONTACT_MD_MD_SWITCHEDCOMM + '\n' ELSE '' END) +
						(CASE WHEN @CONTACT_MD_OnSiteRemark <> '' THEN N'MD駐場接觸簡報: ' + @CONTACT_MD_OnSiteRemark + '\n' ELSE '' END) +
						''
					INSERT INTO #tmpAgentActivity
					(
					    RowID,
					    CrtTimestamp,
					    AgentCodeIn,
					    RefTable,
					    RefRID,
					    RecSource,
					    ActivityType,
					    SubType,
					    Title,
					    SubTitle,
					    Remark,
					    StartDate,
					    EndDate,
					    StartTimestamp,
					    EndTimestamp,
					    UpdDt,
					    RecStatus,
					    ShowStatus,
						LastUpdDt,
					    RecordState
					)
					VALUES
					(   
						0,
					    @sCrtTimestamp,
					    @sAgentCodeIn,
					    @sRefTable,
					    @sRefRID,
					    @sRecSource,
					    @sActivityType,
					    @sSubType,
					    @sTitle,
					    @sSubTitle,
					    @sRemark,
					    @sStartDate,
					    @sEndDate,
					    @sStartTimestamp,
					    @sEndTimestamp,
					    @sUpdDt,
					    @sRecStatus,
					    @sShowStatus,
						@sLastUpdDt,
					    'I'
					 )
				END
			END
			ELSE IF @pProcessCode = 'CONTACT_VIP' 
			BEGIN --CONTACT_VIP
				SET @sRecSource = 'RollsMary'
				SET @sRefTable = 'eVIPService'
				SET @sRefRID = @pRefRowID
				SET @sActivityType = 'CONTACT'
				SET @sSubType = 'VIP'
				SET @sTitle = N'接觸｜貴賓服務及客戶關係發展部'
				SET @sRecStatus = 'A'
				SET @sShowStatus = 'CLOSED'
				SET @sRecordState = 'I'

				IF (SELECT COUNT(1) FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID) > 0
				BEGIN 
					--SET @sRecordState = 'U'
					SELECT @sRowID = aa.RowID FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID

					INSERT INTO #tmpAgentActivity
						(
						    RowID,
						    CrtTimestamp,
						    AgentCodeIn,
						    RefTable,
						    RefRID,
						    RecSource,
						    ActivityType,
						    SubType,
						    Title,
						    SubTitle,
						    Remark,
						    StartDate,
						    EndDate,
						    StartTimestamp,
						    EndTimestamp,
						    UpdDt,
						    RecStatus,
						    ShowStatus,
							LastUpdDt,
						    RecordState
						)
						VALUES
						(   @sRowID,             -- RowID - bigint
						    SYSDATETIME(), -- CrtTimestamp - datetime2(7)
						    '',            -- AgentCodeIn - varchar(14)
						    '',            -- RefTable - varchar(50)
						    0,             -- RefRID - bigint
						    '',            -- RecSource - varchar(50)
						    '',            -- ActivityType - varchar(20)
						    '',            -- SubType - varchar(20)
						    N'',           -- Title - nvarchar(100)
						    N'',           -- SubTitle - nvarchar(200)
						    N'',           -- Remark - nvarchar(4000)
						    GETDATE(),     -- StartDate - date
						    GETDATE(),     -- EndDate - date
						    SYSDATETIME(), -- StartTimestamp - datetime2(7)
						    SYSDATETIME(), -- EndTimestamp - datetime2(7)
						    SYSDATETIME(), -- UpdDt - datetime2(7)
						    '',            -- RecStatus - varchar(20)
						    '',            -- ShowStatus - varchar(20)
							SYSDATETIME(), -- UpdDt - datetime2(7)
						    'D'             -- RecordState - char(1)
					    )
				END
				/*
				***Title***
				接觸｜貴賓服務及客戶關係發展部

				***SUBTITLE***
				接觸途徑: {InTouchType}\n
				戶口身份: {AuthIdentity}\n 
				接觸時間: 2019/11/11 08:00:00 {RecordDatetime}

				***REMARK***
				戶口身份: {AuthIdentity}\n 
				接觸途徑: {InTouchType}\n 
				服務類型1:接送 {ServiceCategory}\n 
				服務類型2:點對點 {ServiceSubCategory}\n 
				場館:星際{CompName} 接觸時間:2019/11/11 10:30:00 {RecordDatetime}\n
				跨境:否{IsCrossboarder}\n 
				詳情:客人很開心{Remark}\n 
				參與員工: 陳大文 01080002{UserNameList}

				*/
				DECLARE @CONTACT_VIP_InTouchType NVARCHAR(100),
						@CONTACT_VIP_AuthIdentity NVARCHAR(100),
						@CONTACT_VIP_ServiceCategory NVARCHAR(100),
						@CONTACT_VIP_ServiceSubCategory NVARCHAR(100),
						@CONTACT_VIP_CompName NVARCHAR(100),
						@CONTACT_VIP_RecordDatetime NVARCHAR(100),
						@CONTACT_VIP_IsCrossboarder NVARCHAR(100),
						@CONTACT_VIP_Remark NVARCHAR(4000),
						@CONTACT_VIP_UserNameList NVARCHAR(1000)

				;With cteDtlRid AS (
					SELECT MAX(vd.RowID) AS RowID, vd.wVIPServiceRid
					FROM Rollsmary.dbo.eVIPService vs
					INNER JOIN Rollsmary.dbo.eVIPServiceDtl vd
						ON vs.RowID = vd.wVIPServiceRid
					WHERE 
						vd.wStatus <> 'T' AND vs.RowID = @pRefRowID
					GROUP BY vd.wVIPServiceRid
				), cteAuthIdentity AS (
					SELECT evs.RowID, STRING_AGG(mlu.wTitle, ' | ') AS AuthIdentity
					FROM Rollsmary.dbo.eVIPService evs
					INNER JOIN RollsMary.dbo.eVIPInTouchAgentIdentity AS evsa ON evsa.wTableRid = evs.RowID AND evsa.wTableName = 'eVIPService'
					INNER JOIN RollsMary.dbo.mLookUp AS mlu ON mlu.wType = 'ACCT_AUTHTYPE' AND mlu.wCode = evsa.wAuthIdentity
					WHERE evs.RowID = @pRefRowID
					GROUP BY evs.RowID
				), cteUserNameList AS (
					SELECT evs.RowID, STRING_AGG(mu.wCName + ' ' + mu.wUsrId, ' | ') AS UserNameList
					FROM Rollsmary.dbo.eVIPService evs
					INNER JOIN RollsMary.dbo.eVIPServiceStaff AS evss ON evss.wTableRid = evs.RowID AND evss.wTableName = 'eVIPService'
					INNER JOIN RollsMary.dbo.mUsr AS mu ON mu.RowID = evss.wUsrRID
					WHERE evs.RowID = @pRefRowID
					GROUP BY evs.RowID
				)
				SELECT 
					@sAgentCodeIn = evs.wAgentCodeIn,
					@sStartDate = evs.wRecordDatetime,
					@sStartTimestamp = evs.wRecordDatetime,
					@sEndDate = evs.wRecordDatetime,
					@sEndTimestamp = evs.wRecordDatetime,
					@sUpdDt = evs.wUpdDt,
					@sCrtTimestamp = evs.wCurDateTime,
					@sRecStatus = vd.wStatus,
					@CONTACT_VIP_CompName = mc.wCName,
					@CONTACT_VIP_InTouchType = ml.wTitle,
					@CONTACT_VIP_AuthIdentity = cai.AuthIdentity,
					@CONTACT_VIP_ServiceCategory = ml2.wTitle,
					@CONTACT_VIP_ServiceSubCategory = ml3.wTitle,
					@CONTACT_VIP_RecordDatetime = FORMAT(evs.wRecordDatetime, 'yyyy-MM-dd HH:mm'),
					@CONTACT_VIP_IsCrossboarder = IIF(wIsCrossborder = 'Y', N'是', N'否'),
					@CONTACT_VIP_Remark = vd.wRemark,
					@CONTACT_VIP_UserNameList = cunl.UserNameList
				FROM Rollsmary.dbo.eVIPService evs
				INNER JOIN cteDtlRid dr 
					ON evs.RowID = dr.wVIPServiceRid 
				INNER JOIN Rollsmary.dbo.eVIPServiceDtl vd
					ON vd.RowID = dr.RowID
				LEFT JOIN RollsMary.dbo.mCompany AS mc
					ON mc.wCompNo = evs.wCompNo
				LEFT JOIN Rollsmary.dbo.mLookUp ml
					ON ml.wCode = evs.wInTouchType 
					AND ml.wType = 'TOUCH_TYPE' 
					AND ml.wActive = 'Y'
				LEFT JOIN Rollsmary.dbo.mLookUp ml2
					ON ml2.wCode = evs.wServiceCategory 
					AND ml2.wType = 'Serv_Catgy' 
					AND ml2.wActive = 'Y'
				LEFT JOIN Rollsmary.dbo.mLookUp ml3
					ON ml3.wCode = evs.wServiceSubCategory 
					AND ml3.wType = 'Serv_SubCatgy' 
					AND ml3.wActive = 'Y'
				LEFT JOIN cteAuthIdentity AS cai ON cai.RowID = evs.RowID
				LEFT JOIN cteUserNameList AS cunl ON cunl.RowID = evs.RowID 
				WHERE evs.RowID = @pRefRowID

				SET @sSubTitle = N'接觸途徑: ' + ISNULL(@CONTACT_VIP_InTouchType,'') + '\n' +
				N'戶口身份: ' + ISNULL(@CONTACT_VIP_AuthIdentity,'') + '\n' +
				N'接觸時間: ' + ISNULL(@CONTACT_VIP_RecordDatetime,'') +
				''

				SET @sRemark = N'戶口身份: ' + ISNULL(@CONTACT_VIP_AuthIdentity,'') + '\n' +
				N'接觸途徑: ' + ISNULL(@CONTACT_VIP_InTouchType,'') + '\n' + 
				N'服務類型1: ' + ISNULL(@CONTACT_VIP_ServiceCategory,'') + '\n' +
				N'服務類型2: ' + ISNULL(@CONTACT_VIP_ServiceSubCategory,'') + '\n' +
				N'場館: ' + ISNULL(@CONTACT_VIP_CompName,'') + N'接觸時間: ' + ISNULL(@CONTACT_VIP_RecordDatetime,'') + '\n' +
				N'跨境: ' + ISNULL(@CONTACT_VIP_IsCrossboarder,'') + '\n' +
				N'詳情: ' + ISNULL(@CONTACT_VIP_Remark,'') + '\n' +
				N'參與員工: ' + ISNULL(@CONTACT_VIP_UserNameList,'') + 
				''

			END
			ELSE IF @pProcessCode = 'CONTACT_PIT' 
			BEGIN --CONTACT_PIT

				SET @sRecSource = 'SUNERP'
				SET @sRefTable = 'PitContact'
				SET @sRefRID = @pRefRowID
				SET @sActivityType = 'CONTACT'
				SET @sSubType = 'PIT'
				SET @sTitle = N'接觸｜貴賓廳'
				SET @sRecStatus = 'A'
				SET @sShowStatus = 'CLOSED'
				SET @sRecordState = 'I'

				IF (SELECT COUNT(1) FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID) > 0
				BEGIN 
					--SET @sRecordState = 'U'
					SELECT @sRowID = aa.RowID FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID

					INSERT INTO #tmpAgentActivity
						(
						    RowID,
						    CrtTimestamp,
						    AgentCodeIn,
						    RefTable,
						    RefRID,
						    RecSource,
						    ActivityType,
						    SubType,
						    Title,
						    SubTitle,
						    Remark,
						    StartDate,
						    EndDate,
						    StartTimestamp,
						    EndTimestamp,
						    UpdDt,
						    RecStatus,
						    ShowStatus,
							LastUpdDt,
						    RecordState
						)
						VALUES
						(   @sRowID,             -- RowID - bigint
						    SYSDATETIME(), -- CrtTimestamp - datetime2(7)
						    '',            -- AgentCodeIn - varchar(14)
						    '',            -- RefTable - varchar(50)
						    0,             -- RefRID - bigint
						    '',            -- RecSource - varchar(50)
						    '',            -- ActivityType - varchar(20)
						    '',            -- SubType - varchar(20)
						    N'',           -- Title - nvarchar(100)
						    N'',           -- SubTitle - nvarchar(200)
						    N'',           -- Remark - nvarchar(4000)
						    GETDATE(),     -- StartDate - date
						    GETDATE(),     -- EndDate - date
						    SYSDATETIME(), -- StartTimestamp - datetime2(7)
						    SYSDATETIME(), -- EndTimestamp - datetime2(7)
						    SYSDATETIME(), -- UpdDt - datetime2(7)
						    '',            -- RecStatus - varchar(20)
						    '',            -- ShowStatus - varchar(20)
							SYSDATETIME(), 
						    'D'             -- RecordState - char(1)
					    )
				END
				/*
				***Title***
				接觸｜貴賓廳

				***SUBTITLE***
				戶口姓名:陳大文{AgentName}\n 
				戶口身份:尊悅-王者 {AgentType}\n 
				接觸時間: 2019/11/11 08:00:00{ContactDateTime} 

				***REMARK***
				戶口姓名:陳大文{AgentName}\n 
				戶口身份:尊悅-王者{AgentType}\n 
				場館:星際{CompName}\n 
				本金:500C HKD {本金}\n << 唔要 
				上下數:20萬 HKD{上下數}/n << 唔要
				轉碼數:500  {轉碼數}\n  << 唔要
				開場時間:2019/11/11 08:00:00 {StartDateTime}\n 
				離場時間:2019/11/11 09:00:00 {離場時間}\n << 唔要
				接觸時間: 2019/11/11 08:25:00{ContactDateTime}\n 
				接觸類型:500萬本金{ContactItem}\n 
				接觸內容:早更--協助戶主優先出碼,安排預留包房,送上迎賓果盤--副經理張淑芬 {ContactDetail}

				*/
				DECLARE @CONTACT_PIT_AgentName NVARCHAR(100),
						@CONTACT_PIT_AgentType NVARCHAR(100),
						@CONTACT_PIT_ContactDateTime NVARCHAR(100),
						@CONTACT_PIT_CompName NVARCHAR(100),
						@CONTACT_PIT_StartDateTime NVARCHAR(100),
						@CONTACT_PIT_ContactItem NVARCHAR(4000),
						@CONTACT_PIT_ContactDetail NVARCHAR(4000)

				;WITH cteContactItem AS (
					SELECT pc.RowID, STRING_AGG(lui.Title, ' | ') AS ContactItem
					FROM dbo.PitContact pc
					INNER JOIN dbo.PitContactDtl AS pcd ON pc.RowID = pcd.PitContactRID AND pcd.ContactValue = 'Y' AND pcd.RecType = 'PIT_CONTACT_TYPE'
					INNER JOIN dbo.LookUpItem AS lui ON lui.RecType = 'PIT_CONTACT_TYPE' AND lui.RecCode = pcd.ItemCode
					WHERE pc.RowID = @pRefRowID
					GROUP BY pc.RowID
				)
				SELECT 
					@sAgentCodeIn = pt.AgentCodeIn,
					@sStartDate = pc.CrtTimestamp,
					@sStartTimestamp = pc.CrtTimestamp,
					@sEndDate = pc.CrtTimestamp,
					@sEndTimestamp = pc.CrtTimestamp,
					@sUpdDt = pc.UpdDT,
					@sCrtTimestamp = pc.CrtTimestamp,
					@sRecStatus = pc.RecStatus,
					@CONTACT_PIT_AgentName = ma.wCName,
					@CONTACT_MD_AgentType = (CASE WHEN pt.AgentType = 'AGENT' THEN N'代理' ELSE N'玩家' END),
					@CONTACT_PIT_CompName = mc.wCName,
					@CONTACT_PIT_ContactDateTime = FORMAT(pc.CrtTimestamp, 'yyyy-MM-dd HH:mm'),
					@CONTACT_PIT_StartDateTime = FORMAT(pt.CheckInDT, 'yyyy-MM-dd HH:mm'),
					@CONTACT_PIT_ContactItem = cci.ContactItem,
					@CONTACT_PIT_ContactDetail = pc.ContactDetail
				FROM dbo.PitContact pc
				INNER JOIN dbo.PitTran pt
					ON pc.PitTranRID = pt.RowID
				INNER JOIN RollsMary.dbo.mAgent AS ma 
					ON ma.wAgentCodeIn = pt.AgentCodeIn 
				INNER JOIN RollsMary.dbo.mCompany AS mc
					ON mc.wCompNo = pc.CompNo
				LEFT JOIN cteContactItem cci ON cci.RowID = pc.RowID 
				WHERE 
					pc.RecStatus = 'A'
					AND pc.RowID = @pRefRowID

				SET @sSubTitle = N'戶口姓名: ' + ISNULL(@CONTACT_PIT_AgentName,'') + '\n' +
				N'戶口身份: ' + ISNULL(@CONTACT_MD_AgentType,'')  + '\n' +
				N'接觸時間: ' + ISNULL(@CONTACT_PIT_ContactDateTime,'') +
				''

				SET @sRemark = N'戶口姓名: ' + ISNULL(@CONTACT_PIT_AgentName,'') + '\n' +
				N'戶口身份: ' + ISNULL(@CONTACT_MD_AgentType,'') + '\n' +
				N'場館: ' + ISNULL(@CONTACT_PIT_CompName,'') + '\n' +
				N'開場時間: ' + ISNULL(@CONTACT_PIT_StartDateTime,'') + '\n' +
				N'接觸時間: ' + ISNULL(@CONTACT_PIT_ContactDateTime,'') + '\n' +
				N'接觸類型: ' + ISNULL(@CONTACT_PIT_ContactItem,'') + '\n' +
				N'接觸內容: ' + ISNULL(@CONTACT_PIT_ContactDetail,'') +
				''

			END
			ELSE IF @pProcessCode = 'CONTACT_CREDIT' 
			BEGIN --CONTACT_CREDIT
				SET @sRecSource = 'SUNERP'
				SET @sRefTable = 'CreditControlContact'
				SET @sRefRID = @pRefRowID
				SET @sActivityType = 'CONTACT'
				SET @sSubType = 'CREDIT'
				SET @sTitle = N'接觸 | 信貸部'
				SET @sShowStatus = 'CLOSED'
				SET @sRecordState = 'I'

				IF (SELECT COUNT(1) FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID) > 0
				BEGIN 
					--SET @sRecordState = 'U'
					SELECT @sRowID = aa.RowID FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID

					INSERT INTO #tmpAgentActivity
						(
						    RowID,
						    CrtTimestamp,
						    AgentCodeIn,
						    RefTable,
						    RefRID,
						    RecSource,
						    ActivityType,
						    SubType,
						    Title,
						    SubTitle,
						    Remark,
						    StartDate,
						    EndDate,
						    StartTimestamp,
						    EndTimestamp,
						    UpdDt,
						    RecStatus,
						    ShowStatus,
							LastUpdDt,
						    RecordState
						)
						VALUES
						(   @sRowID,             -- RowID - bigint
						    SYSDATETIME(), -- CrtTimestamp - datetime2(7)
						    '',            -- AgentCodeIn - varchar(14)
						    '',            -- RefTable - varchar(50)
						    0,             -- RefRID - bigint
						    '',            -- RecSource - varchar(50)
						    '',            -- ActivityType - varchar(20)
						    '',            -- SubType - varchar(20)
						    N'',           -- Title - nvarchar(100)
						    N'',           -- SubTitle - nvarchar(200)
						    N'',           -- Remark - nvarchar(4000)
						    GETDATE(),     -- StartDate - date
						    GETDATE(),     -- EndDate - date
						    SYSDATETIME(), -- StartTimestamp - datetime2(7)
						    SYSDATETIME(), -- EndTimestamp - datetime2(7)
						    SYSDATETIME(), -- UpdDt - datetime2(7)
						    '',            -- RecStatus - varchar(20)
						    '',            -- ShowStatus - varchar(20)
							SYSDATETIME(), 
						    'D'             -- RecordState - char(1)
					    )
				END
				/*
				***Title***
				接觸 |  信貸部

				***SUBTITLE***
				戶口名稱:陳大文{AgentName}\n 
				聯絡日期: 2019-11-15 {ContactDateTime}\n 
				跟進人: 黃大貴 {Follower}

				***REMARK***
				戶口名稱: 陳大文{AgentName}\n
				聯絡日期: 2019-11-15 {ContactDateTime}\n
				方案:今天內還曬D錢 {Solution}\n 
				回應: 客人回應話會今日還3百元{Response}\n 
				備註:客人其實好似好有錢 {Remark}\n 
				開始訴訟日期:2019-10-29 {LitigateStartDate}\n  
				訴訟情況:個客係有錢既,但係好似唔係太想還 {LitigateRemark}\n 
				資產處置日期:2019-11-21 {AssetDate}\n 
				資產情況:有3億重一間屋 {AssetRemark}\n 
				下次需跟進日期:2019-11-18 {NextFollowDate}\n  FORMAT(NextFollowDate, 'yyyy-MM-dd')
				跟進人:黃大貴 {Follower}

				*/
				DECLARE @CONTACT_CREDIT_AgentName NVARCHAR(100),
						@CONTACT_CREDIT_ContactDateTime NVARCHAR(100),
						@CONTACT_CREDIT_Solution NVARCHAR(1000),
						@CONTACT_CREDIT_Response NVARCHAR(1000),
						@CONTACT_CREDIT_Remark NVARCHAR(4000),
						@CONTACT_CREDIT_LitigateStartDate NVARCHAR(100),
						@CONTACT_CREDIT_LitigateRemark NVARCHAR(4000),
						@CONTACT_CREDIT_AssetDate NVARCHAR(100),
						@CONTACT_CREDIT_AssetRemark NVARCHAR(4000),
						@CONTACT_CREDIT_NextFollowDate NVARCHAR(100),
						@CONTACT_CREDIT_Follower NVARCHAR(100)

				;WITH cteFollower AS (
					SELECT ccc.RowID, STRING_AGG(mu.wCName, ' | ') AS Follower
					FROM dbo.CreditControlContact AS ccc 
					INNER JOIN dbo.AgentFollow AS af ON af.AgentCodeIn = ccc.AgentCodeIn AND af.[Status] = 'A' AND af.YearMth = ''
					INNER JOIN RollsMary.dbo.mDepartment AS md ON md.RowID = af.DeptRid AND md.wCode = 'CENTRALCREDIT' AND md.wActive = 'A'
					INNER JOIN dbo.AgentFollowDtl AS afd ON afd.AgentFollowRid = af.OrgRID AND afd.[Status] = af.[Status] AND afd.YearMth = af.YearMth
					INNER JOIN RollsMary.dbo.mUsr AS mu ON mu.RowID = afd.UsrRid
					GROUP BY ccc.RowID
				)

				SELECT @sAgentCodeIn = ccc.AgentCodeIn,
					   @sStartDate = ccc.CrtTimestamp,
					   @sStartTimestamp = ccc.CrtTimestamp,
					   @sEndDate = ccc.CrtTimestamp,
					   @sEndTimestamp = ccc.CrtTimestamp,
					   @sRecStatus = ccc.RecStatus,
					   @sUpdDt = ccc.UpdDT,
					   @sCrtTimestamp = ccc.CrtTimestamp,
					   @CONTACT_CREDIT_AgentName = ma.wCName,
					   @CONTACT_CREDIT_ContactDateTime = FORMAT(ccc.ContactDate, 'yyyy-MM-dd'),
					   @CONTACT_CREDIT_Solution = ccc.Solution,
					   @CONTACT_CREDIT_Response = ccc.Response,
					   @CONTACT_CREDIT_Remark = ccc.Remark,
					   --@CONTACT_CREDIT_LitigateStartDate = IIF(cccd.RecType = 'LITIGATE', FORMAT(cccd.RecStartDate, 'yyyy-MM-dd'),@CONTACT_CREDIT_LitigateStartDate),
					   --@CONTACT_CREDIT_LitigateRemark =  IIF(cccd.RecType = 'LITIGATE', cccd.RecRemark, @CONTACT_CREDIT_LitigateRemark),
					   @CONTACT_CREDIT_AssetDate = FORMAT(cccd.RecStartDate, 'yyyy-MM-dd'),
					   @CONTACT_CREDIT_AssetRemark = cccd.RecRemark,
					   @CONTACT_CREDIT_NextFollowDate = FORMAT(ccc.NextFollowDate, 'yyyy-MM-dd'),
					   @CONTACT_CREDIT_Follower = cf.Follower
				FROM dbo.CreditControlContact AS ccc
				INNER JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = ccc.AgentCodeIn
				LEFT JOIN dbo.CreditControlContactDtl AS cccd ON cccd.ContactRID = ccc.RowID AND cccd.RecType = 'ASSET'
				LEFT JOIN cteFollower AS cf ON cf.RowID = ccc.RowID
				WHERE ccc.RowID = @pRefRowID
				
				--update Ligigate  出最早果個開始訴訟日期 (個條有結束日期就吾睇) 	
				SELECT TOP 1 @CONTACT_CREDIT_LitigateStartDate = FORMAT(ccl.LitigateStartDate, 'yyyy-MM-dd'), 
				@CONTACT_CREDIT_LitigateRemark = ccld.RecRemark
				FROM dbo.CreditControlLitigate AS ccl
				LEFT JOIN dbo.CreditControlLitigateDtl AS ccld
				ON ccld.CreditLitigateRID = ccl.RowID
				AND ccld.RecStatus = 'A'
				WHERE  
				ccl.AgentCodeIn = @sAgentCodeIn AND 
				ccl.RecStatus = 'A' AND
				ccl.LitigateEndDate IS NULL
				ORDER BY ccl.LitigateStartDate, ccld.RecDate DESC
	
				SET @sSubTitle = 
				N'戶口名稱: ' + ISNULL(@CONTACT_CREDIT_AgentName,'') + '\n' + 
				N'聯絡日期: ' + ISNULL(@CONTACT_CREDIT_ContactDateTime,'') + '\n' + 
				N'跟進人: ' +  ISNULL(@CONTACT_CREDIT_Follower,'') +
				''

				SET @sRemark =
				N'戶口名稱: ' + ISNULL(@CONTACT_CREDIT_AgentName,'') + '\n' + 
				N'聯絡日期: ' +  ISNULL(@CONTACT_CREDIT_ContactDateTime,'') + '\n' + 
				(CASE WHEN ISNULL(@CONTACT_CREDIT_Solution,'') <> '' THEN N'方案: ' + ISNULL(@CONTACT_CREDIT_Solution,'') + '\n' ELSE '' END) +
				(CASE WHEN ISNULL(@CONTACT_CREDIT_Response,'') <> '' THEN N'回應: ' +  ISNULL(@CONTACT_CREDIT_Response,'') + '\n' ELSE '' END) +  
				(CASE WHEN ISNULL(@CONTACT_CREDIT_Remark,'') <> '' THEN N'備註: ' + ISNULL(@CONTACT_CREDIT_Remark,'') + '\n' ELSE '' END) +  
				(CASE WHEN ISNULL(@CONTACT_CREDIT_LitigateRemark,'') <> '' THEN N'開始訴訟日期: ' + ISNULL(@CONTACT_CREDIT_LitigateStartDate,'') + '\n' ELSE '' END) +   
				(CASE WHEN ISNULL(@CONTACT_CREDIT_LitigateRemark,'') <> '' THEN N'訴訟情況: ' + ISNULL(@CONTACT_CREDIT_LitigateRemark,'') + '\n' ELSE '' END) +  
				(CASE WHEN ISNULL(@CONTACT_CREDIT_AssetRemark,'') <> '' THEN N'資產處置日期: ' + ISNULL(@CONTACT_CREDIT_AssetDate,'') + '\n' ELSE '' END) +  
				(CASE WHEN ISNULL(@CONTACT_CREDIT_AssetRemark,'') <> '' THEN N'資產情況: ' + ISNULL(@CONTACT_CREDIT_AssetRemark,'') + '\n' ELSE '' END) +  
				(CASE WHEN ISNULL(@CONTACT_CREDIT_NextFollowDate,'') <> '' THEN N'下次需跟進日期: ' + ISNULL(@CONTACT_CREDIT_NextFollowDate,'') + '\n' ELSE '' END) +  --FORMAT(NextFollowDate, 'yyyy-MM-dd')
				N'跟進人: ' + ISNULL(@CONTACT_CREDIT_Follower,'') + 
				''

			END
			ELSE IF @pProcessCode = 'GAMING_PIT' 
			BEGIN --GAMING_PIT
				SET @sRecSource = 'SUNERP'
				SET @sRefTable = 'PitTran'
				--SET @sRefRID = @pRefRowID
				SET @sActivityType = 'GAMING'
				SET @sSubType = 'GAMING'
				SET @sRecordState = 'I'

				--SELECT pt.RowID, ptr.PitDate, MAX(ptr.CrtTimestamp) AS CrtTimestamp
				--INTO #tmpPitDate
				--FROM dbo.PitTranSMS AS pts
				--INNER JOIN dbo.PitTran AS pt ON pts.PitTranRID = pt.RowID
				--INNER JOIN dbo.PitTranRoll AS ptr ON ptr.PitTranRID = pt.RowID
				--WHERE pts.RowID = @pRefRowID
				--GROUP BY pt.RowID, ptr.PitDate
				--ORDER BY ptr.PitDate

				SELECT pt.RowID, STRING_AGG(md.wCName + ' - ' + mt.wName + ' - ' + mu.wCName + N'(主)', CHAR(10)) AS Follower
				INTO #tmpFollower
				FROM dbo.PitTranSMS AS pts
				INNER JOIN dbo.PitTran AS pt ON pts.PitTranRID = pt.RowID
				INNER JOIN RollsMary.dbo.mAgentFollow AS af ON af.wAgentCodeIn = pt.AgentCodeIn AND af.wStatus = 'A' AND af.wYearMth = ''
				INNER JOIN RollsMary.dbo.mDepartment AS md ON md.RowID = af.wDeptRid AND md.wCode IN ('DEVELOP','HOUSEKEEPER') AND md.wActive = 'A'
				INNER JOIN RollsMary.dbo.mTeam AS mt ON mt.RowID = af.wTeamRid AND mt.wStatus = af.wStatus AND mt.wYearMth = af.wYearMth
				INNER JOIN RollsMary.dbo.mAgentFollowDtl AS afd ON afd.wAgentFollowRid = af.wOrgRID AND afd.wStatus = af.wStatus AND afd.wYearMth = af.wYearMth AND afd.wIsMainInCharge = 'Y'
				INNER JOIN RollsMary.dbo.mUsr AS mu ON mu.RowID = afd.wUsrRid
				WHERE pts.RowID = @pRefRowID
				GROUP BY pt.RowID

				--DECLARE @cuRowID BIGINT, @cuPitDate DATE, @cuCrtTimestamp AS DATETIME2(7)

				--DECLARE cuPitTranRoll CURSOR FORWARD_ONLY
				--FOR
				--SELECT 
				--	tpd.RowID, tpd.PitDate, tpd.CrtTimestamp
				--FROM #tmpPitDate tpd

				--OPEN cuPitTranRoll

				--FETCH NEXT
				--FROM cuPitTranRoll
				--INTO @cuRowID, @cuPitDate, @cuCrtTimestamp

				--WHILE (@@FETCH_STATUS = 0)
				--BEGIN

					--IF (SELECT COUNT(1) FROM dbo.PitTranRoll AS ptr WHERE ptr.PitTranRID = @cuRowID) = 0 BEGIN
					--	SET @sRecordState = 'D'
					--END
					/*
					***Title***
					入場｜銀河

					***SUBTITLE***
					本場身份: 代理{AgentType}\n 
					上下數: 20.00HKD{WinLossAmt}\n
					轉碼數:20.00HKD{RollingAmt}

					***REMARK***
					暱稱: 倫哥(戶主){AgentName}\n  
					本場身份: 代理{AgentType}\n 
					系統身份: 二線代理{SysAgentType}\n 
					級別: 尊盈-太陽{AccountType}\n 
					客人名稱: 先生{CustName}\n 
					本金: 1,666.20M HKD{CapitalStr}{CurrCode}\n 
					離台數: 贖1,659.04M HKD{LeaveStr}{CurrCode}\n 
					上下數: 客下6.96萬 HKD {WinLossAmt}{CurrCode}\n
					轉碼數: 20.00HKD{RollingAmt}{CurrCode}\n
					開始時間: 2019-11-17 20:46 UTC+8{StartDateTime}\n
					離台時間: 2019-11-17 20:46 UTC+8{EndDateTime}\n
					經手人: 26010011{UpdByID}\n 
					跟進組別\人員:貴賓服務及客戶關係發展部 - 澳門X - 陳大文(主){Follower}
					*/
					DECLARE @GAMING_BACCARAT_CheckStatus NVARCHAR(10),
							@GAMING_BACCARAT_CompName NVARCHAR(100),
							@GAMING_BACCARAT_MaxPitDate DATE

					SELECT @sRefRID = pt.RowID, @GAMING_BACCARAT_MaxPitDate = MAX(ptr.PitDate),@sUpdDt = pts.UpdDT
					FROM dbo.PitTranSMS AS pts
					INNER JOIN dbo.PitTran AS pt ON pts.PitTranRID = pt.RowID
					INNER JOIN dbo.PitTranRoll AS ptr ON pt.RowID = ptr.PitTranRID
					WHERE pts.RowID = @pRefRowID
					GROUP BY pt.RowID,pts.UpdDT

					SELECT @sStartDate = pt.PitDate, 
						--@GAMING_BACCARAT_CheckStatus = (CASE WHEN pt.CheckOutPitDate = pt.PitDate AND pt.PitDate = ptr.PitDate THEN N'當日離場'
						--									WHEN pt.PitDate = ptr.PitDate THEN N'入場'
						--									WHEN pt.CheckOutPitDate = ptr.PitDate THEN N'離場' 
						--									ELSE N'在場' END), 
						--@sShowStatus = (CASE WHEN pt.CheckOutPitDate = ptr.PitDate AND pt.PitDate = ptr.PitDate THEN 'CHECKOUT'
						--									WHEN pt.PitDate = ptr.PitDate THEN 'CHECKIN'
						--									WHEN pt.CheckOutPitDate = ptr.PitDate THEN 'CHECKOUT' 
						--									ELSE 'INPROGRESS' END), 
						@GAMING_BACCARAT_CheckStatus = (CASE WHEN pt.CheckOutPitDate IS NULL AND pt.PitDate = @GAMING_BACCARAT_MaxPitDate THEN N'入場'
															WHEN pt.CheckOutPitDate IS NULL AND pt.PitDate <> @GAMING_BACCARAT_MaxPitDate THEN N'在場'
															WHEN pt.CheckOutPitDate IS NOT NULL AND pt.PitDate = pt.CheckOutPitDate THEN N'當日離場'
															ELSE N'離場' END),
						@sShowStatus = (CASE WHEN pt.CheckOutPitDate IS NULL AND pt.PitDate = @GAMING_BACCARAT_MaxPitDate THEN 'CHECKIN'
															WHEN pt.CheckOutPitDate IS NULL AND pt.PitDate <> @GAMING_BACCARAT_MaxPitDate THEN 'INPROGRESS'
															WHEN pt.CheckOutPitDate IS NOT NULL AND pt.PitDate = pt.CheckOutPitDate THEN 'CHECKOUT'
															ELSE 'CHECKOUT' END),
						@GAMING_BACCARAT_CompName = mc.wCName
					FROM dbo.PitTran AS pt
					INNER JOIN RollsMary.dbo.mCompany AS mc ON mc.wCompNo = pt.CompNo
					WHERE pt.RowID = @sRefRID

					IF (SELECT COUNT(1) FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID /*AND aa.StartDate = @sStartDate*/) > 0
					BEGIN 
						--SET @sRecordState = 'U'
						SELECT @sRowID = aa.RowID FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID --AND aa.StartDate = @sStartDate
						INSERT INTO #tmpAgentActivity
						(
						    RowID,
						    CrtTimestamp,
						    AgentCodeIn,
						    RefTable,
						    RefRID,
						    RecSource,
						    ActivityType,
						    SubType,
						    Title,
						    SubTitle,
						    Remark,
						    StartDate,
						    EndDate,
						    StartTimestamp,
						    EndTimestamp,
						    UpdDt,
						    RecStatus,
						    ShowStatus,
							LastUpdDt,
						    RecordState
						)
						VALUES
						(   @sRowID,             -- RowID - bigint
						    SYSDATETIME(), -- CrtTimestamp - datetime2(7)
						    '',            -- AgentCodeIn - varchar(14)
						    '',            -- RefTable - varchar(50)
						    0,             -- RefRID - bigint
						    '',            -- RecSource - varchar(50)
						    '',            -- ActivityType - varchar(20)
						    '',            -- SubType - varchar(20)
						    N'',           -- Title - nvarchar(100)
						    N'',           -- SubTitle - nvarchar(200)
						    N'',           -- Remark - nvarchar(4000)
						    GETDATE(),     -- StartDate - date
						    GETDATE(),     -- EndDate - date
						    SYSDATETIME(), -- StartTimestamp - datetime2(7)
						    SYSDATETIME(), -- EndTimestamp - datetime2(7)
						    SYSDATETIME(), -- UpdDt - datetime2(7)
						    '',            -- RecStatus - varchar(20)
						    '',            -- ShowStatus - varchar(20)
							SYSDATETIME(),
						    'D'             -- RecordState - char(1)
					    )
					END

					DECLARE 
							@GAMING_BACCARAT_AgentNickName NVARCHAR(100),
							@GAMING_BACCARAT_AgentType NVARCHAR(100),
							@GAMING_BACCARAT_SysAgentType NVARCHAR(100),
							@GAMING_BACCARAT_AccountType NVARCHAR(100),
							@GAMING_BACCARAT_CustName NVARCHAR(100),
							@GAMING_BACCARAT_CapitalStr NVARCHAR(1000),
							@GAMING_BACCARAT_CurrCode NVARCHAR(100),
							@GAMING_BACCARAT_WinLossAmt NVARCHAR(100),
							@GAMING_BACCARAT_RollingAmt NVARCHAR(100),
							@GAMING_BACCARAT_LeaveStr NVARCHAR(1000),
							@GAMING_BACCARAT_StartDateTime NVARCHAR(100),
							@GAMING_BACCARAT_EndDateTime NVARCHAR(100),
							@GAMING_BACCARAT_UpdByID NVARCHAR(100),
							@GAMING_BACCARAT_Follower NVARCHAR(100),
							@GAMING_BACCARAT_CheckOutPitDate NVARCHAR(100)
					
					;WITH cteCapitalStr AS (
						SELECT pt.RowID, STRING_AGG(FORMAT(ROUND(ptc.Amt / 10000,2,1),'0.##') + lui.Title, ' + ') AS CapitalStr, SUM(ptc.Amt / 10000) AS CapitalAmt
						FROM dbo.PitTran AS pt
						INNER JOIN dbo.PitTranCapital AS ptc ON ptc.PitTranRID = pt.RowID AND ptc.RecType = 'CAPITAL' AND ptc.RecStatus = 'A' AND ptc.IsAddCapital = 'Y'
						INNER JOIN dbo.LookUpItem AS lui ON ptc.AmtType = lui.RecCode AND lui.RecType = 'PIT_CAPITAL_TYPE'
						WHERE pt.RowID = @sRefRID
						GROUP BY pt.RowID
					), cteLeaveStr AS (
						SELECT pt.RowID, STRING_AGG(ISNULL(lui2.Title,'') + FORMAT(ROUND(ptc.Amt / 10000,2,1),'0.##') + lui.Title, ' + ') AS LeaveStr, SUM(ptc.Amt / 10000) AS LeaveAmt
						FROM dbo.PitTran AS pt
						INNER JOIN dbo.PitTranCapital AS ptc ON ptc.PitTranRID = pt.RowID AND ptc.RecType = 'LEAVE' AND ptc.RecStatus = 'A'
						INNER JOIN dbo.LookUpItem AS lui ON ptc.AmtType = lui.RecCode AND lui.RecType = 'PIT_LEAVE_TYPE'
						LEFT JOIN dbo.LookUpItem AS lui2 ON ptc.LeaveAction = lui2.RecCode AND lui2.RecType = 'PIT_LEAVE_ACTION'
						WHERE pt.RowID = @sRefRID
						GROUP BY pt.RowID
					)
					SELECT 
						@sAgentCodeIn = pt.AgentCodeIn,
						@sRecStatus = pt.RecStatus,
						@sStartDate = pt.PitDate,
						@sStartTimestamp = pt.CheckInDT,
						@sEndDate = pt.CheckOutPitDate,
						@sEndTimestamp = pt.CheckOutDT,
						--@sUpdDt = pt.UpdDT,
						@sCrtTimestamp = pt.CrtTimestamp,
						@GAMING_BACCARAT_AgentNickName = ma.wNickName,
						@GAMING_BACCARAT_AgentType = (CASE WHEN pt.AgentType = 'AGENT' THEN N'代理' ELSE N'玩家' END),
						@GAMING_BACCARAT_SysAgentType = '',
						@GAMING_BACCARAT_AccountType = mlu.wTitle,
						@GAMING_BACCARAT_CustName = ptc.CustName,
						@GAMING_BACCARAT_CapitalStr = ISNULL(ccs.CapitalStr, ''),
						@GAMING_BACCARAT_CurrCode = pt.CurrCode,
						@GAMING_BACCARAT_WinLossAmt = (CASE WHEN  cls.LeaveAmt - ccs.CapitalAmt > 0 THEN N'客上 ' + FORMAT(ROUND(cls.LeaveAmt - ccs.CapitalAmt,2,1),'0.##') 
																						WHEN cls.LeaveAmt - ccs.CapitalAmt < 0 THEN N'客下 ' + FORMAT(ROUND((cls.LeaveAmt - ccs.CapitalAmt) * -1,2,1),'0.##') 
																						ELSE N'和 0' END),
						@GAMING_BACCARAT_RollingAmt = FORMAT(ROUND(ptr.Rolling / 10000,2,1),'0.##'),
						@GAMING_BACCARAT_LeaveStr = ISNULL(cls.LeaveStr,''),
						@GAMING_BACCARAT_StartDateTime = FORMAT(pt.CheckInDT, 'yyyy-MM-dd HH:mm'),-- + 'UTC+8',
						@GAMING_BACCARAT_EndDateTime = FORMAT(pt.CheckOutDT, 'yyyy-MM-dd HH:mm'),-- + 'UTC+8',
						@GAMING_BACCARAT_CheckOutPitDate = FORMAT(pt.CheckOutPitDate, 'yyyy-MM-dd'),
						@GAMING_BACCARAT_UpdByID = mu.wUsrId,
						@GAMING_BACCARAT_Follower = ISNULL(cf.Follower,'')
					FROM dbo.PitTran AS pt
					INNER JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = pt.AgentCodeIn
					LEFT JOIN dbo.PitTranCust AS ptc ON ptc.PitTranRID = pt.RowID AND ptc.IsCust = 'Y'
					LEFT JOIN RollsMary.dbo.mLookUp AS mlu ON mlu.wType = 'AGENT_ACCT_TYPE' AND mlu.wCode = ma.wAccountType
					LEFT JOIN RollsMary.dbo.mUsr AS mu ON mu.RowID = pt.UpdBy
					LEFT JOIN dbo.PitTranRoll AS ptr ON ptr.PitTranRID = pt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
					LEFT JOIN cteCapitalStr AS ccs ON ccs.RowID = pt.RowID
					LEFT JOIN cteLeaveStr AS cls ON cls.RowID = pt.RowID
					LEFT JOIN #tmpFollower AS cf ON cf.RowID = pt.RowID
					WHERE pt.RowID = @sRefRID

					SELECT @GAMING_BACCARAT_SysAgentType = mlu.wTitle
					FROM Rollsmary.dbo.fnGetAgentIdentity(@sAgentCodeIn) AS ai
					LEFT JOIN Rollsmary.dbo.mLookUp AS mlu ON mlu.wType = 'AGENTIDENTITY' AND mlu.wCode = ai.wAgentIdentity

					SET @sTitle = @GAMING_BACCARAT_CompName + ' | ' + @GAMING_BACCARAT_CheckStatus

					SET @sSubTitle = 
					N'本場身份: ' + ISNULL(@GAMING_BACCARAT_AgentType,'') + --'\n' + 
					--(CASE WHEN ISNULL(@GAMING_BACCARAT_CheckOutPitDate,'') <> '' THEN N'上下數: ' + ISNULL(@GAMING_BACCARAT_WinLossAmt,'') + N'萬 ' + ISNULL(@GAMING_BACCARAT_CurrCode,'') + '\n' ELSE '' END) + 
					--(CASE WHEN ISNULL(@GAMING_BACCARAT_CheckOutPitDate,'') <> '' THEN N'轉碼數: ' + ISNULL(@GAMING_BACCARAT_RollingAmt,'')  + N'萬 ' + ISNULL(@GAMING_BACCARAT_CurrCode,'') ELSE '' END) + 
					''

					SET @sRemark = 
					N'暱稱: ' + ISNULL(@GAMING_BACCARAT_AgentNickName,'') + '\n' + 
					N'本場身份: ' + ISNULL(@GAMING_BACCARAT_AgentType,'') + '\n' + 
					N'系統身份: ' + ISNULL(@GAMING_BACCARAT_SysAgentType,'') + '\n' +  
					N'級別: ' + ISNULL(@GAMING_BACCARAT_AccountType,'') + '\n' + 
					N'客人名稱: ' + ISNULL(@GAMING_BACCARAT_CustName,'') + '\n' + 
					N'本金: ' + ISNULL(@GAMING_BACCARAT_CapitalStr,'') + ' ' + ISNULL(@GAMING_BACCARAT_CurrCode,'') + '\n' +  
					(CASE WHEN ISNULL(@GAMING_BACCARAT_CheckOutPitDate,'') <> '' THEN N'離台數: ' + ISNULL(@GAMING_BACCARAT_LeaveStr,'') + ' ' + ISNULL(@GAMING_BACCARAT_CurrCode,'') + '\n' ELSE '' END) +  
					(CASE WHEN ISNULL(@GAMING_BACCARAT_CheckOutPitDate,'') <> '' THEN N'上下數: ' + ISNULL(@GAMING_BACCARAT_WinLossAmt,'') + N'萬 ' + ISNULL(@GAMING_BACCARAT_CurrCode,'') + '\n' ELSE '' END) + 
					(CASE WHEN ISNULL(@GAMING_BACCARAT_CheckOutPitDate,'') <> '' THEN N'轉碼數: ' + ISNULL(@GAMING_BACCARAT_RollingAmt,'') + N'萬 ' + ISNULL(@GAMING_BACCARAT_CurrCode,'') + '\n' ELSE '' END) + 
					N'開始時間: ' +  ISNULL(@GAMING_BACCARAT_StartDateTime,'') + '\n' + 
					(CASE WHEN ISNULL(@GAMING_BACCARAT_CheckOutPitDate,'') <> '' THEN N'離台時間: ' +  ISNULL(@GAMING_BACCARAT_EndDateTime,'') + '\n' ELSE '' END) + 
					N'經手人: ' +  ISNULL(@GAMING_BACCARAT_UpdByID,'') + '\n' +  
					(CASE WHEN ISNULL(@GAMING_BACCARAT_Follower,'') <> '' THEN N'跟進組別\人員: ' +  ISNULL(@GAMING_BACCARAT_Follower,'') ELSE '' END) +
					''

					INSERT INTO #tmpAgentActivity
					(
					    RowID,
					    CrtTimestamp,
					    AgentCodeIn,
					    RefTable,
					    RefRID,
					    RecSource,
					    ActivityType,
					    SubType,
					    Title,
					    SubTitle,
					    Remark,
					    StartDate,
					    EndDate,
					    StartTimestamp,
					    EndTimestamp,
					    UpdDt,
					    RecStatus,
					    ShowStatus,
						LastUpdDt,
					    RecordState
					)
					VALUES
					(   
						0,
					    @sCrtTimestamp,
					    @sAgentCodeIn,
					    @sRefTable,
					    @sRefRID,
					    @sRecSource,
					    @sActivityType,
					    @sSubType,
					    @sTitle,
					    @sSubTitle,
					    @sRemark,
					    @sStartDate,
					    @sEndDate,
					    @sStartTimestamp,
					    @sEndTimestamp,
					    @sUpdDt,
					    @sRecStatus,
					    @sShowStatus,
						@sLastUpdDt,
					    'I'
					 )

				--	fetch next from cuPitTranRoll into @cuRowID, @cuPitDate, @cuCrtTimestamp
				--END

				--CLOSE cuPitTranRoll

				--DEALLOCATE cuPitTranRoll
			END
			ELSE IF @pProcessCode = 'GAMING_POKER' 
			BEGIN --GAMING_POKER
				SET @sRecSource = 'SUNERP'
				SET @sRefTable = 'PokerAgentRoll'
				SET @sRefRID = @pRefRowID
				SET @sActivityType = 'GAMING'
				SET @sSubType = 'POKER'
				SET @sRecordState = 'I'

				--IF (SELECT COUNT(1) FROM dbo.PokerTranAgentRoll AS ptar WHERE ptar.RowID = @pRefRowID) = 0 BEGIN
				--	SET @sRecordState = 'D'
				--END

				/*
				***Title***
				入場｜銀河
				{RecStatus} | {CompName}

				***SUBTITLE***
				本場身份: 代理{AgentType}\n  
				上下數: 20.00HKD{WinLossAmt}{CurrCode}\n

				***REMARK***
				客人名稱: 譚迪倫{CustName}\n
				本場身份: 代理{AgentType}\n
				系統級別: 尊盈-太陽{AccountType}
				本金: 20.00C{CapitalStr}{CurrCode}\n 
				上下數: 20.00HKD{WinLossAmt}{CurrCode}\n
				離台數: 客下6.98萬 HKD{LeaveStr}{CurrCode}\n
				開場時間: 2019/11/12 08:00:00{StartDateTime}\n
				離台時間: 2019/11/11 08:00:00 {EndDateTime}n
				跟進人: 黃小貴{Follower}

				*/
				DECLARE @GAMING_POKER_CheckStatus NVARCHAR(10),
						@GAMING_POKER_CompName NVARCHAR(100)
				
				;WITH ctePokerDate AS (
					SELECT par.RowID, MIN(pt.PokerDate) AS MinPokerDate, MIN(ptar2.StartDT) AS MinStartDT,  MAX(pt.PokerDate) AS MaxPokerDate, MAX(ptar2.EndDT) AS MaxEndDT
					FROM dbo.PokerTranAgentRoll AS ptar
					INNER JOIN dbo.PokerAgentRoll AS par ON ptar.PokerAgentRollRID = par.RowID
					INNER JOIN dbo.PokerTranAgentRoll AS ptar2 ON par.RowID = ptar2.PokerAgentRollRID
					INNER JOIN dbo.PokerTran AS pt ON ptar2.PokerTranRID = pt.RowID
					WHERE ptar.RowID = @pRefRowID
					GROUP BY par.RowID
				), cteMaxPokerTranAgentRoll AS (
					SELECT ptar.RowID AS MaxPokerTranAgentRollRID
					FROM ctePokerDate cpd
					INNER JOIN dbo.PokerTranAgentRoll AS ptar ON ptar.PokerAgentRollRID = cpd.RowID
					INNER JOIN dbo.PokerTran AS pt ON pt.PokerDate = cpd.MaxPokerDate AND ptar.PokerTranRID = pt.RowID
				)
				SELECT @sRefRID = ptar.PokerAgentRollRID, @pRefRowID = mptar.MaxPokerTranAgentRollRID, @sStartDate = cpd.MinPokerDate, @sEndDate = cpd.MaxPokerDate, @sStartTimestamp = cpd.MinStartDT, @sEndTimestamp = cpd.MaxEndDT,
					@GAMING_POKER_CheckStatus = (CASE WHEN cpd.MinPokerDate = pt.PokerDate AND pt.PokerDate = cpd.MaxPokerDate AND ptar.RecStatus = 'T' THEN N'當日離場'
														WHEN cpd.MinPokerDate = pt.PokerDate THEN N'入場'
														WHEN cpd.MaxPokerDate = pt.PokerDate AND ptar.RecStatus = 'T' THEN N'離場' 
														ELSE N'在場' END), 
					@sShowStatus = (CASE WHEN cpd.MinPokerDate = pt.PokerDate AND pt.PokerDate = cpd.MaxPokerDate AND ptar.RecStatus = 'T' THEN 'CHECKOUT'
														WHEN cpd.MinPokerDate = pt.PokerDate THEN 'CHECKIN'
														WHEN cpd.MaxPokerDate = pt.PokerDate AND ptar.RecStatus = 'T' THEN 'CHECKOUT' 
														ELSE 'INPROGRESS' END), 
					@GAMING_POKER_CompName = mc.wCName
				FROM cteMaxPokerTranAgentRoll mptar
				INNER JOIN dbo.PokerTranAgentRoll AS ptar ON ptar.RowID = mptar.MaxPokerTranAgentRollRID
				INNER JOIN dbo.PokerTran AS pt ON pt.RowID = ptar.PokerTranRID
				INNER JOIN ctePokerDate AS cpd ON cpd.RowID = ptar.PokerAgentRollRID
				INNER JOIN RollsMary.dbo.mCompany AS mc ON mc.wCompNo = pt.CompNo

				IF (SELECT COUNT(1) FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID) > 0
				BEGIN 
					--SET @sRecordState = 'U'
					SELECT @sRowID = aa.RowID FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID
					INSERT INTO #tmpAgentActivity
					(
					    RowID,
					    CrtTimestamp,
					    AgentCodeIn,
					    RefTable,
					    RefRID,
					    RecSource,
					    ActivityType,
					    SubType,
					    Title,
					    SubTitle,
					    Remark,
					    StartDate,
					    EndDate,
					    StartTimestamp,
					    EndTimestamp,
					    UpdDt,
					    RecStatus,
					    ShowStatus,
						LastUpdDt,
					    RecordState
					)
					VALUES
					(   @sRowID,             -- RowID - bigint
					    SYSDATETIME(), -- CrtTimestamp - datetime2(7)
					    '',            -- AgentCodeIn - varchar(14)
					    '',            -- RefTable - varchar(50)
					    0,             -- RefRID - bigint
					    '',            -- RecSource - varchar(50)
					    '',            -- ActivityType - varchar(20)
					    '',            -- SubType - varchar(20)
					    N'',           -- Title - nvarchar(100)
					    N'',           -- SubTitle - nvarchar(200)
					    N'',           -- Remark - nvarchar(4000)
					    GETDATE(),     -- StartDate - date
					    GETDATE(),     -- EndDate - date
					    SYSDATETIME(), -- StartTimestamp - datetime2(7)
					    SYSDATETIME(), -- EndTimestamp - datetime2(7)
					    SYSDATETIME(), -- UpdDt - datetime2(7)
					    '',            -- RecStatus - varchar(20)
					    '',            -- ShowStatus - varchar(20)
						SYSDATETIME(),
					    'D'             -- RecordState - char(1)
					    )
				END

				DECLARE @GAMING_POKER_CustName NVARCHAR(100),
						@GAMING_POKER_AgentType NVARCHAR(100),
						@GAMING_POKER_AccountType NVARCHAR(100),
						@GAMING_POKER_CapitalStr NVARCHAR(1000),
						@GAMING_POKER_CurrCode NVARCHAR(100),
						@GAMING_POKER_WinLossAmt NVARCHAR(100),
						@GAMING_POKER_LeaveStr NVARCHAR(1000),
						@GAMING_POKER_StartDateTime NVARCHAR(100),
						@GAMING_POKER_EndDateTime NVARCHAR(100),
						@GAMING_POKER_Follower NVARCHAR(100)

				;WITH cteFollower AS (
					SELECT ptar.RowID, STRING_AGG(md.wCName + ' - ' + mt.wName + ' - ' + mu.wCName + N'(主)', CHAR(10)) AS Follower
					FROM dbo.PokerTranAgentRoll AS ptar
					INNER JOIN RollsMary.dbo.mAgentFollow AS af ON af.wAgentCodeIn = ptar.AgentCodeIn AND af.wStatus = 'A' AND af.wYearMth = ''
					INNER JOIN RollsMary.dbo.mDepartment AS md ON md.RowID = af.wDeptRid AND md.wCode IN ('DEVELOP','HOUSEKEEPER') AND md.wActive = 'A'
					INNER JOIN RollsMary.dbo.mTeam AS mt ON mt.RowID = af.wTeamRid AND mt.wStatus = af.wStatus AND mt.wYearMth = af.wYearMth
					INNER JOIN RollsMary.dbo.mAgentFollowDtl AS afd ON afd.wAgentFollowRid = af.wOrgRID AND afd.wStatus = af.wStatus AND afd.wYearMth = af.wYearMth AND afd.wIsMainInCharge = 'Y'
					INNER JOIN RollsMary.dbo.mUsr AS mu ON mu.RowID = afd.wUsrRid
					WHERE ptar.RowID = @pRefRowID
					GROUP BY ptar.RowID
				), cteCapitalStr AS (
					SELECT ptar.RowID, STRING_AGG(FORMAT(ROUND(parc.Amt / 10000,2,1),'0.##') + lui.Title, ' + ') AS CapitalStr
					FROM dbo.PokerTranAgentRoll AS ptar
					INNER JOIN dbo.PokerAgentRollCapital AS parc ON parc.PokerTranAgentRollRID = ptar.RowID AND parc.RecType = 'CAPITAL' AND parc.RecStatus = 'A' AND parc.IsAddCapital = 'Y'
					INNER JOIN dbo.LookUpItem AS lui ON parc.AmtType = lui.RecCode AND lui.RecType = 'POKER_CAPITAL_TYPE'
					WHERE ptar.RowID = @pRefRowID
					GROUP BY ptar.RowID
				), cteLeaveStr AS (
					SELECT ptar.RowID, STRING_AGG(lui2.Title + FORMAT(ROUND(parc.Amt / 10000,2,1),'0.##') + lui.Title, ' + ') AS LeaveStr
					FROM dbo.PokerTranAgentRoll AS ptar
					INNER JOIN dbo.PokerAgentRollCapital AS parc ON parc.PokerTranAgentRollRID = ptar.RowID AND parc.RecType = 'LEAVE' AND parc.RecStatus = 'A'
					INNER JOIN dbo.LookUpItem AS lui ON parc.AmtType = lui.RecCode AND lui.RecType = 'POKER_LEAVE_TYPE'
					LEFT JOIN dbo.LookUpItem AS lui2 ON parc.LeaveAction = lui2.RecCode AND lui2.RecType = 'POKER_LEAVE_ACTION'
					WHERE ptar.RowID = @pRefRowID AND ptar.RecStatus = 'T'
					GROUP BY ptar.RowID
				)
				SELECT 
					@sAgentCodeIn = ptar.AgentCodeIn,
					@sRecStatus = ptar.RecStatus,
					--@sStartDate = ptar.StartDT,
					--@sStartTimestamp = ptar.StartDT,
					--@sEndDate = ptar.EndDT,
					--@sEndTimestamp = ptar.EndDT,
					@sUpdDt = ptar.UpdDT,
					@sCrtTimestamp = ptar.CrtTimestamp,
					@GAMING_POKER_CustName = ptar.CustCName,
					@GAMING_POKER_AgentType = (CASE WHEN ptar.PlayType = 'AGENT' THEN N'代理' ELSE N'玩家' END),
					@GAMING_POKER_AccountType = mlu.wTitle,
					@GAMING_POKER_CapitalStr = ISNULL(ccs.CapitalStr,''),
					@GAMING_POKER_CurrCode = pt.CurrCode,
					@GAMING_POKER_WinLossAmt = (CASE WHEN ptar.WinLossAmt > 0 THEN N'客上 ' + FORMAT(ROUND(ptar.WinLossAmt / 10000,2,1),'0.##')
																						WHEN ptar.WinLossAmt < 0 THEN N'客下 ' + FORMAT(ROUND(ptar.WinLossAmt / 10000 * -1,2,1),'0.##') 
																						ELSE N'和 0' END),
					@GAMING_POKER_LeaveStr = ISNULL(cls.LeaveStr,''),
					@GAMING_POKER_StartDateTime = FORMAT(ptar.StartDT, 'yyyy-MM-dd HH:mm'),
					@GAMING_POKER_EndDateTime = FORMAT(ptar.EndDT, 'yyyy-MM-dd HH:mm'),
					@GAMING_POKER_Follower = ISNULL(cf.Follower,'')
				FROM dbo.PokerTranAgentRoll AS ptar
				INNER JOIN dbo.PokerTran AS pt ON pt.RowID = ptar.PokerTranRID
				INNER JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = ptar.AgentCodeIn
				INNER JOIN RollsMary.dbo.mCompany AS mc ON mc.wCompNo = pt.CompNo
				LEFT JOIN RollsMary.dbo.mLookUp AS mlu ON mlu.wType = 'AGENT_ACCT_TYPE' AND mlu.wCode = ma.wAccountType
				LEFT JOIN cteFollower AS cf ON cf.RowID = ptar.RowID
				LEFT JOIN cteCapitalStr AS ccs ON ccs.RowID = ptar.RowID
				LEFT JOIN cteLeaveStr AS cls ON cls.RowID = ptar.RowID
				WHERE ptar.RowID = @pRefRowID

				SET @sTitle = @GAMING_POKER_CompName + ' | ' + @GAMING_POKER_CheckStatus

				SET @sSubTitle = 
				N'本場身份: ' + @GAMING_POKER_AgentType +--'\n' +  
				--(CASE WHEN ISNULL(@GAMING_POKER_EndDateTime,'') <> '' THEN N'上下數: ' + @GAMING_POKER_WinLossAmt + @GAMING_POKER_CurrCode ELSE '' END) +
				''

				SET @sRemark = 
				N'客人名稱: ' + @GAMING_POKER_CustName +'\n' +  
				N'本場身份: ' + @GAMING_POKER_AgentType +'\n' +  
				N'系統級別: ' + @GAMING_POKER_AccountType +'\n' +  
				N'本金: ' + @GAMING_POKER_CapitalStr + @GAMING_POKER_CurrCode +'\n' +  
				(CASE WHEN ISNULL(@GAMING_POKER_EndDateTime,'') <> '' THEN N'上下數: ' + @GAMING_POKER_WinLossAmt + @GAMING_POKER_CurrCode +'\n' ELSE '' END) +  
				(CASE WHEN ISNULL(@GAMING_POKER_EndDateTime,'') <> '' THEN N'離台數: ' + @GAMING_POKER_LeaveStr + @GAMING_POKER_CurrCode +'\n' ELSE '' END) +  
				N'開場時間: ' + @GAMING_POKER_StartDateTime +'\n' +  
				(CASE WHEN ISNULL(@GAMING_POKER_EndDateTime,'') <> '' THEN N'離台時間: ' + @GAMING_POKER_EndDateTime ELSE '' END) +
				''
			END
			ELSE IF @pProcessCode = 'COMPLAINT_COMPLAINT' 
			BEGIN --COMPLAINT_COMPLAINT
				SET @sRefTable = 'eComplaint'
				SET @sRefRID = @pRefRowID
				SET @sActivityType = 'COMPLAIN'
				SET @sSubType = 'COMPLAINT'
				SET @sRecStatus='A'
				SET @sRecordState = 'I'
				SET @sRecSource = 'CRM'

				IF (SELECT COUNT(1) FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID) > 0
				BEGIN 
					--SET @sRecordState = 'U'
					SELECT @sRowID = aa.RowID FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID
					INSERT INTO #tmpAgentActivity
						(
						    RowID,
						    CrtTimestamp,
						    AgentCodeIn,
						    RefTable,
						    RefRID,
						    RecSource,
						    ActivityType,
						    SubType,
						    Title,
						    SubTitle,
						    Remark,
						    StartDate,
						    EndDate,
						    StartTimestamp,
						    EndTimestamp,
						    UpdDt,
						    RecStatus,
						    ShowStatus,
							LastUpdDt,
						    RecordState
						)
						VALUES
						(   @sRowID,             -- RowID - bigint
						    SYSDATETIME(), -- CrtTimestamp - datetime2(7)
						    '',            -- AgentCodeIn - varchar(14)
						    '',            -- RefTable - varchar(50)
						    0,             -- RefRID - bigint
						    '',            -- RecSource - varchar(50)
						    '',            -- ActivityType - varchar(20)
						    '',            -- SubType - varchar(20)
						    N'',           -- Title - nvarchar(100)
						    N'',           -- SubTitle - nvarchar(200)
						    N'',           -- Remark - nvarchar(4000)
						    GETDATE(),     -- StartDate - date
						    GETDATE(),     -- EndDate - date
						    SYSDATETIME(), -- StartTimestamp - datetime2(7)
						    SYSDATETIME(), -- EndTimestamp - datetime2(7)
						    SYSDATETIME(), -- UpdDt - datetime2(7)
						    '',            -- RecStatus - varchar(20)
						    '',            -- ShowStatus - varchar(20)
							SYSDATETIME(),
						    'D'             -- RecordState - char(1)
					    )
				END


					DECLARE	@sCOMPLAINT_COMPLAINT_ComplainLocation NVARCHAR(100),
								@sCOMPLAINT_COMPLAINT_wIntroduction NVARCHAR(100),
								@sCOMPLAINT_COMPLAINT_Type NVARCHAR(100),
								@sCOMPLAINT_COMPLAINT_RefNo NVARCHAR(100),
								@sCOMPLAINT_COMPLAINT_Content NVARCHAR(2000),
								@sCOMPLAINT_COMPLAINT_ComplainDeptCd NVARCHAR(100),
								@sCOMPLAINT_COMPLAINT_ComplainByName NVARCHAR(100),
								@sCOMPLAINT_COMPLAINT_FollowDeptCd NVARCHAR(100),
								
								@sCOMPLAINT_COMPLAINT_FollowByCName NVARCHAR(100),
								@sCOMPLAINT_COMPLAINT_FollowContent NVARCHAR(max),
								@sCOMPLAINT_COMPLAINT_CrtDt NVARCHAR(100),		
								@sCOMPLAINT_COMPLAINT_DealDt NVARCHAR(100)

			 ;WITH cteComplaintFollow AS(
				SELECT ROW_NUMBER() OVER(ORDER BY ecf.wCrtDt asc) AS RowNum,
						ecf.RowID,							
						   ecf.wComplaintRid,
                           ecf.wTranDt,
                           ecf.wFollowBy,
                           ecf.wFollowDeptCd,
                           ecf.wContent,
                           ecf.wSolveDt,
                           ecf.wSolveContent,
                           ecf.wPreventContent,
                           ecf.wStatus,
                           ecf.wCrtDt,
                           ecf.wCrtBy,
                           ecf.wUpdDt,
                           ecf.wUpdBy,
						  ISNULL(followby.wCName,'') AS followbyCName,
						  ISNULL(ed.wCName,'') AS  FollowDeptName
					 FROM  crm.dbo.eComplaint ec 
					 INNER JOIN crm.dbo.eComplaintFollow ecf	 ON ecf.wComplaintRid=ec.RowID 			
					 LEFT JOIN RollsMary.dbo.mUsr followby ON followby.RowID = ecf.wFollowBy
					 LEFT JOIN RollsMary.dbo.mDepartment ed ON ed.wCode=ecf.wFollowDeptCd  AND ed.wUserLineGrp=''						
					 WHERE ec.RowID=@pRefRowID				
				),cteFollowUser AS (
				SELECT ec.RowID	,STRING_AGG(N'跟進#'	+cast (ecf.RowNum AS NVARCHAR(10)) +'\n'
																		+N'跟進部門: '+  ecf.FollowDeptName +'\n'
																		+N'跟進人: '+ecf.followbyCName +'\n'
																		+N'跟進內容: '+ ecf.wContent +'\n'	
																		+N'解決內容: '+ecf.wSolveContent+'\n'
																,CHAR(10)+CHAR(10)) AS ComplaintRemark
									FROM  crm.dbo.eComplaint ec 
									INNER JOIN cteComplaintFollow ecf ON ecf.wComplaintRid=ec.RowID 
									LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID=ecf.wFollowBy								
									WHERE ec.RowID=@pRefRowID
									GROUP BY ec.RowID							
				)
				SELECT  @sCOMPLAINT_COMPLAINT_ComplainLocation=ec.wComplainLocation,--投訴地點
						@sCOMPLAINT_COMPLAINT_wIntroduction=ec.wIntroduction,--簡介
						@sCOMPLAINT_COMPLAINT_Type=ml.wTitle,--類型
						@sCOMPLAINT_COMPLAINT_RefNo=ec.wRefNo,--編號
						@sCOMPLAINT_COMPLAINT_Content=ec.wContent,--內容
						@sCOMPLAINT_COMPLAINT_ComplainDeptCd=ec.wComplainDeptCd,--投訴部門
						@sCOMPLAINT_COMPLAINT_ComplainByName=mu.wCName,--投訴員工			
					--	@sCOMPLAINT_COMPLAINT_FollowDeptCd=ctefu.wFollowDeptCd,--跟進部門					
					--	@sCOMPLAINT_COMPLAINT_FollowByCName=ctefu.wFollowByName,--跟進人
						@sCOMPLAINT_COMPLAINT_FollowContent=ctefu.ComplaintRemark,--跟進內容
						@sCOMPLAINT_COMPLAINT_CrtDt=FORMAT( ec.wCrtDt, 'yyyy-MM-dd'),--createDateTime
						@sCOMPLAINT_COMPLAINT_DealDt=FORMAT( ec.wDealDt, 'yyyy-MM-dd') ,--completeDateTime
						@sAgentCodeIn = ec.wAgentCodeIn,
						@sStartDate = ec.wTranDt,
						@sStartTimestamp = ec.wTranDt,
						@sEndDate = ec.wDealDt,
						@sEndTimestamp =ec.wDealDt,
						@sUpdDt = ec.wUpdDt,
						@sCrtTimestamp = ec.wCrtDt,
						@sRecStatus = ec.wStatus,
						@sShowStatus = (CASE WHEN ec.wComplaintStatus IN ('UNTREATED') THEN 'PLANNING'
												WHEN ec.wComplaintStatus IN ('PROGRESS') THEN 'INPROGRESS'
												WHEN ec.wComplaintStatus IN ('CANCEL') THEN 'CANCEL'
												ELSE 'CLOSED' END)
				FROM crm.dbo.eComplaint ec 
				LEFT JOIN crm.dbo.mLookUp ml ON  ec.wType=ml.wCode AND  ml.wType='COMPLAINT_CATEGORY'  AND ml.wLangCd=@sLangCd
				LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID=ec.wComplainBy
				LEFT JOIN cteFollowUser ctefu ON ctefu.RowID = ec.RowID
				WHERE ec.RowID=@pRefRowID

			
				SET @sTitle=N'投訴｜'+ISNULL(@sCOMPLAINT_COMPLAINT_ComplainLocation,'')
				
				SET @sSubTitle=N'簡介: '+ISNULL(@sCOMPLAINT_COMPLAINT_wIntroduction,'')+'\n'+
								N'類型: '+ISNULL(@sCOMPLAINT_COMPLAINT_Type,'')+'\n'+
								N'跟進編號: '+ISNULL(@sCOMPLAINT_COMPLAINT_RefNo,'')

				
				SET @sRemark=N'內容: '+ISNULL(@sCOMPLAINT_COMPLAINT_Content,'')+'\n'+
							 N'投訴部門: '+ISNULL(@sCOMPLAINT_COMPLAINT_ComplainDeptCd,'')+'\n'+
							 N'投訴員工: '+ISNULL(@sCOMPLAINT_COMPLAINT_ComplainByName,'')+'\n'+							
							 N'建立日期: '+ISNULL(@sCOMPLAINT_COMPLAINT_CrtDt,'')+'\n'+
							 N'完成日期: '+ISNULL(@sCOMPLAINT_COMPLAINT_DealDt,'')+ 
							 CASE WHEN ISNULL(@sCOMPLAINT_COMPLAINT_FollowContent,'')='' THEN ''
							 ELSE
							 '\n'+
							 '\n'+
							 ISNULL(@sCOMPLAINT_COMPLAINT_FollowContent,'') END
	   	  				/*
				***Title***				
				--	投訴｜{投訴地點}	
			
				***SUBTITLE***		
				--簡介: {簡介}\n類型: {類型}\n跟進編號: {編號}	
					

				***REMARK***
				--內容: {內容}\n投訴部門: {投訴部門}\n投訴員工: {投訴員工}\n跟進部門: {跟進部門}\n跟進人: {跟進人}\n跟進內容: {跟進內容}\n建立日期: {createDateTime}\n完成日期:  {completeDateTime}	
							
				*/
			END
			ELSE IF @pProcessCode = 'COMPLAINT_ADVICE' 
			BEGIN --COMPLAINT_ADVICE
			
				SET @sRefTable = 'eAdvice'
				SET @sRefRID = @pRefRowID
				SET @sActivityType = 'COMPLAIN'
				SET @sRecStatus='A'
				SET @sRecordState = 'I'
				SET @sRecSource = 'CRM'

				IF (SELECT COUNT(1) FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID) > 0
				BEGIN 
					--SET @sRecordState = 'U'
					SELECT @sRowID = aa.RowID FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID
					INSERT INTO #tmpAgentActivity
						(
						    RowID,
						    CrtTimestamp,
						    AgentCodeIn,
						    RefTable,
						    RefRID,
						    RecSource,
						    ActivityType,
						    SubType,
						    Title,
						    SubTitle,
						    Remark,
						    StartDate,
						    EndDate,
						    StartTimestamp,
						    EndTimestamp,
						    UpdDt,
						    RecStatus,
						    ShowStatus,
							LastUpdDt,
						    RecordState
						)
						VALUES
						(   @sRowID,             -- RowID - bigint
						    SYSDATETIME(), -- CrtTimestamp - datetime2(7)
						    '',            -- AgentCodeIn - varchar(14)
						    '',            -- RefTable - varchar(50)
						    0,             -- RefRID - bigint
						    '',            -- RecSource - varchar(50)
						    '',            -- ActivityType - varchar(20)
						    '',            -- SubType - varchar(20)
						    N'',           -- Title - nvarchar(100)
						    N'',           -- SubTitle - nvarchar(200)
						    N'',           -- Remark - nvarchar(4000)
						    GETDATE(),     -- StartDate - date
						    GETDATE(),     -- EndDate - date
						    SYSDATETIME(), -- StartTimestamp - datetime2(7)
						    SYSDATETIME(), -- EndTimestamp - datetime2(7)
						    SYSDATETIME(), -- UpdDt - datetime2(7)
						    '',            -- RecStatus - varchar(20)
						    '',            -- ShowStatus - varchar(20)
							SYSDATETIME(),
						    'D'             -- RecordState - char(1)
					    )
				END
				DECLARE	@sCOMPLAINT_ADVICE_ReceivedDeptCd NVARCHAR(100),
						@sCOMPLAINT_ADVICE_Aim NVARCHAR(100),
						@sCOMPLAINT_ADVICE_SubType NVARCHAR(100),
						@sCOMPLAINT_ADVICE_RefNo NVARCHAR(100),
						@sCOMPLAINT_ADVICE_Content NVARCHAR(2000),
						@sCOMPLAINT_ADVICE_ReceivedByCName NVARCHAR(100),
						@sCOMPLAINT_ADVICE_FollowByCName NVARCHAR(100),
						@sCOMPLAINT_ADVICE_FollowContent NVARCHAR(max),
						@sCOMPLAINT_ADVICE_CrtDt NVARCHAR(100),		
						@sCOMPLAINT_ADVICE_DealDt NVARCHAR(100),						
						@sCOMPLAINT_ADVICE_wType VARCHAR(30)						


			

				;WITH cteTaskSheet AS(
						SELECT	ROW_NUMBER() OVER(ORDER BY ets.wCrtDt asc) AS RowNum,
								ets.RowID,
								ets.wCompNo,
								ets.wCounterRid,
								ets.wDeptCd,
								ets.wDate,
								ets.wTaskType,
								ets.wSubTaskType,
								ets.wIsInhouse,
								ets.wContent,
								ets.wRemark,
								ets.wRelateAgentCodeIn,
								ets.wRelatedType,
								ets.wRelatedRid,
								ets.wHasDoc,
								ets.wTaskSheetStatus,
								ets.wStatus,
								ets.wCrtDt,
								ets.wCrtBy,
								ets.wUpdDt,
								ets.wUpdBy,
								ets.wFollowUpDt,
								ets.wFollowUpBy,
								ets.wUsrRid,
								ISNULL(followby.wCName,'') AS followbyCName
						FROM   crm.dbo.eAdvice ea
						INNER JOIN  crm.dbo.eTaskSheet ets  ON ets.wRelatedRid=ea.RowID AND ets.wRelatedType='eAdvice'
						LEFT JOIN RollsMary.dbo.mUsr followby ON followby.RowID = ea.wFollowBy
						WHERE ea.RowID=@pRefRowID
						
				),cteFollowContent AS (
				SELECT ea.RowID		,STRING_AGG(N'跟進#'	+cast (ets.RowNum AS NVARCHAR(10)) +'\n'																		
																		+N'跟進人: '+ets.followbyCName +'\n'
																		+N'跟進內容: '+ ets.wContent +'\n'									
																,CHAR(10)+CHAR(10)) AS AdviceRemark
									FROM   crm.dbo.eAdvice ea
									INNER JOIN cteTaskSheet ets  ON ets.wRelatedRid=ea.RowID AND ets.wRelatedType='eAdvice'								
									WHERE ea.RowID=@pRefRowID
									GROUP BY ea.RowID							
				)
				 SELECT @sCOMPLAINT_ADVICE_ReceivedDeptCd=ed.wCName,--收集部門		
						@sCOMPLAINT_ADVICE_Aim=ea.wAim,--主旨
						@sCOMPLAINT_ADVICE_SubType=ml.wTitle, --副類型
						@sCOMPLAINT_ADVICE_RefNo=ea.wRefNo,--編號
						@sCOMPLAINT_ADVICE_Content=ea.wContent,--內容
						@sCOMPLAINT_ADVICE_ReceivedByCName=mu.wCName ,--收集員工(姓名)
						@sCOMPLAINT_ADVICE_FollowByCName=followby.wCName,--跟進人
						@sCOMPLAINT_ADVICE_FollowContent=ctefc.AdviceRemark , --跟進內容
						@sCOMPLAINT_ADVICE_CrtDt=FORMAT( ea.wCrtDt, 'yyyy-MM-dd') ,--createDateTime
						@sCOMPLAINT_ADVICE_DealDt=FORMAT( ea.wDealDt, 'yyyy-MM-dd') ,--completeDateTime
						@sCOMPLAINT_ADVICE_wType= ea.wType,
						@sSubType = (CASE WHEN  ea.wType='01' THEN 'ADVICE'
										  WHEN  ea.wType='02' THEN 'REQUEST' END),
                                            
						@sAgentCodeIn = ea.wAgentCodeIn,
						@sStartDate = ea.wDate,
						@sStartTimestamp = ea.wCrtDt,
						@sEndDate = ea.wDealDt,
						@sEndTimestamp =ea.wDealDt,
						@sUpdDt = ea.wUpdDt,
						@sCrtTimestamp = ea.wCrtDt,
						@sRecStatus = ea.wStatus,
						@sShowStatus = (CASE WHEN ea.wAdviceStatus IN ('OPEN') THEN 'PLANNING'
												WHEN ea.wAdviceStatus IN ('INPROGRESS') THEN 'INPROGRESS'
												WHEN ea.wAdviceStatus IN ('CANCEL') THEN 'CANCEL'
												ELSE 'CLOSED' END)				
				FROM  crm.dbo.eAdvice ea
				LEFT JOIN  crm.dbo.mLookUp ml ON ml.wCode =ea.wSubType AND  ml.wType='ADVICE_SUB_TYPE'  AND  ml.wLangCd=@sLangCd
				LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID=ea.wReceivedBy
				LEFT JOIN RollsMary.dbo.mUsr followby ON followby.RowID = ea.wFollowBy
				LEFT JOIN cteFollowContent ctefc ON ctefc.RowID=ea.RowID
				LEFT JOIN RollsMary.dbo.mDepartment ed ON ed.wCode=ea.wReceivedDeptCd AND ed.wUserLineGrp=''	
				where   -- 意見
					     ea.RowID=@pRefRowID 
                         

			IF (@sCOMPLAINT_ADVICE_wType='01') BEGIN
				SET @sTitle = N'意見｜'+ISNULL(@sCOMPLAINT_ADVICE_ReceivedDeptCd	,'')
			END ELSE IF ( @sCOMPLAINT_ADVICE_wType='02' ) BEGIN
				SET @sTitle = N'需求｜'+ISNULL(@sCOMPLAINT_ADVICE_ReceivedDeptCd		,'')
			END
            
                 
				SET @sSubTitle= N'主旨: '+ISNULL(@sCOMPLAINT_ADVICE_Aim	,'')+'\n'+
								N'類型: '+ISNULL(@sCOMPLAINT_ADVICE_SubType	,'')+'\n'+
								N'跟進編號: '+ISNULL(@sCOMPLAINT_ADVICE_RefNo	,'')

				SET @sRemark= N'內容: '+ISNULL(@sCOMPLAINT_ADVICE_Content	,'')+'\n'+
						      N'收集部門: '+ISNULL(@sCOMPLAINT_ADVICE_ReceivedDeptCd	,'') + '\n' +
							  N'收集員工: '+ISNULL(@sCOMPLAINT_ADVICE_ReceivedByCName	,'')+'\n'+							 
							  N'建立日期: '+ISNULL(@sCOMPLAINT_ADVICE_CrtDt	,'')+'\n'+
							  N'完成日期: '+ISNULL(@sCOMPLAINT_ADVICE_DealDt	,'')+
							  CASE WHEN ISNULL(@sCOMPLAINT_ADVICE_FollowContent,'')='' THEN
                              '' ELSE 
							  '\n'+
							  '\n'+
							  ISNULL(@sCOMPLAINT_ADVICE_FollowContent,'')
							  END
                              
							  
							  
							  							   

				/*
				***Title***

				***SUBTITLE***

				***REMARK***

				*/
				/*
			END
			ELSE IF @pProcessCode = 'COMPLAINT_REQUEST' 
			BEGIN --COMPLAINT_REQUEST
				SET @sRefTable = 'eAdvice'
				SET @sRefRID = @pRefRowID
				SET @sActivityType = 'COMPLAINT'
				SET @sSubType = 'REQUEST'
				SET @sRecStatus='A'
				SET @sRecordState = 'I'
				SET @sRecSource = 'CRM'

				IF (SELECT COUNT(1) FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID) > 0
				BEGIN 
					SET @sRecordState = 'U'
					SELECT @sRowID = aa.RowID FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID
				END


				DECLARE	@sCOMPLAINT_REQUEST_ReceivedDeptCd NVARCHAR(100),
						@sCOMPLAINT_REQUEST_Aim NVARCHAR(100),
						@sCOMPLAINT_REQUEST_SubType NVARCHAR(100),
						@sCOMPLAINT_REQUEST_RefNo NVARCHAR(100),
						@sCOMPLAINT_REQUEST_Content NVARCHAR(100),
						@sCOMPLAINT_REQUEST_ReceivedByCName NVARCHAR(100),
						@sCOMPLAINT_REQUEST_FollowByCName NVARCHAR(100),
						@sCOMPLAINT_REQUEST_FollowContent NVARCHAR(4000),
						@sCOMPLAINT_REQUEST_CrtDt NVARCHAR(100),		
						@sCOMPLAINT_REQUEST_DealDt NVARCHAR(100)


				 ;WITH cteFollowContent AS (
					SELECT TOP 1 ea.RowID,ets.wContent 
					FROM   crm.dbo.eAdvice ea
					INNER JOIN  crm.dbo.eTaskSheet ets  ON ets.wRelatedRid=ea.RowID AND ets.wRelatedType='eAdvice'
				)
				SELECT @sCOMPLAINT_REQUEST_ReceivedDeptCd=ea.wReceivedDeptCd,--收集部門		
						@sCOMPLAINT_REQUEST_Aim=ea.wAim,--主旨
						@sCOMPLAINT_REQUEST_SubType=ml.wTitle, --副類型
						@sCOMPLAINT_REQUEST_RefNo=ea.wRefNo,--編號
						@sCOMPLAINT_REQUEST_Content=ea.wContent,--內容
						@sCOMPLAINT_REQUEST_ReceivedByCName=mu.wCName ,--收集員工(姓名)
						@sCOMPLAINT_REQUEST_FollowByCName=followby.wCName,--跟進人
						@sCOMPLAINT_REQUEST_FollowContent=ctefc.wContent , --跟進內容
						@sCOMPLAINT_REQUEST_CrtDt=ea.wCrtDt,--createDateTime
						@sCOMPLAINT_REQUEST_DealDt=ea.wDealDt,--completeDateTime
						@sAgentCodeIn = ea.wAgentCodeIn,
						@sStartDate = ea.wDate,
						@sStartTimestamp = ea.wCrtDt,
						@sEndDate = ea.wDealDt,
						@sEndTimestamp =ea.wDealDt,
						@sUpdDt = ea.wUpdDt,
						@sCrtTimestamp = ea.wCrtDt,
						@sRecStatus = ea.wStatus,
						@sShowStatus = (CASE WHEN ea.wAdviceStatus IN ('OPEN') THEN 'PLANNING'
												WHEN ea.wAdviceStatus IN ('INPROGRESS') THEN 'INPROGRESS'
												ELSE 'CLOSED' END)
				FROM  crm.dbo.eAdvice ea
				LEFT JOIN  crm.dbo.mLookUp ml ON ml.wCode =ea.wSubType AND  ml.wType='ADVICE_SUB_TYPE'  AND  ml.wLangCd=@sLangCd
				LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID=ea.wReceivedBy
				LEFT JOIN RollsMary.dbo.mUsr followby ON followby.RowID = ea.wFollowBy
				LEFT JOIN cteFollowContent ctefc ON ctefc.RowID=ea.RowID
				where  ea.wType = '02'-- 需求
					    AND ea.RowID=@pRefRowID

						
				SET @sTitle = N'需求｜'+@sCOMPLAINT_REQUEST_ReceivedDeptCd	
				
				SET @sSubTitle= N'主旨: '+@sCOMPLAINT_REQUEST_Aim+'\n'+
								N'類型: '+@sCOMPLAINT_REQUEST_SubType+'\n'+
								N'跟進編號: '+@sCOMPLAINT_REQUEST_RefNo

				SET @sRemark= '內容: '+@sCOMPLAINT_REQUEST_Content+'\n'+
							  '收集員工: '+@sCOMPLAINT_REQUEST_ReceivedByCName+'\n'+
							  '跟進人: '+@sCOMPLAINT_REQUEST_FollowByCName+'\n'+
							  '跟進內容: '+@sCOMPLAINT_REQUEST_FollowContent+'\n'+
							  '建立日期: '+@sCOMPLAINT_REQUEST_CrtDt+'\n'+
							  '完成日期: '+@sCOMPLAINT_REQUEST_DealDt

				--	需求｜{收集部門}	
				--主旨: {主旨}\n類型: {副類型}\n跟進編號: {編號}
				--內容: {內容}\n收集員工: {收集員工(姓名)}\n跟進人: {跟進人}\n跟進內容: {跟進內容}\n建立日期: {createDateTime}\n完成日期: {completeDateTime}	
				*/
				
			END
			ELSE IF @pProcessCode = 'BOOKING_LIMO' 
			BEGIN --BOOKING_LIMO
			
				SET @sRecSource = 'RollsMary'
				SET @sRefTable = 'eLimoOrder'
				SET @sRefRID = @pRefRowID
				SET @sActivityType = 'BOOKING'
				SET @sSubType = 'LIMO'
				SET @sRecordState = 'I'

				IF (SELECT COUNT(1) FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID) > 0
				BEGIN 
					SELECT @sRowID = aa.RowID FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID
					INSERT INTO #tmpAgentActivity
						(
						    RowID,
						    CrtTimestamp,
						    AgentCodeIn,
						    RefTable,
						    RefRID,
						    RecSource,
						    ActivityType,
						    SubType,
						    Title,
						    SubTitle,
						    Remark,
						    StartDate,
						    EndDate,
						    StartTimestamp,
						    EndTimestamp,
						    UpdDt,
						    RecStatus,
						    ShowStatus,
							LastUpdDt,
						    RecordState
						)
						VALUES
						(   @sRowID,             -- RowID - bigint
						    SYSDATETIME(), -- CrtTimestamp - datetime2(7)
						    '',            -- AgentCodeIn - varchar(14)
						    '',            -- RefTable - varchar(50)
						    0,             -- RefRID - bigint
						    '',            -- RecSource - varchar(50)
						    '',            -- ActivityType - varchar(20)
						    '',            -- SubType - varchar(20)
						    N'',           -- Title - nvarchar(100)
						    N'',           -- SubTitle - nvarchar(200)
						    N'',           -- Remark - nvarchar(4000)
						    GETDATE(),     -- StartDate - date
						    GETDATE(),     -- EndDate - date
						    SYSDATETIME(), -- StartTimestamp - datetime2(7)
						    SYSDATETIME(), -- EndTimestamp - datetime2(7)
						    SYSDATETIME(), -- UpdDt - datetime2(7)
						    '',            -- RecStatus - varchar(20)
						    '',            -- ShowStatus - varchar(20)
							SYSDATETIME(),
						    'D'             -- RecordState - char(1)
					    )
				END

				;WITH cteRemark AS (	
						SELECT elo.RowID,     
							   IIF(ISNULL(t.zhTw,'') = '',elod.wCheckpointTitle,t.zhTw)  AS wCheckpointTitle,--elod.wCheckpointTitle,
							   elod.wArrivedSeqNo
						FROM  RollsMary.dbo.eLimoOrder elo
						INNER JOIN RollsMary.dbo.eLimoOrderDtl elod ON elod.wLimoOrderRid = elo.RowID
						LEFT JOIN limoDb.limo.[Checkpoint] AS c ON c.checkpointTitle = elod.wCheckpointTitle
						LEFT JOIN limoDb.limo.Translation AS t ON t.translateId = c.translateNameId
						WHERE elo.RowID=@sRefRID
				),cteLimoRoute AS (	
						SELECT e.RowID, e.wArrivedSeqNo,wCheckpointTitle, CONVERT(NVARCHAR(500), e.wCheckpointTitle) AS wRoute
						FROM cteRemark AS e
						WHERE e.wArrivedSeqNo=1
						UNION ALL
						---- Recursive member definition
						SELECT e.RowID, e.wArrivedSeqNo, lr.wCheckpointTitle, CONVERT(NVARCHAR(500),CONCAT(lr.wRoute,' > ',e.wCheckpointTitle)) AS wRoute
						FROM cteRemark AS e
						INNER JOIN cteLimoRoute AS lr ON e.RowID=lr.RowID AND e.wArrivedSeqNo=lr.wArrivedSeqNo + 1
				),cteLimoRouteUpdate as (
						SELECT rn.wRowID AS RowID, 1 as wArrivedSeqNo,rn.wCheckpointTitle, rn.wRoute 
						FROM
							(SELECT (ROW_NUMBER() OVER (PARTITION BY e.RowID ORDER BY e.wArrivedSeqNo DESC)) AS wRowNum, e.ROWID as wRowID,e.wCheckpointTitle,e.wRoute
							 from cteLimoRoute e) AS rn
						WHERE rn.wRowNum=1
				)	
					SELECT	elo.RowID,
							elo.wAgentCodeIn,
							elo.wStartDate,
							elo.wEndDate,
							elo.wCreateDateTime,
							elo.wUpdDt,
							elo.wStatus,
							dt.zhTw AS RegionLstStr,
							 elo.wServiceTime AS ServiceTime,
							 elru.wRoute AS Route,
							 elo.wPassengerLst AS  PassengerLst,
							 elo.wNumPassengers AS NumPassengers,
							 elo.wStartDate AS StartDate,
							 elo.wEndDate AS EndDate,
							 mu.username AS UpdatedByName,
							 od.actualPaidTotal AS actualPaidTotal,						   
							 mlpm.wTitle AS paymentMethod,
							 od.remarks AS remarks,
							 od.fxCd AS fxCd
					INTO #tmpBOOKING_LIMO
					FROM RollsMary.dbo.eLimoOrder elo
					INNER JOIN limoDb.limo.[Order] AS od ON elo.wOrderID=od.orderId
					LEFT JOIN cteLimoRouteUpdate elru ON elru.RowID=elo.RowID
					LEFT JOIN limoDb.limo.[User] AS mu ON elo.wUpdBy = mu.userId
					LEFT JOIN crm.dbo.mLookUp mlpm ON mlpm.wCode=od.paymentMethod AND mlpm.wLangCd=@sLangCd AND mlpm.wType='PAYMENT_TYPE'
					LEFT JOIN limoDb.limo.Domain AS d ON d.domainName = elo.wDomainCd
					LEFT JOIN limoDb.limo.Translation AS dt ON dt.translateId = d.translateNameId
					WHERE elo.RowID=@sRefRID

				
				DECLARE @sBOOKING_LIMO_RowID BIGINT,
						@sBOOKING_LIMO_ServiceTime   NVARCHAR(100),
						@sBOOKING_LIMO_RegionLstStr NVARCHAR(200),			
						@sBOOKING_LIMO_Route NVARCHAR(max),
						@sBOOKING_LIMO_PassengerLst NVARCHAR(200),
						@sBOOKING_LIMO_NumPassengers NVARCHAR(100),
						@sBOOKING_LIMO_StartDate   NVARCHAR(100),
						@sBOOKING_LIMO_EndDate  NVARCHAR(100),
						@sBOOKING_LIMO_UpdatedByName nvarchar(40),
						@sBOOKING_LIMO_actualPaidTotal NVARCHAR(100),
						@sBOOKING_LIMO_paymentMethod nvarchar(200),
						@sBOOKING_LIMO_remarks nvarchar(500),
						@sBOOKING_LIMO_fxCd VARCHAR(3)

				SELECT 
					@sBOOKING_LIMO_RowID = tmp.RowID,
					@sBOOKING_LIMO_ServiceTime = FORMAT(tmp.ServiceTime, 'yyyy-MM-dd HH:mm'),
					@sBOOKING_LIMO_RegionLstStr = tmp.RegionLstStr,
					@sBOOKING_LIMO_Route = tmp.Route,
					@sBOOKING_LIMO_PassengerLst = tmp.PassengerLst,
					@sBOOKING_LIMO_NumPassengers = tmp.NumPassengers,
					@sBOOKING_LIMO_StartDate = FORMAT( tmp.StartDate, 'yyyy-MM-dd'),
					@sBOOKING_LIMO_EndDate =FORMAT( tmp.EndDate, 'yyyy-MM-dd'), 
					@sBOOKING_LIMO_UpdatedByName = tmp.UpdatedByName,
					@sBOOKING_LIMO_actualPaidTotal = FORMAT(ROUND(tmp.actualPaidTotal,2,1),'0.##'),
					@sBOOKING_LIMO_paymentMethod = tmp.paymentMethod,
					@sBOOKING_LIMO_remarks = tmp.remarks,
					@sBOOKING_LIMO_fxCd = tmp.fxCd,
					@sAgentCodeIn = tmp.wAgentCodeIn,
					@sStartDate = tmp.wStartDate,
					@sStartTimestamp = tmp.wStartDate,
					@sEndDate = tmp.wEndDate,
					@sEndTimestamp = tmp.wEndDate,
					@sUpdDt = tmp.wUpdDt,
					@sCrtTimestamp = tmp.wCreateDateTime,
					@sRecStatus = tmp.wStatus,
					@sShowStatus = (CASE WHEN tmp.wStatus IN ('NEW','SCHEDULED') THEN 'PLANNING'
											WHEN tmp.wStatus IN ('PROCESSING','STARTED') THEN 'INPROGRESS'
											WHEN tmp.wStatus IN ('CANCELLED') THEN 'CANCEL'
											ELSE 'CLOSED' END)
				FROM #tmpBOOKING_LIMO AS tmp;


				SET @sTitle = N'車務｜'+ ISNULL(@sBOOKING_LIMO_RegionLstStr,'')

				SET @sSubTitle=N'時間: ' + ISNULL(@sBOOKING_LIMO_ServiceTime,'') + '\n'  +
								N'內容: ' + ISNULL(@sBOOKING_LIMO_Route,'') + '\n' +
								N'客人: ' + ISNULL(@sBOOKING_LIMO_PassengerLst,'') +  N' 人數: ' + ISNULL( @sBOOKING_LIMO_NumPassengers,'');


				SET @sRemark =N'付款方式: '+ISNULL(@sBOOKING_LIMO_paymentMethod,'')+'\n'+
							  N'總價錢: '+ISNULL(@sBOOKING_LIMO_actualPaidTotal,'')+@sBOOKING_LIMO_fxCd+'\n'+
							  N'備註: '+ISNULL(@sBOOKING_LIMO_remarks,'')+'\n'+
							  N'跟進同事: '+ISNULL(@sBOOKING_LIMO_UpdatedByName,'')+'\n'+
							  N'建立日期: '+ISNULL(@sBOOKING_LIMO_StartDate,'')+'\n'+
							  N'完成日期: '+ISNULL(@sBOOKING_LIMO_EndDate,'');
					  			
				
				/*
				地區 wRegionLstStr
				CASE WHEN (elo.wDomainCd = 'BDMACAU') THEN N'MFM' 
						 WHEN (elo.wDomainCd = 'CSDEPT') THEN N'MFM' 
						 WHEN (elo.wDomainCd = 'MACAU') THEN N'MFM' 
						 WHEN (elo.wDomainCd = 'MANILA') THEN N'MNL' 
						 WHEN (elo.wDomainCd = 'MDMACAU') THEN N'MFM' 
				 ELSE N'OTHER' END,

				預定日期
				elo.wServiceTime,

				路程
				wRoute

				乘客
				wPassengerLst

				乘客人數
				wNumPassengers

				付款方式
				??
				應收金額
				??
				貨幣
				??
				備註
				??

				經手人
				elo.wUpdBy

				建立日期 :(來電日期)
				elo.wStartDate

				完成日期: 結束日期
				 elo.wEndDate

				*/

				/*

				***Title***
				車務｜{地區}

				***SUBTITLE***
				時間: {預定日期}\n內容: {路程}\n客人: {乘客1}  人數: {乘客人數}

				***REMARK***
				付款方式: {付款方式}\n總價錢: {應收金額}{貨幣}\n備註: {備註}\n跟進同事: {經手人}\n建立日期: {來電日期}\n完成日期: {結束日期}

				*/
			END
			ELSE IF @pProcessCode = 'BOOKING_HOTEL' 
			BEGIN --BOOKING_HOTEL
				SET @sRecSource = 'CRM'
				SET @sRefTable = 'eBookingRoom'
				SET @sRefRID = @pRefRowID
				SET @sActivityType = 'BOOKING'
				SET @sSubType = 'HOTEL'				
				SET @sRecordState = 'I'

				IF (SELECT COUNT(1) FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID) > 0
				BEGIN 
					--SET @sRecordState = 'U'
					SELECT @sRowID = aa.RowID FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID
					INSERT INTO #tmpAgentActivity
						(
						    RowID,
						    CrtTimestamp,
						    AgentCodeIn,
						    RefTable,
						    RefRID,
						    RecSource,
						    ActivityType,
						    SubType,
						    Title,
						    SubTitle,
						    Remark,
						    StartDate,
						    EndDate,
						    StartTimestamp,
						    EndTimestamp,
						    UpdDt,
						    RecStatus,
						    ShowStatus,
							LastUpdDt,
						    RecordState
						)
						VALUES
						(   @sRowID,             -- RowID - bigint
						    SYSDATETIME(), -- CrtTimestamp - datetime2(7)
						    '',            -- AgentCodeIn - varchar(14)
						    '',            -- RefTable - varchar(50)
						    0,             -- RefRID - bigint
						    '',            -- RecSource - varchar(50)
						    '',            -- ActivityType - varchar(20)
						    '',            -- SubType - varchar(20)
						    N'',           -- Title - nvarchar(100)
						    N'',           -- SubTitle - nvarchar(200)
						    N'',           -- Remark - nvarchar(4000)
						    GETDATE(),     -- StartDate - date
						    GETDATE(),     -- EndDate - date
						    SYSDATETIME(), -- StartTimestamp - datetime2(7)
						    SYSDATETIME(), -- EndTimestamp - datetime2(7)
						    SYSDATETIME(), -- UpdDt - datetime2(7)
						    '',            -- RecStatus - varchar(20)
						    '',            -- ShowStatus - varchar(20)
							SYSDATETIME(),
						    'D'             -- RecordState - char(1)
					    )
				END

				;WITH cteHotelResult AS (
					SELECT
						BookingRoomRID = br.RowID,
						wBookingRid = br.wBookingRid,
						wHotelName = h.wName, -- 酒店名稱
						--	wDate = CASE WHEN map.wMap = 2 THEN br.wEndtDate ELSE hci.wBookingDate END, -- 日程
						wStartDateTime = br.wStartDate, -- 開始日期
						wEndDateTime = br.wEndtDate, -- 結束日期
						wCustomer = p.wCName,
						wBookingStatus = br.wBookingStatus,
						wRegion = h.wRegion,
						wReqDeptCodeCRM = ISNULL(dep.wDeptCode_CRM,''),
						wReqUserName = ISNULL(usr.wCName,'')	,
						HotelRoomName = ISNULL(mhr.wName, '')
					FROM CRM.dbo.eBookingRoom AS br
					INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = br.wBookingRid AND br.wStatus = 'A'
					INNER JOIN CRM.dbo.eHotelCheckIn AS hci ON hci.wRoomBookingRid = br.RowID AND hci.wStatus = 'A'
					INNER JOIN CRM.dbo.mHotel AS h ON h.RowID = hci.wHotelRid
					LEFT JOIN CRM.dbo.ePassengerDetails AS pd ON pd.wRoomBookingRid = br.RowID AND pd.wStatus = 'A'
					LEFT JOIN CRM.dbo.mPerson AS p ON p.RowID = pd.wPersonRid
				--	LEFT JOIN (SELECT wMap = 1 UNION SELECT wMap = 2) AS map ON hci.wBookingDate = DATEADD(DAY, -1, br.wEndtDate) -- 最後一天的入住記錄拆分成兩條記錄
					LEFT JOIN RollsMary.dbo.mDepartment AS dep  ON eb.wReqDepartment = dep.wDeptCode_CRM AND  dep.wIsRealDept = 'Y' AND NULLIF(dep.wUserLineGrp, '') IS NULL AND dep.wActive = 'A'
					LEFT JOIN RollsMary.dbo.mUsr AS usr ON usr.RowID = eb.wReqUserRid
					LEFT JOIN CRM.dbo.mHotelRoom mhr ON mhr.RowID = br.wHotelRoomRid
					WHERE --br.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND 
						br.wEndtDate != '0001-01-01'
							AND br.RowID = @pRefRowID
				),cteCustomerName AS (
					SELECT rhr.BookingRoomRID ,		 
					STUFF((SELECT CASE WHEN ISNULL(hr.wCustomer, '') = '' THEN NULL ELSE CONCAT(', ', hr.wCustomer) END
												   FROM (
														SELECT DISTINCT shr.wCustomer -- 篩選重複客戶
														FROM cteHotelResult AS shr
														WHERE shr.wBookingStatus = rhr.wBookingStatus
															AND shr.wHotelName = rhr.wHotelName
														--	AND shr.wDate = rhr.wDate
															AND shr.wStartDateTime = rhr.wStartDateTime
															AND shr.wEndDateTime = rhr.wEndDateTime
															AND shr.wReqDeptCodeCRM = rhr.wReqDeptCodeCRM
															AND shr.wReqUserName = rhr.wReqUserName
												   ) AS hr 
												   FOR XML PATH('')), 1, 2, N'')AS wCustomerRemark,
												   
										N'入住日期: '+ FORMAT(wStartDateTime, 'yyyy-MM-dd')+ ' - '+ FORMAT(wEndDateTime, 'yyyy-MM-dd')+'('+ 
																
																	CAST( (SELECT COUNT(1) FROM (SELECT DISTINCT BookingRoomRID FROM cteHotelResult
																						WHERE wBookingStatus = rhr.wBookingStatus
																							AND wHotelName = rhr.wHotelName
																						--	AND wDate = rhr.wDate
																							AND wStartDateTime = rhr.wStartDateTime
																							AND wEndDateTime = rhr.wEndDateTime
																							AND wReqDeptCodeCRM = rhr.wReqDeptCodeCRM
																							AND wReqUserName = rhr.wReqUserName
																							) sub) AS VARCHAR(10))
											+ N'間 , '+CAST(DATEDIFF(DAY, wStartDateTime, wEndDateTime) AS VARCHAR(10))+ N'晚 )' AS dateRemark,			
																															
													STUFF((SELECT CASE WHEN ISNULL(hr.HotelRoomName, '') = '' THEN NULL ELSE CONCAT(', ', hr.HotelRoomName + 'x1')  END
												   FROM (
														SELECT shr.HotelRoomName,
															   COUNT(shr.BookingRoomRID) AS countValue 
														FROM cteHotelResult AS shr
														WHERE shr.BookingRoomRID = rhr.BookingRoomRID
														GROUP BY shr.HotelRoomName
												   ) AS hr 
												   FOR XML PATH('')), 1, 2, N''
												   )											   
												    AS hotelRemark,
													rhr.wStartDateTime,
													rhr.wEndDateTime
									FROM cteHotelResult AS rhr
									GROUP BY wBookingStatus, wHotelName,  wStartDateTime, wEndDateTime,wReqDeptCodeCRM,wReqUserName,rhr.BookingRoomRID
				)
				SELECT    
					br.RowID ,			
					--ISNULL(hr.wRequestNo, eb.wRefNo) AS RequestNo ,
					eb.wRefNo AS RequestNo,
					br.wTotalAmount AS TotalAmount,--總值
					br.wCashReceiptNo AS CashReceiptNo,--需求單號
					ISNULL(mh.wName, '') AS HotelName ,--酒店名稱 
					ISNULL(mhr.wName, '') AS HotelRoomName ,--房間類型
					br.wStartDate AS StartDate,--入住日期
					br.wEndtDate AS EndtDate,--退房日期
					CASE WHEN @sLangCd = 'en-gb' THEN rqusr.wName ELSE rqusr.wCName END AS ReqUserRidByCName ,--要求同事
					CASE WHEN @sLangCd = 'en-gb' THEN sfusr.wName ELSE sfusr.wCName END AS StaffFollwedRidByCName ,--跟進人			
					eb.wCoordinator AS CustomerRemark,--要求客人			
					ctecn.dateRemark,
					mlpm.wTitle AS PaymentMethod,--付款方式				
					ebh.wQuantity AS Quantity, --數量,
					ebh.wRemark AS Remark,    -- 備註
					br.wCrtDt AS CrtDt ,--建立日期
					br.wEndtDate AS finishDate,--結束日期		
					ctecn.hotelRemark,
					eb.wReqAgentCodeIn AS wAgentCodeIn,
					br.wStartDate AS wStartDateTime,
					br.wEndtDate AS wEndDateTime,
					br.wCrtDt AS wCrtDt,
					br.wUpdDt AS wUpdDt,
					eb.wBookingStatus AS wBookingStatus
				INTO #tmpBOOKING_HOTEL			
				FROM CRM.dbo.eBookingRoom  br
				INNER JOIN CRM.dbo.eBookingHotel ebh ON ebh.RowID = br.wHotelBookingRid
				LEFT JOIN CRM.dbo.eBooking eb ON eb.RowID = ebh.wBookingRid
				LEFT JOIN RollsMary.dbo.mUsr usr ON usr.RowID = br.wUpdBy
				LEFT JOIN CRM.dbo.mHotel mh ON mh.RowID = br.wHotelRid
				LEFT JOIN CRM.dbo.mHotelRoom mhr ON mhr.RowID = br.wHotelRoomRid
				LEFT JOIN CRM.dbo.eHotelRequest hr ON hr.RowID = ebh.wRequestRid
			    LEFT JOIN [RollsMary].[dbo].[mUsr] rqusr ON rqusr.RowID = eb.wReqUserRid
			    LEFT JOIN [RollsMary].[dbo].[mUsr] sfusr ON sfusr.RowID = eb.wStaffFollwedRid
				LEFT JOIN crm.dbo.mLookUp mlpm ON mlpm.wCode=br.wPaymentMethod AND mlpm.wLangCd=@sLangCd AND mlpm.wType='PAYMENT_TYPE_HOTEL'
				LEFT JOIN cteCustomerName ctecn ON ctecn.BookingRoomRID=br.RowID
				WHERE --br.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND 
					br.wEndtDate != '0001-01-01'
				AND br.RowID = @pRefRowID


		
				DECLARE @sBOOKING_HOTEL_RequestNo VARCHAR(30) ,
					@sBOOKING_HOTEL_TotalAmount NVARCHAR(100),
					@sBOOKING_HOTEL_CashReceiptNo NVARCHAR(40),
					@sBOOKING_HOTEL_HotelName NVARCHAR(100),
					@sBOOKING_HOTEL_HotelRoomName NVARCHAR(200),
					@sBOOKING_HOTEL_StartDate VARCHAR(100),
					@sBOOKING_HOTEL_EndtDate VARCHAR(100),
					@sBOOKING_HOTEL_dateRemark NVARCHAR(1000),
					@sBOOKING_HOTEL_ReqUserRidByCName NVARCHAR(40),
					@sBOOKING_HOTEL_StaffFollwedRidByCName NVARCHAR(40),
					@sBOOKING_HOTEL_CustomerRemark NVARCHAR(500),
					@sBOOKING_HOTEL_PaymentMethod NVARCHAR(50),
					@sBOOKING_HOTEL_Quantity NVARCHAR(100) ,
					@sBOOKING_HOTEL_Remark NVARCHAR(500),
					@sBOOKING_HOTEL_CrtDt VARCHAR(100),
					@sBOOKING_HOTEL_finishDate VARCHAR(100),
					@sBOOKING_HOTEL_hotelRemark NVARCHAR(300)



					
				SELECT 
					@sBOOKING_HOTEL_RequestNo=tmp.RequestNo,
					@sBOOKING_HOTEL_TotalAmount=FORMAT(ROUND(tmp.TotalAmount,2,1),'0.##'),
					@sBOOKING_HOTEL_CashReceiptNo=tmp.CashReceiptNo,
				    @sBOOKING_HOTEL_HotelName =tmp.HotelName,
				    @sBOOKING_HOTEL_HotelRoomName =tmp.HotelRoomName,
				    @sBOOKING_HOTEL_StartDate=FORMAT( tmp.StartDate, 'yyyy-MM-dd'), 
				    @sBOOKING_HOTEL_EndtDate=FORMAT( tmp.EndtDate, 'yyyy-MM-dd'),  
					@sBOOKING_HOTEL_dateRemark=tmp.dateRemark,
				    @sBOOKING_HOTEL_ReqUserRidByCName  =tmp.ReqUserRidByCName,
				    @sBOOKING_HOTEL_StaffFollwedRidByCName =tmp.StaffFollwedRidByCName ,
				    @sBOOKING_HOTEL_CustomerRemark =tmp.CustomerRemark,
				    @sBOOKING_HOTEL_PaymentMethod =tmp.PaymentMethod,
				    @sBOOKING_HOTEL_Quantity=tmp.Quantity,
				    @sBOOKING_HOTEL_Remark=tmp.Remark,
				    @sBOOKING_HOTEL_CrtDt=FORMAT( tmp.CrtDt, 'yyyy-MM-dd'),
				    @sBOOKING_HOTEL_finishDate =tmp.finishDate,
					@sBOOKING_HOTEL_hotelRemark=tmp.hotelRemark,
					@sAgentCodeIn = tmp.wAgentCodeIn,
					@sStartDate = tmp.wStartDateTime,
					@sStartTimestamp = tmp.wStartDateTime,
					@sEndDate = tmp.wEndDateTime,
					@sEndTimestamp = tmp.wEndDateTime,
					@sUpdDt = tmp.wUpdDt,
					@sCrtTimestamp = tmp.wCrtDt,
					@sRecStatus = tmp.wBookingStatus,
					@sShowStatus = (CASE WHEN tmp.wBookingStatus IN ('NEW','TP') THEN 'PLANNING'
											WHEN tmp.wBookingStatus IN ('P') THEN 'INPROGRESS'
											WHEN tmp.wBookingStatus IN ('CL') THEN 'CANCEL'
											ELSE 'CLOSED' END)
				FROM #tmpBOOKING_HOTEL AS tmp;
				
				SET @sTitle = N'酒店｜'+ISNULL(@sBOOKING_HOTEL_HotelName,'')

				SET @sSubTitle=N'時間: '+ISNULL(@sBOOKING_HOTEL_dateRemark,'')  + '\n' +
								N'內容: ' +ISNULL(@sBOOKING_HOTEL_HotelRoomName,'')  + ' \n' +
								 N'客人: '+ISNULL(@sBOOKING_HOTEL_CustomerRemark,'')+  N' 數量: '+ISNULL(@sBOOKING_HOTEL_Quantity,'')

				SET @sRemark =N'跟進編號: ' +ISNULL(@sBOOKING_HOTEL_RequestNo,'')+'\n'+
								N'付款方式: '+ISNULL(@sBOOKING_HOTEL_PaymentMethod,'')+ '\n' +
								N'總價錢: '+ISNULL(@sBOOKING_HOTEL_TotalAmount,'')+'\n'+
								N'備註: '+ISNULL(@sBOOKING_HOTEL_Remark,'')+'\n'+
								N'要求同事: '+ISNULL(@sBOOKING_HOTEL_ReqUserRidByCName,'')+'\n'+
								N'跟進同事: '+ISNULL(@sBOOKING_HOTEL_StaffFollwedRidByCName,'')+'\n'+
								N'建立日期: '+ISNULL(@sBOOKING_HOTEL_CrtDt,'') + '\n' +
								N'完成日期: ' +ISNULL(@sBOOKING_HOTEL_finishDate,'')
					  			
			
				/*
				***Title***
				酒店｜{酒店名稱}


				***SUBTITLE***
				時間: {入住日期} – {退房日期}(2間,1晚)\n內容: {房間類型} x1, {房間類型} x1\n客人: {要求客人}  數量: {數量}


				***REMARK***
				跟進編號: {需求單號}\n付款方式: {付款方式}\n總價錢: {總值}\n備註: {備註}\n要求同事: {要求同事}\n跟進同事: {跟進人}\n建立日期: {建立日期}\n完成日期: {結束日期}

				*/
			END
			ELSE IF @pProcessCode = 'BOOKING_TICKET' 
			BEGIN --BOOKING_TICKET
				SET @sRecSource = 'CRM'
				SET @sRefTable = 'eBookingShow'
				SET @sRefRID = @pRefRowID
				SET @sActivityType = 'BOOKING'
				SET @sSubType = 'TICKET'				
				SET @sRecordState = 'I'

				IF (SELECT COUNT(1) FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID) > 0
				BEGIN 
					--SET @sRecordState = 'U'
					SELECT @sRowID = aa.RowID FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID
					INSERT INTO #tmpAgentActivity
						(
						    RowID,
						    CrtTimestamp,
						    AgentCodeIn,
						    RefTable,
						    RefRID,
						    RecSource,
						    ActivityType,
						    SubType,
						    Title,
						    SubTitle,
						    Remark,
						    StartDate,
						    EndDate,
						    StartTimestamp,
						    EndTimestamp,
						    UpdDt,
						    RecStatus,
						    ShowStatus,
							LastUpdDt,
						    RecordState
						)
						VALUES
						(   @sRowID,             -- RowID - bigint
						    SYSDATETIME(), -- CrtTimestamp - datetime2(7)
						    '',            -- AgentCodeIn - varchar(14)
						    '',            -- RefTable - varchar(50)
						    0,             -- RefRID - bigint
						    '',            -- RecSource - varchar(50)
						    '',            -- ActivityType - varchar(20)
						    '',            -- SubType - varchar(20)
						    N'',           -- Title - nvarchar(100)
						    N'',           -- SubTitle - nvarchar(200)
						    N'',           -- Remark - nvarchar(4000)
						    GETDATE(),     -- StartDate - date
						    GETDATE(),     -- EndDate - date
						    SYSDATETIME(), -- StartTimestamp - datetime2(7)
						    SYSDATETIME(), -- EndTimestamp - datetime2(7)
						    SYSDATETIME(), -- UpdDt - datetime2(7)
						    '',            -- RecStatus - varchar(20)
						    '',            -- ShowStatus - varchar(20)
							SYSDATETIME(),
						    'D'             -- RecordState - char(1)
					    )
				END
				
				SELECT  EBS.RowID AS BookingShowRID,
						ebs.wShowDt AS ShowDateTime,
						ms.wName AS ShowName,
						eb.wCoordinator AS Coordinator,
						ebs.wTotalQuantity AS TotalQuantity ,
						eb.wRefNo AS RefNo,
						mlpm.wTitle AS PaymentMethod,
						ebs.wTotalAmt AS TotalAmt,
						ebs.wRemark  AS Remark, 
						ebs.wCrtDt AS CrtDt, 
						eb.wExpDt AS ExpDt,
						(MSC.wCode+ ' - ' +MSC.wName )AS RequestedServiceCounter ,
						mu.wCName AS CreatedByName,
						eb.wReqAgentCodeIn AS wAgentCodeIn,
						ebs.wShowDt AS wShowDt,
						ebs.wCrtDt AS wCrtDt,
						ebs.wUpdDt AS wUpdDt,
						eb.wBookingStatus AS wBookingStatus
				INTO	#tmpBOOKING_TICKET
				FROM crm.dbo.eBookingShow ebs
				INNER JOIN crm.dbo.eBooking eb ON eb.RowID=ebs.wBookingRid
				LEFT JOIN crm.dbo.mServiceCounter MSC ON MSC.RowID = eb.wReqCounterRid
				LEFT JOIN crm.dbo.mShow ms ON ebs.wShowRid=ms.RowID 
				LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID=ebs.wCrtBy
				LEFT JOIN crm.dbo.mLookUp mlpm ON mlpm.wCode=ebs.wPaymentMethod AND mlpm.wLangCd=@sLangCd AND mlpm.wType='PAYMENT_TYPE'
				WHERE ebs.RowID = @pRefRowID

		 		DECLARE @sBOOKING_TICKET_ShowDateTime VARCHAR(30),
						@sBOOKING_TICKET_ShowName NVARCHAR(50),
						@sBOOKING_TICKET_Coordinator NVARCHAR(50),
						@sBOOKING_TICKET_TotalQuantity NVARCHAR(100),
						@sBOOKING_TICKET_RefNo VARCHAR(30),
						@sBOOKING_TICKET_PaymentMethod NVARCHAR(50),
						@sBOOKING_TICKET_TotalAmt VARCHAR(30),
						@sBOOKING_TICKET_Remark NVARCHAR(1000),
						@sBOOKING_TICKET_CrtDt VARCHAR(30),	
						@sBOOKING_TICKET_ExpDt VARCHAR(30),
						@sBOOKING_TICKET_RequestedServiceCounter NVARCHAR(80),
						@sBOOKING_TICKET_CreatedByName	NVARCHAR(30)

				SELECT 
					@sBOOKING_TICKET_ShowDateTime = FORMAT( tmp.ShowDateTime, 'yyyy-MM-dd HH:mm'),  --表演日期/時間
					@sBOOKING_TICKET_ShowName = tmp.ShowName , -- 表演,
					@sBOOKING_TICKET_Coordinator = tmp.Coordinator,--要求客人
					@sBOOKING_TICKET_TotalQuantity = FORMAT(ROUND(tmp.TotalQuantity,2,1),'0.##'),--數量
					@sBOOKING_TICKET_RefNo = tmp.RefNo ,-- 預定編號
					@sBOOKING_TICKET_PaymentMethod = tmp.PaymentMethod ,--付款方式
					@sBOOKING_TICKET_TotalAmt = FORMAT(ROUND(tmp.TotalAmt,2,1),'0.##'),--總值
					@sBOOKING_TICKET_Remark = tmp.Remark,--備註
					@sBOOKING_TICKET_CrtDt =  FORMAT( tmp.CrtDt, 'yyyy-MM-dd'), --建立日期
					@sBOOKING_TICKET_ExpDt = FORMAT( tmp.ExpDt, 'yyyy-MM-dd'),  --完成日期
					@sBOOKING_TICKET_RequestedServiceCounter = tmp.RequestedServiceCounter,  --扣數服務櫃台
					@sBOOKING_TICKET_CreatedByName = tmp.CreatedByName, --經手人
					@sAgentCodeIn = tmp.wAgentCodeIn,
					@sStartDate = tmp.wShowDt,
					@sStartTimestamp = tmp.wShowDt,
					@sEndDate = tmp.wShowDt,
					@sEndTimestamp = tmp.wShowDt,
					@sUpdDt = tmp.wUpdDt,
					@sCrtTimestamp = tmp.wCrtDt,
					@sRecStatus = tmp.wBookingStatus,
					@sShowStatus = (CASE WHEN tmp.wBookingStatus IN ('NEW','TP') THEN 'PLANNING'
											WHEN tmp.wBookingStatus IN ('P') THEN 'INPROGRESS'
											WHEN tmp.wBookingStatus IN ('CL') THEN 'CANCEL'
											ELSE 'CLOSED' END)
				FROM #tmpBOOKING_TICKET AS tmp;
				
				SET @sTitle = N'門票｜'+ISNULL(@sBOOKING_TICKET_RequestedServiceCounter,'')

				SET @sSubTitle=	N'時間: '+ISNULL(@sBOOKING_TICKET_ShowDateTime,'')+'\n'+
								N'內容: '+ISNULL(@sBOOKING_TICKET_ShowName,'')+'\n'+					
								N'客人: '+ISNULL(@sBOOKING_TICKET_Coordinator,'')+ N' 數量: '+ISNULL(@sBOOKING_TICKET_TotalQuantity,'')

				SET @sRemark =  N'跟進編號: '+ISNULL(@sBOOKING_TICKET_RefNo,'')+'\n'+
								N'付款方式: '+ISNULL(@sBOOKING_TICKET_PaymentMethod,'')+'\n'+
								N'總價錢: '+ISNULL(@sBOOKING_TICKET_TotalAmt,'')+'\n'+
								N'備註: '+ISNULL(@sBOOKING_TICKET_Remark,'')+'\n'+
								N'跟進同事: '+ISNULL(@sBOOKING_TICKET_CreatedByName,'')+'\n'+
								N'建立日期: '+ISNULL(@sBOOKING_TICKET_CrtDt,'')+'\n'+
								N'完成日期: '+ISNULL(@sBOOKING_TICKET_ExpDt,'')
				/*
				***Title***
				門票｜{扣數服務櫃台}

				***SUBTITLE***
				時間: {表演日期/時間}\n內容: {表演}\n客人: {要求客人}  數量: {數量}

				***REMARK***
				跟進編號: {預定編號}\n付款方式: {付款方式}\n總價錢: {總值}\n備註: {備註}\n跟進同事: {經手人}\n建立日期: {建立日期}\n完成日期: {完成日期}

				*/
			END
			ELSE IF @pProcessCode = 'BOOKING_RESTAURANT' 
			BEGIN --BOOKING_RESTAURANT
				SET @sRecSource = 'CRM'
				SET @sRefTable = 'eBookingRestaurant'
				SET @sRefRID = @pRefRowID
				SET @sActivityType = 'BOOKING'
				SET @sSubType = 'RESTAURANT'
				SET @sRecordState = 'I'

				IF (SELECT COUNT(1) FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID) > 0
				BEGIN 
					--SET @sRecordState = 'U'
					SELECT @sRowID = aa.RowID FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID
					INSERT INTO #tmpAgentActivity
						(
						    RowID,
						    CrtTimestamp,
						    AgentCodeIn,
						    RefTable,
						    RefRID,
						    RecSource,
						    ActivityType,
						    SubType,
						    Title,
						    SubTitle,
						    Remark,
						    StartDate,
						    EndDate,
						    StartTimestamp,
						    EndTimestamp,
						    UpdDt,
						    RecStatus,
						    ShowStatus,
							LastUpdDt,
						    RecordState
						)
						VALUES
						(   @sRowID,             -- RowID - bigint
						    SYSDATETIME(), -- CrtTimestamp - datetime2(7)
						    '',            -- AgentCodeIn - varchar(14)
						    '',            -- RefTable - varchar(50)
						    0,             -- RefRID - bigint
						    '',            -- RecSource - varchar(50)
						    '',            -- ActivityType - varchar(20)
						    '',            -- SubType - varchar(20)
						    N'',           -- Title - nvarchar(100)
						    N'',           -- SubTitle - nvarchar(200)
						    N'',           -- Remark - nvarchar(4000)
						    GETDATE(),     -- StartDate - date
						    GETDATE(),     -- EndDate - date
						    SYSDATETIME(), -- StartTimestamp - datetime2(7)
						    SYSDATETIME(), -- EndTimestamp - datetime2(7)
						    SYSDATETIME(), -- UpdDt - datetime2(7)
						    '',            -- RecStatus - varchar(20)
						    '',            -- ShowStatus - varchar(20)
							 SYSDATETIME(), 
						    'D'             -- RecordState - char(1)
					    )
				END

				
				SELECT mr.wName AS RestaurantName, --餐廳名稱
					   br.wBookingDt AS BookingDt ,--預定時間
					   eb.wCoordinator AS Coordinator ,--要求客人
					   br.wNoOfPpl AS  NoOfPpl,--客人數目
					   eb.wRefNo AS RefNo,--預定編號
					   br.wRemark AS Remark,--備註
					   mu.wCName AS CreatedByName,--經手人
					   eb.wCrtDt AS CrtDt,--建立日期
					   eb.wExpDt AS ExpDt,--完成日期
					   eb.wReqAgentCodeIn AS wAgentCodeIn,
					   br.wUpdDt AS wUpdDt,
					   eb.wBookingStatus AS wBookingStatus
				INTO #tmpBOOKING_RESTAURANT
				FROM crm.dbo.eBookingRestaurant br
				INNER JOIN crm.dbo.eBooking eb ON eb.RowID=br.wBookingRid
				LEFT JOIN crm.dbo.mRestaurant mr ON br.wRestaurantRid=mr.RowID
				LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID=br.wCrtBy
				WHERE br.RowID=@pRefRowID

				DECLARE @sBOOKING_RESTAURANT_RestaurantName NVARCHAR(30),
					@sBOOKING_RESTAURANT_NoOfPpl NVARCHAR(50),
					@sBOOKING_RESTAURANT_BookingDt NVARCHAR(50),					
					@sBOOKING_RESTAURANT_Coordinator NVARCHAR(50),					
					@sBOOKING_RESTAURANT_RefNo VARCHAR(30),
					@sBOOKING_RESTAURANT_Remark NVARCHAR(500),
					@sBOOKING_RESTAURANT_CrtDt VARCHAR(30),	
					@sBOOKING_RESTAURANT_ExpDt VARCHAR(30),
					@sBOOKING_RESTAURANT_CreatedByName	NVARCHAR(30)
	
				SELECT 
					@sBOOKING_RESTAURANT_RestaurantName =tmp.RestaurantName,--餐廳名稱
					@sBOOKING_RESTAURANT_NoOfPpl=tmp.NoOfPpl,--客人數目
					@sBOOKING_RESTAURANT_BookingDt=FORMAT( tmp.BookingDt, 'yyyy-MM-dd HH:mm'),  	--預定時間	
					@sBOOKING_RESTAURANT_Coordinator=tmp.Coordinator,--要求客人				
					@sBOOKING_RESTAURANT_RefNo=tmp.RefNo ,-- 預定編號
					@sBOOKING_RESTAURANT_Remark  =tmp.Remark,--備註
					@sBOOKING_RESTAURANT_CrtDt =FORMAT( tmp.CrtDt, 'yyyy-MM-dd'),  --建立日期
					@sBOOKING_RESTAURANT_ExpDt =FORMAT( tmp.ExpDt, 'yyyy-MM-dd') , --完成日期
					@sBOOKING_RESTAURANT_CreatedByName	=tmp.CreatedByName, --經手人
					@sAgentCodeIn = tmp.wAgentCodeIn,
					@sStartDate = tmp.BookingDt,
					@sStartTimestamp = tmp.BookingDt,
					@sEndDate = tmp.BookingDt,
					@sEndTimestamp = tmp.BookingDt,
					@sUpdDt = tmp.wUpdDt,
					@sCrtTimestamp = tmp.CrtDt,
					@sRecStatus = tmp.wBookingStatus,
					@sShowStatus = (CASE WHEN tmp.wBookingStatus IN ('NEW','TP') THEN 'PLANNING'
											WHEN tmp.wBookingStatus IN ('P') THEN 'INPROGRESS'
											WHEN tmp.wBookingStatus IN ('CL') THEN 'CANCEL'
											ELSE 'CLOSED' END)
				FROM #tmpBOOKING_RESTAURANT AS tmp;

				SET @sTitle = N'餐廳｜'+ISNULL(@sBOOKING_RESTAURANT_RestaurantName,'')
	
				SET @sSubTitle=	N'時間: '+ISNULL(@sBOOKING_RESTAURANT_BookingDt,'')+'\n'+
									N'內容: '+ISNULL(@sBOOKING_RESTAURANT_RestaurantName,'')+'\n'+
									N'客人: '+ISNULL(@sBOOKING_RESTAURANT_Coordinator,'') + N' 數量: ' + ISNULL(@sBOOKING_RESTAURANT_NoOfPpl,'')

				SET @sRemark =  N'跟進編號: '+ISNULL(@sBOOKING_RESTAURANT_RefNo,'')+'\n'+
								N'備註: '+ISNULL(@sBOOKING_RESTAURANT_Remark,'')+'\n'+
								N'跟進同事: '+ISNULL(@sBOOKING_RESTAURANT_CreatedByName,'')+'\n'+
								N'建立日期: '+ISNULL(@sBOOKING_RESTAURANT_CrtDt,'')+'\n'+
								N'完成日期: '+ISNULL(@sBOOKING_RESTAURANT_ExpDt,'')

				/*
				***Title***
				餐聽｜{餐廳名稱}


				***SUBTITLE***
				時間: {預定時間}\n內容: {餐廳名稱}\n客人: {要求客人}  數量: {客人數目}


				***REMARK***
				跟進編號: {預定編號}\n付款方式: {付款方式}\n總價錢: {總值}\n備註: {備註}\n跟進同事: {經手人}\n建立日期: {建立日期}\n完成日期: {完成日期}

				*/
			END
			ELSE IF @pProcessCode = 'BOOKING_HELICOPTER' 
			BEGIN --BOOKING_HELICOPTER
				SET @sRecSource = 'CRM'
				SET @sRefTable = 'eBookingHeli'
				SET @sRefRID = @pRefRowID
				SET @sActivityType = 'BOOKING'
				SET @sSubType = 'HELICOPTER'
				SET @sRecordState = 'I'

				IF (SELECT COUNT(1) FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID) > 0
				BEGIN 
					--SET @sRecordState = 'U'
					SELECT @sRowID = aa.RowID FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID
					INSERT INTO #tmpAgentActivity
						(
						    RowID,
						    CrtTimestamp,
						    AgentCodeIn,
						    RefTable,
						    RefRID,
						    RecSource,
						    ActivityType,
						    SubType,
						    Title,
						    SubTitle,
						    Remark,
						    StartDate,
						    EndDate,
						    StartTimestamp,
						    EndTimestamp,
						    UpdDt,
						    RecStatus,
						    ShowStatus,
							LastUpdDt,
						    RecordState
						)
						VALUES
						(   @sRowID,             -- RowID - bigint
						    SYSDATETIME(), -- CrtTimestamp - datetime2(7)
						    '',            -- AgentCodeIn - varchar(14)
						    '',            -- RefTable - varchar(50)
						    0,             -- RefRID - bigint
						    '',            -- RecSource - varchar(50)
						    '',            -- ActivityType - varchar(20)
						    '',            -- SubType - varchar(20)
						    N'',           -- Title - nvarchar(100)
						    N'',           -- SubTitle - nvarchar(200)
						    N'',           -- Remark - nvarchar(4000)
						    GETDATE(),     -- StartDate - date
						    GETDATE(),     -- EndDate - date
						    SYSDATETIME(), -- StartTimestamp - datetime2(7)
						    SYSDATETIME(), -- EndTimestamp - datetime2(7)
						    SYSDATETIME(), -- UpdDt - datetime2(7)
						    '',            -- RecStatus - varchar(20)
						    '',            -- ShowStatus - varchar(20)
							 SYSDATETIME(), 
						    'D'             -- RecordState - char(1)
					    )
				END

				DECLARE @sBOOKING_HELICOPTER_BookingHeliRID NVARCHAR(100),
						@sBOOKING_HELICOPTER_StartLocation NVARCHAR(100),
						@sBOOKING_HELICOPTER_RouteTitle NVARCHAR(100),	

						@sBOOKING_HELICOPTER_Quantity NVARCHAR(100),	
						@sBOOKING_HELICOPTER_PaymentMethod NVARCHAR(100),	
						@sBOOKING_HELICOPTER_TotalAmt NVARCHAR(100),	
											
						@sBOOKING_HELICOPTER_Coordinator NVARCHAR(100),					
						@sBOOKING_HELICOPTER_RefNo NVARCHAR(100),
						@sBOOKING_HELICOPTER_Remark NVARCHAR(500),
						@sBOOKING_HELICOPTER_CrtDt NVARCHAR(100),	
						@sBOOKING_HELICOPTER_ExpDt NVARCHAR(100),
						@sBOOKING_HELICOPTER_CreatedByName	NVARCHAR(100),
						@sBOOKING_HELICOPTER_DepartDt NVARCHAR(100)

				
				;WITH cteRouteLst AS(
						SELECT   mr.RowID ,
                                mr.wRouteFrom wRouteFromCode ,                           
                                mr.wRouteTo wRouteToCode ,
                                CASE WHEN wIsTwoWay = 'Y' THEN lpFrom.wTitle + '<->' + lpTo.wTitle
                                     ELSE lpFrom.wTitle + '->' + lpTo.wTitle
                                END AS wRouteTitle ,
                                lpTo.wTitle wRouteTo ,
                                wIsTwoWay ,
                                mr.wVehicle                                      
                       FROM     [CRM].[dbo].mRoute mr
                                INNER JOIN crm.dbo.mLookUp lpTo ON lpTo.wCode = mr.wRouteTo
                                                           AND lpTo.wLangCd = @sLangCd
                                                           AND ( ( mr.wVehicle = 'FERRY'
                                                                   AND lpTo.wType = 'FERRY_ROUTE_LOCATION'
                                                                 )
                                                                 OR ( mr.wVehicle = 'HELI'
                                                                      AND lpTo.wType = 'HELICOPTER_ROUTE_LOCATION'
                                                                    )
                                                                 OR ( mr.wVehicle = 'PLANE'
                                                                      AND lpTo.wType = ''
                                                                    )
                                                               )
                                INNER JOIN crm.dbo.mLookUp lpFrom ON lpFrom.wCode = mr.wRouteFrom
                                                             AND lpFrom.wLangCd = @sLangCd
                                                             AND ( ( mr.wVehicle = 'FERRY'
                                                                     AND lpFrom.wType = 'FERRY_ROUTE_LOCATION'
                                                                   )
                                                                   OR ( mr.wVehicle = 'HELI'
                                                                        AND lpFrom.wType = 'HELICOPTER_ROUTE_LOCATION'
                                                                      )
                                                                   OR ( mr.wVehicle = 'PLANE'
                                                                        AND lpFrom.wType = ''
                                                                      )
                                                                 )
                                LEFT JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = mr.wUpdBy
                                LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = mr.wCrtBy
					)
					SELECT   @sBOOKING_HELICOPTER_BookingHeliRID = ebhi.RowID,					
							 @sBOOKING_HELICOPTER_DepartDt = FORMAT( ebhi.wDepartDt, 'yyyy-MM-dd HH:mm'),--出發日期
							 @sBOOKING_HELICOPTER_StartLocation = lpFrom.wTitle,--出發地點
							 @sBOOKING_HELICOPTER_RouteTitle = cteRouteLst.wRouteTitle,--航線
							 @sBOOKING_HELICOPTER_Coordinator = eb.wCoordinator ,--要求客人
							 @sBOOKING_HELICOPTER_Quantity = ebhi.wQuantity,--數量
						 	 @sBOOKING_HELICOPTER_RefNo = eb.wRefNo,--預定編號
							 @sBOOKING_HELICOPTER_PaymentMethod = mlpm.wTitle,--付款方式
							 @sBOOKING_HELICOPTER_TotalAmt =FORMAT(ROUND(ebhi.wTotalAmt,2,1),'0.##') ,--總值
							 @sBOOKING_HELICOPTER_Remark = ebhi.wRemark,--備註
							 @sBOOKING_HELICOPTER_CreatedByName = mu.wCName,--經手人
							 @sBOOKING_HELICOPTER_CrtDt = FORMAT( ebhi.wCrtDt, 'yyyy-MM-dd') ,--建立日期
							 @sBOOKING_HELICOPTER_ExpDt = FORMAT( eb.wExpDt, 'yyyy-MM-dd'), --完成日期
							 @sAgentCodeIn = eb.wReqAgentCodeIn,
							 @sStartDate = ebhi.wDepartDt,
							 @sStartTimestamp = ebhi.wDepartDt,
							 @sEndDate = eb.wExpDt,
							 @sEndTimestamp = eb.wExpDt,
							 @sUpdDt = ebhi.wUpdDt,
							 @sCrtTimestamp = ebhi.wCrtDt,
							 @sRecStatus = eb.wBookingStatus,
							 @sShowStatus = (CASE WHEN eb.wBookingStatus IN ('NEW','TP') THEN 'PLANNING'
											WHEN eb.wBookingStatus IN ('P','OC') THEN 'INPROGRESS'
											WHEN eb.wBookingStatus IN ('CL') THEN 'CANCEL'
											ELSE 'CLOSED' END)
					FROM crm.dbo.eBookingHeli ebhi
					INNER JOIN crm.dbo.eBooking eb ON eb.RowID=ebhi.wBookingRid
					LEFT JOIN crm.dbo.mRoute mr ON mr.RowID=ebhi.wRouteRid
					LEFT JOIN crm.dbo.mLookUp mlpm ON mlpm.wCode=ebhi.wPaymentMethod AND mlpm.wLangCd=@sLangCd AND mlpm.wType='PAYMENT_TYPE'
					LEFT  JOIN crm.dbo.mLookUp lpFrom ON lpFrom.wCode = mr.wRouteFrom  AND lpFrom.wLangCd = @sLangCd 
                                                             AND ( ( mr.wVehicle = 'FERRY'
                                                                     AND lpFrom.wType = 'FERRY_ROUTE_LOCATION'
                                                                   )
                                                                   OR ( mr.wVehicle = 'HELI'
                                                                        AND lpFrom.wType = 'HELICOPTER_ROUTE_LOCATION'
                                                                      )
                                                                   OR ( mr.wVehicle = 'PLANE'
                                                                        AND lpFrom.wType = ''
                                                                      ))
					LEFT JOIN cteRouteLst ON cteRouteLst.RowID = MR.RowID
					LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID=ebhi.wCrtBy
					WHERE ebhi.RowID =@pRefRowID

					SET @sTitle=N'直升機｜'+ISNULL(@sBOOKING_HELICOPTER_StartLocation,'')	

					SET @sSubTitle= N'時間: '+ISNULL(@sBOOKING_HELICOPTER_DepartDt,'')+'\n'+
									N'內容: '+ISNULL(@sBOOKING_HELICOPTER_RouteTitle,'')+'\n'+ 
									N'客人: '+ISNULL(@sBOOKING_HELICOPTER_Coordinator,'') + N' 數量: '+ISNULL(@sBOOKING_HELICOPTER_Quantity,'')

					SET @sRemark =N'跟進編號: '+ISNULL(@sBOOKING_HELICOPTER_RefNo,'')+'\n'+
									N'付款方式: '+ISNULL(@sBOOKING_HELICOPTER_PaymentMethod,'')+'\n'+
									N'總價錢: '+ISNULL(@sBOOKING_HELICOPTER_TotalAmt,'')+'\n'+
									N'備註: '+ISNULL(@sBOOKING_HELICOPTER_Remark,'')+'\n'+
									N'跟進同事: '+ISNULL(@sBOOKING_HELICOPTER_CreatedByName,'')+'\n'+
									N'建立日期: '+ISNULL(@sBOOKING_HELICOPTER_CrtDt,'')+'\n'+
									N'完成日期: '+ISNULL(@sBOOKING_HELICOPTER_ExpDt,'')

				/*
				***Title***
				直升機｜{出發地點}


				***SUBTITLE***
				時間: {出發日期}\n內容: {航線}\n客人: {要求客人}  數量: {數量}


				***REMARK***
				跟進編號: {預定編號}\n付款方式: {付款方式}\n總價錢: {總值}\n備註: {備註}\n跟進同事: {經手人}\n建立日期: {建立日期}\n完成日期: {完成日期}

				*/
			END
			ELSE IF @pProcessCode = 'BOOKING_PLANE' 
			BEGIN --BOOKING_PLANE		
				SET @sRecSource = 'CRM'
				SET @sRefTable = 'eBookingAirTicket'
				SET @sRefRID = @pRefRowID
				SET @sActivityType = 'BOOKING'
				SET @sSubType = 'PLANE'
				SET @sRecordState = 'I'

				IF (SELECT COUNT(1) FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID) > 0
				BEGIN 
					--SET @sRecordState = 'U'
					SELECT @sRowID = aa.RowID FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID
					INSERT INTO #tmpAgentActivity
						(
						    RowID,
						    CrtTimestamp,
						    AgentCodeIn,
						    RefTable,
						    RefRID,
						    RecSource,
						    ActivityType,
						    SubType,
						    Title,
						    SubTitle,
						    Remark,
						    StartDate,
						    EndDate,
						    StartTimestamp,
						    EndTimestamp,
						    UpdDt,
						    RecStatus,
						    ShowStatus,
							LastUpdDt,
						    RecordState
						)
						VALUES
						(   @sRowID,             -- RowID - bigint
						    SYSDATETIME(), -- CrtTimestamp - datetime2(7)
						    '',            -- AgentCodeIn - varchar(14)
						    '',            -- RefTable - varchar(50)
						    0,             -- RefRID - bigint
						    '',            -- RecSource - varchar(50)
						    '',            -- ActivityType - varchar(20)
						    '',            -- SubType - varchar(20)
						    N'',           -- Title - nvarchar(100)
						    N'',           -- SubTitle - nvarchar(200)
						    N'',           -- Remark - nvarchar(4000)
						    GETDATE(),     -- StartDate - date
						    GETDATE(),     -- EndDate - date
						    SYSDATETIME(), -- StartTimestamp - datetime2(7)
						    SYSDATETIME(), -- EndTimestamp - datetime2(7)
						    SYSDATETIME(), -- UpdDt - datetime2(7)
						    '',            -- RecStatus - varchar(20)
						    '',            -- ShowStatus - varchar(20)
							 SYSDATETIME(), 
						    'D'             -- RecordState - char(1)
					    )
				END

				DECLARE @sBOOKING_PLANE_StartLocation NVARCHAR(100),
						@sBOOKING_PLANE_DepartureAirportName NVARCHAR(100),
						@sBOOKING_PLANE_ArrivalAirportName NVARCHAR(100),
						@sBOOKING_PLANE_TakeOffDt NVARCHAR(100),	
						@sBOOKING_PLANE_ArrivalDt NVARCHAR(100),	
						
						@sBOOKING_PLANE_Quantity NVARCHAR(100),	
						@sBOOKING_PLANE_PaymentMethod NVARCHAR(100),	
						@sBOOKING_PLANE_TotalAmt NVARCHAR(100),	
											
						@sBOOKING_PLANE_Coordinator NVARCHAR(100),					
						@sBOOKING_PLANE_RefNo NVARCHAR(100),
						@sBOOKING_PLANE_Remark NVARCHAR(1000),
						@sBOOKING_PLANE_CrtDt NVARCHAR(100),	
						@sBOOKING_PLANE_ExpDt NVARCHAR(100),
						@sBOOKING_PLANE_CreatedByName	NVARCHAR(100),
						@sBOOKING_PLANE_DepartDt NVARCHAR(100)

				 SELECT @sBOOKING_PLANE_StartLocation= ml.wTitle ,--出發地點
						@sBOOKING_PLANE_DepartureAirportName= ma.wCName ,--出發機場
						@sBOOKING_PLANE_ArrivalAirportName=map.wCName,--抵達機場
						@sBOOKING_PLANE_TakeOffDt=FORMAT( eatr.wTakeOffDt, 'yyyy-MM-dd HH:mm')   ,--出發日期
						@sBOOKING_PLANE_ArrivalDt=FORMAT( eatr.wArrivalDt, 'yyyy-MM-dd HH:mm')  ,--抵達時間
						@sBOOKING_PLANE_RefNo=eb.wRefNo,--預定編號
						@sBOOKING_PLANE_ExpDt = FORMAT( eb.wExpDt, 'yyyy-MM-dd') ,--完成日期
						@sBOOKING_PLANE_CrtDt = FORMAT( eb.wCrtDt, 'yyyy-MM-dd')  ,--建立日期
						@sBOOKING_PLANE_PaymentMethod = mlpm.wTitle,--付款方式
						@sBOOKING_PLANE_TotalAmt = FORMAT(ROUND(bat.wTotalAmt,2,1),'0.##'),--總值
						@sBOOKING_PLANE_Coordinator= eb.wCoordinator,--要求客人
						@sBOOKING_PLANE_Quantity = bat.wQuantity,--數量
						@sBOOKING_PLANE_Remark = bat.wRemark,--備註
						@sBOOKING_PLANE_CreatedByName= mu.wCName,--經手人
						@sAgentCodeIn = eb.wReqAgentCodeIn,
						@sStartDate = eatr.wTakeOffDt,
						@sStartTimestamp = eatr.wTakeOffDt,
						@sEndDate = eatr.wArrivalDt,
						@sEndTimestamp = eatr.wArrivalDt,
						@sUpdDt = bat.wUpdDt,
						@sCrtTimestamp = bat.wCrtDt,
						@sRecStatus = eb.wBookingStatus,
						@sShowStatus = (CASE WHEN eb.wBookingStatus IN ('NEW','TP') THEN 'PLANNING'
											WHEN eb.wBookingStatus IN ('P','OC') THEN 'INPROGRESS'
											ELSE 'CLOSED' END)
				 FROM CRM.dbo.eBookingAirTicket  bat
				 INNER JOIN CRM.dbo.eBooking eb ON eb.RowID=bat.wBookingRid
				 LEFT JOIN CRM.dbo.eAirTicketRouteDtl eatr ON eatr.wTypeRid=bat.RowID AND eatr.wType='AIRTICKET' 
				 LEFT JOIN CRM.dbo.mAirport ma ON ma.RowID=eatr.wDepartureAirportRid 
				 LEFT JOIN CRM.dbo.mAirport map ON map.RowID=eatr.wArrivalAirportRid				 
				 LEFT JOIN crm.dbo.mLookUp mlpm ON mlpm.wCode=bat.wPaymentMethod AND mlpm.wLangCd=@sLangCd AND mlpm.wType='PAYMENT_TYPE'
				 LEFT JOIN  CRM.dbo.mLookUp ml ON ml.wCode = ma.wCode AND ml.wLangCd =@sLangCd
				 left JOIN RollsMary.dbo.mUsr mu ON mu.RowID=bat.wCrtBy
				 WHERE  bat.RowID =@pRefRowID AND eatr.wStatus='A'

				
				SET @sTitle=N'機票｜'+ISNULL(@sBOOKING_PLANE_StartLocation,'')
				SET @sSubTitle=N'時間: '+ISNULL(@sBOOKING_PLANE_TakeOffDt,'')+'\n'+
								N'出發地: '+ISNULL(@sBOOKING_PLANE_DepartureAirportName,'')+'\n'+
								N'客人: '+ISNULL(@sBOOKING_PLANE_Coordinator,'')  +N' 數量: '+ISNULL(@sBOOKING_PLANE_Quantity,'')

				SET @sRemark=N'跟進編號: '+ISNULL(@sBOOKING_PLANE_RefNo,'')+'\n'+
				N'目的地: '+ISNULL(@sBOOKING_PLANE_ArrivalAirportName,'')+'\n'+
				N'抵達時間: '+ISNULL(@sBOOKING_PLANE_ArrivalDt,'')+'\n'+
				N'付款方式: '+ISNULL(@sBOOKING_PLANE_PaymentMethod,'')+'\n'+
				N'總價錢: '+ISNULL(@sBOOKING_PLANE_TotalAmt,'')+'\n'+
				N'備註: '+ISNULL(@sBOOKING_PLANE_Remark,'')+'\n'+
				N'跟進同事: '+ISNULL(@sBOOKING_PLANE_CreatedByName,'')+'\n'+
				N'建立日期: '+ISNULL(@sBOOKING_PLANE_CrtDt,'')+'\n'+
				N'完成日期: '+ISNULL(@sBOOKING_PLANE_ExpDt,'')

				/*
				***Title***
				機票｜{出發地點}


				***SUBTITLE***
				時間: {出發日期}\n出發地: {出發機場}\n客人: {要求客人}  數量: {數量}


				***REMARK***
				跟進編號: {預定編號}\n目的地: {抵達機場}\n抵達時間: {抵達時間}\n付款方式: {付款方式}\n總價錢: {總值}\n備註: {備註}\n跟進同事: {經手人}\n建立日期: {建立日期}\n完成日期: {完成日期}

				*/
			END
			ELSE IF @pProcessCode = 'BOOKING_FERRY' 
			BEGIN --BOOKING_FERRY
				SET @sRecSource = 'CRM'
				SET @sRefTable = 'eBookingFerry'
				SET @sRefRID = @pRefRowID
				SET @sActivityType = 'BOOKING'
				SET @sSubType = 'FERRY'				
				SET @sRecordState = 'I'

				IF (SELECT COUNT(1) FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID) > 0
				BEGIN 
					--SET @sRecordState = 'U'
					SELECT @sRowID = aa.RowID FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID
					INSERT INTO #tmpAgentActivity
						(
						    RowID,
						    CrtTimestamp,
						    AgentCodeIn,
						    RefTable,
						    RefRID,
						    RecSource,
						    ActivityType,
						    SubType,
						    Title,
						    SubTitle,
						    Remark,
						    StartDate,
						    EndDate,
						    StartTimestamp,
						    EndTimestamp,
						    UpdDt,
						    RecStatus,
						    ShowStatus,
							LastUpdDt,
						    RecordState
						)
						VALUES
						(   @sRowID,             -- RowID - bigint
						    SYSDATETIME(), -- CrtTimestamp - datetime2(7)
						    '',            -- AgentCodeIn - varchar(14)
						    '',            -- RefTable - varchar(50)
						    0,             -- RefRID - bigint
						    '',            -- RecSource - varchar(50)
						    '',            -- ActivityType - varchar(20)
						    '',            -- SubType - varchar(20)
						    N'',           -- Title - nvarchar(100)
						    N'',           -- SubTitle - nvarchar(200)
						    N'',           -- Remark - nvarchar(4000)
						    GETDATE(),     -- StartDate - date
						    GETDATE(),     -- EndDate - date
						    SYSDATETIME(), -- StartTimestamp - datetime2(7)
						    SYSDATETIME(), -- EndTimestamp - datetime2(7)
						    SYSDATETIME(), -- UpdDt - datetime2(7)
						    '',            -- RecStatus - varchar(20)
						    '',            -- ShowStatus - varchar(20)
							SYSDATETIME(),
						    'D'             -- RecordState - char(1)
					    )
				END

				DECLARE @sBOOKING_FERRY_StartLocation NVARCHAR(100),
						@sBOOKING_FERRY_DepartDt NVARCHAR(100),
						@sBOOKING_FERRY_RouteTitle NVARCHAR(100),

						@sBOOKING_FERRY_Quantity NVARCHAR(100),	
						@sBOOKING_FERRY_PaymentMethod NVARCHAR(100),	
						@sBOOKING_FERRY_TotalAmt NVARCHAR(100),	
											
						@sBOOKING_FERRY_Coordinator NVARCHAR(100),					
						@sBOOKING_FERRY_RefNo NVARCHAR(100),
						@sBOOKING_FERRY_Remark NVARCHAR(1000),
						@sBOOKING_FERRY_CrtDt NVARCHAR(100),	
						@sBOOKING_FERRY_ExpDt NVARCHAR(100),
						@sBOOKING_FERRY_CreatedByName	NVARCHAR(100)
						
				;WITH cteRouteLst AS(
						SELECT   mr.RowID ,
                                mr.wRouteFrom wRouteFromCode ,                           
                                mr.wRouteTo wRouteToCode ,
                                CASE WHEN wIsTwoWay = 'Y' THEN lpFrom.wTitle + '<->' + lpTo.wTitle
                                     ELSE lpFrom.wTitle + '->' + lpTo.wTitle
                                END AS wRouteTitle ,
                                lpTo.wTitle wRouteTo ,
                                wIsTwoWay ,
                                mr.wVehicle                           
                       FROM     [CRM].[dbo].mRoute mr
                                INNER JOIN crm.dbo.mLookUp lpTo ON lpTo.wCode = mr.wRouteTo
                                                           AND lpTo.wLangCd = @sLangCd
                                                           AND ( ( mr.wVehicle = 'FERRY'
                                                                   AND lpTo.wType = 'FERRY_ROUTE_LOCATION'
                                                                 )
                                                                 OR ( mr.wVehicle = 'HELI'
                                                                      AND lpTo.wType = 'HELICOPTER_ROUTE_LOCATION'
                                                                    )
                                                                 OR ( mr.wVehicle = 'PLANE'
                                                                      AND lpTo.wType = ''
                                                                    )
                                                               )
                                INNER JOIN crm.dbo.mLookUp lpFrom ON lpFrom.wCode = mr.wRouteFrom
                                                             AND lpFrom.wLangCd = @sLangCd
                                                             AND ( ( mr.wVehicle = 'FERRY'
                                                                     AND lpFrom.wType = 'FERRY_ROUTE_LOCATION'
                                                                   )
                                                                   OR ( mr.wVehicle = 'HELI'
                                                                        AND lpFrom.wType = 'HELICOPTER_ROUTE_LOCATION'
                                                                      )
                                                                   OR ( mr.wVehicle = 'PLANE'
                                                                        AND lpFrom.wType = ''
                                                                      )
                                                                 )
                                LEFT JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = mr.wUpdBy
                                LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = mr.wCrtBy
						 )
				SELECT @sBOOKING_FERRY_StartLocation= lpFrom.wTitle ,--出發地點
						@sBOOKING_FERRY_DepartDt=FORMAT( ebf.wDepartDt, 'yyyy-MM-dd HH:mm')  ,--航班日期時間
						@sBOOKING_FERRY_RouteTitle = cteRouteLst.wRouteTitle,--航線
						@sBOOKING_FERRY_Coordinator  = eb.wCoordinator,--要求客人
						@sBOOKING_FERRY_Quantity= ebf.wQuantity,--數量,
						@sBOOKING_FERRY_CrtDt=FORMAT( ebf.wCrtDt, 'yyyy-MM-dd') ,--建立日期
						@sBOOKING_FERRY_CreatedByName=mu.wCName,--經手人				
						@sBOOKING_FERRY_PaymentMethod=mlpm.wTitle,--付款方式
						@sBOOKING_FERRY_ExpDt=FORMAT( eb.wExpDt, 'yyyy-MM-dd') ,--完成日期
						@sBOOKING_FERRY_Remark=ebf.wRemark,--備註
						@sBOOKING_FERRY_RefNo=eb.wRefNo,--預定編號
						@sBOOKING_FERRY_TotalAmt=FORMAT(ROUND(ebf.wTotalAmt,2,1),'0.##'),
						@sAgentCodeIn = eb.wReqAgentCodeIn,
						@sStartDate = ebf.wDepartDt,
						@sStartTimestamp = ebf.wDepartDt,
						@sEndDate = eb.wExpDt,
						@sEndTimestamp = eb.wExpDt,
						@sUpdDt = ebf.wUpdDt,
						@sCrtTimestamp = ebf.wCrtDt,
						@sRecStatus = eb.wBookingStatus,
						@sShowStatus = (CASE WHEN eb.wBookingStatus IN ('NEW','TP') THEN 'PLANNING'
											WHEN eb.wBookingStatus IN ('P','OC') THEN 'INPROGRESS'
											WHEN eb.wBookingStatus IN ('CL') THEN 'CANCEL'
											ELSE 'CLOSED' END)
				FROM CRM.dbo.eBookingFerry ebf
				INNER JOIN  CRM.dbo.eBooking eb ON eb.RowID=ebf.wBookingRid
				LEFT JOIN Rollsmary.dbo.mUsr AS mu ON mu.RowID = ebf.wCrtBy
				LEFT JOIN crm.dbo.mLookUp mlpm ON mlpm.wCode=ebf.wPaymentMethod AND mlpm.wLangCd=@sLangCd AND mlpm.wType='PAYMENT_TYPE'
				LEFT JOIN crm.dbo.mRoute mr ON mr.RowID=ebf.wRouteRid		
				LEFT JOIN crm.dbo.mLookUp lpFrom ON lpFrom.wCode = mr.wRouteFrom  AND lpFrom.wLangCd = @sLangCd 
				                                                 AND ( ( mr.wVehicle = 'FERRY'
				                                                         AND lpFrom.wType = 'FERRY_ROUTE_LOCATION'
				                                                       )
				                                                       OR ( mr.wVehicle = 'HELI'
				                                                            AND lpFrom.wType = 'HELICOPTER_ROUTE_LOCATION'
				                                                          )
				                                                       OR ( mr.wVehicle = 'PLANE'
				                                                            AND lpFrom.wType = ''
				                                                          ))
				LEFT JOIN cteRouteLst ON cteRouteLst.RowID = MR.RowID
				WHERE ebf.RowID=@sRefRID

				SET @sTitle=N'船票｜'+ISNULL(@sBOOKING_FERRY_StartLocation,'')
				SET @sSubTitle=N'時間: '+ISNULL(@sBOOKING_FERRY_DepartDt,'')+'\n'+
								N'內容: '+ISNULL(@sBOOKING_FERRY_RouteTitle,'')+'\n'+
								N'客人: '+ISNULL(@sBOOKING_FERRY_Coordinator,'')+  N' 數量: '+ ISNULL(@sBOOKING_FERRY_Quantity,'')
				SET @sRemark=N'跟進編號: '+ISNULL(@sBOOKING_FERRY_RefNo,'')+'\n'+
							N'付款方式: '+ISNULL(@sBOOKING_FERRY_PaymentMethod,'')+'\n'+
							N'總價錢: '+ISNULL(@sBOOKING_FERRY_TotalAmt,'')+'\n'+
							N'備註: '+ISNULL(@sBOOKING_FERRY_Remark,'')+'\n'+
							N'跟進同事: '+ISNULL(@sBOOKING_FERRY_CreatedByName,'')+'\n'+
							N'建立日期: '+ISNULL(@sBOOKING_FERRY_CrtDt,'')+'\n'+
							N'完成日期: '+ISNULL(@sBOOKING_FERRY_ExpDt,'')
			


				/*
				***Title***
				船票｜{出發地點}

				***SUBTITLE***
				時間: {航班日期時間}\n內容: {航線}\n客人: {要求客人}  數量: {數量}
				
				***REMARK***
				跟進編號: {預定編號}\n付款方式: {付款方式}\n總價錢: {總值}\n備註: {備註}\n跟進同事: {經手人}\n建立日期: {建立日期}\n完成日期: {完成日期}
								
				*/
			END
			ELSE IF @pProcessCode = 'BOOKING_PRIVATEPLANE' 
			BEGIN --BOOKING_PRIVATEPLANE
				SET @sRecSource = 'CRM'
				SET @sRefTable = 'eBookingPrivatePlane'
				SET @sRefRID = @pRefRowID
				SET @sActivityType = 'BOOKING'
				SET @sSubType = 'PRIVATEPLANE'
				SET @sRecordState = 'I'

				IF (SELECT COUNT(1) FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID) > 0
				BEGIN 
					--SET @sRecordState = 'U'
					SELECT @sRowID = aa.RowID FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID
					INSERT INTO #tmpAgentActivity
						(
						    RowID,
						    CrtTimestamp,
						    AgentCodeIn,
						    RefTable,
						    RefRID,
						    RecSource,
						    ActivityType,
						    SubType,
						    Title,
						    SubTitle,
						    Remark,
						    StartDate,
						    EndDate,
						    StartTimestamp,
						    EndTimestamp,
						    UpdDt,
						    RecStatus,
						    ShowStatus,
							LastUpdDt,
						    RecordState
						)
						VALUES
						(   @sRowID,             -- RowID - bigint
						    SYSDATETIME(), -- CrtTimestamp - datetime2(7)
						    '',            -- AgentCodeIn - varchar(14)
						    '',            -- RefTable - varchar(50)
						    0,             -- RefRID - bigint
						    '',            -- RecSource - varchar(50)
						    '',            -- ActivityType - varchar(20)
						    '',            -- SubType - varchar(20)
						    N'',           -- Title - nvarchar(100)
						    N'',           -- SubTitle - nvarchar(200)
						    N'',           -- Remark - nvarchar(4000)
						    GETDATE(),     -- StartDate - date
						    GETDATE(),     -- EndDate - date
						    SYSDATETIME(), -- StartTimestamp - datetime2(7)
						    SYSDATETIME(), -- EndTimestamp - datetime2(7)
						    SYSDATETIME(), -- UpdDt - datetime2(7)
						    '',            -- RecStatus - varchar(20)
						    '',            -- ShowStatus - varchar(20)
							SYSDATETIME(),
						    'D'             -- RecordState - char(1)
					    )
				END
				
				DECLARE		@sBOOKING_PRIVATEPLANE_StartLocation NVARCHAR(100),
							@sBOOKING_PRIVATEPLANE_DepartureAirportName NVARCHAR(100),
							@sBOOKING_PRIVATEPLANE_ArrivalAirportName NVARCHAR(100),

							@sBOOKING_PRIVATEPLANE_TakeOffDt NVARCHAR(100),
							@sBOOKING_PRIVATEPLANE_ArrivalDt NVARCHAR(100),

							@sBOOKING_PRIVATEPLANE_NoOfServiceStaff NVARCHAR(100),	
							@sBOOKING_PRIVATEPLANE_ConfirmPassengerNo NVARCHAR(100),	
							@sBOOKING_PRIVATEPLANE_PaymentMethod NVARCHAR(100),	
							@sBOOKING_PRIVATEPLANE_TotalAmt NVARCHAR(100),	
												
							@sBOOKING_PRIVATEPLANE_Coordinator NVARCHAR(100),					
							@sBOOKING_PRIVATEPLANE_RefNo NVARCHAR(100),
							@sBOOKING_PRIVATEPLANE_Remark NVARCHAR(500),
							@sBOOKING_PRIVATEPLANE_CrtDt NVARCHAR(100),	
							@sBOOKING_PRIVATEPLANE_ExpDt NVARCHAR(100),
							@sBOOKING_PRIVATEPLANE_CreatedByName	NVARCHAR(100)
					
					

				
				SELECT @sBOOKING_PRIVATEPLANE_StartLocation= ml.wTitle,--出發地點			
						@sBOOKING_PRIVATEPLANE_DepartureAirportName=ma.wCName ,		--出發機場
						@sBOOKING_PRIVATEPLANE_ArrivalAirportName=mat.wCName ,	--抵達機場
						@sBOOKING_PRIVATEPLANE_TakeOffDt=FORMAT(eppr.wTakeOffDt, 'yyyy-MM-dd HH:mm') ,--出發日期
						@sBOOKING_PRIVATEPLANE_ArrivalDt=FORMAT(eppr.wArrivalDt, 'yyyy-MM-dd HH:mm') ,--抵達時間
						@sBOOKING_PRIVATEPLANE_PaymentMethod=mlpm.wTitle,--付款方式
						@sBOOKING_PRIVATEPLANE_Remark=ebpp.wRemark,--備註
						@sBOOKING_PRIVATEPLANE_NoOfServiceStaff=ebpp.wNoOfServiceStaff,
						@sBOOKING_PRIVATEPLANE_ConfirmPassengerNo = ebpp.wConfirmPassengerNo,--確認人數
						@sBOOKING_PRIVATEPLANE_RefNo=eb.wRefNo,--預定編號
						@sBOOKING_PRIVATEPLANE_ExpDt=FORMAT(eb.wExpDt, 'yyyy-MM-dd') ,--完成日期
						@sBOOKING_PRIVATEPLANE_CrtDt=FORMAT(eb.wCrtDt, 'yyyy-MM-dd') ,--建立日期
						@sBOOKING_PRIVATEPLANE_TotalAmt=FORMAT(ROUND(ebpp.wTotalAmt,2,1),'0.##'),--總值
						@sBOOKING_PRIVATEPLANE_Coordinator=eb.wCoordinator,--要求客人
						@sBOOKING_PRIVATEPLANE_CreatedByName=mu.wCName,--經手人
						@sAgentCodeIn = eb.wReqAgentCodeIn,
						@sStartDate = eppr.wTakeOffDt,
						@sStartTimestamp = eppr.wTakeOffDt,
						@sEndDate = eppr.wArrivalDt,
						@sEndTimestamp = eppr.wArrivalDt,
						@sUpdDt = ebpp.wUpdDt,
						@sCrtTimestamp = ebpp.wCrtDt,
						@sRecStatus = eb.wBookingStatus,
						@sShowStatus = (CASE WHEN eb.wBookingStatus IN ('NEW','TP') THEN 'PLANNING'
											WHEN eb.wBookingStatus IN ('P','OC') THEN 'INPROGRESS'
											WHEN eb.wBookingStatus IN ('CL') THEN 'CANCEL'
											ELSE 'CLOSED' END)
				FROM CRM.dbo.eBookingPrivatePlane ebpp
				INNER JOIN  CRM.dbo.eBooking eb ON eb.RowID=ebpp.wBookingRid				
				LEFT JOIN crm.dbo.mLookUp mlpm ON mlpm.wCode=ebpp.wPaymentMethod AND mlpm.wLangCd=@sLangCd AND mlpm.wType='PAYMENT_TYPE'
				left JOIN  CRM.dbo.ePrivatePlaneRouteDtl eppr ON ebpp.RowID=eppr.wBookingPrivatePlaneRid AND eppr.wStatus='A'
				left JOIN  CRM.dbo.mAirport ma ON ma.RowID=eppr.wDepartureAirportRid
				LEFT JOIN  CRM.dbo.mLookUp ml ON ml.wCode = ma.wCode AND ml.wLangCd =@sLangCd
				left JOIN  CRM.dbo.mAirport mat ON mat.RowID=eppr.wArrivalAirportRid
				LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID=ebpp.wCrtBy
				--LEFT JOIN dbo.mLookUp mlp ON mlp.wCode = mat.wCode AND mlp.wLangCd =@sLangCd
				WHERE ebpp.RowID=@sRefRID


				SET @sTitle=N'私人飛機｜'+ISNULL(@sBOOKING_PRIVATEPLANE_StartLocation,'')
				SET @sSubTitle=N'時間: '+ ISNULL(@sBOOKING_PRIVATEPLANE_TakeOffDt,'')+'\n'+
								N'出發地: '+ISNULL(@sBOOKING_PRIVATEPLANE_DepartureAirportName,'')+ '\n' +
								N'客人: '+ ISNULL(@sBOOKING_PRIVATEPLANE_Coordinator,'') + N' 數量: '+ISNULL(@sBOOKING_PRIVATEPLANE_ConfirmPassengerNo,'')


				SET @sRemark=N'跟進編號: '+ISNULL(@sBOOKING_PRIVATEPLANE_RefNo,'')+'\n'+
							N'目的地: '+ISNULL(@sBOOKING_PRIVATEPLANE_ArrivalAirportName,'')+'\n'+
							N'抵達時間: '+ISNULL(@sBOOKING_PRIVATEPLANE_ArrivalDt,'')+'\n'+
							N'付款方式: '+ISNULL(@sBOOKING_PRIVATEPLANE_PaymentMethod,'')+'\n'+
							N'總價錢: '+ISNULL(@sBOOKING_PRIVATEPLANE_TotalAmt,'')+'\n'+
							N'備註: '+ISNULL(@sBOOKING_PRIVATEPLANE_Remark,'')+'\n'+
							N'跟進同事: '+ISNULL(@sBOOKING_PRIVATEPLANE_CreatedByName,'')+'\n'+
							N'建立日期: '+ISNULL(@sBOOKING_PRIVATEPLANE_CrtDt,'')+'\n'+
							N'完成日期: '+ISNULL(@sBOOKING_PRIVATEPLANE_ExpDt,'')


				/*
				***Title***
				私人飛機｜{出發地點}


				***SUBTITLE***
				時間: {出發日期}\n出發地: {出發機場}\n客人: {要求客人}  數量: {確認人數}


				***REMARK***
				跟進編號: {預定編號}\n目的地: {抵達機場}\n抵達時間: {抵達時間}\n付款方式: {付款方式}\n總價錢: {總值}\n備註: {備註}\n跟進同事: {經手人}\n建立日期: {建立日期}\n完成日期: {完成日期}

				*/
			END
			ELSE IF @pProcessCode = 'BOOKING_LEADINGSERVICE' 
			BEGIN --BOOKING_LEADINGSERVICE
				SET @sRecSource = 'CRM'
				SET @sRefTable = 'eBookingLeading'
				SET @sRefRID = @pRefRowID
				SET @sActivityType = 'BOOKING'
				SET @sSubType = 'LEADINGSERVICE'
				SET @sRecordState = 'I'

				IF (SELECT COUNT(1) FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID) > 0
				BEGIN 
					--SET @sRecordState = 'U'
					SELECT @sRowID = aa.RowID FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID
					INSERT INTO #tmpAgentActivity
						(
						    RowID,
						    CrtTimestamp,
						    AgentCodeIn,
						    RefTable,
						    RefRID,
						    RecSource,
						    ActivityType,
						    SubType,
						    Title,
						    SubTitle,
						    Remark,
						    StartDate,
						    EndDate,
						    StartTimestamp,
						    EndTimestamp,
						    UpdDt,
						    RecStatus,
						    ShowStatus,
							LastUpdDt,
						    RecordState
						)
						VALUES
						(   @sRowID,             -- RowID - bigint
						    SYSDATETIME(), -- CrtTimestamp - datetime2(7)
						    '',            -- AgentCodeIn - varchar(14)
						    '',            -- RefTable - varchar(50)
						    0,             -- RefRID - bigint
						    '',            -- RecSource - varchar(50)
						    '',            -- ActivityType - varchar(20)
						    '',            -- SubType - varchar(20)
						    N'',           -- Title - nvarchar(100)
						    N'',           -- SubTitle - nvarchar(200)
						    N'',           -- Remark - nvarchar(4000)
						    GETDATE(),     -- StartDate - date
						    GETDATE(),     -- EndDate - date
						    SYSDATETIME(), -- StartTimestamp - datetime2(7)
						    SYSDATETIME(), -- EndTimestamp - datetime2(7)
						    SYSDATETIME(), -- UpdDt - datetime2(7)
						    '',            -- RecStatus - varchar(20)
						    '',            -- ShowStatus - varchar(20)
							SYSDATETIME(),
						    'D'             -- RecordState - char(1)
					    )
				END
				
				DECLARE		@sBOOKING_LEADINGSERVICE_StartDt NVARCHAR(100),

							@sBOOKING_LEADINGSERVICE_Region NVARCHAR(100),
							@sBOOKING_LEADINGSERVICE_NoofPolice NVARCHAR(100),	
							@sBOOKING_LEADINGSERVICE_User NVARCHAR(100),	

							@sBOOKING_LEADINGSERVICE_PaymentMethod NVARCHAR(100),	
							@sBOOKING_LEADINGSERVICE_TotalAmt NVARCHAR(100),	
						
								
							@sBOOKING_LEADINGSERVICE_Coordinator NVARCHAR(100),					
							@sBOOKING_LEADINGSERVICE_RefNo NVARCHAR(100),
							@sBOOKING_LEADINGSERVICE_Remark NVARCHAR(500),
							@sBOOKING_LEADINGSERVICE_CrtDt NVARCHAR(100),	
							@sBOOKING_LEADINGSERVICE_ExpDt NVARCHAR(100),
							@sBOOKING_LEADINGSERVICE_CreatedByName	NVARCHAR(100)

				
				SELECT @sBOOKING_LEADINGSERVICE_StartDt = FORMAT( ebl.wStartDt, 'yyyy-MM-dd HH:mm') ,--使用日期/時間
						@sBOOKING_LEADINGSERVICE_Region= mlurg.wTitle, --地區
						@sBOOKING_LEADINGSERVICE_Coordinator = eb.wCoordinator, --要求客人
						@sBOOKING_LEADINGSERVICE_NoofPolice= ebl.wNoofPolice,--警察數量
						@sBOOKING_LEADINGSERVICE_RefNo= eb.wRefNo,--預定編號
						@sBOOKING_LEADINGSERVICE_User = eb.wUser ,--領取人
						@sBOOKING_LEADINGSERVICE_PaymentMethod = mlpm.wTitle, --付款方式
						@sBOOKING_LEADINGSERVICE_TotalAmt= FORMAT(ROUND(ebl.wTotalAmt,2,1),'0.##'),--總值
						@sBOOKING_LEADINGSERVICE_Remark = ebl.wRemark,--備註
						@sBOOKING_LEADINGSERVICE_CreatedByName =mu.wCName ,--經手人
						@sBOOKING_LEADINGSERVICE_CrtDt=FORMAT( ebl.wCrtDt, 'yyyy-MM-dd')  ,--建立日期
						@sBOOKING_LEADINGSERVICE_ExpDt=FORMAT( eb.wExpDt, 'yyyy-MM-dd') ,--完成日期
						@sAgentCodeIn = eb.wReqAgentCodeIn,
						@sStartDate = ebl.wStartDt,
						@sStartTimestamp = ebl.wStartDt,
						@sEndDate = ebl.wStartDt,
						@sEndTimestamp = ebl.wStartDt,
						@sUpdDt = ebl.wUpdDt,
						@sCrtTimestamp = ebl.wCrtDt,
						@sRecStatus = eb.wBookingStatus,
						@sShowStatus = (CASE WHEN eb.wBookingStatus IN ('NEW','TP') THEN 'PLANNING'
											WHEN eb.wBookingStatus IN ('P','OC') THEN 'INPROGRESS'
											WHEN eb.wBookingStatus IN ('CL') THEN 'CANCEL'
											ELSE 'CLOSED' END)
				FROM crm.dbo.eBookingLeading ebl
				INNER JOIN crm.dbo.eBooking eb ON eb .RowID=ebl.wBookingRid
				LEFT JOIN crm.dbo.mLookUp mlpm ON mlpm.wCode=ebl.wPaymentMethod AND mlpm.wLangCd=@sLangCd AND mlpm.wType='PAYMENT_TYPE'
				LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID=ebl.wCrtBy
				LEFT JOIN crm.dbo.mLookUp AS mlurg ON mlurg.wType = 'CITY' AND mlurg.wCode = ebl.wRegion AND mlurg.wLangCd = @sLangCd
				WHERE ebl.RowID=@sRefRID

				SET @sTitle=N'警察開路｜'+ISNULL(@sBOOKING_LEADINGSERVICE_Region,'')

				SET @sSubTitle=N'時間: '+ISNULL(@sBOOKING_LEADINGSERVICE_StartDt,'') +'\n'+
								N'內容: 警察開路'+'\n'+
								N'客人: '+ISNULL(@sBOOKING_LEADINGSERVICE_Coordinator,'')+  N' 警察數量: '+ ISNULL(@sBOOKING_LEADINGSERVICE_NoofPolice,'')

				SET @sRemark=N'跟進編號: '+ISNULL(@sBOOKING_LEADINGSERVICE_RefNo,'')+'\n'+
								N'領取人: '+ISNULL(@sBOOKING_LEADINGSERVICE_User,'')+'\n'+
								N'付款方式: '+ISNULL(@sBOOKING_LEADINGSERVICE_PaymentMethod,'')+'\n'+
								N'總價錢: '+ISNULL(@sBOOKING_LEADINGSERVICE_TotalAmt,'')+'\n'+
								N'備註: '+ISNULL(@sBOOKING_LEADINGSERVICE_Remark,'')+'\n'+
								N'跟進同事: '+ISNULL(@sBOOKING_LEADINGSERVICE_CreatedByName,'')+'\n'+
								N'建立日期: '+ISNULL(@sBOOKING_LEADINGSERVICE_CrtDt,'')+'\n'+
								N'完成日期: '+ISNULL(@sBOOKING_LEADINGSERVICE_ExpDt,'')
				
				/*
				***Title***
				警察開路｜{地區}



				***SUBTITLE***
				時間: {使用日期/時間}\n內容: 警察開路\n客人: {要求客人}  警察數量: {警察數量}


				***REMARK***
				跟進編號: {預定編號}\n領取人: {領取人}\n付款方式: {付款方式}\n總價錢: {總值}\n備註: {備註}\n跟進同事: {經手人}\n建立日期: {建立日期}\n完成日期: {完成日期}

				*/
			END
			ELSE IF @pProcessCode = 'BOOKING_CHECKINSERVICE' 
			BEGIN --BOOKING_CHECKINSERVICE
				SET @sRecSource = 'CRM'
				SET @sRefTable = 'eBookingCheckInService'
				SET @sRefRID = @pRefRowID
				SET @sActivityType = 'BOOKING'
				SET @sSubType = 'CHECKINSERVICE'
				SET @sRecordState = 'I'

				IF (SELECT COUNT(1) FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID) > 0
				BEGIN 
					--SET @sRecordState = 'U'
					SELECT @sRowID = aa.RowID FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID
					INSERT INTO #tmpAgentActivity
						(
						    RowID,
						    CrtTimestamp,
						    AgentCodeIn,
						    RefTable,
						    RefRID,
						    RecSource,
						    ActivityType,
						    SubType,
						    Title,
						    SubTitle,
						    Remark,
						    StartDate,
						    EndDate,
						    StartTimestamp,
						    EndTimestamp,
						    UpdDt,
						    RecStatus,
						    ShowStatus,
							LastUpdDt,
						    RecordState
						)
						VALUES
						(   @sRowID,             -- RowID - bigint
						    SYSDATETIME(), -- CrtTimestamp - datetime2(7)
						    '',            -- AgentCodeIn - varchar(14)
						    '',            -- RefTable - varchar(50)
						    0,             -- RefRID - bigint
						    '',            -- RecSource - varchar(50)
						    '',            -- ActivityType - varchar(20)
						    '',            -- SubType - varchar(20)
						    N'',           -- Title - nvarchar(100)
						    N'',           -- SubTitle - nvarchar(200)
						    N'',           -- Remark - nvarchar(4000)
						    GETDATE(),     -- StartDate - date
						    GETDATE(),     -- EndDate - date
						    SYSDATETIME(), -- StartTimestamp - datetime2(7)
						    SYSDATETIME(), -- EndTimestamp - datetime2(7)
						    SYSDATETIME(), -- UpdDt - datetime2(7)
						    '',            -- RecStatus - varchar(20)
						    '',            -- ShowStatus - varchar(20)
							SYSDATETIME(),
						    'D'             -- RecordState - char(1)
					    )
				END

				DECLARE		@sBOOKING_CHECKINSERVICE_StartLocation NVARCHAR(100),
							@sBOOKING_CHECKINSERVICE_ReceiptNo NVARCHAR(100),

							@sBOOKING_CHECKINSERVICE_FlightNo NVARCHAR(100),

							@sBOOKING_CHECKINSERVICE_DepartAirport NVARCHAR(100),
							@sBOOKING_CHECKINSERVICE_DepartDt NVARCHAR(100),	
							@sBOOKING_CHECKINSERVICE_ArrivalAirport NVARCHAR(100),	
							@sBOOKING_CHECKINSERVICE_ArrivalDt NVARCHAR(100),	
							@sBOOKING_CHECKINSERVICE_Quantity NVARCHAR(100),	


							@sBOOKING_CHECKINSERVICE_PaymentMethod NVARCHAR(100),	
							@sBOOKING_CHECKINSERVICE_TotalAmt NVARCHAR(100),
							@sBOOKING_CHECKINSERVICE_User NVARCHAR(100),	
					
							
						@sBOOKING_CHECKINSERVICE_Coordinator NVARCHAR(100),					
						@sBOOKING_CHECKINSERVICE_RefNo NVARCHAR(100),
						@sBOOKING_CHECKINSERVICE_Remark NVARCHAR(500),
						@sBOOKING_CHECKINSERVICE_CrtDt NVARCHAR(100),	
						@sBOOKING_CHECKINSERVICE_ExpDt NVARCHAR(100),
						@sBOOKING_CHECKINSERVICE_CreatedByName	NVARCHAR(100)

				
				SELECT	@sBOOKING_CHECKINSERVICE_StartLocation=ml.wTitle ,--出發地
						@sBOOKING_CHECKINSERVICE_DepartAirport=ma.wCName ,--出發機場
						@sBOOKING_CHECKINSERVICE_DepartDt=FORMAT( ebcs.wDepartDt, 'yyyy-MM-dd HH:mm')  ,--使用日期/時間
						@sBOOKING_CHECKINSERVICE_ArrivalAirport=mat.wCName ,--抵達機場
						@sBOOKING_CHECKINSERVICE_ArrivalDt=FORMAT( ebcs.wArrivalDt, 'yyyy-MM-dd HH:mm') ,--抵達時間
						@sBOOKING_CHECKINSERVICE_ReceiptNo=ebcs.wReceiptNo,--單號
						@sBOOKING_CHECKINSERVICE_Quantity=FORMAT(ROUND(ebcs.wQuantity,2,1),'0.##'),--數量
						@sBOOKING_CHECKINSERVICE_RefNo=eb.wRefNo,--預定編號
						@sBOOKING_CHECKINSERVICE_FlightNo=ebcs.wFlightNo,--航班,
						@sBOOKING_CHECKINSERVICE_User=eb.wUser,--領取人
						@sBOOKING_CHECKINSERVICE_PaymentMethod=mlpm.wTitle,--付款方式
						@sBOOKING_CHECKINSERVICE_TotalAmt=FORMAT(ROUND(ebcs.wTotalAmt,2,1),'0.##'),--總值
						@sBOOKING_CHECKINSERVICE_Remark=ebcs.wRemark,--備註
						@sBOOKING_CHECKINSERVICE_CreatedByName=mu.wCName,--經手人
						@sBOOKING_CHECKINSERVICE_CrtDt=FORMAT( ebcs.wCrtDt, 'yyyy-MM-dd')  ,--建立日期
						@sBOOKING_CHECKINSERVICE_ExpDt=FORMAT( eb.wExpDt, 'yyyy-MM-dd')  ,--完成日期
						@sBOOKING_CHECKINSERVICE_Coordinator=eb.wCoordinator,--要求客人
						@sAgentCodeIn = eb.wReqAgentCodeIn,
						@sStartDate = ebcs.wDepartDt,
						@sStartTimestamp = ebcs.wDepartDt,
						@sEndDate = ebcs.wArrivalDt,
						@sEndTimestamp = ebcs.wArrivalDt,
						@sUpdDt = ebcs.wUpdDt,
						@sCrtTimestamp = ebcs.wCrtDt,
						@sRecStatus = eb.wBookingStatus,
						@sShowStatus = (CASE WHEN eb.wBookingStatus IN ('NEW','TP') THEN 'PLANNING'
											WHEN eb.wBookingStatus IN ('P','OC') THEN 'INPROGRESS'
											WHEN eb.wBookingStatus IN ('CL') THEN 'CANCEL'
											ELSE 'CLOSED' END)
				FROM crm.dbo.eBookingCheckInService ebcs
				INNER JOIN crm.dbo.eBooking eb ON eb .RowID=ebcs.wBookingRid
				INNER JOIN crm.dbo.mAirport ma ON ma.RowID=ebcs.wDepartAirport
				LEFT JOIN crm.dbo.mLookUp mlpm ON mlpm.wCode=ebcs.wPaymentMethod AND mlpm.wLangCd=@sLangCd AND mlpm.wType='PAYMENT_TYPE'
				LEFT JOIN  CRM.dbo.mLookUp ml ON ml.wCode = ma.wCode AND ml.wLangCd =@sLangCd
				LEFT JOIN crm.dbo.mAirport mat ON mat.RowID=ebcs.wDestination
				LEFT JOIN  CRM.dbo.mLookUp mlp ON mlp.wCode = mat.wCode AND mlp.wLangCd =@sLangCd
				LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID=ebcs.wCrtBy
					WHERE ebcs.RowID=@sRefRID

				SET @sTitle=	N'流動登機｜'+ISNULL(@sBOOKING_CHECKINSERVICE_StartLocation,'')
				SET @sSubTitle=N'時間: '+ISNULL(@sBOOKING_CHECKINSERVICE_DepartDt,'')+'\n'+
								N'出發機場: '+ISNULL(@sBOOKING_CHECKINSERVICE_DepartAirport,'')+'\n'+
								N'客人: '+ISNULL(@sBOOKING_CHECKINSERVICE_Coordinator,'')+N' 數量: '+ISNULL(@sBOOKING_CHECKINSERVICE_Quantity,'')
				SET @sRemark=N'跟進編號: '+ISNULL(@sBOOKING_CHECKINSERVICE_RefNo,'')+'\n'+
							 N'航班: '+ISNULL(@sBOOKING_CHECKINSERVICE_FlightNo,'')+'\n'+
							 N'領取人: '+ISNULL(@sBOOKING_CHECKINSERVICE_User,'')+'\n'+
							 N'目的地: '+ISNULL(@sBOOKING_CHECKINSERVICE_ArrivalAirport,'')+'\n'+
							 N'抵達時間: '+ISNULL(@sBOOKING_CHECKINSERVICE_ArrivalDt,'')+'\n'+
							 N'付款方式: '+ISNULL(@sBOOKING_CHECKINSERVICE_PaymentMethod,'')+'\n'+
							 N'總價錢: '+ISNULL(@sBOOKING_CHECKINSERVICE_TotalAmt,'')+'\n'+
							 N'備註: '+ISNULL(@sBOOKING_CHECKINSERVICE_Remark,'')+'\n'+
							 N'跟進同事: '+ISNULL(@sBOOKING_CHECKINSERVICE_CreatedByName,'')+'\n'+
							 N'建立日期: '+ISNULL(@sBOOKING_CHECKINSERVICE_CrtDt,'')+'\n'+
							 N'完成日期: '+ISNULL(@sBOOKING_CHECKINSERVICE_ExpDt,'')
				/*
				***Title***
				流動登機｜{出發地}


				***SUBTITLE***
				時間: {使用日期/時間}\n單號: {單號}\n客人: {要求客人}  數量: {數量}


				***REMARK***
				跟進編號: {預定編號}\n航班: {航班}\n領取人: {領取人}\n目的地: {抵達機場}\n抵達時間: {抵達時間}\n付款方式: {付款方式}\n總價錢: {總值}\n備註: {備註}\n跟進同事: {經手人}\n建立日期: {建立日期}\n完成日期: {完成日期}

				*/

			END
			ELSE IF @pProcessCode = 'BOOKING_PICKUPSERVICE' 
			BEGIN --BOOKING_PICKUPSERVICE
				SET @sRecSource = 'CRM'
				SET @sRefTable = 'eBookingPickUpService'
				SET @sRefRID = @pRefRowID
				SET @sActivityType = 'BOOKING'
				SET @sSubType = 'PICKUPSERVICE'
				SET @sRecordState = 'I'

				IF (SELECT COUNT(1) FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID) > 0
				BEGIN 
					--SET @sRecordState = 'U'
					SELECT @sRowID = aa.RowID FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID
					INSERT INTO #tmpAgentActivity
						(
						    RowID,
						    CrtTimestamp,
						    AgentCodeIn,
						    RefTable,
						    RefRID,
						    RecSource,
						    ActivityType,
						    SubType,
						    Title,
						    SubTitle,
						    Remark,
						    StartDate,
						    EndDate,
						    StartTimestamp,
						    EndTimestamp,
						    UpdDt,
						    RecStatus,
						    ShowStatus,
							LastUpdDt,
						    RecordState
						)
						VALUES
						(   @sRowID,             -- RowID - bigint
						    SYSDATETIME(), -- CrtTimestamp - datetime2(7)
						    '',            -- AgentCodeIn - varchar(14)
						    '',            -- RefTable - varchar(50)
						    0,             -- RefRID - bigint
						    '',            -- RecSource - varchar(50)
						    '',            -- ActivityType - varchar(20)
						    '',            -- SubType - varchar(20)
						    N'',           -- Title - nvarchar(100)
						    N'',           -- SubTitle - nvarchar(200)
						    N'',           -- Remark - nvarchar(4000)
						    GETDATE(),     -- StartDate - date
						    GETDATE(),     -- EndDate - date
						    SYSDATETIME(), -- StartTimestamp - datetime2(7)
						    SYSDATETIME(), -- EndTimestamp - datetime2(7)
						    SYSDATETIME(), -- UpdDt - datetime2(7)
						    '',            -- RecStatus - varchar(20)
						    '',            -- ShowStatus - varchar(20)
							SYSDATETIME(),
						    'D'             -- RecordState - char(1)
					    )
				END
						
				DECLARE		@sBOOKING_PICKUPSERVICE_StartLocation NVARCHAR(100),

							@sBOOKING_PICKUPSERVICE_DepartAirport NVARCHAR(100),
							@sBOOKING_PICKUPSERVICE_DepartDt NVARCHAR(100),	
							@sBOOKING_PICKUPSERVICE_ArrivalAirport NVARCHAR(100),	
							@sBOOKING_PICKUPSERVICE_ArrivalDt NVARCHAR(100),	
							@sBOOKING_PICKUPSERVICE_Quantity NVARCHAR(100),	


							@sBOOKING_PICKUPSERVICE_PaymentMethod NVARCHAR(100),	
							@sBOOKING_PICKUPSERVICE_TotalAmt NVARCHAR(100),	
						
								
							@sBOOKING_PICKUPSERVICE_Coordinator NVARCHAR(100),					
							@sBOOKING_PICKUPSERVICE_RefNo NVARCHAR(100),
							@sBOOKING_PICKUPSERVICE_Remark NVARCHAR(500),
							@sBOOKING_PICKUPSERVICE_CrtDt NVARCHAR(100),	
							@sBOOKING_PICKUPSERVICE_ExpDt NVARCHAR(100),
							@sBOOKING_PICKUPSERVICE_CreatedByName	NVARCHAR(100)

				

				
				SELECT @sBOOKING_PICKUPSERVICE_StartLocation =ml.wTitle ,--出發地點
						@sBOOKING_PICKUPSERVICE_DepartAirport=ma.wCName ,--出發機場
						@sBOOKING_PICKUPSERVICE_DepartDt=FORMAT( ebps.wDepartDt, 'yyyy-MM-dd HH:mm') ,--出發日期
						@sBOOKING_PICKUPSERVICE_ArrivalAirport=mat.wCName ,--抵達機場
						@sBOOKING_PICKUPSERVICE_ArrivalDt=FORMAT( ebps.wArrivalDt, 'yyyy-MM-dd HH:mm') ,--抵達時間						
						@sBOOKING_PICKUPSERVICE_Quantity=ebps.wQuantity,--人數???
						@sBOOKING_PICKUPSERVICE_Coordinator=eb.wCoordinator,--要求客人
						@sBOOKING_PICKUPSERVICE_RefNo=eb.wRefNo,--預定編號
						@sBOOKING_PICKUPSERVICE_PaymentMethod=mlpm.wTitle,--付款方式
						@sBOOKING_PICKUPSERVICE_TotalAmt=FORMAT(ROUND(ebps.wTotalAmt,2,1),'0.##'),--總值
						@sBOOKING_PICKUPSERVICE_Remark=ebps.wRemark,--備註
						@sBOOKING_PICKUPSERVICE_CreatedByName=mu.wCName,--經手人
						@sBOOKING_PICKUPSERVICE_CrtDt=FORMAT( ebps.wCrtDt, 'yyyy-MM-dd'),--建立日期
						@sBOOKING_PICKUPSERVICE_ExpDt=FORMAT(eb.wExpDt, 'yyyy-MM-dd') ,--完成日期
						@sAgentCodeIn = eb.wReqAgentCodeIn,
						@sStartDate = ebps.wDepartDt,
						@sStartTimestamp = ebps.wDepartDt,
						@sEndDate = ebps.wArrivalDt,
						@sEndTimestamp = ebps.wArrivalDt,
						@sUpdDt = ebps.wUpdDt,
						@sCrtTimestamp = ebps.wCrtDt,
						@sRecStatus = eb.wBookingStatus,
						@sShowStatus = (CASE WHEN eb.wBookingStatus IN ('NEW','TP') THEN 'PLANNING'
											WHEN eb.wBookingStatus IN ('P','OC') THEN 'INPROGRESS'
											WHEN eb.wBookingStatus IN ('CL') THEN 'CANCEL'
											ELSE 'CLOSED' END)
				FROM crm.dbo.eBookingPickUpService ebps
				INNER JOIN crm.dbo.eBooking eb ON eb .RowID=ebps.wBookingRid
				left JOIN crm.dbo.mAirport ma ON ma.RowID=ebps.wDepartAirport				
				LEFT JOIN crm.dbo.mLookUp mlpm ON mlpm.wCode=ebps.wPaymentMethod AND mlpm.wLangCd=@sLangCd AND mlpm.wType='PAYMENT_TYPE'
				LEFT JOIN  CRM.dbo.mLookUp ml ON ml.wCode = ma.wCode AND ml.wLangCd =@sLangCd
				left JOIN crm.dbo.mAirport mat ON mat.RowID=ebps.wDestination
				LEFT JOIN  CRM.dbo.mLookUp mlp ON mlp.wCode = mat.wCode AND mlp.wLangCd =@sLangCd
				LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID=ebps.wCrtBy
				WHERE ebps.RowID=@sRefRID
				
				SET @sTitle=N'機場貴賓服務｜'+ISNULL(@sBOOKING_PICKUPSERVICE_StartLocation,'')
				SET @sSubTitle=N'時間: '+ISNULL(@sBOOKING_PICKUPSERVICE_DepartDt,'')+'\n'+
								N'出發地: '+ISNULL(@sBOOKING_PICKUPSERVICE_DepartAirport,'')+'\n'+
								N'客人: '+ISNULL(@sBOOKING_PICKUPSERVICE_Coordinator,'')+N' 數量: '+ISNULL(@sBOOKING_PICKUPSERVICE_Quantity,'')
				SET @sRemark =N'跟進編號: '+ISNULL(@sBOOKING_PICKUPSERVICE_RefNo,'')+'\n'+
								N'目的地: '+ISNULL(@sBOOKING_PICKUPSERVICE_ArrivalAirport,'')+'\n'+
								N'抵達時間: '+ISNULL(@sBOOKING_PICKUPSERVICE_ArrivalDt,'')+'\n'+
								N'付款方式: '+ISNULL(@sBOOKING_PICKUPSERVICE_PaymentMethod,'')+'\n'+
								N'總價錢: '+ISNULL(@sBOOKING_PICKUPSERVICE_TotalAmt,'')+'\n'+
								N'備註: '+ISNULL(@sBOOKING_PICKUPSERVICE_Remark,'')+'\n'+
								N'跟進同事: '+ISNULL(@sBOOKING_PICKUPSERVICE_CreatedByName,'')+'\n'+
								N'建立日期: '+ISNULL(@sBOOKING_PICKUPSERVICE_CrtDt,'')+'\n'+
								N'完成日期: '+ISNULL(@sBOOKING_PICKUPSERVICE_ExpDt,'')

				/*
				***Title***
				機場貴賓服務｜{出發地點}


				***SUBTITLE***
				時間: {出發日期}\n出發地: {出發機場}\n客人: {要求客人}  數量: {人數}


				***REMARK***
				跟進編號: {預定編號}\n目的地: {抵達機場}\n抵達時間: {抵達時間}\n付款方式: {付款方式}\n總價錢: {總值}\n備註: {備註}\n跟進同事: {經手人}\n建立日期: {建立日期}\n完成日期: {完成日期}

				*/


			END
			ELSE IF @pProcessCode = 'BOOKING_TOURGUIDE' 
			BEGIN --BOOKING_TOURGUIDE
				SET @sRecSource = 'CRM'
				SET @sRefTable = 'eBookingTourGuide'
				SET @sRefRID = @pRefRowID
				SET @sActivityType = 'BOOKING'
				SET @sSubType = 'TOURGUIDE'
				SET @sRecordState = 'I'

				IF (SELECT COUNT(1) FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID) > 0
				BEGIN 
					--SET @sRecordState = 'U'
					SELECT @sRowID = aa.RowID FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID
					INSERT INTO #tmpAgentActivity
						(
						    RowID,
						    CrtTimestamp,
						    AgentCodeIn,
						    RefTable,
						    RefRID,
						    RecSource,
						    ActivityType,
						    SubType,
						    Title,
						    SubTitle,
						    Remark,
						    StartDate,
						    EndDate,
						    StartTimestamp,
						    EndTimestamp,
						    UpdDt,
						    RecStatus,
						    ShowStatus,
							LastUpdDt,
						    RecordState
						)
						VALUES
						(   @sRowID,             -- RowID - bigint
						    SYSDATETIME(), -- CrtTimestamp - datetime2(7)
						    '',            -- AgentCodeIn - varchar(14)
						    '',            -- RefTable - varchar(50)
						    0,             -- RefRID - bigint
						    '',            -- RecSource - varchar(50)
						    '',            -- ActivityType - varchar(20)
						    '',            -- SubType - varchar(20)
						    N'',           -- Title - nvarchar(100)
						    N'',           -- SubTitle - nvarchar(200)
						    N'',           -- Remark - nvarchar(4000)
						    GETDATE(),     -- StartDate - date
						    GETDATE(),     -- EndDate - date
						    SYSDATETIME(), -- StartTimestamp - datetime2(7)
						    SYSDATETIME(), -- EndTimestamp - datetime2(7)
						    SYSDATETIME(), -- UpdDt - datetime2(7)
						    '',            -- RecStatus - varchar(20)
						    '',            -- ShowStatus - varchar(20)
							SYSDATETIME(),
						    'D'             -- RecordState - char(1)
					    )
				END

				DECLARE		
							@sBOOKING_TOURGUIDE_Region NVARCHAR(100),	
							@sBOOKING_TOURGUIDE_StartDt NVARCHAR(100),	
							@sBOOKING_TOURGUIDE_Lang NVARCHAR(100),	
							@sBOOKING_TOURGUIDE_Period NVARCHAR(100),	


							@sBOOKING_TOURGUIDE_Quantity NVARCHAR(100),	
							@sBOOKING_TOURGUIDE_PaymentMethod NVARCHAR(100),	
							@sBOOKING_TOURGUIDE_TotalAmt NVARCHAR(100),					
							@sBOOKING_TOURGUIDE_Coordinator NVARCHAR(100),					
							@sBOOKING_TOURGUIDE_RefNo NVARCHAR(100),
							@sBOOKING_TOURGUIDE_Remark NVARCHAR(500),
							@sBOOKING_TOURGUIDE_CrtDt NVARCHAR(100),	
							@sBOOKING_TOURGUIDE_ExpDt NVARCHAR(100),
							@sBOOKING_TOURGUIDE_User NVARCHAR(100),
							@sBOOKING_TOURGUIDE_CreatedByName	NVARCHAR(100)

				
				SELECT @sBOOKING_TOURGUIDE_Region= mlurg.wTitle ,--地區
					   @sBOOKING_TOURGUIDE_StartDt= FORMAT( ebtg.wStartDt, 'yyyy-MM-dd HH:mm') ,--開始時間
					   @sBOOKING_TOURGUIDE_Lang=mlul.wTitle,--語言	  
					   @sBOOKING_TOURGUIDE_Coordinator=eb.wCoordinator,--要求客人
					   @sBOOKING_TOURGUIDE_Period= ebtg.wPeriod,--時數
					   @sBOOKING_TOURGUIDE_RefNo=eb.wRefNo,--預定編號
					   @sBOOKING_TOURGUIDE_User=eb.wUser,--領取人
					   @sBOOKING_TOURGUIDE_PaymentMethod=mlpm.wTitle,--付款方式
					   @sBOOKING_TOURGUIDE_TotalAmt=FORMAT(ROUND(ebtg.wTotalAmt,2,1),'0.##'),--總值
					   @sBOOKING_TOURGUIDE_Remark=ebtg.wRemark,--備註
					   @sBOOKING_TOURGUIDE_CreatedByName=mu.wCName,--經手人
					   @sBOOKING_TOURGUIDE_CrtDt=FORMAT(ebtg.wCrtDt, 'yyyy-MM-dd') ,--建立日期
					   @sBOOKING_TOURGUIDE_ExpDt= FORMAT(eb.wExpDt, 'yyyy-MM-dd')  ,--	  完成日期
					   @sAgentCodeIn = eb.wReqAgentCodeIn,
					   @sStartDate = ebtg.wStartDt,
					   @sStartTimestamp = ebtg.wStartDt,
					   @sEndDate = ebtg.wStartDt,
					   @sEndTimestamp = ebtg.wStartDt,
					   @sUpdDt = ebtg.wUpdDt,
					   @sCrtTimestamp = ebtg.wCrtDt,
					   @sRecStatus = eb.wBookingStatus,
					   @sShowStatus = (CASE WHEN eb.wBookingStatus IN ('NEW','TP') THEN 'PLANNING'
											WHEN eb.wBookingStatus IN ('P','OC') THEN 'INPROGRESS'
											WHEN eb.wBookingStatus IN ('CL') THEN 'CANCEL'
											ELSE 'CLOSED' END)
				FROM crm.dbo.eBookingTourGuide ebtg
				INNER JOIN crm.dbo.eBooking eb ON eb.RowID=ebtg.wBookingRid				
				LEFT JOIN crm.dbo.mLookUp mlpm ON mlpm.wCode=ebtg.wPaymentMethod AND mlpm.wLangCd=@sLangCd AND mlpm.wType='PAYMENT_TYPE'
				LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID=ebtg.wCrtBy
				LEFT JOIN crm.dbo.mLookUp AS mlurg ON mlurg.wType = 'CITY' AND mlurg.wCode = ebtg.wRegion AND mlurg.wLangCd = @sLangCd
				LEFT JOIN crm.dbo.mLookUp AS mlul ON mlul.wType = 'SPEAK_LANG' AND mlul.wCode = ebtg.wLang AND mlul.wLangCd = @sLangCd
				WHERE ebtg.RowID=@pRefRowID
				
				SET @sTitle=N'導遊｜'+ISNULL(@sBOOKING_TOURGUIDE_Region,'')

				SET @sSubTitle=N'時間: '+ISNULL(@sBOOKING_TOURGUIDE_StartDt,'')+'\n'+
								N'內容: '+ISNULL(@sBOOKING_TOURGUIDE_Lang,'')+'\n'+
								N'客人: '+ISNULL(@sBOOKING_TOURGUIDE_Coordinator,'')+N' 時數: '+ISNULL(@sBOOKING_TOURGUIDE_Period,'')


				SET @sRemark=N'跟進編號: '+ISNULL(@sBOOKING_TOURGUIDE_RefNo,'')+'\n'+
							N'領取人: '+ISNULL(@sBOOKING_TOURGUIDE_User,'')+'\n'+
							N'付款方式: '+ISNULL(@sBOOKING_TOURGUIDE_PaymentMethod,'')+'\n'+
							N'總價錢: '+ISNULL(@sBOOKING_TOURGUIDE_TotalAmt,'')+'\n'+
							N'備註: '+ISNULL(@sBOOKING_TOURGUIDE_Remark,'')+'\n'+
							N'跟進同事: '+ISNULL(@sBOOKING_TOURGUIDE_CreatedByName,'')+'\n'+
							N'建立日期: '+ISNULL(@sBOOKING_TOURGUIDE_CrtDt,'')+'\n'+
							N'完成日期: '+ISNULL(@sBOOKING_TOURGUIDE_ExpDt,'')

				/*
				***Title***
				導遊｜{地區}


				***SUBTITLE***
				時間: {開始時間}\n內容: {語言}\n客人: {要求客人}  時數: {時數}


				***REMARK***
				跟進編號: {預定編號}\n領取人: {領取人}\n付款方式: {付款方式}\n總價錢: {總值}\n備註: {備註}\n跟進同事: {經手人}\n建立日期: {建立日期}\n完成日期: {完成日期}

				*/
			END
			ELSE IF @pProcessCode = 'BOOKING_YACHT' 
			BEGIN --BOOKING_YACHT
				SET @sRecSource = 'CRM'
				SET @sRefTable = ''
				SET @sRefRID = @pRefRowID
				SET @sActivityType = 'CONTACT'
				SET @sSubType = 'MD'
				SET @sRecordState = 'I'

				IF (SELECT COUNT(1) FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID) > 0
				BEGIN 
					--SET @sRecordState = 'U'
					SELECT @sRowID = aa.RowID FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID
					INSERT INTO #tmpAgentActivity
						(
						    RowID,
						    CrtTimestamp,
						    AgentCodeIn,
						    RefTable,
						    RefRID,
						    RecSource,
						    ActivityType,
						    SubType,
						    Title,
						    SubTitle,
						    Remark,
						    StartDate,
						    EndDate,
						    StartTimestamp,
						    EndTimestamp,
						    UpdDt,
						    RecStatus,
						    ShowStatus,
							LastUpdDt,
						    RecordState
						)
						VALUES
						(   @sRowID,             -- RowID - bigint
						    SYSDATETIME(), -- CrtTimestamp - datetime2(7)
						    '',            -- AgentCodeIn - varchar(14)
						    '',            -- RefTable - varchar(50)
						    0,             -- RefRID - bigint
						    '',            -- RecSource - varchar(50)
						    '',            -- ActivityType - varchar(20)
						    '',            -- SubType - varchar(20)
						    N'',           -- Title - nvarchar(100)
						    N'',           -- SubTitle - nvarchar(200)
						    N'',           -- Remark - nvarchar(4000)
						    GETDATE(),     -- StartDate - date
						    GETDATE(),     -- EndDate - date
						    SYSDATETIME(), -- StartTimestamp - datetime2(7)
						    SYSDATETIME(), -- EndTimestamp - datetime2(7)
						    SYSDATETIME(), -- UpdDt - datetime2(7)
						    '',            -- RecStatus - varchar(20)
						    '',            -- ShowStatus - varchar(20)
							SYSDATETIME(),
						    'D'             -- RecordState - char(1)
					    )
				END
				/*
				***Title***


				***SUBTITLE***
				

				***REMARK***

				*/
			END
			ELSE IF @pProcessCode = 'BOOKING_TRAIN' 
			BEGIN --BOOKING_TRAIN
				SET @sRecSource = 'CRM'
				SET @sRefTable = ''
				SET @sRefRID = @pRefRowID
				SET @sActivityType = 'CONTACT'
				SET @sSubType = 'MD'
				SET @sRecordState = 'I'

				IF (SELECT COUNT(1) FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID) > 0
				BEGIN 
					--SET @sRecordState = 'U'
					SELECT @sRowID = aa.RowID FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID
					INSERT INTO #tmpAgentActivity
						(
						    RowID,
						    CrtTimestamp,
						    AgentCodeIn,
						    RefTable,
						    RefRID,
						    RecSource,
						    ActivityType,
						    SubType,
						    Title,
						    SubTitle,
						    Remark,
						    StartDate,
						    EndDate,
						    StartTimestamp,
						    EndTimestamp,
						    UpdDt,
						    RecStatus,
						    ShowStatus,
							LastUpdDt,
						    RecordState
						)
						VALUES
						(   @sRowID,             -- RowID - bigint
						    SYSDATETIME(), -- CrtTimestamp - datetime2(7)
						    '',            -- AgentCodeIn - varchar(14)
						    '',            -- RefTable - varchar(50)
						    0,             -- RefRID - bigint
						    '',            -- RecSource - varchar(50)
						    '',            -- ActivityType - varchar(20)
						    '',            -- SubType - varchar(20)
						    N'',           -- Title - nvarchar(100)
						    N'',           -- SubTitle - nvarchar(200)
						    N'',           -- Remark - nvarchar(4000)
						    GETDATE(),     -- StartDate - date
						    GETDATE(),     -- EndDate - date
						    SYSDATETIME(), -- StartTimestamp - datetime2(7)
						    SYSDATETIME(), -- EndTimestamp - datetime2(7)
						    SYSDATETIME(), -- UpdDt - datetime2(7)
						    '',            -- RecStatus - varchar(20)
						    '',            -- ShowStatus - varchar(20)
							SYSDATETIME(),
						    'D'             -- RecordState - char(1)
					    )
				END
				/*
				***Title***


				***SUBTITLE***
				

				***REMARK***

				*/
			END 
			ELSE IF @pProcessCode = 'CONTACT_MEETUP' 
			BEGIN --MEETUP

				SET @sRecSource = 'CRM'
				SET @sRefTable = 'eContactTranParticipant'
				--SET @sRefRID = @pRefRowID
				SET @sActivityType = 'CONTACT'
				SET @sSubType = 'MEETUP'
				


					IF (SELECT COUNT(1) FROM SUNERP_Warehouse.dbo.AgentActivity AS aa 
						inner JOIN crm.dbo.eContactTranParticipant ectp ON  ectp.RowID = aa.RefRID AND ectp.wContactTranRid=@pRefRowID 
						WHERE aa.RefTable = @sRefTable AND aa.ActivityType='CONTACT' AND aa.SubType='MEETUP') > 0
					BEGIN 
					

						INSERT INTO #tmpAgentActivity
						(
						    RowID,
						    CrtTimestamp,
						    AgentCodeIn,
						    RefTable,
						    RefRID,
						    RecSource,
						    ActivityType,
						    SubType,
						    Title,
						    SubTitle,
						    Remark,
						    StartDate,
						    EndDate,
						    StartTimestamp,
						    EndTimestamp,
						    UpdDt,
						    RecStatus,
						    ShowStatus,
							LastUpdDt,
						    RecordState
						)
						SELECT aa.RowID,             -- RowID - bigint
								SYSDATETIME(), -- CrtTimestamp - datetime2(7)
								'',            -- AgentCodeIn - varchar(14)
								'',            -- RefTable - varchar(50)
								0,             -- RefRID - bigint
								'',            -- RecSource - varchar(50)
								'',            -- ActivityType - varchar(20)
								'',            -- SubType - varchar(20)
								N'',           -- Title - nvarchar(100)
								N'',           -- SubTitle - nvarchar(200)
								N'',           -- Remark - nvarchar(4000)
								GETDATE(),     -- StartDate - date
								GETDATE(),     -- EndDate - date
								SYSDATETIME(), -- StartTimestamp - datetime2(7)
								SYSDATETIME(), -- EndTimestamp - datetime2(7)
								SYSDATETIME(), -- UpdDt - datetime2(7)
								'',            -- RecStatus - varchar(20)
								'',            -- ShowStatus - varchar(20)
								SYSDATETIME(),
								'D'             -- RecordState - char(1)
					    FROM SUNERP_Warehouse.dbo.AgentActivity AS aa
						inner JOIN crm.dbo.eContactTranParticipant ectp ON  ectp.RowID = aa.RefRID AND ectp.wContactTranRid=@pRefRowID 
						WHERE  aa.RefTable = @sRefTable AND aa.ActivityType='CONTACT' AND aa.SubType='MEETUP'
					END


				DECLARE		@sCONTACT_MEETUP_Region NVARCHAR(40),	
							@sCONTACT_MEETUP_DeptName NVARCHAR(100),	
						    @sCONTACT_MEETUP_StartDT  NVARCHAR(100),	
							@sCONTACT_MEETUP_EndDT  NVARCHAR(100),	
							@sCONTACT_MEETUP_ContactTypeName  NVARCHAR(100),	
							@sCONTACT_MEETUP_ParticipantName NVARCHAR(1000),	
							@sCONTACT_MEETUP_RefNo NVARCHAR(100),	
							@sCONTACT_MEETUP_Location NVARCHAR(100),
							@sCONTACT_MEETUP_Category NVARCHAR(1000),
							@sCONTACT_MEETUP_Remark NVARCHAR(4000),
							@sCONTACT_MEETUP_wApproverName NVARCHAR(40),							
							@sCONTACT_MEETUP_Reason NVARCHAR(200),
							@sCONTACT_MEETUP_ExpAmount NVARCHAR(100),
							@sCONTACT_MEETUP_AssistantDt NVARCHAR(100),
							@sCONTACT_MEETUP_ApproverDt NVARCHAR(100),
							@sCONTACT_MEETUP_StaffName NVARCHAR(1000),
							@sCONTACT_MEETUP_Purpose NVARCHAR(50);
							

		
					;WITH cteParticipantList AS (
						SELECT  ctp.wContactTranRid, STRING_AGG(  CASE WHEN @sLangCd = 'en-GB' THEN a.wEName   ELSE a.wCName  END, '/') AS wParticipantName						
						  FROM     crm.dbo.eContactTranParticipant ctp
						  LEFT JOIN RollsMary.dbo.mUsr u ON u.RowID = ctp.wUpdBy
                          LEFT JOIN RollsMary.dbo.mUsr u_cb ON u_cb.RowID = ctp.wCrtBy
                          LEFT JOIN RollsMary.dbo.mAgent a ON a.wAgentCodeIn = ctp.wAgentCodeIn
						  WHERE   ctp.wContactTranRid = @pRefRowID
						  GROUP BY  ctp.wContactTranRid
					
					),
					cteStaffList AS (
						SELECT  ctu.wContactTranRid,
								STRING_AGG(  CASE WHEN @sLangCd = 'en-GB' THEN u_ctu.wName
                                     ELSE u_ctu.wCName
                                END ,'.') AS wUsrName
						
						 FROM     crm.dbo.eContactTranUsr ctu
                                LEFT JOIN RollsMary.dbo.mUsr u ON u.RowID = ctu.wUpdBy
                                LEFT JOIN RollsMary.dbo.mUsr u_cb ON u_cb.RowID = ctu.wCrtBy
                                LEFT JOIN RollsMary.dbo.mUsr u_ctu ON u_ctu.RowID = ctu.wUsrRid
                                LEFT JOIN RollsMary.dbo.mCompany c ON c.wCompNo = u_ctu.wCompNo
                                LEFT JOIN CRM.dbo.mLookUp lu ON lu.wType = 'DEPARTMENT'
                                                                AND lu.wLangCd = @sLangCd
                                                                AND lu.wCode = ctu.wDeptCd
						WHERE   ctu.wContactTranRid = @pRefRowID
						GROUP BY  ctu.wContactTranRid
					),
					cteCategoryList AS (						
							SELECT @pRefRowID AS wContactTranRid,STRING_AGG(ml.wTitle, ',') AS  Category FROM dbo.fnSplit((SELECT wCategoryCd FROM  crm.dbo.eContactTran WHERE RowID=@pRefRowID),',') split
							LEFT JOIN crm.dbo.mLookUp ml ON ml.wCode=split.item AND ml.wType='CONTACT_CATEGORY' AND ml.wLangCd=@sLangCd								
					)
					SELECT @sCONTACT_MEETUP_DeptName = dep.wCName,--接觸部門
						   @sCONTACT_MEETUP_StartDT=FORMAT( ect.wDateFrom, 'yyyy-MM-dd HH:mm'),--開始時間
						   @sCONTACT_MEETUP_EndDT =FORMAT( ect.wDateTo, 'yyyy-MM-dd HH:mm'),--結束時間
						   @sCONTACT_MEETUP_ContactTypeName=ect.wContactTypeName,--主題
						   @sCONTACT_MEETUP_ParticipantName=ctep.wParticipantName,--參與者
						   @sCONTACT_MEETUP_RefNo=ect.wRefNo,--編號
						   @sCONTACT_MEETUP_Location=ect.wLocation,--地點
						   --ect.wDeptCd,--部門
						   @sCONTACT_MEETUP_Category= ctecgl.Category,--類別
						   @sCONTACT_MEETUP_Reason =ect.wReason,--應酬原因
						   @sCONTACT_MEETUP_wApproverName=mu.wName,--批准經理
						   @sCONTACT_MEETUP_REGION=ml.wTitle,--地區
						   @sCONTACT_MEETUP_ExpAmount=FORMAT(ROUND(ect.wExpAmount,2,1),'0.##'),--花費金額
						   @sCONTACT_MEETUP_Remark=ect.wRemark,--備註
						   @sCONTACT_MEETUP_AssistantDt= FORMAT( ect.wAssistantDt, 'yyyy-MM-dd HH:mm')  ,--助理交報告日期
						   @sCONTACT_MEETUP_ApproverDt= FORMAT( ect.wApproverDt, 'yyyy-MM-dd HH:mm')   ,--經理交報告日期
						   @sCONTACT_MEETUP_StaffName= ctesl.wUsrName ,--參與員工
						   @sCONTACT_MEETUP_Purpose = mlp.wTitle, --效益
						   @sStartDate = ect.wDateTo,
						   @sStartTimestamp = ect.wDateTo,
						   @sEndDate = ect.wDateTo,
						   @sEndTimestamp = ect.wDateTo,
						   @sUpdDt = ect.wUpdDt,
						   @sCrtTimestamp = ect.wCrtDt,
						   @sRecStatus = ect.wStatus,
						   @sShowStatus = (CASE WHEN ect.wContactStatus IN ('PENDING') THEN 'PLANNING'
												WHEN ect.wContactStatus IN ('INPROGRESS') THEN 'INPROGRESS'
												WHEN ect.wContactStatus IN ('CANCELLED','FAIL') THEN 'CANCEL'
												ELSE 'CLOSED' END)	
					  	  FROM crm.dbo.eContactTran ect		
					LEFT JOIN cteParticipantList ctep ON ctep.wContactTranRid=ect.RowID
					LEFT JOIN cteStaffList ctesl ON ctesl.wContactTranRid=ect.RowID
					LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID=ect.wApprover
					LEFT JOIN CRM.dbo.mLookUp ml ON ml.wType='REGION' AND ml.wCode=ect.wRegion AND ml.wLangCd=@sLangCd				
					LEFT JOIN Rollsmary.dbo.mDepartment dep ON ect.wDeptCd=dep.wCode AND dep.wUserLineGrp=''
					LEFT JOIN cteCategoryList ctecgl ON ect.RowID=ctecgl.wContactTranRid
					LEFT JOIN  CRM.dbo.mLookUp mlp ON mlp.wType='CONTACT_PURPOSE'AND mlp.wCode=ect.wPurpose AND mlp.wLangCd=@sLangCd		
					WHERE    ect.RowID = @pRefRowID


				
				SET @sTitle=N'約會/接觸 ｜'+ISNULL(@sCONTACT_MEETUP_DeptName,'')

				SET @sSubTitle=N'時間：'+ISNULL(@sCONTACT_MEETUP_StartDT,'')+'\n'+
							   N'主題：'+ISNULL(@sCONTACT_MEETUP_ContactTypeName,'')+'\n'+
							   N'參與者：'+ISNULL(@sCONTACT_MEETUP_ParticipantName,'')
							  
				SET @sRemark=N'編號：'+ISNULL(@sCONTACT_MEETUP_RefNo,'') +'\n'+
								N'主題：'+ISNULL(@sCONTACT_MEETUP_ContactTypeName,'')+'\n'+
								N'地點：'+ISNULL(@sCONTACT_MEETUP_Location,'')+'\n'+
								N'部門：'+ISNULL(@sCONTACT_MEETUP_DeptName,'')+'\n'+
								N'類別：'+ISNULL(@sCONTACT_MEETUP_Category,'')+'\n'+
								N'應酬原因：'+ISNULL(@sCONTACT_MEETUP_Reason,'')+'\n'+
								N'效益：'+ISNULL(@sCONTACT_MEETUP_Purpose,'')+'\n'+
								N'開始時間：'+ISNULL(@sCONTACT_MEETUP_StartDT,'')+'\n'+
								N'結束時間：'+ISNULL(@sCONTACT_MEETUP_EndDT,'')+'\n'+
								N'批准經理：'+ISNULL(@sCONTACT_MEETUP_wApproverName,'')+'\n'+
								N'地區：'+ISNULL(@sCONTACT_MEETUP_REGION,'')+'\n'+
								N'花費金額：'+ISNULL(@sCONTACT_MEETUP_ExpAmount,'')+'\n'+
								N'備註：'+ISNULL(@sCONTACT_MEETUP_Remark,'')+'\n'+
								N'助理交報告日期：'+ISNULL(@sCONTACT_MEETUP_AssistantDt,'')+'\n'+
								N'經理交報告日期：'+ISNULL(@sCONTACT_MEETUP_ApproverDt,'')+'\n'+
								N'參與員工：'+ISNULL(@sCONTACT_MEETUP_StaffName,'')+'\n'+
								N'參與者：'+ISNULL(@sCONTACT_MEETUP_ParticipantName,'')



					INSERT INTO #tmpAgentActivity
					(
					    RowID,
					    CrtTimestamp,
					    AgentCodeIn,
					    RefTable,
					    RefRID,
					    RecSource,
					    ActivityType,
					    SubType,
					    Title,
					    SubTitle,
					    Remark,
					    StartDate,
					    EndDate,
					    StartTimestamp,
					    EndTimestamp,
					    UpdDt,
					    RecStatus,
					    ShowStatus,
						LastUpdDt,
					    RecordState
					)
					SELECT 
						0,
					    @sCrtTimestamp,
					    ectp.wAgentCodeIn ,
					    @sRefTable,
					    ectp.RowID,
					    @sRecSource,
					    @sActivityType,
					    @sSubType,
					    @sTitle,
					    @sSubTitle,
					    @sRemark,
					    @sStartDate,
					    @sEndDate,
					    @sStartTimestamp,
					    @sEndTimestamp,
					    @sUpdDt,
					    @sRecStatus,
					    @sShowStatus,
						@sLastUpdDt,
					    'I'
					 FROM crm.dbo.eContactTran ect 
					 INNER JOIN crm.dbo.eContactTranParticipant ectp ON ectp.wContactTranRid=ect.RowID
					 WHERE ect.RowID=@pRefRowID
					 
				/*
				***Title***
				約會/接觸 | {接觸部門}

				***SUBTITLE***
				時間：{開始時間}\\n主題：{主題}\\n參與者：{參與者} (如果有多個, 全部顯示 用 / 來區分)

				***REMARK***
				編號：{編號}\n
				主題：{主題}\n
				地點：{地點}\n
				部門：{部門}\n
				類別：{類別}\n
				應酬原因：{應酬原因}\n
				效益：{效益}\n
				開始時間：{開始時間}\n
				結束時間：{結束時間}\n
				批准經理：{批准經理}\n
				地區：{地區}\n
				花費金額：{花費金額}\n
				備註：{備註}\n
				助理交報告日期：{助理交報告日期}\n
				經理交報告日期：{經理交報告日期}\n
				參與員工：{參與員工}\n
				參與者：{參與者}\n

				*/
			END
			ELSE IF @pProcessCode = 'CONTACT_OTHER' 
			BEGIN --BOOKING_TRAIN
				SET @sRecSource = 'SUNERP'
				SET @sRefTable = 'OtherContact'
				SET @sRefRID = @pRefRowID
				SET @sActivityType = 'CONTACT'
				SET @sSubType = 'OTHER'
				SET @sRecordState = 'I'


				IF (SELECT COUNT(1) FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID) > 0
				BEGIN 
					--SET @sRecordState = 'U'
					SELECT @sRowID = aa.RowID FROM SUNERP_Warehouse.dbo.AgentActivity AS aa WHERE aa.RefTable = @sRefTable AND aa.RefRID = @sRefRID
					INSERT INTO #tmpAgentActivity
						(
						    RowID,
						    CrtTimestamp,
						    AgentCodeIn,
						    RefTable,
						    RefRID,
						    RecSource,
						    ActivityType,
						    SubType,
						    Title,
						    SubTitle,
						    Remark,
						    StartDate,
						    EndDate,
						    StartTimestamp,
						    EndTimestamp,
						    UpdDt,
						    RecStatus,
						    ShowStatus,
							LastUpdDt,
						    RecordState
						)
						VALUES
						(   @sRowID,             -- RowID - bigint
						    SYSDATETIME(), -- CrtTimestamp - datetime2(7)
						    '',            -- AgentCodeIn - varchar(14)
						    '',            -- RefTable - varchar(50)
						    0,             -- RefRID - bigint
						    '',            -- RecSource - varchar(50)
						    '',            -- ActivityType - varchar(20)
						    '',            -- SubType - varchar(20)
						    N'',           -- Title - nvarchar(100)
						    N'',           -- SubTitle - nvarchar(200)
						    N'',           -- Remark - nvarchar(4000)
						    GETDATE(),     -- StartDate - date
						    GETDATE(),     -- EndDate - date
						    SYSDATETIME(), -- StartTimestamp - datetime2(7)
						    SYSDATETIME(), -- EndTimestamp - datetime2(7)
						    SYSDATETIME(), -- UpdDt - datetime2(7)
						    '',            -- RecStatus - varchar(20)
						    '',            -- ShowStatus - varchar(20)
							SYSDATETIME(),
						    'D'             -- RecordState - char(1)
					    )
				END




				DECLARE @CONTACT_OTHER_AgentName nvarchar(100),
						@CONTACT_OTHER_LocationName nvarchar(100),
						@CONTACT_OTHER_UserCName nvarchar(100),
						@CONTACT_OTHER_DeptCName nvarchar(100),
						@CONTACT_OTHER_RecDate nvarchar(100),						
						@CONTACT_OTHER_FollowerList nvarchar(4000),
						@CONTACT_OTHER_Remark nvarchar(4000);						
					



				;WITH cteMainFollower AS (		
					SELECT maf.wAgentCodeIn,
					STRING_AGG(md.wCName+' - '+ mt.wName+' - '+ISNULL(mu.wCName,''),' ｜') AS followerList								
					FROM SUNERP.dbo.OtherContact oc 			
					INNER JOIN RollsMary.dbo.mAgentFollow maf ON oc.AgentCodeIn=maf.wAgentCodeIn  AND maf.wStatus='A'AND maf.wYearMth='' 
					INNER JOIN  RollsMary.dbo.mAgentFollowDtl mafd ON maf.RowID=mafd.wAgentFollowRid AND mafd.wStatus='A' AND mafd.wIsMainInCharge='Y'
					left JOIN RollsMary.dbo.mDepartment md ON md.RowID = maf.wDeptRid 
					LEFT JOIN RollsMary.dbo.mTeam mt ON mt.RowID=maf.wTeamRid
					LEFT JOIN RollsMary.dbo.mUsr mu ON mu.RowID=mafd.wUsrRid
					 WHERE oc.RowID=@sRefRID
					 GROUP BY maf.wAgentCodeIn
				)
				SELECT 		
					 @sAgentCodeIn=	oc.AgentCodeIn,
					 @CONTACT_OTHER_AgentName=ma.wCName,--戶口名稱
					 @CONTACT_OTHER_LocationName= CASE WHEN ISNULL(ml.wTitle,'')='' THEN oc.Location ELSE ml.wTitle END,--地點
					 @CONTACT_OTHER_UserCName=mu.wCName,--接觸員工名	
					 @CONTACT_OTHER_DeptCName=md.wCName,--接觸的部門	
					 @CONTACT_OTHER_RecDate=FORMAT( oc.RecDate, 'yyyy-MM-dd HH:mm') ,--聯絡日期
					 @CONTACT_OTHER_FollowerList=ctemf.followerList,--跟進人
					 @sStartDate = OC.RecDate,
					 @sStartTimestamp = oc.RecDate,
				--	 @sEndDate = oc.CrtTimestamp,
				--   @sEndTimestamp = oc.CrtTimestamp,
					 @sUpdDt = oc.UpdDT,
					 @sCrtTimestamp = oc.CrtTimestamp,
					 @sRecStatus = oc.RecStatus,					 
					 @sShowStatus = (CASE WHEN oc.RecStatus IN ('T') THEN 'CANCEL'
									ELSE 'CLOSED' END),
					 @CONTACT_OTHER_Remark=oc.Remark
				FROM sunerp.dbo.OtherContact oc
				LEFT JOIN cteMainFollower ctemf ON ctemf.wAgentCodeIn=oc.AgentCodeIn
				INNER JOIN RollsMary.dbo.mAgent ma	ON oc.AgentCodeIn = ma.wAgentCodeIn
				LEFT JOIN RollsMary.dbo.mUsr mu	ON oc.ContactBy = mu.RowID
				LEFT JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo = oc.CompNo
				LEFT JOIN RollsMary.dbo.mCage mc2 ON mc2.RowID = mc.RowID
				LEFT JOIN RollsMary.dbo.mLookUp ml ON ml.wCode=mc.wLocation AND ml.wType='COUNTRY'
				left JOIN RollsMary.dbo.mDepartment md ON md.wCode = mu.wDept AND md.wUserLineGrp = mu.wLineGrp
				WHERE oc.RecStatus = 'A' AND oc.RowID=@sRefRID


				SET @sTitle=N'接觸 ｜ '+ISNULL(@CONTACT_OTHER_DeptCName,'')

				SET @sSubTitle=N'戶口名稱:'+ISNULL(@CONTACT_OTHER_AgentName,'')+'\n' +
								N'聯絡日期:'+ISNULL( @CONTACT_OTHER_RecDate,'')+'\n' +
								N'內容:'+ ISNULL( @CONTACT_OTHER_Remark,'')

				SET @sRemark=N'戶口名稱:'+ISNULL(@CONTACT_OTHER_AgentName,'')+'\n'+
								N'聯絡日期:'+ ISNULL(@CONTACT_OTHER_RecDate,'')+'\n'+
								N'內容:' +ISNULL(@CONTACT_OTHER_Remark,'')+'\n'+
								N'地點:' +ISNULL(@CONTACT_OTHER_LocationName,'')+'\n'+
								N'接觸員工名:' +ISNULL(@CONTACT_OTHER_UserCName,'')+'\n'+
								N'接觸部門:' +ISNULL(@CONTACT_OTHER_DeptCName,'')
								

			/*
				***Title***
				接觸 |  {接觸的部門}		

				***SUBTITLE***
				"戶口名稱:陳大文{戶口名稱}\n 
				聯絡日期: 2019/11/15 08:00 {聯絡日期}\n 
				跟進人: 市場拓展部 - 菲-客戶推廣 - 趙依婷(主) | 貴賓服務及客戶關係發展部 - 馬尼拉 - 范瑞揚(主) {跟進人}"		

				***REMARK***
				戶口名稱:陳大文{戶口名稱}\n 
				聯絡日期: 2019/11/15 08:00{聯絡日期}\n 
				跟進人: 市場拓展部 - 菲-客戶推廣 - 趙依婷(主) | 貴賓服務及客戶關係發展部 - 馬尼拉 - 范瑞揚(主) {跟進人}
				地點: 利澳 {地點}
				接觸員工名: 陳大文 {接觸員工名}
				接觸部門: 市場拓展部 {接觸部門}
				*/
			END


		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

			IF(@pProcessCode NOT IN ('CONTACT_MD','GAMING_PIT','CONTACT_MEETUP')) BEGIN 
				INSERT INTO #tmpAgentActivity
				(
				    RowID,
				    CrtTimestamp,
				    AgentCodeIn,
				    RefTable,
				    RefRID,
				    RecSource,
				    ActivityType,
				    SubType,
				    Title,
				    SubTitle,
				    Remark,
				    StartDate,
				    EndDate,
				    StartTimestamp,
				    EndTimestamp,
				    UpdDt,
				    RecStatus,
				    ShowStatus,
					LastUpdDt,
				    RecordState
				)
				VALUES
				(   0 ,
					@sCrtTimestamp ,
					@sAgentCodeIn ,
					@sRefTable,
					@sRefRID ,
					@sRecSource ,
					@sActivityType ,
					@sSubType,
					@sTitle ,
					@sSubTitle ,
					@sRemark ,
					@sStartDate ,
					@sEndDate ,
					@sStartTimestamp,
					@sEndTimestamp ,
					@sUpdDt ,
					@sRecStatus ,
					@sShowStatus ,
					@sLastUpdDt,
					'I' 
				 )
			END
			
			SET @sAgentActivityJson = (
				SELECT 
					RowID,
				    CrtTimestamp,
				    AgentCodeIn,
				    RefTable,
				    RefRID,
				    RecSource,
				    ActivityType,
				    SubType,
				    Title,
				    REPLACE(ISNULL(SubTitle,''), '\n', CHAR(10)) AS SubTitle,
				    REPLACE(ISNULL(Remark,''), '\n', CHAR(10)) AS Remark,
				    StartDate,
				    EndDate,
				    StartTimestamp,
				    EndTimestamp,
				    UpdDt,
				    RecStatus,
				    ShowStatus,
					LastUpdDt,
				    RecordState
				FROM #tmpAgentActivity AS taa
				FOR JSON PATH
				)

			EXEC SUNERP_Warehouse.spa.SetAgentActivity @pBaseJson = N'',             -- nvarchar(max)
			                                           @pJson = @sAgentActivityJson,                 -- nvarchar(max)
			                                           @pMainCompNo = 99,             -- int
			                                           @pIsReturnRID = 'N',           -- char(1)
			                                           @pErrCode = @pErrCode OUTPUT, -- int
			                                           @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			

			--INSERT INTO SUNERP_Warehouse.dbo.AgentActivity
			--(
			--    CrtTimestamp,
			--    AgentCodeIn,
			--    RefTable,
			--    RefRID,
			--    RecSource,
			--    ActivityType,
			--    SubType,
			--    Title,
			--    SubTitle,
			--    Remark,
			--    StartDate,
			--    EndDate,
			--    StartTimestamp,
			--    EndTimestamp,
			--    UpdDt,
			--    RecStatus
			--)
			--VALUES
			--(   @sNow, -- CrtTimestamp - datetime2(7)
			--    @sAgentCodeIn,            -- AgentCodeIn - varchar(14)
			--    @sRefTable,            -- RefTable - varchar(50)
			--    @sRefRID,             -- RefRID - bigint
			--    @sRecSource,            -- Source - varchar(50)
			--    @sActivityType,            -- ActivityType - varchar(20)
			--    @sSubType,            -- SubType - varchar(20)
			--    @sTitle,           -- Title - nvarchar(100)
			--    @sSubTitle,           -- SubTitle - nvarchar(200)
			--    @sRemark,           -- Remark - nvarchar(4000)
			--    @sStartDate,     -- StartDate - date
			--    @sEndDate,     -- EndDate - date
			--    @sSartTimestamp, -- StartTimestamp - datetime2(7)
			--    @sEndTimestamp, -- EndTimestamp - datetime2(7)
			--    @sNow, -- UpdDt - datetime2(7)
			--    @sRecStatus             -- RecStatus - char(1)
			--)

			--SELECT @sRemark
			
		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
    		COMMIT
		END
		--EXEC SUNERP_Warehouse.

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
       
	   


    END CATCH

END
GO
