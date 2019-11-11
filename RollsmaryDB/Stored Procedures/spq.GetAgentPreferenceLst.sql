SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetAgentPreferenceLst]
    @pStatus CHAR(1) ,
    @pLangCd VARCHAR(10) ,
    @pPageNum INT = 1 ,
    @pPageSize INT = 999
AS
    BEGIN
        SET NOCOUNT ON;	  	
				
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        
	
        WITH    cteData
                  AS ( SELECT   ap_t.RowID ,
                                ap_t.wRefTable ,
                                ap_t.wRefRid ,
                                ap_t.wPreferenceCd ,
                                ap_t.wValue ,
                                ap_t.wStatus ,
                                ap_t.wCrtDt ,
                                ap_t.wCrtBy ,
                                ap_t.wUpdDt ,
                                ap_t.wUpdBy ,
                                'N' AS RecordState
                       FROM     dbo.mAgentPreference ap_t
                       WHERE    @pStatus = ' '
                                OR ap_t.wStatus = @pStatus
                     ),
                cteCount
                  AS ( SELECT   wRecordCount = COUNT(*)
                       FROM     cteData
                     )
            SELECT  d.* ,
                    c.wRecordCount
            FROM    cteData d ,
                    cteCount c
            ORDER BY d.wUpdDt DESC
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
	FETCH NEXT @pPageSize ROWS ONLY
        OPTION  ( RECOMPILE );
    END;
GO
