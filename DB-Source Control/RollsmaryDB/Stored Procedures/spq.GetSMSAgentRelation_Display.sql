SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetSMSAgentRelation_Display]
    @pAgentCodeIn VARCHAR(14),
    @pOtherAgent  CHAR(1)       = 'N', -- N = 相關戶口 | Y = 其他戶口
    @pBorrower    NVARCHAR(100) = N''
AS
--DECLARE @pAgentCodeIn VARCHAR(14)   = '1000034461',
--        @pOtherAgent  CHAR(1)       = 'N',
--        @pBorrower    NVARCHAR(100) = N'';
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;
    --exec [spq].[GetSMSAgentRelation_Display] '1000010180', 'N'

    DECLARE @sTmp TABLE
    (
        wAgentCodeIn       VARCHAR(14),
        wAgentCode         NVARCHAR(20),
        wAgentCode_Display NVARCHAR(30),
        wRelation          VARCHAR(30)
    );

    INSERT INTO @sTmp
    EXEC spq.GetAgentRelation_Display @pAgentCodeIn = @pAgentCodeIn,
                                      @pOtherAgent = @pOtherAgent;

    SELECT st.wAgentCodeIn,
           st.wAgentCode,
           st.wAgentCode_Display,
           ma.wCName,
           st.wRelation
    FROM @sTmp            AS st
    INNER JOIN dbo.mAgent AS ma
        ON ma.wAgentCodeIn = st.wAgentCodeIn;
    --UNION
    --SELECT ma.wAgentCodeIn,
    --       ma.wAgentCode,
    --       ma.wAgentCode_Display,
    --       ma.wCName,
    --       'AGENT' AS wRelation
    --FROM dbo.mAgent       AS ma
    --INNER JOIN dbo.mAgent AS related
    --    ON related.wUpLvlAgentCodeIn = ma.wAgentCodeIn
    --WHERE related.wType = 'AUTH'
    --      AND related.wAuthIdentity IN ( 'Owner', 'MDBoss', 'Boss' )
    --      AND related.wStatus <> 'T'
    --      AND ma.wStatus <> 'T'
    --      AND related.wCName = @pBorrower
    --      AND ISNULL(@pBorrower, '') <> ''
    --      AND ma.wAgentCodeIn <> @pAgentCodeIn
    --      AND ma.wType = 'AGENT';

--;WITH cteAllAgentRelation AS (
--	SELECT 
--		wRelation, wRelateAgentCodeIn, wAgentCodeIn, wStatus 
--	FROM 
--		dbo.eAgentRelation AS ear
--	WHERE 
--		wStatus = 'A'
--	AND
--		(
--		@pOtherAgent = 'A'
--		OR
--		(@pOtherAgent = 'N' AND wRelation IN ('AGENT', 'NORELATION'))
--		OR
--		(@pOtherAgent = 'Y' AND wRelation NOT IN ('AGENT', 'NORELATION')))   
--   UNION
--	SELECT 
--		wRelation, wRelateAgentCodeIn, wAgentCodeIn, wStatus 	   
--	FROM 
--		arch.vwAgentRelation AS vwar
--	WHERE 
--		wStatus = 'A'
--	AND
--		(
--		@pOtherAgent = 'A'
--		OR
--		(@pOtherAgent = 'N' AND wRelation IN ('AGENT', 'NORELATION'))
--		OR
--		(@pOtherAgent = 'Y' AND wRelation NOT IN ('AGENT', 'NORELATION')))   
--), cteSys_RelateAgent AS(
--	SELECT CASE WHEN ag_Relate.wType = 'AUTH' THEN ag_Relate.wUpLvlAgentCodeIn ELSE ag_Relate.wAgentCodeIn END AS wAgentCodeIn
--		,ag_Relate.wAgentCode
--		,ag_Relate.wAgentCode_Display
--		,ag_Relate.wCName
--		,wRelation = 'AGENT'
--	FROM mAgent ag
--	INNER JOIN mAgent ag_Relate
--		ON ag.wAgentCodeIn <> ag_Relate.wAgentCodeIn
--			AND ag.wCName = ag_Relate.wCName
--			AND 
--				(
--					(ag_Relate.wType = 'Auth' AND ag_Relate.wAuthIdentity IN ('Owner', 'MDBoss', 'Boss'))
--				OR
--					(
--					ag.wIDNo = ag_Relate.wIDNo
--					OR ag.wBirthDate = ag_Relate.wBirthDate
--					)
--				)
--			AND (ag_Relate.wUpLvlAgentCodeIn <> ag.wAgentCodeIn)
--			AND ag_Relate.wAgentLevel > 2
--			AND ag_Relate.wAgentNo != ''
--	INNER JOIN mAgent ag_Relate_Agent
--		ON ag_Relate.wUpLvlAgentCodeIn = ag_Relate_Agent.wAgentCodeIn
--	LEFT JOIN cteAllAgentRelation ar
--		ON 
--			(ar.wAgentCodeIn = ag.wAgentCodeIn
--			AND ((ag_Relate.wType <> 'AUTH' AND ar.wRelateAgentCodeIn = ag_Relate.wAgentCodeIn) OR (ag_Relate.wType = 'AUTH' AND ar.wRelateAgentCodeIn = ag_Relate.wUpLvlAgentCodeIn)))
--		OR
--			(((ag_Relate.wType <> 'AUTH' AND ar.wAgentCodeIn = ag_Relate.wAgentCodeIn) OR (ag_Relate.wType = 'AUTH' AND ar.wAgentCodeIn = ag_Relate.wUpLvlAgentCodeIn))
--			AND ar.wRelateAgentCodeIn = ag.wAgentCodeIn)
--	WHERE ag.wAgentCodeIn = @pAgentCodeIn
--	AND 
--		@pOtherAgent = 'N'
--	AND
--		ag_Relate.wStatus <> 'T'
--	--如果唔係AGENT 要CHECK 對應AGENT 係咪停用
--	AND 
--		(ag_Relate_Agent.wStatus <> 'T' OR ag_Relate.wType = 'AGENT')
--	AND 
--		(ar.wRelation IS NULL OR ar.wRelation = 'AGENT')
--), cteSys_RelateAuth AS(
--	SELECT CASE WHEN ag_Relate.wType = 'AUTH' THEN ag_Relate.wUpLvlAgentCodeIn ELSE ag_Relate.wAgentCodeIn END AS wAgentCodeIn
--		,ag_Relate.wAgentCode
--		,ag_Relate.wAgentCode_Display
--		,ag_Relate.wCName
--		,wRelation = 'AGENT'
--	FROM mAgent ag
--	INNER JOIN mAgent ag_Relate
--		ON ag.wUpLvlAgentCodeIn <> ag_Relate.wAgentCodeIn
--			AND ag.wCName = ag_Relate.wCName
--			AND ag_Relate.wType = 'AGENT'
--			AND ag_Relate.wAgentLevel > 2
--			AND ag_Relate.wAgentNo != ''
--	INNER JOIN mAgent ag_Relate_Agent
--		ON ag_Relate.wUpLvlAgentCodeIn = ag_Relate_Agent.wAgentCodeIn
--	LEFT JOIN cteAllAgentRelation ar
--		ON 
--			(ar.wAgentCodeIn = ag.wUpLvlAgentCodeIn
--			AND ((ag_Relate.wType <> 'AUTH' AND ar.wRelateAgentCodeIn = ag_Relate.wAgentCodeIn) OR (ag_Relate.wType = 'AUTH' AND ar.wRelateAgentCodeIn = ag_Relate.wUpLvlAgentCodeIn)))
--		OR
--			(((ag_Relate.wType <> 'AUTH' AND ar.wAgentCodeIn = ag_Relate.wAgentCodeIn) OR (ag_Relate.wType = 'AUTH' AND ar.wAgentCodeIn = ag_Relate.wUpLvlAgentCodeIn))
--			AND ar.wRelateAgentCodeIn = ag.wUpLvlAgentCodeIn)
--	WHERE ag.wUpLvlAgentCodeIn = @pAgentCodeIn
--	AND ag.wType = 'AUTH'
--	AND ag.wAuthIdentity IN ('Owner', 'MDBoss', 'Boss')
--	AND 
--		@pOtherAgent = 'N'
--	AND
--		ag_Relate.wStatus <> 'T'
--	--如果唔係AGENT 要CHECK 對應AGENT 係咪停用
--	AND 
--		(ag_Relate_Agent.wStatus <> 'T' OR ag_Relate.wType = 'AGENT')
--	AND 
--		(ar.wRelation IS NULL OR ar.wRelation = 'AGENT')
--), cteUsr_RelateAgent AS(
--	SELECT ag.wAgentCodeIn
--		,ag.wAgentCode
--		,ag.wAgentCode_Display
--		,ag.wCName
--		,ar.wRelation
--	FROM cteAllAgentRelation ar
--	INNER JOIN dbo.mAgent ag
--		ON ar.wRelateAgentCodeIn = ag.wAgentCodeIn
--	INNER JOIN dbo.mAgent arag
--		ON ar.wAgentCodeIn = arag.wAgentCodeIn
--	WHERE
--		ar.wAgentCodeIn = @pAgentCodeIn
--	AND
--		ar.wRelation = 'AGENT'
--	AND
--		ag.wStatus <> 'T'
--	AND
--		arag.wStatus <> 'T'
--	UNION ALL
--	SELECT ar.wAgentCodeIn
--		,arag.wAgentCode
--		,arag.wAgentCode_Display
--		,arag.wCName
--		,ar.wRelation
--	FROM cteAllAgentRelation ar
--	INNER JOIN dbo.mAgent ag
--		ON ar.wRelateAgentCodeIn = ag.wAgentCodeIn
--	INNER JOIN dbo.mAgent arag
--		ON ar.wAgentCodeIn = arag.wAgentCodeIn
--	WHERE
--		ag.wAgentCodeIn = @pAgentCodeIn
--	AND
--		ar.wRelation = 'AGENT'
--	AND
--		ag.wStatus <> 'T'
--	AND
--		arag.wStatus <> 'T'
--	UNION ALL
--	SELECT * FROM cteSys_RelateAgent   
--	UNION ALL 
--	SELECT * FROM cteSys_RelateAuth   
--),cte_RelateAgent AS(
--	SELECT DISTINCT *
--	FROM cteUsr_RelateAgent
--	GROUP BY wAgentCodeIn
--		,wAgentCode
--		,wAgentCode_Display
--		,wCName
--		,wRelation
--)

--SELECT * FROM cte_RelateAgent

END;

GO
