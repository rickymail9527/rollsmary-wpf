SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[GetAgentFollowMovementDtlLst]
    @pAgentFollowMovementRid    BIGINT,
    @pLangCd                    VARCHAR(10)
AS
    BEGIN
        SET NOCOUNT ON;

        SET @pLangCd = ISNULL(NULLIF(@pLangCd, ''), 'zh-TW');

        SELECT afmd.RowID,
               afmd.AgentCodeIn,
               AgentCode_Display = ma.wAgentCode_Display,
               AgentCode_Name = ma.wCName,
               FollowUsrName = f_usr.wCName,
               UpdByName = u_usr.wCName,
               UpdDate = afmd.UpdDt,
               RecAction  = CASE afmd.RecAction WHEN 'I' THEN N'新' WHEN 'U' THEN N'改' WHEN 'D' THEN N'刪' ELSE N'' END
        FROM dbo.AgentFollowMovementDtl afmd
        INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = afmd.AgentCodeIn
        LEFT JOIN RollsMary.dbo.mUsr f_usr ON f_usr.RowID = afmd.UsrRID
        LEFT JOIN RollsMary.dbo.mUsr u_usr ON u_usr.RowID = afmd.UpdBy
        WHERE afmd.AgentFollowMovementRid = @pAgentFollowMovementRid
        ORDER BY afmd.RecAction DESC;
    END;
GO
