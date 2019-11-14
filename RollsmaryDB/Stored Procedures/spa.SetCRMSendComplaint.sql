SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCRMSendComplaint]
	/*
	exec RollsMary.[spa].[SetCRMSendComplaint] 2400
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
            @sDate DATETIME2(7) ,
            @sStartDateTime DATETIME2(7) ,
            @sEndDateTime DATETIME2(7) ,
            @sMainCompNo INT = 99 ,
            @sURL NVARCHAR(3000) ,
            @sName NVARCHAR(3000) ,
            @sGroupId NVARCHAR(3000) ,
            @sPostData NVARCHAR(MAX)= '' ,
            @sTemplate_Org NVARCHAR(MAX)= '' ,
            @sTemplate_New NVARCHAR(MAX)= '' ,		-- 新建投訴記錄, 前天新建立的投訴 (因為schedule job 是每日 00:00 運行, 所以schedule 是 check前一日的記錄)
            @sTemplate_Progress NVARCHAR(MAX)= '' , -- 跟進中投訴記錄 (包含所有目前所有未解決的記錄, 而且不是新建的)
            @sTemplate_Resolved NVARCHAR(MAX)= '' ,	-- 已解決投訴記錄, 昨天已解決的記錄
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
            @cSolveContent NVARCHAR(MAX),
            @cFollowDt DATETIME2(7),
            @sFollowDetail_Title NVARCHAR(30)= '',
            @cReceivedDeptStaff NVARCHAR(MAX), -- 接收部門/同事
            @cComplainDeptStaff NVARCHAR(MAX), -- 投訴部門/同事
            @cFollowedDeptStaff NVARCHAR(MAX); -- 跟進部門/同事    
        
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
              RowID INT IDENTITY(1, 1),
              RowNum INT,
              wType VARCHAR(30) ,
              wRefRid BIGINT ,
              wFollowBy BIGINT,
              wFollowType INT -- 1 -> 投訴跟進人，2 -> 戶口跟進人， 3 -> 戶口跟進人上級，4 -> 被投訴人員，5 -> 被投訴人員上級，6 -> 場面主管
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
              wTranDt DATETIME2(7) ,
              wLastFollowDt DATETIME2(7) ,
              wRefNo VARCHAR(30) ,
              wAgentCodeIn VARCHAR(14) ,
              wAgentCode NVARCHAR(40) ,
              wAgentName NVARCHAR(80) ,
              wAgentCode_Display NVARCHAR(60) ,
              wContent NVARCHAR(4000),
              wIntroduction NVARCHAR(2000),
              wReceivedDeptName NVARCHAR(100), -- 接收部門
              wReceivedStaffName  NVARCHAR(50), -- 接收同事
              wComplainDeptName NVARCHAR(100), -- 投訴部門
              wComplainStaffName NVARCHAR(50) -- 投訴部門
            );

        CREATE TABLE #sGroupTranList
            (
              RowID INT IDENTITY(1, 1) ,
              wSetRid INT ,
              wType VARCHAR(30) ,
              wRefRowID BIGINT ,
              wTranDt DATETIME2(7) ,
              wLastFollowDt DATETIME2(7) ,
              wRefNo VARCHAR(30) ,
              wAgentCodeIn VARCHAR(14) ,
              wAgentCode NVARCHAR(40) ,
              wAgentName NVARCHAR(80) ,
              wAgentCode_Display NVARCHAR(60) ,
              wContent NVARCHAR(4000),
              wIntroduction NVARCHAR(2000),
              wReceivedDeptName NVARCHAR(100), -- 接收部門
              wReceivedStaffName  NVARCHAR(50), -- 接收同事
              wComplainDeptName NVARCHAR(100), -- 投訴部門
              wComplainStaffName NVARCHAR(50) -- 投訴部門
            );

        CREATE TABLE #sRtnList
            (
              wType VARCHAR(30) ,
              wRecordCount INT ,
              wPreview NVARCHAR(MAX) ,
              wBody NVARCHAR(MAX)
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
              wSolveContent NVARCHAR(2000) ,
              wUpdDt DATETIME2(7) 
            );

		-- Define Type
        INSERT  INTO #sTypeList ( wType )
        VALUES ('NEWCOMPLAINT'),
               ('PROGRESS'),
               ('RESOLVED');

        SELECT  @sURL = wValue
        FROM    RollsMary.dbo.mSysTable
        WHERE   wItemCode = 'COMPLAINT_SUNPEOPLE_URL';
        
        SELECT  @sName = wValue
        FROM    RollsMary.dbo.mSysTable
        WHERE   wItemCode = 'COMPLAINT_SUNPEOPLE_NAME';
        
        SELECT  @sGroupId = wValue
        FROM    RollsMary.dbo.mSysTable
        WHERE   wItemCode = 'COMPLAINT_SUNPEOPLE_GROUPID';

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
        
		--SET @sTemplate_Org = REPLACE(@sTemplate_Org, '<names>', @sName);
        
		-- 最後要才更新, 如有Follower, 就唔需要有Group ID, 即Empty String
		--SET @sTemplate_Org = REPLACE(@sTemplate_Org, '<group_id>', @sGroupId);

        SET @sTemplate_Org = REPLACE(@sTemplate_Org, '<token>', '007f6c988553e05a49e129099e969a90');
        SET @sTemplate_Org = REPLACE(@sTemplate_Org, '<sender>', 'complaint.sunpeople@suncity-group.com');
        SET @sTemplate_Org = REPLACE(@sTemplate_Org, '<time>', CONVERT(VARCHAR(16), GETDATE(), 120));


        SET @sTemplate_New = @sTemplate_Org;
        SET @sTemplate_New = REPLACE(@sTemplate_New, '<titletypename>', N'新建的投訴記錄');			
        SET @sTemplate_New = REPLACE(@sTemplate_New, '<title_font_color>', '#8B3A4A');			
        SET @sTemplate_New = REPLACE(@sTemplate_New, '<title_bg_color>', '#D89191');
			
        SET @sTemplate_Progress = @sTemplate_Org;		
        SET @sTemplate_Progress = REPLACE(@sTemplate_Progress, '<titletypename>', N'跟進中的投訴記錄');
        SET @sTemplate_Progress = REPLACE(@sTemplate_Progress, '<title_font_color>', '#947810');
        SET @sTemplate_Progress = REPLACE(@sTemplate_Progress, '<title_bg_color>', '#ECD880');

        SET @sTemplate_Resolved = @sTemplate_Org;		
        SET @sTemplate_Resolved = REPLACE(@sTemplate_Resolved, '<titletypename>', N'已完成的投訴記錄');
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

        BEGIN TRY 
            IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END;

            DECLARE @sStartCrtDt DATETIME2(7) = '2018-01-01';

            -- 1 -> 投訴跟進人，2 -> 戶口跟進人， 3 -> 戶口跟進人上級，4 -> 被投訴人員，5 -> 被投訴人員上級，6 -> 場面主管，7 -> Global Manager
            -- SMS發送給投訴跟進人、戶口當前月跟進人
			-- New Complaint	
            ---------------------------------------------------------------------
            INSERT INTO #sPreTranList ( 
                wType ,
                wRefRid ,
                wFollowBy,
                wFollowType
            )
            -- 投訴跟進人
            SELECT  wType = 'NEWCOMPLAINT' ,
                    wRefRid = c.RowID ,
                    wFollowBy = ISNULL(d.wFollowBy, 0),
                    wFollowType = 1
            FROM CRM.dbo.eComplaint c
            LEFT JOIN CRM.dbo.eComplaintFollow d ON d.wComplaintRid = c.RowID
            WHERE c.wStatus = 'A'
                AND c.wCrtDt >= @sStartCrtDt -- 記錄為 2018/1/1 前create 的記錄 exclude
                AND c.wTranDt >= @sStartDateTime
                AND c.wTranDt < @sEndDateTime
                AND c.wComplaintStatus IN ( 'UNTREATED', 'PROGRESS' )
            GROUP BY c.RowID, d.wFollowBy
            -- 戶口跟進人
            UNION
            SELECT  wType = 'NEWCOMPLAINT' ,
                    wRefRid = c.RowID ,
                    wFollowBy = u.RowID,
                    wFollowType = 2
            FROM CRM.dbo.eComplaint c
            INNER JOIN RollsMary.dbo.mAgent AS a ON c.wAgentCodeIn=a.wAgentCodeIn
            INNER JOIN RollsMary.dbo.mAgentFollow AS f ON a.wAgentCodeIn = f.wAgentCodeIn
            INNER JOIN RollsMary.dbo.mAgentFollowDtl AS l ON f.RowID = l.wAgentFollowRid
            INNER JOIN RollsMary.dbo.mDepartment AS d ON f.wDeptRid = d.RowID
            INNER JOIN RollsMary.dbo.mUsr AS u ON l.wUsrRid = u.RowID
            WHERE c.wStatus = 'A' 
                AND c.wCrtDt >= @sStartCrtDt -- 記錄為 2018/1/1 前create 的記錄 exclude
                AND c.wTranDt >= @sStartDateTime
                AND c.wTranDt < @sEndDateTime
                AND c.wComplaintStatus IN ( 'UNTREATED', 'PROGRESS' )
                AND (d.wCode = 'DEVELOP' OR d.wCode = 'HOUSEKEEPER')
                AND f.wStatus = 'A' AND f.wYearMth = '' 
                AND l.wStatus = 'A' AND l.wYearMth = ''
            GROUP BY c.RowID , u.RowID;

			-- In Progress
            ---------------------------------------------------------------------
            INSERT INTO #sPreTranList ( 
                wType ,
                wRefRid ,
                wFollowBy,
                wFollowType
            )
            -- 投訴跟進人
            SELECT  wType = 'PROGRESS' ,
                    wRefRid = c.RowID ,
                    wFollowBy = ISNULL(d.wFollowBy, 0),
                    wFollowType = 1
            FROM CRM.dbo.eComplaint c
            LEFT JOIN #sPreTranList ptl ON ptl.wRefRid = c.RowID AND ptl.wType = 'NEWCOMPLAINT' -- 投訴跟進人
            LEFT JOIN CRM.dbo.eComplaintFollow d ON d.wComplaintRid = c.RowID
            WHERE c.wStatus = 'A'
                AND ptl.wRefRid IS NULL
                AND c.wCrtDt >= @sStartCrtDt -- 記錄為 2018/1/1 前create 的記錄 exclude
                AND c.wTranDt < @sEndDateTime
                AND c.wComplaintStatus IN ( 'UNTREATED', 'PROGRESS' )
            GROUP BY c.RowID , d.wFollowBy
            -- 戶口跟進人
            UNION
            SELECT  wType = 'PROGRESS' ,
                    wRefRid = c.RowID ,
                    wFollowBy = u.RowID,
                    wFollowType = 2
            FROM CRM.dbo.eComplaint c
            INNER JOIN RollsMary.dbo.mAgent AS a ON c.wAgentCodeIn=a.wAgentCodeIn
            INNER JOIN RollsMary.dbo.mAgentFollow AS f ON a.wAgentCodeIn = f.wAgentCodeIn
            INNER JOIN RollsMary.dbo.mAgentFollowDtl AS l ON f.RowID = l.wAgentFollowRid
            INNER JOIN RollsMary.dbo.mDepartment AS d ON f.wDeptRid = d.RowID
            INNER JOIN RollsMary.dbo.mUsr AS u ON l.wUsrRid = u.RowID
            LEFT JOIN #sPreTranList ptl ON ptl.wRefRid = c.RowID AND ptl.wType = 'NEWCOMPLAINT'
            WHERE c.wStatus = 'A'
                AND ptl.wRefRid IS NULL
                AND c.wCrtDt >= @sStartCrtDt -- 記錄為 2018/1/1 前create 的記錄 exclude
                AND c.wTranDt < @sEndDateTime
                AND c.wComplaintStatus IN ( 'UNTREATED', 'PROGRESS' )
                AND (d.wCode = 'DEVELOP' OR d.wCode = 'HOUSEKEEPER')
                AND f.wStatus = 'A' AND f.wYearMth = '' 
                AND l.wStatus = 'A' AND l.wYearMth = ''
            GROUP BY c.RowID , u.RowID;
           ---------------------------------------------------------------------

		   -- Resolved
           ---------------------------------------------------------------------
            INSERT INTO #sPreTranList ( 
                wType ,
                wRefRid ,
                wFollowBy,
                wFollowType
            )
            -- 投訴跟進人
            SELECT  wType = 'RESOLVED' ,
                    wRefRid = c.RowID ,
                    wFollowBy = ISNULL(d.wFollowBy, 0),
                    wFollowBy = 1
            FROM CRM.dbo.eComplaint c
            LEFT JOIN CRM.dbo.eComplaintFollow d ON d.wComplaintRid = c.RowID
            WHERE c.wStatus = 'A'  
                AND c.wCrtDt >= @sStartCrtDt -- 記錄為 2018/1/1 前create 的記錄 exclude
                AND c.wDealDt >= @sStartDateTime
                AND c.wDealDt < @sEndDateTime
                AND c.wComplaintStatus = 'RESOLVED'
            GROUP BY c.RowID , d.wFollowBy
            -- 戶口跟進人
            UNION 
            SELECT  wType = 'RESOLVED' ,
                    wRefRid = c.RowID ,
                    wFollowBy = u.RowID,
                    wFollowType = 2
            FROM    CRM.dbo.eComplaint c
            INNER JOIN RollsMary.dbo.mAgent AS a ON a.wAgentCodeIn = c.wAgentCodeIn
            INNER JOIN RollsMary.dbo.mAgentFollow AS f ON a.wAgentCodeIn = f.wAgentCodeIn
            INNER JOIN RollsMary.dbo.mAgentFollowDtl AS l ON f.RowID = l.wAgentFollowRid
            INNER JOIN RollsMary.dbo.mDepartment AS d ON f.wDeptRid = d.RowID
            INNER JOIN RollsMary.dbo.mUsr AS u ON l.wUsrRid = u.RowID
            WHERE c.wStatus = 'A'
                AND c.wCrtDt >= @sStartCrtDt -- 記錄為 2018/1/1 前create 的記錄 exclude
                AND c.wDealDt >= @sStartDateTime
                AND c.wDealDt < @sEndDateTime
                AND c.wComplaintStatus = 'RESOLVED'
                AND (d.wCode = 'DEVELOP' OR d.wCode = 'HOUSEKEEPER')
                AND f.wStatus = 'A' AND f.wYearMth = '' 
                AND l.wStatus = 'A' AND l.wYearMth = ''
            GROUP BY c.RowID , u.RowID; 
            ---------------------------------------------------------------------
            
            -- 1 -> 投訴跟進人，2 -> 戶口跟進人， 3 -> 戶口跟進人上級，4 -> 被投訴人員，5 -> 被投訴人員上級，6 -> 場面主管
            ---------------------------------------------------------------------
            -- 戶口跟進人上級
            INSERT INTO #sPreTranList ( 
                wType ,
                wRefRid ,
                wFollowBy,
                wFollowType
            )
            SELECT  wType = ptl.wType,
                    wRefRid = ptl.wRefRid ,
                    wFollowBy = u.RowID,
                    wFollowType = 3
            FROM #sPreTranList AS ptl
            INNER JOIN dbo.eTeamMembers AS etm ON etm.wUsrRID = ptl.wFollowBy
            INNER JOIN dbo.eTeamMembers AS other ON other.wTeamRID = etm.wTeamRID
            INNER JOIN RollsMary.dbo.mUsr AS u ON u.RowID = other.wUsrRID
            WHERE ptl.wFollowType = 2
                AND etm.wStatus = 'A'
                AND etm.wYearMth = ''
                AND other.wStatus = 'A'
                AND other.wYearMth = ''
                AND other.wRole <> 'MEMBER'
            GROUP BY ptl.wType, ptl.wRefRid, u.RowID;
            
            -- 被投訴人員
            INSERT INTO #sPreTranList ( 
                wType ,
                wRefRid ,
                wFollowBy,
                wFollowType
            )
            SELECT  wType = ptl.wType,
                    wRefRid = ptl.wRefRid,
                    wFollowBy = c.wComplainBy,
                    wFollowType = 4
            FROM CRM.dbo.eComplaint c 
            INNER JOIN #sPreTranList ptl ON ptl.wRefRid = c.RowID AND ptl.wFollowType = 1
            WHERE c.wComplainBy > 0
            GROUP BY ptl.wType, ptl.wRefRid, c.wComplainBy;

            -- 被投訴人員上級
            INSERT INTO #sPreTranList ( 
                wType ,
                wRefRid ,
                wFollowBy,
                wFollowType
            )
            SELECT  wType = ptl.wType,
                    wRefRid = ptl.wRefRid,
                    wFollowBy = sms_tm_lvl.UserRID,
                    wFollowType = 5
            FROM SUNERP.dbo.HierarchyGroupTeamMember sms_tm_self
            INNER JOIN SUNERP.dbo.HierarchyGroupTeamLevel sms_lvl ON sms_lvl.TeamRID = sms_tm_self.TeamRID -- 被投訴人員上層組別 
            INNER JOIN SUNERP.dbo.HierarchyGroupTeamMember sms_tm_lvl ON sms_tm_lvl.TeamRID = sms_lvl.UpLvlTeamRID -- 被投訴人員上層組別人員
            INNER JOIN #sPreTranList ptl ON ptl.wFollowBy = sms_tm_self.UserRID AND ptl.wFollowType = 4
            WHERE sms_tm_self.RecStatus = 'A'
                AND sms_lvl.RecStatus = 'A'
                AND sms_lvl.TeamRID <> sms_lvl.UpLvlTeamRID -- 不包含被投訴人員層級
                AND sms_tm_lvl.RecStatus = 'A'
            GROUP BY ptl.wType, ptl.wRefRid, sms_tm_lvl.UserRID;

            -- 場面主管
            ---------------------------------------------------------------------
            INSERT INTO #sPreTranList ( 
                wType ,
                wRefRid ,
                wFollowBy,
                wFollowType
            )
            SELECT  wType = ptl.wType,
                    wRefRid = ptl.wRefRid,
                    wFollowBy = sms_tm.UserRID,
                    wFollowType = 6
            FROM CRM.dbo.eComplaint c
            INNER JOIN #sPreTranList ptl ON ptl.wRefRid = c.RowID AND ptl.wFollowType = 1
            INNER JOIN SUNERP.dbo.HierarchyGroupTeamCompany sms_tc ON sms_tc.CompNo = c.wComplainCompNo
            INNER JOIN SUNERP.dbo.HierarchyGroupTeamMember sms_tm ON sms_tm.TeamRID = sms_tc.TeamRID
            WHERE c.wType = 'CASINO' -- 場面投訴
                AND sms_tc.RecStatus = 'A'
                AND sms_tm.RecStatus = 'A'
            GROUP BY ptl.wType, ptl.wRefRid, sms_tm.UserRID;
            ---------------------------------------------------------------------

            -- Global Manager
            ---------------------------------------------------------------------
             INSERT INTO #sPreTranList ( 
                wType ,
                wRefRid ,
                wFollowBy,
                wFollowType
            )
            SELECT  wType = ptl.wType,
                    wRefRid = ptl.wRefRid,
                    wFollowBy = sms_gm.UserRID,
                    wFollowType = 6
            FROM #sPreTranList ptl
            CROSS JOIN SUNERP.dbo.HierarchyGlobalManager sms_gm
            WHERE sms_gm.RecStatus = 'A'
            GROUP BY ptl.wType, ptl.wRefRid, sms_gm.UserRID;
            ---------------------------------------------------------------------

            -- 去重
           ---------------------------------------------------------------------
           ;WITH tPreTranList AS (
               SELECT RowID,
                      RowNum = ROW_NUMBER() OVER (PARTITION BY wType, wRefRid, wFollowBy ORDER BY RowID)
               FROM #sPreTranList
           )
           
           UPDATE ptl
           SET ptl.RowNum = tptl.RowNum
           FROM #sPreTranList ptl
           INNER JOIN tPreTranList tptl ON tptl.RowID = ptl.RowID;

           DELETE FROM #sPreTranList WHERE RowNum > 1;
           
           -- 刪除沒有wADAccount
           DELETE ptl FROM #sPreTranList ptl LEFT JOIN dbo.mUsr mu WITH(NOLOCK) ON mu.RowID = ptl.wFollowBy WHERE ISNULL(mu.wADAccount, '') = '';
           ---------------------------------------------------------------------
           
            -- Test 冇符合SMS發送要求嘅投訴
            -- DELETE FROM #sPreTranList;
            -----------------------------------------------冇符合SMS發送要求嘅投訴---------------------------------
            IF NOT EXISTS (SELECT 1 FROM #sPreTranList)
            BEGIN
                SELECT  @sURL = wValue
                FROM    RollsMary.dbo.mSysTable
                WHERE   wItemCode = 'SMS_SUNPEOPLE_URL';

                DECLARE @sTemplate_None NVARCHAR(MAX);

                SET @sTemplate_None = '{"names": "<names>","group_id":"<group_id>","token":"<token>","sender":"<sender>","text":"<text>"}';

                SET @sTemplate_None = REPLACE(@sTemplate_None, '<names>', '');
                SET @sTemplate_None = REPLACE(@sTemplate_None, '<group_id>', @sGroupId);
                SET @sTemplate_None = REPLACE(@sTemplate_None, '<token>', '007f6c988553e05a49e129099e969a90');
                SET @sTemplate_None = REPLACE(@sTemplate_None, '<sender>', 'complaint.sunpeople@suncity-group.com');
                SET @sTemplate_None = REPLACE(@sTemplate_None, '<text>', N'今天沒有相關的投訴記錄');

                --select @sTemplate_None;
                EXEC [spa].[WriteApiLog] @pCompNo = @sMainCompNo, @pApiName = N'CRM_Api_SunPeopleComplaint', @pQueryStr = @sURL, @pPostData = @sTemplate_None, @pTranType = 'O', @pSrc = 'MARY', @pResponse = N'', @pFailCnt = 0, @pReferRID = 0, @pStatus = 'O', @pActionDt = NULL, @pType = 'SYNC', @pRtnCode = @sAPILogRtnCode OUTPUT, @pErrMsg = @sAPILogErrMsg OUTPUT;
                
                IF @sBeginTranCount = 0 AND @@trancount > 0
                BEGIN
                    IF @pErrMsg <> ''
                        ROLLBACK TRAN;
                    ELSE
                        COMMIT TRAN;
                END;

                RETURN;
            END;
            --------------------------------------------END 冇符合SMS發送要求嘅投訴--------------------------------
                    
          --所有跟進人明細
            INSERT  INTO #sFollowMessageList
            ( RowID,
              wRowID ,
              wRefRowID ,
              wFollowBy ,
              wFollowByName ,
              wFollowDeptCd ,
              wFollowDeptName,
              wContent ,
              wSolveContent ,
              wUpdDt                            
            )
            SELECT  
                    Row_Number() OVER (PARTITION BY cf.wComplaintRid ORDER BY cf.RowID),
                    cf.RowID ,
                    cf.wComplaintRid ,
                    cf.wFollowBy ,
                    wFollowByName= CASE WHEN ISNULL(u.wCName, '') != '' THEN u.wCName ELSE ISNULL(u.wName, '') END,
                    ISNULL(NULLIF(d.wDeptCode_CRM, ''), d.wCode), -- 如果沒設定CRM部門Code，用RollsMary原來的部門Code
                    ISNULL(NULLIF(d.wCName, ''), d.wEName),
                    cf.wContent ,
                    cf.wSolveContent ,
                    cf.wUpdDt 
            FROM    CRM.dbo.eComplaintFollow cf 
                    INNER JOIN (SELECT DISTINCT wRefRid FROM #sPreTranList) p ON p.wRefRid=cf.wComplaintRid
                    LEFT JOIN RollsMary.dbo.musr u ON u.RowID=cf.wFollowBy
                    LEFT JOIN RollsMary.dbo.mDepartment d ON d.wCode=cf.wFollowDeptCd AND (NULLIF(wUserLineGrp,'') IS NULL)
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
                              wTranDt ,
                              wRefNo ,
                              wContent ,
                              wLastFollowDt ,
                              wAgentCodeIn ,
                              wAgentCode ,
                              wAgentName ,
                              wAgentCode_Display ,
                              wIntroduction,
                              wReceivedDeptName, -- 接收部門
                              wReceivedStaffName, -- 接收同事                                   
                              wComplainDeptName, -- 投訴部門
                              wComplainStaffName -- 投訴同事
					        )
                            SELECT  @sLoopStart + 1 ,
                                    @cType ,
                                    c.RowID ,
                                    c.wTranDt ,
                                    c.wRefNo ,
                                    c.wContent ,
                                    c.wUpdDt ,
                                    c.wAgentCodeIn ,
                                    a.wAgentCode ,
                                    ( CASE WHEN ISNULL(a.wCName, '') != '' THEN a.wCName
                                           ELSE ISNULL(a.wEName, '')
                                      END ) ,
                                    a.wAgentCode_Display,
                                    c.wIntroduction,
                                    ISNULL(NULLIF(deptR.wCName, ''), deptR.wEName),
                                    ISNULL(NULLIF(ruR.wCName, ''), ruR.wName),
                                    ISNULL(NULLIF(deptC.wCName, ''), deptC.wEName),
                                    ISNULL(NULLIF(ruC.wCName, ''), ruC.wName)
                            FROM    CRM.dbo.eComplaint c
                            INNER JOIN ( SELECT item AS Rowid
                                            FROM   dbo.fnSplit(@cRefRidLst, ',')
                                        ) AS s ON s.Rowid = c.RowID
                            INNER JOIN RollsMary.dbo.mAgent a ON a.wAgentCodeIn = c.wAgentCodeIn
                            LEFT JOIN RollsMary.dbo.mDepartment deptR ON deptR.wCode = c.wReceivedDeptCd AND NULLIF(deptR.wUserLineGrp, '') IS NULL
                            LEFT JOIN RollsMary.dbo.mDepartment deptC ON deptC.wCode = c.wComplainDeptCd AND NULLIF(deptC.wUserLineGrp, '') IS NULL
                            LEFT JOIN RollsMary.dbo.mUsr ruR ON ruR.RowID = c.wReceivedBy
                            LEFT JOIN RollsMary.dbo.mUsr ruC ON ruC.RowID = c.wComplainBy
                            ORDER BY c.wTranDt;
					
					--Loop Details
                    IF @cType = 'NEWCOMPLAINT'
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
                            SELECT  @cTranDt = wTranDt ,
                                    @cRefNo = wRefNo ,
                                    @cContent = ISNULL(wContent, '') ,
                                    @cLastFollowDt = wLastFollowDt ,
                                    @cAgentCodeIn = wAgentCodeIn ,
                                    @cAgentCode = wAgentCode ,
                                    @cAgentCode_Display = ISNULL(wAgentCode_Display, '') ,
                                    @cAgentName = ISNULL(wAgentName, ''),
                                    @cRefRowID=wRefRowID,
                                    @cIntro=CASE WHEN NULLIF(wIntroduction, '') IS NULL THEN wContent ELSE wIntroduction END, --如果界面的【簡介】字段沒有內容，則截取 【內容】作為預覽內容
                                    @cReceivedDeptStaff = CONCAT(wReceivedDeptName, IIF(NULLIF(wReceivedDeptName, '') IS NULL OR NULLIF(wReceivedStaffName, '') IS NULL, NULL, ' - '), wReceivedStaffName),
                                    @cComplainDeptStaff = CONCAT(wComplainDeptName, IIF(NULLIF(wComplainDeptName, '') IS NULL OR NULLIF(wComplainStaffName, '') IS NULL, NULL, ' - '), wComplainStaffName)
                            FROM    #sTranList
                            WHERE   wSetRid = @sLoopStart + 1
                                    AND RowID = @sLoopDtlStart;
					    
                            -- 如果簡介超過300個字，截取前面300字并在最後加上加5個點點 “.....”
                            -- 刪除産後空格
                            SET @cIntro = ISNULL(LTRIM(RTRIM(@cIntro)), '');
                            IF LEN(@cIntro) > 300
                                SET @cIntro = SUBSTRING(@cIntro, 1, 300) + '.....';
                        	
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
                            IF @cType = 'NEWCOMPLAINT'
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

                            SET @sTemplateArticle_Temp = REPLACE(@sTemplateArticle_Temp, '<title>', N'[投訴編號：'+@cRefNo+N'](crm://'+@cAgentCodeIn+N'?section=complaint&id='+CAST(@cRefRowID AS VARCHAR(20)) +')');	
                            SET @sTemplateArticle_Temp = REPLACE(@sTemplateArticle_Temp, '<title_font_color>', '#5A5A59');
                            SET @sTemplateArticle_Temp = REPLACE(@sTemplateArticle_Temp, '<image_url>', '');
                            SET @sTemplateArticle_Temp = REPLACE(@sTemplateArticle_Temp, '<preview>', N'戶口　　：'+@cAgentCode_Display+' '+@cAgentName + N'\n身份　　：' + @cAgentIdentity +N'\n投訴日期：'+(CONVERT(VARCHAR(16), @cTranDt, 120)) + N'\n投訴部門：' + IIF(NULLIF(@cComplainDeptStaff, '') IS NULL, N'沒有', @cComplainDeptStaff) + N'\n接收部門：' + IIF(NULLIF(@cReceivedDeptStaff, '') IS NULL, N'沒有', @cReceivedDeptStaff) + N'\n跟進部門：' + IIF(NULLIF(@cFollowedDeptStaff, '') IS NULL, N'沒有', @cFollowedDeptStaff) + N'\n\n投訴內容：\n'+@cIntro);				
							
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
                                            @cSolveContent=wSolveContent,
                                            @cFollowDt=wUpdDt
                                    FROM    #sFollowMessageList
                                    WHERE   wRefRowID=@cRefRowID AND RowID=@sLoopFollowStart;

                                    SET @cDetailContent = REPLACE(@cDetailContent,'\','\\');
	                                SET @cDetailContent=REPLACE(@cDetailContent,'"','\"');
                                    SET @cSolveContent = REPLACE(@cSolveContent,'\','\\');
	                                SET @cSolveContent=REPLACE(@cSolveContent,'"','\"');

                                    SET @sFollowDetail_Temp=@sTemplateFollowDetail;
                                    SET @sFollowDetail_Title='';
                                    
                                    IF @sIsFirstRec = 'Y'
                                       BEGIN
                                           SET @sFollowDetail_Title=N'跟進情況：';
                                           SET @sIsFirstRec = 'N';	
                                       END;
                                    IF ((NULLIF(@cDetailContent,'') IS NOT NULL) AND (NULLIF(@cSolveContent,'') IS NOT NULL))
                                       BEGIN
                                           SET @sFollowDetail_Temp = REPLACE(@sFollowDetail_Temp, '<detail>', N'跟進時間：'+(CONVERT(VARCHAR(16), @cFollowDt, 120)) + N'\n跟進人　：'+ @cDeptName + ' - ' + @cFollowByName + N'\n調查內容：'+@cDetailContent+N'\n解決內容：'+@cSolveContent);
                                       END;
                                    ELSE
                                       IF ((NULLIF(@cDetailContent,'') IS NULL) AND (NULLIF(@cSolveContent,'') IS NULL))
                                          BEGIN
                                              SET @sFollowDetail_Temp = REPLACE(@sFollowDetail_Temp, '<detail>', N'跟進時間：'+(CONVERT(VARCHAR(16), @cFollowDt, 120)) + N'\n跟進人　：'+ @cDeptName + ' - ' + @cFollowByName);
                                          END;
                                        ELSE
                                           IF ((NULLIF(@cDetailContent,'') IS NOT NULL) AND (NULLIF(@cSolveContent,'') IS NULL))
                                              BEGIN
                                                  SET @sFollowDetail_Temp = REPLACE(@sFollowDetail_Temp, '<detail>', N'跟進時間：'+(CONVERT(VARCHAR(16), @cFollowDt, 120)) + N'\n跟進人　：'+ @cDeptName + ' - ' + @cFollowByName + N'\n調查內容：'+@cDetailContent);
                                              END;
                                           ELSE
                                              IF ((NULLIF(@cDetailContent,'') IS NULL) AND (NULLIF(@cSolveContent,'') IS NOT NULL)) 
                                              BEGIN
                                                  SET @sFollowDetail_Temp = REPLACE(@sFollowDetail_Temp, '<detail>', N'跟進時間：'+(CONVERT(VARCHAR(16), @cFollowDt, 120)) + N'\n跟進人　：'+ @cDeptName + ' - ' + @cFollowByName + N'\n解決內容：'+@cSolveContent);
                                              END;
                                              
                                       SET @sFollowDetail_Temp=@sFollowDetail_Title+@sFollowDetail_Temp;
                                       SET @sTempFollow=@sTempFollow+@sFollowDetail_Temp;
                                       SET @sLoopFollowStart = @sLoopFollowStart + 1;

                                    END;
                            
                            IF @sTempFollow!=''
                               BEGIN
                                   SET @sTemplateArticle_Temp = REPLACE(@sTemplateArticle_Temp, '<body>', N'戶口　　：['+@cAgentCode_Display+' '+@cAgentName+N'](crm://'+@cAgentCodeIn+N')'+ N'\n身份　　：' + @cAgentIdentity + N'\n投訴日期：'+(CONVERT(VARCHAR(16), @cTranDt, 120)) + N'\n投訴部門：' + IIF(NULLIF(@cComplainDeptStaff, '') IS NULL, N'沒有', @cComplainDeptStaff) +N'\n接收部門：' + IIF(NULLIF(@cReceivedDeptStaff, '') IS NULL, N'沒有', @cReceivedDeptStaff) + N'\n跟進部門：' + IIF(NULLIF(@cFollowedDeptStaff, '') IS NULL, N'沒有', @cFollowedDeptStaff) + '\n\n' + @sTempFollow + N'\n投訴內容：\n'+@cContent+ N'\n\n最後更新時間：'+(CONVERT(VARCHAR(16), @cLastFollowDt, 120)));
                               END; 
                            ELSE   
                               BEGIN
                                   SET @sTemplateArticle_Temp = REPLACE(@sTemplateArticle_Temp, '<body>', N'戶口　　：['+@cAgentCode_Display+' '+@cAgentName+N'](crm://'+@cAgentCodeIn+N')' + N'\n身份　　：' + @cAgentIdentity + N'\n投訴日期：'+(CONVERT(VARCHAR(16), @cTranDt, 120))+ N'\n投訴部門：' + IIF(NULLIF(@cComplainDeptStaff, '') IS NULL, N'沒有', @cComplainDeptStaff) + N'\n接收部門：' + IIF(NULLIF(@cReceivedDeptStaff, '') IS NULL, N'沒有', @cReceivedDeptStaff) + N'\n跟進部門：' + IIF(NULLIF(@cFollowedDeptStaff, '') IS NULL, N'沒有', @cFollowedDeptStaff) + N'\n\n投訴內容：\n'+@cContent+N'\n\n最後更新時間：'+(CONVERT(VARCHAR(16), @cLastFollowDt, 120)));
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
                            EXEC [spa].[WriteApiLog] @pCompNo = @sMainCompNo, @pApiName = N'CRM_Api_SunPeopleComplaint', @pQueryStr = @sURL, @pPostData = @sTemplate_Temp, @pTranType = 'O', @pSrc = 'MARY', @pResponse = N'', @pFailCnt = 0, @pReferRID = 0, @pStatus = 'O', @pActionDt = NULL, @pType = 'SYNC', @pRtnCode = @sAPILogRtnCode OUTPUT, @pErrMsg = @sAPILogErrMsg OUTPUT;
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
                              wTranDt ,
                              wRefNo ,
                              wContent ,
                              wLastFollowDt ,
                              wAgentCodeIn ,
                              wAgentCode ,
                              wAgentName ,
                              wAgentCode_Display ,
                              wIntroduction,
                              wReceivedDeptName, -- 接收部門
                              wReceivedStaffName, -- 接收同事                             
                              wComplainDeptName, -- 投訴部門
                              wComplainStaffName -- 投訴同事
			 	        )
                            SELECT  @sLoopGroupStart + 1 ,
                                    @cType ,
                                    c.RowID ,
                                    c.wTranDt ,
                                    c.wRefNo ,
                                    c.wContent ,
                                    c.wUpdDt ,
                                    c.wAgentCodeIn ,
                                    a.wAgentCode ,
                                    ( CASE WHEN ISNULL(a.wCName, '') != '' THEN a.wCName
                                           ELSE ISNULL(a.wEName, '')
                                      END ) ,
                                    a.wAgentCode_Display,
                                    c.wIntroduction,
                                    ISNULL(NULLIF(deptR.wCName, ''), deptR.wEName),
                                    ISNULL(NULLIF(ruR.wCName, ''), ruR.wName),
                                    ISNULL(NULLIF(deptC.wCName, ''), deptC.wEName),
                                    ISNULL(NULLIF(ruC.wCName, ''), ruC.wName)
                            FROM CRM.dbo.eComplaint c
                            INNER JOIN ( SELECT item AS Rowid
                                            FROM   dbo.fnSplit(@cRefRidAllLst, ',')
                                        ) AS s ON s.Rowid = c.RowID
                            INNER JOIN RollsMary.dbo.mAgent a ON a.wAgentCodeIn = c.wAgentCodeIn
                            LEFT JOIN RollsMary.dbo.mDepartment deptR ON deptR.wCode = c.wReceivedDeptCd AND NULLIF(deptR.wUserLineGrp, '') IS NULL
                            LEFT JOIN RollsMary.dbo.mDepartment deptC ON deptC.wCode = c.wComplainDeptCd AND NULLIF(deptC.wUserLineGrp, '') IS NULL
                            LEFT JOIN RollsMary.dbo.mUsr ruR ON ruR.RowID = c.wReceivedBy
                            LEFT JOIN RollsMary.dbo.mUsr ruC ON ruC.RowID = c.wComplainBy
                            ORDER BY c.wTranDt;
			 	
			 	--Loop Details
                    IF @cType = 'NEWCOMPLAINT'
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
                            SELECT  @cTranDt = wTranDt ,
                                    @cRefNo = wRefNo ,
                                    @cContent = ISNULL(wContent, '') ,
                                    @cLastFollowDt = wLastFollowDt ,
                                    @cAgentCodeIn = wAgentCodeIn ,
                                    @cAgentCode = wAgentCode ,
                                    @cAgentCode_Display = ISNULL(wAgentCode_Display, '') ,
                                    @cAgentName = ISNULL(wAgentName, ''),
                                    @cRefRowID=wRefRowID,
                                    @cIntro=CASE WHEN NULLIF(wIntroduction, '') IS NULL THEN wContent ELSE wIntroduction END, --如果界面的【簡介】字段沒有內容，則截取 【內容】作為預覽內容
                                    @cReceivedDeptStaff = CONCAT(wReceivedDeptName, IIF(NULLIF(wReceivedDeptName, '') IS NULL OR NULLIF(wReceivedStaffName, '') IS NULL, NULL, ' - '), wReceivedStaffName),
                                    @cComplainDeptStaff = CONCAT(wComplainDeptName, IIF(NULLIF(wComplainDeptName, '') IS NULL OR NULLIF(wComplainStaffName, '') IS NULL, NULL, ' - '), wComplainStaffName)
                            FROM    #sGroupTranList 
                            WHERE   wSetRid = @sLoopGroupStart + 1
                                    AND RowID = @sLoopDtlGroupStart;
			 			
                            -- 如果簡介超過300個字，截取前面300字并在最後加上加5個點點 “.....”
                            -- 刪除産後空格
                            SET @cIntro = ISNULL(LTRIM(RTRIM(@cIntro)), '');
                            IF LEN(@cIntro) > 300
                                SET @cIntro = SUBSTRING(@cIntro, 1, 300) + '.....';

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
                            IF @cType = 'NEWCOMPLAINT'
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
                            SET @sTemplateArticle_Temp = REPLACE(@sTemplateArticle_Temp, '<title>', N'[投訴編號：'+@cRefNo+N'](crm://'+@cAgentCodeIn+N'?section=complaint&id='+CAST(@cRefRowID AS VARCHAR(20)) +')');	
                            SET @sTemplateArticle_Temp = REPLACE(@sTemplateArticle_Temp, '<title_font_color>', '#5A5A59');	
                            SET @sTemplateArticle_Temp = REPLACE(@sTemplateArticle_Temp, '<image_url>', '');
                            SET @sTemplateArticle_Temp = REPLACE(@sTemplateArticle_Temp, '<preview>', N'戶口　　：'+@cAgentCode_Display+' '+@cAgentName + N'\n身份　　：' + @cAgentIdentity + N'\n投訴日期：'+(CONVERT(VARCHAR(16), @cTranDt, 120)) + N'\n投訴部門：' + IIF(NULLIF(@cComplainDeptStaff, '') IS NULL, N'沒有', @cComplainDeptStaff) + N'\n接收部門：' + IIF(NULLIF(@cReceivedDeptStaff, '') IS NULL, N'沒有', @cReceivedDeptStaff) + N'\n跟進部門：' + IIF(NULLIF(@cFollowedDeptStaff, '') IS NULL, N'沒有', @cFollowedDeptStaff) + N'\n\n投訴內容：\n'+@cIntro);
                            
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
                                            @cSolveContent=wSolveContent,
                                            @cFollowDt=wUpdDt
                                    FROM    #sFollowMessageList
                                    WHERE   wRefRowID=@cRefRowID AND RowID=@sLoopFollowStart;

                                    SET @cDetailContent = REPLACE(@cDetailContent,'\','\\');
	                                SET @cDetailContent=REPLACE(@cDetailContent,'"','\"');
                                    SET @cSolveContent = REPLACE(@cSolveContent,'\','\\');
	                                SET @cSolveContent=REPLACE(@cSolveContent,'"','\"');

                                    SET @sFollowDetail_Temp=@sTemplateFollowDetail;
                                    SET @sFollowDetail_Title='';

                                    IF @sIsFirstRec = 'Y'
                                       BEGIN
                                           SET @sFollowDetail_Title=N'跟進情況：';
                                           SET @sIsFirstRec = 'N';	
                                       END;
                                    IF ((NULLIF(@cDetailContent,'') IS NOT NULL) AND (NULLIF(@cSolveContent,'') IS NOT NULL))
                                       BEGIN
                                           SET @sFollowDetail_Temp = REPLACE(@sFollowDetail_Temp, '<detail>', N'跟進時間：'+(CONVERT(VARCHAR(16), @cFollowDt, 120)) + N'\n跟進人　：'+ @cDeptName + ' - ' + @cFollowByName + N'\n調查內容：'+@cDetailContent+N'\n解決內容：'+@cSolveContent);
                                       END;
                                    ELSE
                                       IF ((NULLIF(@cDetailContent,'') IS NULL) AND (NULLIF(@cSolveContent,'') IS NULL))
                                          BEGIN
                                              SET @sFollowDetail_Temp = REPLACE(@sFollowDetail_Temp, '<detail>', N'跟進時間：'+(CONVERT(VARCHAR(16), @cFollowDt, 120)) + N'\n跟進人　：'+ @cDeptName + ' - ' + @cFollowByName);
                                          END;
                                        ELSE
                                           IF ((NULLIF(@cDetailContent,'') IS NOT NULL) AND (NULLIF(@cSolveContent,'') IS NULL))
                                              BEGIN
                                                  SET @sFollowDetail_Temp = REPLACE(@sFollowDetail_Temp, '<detail>', N'跟進時間：'+(CONVERT(VARCHAR(16), @cFollowDt, 120)) + N'\n跟進人　：'+ @cDeptName + ' - ' + @cFollowByName + N'\n調查內容：'+@cDetailContent);
                                              END;
                                           ELSE
                                              IF ((NULLIF(@cDetailContent,'') IS NULL) AND (NULLIF(@cSolveContent,'') IS NOT NULL)) 
                                              BEGIN
                                                  SET @sFollowDetail_Temp = REPLACE(@sFollowDetail_Temp, '<detail>', N'跟進時間：'+(CONVERT(VARCHAR(16), @cFollowDt, 120)) + N'\n跟進人　：'+ @cDeptName + ' - ' + @cFollowByName + N'\n解決內容：'+@cSolveContent);
                                              END;

                                       SET @sFollowDetail_Temp=@sFollowDetail_Title+@sFollowDetail_Temp;
                                       SET @sTempFollow=@sTempFollow+@sFollowDetail_Temp;
                                       SET @sLoopFollowStart = @sLoopFollowStart + 1;

                                    END;
                            
                            IF @sTempFollow!=''
                               BEGIN
                                   SET @sTemplateArticle_Temp = REPLACE(@sTemplateArticle_Temp, '<body>', N'戶口　　：['+@cAgentCode_Display+' '+@cAgentName+N'](crm://'+@cAgentCodeIn+N')' + N'\n身份　　：' + @cAgentIdentity + N'\n投訴日期：'+(CONVERT(VARCHAR(16), @cTranDt, 120))+ N'\n投訴部門：' + IIF(NULLIF(@cComplainDeptStaff, '') IS NULL, N'沒有', @cComplainDeptStaff) +N'\n接收部門：' + IIF(NULLIF(@cReceivedDeptStaff, '') IS NULL, N'沒有', @cReceivedDeptStaff) + N'\n跟進部門：' + IIF(NULLIF(@cFollowedDeptStaff, '') IS NULL, N'沒有', @cFollowedDeptStaff) + '\n\n' + @sTempFollow + N'\n投訴內容：\n'+@cContent + N'\n\n最後更新時間：'+(CONVERT(VARCHAR(16), @cLastFollowDt, 120)));
                               END; 
                            ELSE   
                               BEGIN
                                   SET @sTemplateArticle_Temp = REPLACE(@sTemplateArticle_Temp, '<body>', N'戶口　　：['+@cAgentCode_Display+' '+@cAgentName+N'](crm://'+@cAgentCodeIn+N')' + N'\n身份　　：' + @cAgentIdentity + N'\n投訴日期：'+(CONVERT(VARCHAR(16), @cTranDt, 120))+ N'\n投訴部門：' + IIF(NULLIF(@cComplainDeptStaff, '') IS NULL, N'沒有', @cComplainDeptStaff) +N'\n接收部門：' + IIF(NULLIF(@cReceivedDeptStaff, '') IS NULL, N'沒有', @cReceivedDeptStaff) + N'\n跟進部門：' + IIF(NULLIF(@cFollowedDeptStaff, '') IS NULL, N'沒有', @cFollowedDeptStaff) + N'\n\n投訴內容：\n'+@cContent+N'\n\n最後更新時間：'+(CONVERT(VARCHAR(16), @cLastFollowDt, 120)));
                               END;  	
			 			
                            SET @sTempArticle=@sTempArticle+@sTemplateArticle_Temp;
                            
                            IF @cCount <= @cRecordCnt
                            BEGIN
                                SET @sTempArticle = @sTempArticle + ','
                            END
                            SET @cCount = @cCount + 1;
                            SET @sLoopDtlGroupStart = @sLoopDtlGroupStart + 1;
                        END;                  
                   
                    SET @sTemplate_Temp = REPLACE(@sTemplate_Temp, '<names>', '');
                    SET @sTemplate_Temp = REPLACE(@sTemplate_Temp, '<articles>', @sTempArticle); 
                    SET @sTemplate_Temp = REPLACE(@sTemplate_Temp, '<group_id>', @sGroupId); 
                    
                    IF ( ISNULL(@sGroupId, '') <> '' AND ISNULL(@cRefRidAllLst, '') <> '')
                        BEGIN                                           
                            EXEC [spa].[WriteApiLog] @pCompNo = @sMainCompNo, @pApiName = N'CRM_Api_SunPeopleComplaint', @pQueryStr = @sURL, @pPostData = @sTemplate_Temp, @pTranType = 'O', @pSrc = 'MARY', @pResponse = N'', @pFailCnt = 0, @pReferRID = 0, @pStatus = 'O', @pActionDt = NULL, @pType = 'SYNC', @pRtnCode = @sAPILogRtnCode OUTPUT, @pErrMsg = @sAPILogErrMsg OUTPUT;
                        END; 
            
                    SET @sLoopGroupStart = @sLoopGroupStart + 1;
                END;  

       
            SET @pErrCode = 0;
            SET @pErrMsg = '';
            
            IF @sBeginTranCount = 0 AND @@trancount > 0
            BEGIN
                IF @pErrMsg <> ''
                    ROLLBACK TRAN;
                ELSE
                    COMMIT TRAN;
            END;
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
        IF OBJECT_ID('tempdb..#sRtnList') IS NOT NULL
            DROP TABLE #sRtnList;	
        IF OBJECT_ID('tempdb..#sPreGroupTranGrpList') IS NOT NULL
            DROP TABLE #sPreGroupTranGrpList;			 
        IF OBJECT_ID('tempdb..#sGroupTranList') IS NOT NULL
            DROP TABLE #sGroupTranList;	
        IF OBJECT_ID('tempdb..#sFollowMessageList') IS NOT NULL
            DROP TABLE #sFollowMessageList;	
            
    END;

                           
GO
