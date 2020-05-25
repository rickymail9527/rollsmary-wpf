SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerContact]
    (	@pAgentCodeIn VARCHAR(14),
		@pKeyword NVARCHAR(50),
		@pPageNo INT,
		@pPageSize INT
    )
AS 
    BEGIN	  
	
		SELECT pa.AgentCodeIn,
			   ma.wAgentCode_Display AS AgentCode_Display,
			   pa.ChatID,
			   pa.PokerNickName,
			   pa.ProfilePic,
			   ISNULL(pl.RecLevel,0) AS PokerLevel,
			   ISNULL(pl.RecExp,0) AS PokerLevelExp,
			   ISNULL(pel.FromExp,0) AS FromExp,
			   ISNULL(pel.ToExp,0) AS ToExp
		FROM dbo.PokerContact pc
		INNER JOIN dbo.PokerAgent  pa ON  pa.AgentCodeIn=pc.AgentCodeIn
		INNER JOIN RollsMary.dbo.mAgent ma  ON ma.wAgentCodeIn=pa.AgentCodeIn
		LEFT JOIN dbo.PokerLevel pl ON pl.AgentCodeIn=pa.AgentCodeIn
		LEFT JOIN dbo.PokerExpLevel pel ON pel.RecLevel=ISNULL(pl.RecLevel,1)
		WHERE pc.OwnerAgentCodeIn=@pAgentCodeIn AND 
			  (pa.PokerNickName LIKE '%'+@pKeyword+'%')
		ORDER BY pc.CrtBy,
				 pa.PokerNickName
		OFFSET @pPageNo*@pPageSize ROWS
		FETCH NEXT @pPageSize ROWS ONLY
		
    END;


GO
