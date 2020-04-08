SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetLookupType]
AS
    BEGIN
        SET NOCOUNT ON;
    
        SELECT DISTINCT
                ml.wType
        FROM    mLookUp ml
        ORDER BY ml.wType;
    END;




GO
