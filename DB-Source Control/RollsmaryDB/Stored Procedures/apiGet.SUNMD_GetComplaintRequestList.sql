SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUNMD_GetComplaintRequestList]
    @pADAccount VARCHAR(40),
    @pErrCode   INT OUTPUT,
    @pErrMsg    NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;

        -- dbml
        -----------------------------------
        --DECLARE @vResult TABLE ( wValue XML );
        --SELECT * FROM @vResult;
        -----------------------------------

        SET @pErrCode = 0;
        SET @pErrMsg = '';
        SET @pADAccount = NULLIF(@pADAccount, '');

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
                AND tm.wRole <> 'MEMBER'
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
                wType                 VARCHAR(30),
                wRefNo                VARCHAR(30),
                wTitle                NVARCHAR(4000),
                wRemark               NVARCHAR(4000),
                wStatus               NVARCHAR(30),
                wCrtDt                VARCHAR(30),
                wUpdDt                VARCHAR(30),
                wUpdUsrId             VARCHAR(30),
                wUpdUsrCName          NVARCHAR(50)
            );

            -- 需求
            -----------------------------------------------------------------------
            INSERT INTO #vRequestResult (
                wAgentCodeIn,
                RowID,
                wType,
                wRefNo,
                wTitle,
                wRemark,
                wStatus,
                wCrtDt,
                wUpdDt,
                wUpdUsrId,
                wUpdUsrCName
            )
            SELECT a.wAgentCodeIn,
		           a.RowID,
                   wType = 'REQUEST',
                   a.wRefNo,
                   wTitle = a.wAim,
                   wRemark = a.wContent,
		           wStatus = a.wAdviceStatus,
                   wCrtDt = FORMAT(a.wCrtDt, 'yyyy-MM-dd HH:mm:ss.fffffff'),
		           wUpdDt = FORMAT(a.wUpdDt, 'yyyy-MM-dd HH:mm:ss.fffffff'),
		           wUpdUsrId = mu.wUsrId,
                   wUpdUsrCName = mu.wCName
	       FROM CRM.dbo.eAdvice a
	       INNER JOIN #vFollowAgent va ON va.wAgentCodeIn = a.wAgentCodeIn
           LEFT JOIN dbo.mUsr mu ON mu.RowID = a.wUpdBy
	       WHERE a.wStatus = 'A' AND a.wStatus != 'CANCEL';
           -----------------------------------------------------------------------

           -- 投訴
           -----------------------------------------------------------------------
           INSERT INTO #vRequestResult (
                wAgentCodeIn,
                RowID,
                wType,
                wRefNo,
                wTitle,
                wRemark,
                wStatus,
                wCrtDt,
                wUpdDt,
                wUpdUsrId,
                wUpdUsrCName
            )
            SELECT c.wAgentCodeIn,
                   c.RowID,
                   wType = 'COMPLAINT',
                   c.wRefNo,
                   wTitle = c.wIntroduction,
                   wRemark = c.wContent,
                   wStatus = c.wComplaintStatus,
                   wCrtDt = FORMAT(c.wCrtDt, 'yyyy-MM-dd HH:mm:ss.fffffff'),
                   wUpdDt = FORMAT(c.wUpdDt, 'yyyy-MM-dd HH:mm:ss.fffffff'),
                   wUpdUsrId = mu.wUsrId,
                   wUpdUsrCName = mu.wCName
            FROM CRM.dbo.eComplaint c 
            INNER JOIN #vFollowAgent va ON va.wAgentCodeIn = c.wAgentCodeIn
            LEFT JOIN dbo.mUsr mu ON mu.RowID = c.wUpdBy
            WHERE c.wStatus = 'A' AND c.wComplaintStatus != 'CANCEL';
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

            INSERT INTO #vAgentIdentity EXEC RollsMary.spq.GetAgentIdentity @pXML = @vXML;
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
            SELECT  ma.wAgentCodeIn,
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
            LEFT JOIN @vAgentType vai ON vai.wCode = ai.wAgentIdentity;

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
                                r.wType,
                                r.wRefNo,
                                r.wTitle,
                                r.wRemark,
                                r.wStatus,
                                r.wCrtDt,
                                r.wUpdDt,
                                r.wUpdUsrId,
                                r.wUpdUsrCName 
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

        IF OBJECT_ID('tempdb..#vAgentResult') IS NOT NULL
            DROP TABLE #vAgentResult;

        IF OBJECT_ID('tempdb..#vAgentIdentityResult') IS NOT NULL
            DROP TABLE #vAgentIdentityResult;
    END
GO
