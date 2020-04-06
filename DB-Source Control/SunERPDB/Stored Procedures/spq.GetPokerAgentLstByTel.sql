SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetPokerAgentLstByTel]
    (
		@pTel NVARCHAR(50)
    )
AS 
    BEGIN

	    SELECT pa.RowID
		FROM dbo.PokerAgent pa
		where pa.Tel = @pTel 
    END;



GO
