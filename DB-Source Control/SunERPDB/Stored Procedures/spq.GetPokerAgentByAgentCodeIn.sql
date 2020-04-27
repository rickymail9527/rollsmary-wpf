SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerAgentByAgentCodeIn]
    (
		@pAgentCodeIn VARCHAR(14)
    )
AS 
    BEGIN	  
	
		SELECT pa.RowID,
		       pa.AgentCodeIn,
		       ma.wAgentCode_Display AS AgentCode_Display,
			   ma.wCName AS Agent_CName,
			   ma.wEName AS Agent_EName,
			   ma.wNickName AS AgentNickName,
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
		       pa.IsActivateAgent,
			   pa.UserId,
			   pa.Password,
			   pa.Tel,
			   pa.PassportName,
			   pa.PassportId,
			   pa.BirthDate,
			   pa.UpdBy,
			   pa.UpdDT,
			   ma.wCreateDate AS CreateDate,
			   ISNULL(pl.RowID,0) AS PokerLevelRID,
			   ISNULL(pl.Ranking,0) AS PokerLevelRank,
			   ISNULL(pl.RecLevel,0) AS PokerLevel,
			   ISNULL(pl.RecExp,0) AS PokerLevelExp,
			   ISNULL(pel.FromExp,0) AS FromExp,
			   ISNULL(pel.ToExp,0) AS ToExp,
			   ISNULL(pl.TotalGame,0) AS TotalGame,
			   ISNULL(pl.TotalCompetition,0) AS TotalCompetition,
			   ISNULL(pl.TotalWin,0) AS TotalWin,
			   ISNULL(pl.MedalsNum,0) AS MedalsNum,
			   ISNULL(pl.AvgBetUnit,0) AS AvgBetUnit,
			   ISNULL(pl.AvgEngagedTime,0) AS AvgEngagedTime,
			   pa.PokerShowWinPercent
			   FROM dbo.PokerAgent pa
			   INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = pa.AgentCodeIn 
			   LEFT JOIN dbo.PokerLevel pl ON pl.AgentCodeIn = pa.AgentCodeIn
			   LEFT JOIN dbo.PokerExpLevel pel ON pel.RecLevel=ISNULL(pl.RecLevel,1)
			   WHERE pa.AgentCodeIn=@pAgentCodeIn
	 
		
    END;



GO
