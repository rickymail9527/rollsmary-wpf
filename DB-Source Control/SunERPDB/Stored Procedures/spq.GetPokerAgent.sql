SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerAgent]
    (
		@pAgentCodeIn VARCHAR(14)
    )
AS 
    BEGIN	  
	
		SELECT 
		       pa.RowID,
		       pa.AgentCodeIn,
		       ma.wAgentCode_Display AS AgentCode_Display,
			   ma.wCName AS Agent_CName,
			   ma.wNickName AS Agent_NickName,
			   ma.wAgentCode_Old AS AgentCode_Old,
			   ma.wAgentCode AS AgentCode,
			   ma.wAgentLevel AS AgentLevel,
			   pa.PokerNickName,
			   pa.IsActivatePoker,
			   pa.IsInsurePoker,
			   pa.IsPokerMNotic,
			   pa.ExcludePokerComm,
			   pa.PokerShowWinPercent,
			   pa.ProfilePic,
			   pa.PreferLang,
			   pa.ChatID,
			   pa.ChatPW,
			   pa.ChatToken,
			   pa.ChatAuth,
			   pa.UpdBy,
			   mu.wCName AS CName,
			   pa.UpdDT,
			   pa.IsActivateAgent,
			   pa.UserId,
			   pa.Password,
			   pa.Tel,
			   pa.PassportName,
			   pa.PassportId,
			   pa.BirthDate
			   --ma.wCreateDate AS CreateDate,
			   --ISNULL(pl.RowID,0) AS PokerLevelRID,
			   --ISNULL(pl.Ranking,0) AS PokerLevelRank,
			   --ISNULL(pl.RecLevel,0) AS PokerLevel,
			   --ISNULL(pl.RecExp,0) AS PokerLevelExp,
			   --ISNULL(pl.TotalGame,0) AS TotalGame,
			   --ISNULL(pl.TotalCompetition,0) AS TotalCompetition,
			   --ISNULL(pl.TotalWin,0) AS TotalWin
			   FROM dbo.PokerAgent pa 
			   INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = pa.AgentCodeIn 
			  -- LEFT JOIN dbo.PokerLevel pl ON pl.AgentCodeIn = pa.AgentCodeIn
			   LEFT JOIN RollsMary.dbo.mUsr mu ON pa.UpdBy = mu.RowID 
			   WHERE pa.AgentCodeIn=@pAgentCodeIn OR ISNULL(@pAgentCodeIn,'')=''
	 
		
    END;



GO
