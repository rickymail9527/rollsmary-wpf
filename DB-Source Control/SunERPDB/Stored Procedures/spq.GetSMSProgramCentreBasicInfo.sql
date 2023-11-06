SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
----------------------------------------------------------------------------------------
CREATE PROCEDURE [spq].[GetSMSProgramCentreBasicInfo]
(@pRowID AS BIGINT)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT pc.RefNo,
           pc.StartDate,
           pc.EndDate,
           pc.Remark,
           p.ProgramName,
           a.wAgentCode                                                                                                                 AS AgentCode,
           pc.AgentCodeIn                                                                                                               AS AgentCodeIn,
           a.wAgentCode_Display                                                                                                         AS AgentCode_Display,
           a.wCName                                                                                                                     AS AgentName,
           pc.CustName																													AS CustName,
           ISNULL(mla.wTitle, '')                                                                                                       AS LevelType,
           a.wAccountType                                                                                                               AS AccountType,
		   ISNULL(p.CapitalType, '')	AS CapitalType
    FROM dbo.ProgramCentre                                       AS pc WITH (NOLOCK)
     LEFT JOIN dbo.Program             AS p WITH (NOLOCK)
    ON pc.ProgramRID = p.RowID
    LEFT JOIN RollsMary.dbo.mAgent    AS a WITH (NOLOCK)
    ON pc.AgentCodeIn = a.wAgentCodeIn
    LEFT JOIN RollsMary.dbo.mLookUp   AS mla
    ON a.wLevelType = mla.wCode
        AND mla.wType = 'AGENTLEVEL'
    WHERE pc.RowID = @pRowID;
END;

GO
