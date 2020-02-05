SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spa].[SetComplaintRequestAssistantMonitorSummary]
    @pTableName VARCHAR(100),
    @pTableXML  XML
AS
    BEGIN
        SET NOCOUNT ON;

         -- 戶口跟進組、員工
        -------------------------------------------------------------------------------
        CREATE TABLE #vTeam (RowID BIGINT PRIMARY KEY);
        CREATE TABLE #vAgentFollowUsr (wUsrRid BIGINT PRIMARY KEY);
        CREATE TABLE #vTeamMembers (wADAccount VARCHAR(40) NOT NULL);

        IF NULLIF(@pTableName, '') IS NOT NULL
        BEGIN
            DECLARE @sAgentCodeIn   VARCHAR(14),
                    @sTimeStamp     DATETIME2(7),
                    @sTableRid      BIGINT,
                    @sFunction      VARCHAR(30),
                    @vFigureXML     XML,
                    @vUserXML       XML;

            DECLARE @sRuningIndex   INT,
                    @sRecCount      INT;

            DECLARE @vTable TABLE (RowNum INT IDENTITY(1, 1), RowID BIGINT);

            IF @pTableXML IS NOT NULL
            BEGIN
                INSERT INTO @vTable (RowID)
                SELECT DISTINCT tmp.RowID FROM (
                    SELECT RowID = T.tmp.value('@RowID', 'BIGINT')
                    FROM @pTableXML.nodes('DataSet/Record') T(tmp)
                ) tmp WHERE tmp.RowID > 0;
            END

            SET @sRuningIndex = 1;
            SET @sRecCount = (SELECT COUNT(1) FROM @vTable);

            WHILE @sRuningIndex <= @sRecCount
            BEGIN
                -- 必須清空數據
                DELETE FROM #vTeam;
                DELETE FROM #vAgentFollowUsr;
                DELETE FROM #vTeamMembers;

                SET @sTableRid = (SELECT TOP(1) RowID FROM @vTable WHERE RowNum = @sRuningIndex);
                    
                -- Write Api Log
                -----------------------------------------------------------------------------------
                IF @pTableName = 'eComplaint'
                BEGIN
                    SELECT @sAgentCodeIn = wAgentCodeIn, @sTimeStamp = wUpdDt, @sFunction = 'COMPLAINT' FROM dbo.eComplaint WITH(NOLOCK) WHERE RowID = @sTableRid;

                    SET @vFigureXML = (SELECT wFunction = @sFunction FOR XML RAW('Record'), ROOT('DataSet'));

                    -- 跟進人
                    INSERT INTO #vTeamMembers( wADAccount )
                    SELECT mu.wADAccount
                    FROM dbo.eComplaintFollow cf WITH(NOLOCK)
                    INNER JOIN RollsMary.dbo.mUsr mu WITH(NOLOCK) ON mu.RowID = cf.wFollowBy
                    WHERE cf.wComplaintRid = @sTableRid
                        AND ISNULL(mu.wADAccount, '') <> ''
                    GROUP BY mu.wADAccount;

                    --被投訴人
                    INSERT INTO #vTeamMembers( wADAccount )
                    SELECT mu.wADAccount
                    FROM dbo.eComplaint c WITH(NOLOCK) 
                    INNER JOIN RollsMary.dbo.mUsr mu WITH(NOLOCK) ON mu.RowID = c.wComplainBy
                    WHERE c.RowID = @sTableRid
                        AND ISNULL(mu.wADAccount, '') <> ''
                    GROUP BY mu.wADAccount;

                    -- 場面主管
                    INSERT INTO #vTeamMembers( wADAccount )
                    SELECT mu.wADAccount
                    FROM SUNERP.dbo.HierarchyGroupTeamCompany gtc WITH(NOLOCK)
                    INNER JOIN SUNERP.dbo.HierarchyGroupTeamMember gtm WITH(NOLOCK) ON gtm.TeamRID = gtc.TeamRID
                    INNER JOIN SUNERP.dbo.HierarchyGroupTeam gt WITH(NOLOCK) ON gt.RowID = gtm.TeamRID
                    INNER JOIN SUNERP.dbo.HierarchyGroup g WITH(NOLOCK) ON g.RowID = gt.GroupRID
                    INNER JOIN dbo.eComplaint c WITH(NOLOCK) ON c.wComplainCompNo = gtc.CompNo
                    INNER JOIN RollsMary.dbo.mUsr mu ON mu.RowID = gtm.UserRID
                    WHERE gtc.RecStatus = 'A'
                        AND gtm.RecStatus = 'A'
                        AND gt.RecStatus = 'A'
                        AND g.RecStatus = 'A'
                        AND c.RowID = @sTableRid
                        AND ISNULL(mu.wADAccount, '') <> ''
                    GROUP BY mu.wADAccount;

                    -- 投訴人員層級（上級要睇到下級被投訴人員的情況）
                    INSERT INTO #vTeamMembers( wADAccount )
                    SELECT mu.wADAccount
                    FROM SUNERP.dbo.HierarchyGroupTeamMember gtm WITH(NOLOCK) -- 下層員工
                    INNER JOIN SUNERP.dbo.HierarchyGroupTeamLevel gtl WITH(NOLOCK) ON gtl.TeamRID = gtm.TeamRID -- 上層組別
                    INNER JOIN SUNERP.dbo.HierarchyGroupTeamMember gtm_lvl WITH(NOLOCK) ON gtm_lvl.TeamRID = gtl.UpLvlTeamRID -- 上層組別員工
                    INNER JOIN SUNERP.dbo.HierarchyGroupTeam gt WITH(NOLOCK) ON gt.RowID = gtm.TeamRID
                    INNER JOIN SUNERP.dbo.HierarchyGroup g WITH(NOLOCK) ON g.RowID = gt.GroupRID
                    INNER JOIN RollsMary.dbo.mUsr mu WITH(NOLOCK) ON mu.RowID = gtm_lvl.UserRID
                    INNER JOIN dbo.eComplaint c WITH(NOLOCK) ON c.wComplainBy = gtm.UserRID
                    WHERE gtm_lvl.RecStatus = 'A'
                        AND gtl.RecStatus = 'A'
                        AND gtm.RecStatus = 'A'
                        AND gt.RecStatus = 'A'
                        AND g.RecStatus = 'A'
                        AND (gtm_lvl.UserRID = gtm.UserRID OR gtl.TeamRID <> gtl.UpLvlTeamRID) -- 本人 & 上級
                        AND c.RowID = @sTableRid
                        AND ISNULL(mu.wADAccount, '') <> ''
                    GROUP BY mu.wADAccount;
                END
                ELSE IF @pTableName = 'eAdvice'
                BEGIN
                    SELECT @sAgentCodeIn = wAgentCodeIn, @sTimeStamp = wUpdDt, @sFunction = IIF( wType = '01', 'ADVICE', 'REQUEST') FROM dbo.eAdvice WITH(NOLOCK) WHERE RowID = @sTableRid;

                    SET @vFigureXML = (SELECT wFunction = @sFunction FOR XML RAW('Record'), ROOT('DataSet'));

                    -- 跟進人
                    INSERT INTO #vTeamMembers( wADAccount )
                    SELECT mu.wADAccount
                    FROM dbo.eAdvice a WITH(NOLOCK)
                    INNER JOIN RollsMary.dbo.mUsr mu WITH(NOLOCK) ON mu.RowID = a.wFollowBy
                    WHERE a.RowID = @sTableRid
                        AND ISNULL(mu.wADAccount, '') <> ''
                    GROUP BY mu.wADAccount;
                END
                ELSE
                BEGIN
                    SET @sAgentCodeIn = NULL;
                    SET @sTimeStamp = NULL;
                    SET @vFigureXML = NULL;
                END
                
                IF NULLIF(@sAgentCodeIn, '') IS NOT NULL
                BEGIN
                    -- 戶口跟進人
                    INSERT INTO #vAgentFollowUsr(wUsrRid)
                    SELECT afd.wUsrRid 
                    FROM RollsMary.dbo.mAgentFollow af
                    INNER JOIN RollsMary.dbo.mAgentFollowDtl afd ON afd.wAgentFollowRid = af.RowID
                    WHERE af.wAgentCodeIn = @sAgentCodeIn
                        AND af.wStatus = 'A' AND af.wYearMth = ''
                        AND afd.wStatus = 'A' AND afd.wYearMth = ''
                    GROUP BY afd.wUsrRid;

                    -- 跟進組
                    INSERT INTO #vTeam( RowID )
                    SELECT tm.wTeamRID
                    FROM RollsMary.dbo.eTeamMembers tm
                    INNER JOIN RollsMary.dbo.mUsr mu ON mu.RowID = tm.wUsrRID
                    INNER JOIN #vAgentFollowUsr afu ON afu.wUsrRid = mu.RowID
                    WHERE tm.wStatus = 'A'
                        AND tm.wYearMth = ''
                        AND mu.wStatus <> 'DELETED'
                    GROUP BY tm.wTeamRID;

                    -- 更改數據會影響到： 跟進人 + 跟進組Leader
                    INSERT INTO #vTeamMembers( wADAccount )
                    SELECT mu.wADAccount
                    FROM RollsMary.dbo.eTeamMembers tm
                    INNER JOIN RollsMary.dbo.mUsr mu ON mu.RowID = tm.wUsrRID
                    LEFT JOIN #vAgentFollowUsr afu ON afu.wUsrRid = mu.RowID
                    LEFT JOIN  #vTeam t ON t.RowID = tm.wTeamRID
                    WHERE tm.wStatus = 'A'
                        AND tm.wYearMth = ''
                        AND mu.wStatus <> 'DELETED'
                        AND NULLIF(mu.wADAccount, '') IS NOT NULL
                        AND (afu.wUsrRid IS NOT NULL OR (t.RowID IS NOT NULL AND tm.wRole IN ('LEADER', 'MANAGER', 'MANAGEMENT')))
                    GROUP BY mu.wADAccount;
                    -------------------------------------------------------------------------------
                
                    -- Write api log to call sunpeople api
                    IF EXISTS (SELECT 1 FROM #vTeamMembers)
                    BEGIN
                        SET @vUserXML = (SELECT wADAccount FROM #vTeamMembers GROUP BY wADAccount FOR XML RAW('Record'), ROOT('DataSet'));
                    
                        EXEC RollsMary.spa.SUNMD_SetAssistantMonitorSummary @pUserXML   = @vUserXML,
                                                                            @pFigureXML = @vFigureXML,
                                                                            @pTimeStamp = @sTimeStamp;
                    END
                END
                -----------------------------------------------------------------------------------

                SET @sRuningIndex = @sRuningIndex + 1;
            END
        END

        IF OBJECT_ID('tempdb..#vTeam') IS NOT NULL
            DROP TABLE #vTeam;

        IF OBJECT_ID('tempdb..#vAgentFollowUsr') IS NOT NULL
            DROP TABLE #vAgentFollowUsr;

        IF OBJECT_ID('tempdb..#vTeamMembers') IS NOT NULL
            DROP TABLE #vTeamMembers;
    END
GO
