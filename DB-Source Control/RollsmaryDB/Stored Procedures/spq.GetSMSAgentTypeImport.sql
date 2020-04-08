SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSAgentTypeImport] (@pRowID AS BIGINT)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT RowID ,
           wAgentCodeIn ,
           wAgentCode_Old ,
           wCName ,
           wAgentType_Org ,
           wAgentType_New ,
           wUpdDt ,
           wUpdBy ,
           wBatchNo 
	FROM dbo.eAgentTypeImport
	WHERE RowID = @pRowID

END;


GO
