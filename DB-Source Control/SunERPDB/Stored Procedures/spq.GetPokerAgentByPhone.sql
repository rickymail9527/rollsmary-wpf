SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetPokerAgentByPhone]
    (
		@pPhone NVARCHAR(50),
		@pAgentCodeIn VARCHAR(14),
		@pUserID VARCHAR(64)
    )
AS 
    BEGIN
		DECLARE @sPokerAgentRID BIGINT = 0;

		/*
		SELECT @sPokerAgentRID = RowID
		FROM dbo.PokerAgent
		WHERE	(AgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn, '') = '') OR
				(UserId = @pUserID OR ISNULL(@pUserID, '') = '' AND ISNULL(AgentCodeIn, '') = '')
		*/  

		SELECT @sPokerAgentRID = RowID
		FROM dbo.PokerAgent
		WHERE	(AgentCodeIn = @pAgentCodeIn AND ISNULL(@pAgentCodeIn, '') <> '') OR
				(UserId = @pUserID AND ISNULL(@pUserID, '') <> '')
	
		SELECT pa.RowID AS PokerAgentRID
		FROM dbo.PokerAgent pa 			
		WHERE pa.Tel=@pPhone AND 
				(@sPokerAgentRID = 0 OR pa.RowID <> @sPokerAgentRID)
					 
    END;



GO
