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
	
	IF (SELECT COUNT(1)
		FROM dbo.PokerAgent pa
		INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn=pa.AgentCodeIn
		LEFT JOIN dbo.PokerLevel pl ON pl.AgentCodeIn=pa.AgentCodeIn
		WHERE pa.AgentCodeIn=@pAgentCodeIn AND pa.IsActivatePoker='Y')>0 BEGIN

		SELECT pa.RowID AS PokerAgentRID,
			   pa.AgentCodeIn,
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
			   pa.PokerShowWinPercent,
			   pa.Tel AS Phone,
			   pa.UserId
		FROM dbo.PokerAgent pa
		INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn=pa.AgentCodeIn
		LEFT JOIN dbo.PokerLevel pl ON pl.AgentCodeIn=pa.AgentCodeIn
		WHERE pa.AgentCodeIn=@pAgentCodeIn AND pa.IsActivatePoker='Y'

	 END
	 ELSE BEGIN

	 		SELECT pa.RowID AS PokerAgentRID,
				   pa.AgentCodeIn,
				   pa.PokerNickName,			  
				   '' AS AgentCode_Display ,
				   '' AS AgentCName,
				   '' AS AgentEName,
				   pl.RecExp,
				   pl.RecLevel,
				   pl.Ranking,			  
				   pa.ProfilePic,
				   pa.PreferLang,
				   pa.ChatID,
				   pa.ChatPW,
				   pa.ChatToken,
				   pa.ChatAuth,		   
				   pa.PokerShowWinPercent,
				   pa.Tel AS Phone,
				   pa.UserId
			FROM dbo.PokerAgent pa			
			LEFT JOIN dbo.PokerLevel pl ON pl.AgentCodeIn=pa.AgentCodeIn
			WHERE CAST(pa.RowID AS VARCHAR(MAX))=@pAgentCodeIn AND pa.IsActivatePoker='Y'
	 END
     
		
    END;




GO
