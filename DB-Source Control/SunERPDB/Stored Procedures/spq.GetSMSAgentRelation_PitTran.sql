SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetSMSAgentRelation_PitTran]
    @pAgentCodeIn VARCHAR(14),
    @pOtherAgent  CHAR(1)       = 'N', -- N = 相關戶口 | Y = 其他戶口
    @pCustCName   NVARCHAR(100) = N'',
    @pCustIDNo    VARCHAR(30)   = ''
AS
--DECLARE
--	@pAgentCodeIn VARCHAR(14) = '1000061157',
--    @pOtherAgent  CHAR(1)       = 'N', -- N = 相關戶口 | Y = 其他戶口
--    @pCustCName   NVARCHAR(100) = N'',
--	@pCustIDNo    VARCHAR(30) = ''
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;
    --exec [spq].[GetAgentRelation_Display] '1000010180', 'A'

    ---- 9. 客人名exclude以下情況:    2字 - [*總], [*哥], [*姐]    3字 - [*先生], [*小姐], [*老闆]
    --IF (
    --       LEN(@pCustCName) <= 2
    --       AND
    --       (
    --           @pCustCName LIKE N'%總'
    --           OR @pCustCName LIKE N'%哥'
    --           OR @pCustCName LIKE N'%姐'
    --       )
    --   )
    --   OR
    --   (
    --       LEN(@pCustCName) <= 3
    --       AND
    --       (
    --           @pCustCName LIKE N'%先生'
    --           OR @pCustCName LIKE N'%小姐'
    --           OR @pCustCName LIKE N'%老闆'
    --       )
    --   )
    --BEGIN
    --    SET @pCustCName = '';
    --END;

    WITH cteAllAgentRelation AS
    (
        SELECT ear.wRelation,
               ear.wRelateAgentCodeIn,
               ear.wAgentCodeIn,
               ear.wStatus
        FROM RollsMary.dbo.eAgentRelation AS ear
        WHERE ear.wStatus = 'A'
              AND
              (
                  @pOtherAgent = 'A'
                  OR
                  (
                      @pOtherAgent = 'N'
                      AND ear.wRelation IN ( 'AGENT', 'NORELATION' )
                  )
                  OR
                  (
                      @pOtherAgent = 'Y'
                      AND ear.wRelation NOT IN ( 'AGENT', 'NORELATION' )
                  )
              )
        UNION
        SELECT vwar.wRelation,
               vwar.wRelateAgentCodeIn,
               vwar.wAgentCodeIn,
               vwar.wStatus
        FROM RollsMary.arch.vwAgentRelation AS vwar
        WHERE vwar.wStatus = 'A'
              AND
              (
                  @pOtherAgent = 'A'
                  OR
                  (
                      @pOtherAgent = 'N'
                      AND vwar.wRelation IN ( 'AGENT', 'NORELATION' )
                  )
                  OR
                  (
                      @pOtherAgent = 'Y'
                      AND vwar.wRelation NOT IN ( 'AGENT', 'NORELATION' )
                  )
              )
    ),
         cteSys_RelateAgent AS
    (
        SELECT CASE WHEN ag_Relate.wType = 'AUTH' THEN ag_Relate.wUpLvlAgentCodeIn ELSE ag_Relate.wAgentCodeIn END AS wAgentCodeIn,
               ag_Relate.wAgentCode,
               ag_Relate.wAgentCode_Display,
               ag_Relate.wCName																					   AS wAgentCName,
               'AGENT'                                                                                             AS wRelation,
               ag_Relate.wAuthIdentity,
               ag_Relate.wIDNo,
               ag_Relate.wBirthDate,
               'N'                                                                                                 AS wIsManual
        FROM RollsMary.dbo.mAgent       AS ag
        INNER JOIN RollsMary.dbo.mAgent AS ag_Relate
            ON ag.wAgentCodeIn <> ag_Relate.wAgentCodeIn
               AND ag.wCName = ag_Relate.wCName
               AND
               (
                   (
                       ag.wIDNo = ag_Relate.wIDNo
                       AND ISNULL(ag.wIDNo, '') <> ''
                   )
                   OR
                   (
                       ag.wBirthDate = ag_Relate.wBirthDate
                       AND ISNULL(ag.wBirthDate, '') <> ''
                   )
               )
               AND
               (
                   (
                       ag_Relate.wType = 'Auth'
                       AND ag_Relate.wAuthIdentity IN ( 'Owner', 'MDBoss', 'Boss' )
                   )
                   OR (ag_Relate.wType = 'Agent')
               )
               AND (ag_Relate.wUpLvlAgentCodeIn <> ag.wAgentCodeIn)
               AND ag_Relate.wAgentLevel > 2
               AND ag_Relate.wAgentNo != ''
        INNER JOIN RollsMary.dbo.mAgent AS ag_Relate_Agent
            ON ag_Relate.wUpLvlAgentCodeIn = ag_Relate_Agent.wAgentCodeIn
        LEFT JOIN cteAllAgentRelation   AS ar
            ON (
                   ar.wAgentCodeIn = ag.wAgentCodeIn
                   AND
                   (
                       (
                           ag_Relate.wType <> 'AUTH'
                           AND ar.wRelateAgentCodeIn = ag_Relate.wAgentCodeIn
                       )
                       OR
                       (
                           ag_Relate.wType = 'AUTH'
                           AND ar.wRelateAgentCodeIn = ag_Relate.wUpLvlAgentCodeIn
                       )
                   )
               )
               OR
               (
                   (
                       (
                           ag_Relate.wType <> 'AUTH'
                           AND ar.wAgentCodeIn = ag_Relate.wAgentCodeIn
                       )
                       OR
                       (
                           ag_Relate.wType = 'AUTH'
                           AND ar.wAgentCodeIn = ag_Relate.wUpLvlAgentCodeIn
                       )
                   )
                   AND ar.wRelateAgentCodeIn = ag.wAgentCodeIn
               )
        WHERE ag.wAgentCodeIn = @pAgentCodeIn
              AND @pOtherAgent = 'N'
              AND ag_Relate.wStatus <> 'T'
              --如果唔係AGENT 要CHECK 對應AGENT 係咪停用
              AND
              (
                  ag_Relate_Agent.wStatus <> 'T'
                  OR ag_Relate.wType = 'AGENT'
              )
              AND
              (
                  ar.wRelation IS NULL
                  OR ar.wRelation = 'AGENT'
              )
    ),
         cteSys_RelateAuth AS
    (
        SELECT CASE WHEN ag_Relate.wType = 'AUTH' THEN ag_Relate.wUpLvlAgentCodeIn ELSE ag_Relate.wAgentCodeIn END AS wAgentCodeIn,
               ag_Relate.wAgentCode,
               ag_Relate.wAgentCode_Display,
               ag_Relate.wCName																					   AS wAgentCName,
               'AGENT'                                                                                             AS wRelation,
               ag_Relate.wAuthIdentity,
               ag_Relate.wIDNo AS wIDNo,
               ag_Relate.wBirthDate AS wBirthDate,
               'N'                                                                                                 AS wIsManual
        FROM RollsMary.dbo.mAgent       AS ag -- AUTH
        INNER JOIN RollsMary.dbo.mAgent AS ag_Relate -- AGENT
            ON ag.wUpLvlAgentCodeIn <> ag_Relate.wAgentCodeIn
               AND ag.wCName = ag_Relate.wCName
               AND
               (
                   (
                       ISNULL(ag.wIDNo, '') = ISNULL(ag_Relate.wIDNo, '')
                       AND ISNULL(ag.wIDNo, '') <> ''
                   )
                   OR
                   (
                       ISNULL(ag.wBirthDate, '') = ISNULL(ag_Relate.wBirthDate, '')
                       AND ISNULL(ag.wBirthDate, '') <> ''
                   )
               )
               AND ag_Relate.wType = 'AGENT'
               AND ag_Relate.wAgentLevel > 2
               AND ag_Relate.wAgentNo != ''
        INNER JOIN RollsMary.dbo.mAgent AS ag_Relate_Agent
            ON ag.wUpLvlAgentCodeIn = ag_Relate_Agent.wAgentCodeIn
        LEFT JOIN cteAllAgentRelation   AS ar
            ON (
                   ar.wAgentCodeIn = ag.wUpLvlAgentCodeIn
                   AND
                   (
                       (
                           ag_Relate.wType <> 'AUTH'
                           AND ar.wRelateAgentCodeIn = ag_Relate.wAgentCodeIn
                       )
                       OR
                       (
                           ag_Relate.wType = 'AUTH'
                           AND ar.wRelateAgentCodeIn = ag_Relate.wUpLvlAgentCodeIn
                       )
                   )
               )
               OR
               (
                   (
                       (
                           ag_Relate.wType <> 'AUTH'
                           AND ar.wAgentCodeIn = ag_Relate.wAgentCodeIn
                       )
                       OR
                       (
                           ag_Relate.wType = 'AUTH'
                           AND ar.wAgentCodeIn = ag_Relate.wUpLvlAgentCodeIn
                       )
                   )
                   AND ar.wRelateAgentCodeIn = ag.wUpLvlAgentCodeIn
               )
        WHERE ag.wUpLvlAgentCodeIn = @pAgentCodeIn
              AND ag.wType = 'AUTH'
              AND ag.wAuthIdentity IN ( 'Owner', 'MDBoss', 'Boss' )
              AND @pOtherAgent = 'N'
              AND ag_Relate.wStatus <> 'T'
			  AND ag.wStatus <> 'T'
              --如果唔係AGENT 要CHECK 對應AGENT 係咪停用
              AND
              (
                  ag_Relate_Agent.wStatus <> 'T'
                  OR ag_Relate.wType = 'AGENT'
              )
              AND
              (
                  ar.wRelation IS NULL
                  OR ar.wRelation = 'AGENT'
              )
    ),
         cteCust_RelateAgent AS
    (
        SELECT CASE WHEN related.wType = 'AUTH' THEN related.wUpLvlAgentCodeIn ELSE related.wAgentCodeIn END AS wAgentCodeIn,
               related.wAgentCode,
               related.wAgentCode_Display,
               related.wCName                                                                                AS wAgentCName,
               'AGENT'                                                                                       AS wRelation,
               related.wAuthIdentity                                                                         AS wAuthIdentity,
               related.wIDNo,
               related.wBirthDate,
               'N'                                                                                           AS wIsManual
        FROM RollsMary.dbo.mAgent       AS ma
        INNER JOIN RollsMary.dbo.mAgent AS related
            ON related.wUpLvlAgentCodeIn = ma.wAgentCodeIn
        WHERE (
                  (
                      related.wType = 'AUTH'
                      AND related.wAuthIdentity IN ( 'Owner', 'MDBoss', 'Boss' )
                  )
                  OR related.wType = 'AGENT'
              )
              AND related.wStatus <> 'T'
              AND ma.wStatus <> 'T'
              AND related.wCName = @pCustCName
              AND ISNULL(@pCustCName, '') <> ''
              AND related.wIDNo = @pCustIDNo
              AND ISNULL(@pCustIDNo, '') <> ''
              AND ma.wAgentCodeIn <> @pAgentCodeIn
              AND ma.wType = 'AGENT'
    --AND ma.wAgentType = 'GAMBLERS'
    ),
         cteUsr_RelateAgent AS
    (
        SELECT ag.wAgentCodeIn,
               ag.wAgentCode,
               ag.wAgentCode_Display,
               ag.wCName AS wAgentCName,
               ar.wRelation,
               'OWNER'   AS wAuthIdentity,
               ag.wIDNo,
               ag.wBirthDate,
               'Y'       AS wIsManual
        FROM cteAllAgentRelation        AS ar
        INNER JOIN RollsMary.dbo.mAgent AS ag
            ON ar.wRelateAgentCodeIn = ag.wAgentCodeIn
        INNER JOIN RollsMary.dbo.mAgent AS arag
            ON ar.wAgentCodeIn = arag.wAgentCodeIn
        WHERE ar.wAgentCodeIn = @pAgentCodeIn
              AND ar.wRelation = 'AGENT'
              AND ag.wStatus <> 'T'
              AND arag.wStatus <> 'T'
        UNION ALL
        SELECT ar.wAgentCodeIn,
               arag.wAgentCode,
               arag.wAgentCode_Display,
               arag.wCName AS wAgentCName,
               ar.wRelation,
               'OWNER'     AS wAuthIdentity,
               arag.wIDNo,
               arag.wBirthDate,
               'Y'         AS wIsManual
        FROM cteAllAgentRelation        AS ar
        INNER JOIN RollsMary.dbo.mAgent AS ag
            ON ar.wRelateAgentCodeIn = ag.wAgentCodeIn
        INNER JOIN RollsMary.dbo.mAgent AS arag
            ON ar.wAgentCodeIn = arag.wAgentCodeIn
        WHERE ag.wAgentCodeIn = @pAgentCodeIn
              AND ar.wRelation = 'AGENT'
              AND ag.wStatus <> 'T'
              AND arag.wStatus <> 'T'
        UNION ALL
        SELECT *
        FROM cteSys_RelateAgent
        UNION ALL
        SELECT *
        FROM cteSys_RelateAuth
        UNION ALL
        SELECT *
        FROM cteCust_RelateAgent
    ),
         cte_RelateAgent AS
    (
        SELECT DISTINCT
               cra.wAgentCodeIn,
               cra.wAgentCode,
               cra.wAgentCode_Display,
               cra.wAgentCName,
               cra.wRelation,
               UPPER(ISNULL(cra.wAuthIdentity, 'OWNER')) AS wAuthIdentity,
               cra.wIDNo,
               cra.wBirthDate,
               cra.wIsManual,
               ma.wAgentType
        FROM cteUsr_RelateAgent         AS cra
        INNER JOIN RollsMary.dbo.mAgent AS ma
            ON ma.wAgentCodeIn = cra.wAgentCodeIn
        WHERE ma.wAgentCode NOT LIKE N'舊%'
    )
    SELECT r.wAgentCodeIn       AS AgentCodeIn,
           r.wAgentCode         AS AgentCode,
           r.wAgentCode_Display AS AgentCode_Display,
           r.wAgentCName        AS AgentCName,
           r.wRelation          AS Relation,
           r.wAuthIdentity      AS AuthIdentity,
           r.wAgentType         AS AgentType,
           r.wIDNo              AS IDNo,
           r.wBirthDate         AS BirthDate,
		   --r.wIsManual			AS IsManual
           MAX(r.wIsManual)     AS IsManual
    FROM cte_RelateAgent AS r
	GROUP BY r.wAgentCodeIn,
             r.wAgentCode,
             r.wAgentCode_Display,
             r.wAgentCName,
             r.wRelation,
             r.wAuthIdentity,
             r.wAgentType,
             r.wIDNo,
             r.wBirthDate;

END;



GO
