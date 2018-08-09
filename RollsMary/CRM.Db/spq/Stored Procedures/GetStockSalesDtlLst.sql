
CREATE PROCEDURE [spq].[GetStockSalesDtlLst]
    @pStockSalesRid BIGINT ,
    @pLang VARCHAR(10) ,
    @pStatus CHAR(1) ,
    @pPageNum INT = 1 ,
    @pPageSize INT = 999
AS
    BEGIN
        SET NOCOUNT ON;	  	
				
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        
	
        SET @pLang = LOWER(ISNULL(@pLang, 'zh-tw'));

        WITH    cteData
                  AS ( SELECT   ssd_t.RowID ,
                                ssd_t.wStockSalesRid ,
                                ssd_t.wItemRid ,
                                ssd_t.wTotalCostHKD ,
                                ssd_t.wTotalPriceHKD ,
								ssd_t.wUnitPriceHKD ,
                                ssd_t.wQty ,
                                ssd_t.wStatus ,
                                ssd_t.wCrtDt ,
                                ssd_t.wCrtBy ,
                                CASE WHEN @pLang = 'en-gb' THEN u_c.wName
                                     ELSE u_c.wCName
                                END AS wCrtByName ,
                                ssd_t.wUpdDt ,
                                ssd_t.wUpdBy ,
                                CASE WHEN @pLang = 'en-gb' THEN u_u.wName
                                     ELSE u_u.wCName
                                END AS wUpdByName ,
                                'N' AS RecordState
                       FROM     dbo.eStockSalesDtl ssd_t
                                LEFT JOIN RollsMary.dbo.mUsr u_c ON u_c.RowID = ssd_t.wCrtBy
                                LEFT JOIN RollsMary.dbo.mUsr u_u ON u_u.RowID = ssd_t.wUpdBy
                       WHERE    ( @pStockSalesRid = 0
                                  OR ssd_t.wStockSalesRid = @pStockSalesRid
                                )
                                AND ( @pStatus = ' '
                                      OR ssd_t.wStatus = @pStatus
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