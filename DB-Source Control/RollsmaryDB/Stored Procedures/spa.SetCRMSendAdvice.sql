SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetCRMSendAdvice]
	/*
	exec RollsMary.[spa].[SetCRMSendAdvice] 2400
	*/
    @pBeforekHr INT = 24 ,
    @pErrCode INT = 0 OUTPUT ,
    @pErrMsg NVARCHAR(2000) = '' OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;
	   ----------------------------------------------------------------------------------------
        DECLARE @sBeginTranCount INT ,
            @sNow DATETIME2(7)= SYSDATETIME() ,
            @sStartDateTime DATETIME2(7) ,
            @sEndDateTime DATETIME2(7) ,
            @sMainCompNo INT = 99 ,
            @sURL NVARCHAR(3000) ,
            @sGroupId NVARCHAR(3000) ,
            @sName NVARCHAR(3000) ,
            @sTemplate_Org NVARCHAR(MAX)= '' ,
            @sTemplate_New NVARCHAR(MAX)= '' ,		-- 新建需求記錄, 前天新建立的投訴 (因為schedule job 是每日 00:00 運行, 所以schedule 是 check前一日的記錄)
            @sTemplate_Progress NVARCHAR(MAX)= '' , -- 跟進中需求記錄 (包含所有目前所有未解決的記錄, 而且不是新建的)
            @sTemplate_Resolved NVARCHAR(MAX)= '' ,	-- 已解決需求記錄, 昨天已解決的記錄
            @sTemplate_Temp NVARCHAR(MAX)= '' ,
            @sNewLine CHAR(2) = CHAR(13) + CHAR(10) ,
            @sAPILogErrMsg NVARCHAR(2000) ,
            @sAPILogRtnCode INT ,
            @sLoopStart INT = 0 ,
            @sLoopCount INT = 0 ,
            @sLoopDtlStart INT = 0 ,
            @sLoopDtlCount INT = 0 ,
            @cType VARCHAR(30) ,
            @cRefNo VARCHAR(30) ,
            @cRefRidLst VARCHAR(MAX) ,
            @cFollowByLst VARCHAR(MAX) ,
            @cTranDt DATETIME2(7) ,
            @cLastFollowDt DATETIME2(7) ,
            @cAgentCodeIn VARCHAR(14) ,
            @cCount INT ,
            @cRecordCnt INT,
            @cContent NVARCHAR(MAX) ,
            @cAgentCode NVARCHAR(40) ,
            @cAgentName NVARCHAR(80) ,
            @cAgentCode_Display NVARCHAR(60) ,
            @cAgentIdentity NVARCHAR(60),
            @sIsFirstRec CHAR(1) ,
            @sFollowIdLst VARCHAR(MAX),
            @sTemplateArticle_New NVARCHAR(MAX)= '' ,
            @sTemplateArticle_Progress NVARCHAR(MAX)= '' ,
            @sTemplateArticle_Resolved NVARCHAR(MAX)= '',
            @sTemplateArticle_Temp NVARCHAR(MAX)= '' ,
            @cRefRowID BIGINT,
            @sTempArticle NVARCHAR(MAX),
            @sIndent CHAR(2) = CHAR(9),
            @cIntro NVARCHAR(MAX),
            @sLoopGroupStart INT = 0 ,
            @sLoopGroupCount INT = 0 ,
            @sLoopDtlGroupStart INT = 0 ,
            @sLoopDtlGroupCount INT = 0 ,
            @cRefRidAllLst VARCHAR(MAX) ,
            @sLoopFollowStart INT = 0 ,
            @sLoopFollowCount INT = 0 ,
            @sTemplateFollowDetail NVARCHAR(MAX)= '' ,
            @sTempFollow NVARCHAR(MAX),
            @sFollowDetail_Temp NVARCHAR(MAX)= '',
            @cFollowByName NVARCHAR(50),
            @cDeptCode NVARCHAR(30),
            @cDeptName NVARCHAR(100),
            @cDetailContent NVARCHAR(MAX),
            @cFollowDt DATETIME2(7),
            @cReceivedDeptStaff NVARCHAR(MAX), -- 接收部門/同事
            @cFollowedDeptStaff NVARCHAR(MAX), -- 跟進部門/同事
            @cUpdByName NVARCHAR(50),   --經手人
            @cTypeName NVARCHAR(50),    --類別
            @cSubTypeName NVARCHAR(50), --副類別
            @cTaskSheetStatus NVARCHAR(50); --跟進情況   
        
        ------------------------------------戶口身份------------------------------------------
        DECLARE @sAgentIdentityLookup TABLE(
            wAgentIdentity VARCHAR(20),
            wAgentIdentityName NVARCHAR(50),
            wAgentColor CHAR(8)
        );

        INSERT INTO @sAgentIdentityLookup(wAgentIdentity, wAgentIdentityName, wAgentColor)
        VALUES ('SHARE',                N'股東',       '#b9a46d'),
               ('SEC_SHARE',            N'股東',       '#b9a46d'),
               ('AGENT',                N'代理',       '#55b85d'),
               ('CREDIT_AGENT',         N'代理',       '#55b85d'),
               ('GAMBLERS',             N'玩家',       '#f460b5'),
               ('CREDIT_GAMBLERS',      N'玩家',       '#f460b5'),
               ('SEC_AGENT',            N'代理',       '#39d1db'),
               ('SEC_CREDIT_AGENT',     N'代理',       '#39d1db'),
               ('SEC_GAMBLERS',         N'玩家',       '#39d1db'),
               ('SEC_CREDIT_GAMBLERS',  N'玩家',       '#39d1db');
        -----------------------------------END 戶口身份----------------------------------------

        CREATE TABLE #sTypeList
            (
              RowID INT IDENTITY(1, 1) ,
              wType VARCHAR(30)
            );

        CREATE TABLE #sPreTranList
            (
              wType VARCHAR(30) ,
              wRefRid BIGINT ,
              wFollowBy BIGINT
            );
        CREATE TABLE #sPreTranGrpList
            (
              RowID INT IDENTITY(1, 1) ,
              wType VARCHAR(30) ,
              wRefRidLst VARCHAR(MAX) ,
              wFollowByLst VARCHAR(MAX) ,
              wPostData NVARCHAR(MAX)
            );
        CREATE TABLE #sPreGroupTranGrpList
            (
              RowID INT IDENTITY(1, 1) ,
              wType VARCHAR(30) ,
              wRefRidLst VARCHAR(MAX) 
            );

        CREATE TABLE #sTranList
            (
              RowID INT IDENTITY(1, 1) ,
              wSetRid INT ,
              wType VARCHAR(30) ,
              wRefRowID BIGINT ,
              wDate DATETIME2(7) , --日期
              wLastFollowDt DATETIME2(7) ,
              wRefNo VARCHAR(30) ,
              wAgentCodeIn VARCHAR(14) ,
              wAgentCode NVARCHAR(40) ,
              wAgentName NVARCHAR(80) ,
              wAgentCode_Display NVARCHAR(60) ,
              wContent NVARCHAR(4000),
              wAim NVARCHAR(2000),  --主旨
              wReceivedDeptName NVARCHAR(100), -- 接收部門
              wReceivedStaffName  NVARCHAR(50), -- 接收同事
              wUpdByName NVARCHAR(50),    --經手人
              wTypeName NVARCHAR(30),    --類別
              wSubTypeName NVARCHAR(30)    --副類別
            );

        CREATE TABLE #sGroupTranList
            (
              RowID INT IDENTITY(1, 1) ,
              wSetRid INT ,
              wType VARCHAR(30) ,
              wRefRowID BIGINT ,
              wDate DATETIME2(7) ,
              wLastFollowDt DATETIME2(7) ,
              wRefNo VARCHAR(30) ,
              wAgentCodeIn VARCHAR(14) ,
              wAgentCode NVARCHAR(40) ,
              wAgentName NVARCHAR(80) ,
              wAgentCode_Display NVARCHAR(60) ,
              wContent NVARCHAR(4000),
              wAim NVARCHAR(2000),  --主旨
              wReceivedDeptName NVARCHAR(100), -- 接收部門
              wReceivedStaffName  NVARCHAR(50), -- 接收同事
              wUpdByName NVARCHAR(50),    --經手人
              wTypeName NVARCHAR(30),    --類別
              wSubTypeName NVARCHAR(30)    --副類別
            );

        CREATE TABLE #sFollowMessageList
            (
              RowID INT  ,
              wRowID BIGINT ,
              wRefRowID BIGINT ,
              wFollowBy BIGINT ,
              wFollowByName NVARCHAR(40) ,
              wFollowDeptCd VARCHAR(30) ,
              wFollowDeptName NVARCHAR(50),
              wContent NVARCHAR(2000) ,
              wTaskSheetStatus NVARCHAR(30),
              wDate DATETIME2(7)
            );

		-- Define Type
        INSERT  INTO #sTypeList
                ( wType
                )
                SELECT  'NEWADVICE'
                UNION ALL
                SELECT  'PROGRESS'
                UNION ALL
                SELECT  'RESOLVED';

        SELECT  @sURL = wValue
        FROM    RollsMary.dbo.mSysTable
        WHERE   wItemCode = 'ADVICE_SUNPEOPLE_URL';

        SELECT  @sName = wValue
        FROM    RollsMary.dbo.mSysTable
        WHERE   wItemCode = 'ADVICE_SUNPEOPLE_NAME';
        
        SELECT  @sGroupId = wValue
        FROM    RollsMary.dbo.mSysTable
        WHERE   wItemCode = 'ADVICE_SUNPEOPLE_GROUPID';

        SET @sTemplate_Org = N'{"token":"<token>",<cr>';	
        SET @sTemplate_Org = CONCAT(@sTemplate_Org, '"sender":"<sender>",<cr>');
        SET @sTemplate_Org = CONCAT(@sTemplate_Org, '"names":"<names>",<cr>');
        SET @sTemplate_Org = CONCAT(@sTemplate_Org, '"group_id": "<group_id>",<cr>');
        SET @sTemplate_Org = CONCAT(@sTemplate_Org, '"title":"<titletypename> (<recordcount>)",<cr>'); 
        SET @sTemplate_Org = CONCAT(@sTemplate_Org, '"title_font_color":"<title_font_color>",<cr>');
        SET @sTemplate_Org = CONCAT(@sTemplate_Org, '"title_bg_color":"<title_bg_color>",<cr>');
        SET @sTemplate_Org = CONCAT(@sTemplate_Org, '"time":"<time>",<cr>');
        SET @sTemplate_Org = CONCAT(@sTemplate_Org, '"articles":[<articles>]}');
	
        SET @sTemplate_Org = REPLACE(@sTemplate_Org, '<cr>', @sNewLine);

        SET @sTemplate_Org = REPLACE(@sTemplate_Org, '<token>', '007f6c988553e05a49e129099e969a90');
        SET @sTemplate_Org = REPLACE(@sTemplate_Org, '<sender>', 'demand.sunpeople@suncity-group.com');
        SET @sTemplate_Org = REPLACE(@sTemplate_Org, '<time>', CONVERT(VARCHAR(16), GETDATE(), 120));


        SET @sTemplate_New = @sTemplate_Org;
        SET @sTemplate_New = REPLACE(@sTemplate_New, '<titletypename>', N'新建意見及需求記錄');			
        SET @sTemplate_New = REPLACE(@sTemplate_New, '<title_font_color>', '#8B3A4A');			
        SET @sTemplate_New = REPLACE(@sTemplate_New, '<title_bg_color>', '#D89191');
			
        SET @sTemplate_Progress = @sTemplate_Org;		
        SET @sTemplate_Progress = REPLACE(@sTemplate_Progress, '<titletypename>', N'跟進中需求記錄');
        SET @sTemplate_Progress = REPLACE(@sTemplate_Progress, '<title_font_color>', '#947810');
        SET @sTemplate_Progress = REPLACE(@sTemplate_Progress, '<title_bg_color>', '#ECD880');

        SET @sTemplate_Resolved = @sTemplate_Org;		
        SET @sTemplate_Resolved = REPLACE(@sTemplate_Resolved, '<titletypename>', N'已解決需求記錄');
        SET @sTemplate_Resolved = REPLACE(@sTemplate_Resolved, '<title_font_color>', '#346322');
        SET @sTemplate_Resolved = REPLACE(@sTemplate_Resolved, '<title_bg_color>', '#9BC88A');

        SET @sTemplateArticle_New=N'{<cr>';
        SET @sTemplateArticle_New = CONCAT(@sTemplateArticle_New, '<tb>"title":"<title>",');
        SET @sTemplateArticle_New = CONCAT(@sTemplateArticle_New, '<tb>"title_font_color":"<title_font_color>",');	
        SET @sTemplateArticle_New = CONCAT(@sTemplateArticle_New, '<tb>"title_bg_color":"<title_bg_color>",');
        SET @sTemplateArticle_New = CONCAT(@sTemplateArticle_New, '<tb>"image_url":"<image_url>",');
        SET @sTemplateArticle_New = CONCAT(@sTemplateArticle_New, '<tb>"preview":"<preview>",');
        SET @sTemplateArticle_New = CONCAT(@sTemplateArticle_New, '<tb>"body":"<body>"}');	

        SET @sTemplateArticle_Progress = @sTemplateArticle_New;
        SET @sTemplateArticle_Resolved = @sTemplateArticle_New;
        ---------------------------------------------------------
        SET @sTemplateArticle_New = REPLACE(@sTemplateArticle_New, '<cr>', @sNewLine);
        SET @sTemplateArticle_Progress = REPLACE(@sTemplateArticle_Progress, '<cr>', @sNewLine);
        SET @sTemplateArticle_Resolved = REPLACE(@sTemplateArticle_Resolved, '<cr>', @sNewLine);

        SET @sTemplateArticle_New = REPLACE(@sTemplateArticle_New, '<tb>', @sIndent);
        SET @sTemplateArticle_Progress = REPLACE(@sTemplateArticle_Progress, '<tb>', @sIndent);
        SET @sTemplateArticle_Resolved = REPLACE(@sTemplateArticle_Resolved, '<tb>', @sIndent);

        SET @sTemplateArticle_New = REPLACE(@sTemplateArticle_New, '<title_bg_color>', '#F9E1E1');
        SET @sTemplateArticle_Progress = REPLACE(@sTemplateArticle_Progress, '<title_bg_color>', '#F9F2D7');
        SET @sTemplateArticle_Resolved = REPLACE(@sTemplateArticle_Resolved, '<title_bg_color>', '#DAEAD4');

        SET @sTemplateFollowDetail=N'<cr>';
        SET @sTemplateFollowDetail = CONCAT(@sTemplateFollowDetail, '<detail><cr>');
        SET @sTemplateFollowDetail = REPLACE(@sTemplateFollowDetail, '<cr>', @sNewLine);
		-- Test
        --SET @sNow = '2017-11-02 00:01:00'; 

        SET @sStartDateTime = CAST(DATEADD(HOUR, @pBeforekHr * -1, @sNow) AS DATE);
        SET @sEndDateTime = CAST(@sNow AS DATE);
        --SELECT  @sStartDateTime;
        --SELECT  @sEndDateTime;
        --SELECT  @sTemplate_New;
        --SELECT  @sTemplate_Progress;
        --SELECT  @sTemplate_Resolved;
            
		
        SET @sBeginTranCount = @@trancount;

        IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END;

        BEGIN TRY 
			
            -- SMS發送給戶口當前月跟進人
			-- New Advice			
            INSERT  INTO #sPreTranList
                    ( wType ,
                      wRefRid ,
                      wFollowBy
                    )
                   SELECT  'NEWADVICE' ,
                            h.RowID ,
                            ISNULL(u.RowID, 0) AS wFollowBy
                    FROM    CRM.dbo.eAdvice h
                            INNER JOIN RollsMary.dbo.mAgent AS a ON h.wAgentCodeIn=a.wAgentCodeIn
                            INNER JOIN RollsMary.dbo.mAgentFollow AS f ON a.wAgentCodeIn = f.wAgentCodeIn AND f.wStatus = 'A'
                            INNER JOIN RollsMary.dbo.mAgentFollowDtl AS l ON f.RowID = l.wAgentFollowRid AND l.wStatus = 'A'
                            INNER JOIN RollsMary.dbo.mDepartment AS d ON f.wDeptRid = d.RowID
                            INNER JOIN RollsMary.dbo.mUsr AS u ON l.wUsrRid = u.RowID
                   WHERE    h.wCrtDt >= '2018-01-01' -- 記錄為 2018/1/1 前create 的記錄 exclude
                            AND h.wDate >= @sStartDateTime
                            AND h.wDate < @sEndDateTime
                            AND h.wStatus = 'A'
                            AND h.wAdviceStatus IN ( 'OPEN', 'INPROGRESS' )
                            AND (d.wCode = 'DEVELOP' OR d.wCode = 'HOUSEKEEPER')
                            AND  NULLIF(f.wYearMth, '') IS NULL AND NULLIF(l.wYearMth, '') IS NULL
                    GROUP BY h.RowID ,ISNULL(u.RowID, 0);
            
			-- In Progress
            INSERT  INTO #sPreTranList
                    ( wType ,
                      wRefRid ,
                      wFollowBy
                    )
                    SELECT  'PROGRESS' ,
                            h.RowID ,
                            ISNULL(u.RowID, 0) AS wFollowBy
                    FROM    CRM.dbo.eAdvice h
                            INNER JOIN RollsMary.dbo.mAgent AS a ON h.wAgentCodeIn=a.wAgentCodeIn
                            INNER JOIN RollsMary.dbo.mAgentFollow AS f ON a.wAgentCodeIn = f.wAgentCodeIn AND f.wStatus = 'A'
                            INNER JOIN RollsMary.dbo.mAgentFollowDtl AS l ON f.RowID = l.wAgentFollowRid AND l.wStatus = 'A'
                            INNER JOIN RollsMary.dbo.mDepartment AS d ON f.wDeptRid = d.RowID
                            INNER JOIN RollsMary.dbo.mUsr AS u ON l.wUsrRid = u.RowID
                    WHERE   h.wCrtDt >= '2018-01-01' -- 記錄為 2018/1/1 前create 的記錄 exclude
                            AND h.wDate < @sEndDateTime
                            AND h.wStatus = 'A'
                            AND h.wAdviceStatus IN ( 'OPEN', 'INPROGRESS' )
                            AND h.RowID NOT IN ( SELECT wRefRid
                                                 FROM   #sPreTranList
                                                 WHERE  wType = 'NEWADVICE' )
                            AND (d.wCode = 'DEVELOP' OR d.wCode = 'HOUSEKEEPER')
                            AND  NULLIF(f.wYearMth, '') IS NULL AND NULLIF(l.wYearMth, '') IS NULL
                    GROUP BY h.RowID ,ISNULL(u.RowID, 0);
           
		   -- Resolved
            INSERT  INTO #sPreTranList
                    ( wType ,
                      wRefRid ,
                      wFollowBy
                    )
                    SELECT  'RESOLVED' ,
                            h.RowID ,
                            ISNULL(u.RowID, 0) AS wFollowBy
                    FROM    CRM.dbo.eAdvice h
                            INNER JOIN RollsMary.dbo.mAgent AS a ON h.wAgentCodeIn=a.wAgentCodeIn
                            INNER JOIN RollsMary.dbo.mAgentFollow AS f ON a.wAgentCodeIn = f.wAgentCodeIn AND f.wStatus = 'A'
                            INNER JOIN RollsMary.dbo.mAgentFollowDtl AS l ON f.RowID = l.wAgentFollowRid AND l.wStatus = 'A'
                            INNER JOIN RollsMary.dbo.mDepartment AS d ON f.wDeptRid = d.RowID
                            INNER JOIN RollsMary.dbo.mUsr AS u ON l.wUsrRid = u.RowID
                    WHERE   h.wCrtDt >= '2018-01-01' -- 記錄為 2018/1/1 前create 的記錄 exclude
                            AND h.wDate >= @sStartDateTime
                            AND h.wDate < @sEndDateTime
                            AND h.wStatus = 'A'
                            AND h.wAdviceStatus = 'CLOSE'
                            AND (d.wCode = 'DEVELOP' OR d.wCode = 'HOUSEKEEPER')
                            AND  NULLIF(f.wYearMth, '') IS NULL AND NULLIF(l.wYearMth, '') IS NULL
                    GROUP BY h.RowID ,ISNULL(u.RowID, 0); 
            
            -- Test 冇符合SMS發送要求嘅需求記錄
            -- DELETE FROM #sPreTranList;
            -----------------------------------------------冇符合SMS發送要求嘅需求記錄---------------------------------
            IF NOT EXISTS (SELECT 1 FROM #sPreTranList)
            BEGIN
                SELECT  @sURL = wValue
                FROM    RollsMary.dbo.mSysTable
                WHERE   wItemCode = 'NO_ADVICE_SUNPEOPLE_URL';

                DECLARE @sTemplate_None NVARCHAR(MAX);

                SET @sTemplate_None = '{"names": "<names>","group_id":"<group_id>","token":"<token>","sender":"<sender>","text":"<text>"}';

                SET @sTemplate_None = REPLACE(@sTemplate_None, '<names>', '');
                SET @sTemplate_None = REPLACE(@sTemplate_None, '<group_id>', @sGroupId);
                SET @sTemplate_None = REPLACE(@sTemplate_None, '<token>', '007f6c988553e05a49e129099e969a90');
                SET @sTemplate_None = REPLACE(@sTemplate_None, '<sender>', 'demand.sunpeople@suncity-group.com');
                SET @sTemplate_None = REPLACE(@sTemplate_None, '<text>', N'今天沒有相關的集團意見及需求記錄');

                --select @sTemplate_None;
                EXEC [spa].[WriteApiLog] @pCompNo = @sMainCompNo, @pApiName = N'CRM_Api_SunPeopleAdvice', @pQueryStr = @sURL, @pPostData = @sTemplate_None, @pTranType = 'O', @pSrc = 'MARY', @pResponse = N'', @pFailCnt = 0, @pReferRID = 0, @pStatus = 'O', @pActionDt = NULL, @pType = 'SYNC', @pRtnCode = @sAPILogRtnCode OUTPUT, @pErrMsg = @sAPILogErrMsg OUTPUT;
                
                COMMIT;

                RETURN;
            END;
            --------------------------------------------END 冇符合SMS發送要求嘅需求記錄--------------------------------
                    
          --所有工作日誌明細
            INSERT  INTO #sFollowMessageList
            ( RowID,
              wRowID ,
              wRefRowID ,
              wFollowBy ,
              wFollowByName ,
              wFollowDeptCd ,
              wFollowDeptName,
              wContent ,
              wTaskSheetStatus ,
              wDate                            
            )
            SELECT  
                    Row_Number() OVER (PARTITION BY cf.wRelatedRid ORDER BY cf.RowID),
                    cf.RowID ,
                    cf.wRelatedRid ,
                    cf.wUsrRid ,
                    wFollowByName= CASE WHEN ISNULL(u.wCName, '') != '' THEN u.wCName ELSE ISNULL(u.wName, '') END,
                    ISNULL(NULLIF(d.wDeptCode_CRM, ''), d.wCode), -- 如果沒設定CRM部門Code，用RollsMary原來的部門Code
                    ISNULL(NULLIF(d.wCName, ''), d.wEName),
                    cf.wContent ,
                    ml.wTitle ,
                    cf.wDate 
            FROM    CRM.dbo.eTaskSheet cf 
                    INNER JOIN (SELECT DISTINCT wRefRid FROM #sPreTranList) p ON p.wRefRid=cf.wRelatedRid
                    LEFT JOIN RollsMary.dbo.musr u ON u.RowID=cf.wUsrRid
                    LEFT JOIN RollsMary.dbo.mDepartment d ON d.wCode=cf.wDeptCd AND (NULLIF(wUserLineGrp,'') IS NULL)
                    LEFT JOIN CRM.dbo.mLookUp ml ON ml.wType='TASKSHEET_STATUS' AND ml.wLangCd='zh-tw' AND ml.wCode=cf.wTaskSheetStatus
            ORDER BY cf.wUpdDt; 
            
			-- Merge Messages By Type
            SET @sLoopStart = 0;
            SELECT  @sLoopCount = COUNT(*)
            FROM    #sTypeList;

            WHILE ( @sLoopStart < @sLoopCount )
                BEGIN
                    SELECT  @cType = wType
                    FROM    #sTypeList
                    WHERE   RowID = @sLoopStart + 1;

                    WITH    cteGrpCode
                              AS ( SELECT   d.wFollowBy ,
                                            STUFF(( SELECT  ',' + CAST(x.wRefRid AS VARCHAR)
                                                    FROM    #sPreTranList x
                                                    WHERE   x.wType = @cType
                                                            AND x.wFollowBy = d.wFollowBy
                                                    ORDER BY x.wRefRid
                                                  FOR
                                                    XML PATH('')
                                                  ), 1, 1, '') AS wGrp
                                   FROM     #sPreTranList d
                                   WHERE    d.wType = @cType
                                   GROUP BY d.wFollowBy
                                 ),
                            cteGrpFollowBy
                              AS ( SELECT   s.wGrp ,
                                            STUFF(( SELECT  ',' + CAST(g.wFollowBy AS VARCHAR)
                                                    FROM    cteGrpCode g
                                                    WHERE   g.wGrp = s.wGrp
                                                    ORDER BY g.wFollowBy
                                                  FOR
                                                    XML PATH('')
                                                  ), 1, 1, '') AS wGrpFollowBy
                                   FROM     cteGrpCode s
                                   GROUP BY wGrp
                                 )
                        INSERT  INTO #sPreTranGrpList
                                ( wType ,
                                  wRefRidLst ,
                                  wFollowByLst
                                )
                                SELECT  @cType ,
                                        wGrp ,
                                        wGrpFollowBy
                                FROM    cteGrpFollowBy;

                        INSERT  INTO #sPreGroupTranGrpList
                                 ( wType ,
                                 wRefRidLst 
                                 )
                               SELECT  @cType ,
                                       STUFF(( SELECT  ',' + CAST(x.wRefRid AS VARCHAR)
                                                          FROM    #sPreTranList x
                                                          WHERE   x.wType = @cType
                                                          GROUP BY x.wRefRid
                                                          ORDER BY x.wRefRid
                                                        FOR
                                                          XML PATH('')
                                                        ), 1, 1, '') AS wGrp 
                    
                    SET @sLoopStart = @sLoopStart + 1;
                END;
            

			-- Test
            --SELECT  *
            --FROM    #sPreTranGrpList;
			           
            SET @sLoopStart = 0;
            
            SELECT  @sLoopCount = COUNT(*)
            FROM    #sPreTranGrpList;
			
            SET @sLoopCount = ISNULL(@sLoopCount, 0);
			
            WHILE ( @sLoopStart < @sLoopCount )
                BEGIN

                    SELECT  @cType = wType ,
                            @cRefRidLst = wRefRidLst ,
                            @cFollowByLst = wFollowByLst
                    FROM    #sPreTranGrpList
                    WHERE   RowID = @sLoopStart + 1;
					
					
                    INSERT  INTO #sTranList
                            ( wSetRid ,
                              wType ,
                              wRefRowID ,
                              wDate ,
                              wRefNo ,
                              wContent ,
                              wLastFollowDt ,
                              wAgentCodeIn ,
                              wAgentCode ,
                              wAgentName ,
                              wAgentCode_Display ,
                              wAim,
                              wReceivedDeptName, -- 接收部門
                              wReceivedStaffName, -- 接收同事                                   
                              wUpdByName, -- 經手人
                              wTypeName , --類別
                              wSubTypeName  --副類別
					        )
                            SELECT  @sLoopStart + 1 ,
                                    @cType ,
                                    c.RowID ,
                                    c.wDate ,
                                    c.wRefNo ,
                                    c.wContent ,
                                    c.wUpdDt ,
                                    c.wAgentCodeIn ,
                                    a.wAgentCode ,
                                    ( CASE WHEN ISNULL(a.wCName, '') != '' THEN a.wCName
                                           ELSE ISNULL(a.wEName, '')
                                      END ) ,
                                    a.wAgentCode_Display,
                                    c.wAim,
                                    ISNULL(NULLIF(deptR.wCName, ''), deptR.wEName),
                                    ISNULL(NULLIF(ruR.wCName, ''), ruR.wName),
                                    ISNULL(NULLIF(ru.wCName, ''), ru.wName),
                                    t.wTitle AS wTypeName,
                                    subt.wTitle AS wSubTypeName
                            FROM    CRM.dbo.eAdvice c
                            INNER JOIN ( SELECT item AS Rowid
                                            FROM   dbo.fnSplit(@cRefRidLst, ',')
                                        ) AS s ON s.Rowid = c.RowID
                            INNER JOIN RollsMary.dbo.mAgent a ON a.wAgentCodeIn = c.wAgentCodeIn
                            LEFT JOIN RollsMary.dbo.mDepartment deptR ON deptR.wCode = c.wReceivedDeptCd AND NULLIF(deptR.wUserLineGrp, '') IS NULL
                            LEFT JOIN RollsMary.dbo.mUsr ruR ON ruR.RowID = c.wReceivedBy
                            LEFT JOIN RollsMary.dbo.mUsr ru ON ru.RowID = c.wUpdBy
                            LEFT JOIN CRM.dbo.mLookUp t ON t.wType = 'ADVICE_TYPE' AND t.wCode=c.wType AND t.wLangCd='zh-tw'
                            LEFT JOIN CRM.dbo.mLookUp subt ON subt.wType = 'ADVICE_SUB_TYPE' AND subt.wCode=c.wSubType  AND subt.wParentCode=c.wType AND subt.wLangCd='zh-tw'
                            ORDER BY c.wDate;
					
					--Loop Details
                    IF @cType = 'NEWADVICE'
                        BEGIN
                            SET @sTemplate_Temp = @sTemplate_New;
                        END;
                    ELSE
                        IF @cType = 'PROGRESS'
                            BEGIN
                                SET @sTemplate_Temp = @sTemplate_Progress;
                            END;
                        ELSE
                            IF @cType = 'RESOLVED'
                                BEGIN
                                    SET @sTemplate_Temp = @sTemplate_Resolved;
                                END;
					
					-----------------------------------------------------------------------------	
                    SET @sTempArticle='';
                    SET @sLoopDtlStart = 0; 
                    SET @cCount = 1;
                    SET @sIsFirstRec = 'Y';
                    SELECT  @sLoopDtlStart = MIN(RowID) ,
                            @sLoopDtlCount = MAX(RowID)
                    FROM    #sTranList
                    WHERE   wSetRid = @sLoopStart + 1;

                    SET @sLoopDtlCount = ISNULL(@sLoopDtlCount, 0);
                    SET @cRecordCnt = @sLoopDtlCount - @sLoopDtlStart;

                    WHILE ( @sLoopDtlStart <= @sLoopDtlCount )
                        BEGIN
                            SELECT  @cTranDt = wDate ,
                                    @cRefNo = wRefNo ,
                                    @cContent = ISNULL(wContent, '') ,
                                    @cLastFollowDt = wLastFollowDt ,
                                    @cAgentCodeIn = wAgentCodeIn ,
                                    @cAgentCode = wAgentCode ,
                                    @cAgentCode_Display = ISNULL(wAgentCode_Display, '') ,
                                    @cAgentName = ISNULL(wAgentName, ''),
                                    @cRefRowID=wRefRowID,
                                    @cIntro=ISNULL(wAim, ''), 
                                    @cReceivedDeptStaff = CONCAT(wReceivedDeptName, IIF(NULLIF(wReceivedDeptName, '') IS NULL OR NULLIF(wReceivedStaffName, '') IS NULL, NULL, ' - '), wReceivedStaffName),
                                    @cUpdByName =ISNULL(wUpdByName, '') ,
                                    @cTypeName = ISNULL(wTypeName, '') ,
                                    @cSubTypeName = ISNULL(wSubTypeName, '') 
                            FROM    #sTranList
                            WHERE   wSetRid = @sLoopStart + 1
                                    AND RowID = @sLoopDtlStart;
					    
                            -- 如果簡介超過300個字，截取前面300字并在最後加上加5個點點 “.....”
                            -- 刪除産後空格
                            SET @cContent = ISNULL(LTRIM(RTRIM(@cContent)), '');
                            IF LEN(@cContent) > 300
                                SET @cContent = SUBSTRING(@cContent, 1, 300) + '.....';
                        	
                            -- 戶口身份
                            SELECT @cAgentIdentity = lu.wAgentIdentityName
                            FROM (SELECT wAgentCodeIn = @cAgentCodeIn) AS a
                            INNER JOIN RollsMary.dbo.fnGetAgentIdentity(@cAgentCodeIn) AS ai ON 1 = 1
                            INNER JOIN @sAgentIdentityLookup AS lu ON lu.wAgentIdentity = ai.wAgentIdentity
                            -- 星級
                            SELECT TOP 1 @cAgentIdentity = @cAgentIdentity + '/' + N'星級' 
                            FROM RollsMary.dbo.mAgentIdentity AS mi
                            LEFT JOIN RollsMary.dbo.mDepartment as dept ON dept.RowID = mi.wDeptRid
                            WHERE mi.wAgentCodeIn = @cAgentCodeIn AND mi.wType = 'STAR' AND dept.wCode = 'DEVELOP'

                            -- 所有跟進同事Group係埋一齊
                            SET @cFollowedDeptStaff =  STUFF((SELECT CONCAT(', ', wFollowDeptName, ' - ', wFollowByName) FROM #sFollowMessageList WHERE wRefRowID=@cRefRowID FOR XML PATH('')), 1, 2, N'');

							--First Record
                            IF @sIsFirstRec = 'Y'
                                BEGIN																			
                                    SET @sTemplate_Temp = REPLACE(@sTemplate_Temp, '<recordcount>', CAST(( @sLoopDtlCount - @sLoopDtlStart + 1 ) AS VARCHAR));
                                    SET @sIsFirstRec = 'N';									
                                END;
							----------------------------------------------
                            IF @cType = 'NEWADVICE'
                                BEGIN
                                    SET @sTemplateArticle_Temp=@sTemplateArticle_New;
                                END;
                            ELSE
                                IF @cType = 'PROGRESS'
                                    BEGIN
                                        SET @sTemplateArticle_Temp=@sTemplateArticle_Progress;
                                    END;
                                ELSE
                                    IF @cType = 'RESOLVED'
                                        BEGIN
                                            SET @sTemplateArticle_Temp=@sTemplateArticle_Resolved;
                                        END;

                            SET @cContent = REPLACE(@cContent,'\','\\');
	                        SET @cContent=REPLACE(@cContent,'"','\"');
                            SET @cIntro = REPLACE(@cIntro,'\','\\');    
	                        SET @cIntro=REPLACE(@cIntro,'"','\"');

                            SET @sTemplateArticle_Temp = REPLACE(@sTemplateArticle_Temp, '<title>', N'[需求編號：'+@cRefNo+N'](crm://'+@cAgentCodeIn+N'?section=complaint&id='+CAST(@cRefRowID AS VARCHAR(20)) +')');	
                            SET @sTemplateArticle_Temp = REPLACE(@sTemplateArticle_Temp, '<title_font_color>', '#5A5A59');
                            SET @sTemplateArticle_Temp = REPLACE(@sTemplateArticle_Temp, '<image_url>', '');
                            SET @sTemplateArticle_Temp = REPLACE(@sTemplateArticle_Temp, '<preview>', N'戶口　　：'+@cAgentCode_Display+' '+@cAgentName + N'\n身份　　：' + @cAgentIdentity +N'\n收集日期：'+(CONVERT(VARCHAR(16), @cTranDt, 120)) +N'\n收集部門：' + IIF(NULLIF(@cReceivedDeptStaff, '') IS NULL, N'沒有', @cReceivedDeptStaff) + N'\n跟進部門：' + IIF(NULLIF(@cFollowedDeptStaff, '') IS NULL, N'沒有', @cFollowedDeptStaff) +N'\n類別　　：'+IIF(NULLIF(@cTypeName, '') IS NULL, N'沒有', @cTypeName)+N'\n副類型　：'+IIF(NULLIF(@cSubTypeName, '') IS NULL, N'沒有', @cSubTypeName)+N'\n主題　　：' +@cIntro+ N'\n\n意見內容：\n'+@cContent);				
							
                            SET @sLoopFollowStart=0;
                            SET @sTempFollow='';
                            SET @sIsFirstRec = 'Y';
                            SELECT  @sLoopFollowStart = MIN(RowID) ,
                                    @sLoopFollowCount = MAX(RowID)
                            FROM    #sFollowMessageList l
                            WHERE   l.wRefRowID=@cRefRowID;
                     
                            SET @sLoopFollowCount = ISNULL(@sLoopFollowCount, 0);

                            WHILE ( @sLoopFollowStart <= @sLoopFollowCount )
                                BEGIN
                                    SELECT
                                            @cFollowByName=ISNULL(wFollowByName,''),
                                            @cDeptCode=ISNULL(wFollowDeptCd,''),
                                            @cDeptName = ISNULL(wFollowDeptName, ''),
                                            @cDetailContent=wContent,
                                            @cFollowDt=wDate,
                                            @cTaskSheetStatus=wTaskSheetStatus
                                    FROM    #sFollowMessageList
                                    WHERE   wRefRowID=@cRefRowID AND RowID=@sLoopFollowStart;

                                    SET @cDetailContent = REPLACE(@cDetailContent,'\','\\');
	                                SET @cDetailContent=REPLACE(@cDetailContent,'"','\"');

                                    SET @sFollowDetail_Temp=@sTemplateFollowDetail;
                                    
                                    IF @sIsFirstRec = 'Y'
                                       BEGIN
                                           SET @sIsFirstRec = 'N';	
                                       END;
                                    IF (NULLIF(@cDetailContent,'') IS NOT NULL)
                                       BEGIN
                                           SET @sFollowDetail_Temp = REPLACE(@sFollowDetail_Temp, '<detail>', N'跟進情況：'+@cTaskSheetStatus + N'\n跟進時間：'+(CONVERT(VARCHAR(16), @cFollowDt, 120))+ N'\n跟進人　：'+ @cDeptName + ' - ' + @cFollowByName + N'\n跟進內容：\n'+@cDetailContent);
                                       END;
                                    ELSE
                                       IF (NULLIF(@cDetailContent,'') IS NULL)
                                          BEGIN
                                              SET @sFollowDetail_Temp = REPLACE(@sFollowDetail_Temp, '<detail>', N'跟進情況：'+@cTaskSheetStatus +N'\n跟進時間：'+(CONVERT(VARCHAR(16), @cFollowDt, 120)) + N'\n跟進人　：'+ @cDeptName + ' - ' + @cFollowByName);
                                          END;
                                              
                                       SET @sTempFollow=@sTempFollow+@sFollowDetail_Temp;
                                       SET @sLoopFollowStart = @sLoopFollowStart + 1;

                                    END;
                            
                            IF @sTempFollow!=''
                               BEGIN
                                   SET @sTemplateArticle_Temp = REPLACE(@sTemplateArticle_Temp, '<body>', N'戶口　　：['+@cAgentCode_Display+' '+@cAgentName+N'](crm://'+@cAgentCodeIn+N')'+ N'\n身份　　：' + @cAgentIdentity + N'\n收集日期：'+(CONVERT(VARCHAR(16), @cTranDt, 120)) + N'\n收集部門：' + IIF(NULLIF(@cReceivedDeptStaff, '') IS NULL, N'沒有', @cReceivedDeptStaff) + N'\n跟進部門：' + IIF(NULLIF(@cFollowedDeptStaff, '') IS NULL, N'沒有', @cFollowedDeptStaff) + N'\n類別　　：'+IIF(NULLIF(@cTypeName, '') IS NULL, N'沒有', @cTypeName)+N'\n副類型　：'+IIF(NULLIF(@cSubTypeName, '') IS NULL, N'沒有', @cSubTypeName)+N'\n主題　　：' +@cIntro+ '\n\n' + @sTempFollow + N'\n\n意見內容：\n'+@cContent+N'\n\n經手人：'+@cUpdByName+ N'\n最後更新時間：'+(CONVERT(VARCHAR(16), @cLastFollowDt, 120)));
                               END; 
                            ELSE   
                               BEGIN
                                   SET @sTemplateArticle_Temp = REPLACE(@sTemplateArticle_Temp, '<body>', N'戶口　　：['+@cAgentCode_Display+' '+@cAgentName+N'](crm://'+@cAgentCodeIn+N')' + N'\n身份　　：' + @cAgentIdentity + N'\n收集日期：'+(CONVERT(VARCHAR(16), @cTranDt, 120))+ N'\n收集部門：' + IIF(NULLIF(@cReceivedDeptStaff, '') IS NULL, N'沒有', @cReceivedDeptStaff) + N'\n跟進部門：' + IIF(NULLIF(@cFollowedDeptStaff, '') IS NULL, N'沒有', @cFollowedDeptStaff) + N'\n類別　　：'+IIF(NULLIF(@cTypeName, '') IS NULL, N'沒有', @cTypeName)+N'\n副類型　：'+IIF(NULLIF(@cSubTypeName, '') IS NULL, N'沒有', @cSubTypeName)+N'\n主題　　：' +@cIntro+ N'\n\n跟進情況：待跟進'+N'\n\n意見內容：\n'+@cContent+N'\n\n經手人：'+@cUpdByName+N'\n\n最後更新時間：'+(CONVERT(VARCHAR(16), @cLastFollowDt, 120)));
                               END;  			
                            
                            SET @sTempArticle=@sTempArticle+@sTemplateArticle_Temp;
                            
                            IF @cCount <= @cRecordCnt
                            BEGIN
                                SET @sTempArticle = @sTempArticle + ','
                            END
                            SET @cCount = @cCount + 1;
                            SET @sLoopDtlStart = @sLoopDtlStart + 1;
                        END;                  
                   
                    IF ISNULL(@cFollowByLst, '') <> ''
                        BEGIN 

                            WITH    cteSendLst
                                      AS ( SELECT   u.wADAccount
                                           FROM     RollsMary.dbo.mUsr u
                                                    INNER JOIN ( SELECT item AS Rowid
                                                                 FROM   dbo.fnSplit(@cFollowByLst, ',')
                                                               ) AS s ON s.Rowid = u.RowID
                                         )
                                SELECT  @sFollowIdLst = STUFF(( SELECT  ',' + CAST(x.wADAccount AS VARCHAR)
                                                                FROM    cteSendLst x
                                                              FOR
                                                                XML PATH('')
                                                              ), 1, 1, '');

                            --PRINT @sFollowIdLst;
                            IF ( RTRIM(LTRIM(@sFollowIdLst)) = ',' )
                                BEGIN 
                                    SET @sFollowIdLst = '';
                                END;
                            --PRINT @sFollowIdLst;
                            SET @sTemplate_Temp = REPLACE(@sTemplate_Temp, '<names>', ISNULL(@sFollowIdLst, ''));
                        END; 
                    
                    SET @sTemplate_Temp = REPLACE(@sTemplate_Temp, '<articles>', @sTempArticle);                    
					----------------------------------------------------
                    --SELECT  @sTemplate_Temp;

                     SET @sTemplate_Temp = REPLACE(@sTemplate_Temp, '<group_id>', ''); 
                      
                    IF ( ISNULL(@sFollowIdLst, '') <> '')
                        BEGIN                                           
                            EXEC [spa].[WriteApiLog] @pCompNo = @sMainCompNo, @pApiName = N'CRM_Api_SunPeopleAdvice', @pQueryStr = @sURL, @pPostData = @sTemplate_Temp, @pTranType = 'O', @pSrc = 'MARY', @pResponse = N'', @pFailCnt = 0, @pReferRID = 0, @pStatus = 'O', @pActionDt = NULL, @pType = 'SYNC', @pRtnCode = @sAPILogRtnCode OUTPUT, @pErrMsg = @sAPILogErrMsg OUTPUT;
                        END; 

                    SET @sLoopStart = @sLoopStart + 1;
                END;  

           ------------------------------------------------ 
            SET @sLoopGroupStart = 0;
            
            SELECT  @sLoopGroupCount = COUNT(*)
            FROM    #sPreGroupTranGrpList ss;     
            
            SET @sLoopGroupCount = ISNULL(@sLoopGroupCount, 0);
		    
            WHILE ( @sLoopGroupStart < @sLoopGroupCount )
                BEGIN
            
                    SELECT  @cType = wType ,
                            @cRefRidAllLst = wRefRidLst 
                    FROM    #sPreGroupTranGrpList
                    WHERE   RowID = @sLoopGroupStart + 1;
			 	
                    INSERT  INTO #sGroupTranList
                            ( wSetRid ,
                              wType ,
                              wRefRowID ,
                              wDate ,
                              wRefNo ,
                              wContent ,
                              wLastFollowDt ,
                              wAgentCodeIn ,
                              wAgentCode ,
                              wAgentName ,
                              wAgentCode_Display ,
                              wAim,
                              wReceivedDeptName, -- 接收部門
                              wReceivedStaffName, -- 接收同事  
                              wUpdByName, -- 經手人
                              wTypeName , --類別
                              wSubTypeName  --副類別
			 	        )
                            SELECT  @sLoopGroupStart + 1 ,
                                    @cType ,
                                    c.RowID ,
                                    c.wDate ,
                                    c.wRefNo ,
                                    c.wContent ,
                                    c.wUpdDt ,
                                    c.wAgentCodeIn ,
                                    a.wAgentCode ,
                                    ( CASE WHEN ISNULL(a.wCName, '') != '' THEN a.wCName
                                           ELSE ISNULL(a.wEName, '')
                                      END ) ,
                                    a.wAgentCode_Display,
                                    c.wAim,
                                    ISNULL(NULLIF(deptR.wCName, ''), deptR.wEName),
                                    ISNULL(NULLIF(ruR.wCName, ''), ruR.wName),
                                    ISNULL(NULLIF(ru.wCName, ''), ru.wName),
                                    t.wTitle AS wTypeName,
                                    subt.wTitle AS wSubTypeName
                            FROM CRM.dbo.eAdvice c
                            INNER JOIN ( SELECT item AS Rowid
                                            FROM   dbo.fnSplit(@cRefRidAllLst, ',')
                                        ) AS s ON s.Rowid = c.RowID
                            INNER JOIN RollsMary.dbo.mAgent a ON a.wAgentCodeIn = c.wAgentCodeIn
                            LEFT JOIN RollsMary.dbo.mDepartment deptR ON deptR.wCode = c.wReceivedDeptCd AND NULLIF(deptR.wUserLineGrp, '') IS NULL
                            LEFT JOIN RollsMary.dbo.mUsr ruR ON ruR.RowID = c.wReceivedBy
                            LEFT JOIN RollsMary.dbo.mUsr ru ON ru.RowID = c.wUpdBy
                            LEFT JOIN CRM.dbo.mLookUp t ON t.wType = 'ADVICE_TYPE' AND t.wCode=c.wType AND t.wLangCd='zh-tw'
                            LEFT JOIN CRM.dbo.mLookUp subt ON subt.wType = 'ADVICE_SUB_TYPE' AND subt.wCode=c.wSubType  AND subt.wParentCode=c.wType AND subt.wLangCd='zh-tw'
                            ORDER BY c.wDate;
			 	
			 	--Loop Details
                    IF @cType = 'NEWADVICE'
                        BEGIN
                            SET @sTemplate_Temp = @sTemplate_New;
                        END;
                    ELSE
                        IF @cType = 'PROGRESS'
                            BEGIN
                                SET @sTemplate_Temp = @sTemplate_Progress;
                            END;
                        ELSE
                            IF @cType = 'RESOLVED'
                                BEGIN
                                    SET @sTemplate_Temp = @sTemplate_Resolved;
                                END;
			 	
			 	-----------------------------------------------------------------------------	
                    SET @sTempArticle='';
                    SET @sLoopDtlGroupStart = 0; 
                    SET @cCount = 1;
                    SET @sIsFirstRec = 'Y';
                    SELECT  @sLoopDtlGroupStart = MIN(RowID) ,
                            @sLoopDtlGroupCount = MAX(RowID)
                    FROM    #sGroupTranList
                    WHERE   wSetRid = @sLoopGroupStart + 1;
            
                    SET @sLoopDtlGroupCount = ISNULL(@sLoopDtlGroupCount, 0);
                    SET @cRecordCnt = @sLoopDtlGroupCount - @sLoopDtlGroupStart;

                    WHILE ( @sLoopDtlGroupStart <= @sLoopDtlGroupCount )
                        BEGIN
                            SELECT  @cTranDt = wDate ,
                                    @cRefNo = wRefNo ,
                                    @cContent = ISNULL(wContent, '') ,
                                    @cLastFollowDt = wLastFollowDt ,
                                    @cAgentCodeIn = wAgentCodeIn ,
                                    @cAgentCode = wAgentCode ,
                                    @cAgentCode_Display = ISNULL(wAgentCode_Display, '') ,
                                    @cAgentName = ISNULL(wAgentName, ''),
                                    @cRefRowID=wRefRowID,
                                    @cIntro=ISNULL(wAim, '') ,
                                    @cReceivedDeptStaff = CONCAT(wReceivedDeptName, IIF(NULLIF(wReceivedDeptName, '') IS NULL OR NULLIF(wReceivedStaffName, '') IS NULL, NULL, ' - '), wReceivedStaffName),
                                    @cUpdByName =ISNULL(wUpdByName, '') ,
                                    @cTypeName = ISNULL(wTypeName, '') ,
                                    @cSubTypeName = ISNULL(wSubTypeName, '') 
                            FROM    #sGroupTranList 
                            WHERE   wSetRid = @sLoopGroupStart + 1
                                    AND RowID = @sLoopDtlGroupStart;
			 			
                            -- 如果簡介超過300個字，截取前面300字并在最後加上加5個點點 “.....”
                            -- 刪除産後空格
                            SET @cContent = ISNULL(LTRIM(RTRIM(@cContent)), '');
                            IF LEN(@cContent) > 300
                                SET @cContent = SUBSTRING(@cContent, 1, 300) + '.....';

                            -- 戶口身份
                            SELECT @cAgentIdentity = lu.wAgentIdentityName
                            FROM (SELECT wAgentCodeIn = @cAgentCodeIn) AS a
                            INNER JOIN RollsMary.dbo.fnGetAgentIdentity(@cAgentCodeIn) AS ai ON 1 = 1
                            INNER JOIN @sAgentIdentityLookup AS lu ON lu.wAgentIdentity = ai.wAgentIdentity
                            -- 星級
                            SELECT TOP 1 @cAgentIdentity = @cAgentIdentity + '/' + N'星級' 
                            FROM RollsMary.dbo.mAgentIdentity AS mi
                            LEFT JOIN RollsMary.dbo.mDepartment as dept ON dept.RowID = mi.wDeptRid
                            WHERE mi.wAgentCodeIn = @cAgentCodeIn AND mi.wType = 'STAR' AND dept.wCode = 'DEVELOP'

                            -- 所有跟進同事Group係埋一齊
                            SET @cFollowedDeptStaff =  STUFF((SELECT CONCAT(', ', wFollowDeptName, ' - ', wFollowByName) FROM #sFollowMessageList WHERE wRefRowID=@cRefRowID FOR XML PATH('')), 1, 2, N'');
                        
			 			    --First Record
                            IF @sIsFirstRec = 'Y'
                                BEGIN																			
                                    SET @sTemplate_Temp = REPLACE(@sTemplate_Temp, '<recordcount>', CAST(( @sLoopDtlGroupCount - @sLoopDtlGroupStart + 1 ) AS VARCHAR));
                                    SET @sIsFirstRec = 'N';									
                                END;
			 			----------------------------------------------
                            IF @cType = 'NEWADVICE'
                                BEGIN
                                    SET @sTemplateArticle_Temp=@sTemplateArticle_New;
                                END;
                            ELSE
                                IF @cType = 'PROGRESS'
                                    BEGIN
                                        SET @sTemplateArticle_Temp=@sTemplateArticle_Progress;
                                    END;
                                ELSE
                                    IF @cType = 'RESOLVED'
                                        BEGIN
                                            SET @sTemplateArticle_Temp=@sTemplateArticle_Resolved;
                                        END;
                            
                            SET @cContent = REPLACE(@cContent,'\','\\');
	                        SET @cContent=REPLACE(@cContent,'"','\"');
                            SET @cIntro = REPLACE(@cIntro,'\','\\');
	                        SET @cIntro=REPLACE(@cIntro,'"','\"');
                            SET @sTemplateArticle_Temp = REPLACE(@sTemplateArticle_Temp, '<title>', N'[需求編號：'+@cRefNo+N'](crm://'+@cAgentCodeIn+N'?section=complaint&id='+CAST(@cRefRowID AS VARCHAR(20)) +')');	
                            SET @sTemplateArticle_Temp = REPLACE(@sTemplateArticle_Temp, '<title_font_color>', '#5A5A59');	
                            SET @sTemplateArticle_Temp = REPLACE(@sTemplateArticle_Temp, '<image_url>', '');
                            SET @sTemplateArticle_Temp = REPLACE(@sTemplateArticle_Temp, '<preview>', N'戶口　　：'+@cAgentCode_Display+' '+@cAgentName + N'\n身份　　：' + @cAgentIdentity +N'\n收集日期：'+(CONVERT(VARCHAR(16), @cTranDt, 120)) +N'\n收集部門：' + IIF(NULLIF(@cReceivedDeptStaff, '') IS NULL, N'沒有', @cReceivedDeptStaff) + N'\n跟進部門：' + IIF(NULLIF(@cFollowedDeptStaff, '') IS NULL, N'沒有', @cFollowedDeptStaff) +N'\n類別　　：'+IIF(NULLIF(@cTypeName, '') IS NULL, N'沒有', @cTypeName)+N'\n副類型　：'+IIF(NULLIF(@cSubTypeName, '') IS NULL, N'沒有', @cSubTypeName)+N'\n主題　　：' +@cIntro+ N'\n\n意見內容：\n'+@cContent);
                            
                            SET @sLoopFollowStart=0;
                            SET @sTempFollow='';
                            SET @sIsFirstRec = 'Y';
                            SELECT  @sLoopFollowStart = MIN(RowID) ,
                                    @sLoopFollowCount = MAX(RowID)
                            FROM    #sFollowMessageList l
                            WHERE   l.wRefRowID=@cRefRowID;
                     
                            SET @sLoopFollowCount = ISNULL(@sLoopFollowCount, 0);

                            WHILE ( @sLoopFollowStart <= @sLoopFollowCount )
                                BEGIN
                                    SELECT
                                            @cFollowByName=ISNULL(wFollowByName,''),
                                            @cDeptCode=ISNULL(wFollowDeptCd,''),
                                            @cDeptName = ISNULL(wFollowDeptName, ''),
                                            @cDetailContent=wContent,
                                            @cFollowDt=wDate,
                                            @cTaskSheetStatus=wTaskSheetStatus
                                    FROM    #sFollowMessageList
                                    WHERE   wRefRowID=@cRefRowID AND RowID=@sLoopFollowStart;

                                    SET @cDetailContent = REPLACE(@cDetailContent,'\','\\');
	                                SET @cDetailContent=REPLACE(@cDetailContent,'"','\"');

                                    SET @sFollowDetail_Temp=@sTemplateFollowDetail;

                                    IF @sIsFirstRec = 'Y'
                                       BEGIN
                                           SET @sIsFirstRec = 'N';	
                                       END;
                                    IF (NULLIF(@cDetailContent,'') IS NOT NULL)
                                       BEGIN
                                           SET @sFollowDetail_Temp = REPLACE(@sFollowDetail_Temp, '<detail>', N'跟進情況：'+@cTaskSheetStatus + N'\n跟進時間：'+(CONVERT(VARCHAR(16), @cFollowDt, 120))+ N'\n跟進人　：'+ @cDeptName + ' - ' + @cFollowByName + N'\n跟進內容：\n'+@cDetailContent);
                                       END;
                                    ELSE
                                       IF (NULLIF(@cDetailContent,'') IS NULL)
                                          BEGIN
                                              SET @sFollowDetail_Temp = REPLACE(@sFollowDetail_Temp, '<detail>', N'跟進情況：'+@cTaskSheetStatus +N'\n跟進時間：'+(CONVERT(VARCHAR(16), @cFollowDt, 120)) + N'\n跟進人　：'+ @cDeptName + ' - ' + @cFollowByName);
                                          END;

                                       SET @sTempFollow=@sTempFollow+@sFollowDetail_Temp;
                                       SET @sLoopFollowStart = @sLoopFollowStart + 1;

                                    END;
                            
                            IF @sTempFollow!=''
                               BEGIN
                                   SET @sTemplateArticle_Temp = REPLACE(@sTemplateArticle_Temp, '<body>', N'戶口　　：['+@cAgentCode_Display+' '+@cAgentName+N'](crm://'+@cAgentCodeIn+N')'+ N'\n身份　　：' + @cAgentIdentity + N'\n收集日期：'+(CONVERT(VARCHAR(16), @cTranDt, 120)) + N'\n收集部門：' + IIF(NULLIF(@cReceivedDeptStaff, '') IS NULL, N'沒有', @cReceivedDeptStaff) + N'\n跟進部門：' + IIF(NULLIF(@cFollowedDeptStaff, '') IS NULL, N'沒有', @cFollowedDeptStaff) + N'\n類別　　：'+IIF(NULLIF(@cTypeName, '') IS NULL, N'沒有', @cTypeName)+N'\n副類型　：'+IIF(NULLIF(@cSubTypeName, '') IS NULL, N'沒有', @cSubTypeName)+N'\n主題　　：' +@cIntro+ '\n\n' + @sTempFollow + N'\n\n意見內容：\n'+@cContent+N'\n\n經手人：'+@cUpdByName+ N'\n最後更新時間：'+(CONVERT(VARCHAR(16), @cLastFollowDt, 120)));
                               END; 
                            ELSE   
                               BEGIN
                                   SET @sTemplateArticle_Temp = REPLACE(@sTemplateArticle_Temp, '<body>', N'戶口　　：['+@cAgentCode_Display+' '+@cAgentName+N'](crm://'+@cAgentCodeIn+N')' + N'\n身份　　：' + @cAgentIdentity + N'\n收集日期：'+(CONVERT(VARCHAR(16), @cTranDt, 120))+ N'\n收集部門：' + IIF(NULLIF(@cReceivedDeptStaff, '') IS NULL, N'沒有', @cReceivedDeptStaff) + N'\n跟進部門：' + IIF(NULLIF(@cFollowedDeptStaff, '') IS NULL, N'沒有', @cFollowedDeptStaff) + N'\n類別　　：'+IIF(NULLIF(@cTypeName, '') IS NULL, N'沒有', @cTypeName)+N'\n副類型　：'+IIF(NULLIF(@cSubTypeName, '') IS NULL, N'沒有', @cSubTypeName)+N'\n主題　　：' +@cIntro+ N'\n\n跟進情況：待跟進'+N'\n\n意見內容：\n'+@cContent+N'\n\n經手人：'+@cUpdByName+N'\n\n最後更新時間：'+(CONVERT(VARCHAR(16), @cLastFollowDt, 120)));
                               END;  	
			 			
                            SET @sTempArticle=@sTempArticle+@sTemplateArticle_Temp;
                            
                            IF @cCount <= @cRecordCnt
                            BEGIN
                                SET @sTempArticle = @sTempArticle + ','
                            END
                            SET @cCount = @cCount + 1;
                            SET @sLoopDtlGroupStart = @sLoopDtlGroupStart + 1;
                        END;                  
                   
                    SET @sTemplate_Temp = REPLACE(@sTemplate_Temp, '<names>', @sName);
                    SET @sTemplate_Temp = REPLACE(@sTemplate_Temp, '<articles>', @sTempArticle); 
                    SET @sTemplate_Temp = REPLACE(@sTemplate_Temp, '<group_id>', @sGroupId); 
                    
                    IF ( ISNULL(@sGroupId, '') <> '' AND ISNULL(@cRefRidAllLst, '') <> '')
                        BEGIN                                           
                            EXEC [spa].[WriteApiLog] @pCompNo = @sMainCompNo, @pApiName = N'CRM_Api_SunPeopleAdvice', @pQueryStr = @sURL, @pPostData = @sTemplate_Temp, @pTranType = 'O', @pSrc = 'MARY', @pResponse = N'', @pFailCnt = 0, @pReferRID = 0, @pStatus = 'O', @pActionDt = NULL, @pType = 'SYNC', @pRtnCode = @sAPILogRtnCode OUTPUT, @pErrMsg = @sAPILogErrMsg OUTPUT;
                        END; 
            
                    SET @sLoopGroupStart = @sLoopGroupStart + 1;
                END;  

       
            SET @pErrCode = 0;
            SET @pErrMsg = '';
            COMMIT;
        END TRY
        BEGIN CATCH
            DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000);

            SELECT  @sErrorNum = ERROR_NUMBER() ,
                    @sCatchErrorMessage = ERROR_MESSAGE() ,
                    @xstate = XACT_STATE() ,
                    @sProcedureName = OBJECT_NAME(@@PROCID);

            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
            IF @pErrMsg <> @sCatchErrorMessage
                SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
            IF @sBeginTranCount = 0
                AND ( @xstate = 1
                      OR @xstate = -1
                    )
                BEGIN
			-- transaction created within this sp
                    ROLLBACK;
                END;

		-- Write Log
            EXEC spa.WriteErrorLog @sMainCompNo, @sMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;

        END CATCH;
        IF OBJECT_ID('tempdb..#sTypeList') IS NOT NULL
            DROP TABLE #sTypeList;
        IF OBJECT_ID('tempdb..#sPreTranList') IS NOT NULL
            DROP TABLE #sPreTranList;	
        IF OBJECT_ID('tempdb..#sPreTranGrpList') IS NOT NULL
            DROP TABLE #sPreTranGrpList;			 
        IF OBJECT_ID('tempdb..#sTranList') IS NOT NULL
            DROP TABLE #sTranList;	
        IF OBJECT_ID('tempdb..#sPreGroupTranGrpList') IS NOT NULL
            DROP TABLE #sPreGroupTranGrpList;			 
        IF OBJECT_ID('tempdb..#sGroupTranList') IS NOT NULL
            DROP TABLE #sGroupTranList;	
        IF OBJECT_ID('tempdb..#sFollowMessageList') IS NOT NULL
            DROP TABLE #sFollowMessageList;	
            
    END;

                           
GO
