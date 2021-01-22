SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentLevelLst_ByAgentCodeIn]
(@pAgentCodeIn AS VARCHAR(14))
AS
BEGIN
    SET NOCOUNT ON;

    /*
    DECLARE @sRtn TABLE
    (
        LvlAgentCodeIn    VARCHAR(14),
        IsShareGrp        CHAR(1),
        Type              VARCHAR(10),
        AgentLevel        INT,
        WrittenLang       VARCHAR(50),
        AgentCode         NVARCHAR(20),
        GroupNo           NVARCHAR(15),
        AgentNo           NVARCHAR(20),
        AgentCName        NVARCHAR(30),
        AgentEName        NVARCHAR(40),
        LineGrp           NVARCHAR(10),
        AgentCode_Display NVARCHAR(30),
		RollSMSUnderAgent CHAR(1),
		AgentLine		  NVARCHAR(100)
    );
    SELECT *
    FROM @sRtn AS sr;
    RETURN;
    --*/

    ----------------------------------------------------------------------------
    --SELECT 
    --	mal.wLvlAgentCodeIn, 
    --	mal.wIsShareGrp, 
    --	mal.wType, 
    --	mal.wAgentLevel, 
    --	ma.wWrittenLang, 
    --	ma.wAgentCode, 
    --	ma.wGroupNo, 
    --	ma.wAgentNo, 
    --	ma.wCName AS wAgentCName,
    --	ma.wEName as wAgentEName
    --FROM dbo.mAgentLevel mal
    --INNER JOIN dbo.mAgent ma ON mal.wLvlAgentCodeIn = ma.wAgentCodeIn
    --WHERE mal.wAgentCodeIn = @pAgentCodeIn
    --AND mal.wType = 'AGENT' And mal.wExpireYearMth = ''
    --ORDER BY mal.wAgentLevel DESC

    CREATE TABLE #tmpAgentLst
    (
        LvlAgentCodeIn    VARCHAR(14),
        IsShareGrp        CHAR(1),
        Type              VARCHAR(10),
        AgentLevel        INT,
        WrittenLang       VARCHAR(50),
        AgentCode         NVARCHAR(20),
        GroupNo           NVARCHAR(15),
        AgentNo           NVARCHAR(20),
        AgentCName        NVARCHAR(30),
        AgentEName        NVARCHAR(40),
        LineGrp           NVARCHAR(10),
        AgentCode_Display NVARCHAR(30),
        RollSMSUnderAgent CHAR(1)
    );

	DECLARE @sAgentLine AS NVARCHAR(100) = '';
	
	SELECT TOP 1
           @sAgentLine = ISNULL(a.wAgentCode_Old, '')
    FROM RollsMary.dbo.mAgent                   AS rt
    INNER JOIN RollsMary.dbo.mAgentLevel AS al
        ON rt.wAgentCodeIn = al.wAgentCodeIn
           AND al.wAgentCodeIn = al.wLvlAgentCodeIn
           AND al.wExpireYearMth = ''
    INNER JOIN RollsMary.dbo.mAgentLevel AS alGrp
        ON al.wShareLevel = alGrp.wShareLevel
           AND alGrp.wAgentCodeIn = al.wAgentCodeIn
           AND alGrp.wIsShareGrp = 'Y'
    INNER JOIN RollsMary.dbo.mAgent      AS a
        ON alGrp.wLvlAgentCodeIn = a.wAgentCodeIn
           AND a.wGroupNo != ''
    WHERE rt.wAgentCodeIn = @pAgentCodeIn
          AND al.wExpireYearMth = ''
          AND alGrp.wExpireYearMth = ''
    ORDER BY alGrp.wAgentLevel DESC;

    INSERT INTO #tmpAgentLst
    (
        LvlAgentCodeIn,
        IsShareGrp,
        Type,
        AgentLevel,
        WrittenLang,
        AgentCode,
        GroupNo,
        AgentNo,
        AgentCName,
        AgentEName,
        LineGrp,
        AgentCode_Display,
        RollSMSUnderAgent
    )
    SELECT ma.wAgentCodeIn,
           ma.wIsShareGrp,
           ma.wType,
           ma.wAgentLevel,
           ma.wWrittenLang,
           ma.wAgentCode,
           ma.wGroupNo,
           ma.wAgentNo,
           ma.wCName,
           ma.wEName,
           ma.wLineGrp,
           ma.wAgentCode_Display,
           mae.wRollSMSUnderAgent
    FROM RollsMary.dbo.mAgent          AS ma
    INNER JOIN RollsMary.dbo.mAgentExt AS mae
        ON mae.wAgentCodeIn = ma.wAgentCodeIn
    WHERE ma.wAgentCodeIn = @pAgentCodeIn;

    INSERT INTO #tmpAgentLst
    SELECT mal.wLvlAgentCodeIn,
           mal.wIsShareGrp,
           mal.wType,
           mal.wAgentLevel,
           ma.wWrittenLang,
           ma.wAgentCode,
           ma.wGroupNo,
           ma.wAgentNo,
           ma.wCName AS wAgentCName,
           ma.wEName AS wAgentEName,
           ma.wLineGrp,
           ma.wAgentCode_Display,
           mae.wRollSMSUnderAgent
    FROM RollsMary.dbo.mAgentLevel     AS mal
    INNER JOIN RollsMary.dbo.mAgent    AS ma
        ON mal.wLvlAgentCodeIn = ma.wAgentCodeIn
    INNER JOIN RollsMary.dbo.mAgentExt AS mae
        ON mae.wAgentCodeIn = ma.wAgentCodeIn
    WHERE mal.wAgentCodeIn = @pAgentCodeIn
          AND mal.wType = 'AGENT'
          AND mal.wExpireYearMth = ''
          AND mal.wLvlAgentCodeIn <> @pAgentCodeIn
    ORDER BY mal.wAgentLevel DESC;

    SELECT tal.LvlAgentCodeIn,
           tal.IsShareGrp,
           tal.Type,
           tal.AgentLevel,
           tal.WrittenLang,
           tal.AgentCode,
           tal.GroupNo,
           tal.AgentNo,
           tal.AgentCName,
           tal.AgentEName,
           tal.LineGrp,
           tal.AgentCode_Display,
           tal.RollSMSUnderAgent,
		   @sAgentLine AS AgentLine
    FROM #tmpAgentLst AS tal
    ORDER BY tal.AgentLevel DESC;
END;



GO
