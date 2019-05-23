
CREATE PROCEDURE [spq].[GetStockAdjustmentDtlLst]
    @pStockAdjustmentRid BIGINT ,
    @pLang VARCHAR(10) ,
    @pStatus CHAR(1) ,
    @pPageNum INT = 1 ,
    @pPageSize INT = 999
AS
    BEGIN
        SET NOCOUNT ON;	  	
				
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        

        SET @pLang = UPPER(ISNULL(@pLang, ''));
	
        WITH    cteData
                  AS ( SELECT   sad_t.RowID ,
                                sad_t.wStockAdjustmentRid ,
                                sad_t.wTotalCostHKD ,
                                sad_t.wItemRid ,
                                sad_t.wItemQty ,
                                --sad_t.wStatus ,
                                sad.wStatus,
                                sad_t.wCrtDt ,
                                sad_t.wCrtBy ,
                                CASE WHEN @pLang = 'en-gb' THEN u_c.wName
                                     ELSE u_c.wCName
                                END AS wCrtByName ,
                                sad_t.wUpdDt ,
                                sad_t.wUpdBy ,
                                CASE WHEN @pLang = 'en-gb' THEN u_u.wName
                                     ELSE u_u.wCName
                                END AS wUpdByName ,
                                'N' AS RecordState
                       FROM     dbo.eStockAdjustmentDtl sad_t
                                INNER JOIN dbo.eStockAdjustment sad ON sad.RowID=sad_t.wStockAdjustmentRid
                                LEFT JOIN RollsMary.dbo.mUsr u_c ON u_c.RowID = sad_t.wCrtBy
                                LEFT JOIN RollsMary.dbo.mUsr u_u ON u_u.RowID = sad_t.wUpdBy
                       WHERE    sad_t.wStockAdjustmentRid = @pStockAdjustmentRid
                                AND ( @pStatus = ' '
                                      OR sad_t.wStatus = @pStatus
                                    )
                     ),
                cteCount
                  AS ( SELECT   wRecordCount = COUNT(*)
                       FROM     cteData
                     )
            SELECT  d.* ,
                    c.wRecordCount
            FROM    cteData d ,
                    cteCount c
            ORDER BY d.RowID DESC
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
	FETCH NEXT @pPageSize ROWS ONLY
        OPTION  ( RECOMPILE );
    END;