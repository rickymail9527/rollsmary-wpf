SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetMDKPI_AgentFollow]
(
    @pUsrRid AS BIGINT,
    @pYearMth AS VARCHAR(6),
    @pLineGrp AS NVARCHAR(10),
    @pRole AS VARCHAR(10),
    @pIsCurrent AS CHAR(1),
    @pTeamList AS VARCHAR(1000),
    @pJsonOutput NVARCHAR(MAX) OUTPUT
)
AS
/*

DECLARE  @pUsrRid AS BIGINT=0,
    @pYearMth AS VARCHAR(6)='201909',
    @pLineGrp AS NVARCHAR(10)='',
    @pRole AS VARCHAR(10)='LEADER',
    @pIsCurrent AS CHAR(1)='',
    @pTeamList AS VARCHAR(1000)='',
    @pJsonOutput NVARCHAR(MAX) 	   */
BEGIN
    SET NOCOUNT ON;

    CREATE TABLE #sAgentListFinal
    (
        wTeamRID BIGINT,
        wGroupID NVARCHAR(100),
        wUsrRiD BIGINT,
        wRole VARCHAR(10),
        wLvlAgentCodeIn VARCHAR(14),
        wAgentCodeIn VARCHAR(14),
        wIsFollow VARCHAR(1), -- 'Y' = Follow Agent    
        wKPIDevelopmentRateType VARCHAR(10),
        wIncludeCreditRatioTarget VARCHAR(1),
        wIsBossSpecial VARCHAR(1),
        wIsBossCustomer VARCHAR(1),
		wAgentLevelIsStopM  VARCHAR(1)
	);

    --DECLARE @pUsrRid BIGINT = 0,           --User ID
    --        @pYearMth VARCHAR(6) = '201510',
    --        @pLineGrp NVARCHAR(10) = '',
    --        @pRole VARCHAR(10) = 'LEADER', --身份 MEMBER | LEADER
    --        @pIsCurrent VARCHAR(1) = 'Y',
    --        @pTeamList VARCHAR(1000) = ''; --Filter Team

    --DECLARE #sAgentList TABLE
    --(
    --    wTeamRID                BIGINT,
    --    wGroupID                NVARCHAR(100),
    --    wUsrRiD                 BIGINT,
    --    wRole                   VARCHAR(10),
    --    wLvlAgentCodeIn         VARCHAR(14),
    --    wAgentCodeIn            VARCHAR(14),
    --    wIsFollow               VARCHAR(1), -- 'Y' = Follow Agent    
    --    wKPIDevelopmentRateType VARCHAR(10)
    --);

    CREATE TABLE #sAgentList
    (
        wTeamRID BIGINT,
        wGroupID NVARCHAR(100),
        wUsrRiD BIGINT,
        wRole VARCHAR(10),
        wLvlAgentCodeIn VARCHAR(14),
        wAgentCodeIn VARCHAR(14),
        wIsFollow VARCHAR(1), -- 'Y' = Follow Agent    
        wKPIDevelopmentRateType VARCHAR(10),
        wIncludeCreditRatioTarget VARCHAR(1),
        wIsBossSpecial VARCHAR(1),
        wIsBossCustomer VARCHAR(1),
		wAgentLevelIsStopM  VARCHAR(1)
    );

    SET @pYearMth = CASE
                        WHEN ISNULL(@pYearMth, '') = '' THEN
                            FORMAT(GETDATE(), 'yyyyMM')
                        ELSE
                            @pYearMth
                    END;
    SET @pRole = ISNULL(@pRole, '');


    DECLARE @sUseArch VARCHAR(1);
    SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'));

    SET @pTeamList
        = CAST(IIF(ISNULL(@pTeamList, CAST(0 AS VARCHAR(1000))) = CAST(0 AS VARCHAR(1000)), '', @pTeamList) AS VARCHAR(1000));

    --所有組員
    ;
    CREATE TABLE #sAllTeamMembers
    (
        RowID BIGINT,
        wRole VARCHAR(30),
        wTeamRID BIGINT,
        wStatus CHAR(1),
        wYearMth VARCHAR(6),
        wUsrRID BIGINT,
        wGroupID NVARCHAR(100),
        wKPIDevelopmentRateType VARCHAR(10),
        wIncludeCreditRatioTarget VARCHAR(1)
    );

    --所有跟進的戶口
    ;
    CREATE TABLE #sAgentFollow
    (
        wTeamRid BIGINT,
        wGroupID NVARCHAR(100),
        wUsrRid BIGINT,
        wAgentCodeIn VARCHAR(14)
    );

    --Get Team
    ;
    DECLARE @sTeam TABLE
    (
        wTeamRID BIGINT,
        wGroupID NVARCHAR(100),
        wKPIDevelopmentRateType VARCHAR(10),
        wIncludeCreditRatioTarget VARCHAR(1)
    );

    CREATE TABLE #sAgentLabelIdentity
    (
        wAgentCodeIn VARCHAR(14),
        wDepartmentCD VARCHAR(30),
        wType VARCHAR(30),
        wValue VARCHAR(50)
    );

    CREATE TABLE #sTeamFilter
    (
        RowId INT,
        item NVARCHAR(4000)
    );

    -- Add Filter
    INSERT INTO #sTeamFilter
    SELECT RowId,
           item
    FROM dbo.fnSplit(@pTeamList, ',');

    -- Get [停M] / [壞帳] / [老闆特批] / [老闆客] By YearMth
    WITH cteData
    AS (SELECT ROW_NUMBER() OVER (PARTITION BY malih.wAgentCodeIn,
                                               malih.wDepartmentCD,
                                               malih.wType
                                  ORDER BY malih.wYearMth DESC
                                 ) AS RN,
               *
        FROM dbo.mAgentLabelIdentityHist AS malih
        WHERE malih.wYearMth <= @pYearMth)
    INSERT INTO #sAgentLabelIdentity
    SELECT d.wAgentCodeIn,
           d.wDepartmentCD,
           d.wType,
           d.wValue
    FROM cteData AS d
    WHERE d.RN = 1;






    INSERT INTO @sTeam
    SELECT DISTINCT
           etm.wTeamRID,
           mt.wGroupID,
           mt.wKPIDevelopmentRateType,
           mt.wIncludeCreditRatioTarget
    FROM dbo.eTeamMembers AS etm WITH (NOLOCK)
        INNER JOIN dbo.mTeam AS mt
            ON etm.wTeamRID = mt.wOrgRID
               AND etm.wYearMth = mt.wYearMth
        INNER JOIN dbo.mDepartment AS md
            ON md.RowID = mt.wDeptRID
        INNER JOIN #sTeamFilter AS tf
            ON etm.wTeamRID = tf.item
               OR @pTeamList = ''
    WHERE (
              (
                  @pIsCurrent = 'Y'
                  AND etm.wYearMth = ''
              )
              OR
              (
                  @pIsCurrent = 'N'
                  AND etm.wYearMth = @pYearMth
              )
          )
          AND etm.wStatus = 'A'
          AND
          (
              etm.wUsrRID = @pUsrRid
              OR (ISNULL(@pUsrRid, 0) = 0)
          )
          AND md.wCode = 'DEVELOP'
          AND mt.wExcludeMDKPI = 'N'
    UNION ALL
    SELECT DISTINCT
           vtm.wTeamRID,
           mt.wGroupID,
           mt.wKPIDevelopmentRateType,
           mt.wIncludeCreditRatioTarget
    FROM arch.vwTeamMembers AS vtm WITH (NOLOCK)
        INNER JOIN dbo.mTeam AS mt
            ON vtm.wTeamRID = mt.wOrgRID
               AND vtm.wYearMth = mt.wYearMth
        INNER JOIN dbo.mDepartment AS md
            ON md.RowID = mt.wDeptRID
        INNER JOIN #sTeamFilter AS tf
            ON vtm.wTeamRID = tf.item
               OR @pTeamList = ''
    WHERE @sUseArch = 'Y'
          AND @pIsCurrent = 'N'
          AND vtm.wYearMth = @pYearMth
          AND vtm.wStatus = 'A'
          AND
          (
              vtm.wUsrRID = @pUsrRid
              OR (ISNULL(@pUsrRid, 0) = 0)
          )
          AND md.wCode = 'DEVELOP'
          AND mt.wExcludeMDKPI = 'N' -- OP#21157 新CHECKBOX "不包含KPI業績", 該組別所有員工都不跟蹤KPI 出糧 (無業績)

    --SELECT * FROM @sTeam
    -----------------------------------------------------------------------------------

    --獲取所有組員
    ;
    INSERT INTO #sAllTeamMembers
    (
        RowID,
        wRole,
        wTeamRID,
        wStatus,
        wYearMth,
        wUsrRID,
        wGroupID,
        wKPIDevelopmentRateType,
        wIncludeCreditRatioTarget
    )
    SELECT etm.RowID,
           CAST(etm.wRole AS VARCHAR(10)),
           etm.wTeamRID,
           etm.wStatus,
           etm.wYearMth,
           etm.wUsrRID,
           t.wGroupID,
           t.wKPIDevelopmentRateType,
           t.wIncludeCreditRatioTarget
    FROM dbo.eTeamMembers AS etm WITH (NOLOCK)
        INNER JOIN @sTeam AS t
            ON etm.wTeamRID = t.wTeamRID
    WHERE (
              (
                  @pIsCurrent = 'Y'
                  AND etm.wYearMth = ''
              )
              OR
              (
                  @pIsCurrent = 'N'
                  AND etm.wYearMth = @pYearMth
              )
          )
          AND etm.wStatus = 'A'
          --AND etm.wRole = 'MEMBER'
          AND
          (
              etm.wUsrRID = @pUsrRid
              OR @pRole != 'MEMBER'
          )
    UNION ALL
    SELECT vtm.RowID,
           vtm.wRole,
           vtm.wTeamRID,
           vtm.wStatus,
           vtm.wYearMth,
           vtm.wUsrRID,
           t.wGroupID,
           t.wKPIDevelopmentRateType,
           t.wIncludeCreditRatioTarget
    FROM arch.vwTeamMembers AS vtm WITH (NOLOCK)
        INNER JOIN @sTeam AS t
            ON vtm.wTeamRID = t.wTeamRID
    WHERE @sUseArch = 'Y'
          AND @pIsCurrent = 'N'
          AND vtm.wYearMth = @pYearMth
          AND vtm.wStatus = 'A'
          --AND vtm.wRole = 'MEMBER'
          AND
          (
              vtm.wUsrRID = @pUsrRid
              OR @pRole != 'MEMBER'
          )



    --SELECT * FROM #sAllTeamMembers
    -----------------------------------------------------------------------------------

    --獲取所有跟進的戶口
    ;
    WITH cteAllAgentFollow
    AS (SELECT maf.wAgentCodeIn,
               maf.wOrgRID,
               maf.wTeamRid,
               t.wGroupID
        FROM dbo.mAgentFollow AS maf WITH (NOLOCK)
            INNER JOIN @sTeam AS t
                ON maf.wTeamRid = t.wTeamRID
        WHERE (
                  (
                      @pIsCurrent = 'Y'
                      AND maf.wYearMth = ''
                  )
                  OR
                  (
                      @pIsCurrent = 'N'
                      AND maf.wYearMth = @pYearMth
                  )
              )
    --AND maf.wStatus = 'A'
    ),
         cteAllAgentFollowDtl
    AS (SELECT mafd.wAgentFollowRid,
               mafd.wUsrRid
        FROM dbo.mAgentFollowDtl AS mafd WITH (NOLOCK)
        WHERE (
                  (
                      @pIsCurrent = 'Y'
                      AND mafd.wYearMth = ''
                  )
                  OR
                  (
                      @pIsCurrent = 'N'
                      AND mafd.wYearMth = @pYearMth
                  )
              )
              --AND mafd.wStatus = 'A'
              AND mafd.wIsComm = 'Y' -- OP#21155 KPI 週期業績歸屬, 只拎 wIsComm = 'Y', 不再睇 wStatus = 'A'
         )
    INSERT INTO #sAgentFollow
    (
        wAgentCodeIn,
        wUsrRid,
        wTeamRid,
        wGroupID
    )
    SELECT maf.wAgentCodeIn,
           mafd.wUsrRid,
           maf.wTeamRid,
           maf.wGroupID
    FROM cteAllAgentFollowDtl AS mafd
        INNER JOIN cteAllAgentFollow AS maf WITH (NOLOCK)
            ON maf.wOrgRID = mafd.wAgentFollowRid
        LEFT JOIN #sAgentLabelIdentity AS bl
            ON bl.wAgentCodeIn = maf.wAgentCodeIn
               AND bl.wType = 'BLACKLIST'
        LEFT JOIN #sAgentLabelIdentity AS sm
            ON sm.wAgentCodeIn = maf.wAgentCodeIn
               AND sm.wType = 'STOPM'
    WHERE ISNULL(bl.wValue, 'N') = 'N'
          AND ISNULL(sm.wValue, 'N') = 'N';
    --SELECT maf.wAgentCodeIn,
    --       mafd.wUsrRid,
    --       maf.wTeamRid,
    --       maf.wGroupID
    --FROM cteAllAgentFollowDtl AS mafd
    --INNER JOIN cteAllAgentFollow AS maf WITH (NOLOCK)
    --INNER JOIN dbo.mAgentExt AS mae
    --    ON mae.wAgentCodeIn = maf.wAgentCodeIn
    --    ON maf.wOrgRID = mafd.wAgentFollowRid
    --WHERE mae.wStopM = 'N' -- OP#21156 EXCLUDE [停M] / [壞帳] / [老闆特批] 戶口業績 (都不用計算給SALES / LEADER / MANAGER)
    --      AND mae.wCreditBlackList = 'N';

    --SELECT * FROM #sAgentFollow
    -----------------------------------------------------------------------------------

    --跟進戶口的下線
    DECLARE @sTmpGrpLevelList TABLE
    (
        wAgentCodeIn VARCHAR(14),
        wLvlAgentCodeIn VARCHAR(14),
        wTeamRID BIGINT
    );

    --獲取戶口的所有下線
    INSERT INTO @sTmpGrpLevelList
    (
        wAgentCodeIn,
        wLvlAgentCodeIn,
        wTeamRID
    )
    SELECT mal.wAgentCodeIn,
           mal.wLvlAgentCodeIn,
           tal.wTeamRid
    FROM dbo.mAgentLevel AS mal WITH (NOLOCK)
        INNER JOIN #sAgentFollow AS tal
            ON tal.wAgentCodeIn = mal.wLvlAgentCodeIn
        --AND mal.wAgentCodeIn = CASE
        --                           WHEN tal.wGroupID = 'PLAYER' THEN
        --                               tal.wAgentCodeIn
        --                           ELSE
        --                               mal.wAgentCodeIn
        --                       END
        INNER JOIN dbo.mAgent AS ma
            ON mal.wAgentCodeIn = ma.wAgentCodeIn
    WHERE mal.wEffectYearMth <= @pYearMth
          AND
          (
              mal.wExpireYearMth IS NULL
              OR mal.wExpireYearMth = ''
              OR mal.wExpireYearMth >= @pYearMth
          )
    GROUP BY mal.wAgentCodeIn,
             mal.wLvlAgentCodeIn,
             tal.wTeamRid;

    --SELECT * FROM @sTmpGrpLevelList

    -----------------------------------------------------------------------------------

    CREATE TABLE #sFilteredAgentLabelIdentity
    (
        wAgentCodeIn VARCHAR(14),
        wDepartmentCD VARCHAR(30),
        wType VARCHAR(30),
        wValue VARCHAR(50)
    );

    INSERT INTO #sFilteredAgentLabelIdentity
    SELECT DISTINCT
           l.wAgentCodeIn,
           l.wDepartmentCD,
           l.wType,
           l.wValue
    FROM @sTmpGrpLevelList AS g
        INNER JOIN #sAgentLabelIdentity AS l
            ON l.wAgentCodeIn = g.wLvlAgentCodeIn
    WHERE (
              l.wType = 'BOSS_SPECIAL'
              AND l.wValue = 'Y'
          )
          OR
          (
              l.wType = 'BOSS_CUSTOMER'
              AND l.wValue = 'Y'
          ) 
		  OR
          (
              l.wType = 'STOPM'
              AND l.wValue = 'Y'
          );


    INSERT INTO #sAgentList
    (
        wTeamRID,
        wGroupID,
        wUsrRiD,
        wRole,
        wLvlAgentCodeIn,
        wAgentCodeIn,
        wIsFollow,
        wKPIDevelopmentRateType,
        wIncludeCreditRatioTarget,
        wIsBossSpecial,
        wIsBossCustomer,
		wAgentLevelIsStopM
    )
    SELECT etm.wTeamRID,
           etm.wGroupID,
           etm.wUsrRID,
           etm.wRole,
           gl.wLvlAgentCodeIn,
           gl.wAgentCodeIn,
           CASE
               WHEN gl.wAgentCodeIn = gl.wLvlAgentCodeIn THEN
                   'Y'
               ELSE
                   'N'
           END AS wIsFollow,
           etm.wKPIDevelopmentRateType,
           etm.wIncludeCreditRatioTarget,
           IIF(mai.wValue IS NULL, 'N', mai.wValue),
           IIF(bc.wValue IS NULL, 'N', bc.wValue),
		   IIF(stopm.wValue IS NULL, 'N', stopm.wValue)
    FROM #sAllTeamMembers AS etm
        INNER JOIN #sAgentFollow AS af
            ON (
                   af.wUsrRid = etm.wUsrRID
                   AND af.wTeamRid = etm.wTeamRID
               )
        INNER JOIN @sTmpGrpLevelList AS gl
            ON af.wTeamRid = gl.wTeamRID
               AND af.wAgentCodeIn = gl.wLvlAgentCodeIn
        INNER JOIN dbo.mAgent AS ma WITH (NOLOCK)
            ON ma.wAgentCodeIn = af.wAgentCodeIn
        LEFT JOIN #sFilteredAgentLabelIdentity AS mai
            ON mai.wAgentCodeIn = gl.wLvlAgentCodeIn
               AND mai.wType = 'BOSS_SPECIAL'
        LEFT JOIN #sFilteredAgentLabelIdentity AS bc
            ON bc.wAgentCodeIn = gl.wLvlAgentCodeIn
               AND bc.wType = 'BOSS_CUSTOMER'
		LEFT JOIN #sFilteredAgentLabelIdentity AS stopm
		    ON stopm.wAgentCodeIn = gl.wLvlAgentCodeIn
               AND bc.wType = 'STOPM'
    --LEFT JOIN dbo.mAgentIdentity AS mai
    --       ON mai.wAgentCodeIn = gl.wLvlAgentCodeIn
    --          AND mai.wType = 'BOSS_SPECIAL'
    WHERE (
              @pLineGrp = ''
              OR ma.wLineGrp = @pLineGrp
              OR ma.wViewGrp = @pLineGrp
          );

    DECLARE @sSameAgent TABLE
    (
        wAgentCodeIn VARCHAR(14)
    );

    DECLARE @sDownAgent TABLE
    (
        wAgentCodeIn VARCHAR(14)
    );

    DECLARE @sKeepAgent TABLE
    (
        wLvlAgentCodeIn VARCHAR(14),
        wAgentCodeIn VARCHAR(14)
    );

    DECLARE @sDelAgent TABLE
    (
        wLvlAgentCodeIn VARCHAR(14),
        wAgentCodeIn VARCHAR(14)
    );

    INSERT INTO @sSameAgent
    SELECT staf.wAgentCodeIn
    FROM #sAgentList AS staf
    GROUP BY staf.wAgentCodeIn
    HAVING COUNT(1) > 1;

    INSERT INTO @sDownAgent
    SELECT staf.wAgentCodeIn
    FROM @sSameAgent AS sa
        INNER JOIN #sAgentList AS staf
            ON sa.wAgentCodeIn = staf.wAgentCodeIn
    WHERE staf.wIsFollow = 'Y';

    INSERT INTO @sKeepAgent
    SELECT staf.wLvlAgentCodeIn,
           staf.wAgentCodeIn
    FROM @sDownAgent AS da
        INNER JOIN #sAgentList AS staf
            ON da.wAgentCodeIn = staf.wLvlAgentCodeIn;

    INSERT INTO @sDelAgent
    (
        wAgentCodeIn,
        wLvlAgentCodeIn
    )
    SELECT staf.wAgentCodeIn,
           staf.wLvlAgentCodeIn
    FROM @sKeepAgent AS ka
        INNER JOIN #sAgentList AS staf
            ON ka.wAgentCodeIn = staf.wAgentCodeIn
               AND ka.wLvlAgentCodeIn <> staf.wLvlAgentCodeIn;



    INSERT INTO #sAgentListFinal
    (
        wTeamRID,
        wGroupID,
        wUsrRiD,
        wRole,
        wLvlAgentCodeIn,
        wAgentCodeIn,
        wIsFollow,
        wKPIDevelopmentRateType,
        wIncludeCreditRatioTarget,
        wIsBossSpecial,
        wIsBossCustomer,
		wAgentLevelIsStopM
    )
    SELECT staf.wTeamRID,
           staf.wGroupID,
           staf.wUsrRiD,
           staf.wRole,
           staf.wLvlAgentCodeIn,
           staf.wAgentCodeIn,
           staf.wIsFollow,
           staf.wKPIDevelopmentRateType,
           staf.wIncludeCreditRatioTarget,
           staf.wIsBossSpecial,
           staf.wIsBossCustomer,
		   staf.wAgentLevelIsStopM
    FROM #sAgentList AS staf
        LEFT JOIN @sDelAgent AS da
            ON da.wAgentCodeIn = staf.wAgentCodeIn
               AND da.wLvlAgentCodeIn = staf.wLvlAgentCodeIn   	 
    WHERE da.wLvlAgentCodeIn IS NULL;



    SET @pJsonOutput =
    (
        SELECT * FROM #sAgentListFinal AS salf FOR JSON AUTO, INCLUDE_NULL_VALUES
    );

    DROP TABLE #sAgentListFinal;
    DROP TABLE #sAgentFollow;
    DROP TABLE #sAgentLabelIdentity;
    DROP TABLE #sAgentList;
    DROP TABLE #sAllTeamMembers;
    DROP TABLE #sTeamFilter;
    DROP TABLE #sFilteredAgentLabelIdentity;
END;

GO
