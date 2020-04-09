SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerProfile]
    (
		@pAgentCodeIn VARCHAR(14)
    )
AS 
    BEGIN	  
	
		SELECT pa.AgentCodeIn,
			   pa.PokerNickName,		
			   ma.wAgentCode_Display AS AgentCode_Display ,
			   ma.wCName AS AgentCName,
			   ma.wEName AS AgentEName,
			   pl.RecExp,
			   pl.RecLevel,
			   pl.Ranking,			  
			   pa.ProfilePic,
			   pa.PreferLang,
			   pa.ChatID,
			   pa.ChatPW,
			   pa.ChatToken,
			   pa.ChatAuth,		   
			   pa.PokerShowWinPercent   
		FROM dbo.PokerAgent pa
		INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn=pa.AgentCodeIn
		LEFT JOIN dbo.PokerLevel pl ON pl.AgentCodeIn=pa.AgentCodeIn
		WHERE pa.AgentCodeIn=@pAgentCodeIn AND pa.IsActivatePoker='Y'
	 
		
    END;




GO
