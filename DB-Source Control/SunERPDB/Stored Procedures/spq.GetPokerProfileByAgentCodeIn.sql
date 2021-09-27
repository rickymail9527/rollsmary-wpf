SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerProfileByAgentCodeIn]
    (
		@pAgentCodeIn VARCHAR(14)
    )
AS 
    BEGIN	  
	

	IF (SELECT COUNT(1)
		  FROM dbo.PokerAgent pa
			   INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = pa.AgentCodeIn 
			   LEFT JOIN dbo.PokerLevel pl ON pl.AgentCodeIn = pa.AgentCodeIn
			   LEFT JOIN dbo.PokerExpLevel pel ON pel.RecLevel=ISNULL(pl.RecLevel,1)
			   WHERE pa.AgentCodeIn=@pAgentCodeIn)>0 BEGIN

		SELECT pa.AgentCodeIn,
		       ma.wAgentCode_Display AS AgentCode_Display,
			   ma.wCName AS Agent_CName,
			   ma.wEName AS Agent_EName,
			   ma.wNickName AS AgentNickName,
			   pa.PokerNickName,	
			   pa.ProfilePic,
			   pa.PreferLang,			 
			   ISNULL(pl.Ranking,0) AS PokerLevelRank,
			   ISNULL(pl.RecLevel,0) AS PokerLevel,
			   ISNULL(pl.RecExp,0) AS PokerAgentExp,
			   ISNULL(pel.FromExp,0) AS FromExp,
			   ISNULL(pel.ToExp,0) AS ToExp,
			   pa.PokerShowWinPercent
			   FROM dbo.PokerAgent pa
			   INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = pa.AgentCodeIn 
			   LEFT JOIN dbo.PokerLevel pl ON pl.AgentCodeIn = pa.AgentCodeIn
			   LEFT JOIN dbo.PokerExpLevel pel ON pel.RecLevel=ISNULL(pl.RecLevel,1)
			   WHERE pa.AgentCodeIn=@pAgentCodeIn
	 
		END

		ELSE BEGIN
		               

		 	SELECT pa.RowID AS AgentCodeIn,
		      '' AS AgentCode_Display,
			  ''AS Agent_CName,
			   '' AS Agent_EName,
			   pa.PokerNickName AS AgentNickName,
			   pa.PokerNickName,	
			   pa.ProfilePic,
			   pa.PreferLang,			 
			   ISNULL(pl.Ranking,0) AS PokerLevelRank,
			   ISNULL(pl.RecLevel,0) AS PokerLevel,
			   ISNULL(pl.RecExp,0) AS PokerAgentExp,
			   ISNULL(pel.FromExp,0) AS FromExp,
			   ISNULL(pel.ToExp,0) AS ToExp,
			   pa.PokerShowWinPercent
			   FROM dbo.PokerAgent pa			  
			   LEFT JOIN dbo.PokerLevel pl ON pl.AgentCodeIn = pa.AgentCodeIn
			   LEFT JOIN dbo.PokerExpLevel pel ON pel.RecLevel=ISNULL(pl.RecLevel,1)
			   WHERE pa.RowID=@pAgentCodeIn
	 

		END
        
    END



GO
