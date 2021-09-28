SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetTripDtlLst]
    @pStatus CHAR(1) ,
	@pLangCd VARCHAR(10),
	@pPageNum INT = 1,
    @pPageSize INT = 999     
AS
    BEGIN
        SET NOCOUNT ON;	  	
				
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        
	
        WITH    cteAllTripDtl 
					AS (
						SELECT RowID, wTripRid, wTableName, wTableRid, wStatus, wUpdBy, wUpdDt FROM dbo.eTripDtl AS etd WITH (nolock)
						UNION ALL
						SELECT RowID, wTripRid, wTableName, wTableRid, wStatus, wUpdBy, wUpdDt FROM arch.vwTripDtl AS vtd WITH (nolock)
					),
				cteData
                  AS ( SELECT   td_t.RowID, td_t.wTripRid, td_t.wTableName, td_t.wTableRid, td_t.wStatus, td_t.wUpdby, td_t.wUpdDt, 'N' AS RecordState  FROM cteAllTripDtl td_t WHERE @pStatus = ' '
                                  OR td_t.wStatus = @pStatus                                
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
