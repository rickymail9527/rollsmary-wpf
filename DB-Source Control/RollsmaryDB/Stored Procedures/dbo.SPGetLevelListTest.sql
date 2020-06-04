SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROC
    [dbo].[SPGetLevelListTest]
(
/*
		Select * from fnGetLevelList(getdate(), '', 'N','Y')  
		Select * from fnGetLevelList(getdate(), '', 'N','N')  
			inner join mAgent m on m.wAgentCodeIn = f.wAgentCodeIn
			Order by f.wLevel, m.wSort1, m.wSort2, m.wSort3 
		--- @pShowBaseLevel ='N' (Show the Last Level and skip the upper level, seem NO sp and view to use 'Y')
			select * From dbo.fnGetLevelList(null, '201307', 'Y', 'N') where wAgentCodeIn='1000032236' order by wagentcodeIn
		--- @@pBaseOnShareLevel ='Y' 
			('Y'- if the base level is belong to share level 2, then it skip the upper share level record [sharelevel<2])
			('N'- show all sharelevel record)
			select * From dbo.fnGetLevelList(null, '201307', 'N', 'N') where wLvlAgentCodeIn='1000010600' order by wagentcodeIn	-- ZX1
			select * From dbo.fnGetLevelList(null, '201307', 'N', 'N') where wAgentCodeIn='1000032236' order by wagentcodeIn	-- APP668
			select * From dbo.fnGetLevelList(null, '201307', 'N', 'Y') where wAgentCodeIn='1000032236' order by wagentcodeIn
	*/
@pShareDate
    DATETIME,
@pYearMth
    NVARCHAR (6),
@pShowBaseLevel
    NVARCHAR (1) = 'N',
-- Y/N (Y - show the base level wAgentLEvel=wLvlAgentLevel of mAgentLevel)
@pBaseOnShareLevel
    NVARCHAR (1) = 'N' -- 'Y' - use Share Level (eg. use for Rolling), 'N' - Show full Level (eg. use for marker)
)
AS
    BEGIN
        --------------------------------------------------------------------------------------
        DECLARE @sLevelList TABLE
            (
                wAgentCodeIn varchar (14),
                -- Agent
                wLvlAgentCodeIn varchar (14),
                -- upper agent
                wLevel INT,
                -- Level (1,2,3,7 [great than 4 set to 7])
                wIsShare INT,
                -- wAgentCodeIn is share or not
                wShareLevel INT,
                -- Share level of wAgentCodeIn
                wShareLevel_Grp INT,
                -- use to filter ShareGrp (1st,2nd) when @pBaseOnShareLevel is 'Y' (base on wAgentCodeIn + Upper_Share_level to search)
                wLvlShareLevel INT -- upper share Level of wAgentCodeIn
            )
        DECLARE @t1 DATETIME = GETDATE ()
        DECLARE
            @sMainCompNo INT,
            @sShareStartDate DATETIME,
            @sShareEndDate DATETIME,
            @sYearMth varchar (6)
        SELECT @sMainCompNo = wCompNo
        FROM mCompany
        WHERE wMain = 1;
        SET
            @sYearMth =
            @pYearMth
        IF (@pYearMth != '')
            BEGIN
                SELECT @sShareEndDate = wEndDate
                FROM mSettlePeriod
                WHERE
                    wCompNo = @sMainCompNo AND
                    wYear + wMonth = @sYearMth
            END
        ELSE
            BEGIN
                SELECT
                    @sYearMth = wYear + wMonth,
                    @sShareStartDate = wStartDate,
                    @sShareEndDate = wEndDate
                FROM mSettlePeriod
                WHERE
                    wCompNo = @sMainCompNo AND
                    CONVERT (DATE,
                             @pShareDate) BETWEEN wStartDate AND wEndDate
            END;
        WITH
            TmpAgentLevel AS (-- Filter the Level of request Period
                              SELECT
                                  v.wAgentCodeIn,
                                  v.wLvlAgentCodeIn,
                                  v.wAgentLevel,
                                  v.wIsShareGrp,
                                  v.wShareLevel
                              FROM mAgentLevel v
                              WHERE
                                  v.wEffectYearMth <= @sYearMth AND
                                  (v.wExpireYearMth = '' OR
                                   v.wExpireYearMth >= @sYearMth)
            --And (@pShowBaseLevel = 'N' Or wAgentCodeIn=wLvlAgentCodeIn)
            ),
            TmpShareList AS (-- Find the Max Setting Date and wCapitalAmt >0
                             SELECT
                                 DISTINCT
                                 e.wAgentCodeIn
                             FROM
                                 eCreditTran e
                                 INNER JOIN
                                 (
                                     SELECT
                                         wAgentCodeIn,
                                         MAX (wCurDateTime) AS wInputDateTime
                                     FROM eCreditTran
                                     WHERE CONVERT (DATE,
                                                    wCurDateTime) <= @sShareEndDate
                                     GROUP BY wAgentCodeIn
                                 )
                                 AS c
                                 ON
                                     e.wAgentCodeIn = c.wAgentCodeIn AND
                                     e.wCurDateTime = c.wInputDateTime
                             WHERE
                                 (e.wCapitalAmt > 0 OR e.wForeignCapitalAmt > 0) AND
                                 CONVERT (DATE,
                                          e.wCurDateTime) <= @sShareEndDate) --- Get All Level 2, 4 link with agent (amend)
        ,
            TmpAgentLevel_GetLevel_Share AS (-- Need to group because some old setting have two different AgentLevel with same agent
                                             -- eg get min wagentlevel if same agent have 2 ShareGrp with same sharelevel (早期問題) (eg. AAQ111 [1000031210],  201208)
                                             SELECT
                                                 v.wAgentCodeIn,
                                                 MIN (v.wAgentLevel) AS wAgentLevel,
                                                 MAX (v.wShareLevel) AS wShareLevel,
                                                 (CASE WHEN s.wAgentCodeIn IS NULL THEN 0
                                                  ELSE 1 END) AS wIsShare
                                             FROM
                                                 TmpAgentLevel v
                                                 -- Find Current ShareLevel of wAgentCodeIn (use Max),
                                                 -- eg. ZXB227 [4000029663] normal, AAQ111 [1000031210][201208] problem
                                                 INNER JOIN
                                                 (
                                                     SELECT
                                                         wAgentCodeIn,
                                                         MAX (wShareLevel) AS wMaxLevel
                                                     FROM TmpAgentLevel
                                                     GROUP BY wAgentCodeIn
                                                 )
                                                 v2
                                                 ON
                                                     v2.wAgentCodeIn = v.wAgentCodeIn AND
                                                     v2.wMaxLevel = v.wShareLevel
                                                 LEFT JOIN
                                                 TmpShareList s
                                                 ON v.wAgentCodeIn = s.wAgentCodeIn
                                             WHERE v.wIsShareGrp = 'Y'
                                             GROUP BY
                                                 v.wAgentCodeIn,
                                                 s.wAgentCodeIn) ----
        ---- Remark (if @pBaseOnShareLevel='Y' then show v.wShareLevel is null [level 1] or same share level with share List)
        INSERT
        INTO @sLevelList
        -- 公司 (0)
        SELECT
            wAgentCodeIn,
            wAgentCodeIn,
            0 AS wLevel,
            0 AS wIsShare,
            wShareLevel AS wShareLevel,
            0 AS wShareLevel_Grp,
            0 AS wLvlShareLevel
        FROM mAgent
        WHERE wAgentLevel = 0
        -- 大股東 (1), 股東組 (2), 股東 (3), 代理 (7)
        -- v.wAgentLevel - g.wAgentLevel (to find 2nd Share Group)
        -- eg. Agent level 5, the Related Share Group's Agent Level is 4 (not sharelevel), the 5-4+2=3 is Share Level
        UNION ALL
            SELECT
                v.wAgentCodeIn,
                v.wLvlAgentCodeIn,
                (CASE WHEN (v.wAgentLevel - ISNULL (glv.wAgentLevel,
                                                    2) + 2) > 3 THEN 7
                 ELSE (v.wAgentLevel - ISNULL (glv.wAgentLevel,
                                               2) + 2) END),
                ISNULL (g.wIsShare,
                        0),
                ISNULL (g.wShareLevel,
                        0),
                glv.wShareLevel AS wShareLevel_Grp,
                ISNULL (v.wShareLevel,
                        0) AS wLvlShareLevel
            FROM
                TmpAgentLevel v
                LEFT JOIN
                TmpAgentLevel_GetLevel_Share g
                ON g.wAgentCodeIn = v.wAgentCodeIn
                -- user to find 2nd Share's Agent at mAgentLevel (eg.1000031530), use for @pBaseOnShareLevel='Y'
                LEFT JOIN
                TmpAgentLevel_GetLevel_Share glv
                ON
                    glv.wAgentCodeIn = v.wAgentCodeIn AND
                    glv.wShareLevel = v.wShareLevel
            WHERE (@pShowBaseLevel = 'N' OR
                   (@pShowBaseLevel = 'Y' AND
                    v.wAgentCodeIn = v.wLvlAgentCodeIn))
        ---
        DELETE
            FROM @sLevelList
            WHERE
                wLevel = 7 AND
                wAgentCodeIn != wLvlAgentCodeIn
        IF (@pShowBaseLevel = 'N' AND
            @pBaseOnShareLevel = 'Y')
            BEGIN
                DELETE
                    FROM @sLevelList
                    WHERE
                        wLevel > 0 AND
                        wShareLevel_Grp IS NULL AND
                        wLvlShareLevel > 0
            END
        SELECT *
        FROM @slevelList
        PRINT DATEDIFF (MS,
                        @t1,
                        GETDATE ())
        --------------------------------------------------------------------------------------
        RETURN
    END


GO
