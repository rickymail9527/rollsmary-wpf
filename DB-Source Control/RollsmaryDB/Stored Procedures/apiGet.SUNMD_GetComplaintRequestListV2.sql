SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUNMD_GetComplaintRequestListV2]
    @pADAccount     VARCHAR(40),
    @pIncludeReaded CHAR(1) = 'Y', -- 是否包含已讀過
    @pErrCode       INT OUTPUT,
    @pErrMsg        NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;

        -- dbml
        -----------------------------------
        --DECLARE @vResult TABLE ( wValue XML );
        --SELECT * FROM @vResult;
        -----------------------------------

        -- 新記錄開始計算時間
        DECLARE @pStartDt DATETIME2(7) = '2019-04-26';

        SET @pErrCode = 0;
        SET @pErrMsg = '';
        SET @pADAccount = NULLIF(@pADAccount, '');
        SET @pIncludeReaded = IIF(@pIncludeReaded = 'N', 'N', 'Y');
        
        IF NULLIF(@pErrMsg, '') IS NULL AND @pADAccount IS NULL
            SET @pErrMsg = N'adAccount is null or empty.'

        IF NULLIF(@pErrMsg, '') IS NULL AND NOT EXISTS (SELECT 1 FROM dbo.mUsr WHERE wADAccount = @pADAccount COLLATE Chinese_PRC_CS_AI) -- 區分大小寫
            SET @pErrMsg = N'adAccount doesn''t exist.'

        IF NULLIF(@pErrMsg, '') IS NOT NULL
            SET @pErrCode = 50001;

        IF NULLIF(@pErrMsg, '') IS NULL
        BEGIN
            -- 戶口級別
            --------------------------------------------------------------------------------
            DECLARE @vAccountType TABLE (
                wCode       VARCHAR(30) PRIMARY KEY,
                wTitle      NVARCHAR(50),
                wBgColor    CHAR(7),
                wFontColor  CHAR(7)
            );
            INSERT INTO @vAccountType(wCode, wTitle, wBgColor, wFontColor)
            SELECT wCode, wTitle, wBackground, wForeground FROM CRM.dbo.fnGetAgentAccountType('zh-TW');
	        --------------------------------------------------------------------------------

            -- 戶口類型
            --------------------------------------------------------------------------------
            DECLARE @vAgentType TABLE (
                wCode       VARCHAR(30) PRIMARY KEY,
                wTitle      NVARCHAR(50),
                wBgColor    CHAR(7),
                wFontColor  CHAR(7)
            );
            INSERT INTO @vAgentType(wCode, wTitle, wBgColor, wFontColor)
            SELECT wCode, wTitle, wBackground, wForeground FROM CRM.dbo.fnGetAgentType('zh-TW');
            --------------------------------------------------------------------------------

            -- 戶口身份
            --------------------------------------------------------------------------------
            DECLARE @vAgentIdentityType TABLE (
                wCode       VARCHAR(30) PRIMARY KEY,
                wTitle      NVARCHAR(50),
                wBgColor    CHAR(7),
                wFontColor  CHAR(7)
            );
            INSERT INTO @vAgentIdentityType(wCode, wTitle, wBgColor, wFontColor)
            SELECT wCode, wTitle, wBackground, wForeground FROM CRM.dbo.fnGetAgentIdentityType('zh-TW');
            --------------------------------------------------------------------------------

            -- 戶口跟進人
            -------------------------------------------------------------------------------
            CREATE TABLE #vTeam (RowID BIGINT PRIMARY KEY);
            CREATE TABLE #vAgentFollowUsr( wTeamRid BIGINT, wUsrRid BIGINT, PRIMARY KEY(wTeamRid, wUsrRid) );
            
            -- 如果wRole=MEMBER，只可以查看自己跟進戶口的情況
            -- 如果wRole<>MEMBER，可以查看組的所有成員跟進戶口的情況
            -- 此處tTeam用來判斷是否可以查看整個組的情況，如果沒有組，那只能查看自己的跟進情況
            INSERT INTO #vTeam( RowID )
            SELECT tm.wTeamRID
            FROM dbo.eTeamMembers tm
            INNER JOIN dbo.mUsr mu ON mu.RowID = tm.wUsrRID
            WHERE tm.wStatus = 'A'
                AND tm.wYearMth = ''
                AND tm.wRole IN ('LEADER', 'MANAGER', 'MANAGEMENT')
                AND mu.wStatus <> 'DELETED'
                AND mu.wADAccount = @pADAccount
            GROUP BY tm.wTeamRID;

            INSERT INTO #vAgentFollowUsr( wTeamRid, wUsrRid )
            SELECT tm.wTeamRID, tm.wUsrRID
            FROM dbo.eTeamMembers tm
            INNER JOIN dbo.mUsr mu ON mu.RowID = tm.wUsrRID
            LEFT JOIN  #vTeam t ON t.RowID = tm.wTeamRID
            WHERE tm.wStatus = 'A'
                AND tm.wYearMth = ''
                AND mu.wStatus <> 'DELETED'
                AND (mu.wADAccount = @pADAccount OR t.RowID IS NOT NULL) -- 如果ADAccount只是普通員工，t.RowID IS NULL
            GROUP BY tm.wTeamRID, tm.wUsrRID;
            ---------------------------------------------------------------------------------
            
            -- 員工跟進戶口
            -------------------------------------------------------------------------------
            CREATE TABLE #vFollowAgent (wAgentCodeIn VARCHAR(14) PRIMARY KEY );

            INSERT INTO #vFollowAgent(wAgentCodeIn)
            SELECT af.wAgentCodeIn
            FROM dbo.mAgentFollow af
            INNER JOIN dbo.mAgentFollowDtl afd ON afd.wAgentFollowRid = af.RowID
            INNER JOIN dbo.mDepartment md ON md.RowID = af.wDeptRid AND md.wActive = 'A'
            INNER JOIN #vAgentFollowUsr mu ON mu.wTeamRid = af.wTeamRid AND mu.wUsrRid = afd.wUsrRid
            WHERE af.wStatus = 'A' AND af.wYearMth = ''
                AND afd.wStatus = 'A' AND afd.wYearMth = ''
            GROUP BY af.wAgentCodeIn;
            -------------------------------------------------------------------------------
            
            -- 投訴/需求
            CREATE TABLE #vRequestResult (
                wAgentCodeIn          VARCHAR(14),
                RowID                 BIGINT,
                wLogRid               BIGINT,
                wType                 VARCHAR(30),
                wRefNo                VARCHAR(30),
                wTitle                NVARCHAR(4000),
                wRemark               NVARCHAR(4000),
                wNewStatus            NVARCHAR(30),
                wOldStatus            NVARCHAR(30),
                wCrtDt                VARCHAR(30),
                wUpdDt                VARCHAR(30),
                wUpdUsrId             VARCHAR(30),
                wUpdUsrCName          NVARCHAR(50),
                wIsNew                CHAR(1)
            );

            -- 投訴/需求
            CREATE TABLE #vResult ( RowID BIGINT PRIMARY KEY, wNewActionLogRid BIGINT, wOldActionLogRid BIGINT);

            -- 已讀訊息
            CREATE TABLE #vReadActionLogResult(RowID BIGINT PRIMARY KEY, wLatestActionLogRid BIGINT, wLatestDt DATETIME2(7));

            -- 需求
            -----------------------------------------------------------------------
            DELETE FROM #vResult;
            DELETE FROM #vReadActionLogResult;

            -- 跟進戶口相關的意見記錄
            INSERT INTO #vResult( RowID ) -- eAdvice.RowID
            SELECT a.RowID
	        FROM CRM.dbo.eAdvice a
	        INNER JOIN #vFollowAgent va ON va.wAgentCodeIn = a.wAgentCodeIn
	        WHERE a.wStatus = 'A';
            
            -- 最近瀏覽歷史
            INSERT INTO #vReadActionLogResult (
                RowID,
                wLatestActionLogRid,
                wLatestDt
            )
            SELECT  r_log.wTableRid,    -- eAdvice.RowID
                    r_log.wLatestLogRid,
                    r_log.wLatestDt
            FROM CRM.dbo.eUserReadLog r_log
            INNER JOIN #vResult r ON r.RowID = r_log.wTableRid
            WHERE r_log.wTable = 'eAdvice'
                AND r_log.wADAccount = @pADAccount;

            -- 最后一次修改、最近一次瀏覽
            UPDATE r
            Set wNewActionLogRid = (SELECT MAX(a_log.RowID) -- eAdvice瀏覽后最後一次修改
                                    FROM CRM.dbo.eAdviceActionLog a_log 
                                    LEFT JOIN #vReadActionLogResult r_log ON r_log.RowID = a_log.wAdviceRid 
                                    WHERE a_log.wRecStatus = 'A'
                                        AND a_log.wAdviceRid = r.RowID
                                        AND (r_log.RowID IS NULL OR a_log.RowID >= r_log.wLatestActionLogRid)),
                wOldActionLogRid = (SELECT MAX(a_log.RowID) -- eAdvice瀏覽前最後一次修改
                                    FROM CRM.dbo.eAdviceActionLog a_log 
                                    LEFT JOIN #vReadActionLogResult r_log ON r_log.RowID = a_log.wAdviceRid 
                                    WHERE a_log.wRecStatus = 'A'
                                        AND a_log.wAdviceRid = r.RowID
                                        AND (r_log.RowID IS NOT NULL AND a_log.RowID <= r_log.wLatestActionLogRid))
            FROM #vResult r;
            
            -- 沒有寫到ActionLog的記錄不顯示
            DELETE FROM #vResult WHERE ISNULL(wNewActionLogRid, 0) <= 0;

            INSERT INTO #vRequestResult (
                wAgentCodeIn,
                RowID, 
                wLogRid,
                wType,
                wRefNo,
                wTitle,
                wRemark,
                wNewStatus,
                wOldStatus,
                wCrtDt,
                wUpdDt,
                wUpdUsrId,
                wUpdUsrCName,
                wIsNew
            )
            SELECT a.wAgentCodeIn,
		           a.RowID,
                   r.wNewActionLogRid,
                   wType = 'REQUEST',
                   a.wRefNo,
                   wTitle = a.wAim,
                   wRemark = a.wContent,
		           wNewStatus = a.wAdviceStatus,
                   wOldStatus = ISNULL(old.wAdviceStatus, ''),
                   wCrtDt = FORMAT(a.wCrtDt, 'yyyy-MM-dd HH:mm:ss.fffffff'),
		           wUpdDt = FORMAT(a.wUpdDt, 'yyyy-MM-dd HH:mm:ss.fffffff'),
		           wUpdUsrId = mu.wUsrId,
                   wUpdUsrCName = mu.wCName,
                   wIsNew = IIF(r.wNewActionLogRid <> ISNULL(r.wOldActionLogRid, 0) AND a.wUpdDt >= @pStartDt, 'Y', 'N')
	       FROM CRM.dbo.eAdvice a
	       INNER JOIN #vResult r ON r.RowID = a.RowID
           LEFT JOIN CRM.dbo.eAdviceActionLog old ON old.RowID = r.wOldActionLogRid
           LEFT JOIN dbo.mUsr mu ON mu.RowID = a.wUpdBy
           WHERE ( @pIncludeReaded = 'Y' OR r.wNewActionLogRid <> ISNULL(r.wOldActionLogRid, 0) );
            -----------------------------------------------------------------------

            -- 投訴
            -----------------------------------------------------------------------
            DELETE FROM #vResult;
            DELETE FROM #vReadActionLogResult;

            -- 跟進戶口相關的投訴記錄
            INSERT INTO #vResult( RowID ) -- eComplaint.RowID
            SELECT c.RowID
	        FROM CRM.dbo.eComplaint c
	        INNER JOIN #vFollowAgent va ON va.wAgentCodeIn = c.wAgentCodeIn
	        WHERE c.wStatus = 'A';
            
            -- 最近瀏覽歷史
            INSERT INTO #vReadActionLogResult (
                RowID,
                wLatestActionLogRid,
                wLatestDt
            )
            SELECT  r_log.wTableRid,    -- eComplaint.RowID
                    r_log.wLatestLogRid,
                    r_log.wLatestDt
            FROM CRM.dbo.eUserReadLog r_log
            INNER JOIN #vResult r ON r.RowID = r_log.wTableRid
            WHERE r_log.wTable = 'eComplaint'
                AND r_log.wADAccount = @pADAccount;

            -- 最后一次修改、最近一次瀏覽
            UPDATE r
            Set wNewActionLogRid = (SELECT MAX(c_log.RowID) -- eComplaint瀏覽后最後一次修改
                                    FROM CRM.dbo.eComplaintActionLog c_log 
                                    LEFT JOIN #vReadActionLogResult r_log ON r_log.RowID = c_log.wComplaintRid
                                    WHERE c_log.wRecStatus = 'A'
                                        AND c_log.wComplaintRid = r.RowID
                                        AND (r_log.RowID IS NULL OR c_log.RowID >= r_log.wLatestActionLogRid)),
                wOldActionLogRid = (SELECT MAX(c_log.RowID) -- eComplaint瀏覽前最後一次修改
                                    FROM CRM.dbo.eComplaintActionLog c_log 
                                    LEFT JOIN #vReadActionLogResult r_log ON r_log.RowID = c_log.wComplaintRid
                                    WHERE c_log.wRecStatus = 'A'
                                        AND c_log.wComplaintRid = r.RowID
                                        AND (r_log.RowID IS NOT NULL AND c_log.RowID <= r_log.wLatestActionLogRid))
            FROM #vResult r;
            
            -- 沒有寫到ActionLog的記錄不顯示
            DELETE FROM #vResult WHERE ISNULL(wNewActionLogRid, 0) <= 0;

            INSERT INTO #vRequestResult (
                wAgentCodeIn,
                RowID, 
                wLogRid,
                wType,
                wRefNo,
                wTitle,
                wRemark,
                wNewStatus,
                wOldStatus,
                wCrtDt,
                wUpdDt,
                wUpdUsrId,
                wUpdUsrCName,
                wIsNew
            )
            SELECT c.wAgentCodeIn,
                   c.RowID,
                   r.wNewActionLogRid,
                   wType = 'COMPLAINT',
                   c.wRefNo,
                   wTitle = c.wIntroduction,
                   wRemark = c.wContent,
                   wNewStatus = c.wComplaintStatus,   
                   wOldStatus = ISNULL(old.wComplaintStatus, ''),
                   wCrtDt = FORMAT(c.wCrtDt, 'yyyy-MM-dd HH:mm:ss.fffffff'),
                   wUpdDt = FORMAT(c.wUpdDt, 'yyyy-MM-dd HH:mm:ss.fffffff'),
                   wUpdUsrId = mu.wUsrId,
                   wUpdUsrCName = mu.wCName,
                   wIsNew = IIF(r.wNewActionLogRid <> ISNULL(r.wOldActionLogRid, 0) AND c.wUpdDt >= @pStartDt, 'Y', 'N')
            FROM CRM.dbo.eComplaint c 
            INNER JOIN #vResult r ON r.RowID = c.RowID
            LEFT JOIN CRM.dbo.eComplaintActionLog old ON old.RowID = r.wOldActionLogRid
            LEFT JOIN dbo.mUsr mu ON mu.RowID = c.wUpdBy
            WHERE ( @pIncludeReaded = 'Y' OR r.wNewActionLogRid <> ISNULL(r.wOldActionLogRid, 0) );
            -----------------------------------------------------------------------

            -- 戶口身份（只需要取有投訴/需求的戶口）
            -----------------------------------------------------------------------
            CREATE TABLE #vAgentIdentity (
                wAgentCodeIn    VARCHAR(14) PRIMARY KEY,
                wShareLevel     INT,
                wAgentLevel     INT,
                wAgentType      VARCHAR(15),
                wDirectCredit   CHAR(1),
                wIsDownLevel    CHAR(1),
                wIsCapital      CHAR(1),
                wIsCredit       CHAR(1),
                wAgentIdentity  VARCHAR(20)
            );

            DECLARE @vXML XML;
            SET @vXML = (SELECT wAgentCodeIn FROM #vRequestResult GROUP BY wAgentCodeIn FOR XML RAW('Record'), ROOT('DataSet'));
            
            INSERT INTO #vAgentIdentity 
            SELECT  wAgentCodeIn,
                    wShareLevel,
	                wAgentLevel,
	                wAgentType,
	                wDirectCredit,
	                wIsDownLevel,
	                wIsCapital,
                    wIsCredit,
	                wAgentIdentity
            FROM dbo.fnGetMultiAgentIdentity(@vXML);
            -----------------------------------------------------------------------

            CREATE TABLE #vAgentResult (
                wAgentCodeIn          VARCHAR(14) PRIMARY KEY,
                wAgentCode_Display    NVARCHAR(30),
                wAgentCName           NVARCHAR(50) ,
                wNickName             NVARCHAR(50),
                wMDBossCName          NVARCHAR(50),
                wMDBossNickName       NVARCHAR(50),
                wAgentLevel           NVARCHAR(50),
                wAgentLevelBgColor    VARCHAR(10),
                wAgentLevelFontColor  VARCHAR(10),
                wAgentType            NVARCHAR(50),
                wAgentTypeBgColor     VARCHAR(10),
                wAgentTypeFontColor   VARCHAR(10)
            );

            CREATE TABLE #vAgentIdentityResult (
                wAgentCodeIn          VARCHAR(14),
                wDept                 NVARCHAR(50),
                wType                 VARCHAR(50),
                wTypeName             NVARCHAR(50),
                wBgColor              VARCHAR(10),
                wFontColor            VARCHAR(10)
            );

            INSERT INTO #vAgentResult(
                wAgentCodeIn,
                wAgentCode_Display,
                wAgentCName,
                wNickName,
                wMDBossCName,
                wMDBossNickName,
                wAgentLevel,
                wAgentLevelBgColor,
                wAgentLevelFontColor,
                wAgentType,
                wAgentTypeBgColor,
                wAgentTypeFontColor
            )
            SELECT  wAgentCodeIn,
                    wAgentCode_Display,
                    wAgentCName,
                    wNickName,
                    wMDBossCName,
                    wMDBossNickName,
                    wAgentLevel,
                    wAgentLevelBgColor,
                    wAgentLevelFontColor,
                    wAgentType,
                    wAgentTypeBgColor,
                    wAgentTypeFontColor
            FROM ( -- 如果戶口下有多個MDBOSS，只取第一個，live時不時會出現多個的情況
                SELECT  RowNum = ROW_NUMBER() OVER (PARTITION BY ma.wAgentCodeIn ORDER BY ma.wAgentCodeIn),
                        ma.wAgentCodeIn, 
                        ma.wAgentCode_Display,
                        wAgentCName          = ma.wCName,
                        wNickName            = ma.wNickName,
                        wMDBossCName         = ISNULL(lvl.wCName, ''),
                        wMDBossNickName      = ISNULL(lvl.wNickName, ''),
                        wAgentLevel          = ISNULL(vat.wTitle, ''),
                        wAgentLevelBgColor   = ISNULL(vat.wBgColor, ''),
                        wAgentLevelFontColor = ISNULL(vat.wFontColor, ''),
                        wAgentType           = ISNULL(vai.wTitle, ''),
                        wAgentTypeBgColor    = ISNULL(vai.wBgColor, ''),
                        wAgentTypeFontColor  = ISNULL(vai.wFontColor , '')
            FROM #vAgentIdentity ai -- 不Select那些沒有投訴/需求的戶口
            INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = ai.wAgentCodeIn
            LEFT JOIN dbo.mAgent lvl ON ma.wAgentCodeIn = lvl.wUpLvlAgentCodeIn AND lvl.wAuthIdentity = 'MDBOSS' AND lvl.wType = 'AUTH' AND lvl.wStatus = 'A'
            LEFT JOIN @vAccountType vat ON vat.wCode = ma.wAccountType
            LEFT JOIN @vAgentType vai ON vai.wCode = ai.wAgentIdentity
            ) tmp WHERE tmp.RowNum = 1;

            -- 戶口身份
            INSERT INTO #vAgentIdentityResult(
                wAgentCodeIn,
                wDept,
                wType,
                wTypeName,
                wBgColor,
                wFontColor
            )
            SELECT  a.wAgentCodeIn,
                    wDept       = ISNULL(NULLIF(md.wDeptCode_CRM, ''), md.wCode),
                    wType       = mai.wType,
                    wTypeName   = ISNULL(vait.wTitle, ''),
                    wBgColor    = ISNULL(vait.wBgColor, ''),
                    wFontColor  = ISNULL(vait.wFontColor, '')
            FROM dbo.mAgentIdentity mai
            INNER JOIN #vAgentResult a ON a.wAgentCodeIn= mai.wAgentCodeIn
            LEFT JOIN dbo.mDepartment md ON md.RowID = mai.wDeptRid
            LEFT JOIN @vAgentIdentityType vait ON vait.wCode = mai.wType
            WHERE mai.wValue = 'Y';

            SET @vXML = (
                SELECT a.wAgentCodeIn,
                       a.wAgentCode_Display,
                       a.wAgentCName,
                       a.wNickName,
                       a.wMDBossCName,
                       a.wMDBossNickName,
                       a.wAgentLevel,
                       a.wAgentLevelBgColor,
                       a.wAgentLevelFontColor,
                       a.wAgentType,
                       a.wAgentTypeBgColor,
                       a.wAgentTypeFontColor,
                       (SELECT ai.wDept,
                               ai.wType,
                               ai.wTypeName,
                               ai.wBgColor,
                               ai.wFontColor 
                        FROM #vAgentIdentityResult ai 
                        WHERE ai.wAgentCodeIn = a.wAgentCodeIn
                        FOR XML RAW('AgentIdentity'), TYPE, ROOT('AgentIdentityLst')),
                        (SELECT r.RowID,
                                r.wLogRid,
                                r.wType,
                                r.wRefNo,
                                r.wTitle,
                                r.wRemark,
                                r.wNewStatus,
                                r.wOldStatus,
                                r.wCrtDt,
                                r.wUpdDt,
                                r.wUpdUsrId,
                                r.wUpdUsrCName,
                                r.wIsNew
                        FROM #vRequestResult r 
                        WHERE r.wAgentCodeIn = a.wAgentCodeIn 
                        FOR XML RAW('ComplaintRequest'), TYPE, ROOT('ComplaintRequestLst'))
                FROM #vAgentResult a
                FOR XML RAW('Result'), ROOT('ResultLst')
            );

            SELECT wValue = @vXML;
        END

        IF OBJECT_ID('tempdb..#vTeam') IS NOT NULL
            DROP TABLE #vTeam;

        IF OBJECT_ID('tempdb..#vAgentFollowUsr') IS NOT NULL
            DROP TABLE #vAgentFollowUsr;

        IF OBJECT_ID('tempdb..#vFollowAgent') IS NOT NULL
            DROP TABLE #vFollowAgent;

        IF OBJECT_ID('tempdb..#vRequestResult') IS NOT NULL
            DROP TABLE #vRequestResult;

        IF OBJECT_ID('tempdb..#vAgentIdentity') IS NOT NULL
            DROP TABLE #vAgentIdentity;

        IF OBJECT_ID('tempdb..#vResult') IS NOT NULL
            DROP TABLE #vResult;

        IF OBJECT_ID('tempdb..#vReadActionLogResult') IS NOT NULL
            DROP TABLE #vReadActionLogResult;

        IF OBJECT_ID('tempdb..#vAgentResult') IS NOT NULL
            DROP TABLE #vAgentResult;

        IF OBJECT_ID('tempdb..#vAgentIdentityResult') IS NOT NULL
            DROP TABLE #vAgentIdentityResult;
    END
GO
