SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUNKitchen_GetAuthByAgent]
    @pAgentCode NVARCHAR(100), -- 只接受輸入 Rollsmary.mAgent 的 wAgentCode_Old 或 wAgentCode (要完全對上才return 相關的數據)
    @pErrCode   INT OUTPUT,
    @pErrMsg    NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;

        ------------------------------dbml-------------------------------
        DECLARE @vResult TABLE (
            wType   VARCHAR(50)     NOT NULL,
            wData   NVARCHAR(MAX)   NOT NULL
        );

        --SELECT * FROM @vResult;
        ----------------------------END dbml-----------------------------

        ------------------------------------戶口類別------------------------------------------
        DECLARE @vAgentType TABLE(
            wCode       VARCHAR(20) PRIMARY KEY,
            wTitle      NVARCHAR(50),
            wBackground CHAR(7),
            wForeground CHAR(7)
        );
        INSERT INTO @vAgentType(wCode, wTitle, wBackground, wForeground)
        VALUES  ('SHARE',                N'股東',         '#b9a46d',  '#fefefe'),
                ('SEC_SHARE',            N'二線股東',     '#b9a46d',  '#fefefe'),
                ('AGENT',                N'代理',         '#55b85d',  '#fefefe'),
                ('CREDIT_AGENT',         N'批額代理',     '#55b85d',  '#fefefe'),
                ('GAMBLERS',             N'玩家',         '#f460b5',  '#fefefe'),
                ('CREDIT_GAMBLERS',      N'批額玩家',     '#f460b5',  '#fefefe'),
                ('SEC_AGENT',            N'二線代理',     '#39d1db',  '#fefefe'),
                ('SEC_CREDIT_AGENT',     N'二線批額代理', '#39d1db',  '#fefefe'),
                ('SEC_GAMBLERS',         N'二線玩家',     '#39d1db',  '#fefefe'),
                ('SEC_CREDIT_GAMBLERS',  N'二線批額玩家', '#39d1db',  '#fefefe');
        -----------------------------------END 戶口類別----------------------------------------
        
	    ------------------------------------戶口級別--------------------------------------------
        DECLARE @vAccountType TABLE (
            wCode       VARCHAR(30) PRIMARY KEY,
            wTitle      NVARCHAR(50),
            wBackground CHAR(7),
            wForeground CHAR(7)
        );
        INSERT INTO @vAccountType(wCode, wTitle, wBackground, wForeground)
        SELECT wCode, 
               wTitle, 
               wBackground, 
               wForeground
         FROM CRM.dbo.fnGetAgentAccountType('zh-TW');
	    ------------------------------------END 戶口級別--------------------------------------------
        
        ------------------------------------戶口身份--------------------------------------------
        DECLARE @vAgentIdentity TABLE (
            wCode       VARCHAR(30) PRIMARY KEY,
            wTitle      NVARCHAR(50),
            wBackground CHAR(7),
            wForeground CHAR(7)
        );
        INSERT INTO @vAgentIdentity(wCode, wTitle, wBackground, wForeground)
        VALUES  ('BLACK_LIST',       N'黑名單',      '#382300',   '#ffffff'),
                ('BOSS_SPECIAL',     N'特批',        '#ffffff',   '#000000'),
                ('CELEBRITY',        N'名人',        '#ff0066',   '#ffffff'),
                ('CHG_LINE_SUSPEND', N'轉線停用',    '#5d6d7e',   '#ffffff'),
                ('COMPANY_ACCT',     N'公司戶口',    '#3493b3',   '#ffffff'),
                ('CONTACT_FAIL',     N'通訊失效',    '#979a9a',   '#ffffff'),
                ('DONT_CONTACT',     N'不打擾接觸',  '#974706',   '#ffffff'),
                ('HEAD',             N'人頭戶',      '#002060',   '#ffffff'),
                ('HIGHLY_VALUED',    N'高度重視',    '#446a92',   '#ffffff'),
                ('NORMAL',           N'正常',        '#17b498',   '#ffffff'),
                ('RELATED_USE',      N'關連使用',    '#974706',   '#ffffff'),
                ('SMALL_CREDIT',     N'小額',        '#ff00ff',   '#ffffff'),
                ('SPECIAL_ACCT',     N'特殊戶口',    '#82e0aa',   '#ffffff'),
                ('STAR',             N'星級',        '#a2007c',   '#ffffff');
        ------------------------------------END 戶口身份--------------------------------------------

        ------------------------------------授權人身份----------------------------------------------
        DECLARE @vAuthIdentity TABLE(
            wCode       VARCHAR(30) PRIMARY KEY,
            wTitle      NVARCHAR(50),
            wBackground CHAR(7),
            wForeground CHAR(7)
        );
        INSERT INTO @vAuthIdentity(wCode, wTitle, wBackground, wForeground)
        VALUES  ('AUTH',        N'授權人',         '#ffffff',  '#000000'),
                ('OWNER',       N'戶主',           '#ffffff',  '#000000'),
                ('BOSS',        N'幕後老闆',       '#ffffff',  '#000000'),
                ('STAFF',       N'伙記',           '#ffffff',  '#000000'),
                ('ASSISTANT',   N'業務發展部助理',  '#ffffff',  '#000000'),
                ('FAMILY',      N'家人',           '#ffffff',  '#000000'),
                ('PARTNER',     N'拍檔',           '#ffffff',  '#000000'),
                ('CLIENT',      N'客人',           '#ffffff',  '#000000'),
                ('WARRANTOR',   N'借貸担保人',     '#ffffff',  '#000000'),
                ('MARKETNG',    N'市場部',         '#ffffff',  '#000000'),
                ('DIRECTOR',    N'總監',           '#ffffff',  '#000000'),
                ('MDBOSS',      N'MD幕後老闆',     '#ffffff',  '#000000'),
                ('AGENT',       N'戶主',           '#ffffff',  '#000000'),
                ('CUST',        N'客人',           '#ffffff',  '#000000'),
                ('CRM_CUST',    N'CRM客人',        '#ffffff',  '#000000'),
                ('PERSONAL',    N'個人授權',       '#ffffff',  '#000000'),
                ('APPSAUTH',    N'Apps授權',       '#ffffff',  '#000000');
        ----------------------------------END 授權人身份-------------------------------------------

        DECLARE @sAgentCodeIn   VARCHAR(14),
                @sAgentIdentity VARCHAR(20);

        SET @pErrCode = 0;
        SET @pErrMsg = '';

        SET @pAgentCode = NULLIF(@pAgentCode, '');

        IF NULLIF(@pErrMsg, '') IS NULL AND @pAgentCode IS NULL
            SET @pErrMsg = N'戶口不能為空';

        SET @sAgentCodeIn = (SELECT TOP(1) wAgentCodeIn FROM dbo.mAgent WHERE wType = 'AGENT' AND wAgentCode_Old = @pAgentCode OR wAgentCode = @pAgentCode);

        IF NULLIF(@pErrMsg, '') IS NULL AND @sAgentCodeIn IS NULL
            SET @pErrMsg = N'戶口不存在';

        IF NULLIF(@pErrMsg, '') IS NOT NULL
            SET @pErrCode = 50001;

        IF NULLIF(@pErrMsg, '') IS NULL AND NULLIF(@sAgentCodeIn, '') IS NOT NULL
        BEGIN
            ------------------------------------------------戶口---------------------------------------------------
            SET @sAgentIdentity = (SELECT TOP(1) wAgentIdentity FROM dbo.fnGetAgentIdentity(@sAgentCodeIn));

            SELECT RowNum = ROW_NUMBER() OVER (ORDER BY ma.RowID),
                   ma.wAgentCodeIn,
                   ma.wAgentCode_Display,
                   ma.wCName,
                   ma.wNickName,
                   wAgentLevel = val.wCode,
                   wAgentLevelName = val.wTitle,
                   wAgentLevelBgColor = val.wBackground,
                   wAgentLevelFontColor = val.wForeground,
                   wAgentType = vat.wCode,
                   wAgentTypeName = vat.wTitle,
                   wAgentTypeBgColor = vat.wBackground,
                   wAgentTypeFontColor = vat.wForeground
            INTO #vAgent
            FROM dbo.mAgent ma
            INNER JOIN @vAccountType val ON val.wCode = ma.wAccountType
            INNER JOIN @vAgentType vat ON vat.wCode = @sAgentIdentity
            WHERE ma.wAgentCodeIn = @sAgentCodeIn;

            INSERT INTO @vResult(wType, wData)
            SELECT wType = 'AGENT',
                   wData = (SELECT * FROM #vAgent a WHERE a.RowNum = va.RowNum FOR XML RAW('Record'))
            FROM #vAgent va;
            ----------------------------------------------END 戶口-------------------------------------------------

            ----------------------------------------------戶口身份-------------------------------------------------
            SELECT RowNum = ROW_NUMBER() OVER (ORDER BY mai.RowID),
                   wDept = CASE dp.wCode WHEN 'HOUSEKEEPER' THEN 'VIP' WHEN 'DEVELOP' THEN 'MD' ELSE dp.wCode END,
                   wType = vai.wCode,
                   wTypeName = vai.wTitle,
                   wBgColor = vai.wBackground,
                   wFontColor = vai.wForeground
            INTO #vAgentIdentity
            FROM dbo.mAgentIdentity mai
	        INNER JOIN dbo.mDepartment dp ON dp.RowID = mai.wDeptRid
            INNER JOIN @vAgentIdentity vai ON vai.wCode = mai.wType
	        WHERE mai.wValue = 'Y'
	            --AND dp.wCode IN ('HOUSEKEEPER','DEVELOP')
                AND mai.wAgentCodeIn = @sAgentCodeIn;

            INSERT INTO @vResult(wType, wData)
            SELECT wType = 'AGENTIDENTITY',
                   wData = (SELECT * FROM #vAgentIdentity ai WHERE ai.RowNum = vai.RowNum FOR XML RAW('Record'))
            FROM #vAgentIdentity vai;
            --------------------------------------------END 戶口身份-----------------------------------------------

            -----------------------------------------------授權人--------------------------------------------------
            SELECT RowNum = ROW_NUMBER() OVER (ORDER BY ma.RowID),
                   ma.wAgentCodeIn, 
                   ma.wCName, 
                   ma.wNickName, 
                   wLang = al.wLangCode,
                   wLangName = al.wCName,
                   wAuthIdentity = vai.wCode,
                   wAuthIdentityName = vai.wTitle,
                   wAuthIdentityBgColor = vai.wBackground,
                   wAuthIdentityFontColor = vai.wForeground,
                   wBirthDate = FORMAT(ma.wBirthDate, 'yyyy-MM-dd')
            INTO #vAuth
            FROM dbo.mAgent ma
            INNER JOIN @vAuthIdentity vai ON vai.wCode = ma.wAuthIdentity
            LEFT JOIN dbo.mAgentLang al ON al.wLangCode = ma.wLang1
            WHERE ma.wStatus = 'A' 
                AND ma.wType = 'AUTH'
                --AND ma.wAuthIdentity NOT IN ('ASSISTANT','DIRECTOR','MARKETNG')
                AND ma.wUpLvlAgentCodeIn = @sAgentCodeIn;

            INSERT INTO @vResult(wType, wData)
            SELECT wType = 'AUTH',
                   wData = (SELECT * FROM #vAuth a WHERE a.RowNum = va.RowNum FOR XML RAW('Record'))
            FROM #vAuth va;
            ---------------------------------------------END 授權人------------------------------------------------
        END

        SELECT * FROM @vResult;

        IF OBJECT_ID('tempdb..#vAgent') IS NOT NULL
            DROP TABLE #vAgent;

        IF OBJECT_ID('tempdb..#vAgentIdentity') IS NOT NULL
            DROP TABLE #vAgentIdentity;

        IF OBJECT_ID('tempdb..#vAuth') IS NOT NULL
            DROP TABLE #vAuth;
    END
GO
