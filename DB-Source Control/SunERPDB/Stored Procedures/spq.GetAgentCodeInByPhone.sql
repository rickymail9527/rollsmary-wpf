SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAgentCodeInByPhone]
    (
		@pPhone NVARCHAR(50)
    )
AS 
    BEGIN
	
		SELECT CASE WHEN pa.AgentCodeIn = '' THEN CAST(pa.RowID AS VARCHAR(14)) ELSE pa.AgentCodeIn END AS AgentCodeIn
		FROM dbo.PokerAgent pa 			
		WHERE pa.Tel=@pPhone
					 
    END;



GO
