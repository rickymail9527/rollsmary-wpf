SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO




;CREATE PROCEDURE [test].[GetRptStockSalesDtl]
    @pWarehouseRid BIGINT ,
    @pRefNo VARCHAR(50) ,
    @pSalesFromDt DATETIME2 ,
    @pSalesToDt DATETIME2 ,
    @pPickupFromDt DATETIME2,
    @pPickupToDt DATETIME2,
    @pSalesStatus VARCHAR(30) ,
    @pAgentCodeIn VARCHAR(14) ,
    @pDepartmentCode VARCHAR(30) ,
    @pWarehouseRidXML XML ,
    @pIsBorrowGoods CHAR(1),
    @pLang VARCHAR(10) ,
    @pStatus CHAR(1) ,
    @pPageNum INT = 1 ,
    @pPageSize INT = 999
AS
    BEGIN
        SET NOCOUNT ON;	  
		        				
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;       

        SET @pWarehouseRid = ISNULL(@pWarehouseRid, 0);	
        SET @pRefNo = ISNULL(@pRefNo, '');	
        SET @pSalesStatus = ISNULL(@pSalesStatus, '');	
        SET @pSalesFromDt = ISNULL(@pSalesFromDt, '1900-01-01');
        SET @pSalesToDt = ISNULL(@pSalesToDt, '2099-12-31');       	
        SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '');
        SET @pLang = LOWER(ISNULL(@pLang, 'zh-tw'));
        SET @pDepartmentCode = ISNULL(@pDepartmentCode, '');

        IF @pPickupFromDt IS NOT NULL OR @pPickupToDt IS NOT NULL
        BEGIN
           SET @pPickupFromDt =ISNULL(@pPickupFromDt,'1900-01-01');
           SET @pPickupToDt =ISNULL(@pPickupToDt,'2099-12-31')  
        END


        DECLARE @vWarehouseRidCount INT;
        DECLARE @vData_WarehouseRid AS TABLE ( SelectionItem BIGINT );
	
        IF CAST(@pWarehouseRidXML AS NVARCHAR(MAX)) != N'<DataSet/>'
            BEGIN
                INSERT  INTO @vData_WarehouseRid
                        ( SelectionItem
                        )
                        SELECT  tmp.value('@SelectionItem', 'BIGINT') AS SelectionItem
                        FROM    @pWarehouseRidXML.nodes('/DataSet/Record') AS T ( tmp );
            END;

        SET @vWarehouseRidCount = ( SELECT  COUNT(1)
                                    FROM    @vData_WarehouseRid
                                  );

        WITH    cteSalesAgent
                  AS ( SELECT   DISTINCT
                                ss.RowID AS wStockSalesRid,
                                @pAgentCodeIn AS wAgentCodeIn
                       FROM     dbo.ePurchase p
                                RIGHT JOIN dbo.eStockSalesItem ssi ON p.RowID = ssi.wPurchaseRid
                                                                      AND ssi.wStatus = 'A'
                                RIGHT JOIN dbo.eStockSalesDtl ssd ON ssd.RowID = ssi.wStockSalesDtlRid
                                                                     AND ssd.wStatus = 'A'
                                RIGHT JOIN dbo.eStockSales ss ON ss.RowID = ssd.wStockSalesRid
                       WHERE    ( @pWarehouseRid = 0 OR ss.wOutWarehouseRid = @pWarehouseRid )
                                AND ( @pRefNo = '' OR ss.wRefNo = @pRefNo )
                                AND ( ss.wSalesDt >= @pSalesFromDt AND ss.wSalesDt <= @pSalesToDt )
                                AND ( @pSalesStatus = '' OR ss.wSalesStatus = @pSalesStatus )
                                AND ( @pStatus = ' ' OR ss.wStatus = @pStatus )
                                AND ( @pAgentCodeIn = '' OR p.wAgentCodeIn = @pAgentCodeIn )
                                AND p.wStatus = 'A'
                     ),
                cteData
                  AS ( SELECT   sa.wAgentCodeIn,
                                ss_t.wRefNo,
                                ss_t.RowID                                                              
                       FROM     dbo.eStockSales ss_t
                                LEFT JOIN cteSalesAgent sa ON sa.wStockSalesRid = ss_t.RowID
                                LEFT JOIN dbo.mWarehouse w ON w.RowID = ss_t.wOutWarehouseRid                                                             
                                LEFT JOIN @vData_WarehouseRid v ON v.SelectionItem = ss_t.wOutWarehouseRid                                
                       WHERE    ( @pWarehouseRid = 0 OR ss_t.wOutWarehouseRid = @pWarehouseRid )
                                AND ( @pRefNo = '' OR ss_t.wRefNo = @pRefNo )
                                AND ( ss_t.wSalesDt >= @pSalesFromDt AND ss_t.wSalesDt <= @pSalesToDt )
                                AND ( (@pPickupFromDt IS NULL AND @pPickupToDt IS NULL) 
                                      OR (ss_t.wSalesDt >= @pPickupFromDt AND ss_t.wSalesDt <= @pPickupToDt 
                                          AND (ss_t.wSalesStatus='COMPLETE' OR ss_t.wSalesStatus='REFUND'))
                                    )
                                AND ( @pSalesStatus = '' OR ss_t.wSalesStatus = @pSalesStatus )
                                AND ( @pStatus = ' '  OR ss_t.wStatus = @pStatus )
                                AND ( @pDepartmentCode = '' OR w.wDepartmentCode = @pDepartmentCode )
                                AND ( @vWarehouseRidCount <= 0 OR v.SelectionItem IS NOT NULL )
                                AND ( @pIsBorrowGoods = ' ' OR ss_t.wIsBorrowGoods = @pIsBorrowGoods )
                     ),
                cteResult
                  AS( SELECT 
                         cte.wAgentCodeIn,
                         cte.wRefNo, --销售单号
                         CASE WHEN @pLang = 'en-gb' THEN ct.wEName
                              ELSE ct.wCName END AS wCategoryName ,--類別
                         CASE WHEN @pLang = 'en-gb' THEN item.wEName
                              ELSE item.wCName END AS wItemName ,--產品名稱
                         dtl.wQty, --数量
                         Convert(decimal(18,2), dtl.wUnitPriceHKD) AS wUnitPriceHKD,--单价
                         Convert(decimal(18,2), dtl.wTotalCostHKD) AS wTotalCostHKD,--成本
                         Convert(decimal(18,2), dtl.wTotalPriceHKD) AS wTotalPriceHKD--总值
                      FROM dbo.eStockSalesDtl dtl
                      INNER JOIN cteData cte ON dtl.wStockSalesRid =cte.RowID
                      LEFT JOIN dbo.mItem item ON item.RowID =dtl.wItemRid 
                      LEFT JOIN dbo.mItemCategory ct ON item.wCategoryRid =ct.RowID
                      WHERE dtl.wStatus ='A'                    
                  )
               
            SELECT  d.*
            FROM    cteResult d
            WHERE @pAgentCodeIn = '' OR d.wAgentCodeIn=@pAgentCodeIn
            ORDER BY d.wRefNo DESC
            OFFSET @pPageSize*(@pPageNum-1) ROWS
            FETCH NEXT @pPageSize ROWS ONLY
            OPTION  ( RECOMPILE );
    END;



GO
