SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE  [spq].[GetAgentAccountTypeTranList]
    @pAgentCodeIn VARCHAR(14) ,
    @pPageNum INT = 1 ,
    @pPageSize INT = 999,
	@pSort VARCHAR(200) 
AS
    BEGIN
        SET NOCOUNT ON;	  	
		 SET @pSort = CASE WHEN ISNULL(@pSort, '') = ''
                          THEN '|wUpdDt_DESC|'
                          ELSE @pSort
                     END
				
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        

      
	
        WITH    
		  cteAllAATT
			 AS (
				SELECT RowID, wBatchNo, wDate, wAgentCodeIn, wAccountTypeFm, wAccountTypeTo,wStatus, wUpdBy, wUpdDt FROM dbo.eAgentAccountTypeTran AS eaatt
				UNION ALL
				SELECT RowID, wBatchNo, wDate, wAgentCodeIn, wAccountTypeFm, wAccountTypeTo,wStatus, wUpdBy, wUpdDt FROM arch.vwAgentAccountTypeTran AS vaatt
			 ),
		  cteData
                  AS ( 
						Select RowID, wBatchNo, wDate, wAgentCodeIn, wAccountTypeFm, wAccountTypeTo,wStatus, wUpdBy, wUpdDt
						From cteAllAATT
						Where wAgentCodeIn = @pAgentCodeIn
                     ),
                cteCount
                  AS ( SELECT   wRecordCount = COUNT(*)
                       FROM     cteData
                     )
            SELECT  d.* ,
                    c.wRecordCount
            FROM    cteData d ,
                    cteCount c
            ORDER BY CASE WHEN CHARINDEX('|wUpdDt_DESC|', @pSort) = 1
                                  THEN d.wUpdDt
                             END DESC ,
                            CASE WHEN CHARINDEX('|wUpdDt|', @pSort) = 1
                                 THEN d.wUpdDt
                            END,
							CASE WHEN CHARINDEX('|wAccountTypeFm_DESC|', @pSort) = 1
                                  THEN d.wUpdDt
                             END DESC ,
                            CASE WHEN CHARINDEX('|wAccountTypeFm|', @pSort) = 1
                                 THEN d.wUpdDt
                            END
							,
							CASE WHEN CHARINDEX('|wAccountTypeTo_DESC|', @pSort) = 1
                                  THEN d.wUpdDt
                             END DESC ,
                            CASE WHEN CHARINDEX('|wAccountTypeTo|', @pSort) = 1
                                 THEN d.wUpdDt
                            END
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
	FETCH NEXT @pPageSize ROWS ONLY
        OPTION  ( RECOMPILE );
    END;
GO
