SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetLookupByLangCd] ( @pwLangCd VARCHAR(10) )
AS
    BEGIN
        SET NOCOUNT ON;
    
        SELECT  ml.wTitle AS Title ,
                ml.wType ,
                ml.wCode ,
                ml.wParentCode ,
                ml.wDescr
        FROM    mLookUp ml
        WHERE   ml.wStatus = 'A'
                AND ml.wLangCd = @pwLangCd
        ORDER BY ml.wSeqNo;
    END;



GO
