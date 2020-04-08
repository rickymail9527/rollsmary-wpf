SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUNKitchen_GetAuthImage]
    @pAgentCodeIn VARCHAR(14)
AS
    BEGIN
        DECLARE @sAgentRID BIGINT;

        SET @pAgentCodeIn = NULLIF(@pAgentCodeIn, '');
        
        SET @sAgentRID = CAST(@pAgentCodeIn AS BIGINT);

        SELECT wImageData = wFileData
        FROM RollsMary_Doc.dbo.eDocument
        WHERE wStatus = 'A' 
            AND wType = 'PHOTO' 
            AND wCategory = 'AGENT' 
            AND wRefTable = 'mAgent'
            AND wSizeType = 'S'
            AND wRefRID  = @sAgentRID
        ORDER BY wUpdDt DESC;
    END;
GO
