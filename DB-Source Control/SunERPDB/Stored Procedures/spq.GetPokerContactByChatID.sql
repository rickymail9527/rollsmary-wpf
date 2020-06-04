SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerContactByChatID]
    (	
		@pChatID NVARCHAR(MAX)
    )
AS 
    BEGIN	  
	
	DECLARE  @sTmp_ChatID TABLE (
	  ChatID VARCHAR(64)	
	)


		INSERT INTO @sTmp_ChatID
		SELECT chatID AS ChatID
		FROM OPENJSON(@pChatID) 
		WITH (			 	  
			chatID  VARCHAR(64) N'$.ChatID'             	
		);

	
		SELECT CASE WHEN ISNULL(pa.AgentCodeIn,'')='' THEN pa.RowID ELSE pa.AgentCodeIn END AgentCodeIn, 
			   ISNULL(ma.wAgentCode_Display,'') AS AgentCode_Display,
			   pa.ChatID,
			   pa.PokerNickName,
			   pa.ProfilePic,
			   ISNULL(pl.RecLevel,0) AS PokerLevel,
			   ISNULL(pl.RecExp,0) AS PokerLevelExp,
			   ISNULL(pel.FromExp,0) AS FromExp,
			   ISNULL(pel.ToExp,0) AS ToExp
		FROM dbo.PokerAgent  pa 
		left JOIN RollsMary.dbo.mAgent ma  ON ma.wAgentCodeIn=pa.AgentCodeIn
		INNER JOIN @sTmp_ChatID stc ON stc.ChatID=pa.ChatID 
		LEFT JOIN dbo.PokerLevel pl ON pl.AgentCodeIn=pa.AgentCodeIn
		LEFT JOIN dbo.PokerExpLevel pel ON pel.RecLevel=ISNULL(pl.RecLevel,1)

		

    END;	
GO
