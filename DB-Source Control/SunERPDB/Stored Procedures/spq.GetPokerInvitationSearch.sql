SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerInvitationSearch]
    (	@pPokerTranRID bigint,
		@pAgentCodeIn VARCHAR(14),
		@pNickName VARCHAR(50),
		@pPageNo INT,
		@pPageSize INT
    )
AS 
    BEGIN	  
	 

	SELECT (CASE WHEN pa.IsActivateAgent = 'Y' THEN pa.AgentCodeIn ELSE CAST(pa.RowID AS VARCHAR(max)) END) AS AgentCodeIn,
		  ma.wAgentCode_Display AS  AgentCode_Display,
		  ma.wAgentCode AS AgentCode,
		  ma.wCName AS AgentCName,
		  ma.wNickName AS AgentNickName,
		  pa.PokerNickName AS PokerNickName,
		  pa.ProfilePic AS ProfilePic,
		  CASE WHEN pr.RecStage='INVITE' THEN 'O' ELSE 'X' END AS IsInvited,
		  ISNULL(pr.RecStage,'') AS RecStage,
		  ISNULL(pr.ReservedDT,dbo.fnUTC8Now())AS ReservedDT,
		  ISNULL(pl.RecLevel,1) RecLevel,
		  ISNULL(pl.RecExp,0) RecExp ,
		  ISNULL(pel.FromExp,0) AS FromExp,
		  ISNULL(pel.ToExp,0)		AS ToExp,
		  pa.ChatID
	FROM dbo.PokerAgent  pa
	left JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn=pa.AgentCodeIn
	left JOIN dbo.PokerLevel pl ON pl.AgentCodeIn=pa.AgentCodeIn
	LEFT JOIN dbo.PokerReserve pr ON pr.AgentCodeIn=pa.AgentCodeIn AND pr.PokerTranRID=@pPokerTranRID 
	LEFT JOIN dbo.PokerExpLevel pel ON pel.RecLevel=ISNULL(pl.RecLevel,1)
	WHERE pa.PokerNickName LIKE '%'+@pNickName+'%'
		  AND (pa.AgentCodeIn=@pAgentCodeIn OR ISNULL(@pAgentCodeIn, '') = '')
	 ORDER BY  ma.wAgentCode_Display, pa.PokerNickName
	 OFFSET @pPageNo*@pPageSize ROWS
	 FETCH NEXT @pPageSize ROWS ONLY
	

   END;



GO
