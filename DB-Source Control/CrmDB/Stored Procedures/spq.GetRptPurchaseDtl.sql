SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE [spq].[GetRptPurchaseDtl]
    @pLotNo VARCHAR(50) ,
    @pVendorRid BIGINT ,
    @pWarehouseRid BIGINT ,
    @pAgentCodeIn VARCHAR(14) ,
    @pGuestCodeIn VARCHAR(14),
    @pCategoryRid BIGINT,
    @pFromDt DATETIME2 ,
    @pToDt DATETIME2 ,
    @pFromExpiryDt DATETIME2,
    @pToExpiryDt DATETIME2,   
    @pType VARCHAR(30),
    @pIsExpired VARCHAR(5),
    @pPurchaseStatus VARCHAR(30) ,
    @pDepartmentCode VARCHAR(30) ,
    @pWarehouseRidXML XML ,
    @pLang VARCHAR(10) ,
    @pStatus CHAR(1) ,
    @pPageNum INT = 1 ,
    @pPageSize INT = 999
AS
    BEGIN
        SET NOCOUNT ON;	  	
                
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        

        SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '');
        SET @pGuestCodeIn =ISNULL(@pGuestCodeIn,'')
        SET @pFromDt = ISNULL(@pFromDt, '1900-01-01');
        SET @pToDt = ISNULL(@pToDt, '2099-12-31');        
        SET @pPurchaseStatus = ISNULL(@pPurchaseStatus, '');
        SET @pLang = LOWER(ISNULL(@pLang, 'zh-TW'));
        SET @pDepartmentCode = ISNULL(@pDepartmentCode, '');
        SET @pStatus = NULLIF(@pStatus, '');
        SET @pCategoryRid=ISNULL(@pCategoryRid,0);

        IF @pFromExpiryDt IS NOT NULL OR @pToExpiryDt IS NOT NULL  
        BEGIN
          SET @pFromExpiryDt = ISNULL(@pFromExpiryDt, '1900-01-01');
          SET @pToExpiryDt = ISNULL(@pToExpiryDt, '2099-12-31');  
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

        CREATE TABLE #tmpResult ( RowId BIGINT );

        IF @pCategoryRid >0 -- 查询条件有 貨品類別 filter
        BEGIN
          INSERT INTO #tmpResult ( RowId) 
          SELECT DISTINCT   
                 p_t.RowID --采购单rowid                                                                                                                                
          FROM  dbo.ePurchase p_t
                INNER JOIN dbo.ePurchaseDtl pdtl_t ON p_t.RowID=pdtl_t.wPurchaseRid
                INNER JOIN dbo.mItem item ON (@pCategoryRid=0 OR (pdtl_t.wItemRid=item.RowID AND item.wCategoryRid=@pCategoryRid))--添加 貨品類別filter
                INNER JOIN dbo.mWarehouse w ON w.RowID = p_t.wInWarehouseRid                                                             
                LEFT JOIN @vData_WarehouseRid v ON v.SelectionItem = p_t.wInWarehouseRid                                
          WHERE  ( @pLotNo = ''
                    OR p_t.wLotNo = SUBSTRING(CAST(p_t.wVendorRid AS VARCHAR), 1, 2)+SUBSTRING(CAST(p_t.wVendorRid AS VARCHAR), LEN(p_t.wVendorRid)-3, 4) + '-' + @pLotNo
                )
                AND ( @pVendorRid = 0
                        OR p_t.wVendorRid = @pVendorRid
                    )
                AND ( @pWarehouseRid = 0
                        OR p_t.wInWarehouseRid = @pWarehouseRid
                    )
                AND ( @pAgentCodeIn = ''
                        OR p_t.wAgentCodeIn = @pAgentCodeIn
                    )
                AND ( @pFromDt <= p_t.wCrtDt
                        AND @pToDt >= p_t.wCrtDt
                    )
                AND ( @pPurchaseStatus = ''
                        OR p_t.wPurchaseStatus = @pPurchaseStatus
                    )
                AND ( @pStatus IS NULL
                        OR p_t.wStatus = @pStatus
                    )
                AND ( @pDepartmentCode = ''
                        OR w.wDepartmentCode = @pDepartmentCode
                    )
                AND ( @vWarehouseRidCount <= 0
                        OR v.SelectionItem IS NOT NULL
                    )
                AND (
                        @pGuestCodeIn =''
                        OR p_t.wGuestCodeIn= @pGuestCodeIn
                    )
                AND (
                        (@pFromExpiryDt IS NULL AND @pToExpiryDt IS NULL) OR
                        (@pFromExpiryDt<=p_t.wMaturityDate AND @pToExpiryDt>=p_t.wMaturityDate)
                    )
                AND (
                        @pType='' OR @pType =p_t.wType                                       
                    )
                AND (
                        @pIsExpired='N' 
                        OR (@pIsExpired='Y' AND p_t.wMaturityDate< CONVERT(VARCHAR(10),dbo.fnUTC8Now(),120))
                    )           
        END;
        ELSE
        BEGIN
           INSERT INTO #tmpResult ( RowId)
           SELECT p_t.RowID --采购单rowid                                        
           FROM  dbo.ePurchase p_t                             
                 INNER JOIN dbo.mWarehouse w ON w.RowID = p_t.wInWarehouseRid                                
                 LEFT JOIN @vData_WarehouseRid v ON v.SelectionItem = p_t.wInWarehouseRid                              
           WHERE  ( @pLotNo = ''
                    OR p_t.wLotNo = SUBSTRING(CAST(p_t.wVendorRid AS VARCHAR), 1, 2)+SUBSTRING(CAST(p_t.wVendorRid AS VARCHAR), LEN(p_t.wVendorRid)-3, 4) + '-' + @pLotNo
                  )
                  AND ( @pVendorRid = 0
                        OR p_t.wVendorRid = @pVendorRid
                  )
                  AND ( @pWarehouseRid = 0
                        OR p_t.wInWarehouseRid = @pWarehouseRid
                  )
                  AND ( @pAgentCodeIn = ''
                        OR p_t.wAgentCodeIn = @pAgentCodeIn
                    )
                  AND ( @pFromDt <= p_t.wCrtDt
                        AND @pToDt >= p_t.wCrtDt
                    )
                  AND ( @pPurchaseStatus = ''
                        OR p_t.wPurchaseStatus = @pPurchaseStatus
                    )
                  AND ( @pStatus IS NULL
                        OR p_t.wStatus = @pStatus
                    )
                  AND ( @pDepartmentCode = ''
                        OR w.wDepartmentCode = @pDepartmentCode
                    )
                  AND ( @vWarehouseRidCount <= 0
                        OR v.SelectionItem IS NOT NULL
                     )
                  AND (
                        @pGuestCodeIn =''
                        OR p_t.wGuestCodeIn= @pGuestCodeIn
                    )
                  AND (
                        (@pFromExpiryDt IS NULL AND @pToExpiryDt IS NULL) OR
                        (@pFromExpiryDt<=p_t.wMaturityDate AND @pToExpiryDt>=p_t.wMaturityDate)
                    )
                  AND (
                        @pType='' OR @pType = p_t.wType
                    )
                  AND (
                        @pIsExpired='N' 
                        OR (@pIsExpired='Y' AND p_t.wMaturityDate< CONVERT(VARCHAR(10),dbo.fnUTC8Now(),120))
                    )              
        END;

        SELECT 
           result.RowId, --採購單ID 
           CASE WHEN @pLang = 'en-gb' THEN ct.wEName
                ELSE ct.wCName END AS wCategoryName ,--類別
           CASE WHEN @pLang = 'en-gb' THEN item.wEName
                ELSE item.wCName END AS wItemName ,--產品名稱
           Convert(decimal(18,2),dtl.wUnitCost) AS wUnitCost, --成本
           dtl.wQty, --數量
           Convert(decimal(18,2),dtl.wUnitCost * dtl.wQty) AS wCost, --總成本
           dtl.wValidDate, --有效期  
           ml.wTitle AS wHandleStatusName, -- 處理狀態
           dtl.wHandleRemark, --處理備註
           mlp.wTitle AS wStatusName --狀態       
        FROM dbo.ePurchaseDtl dtl
        INNER JOIN #tmpResult result ON dtl.wPurchaseRid =result.RowId
        LEFT JOIN dbo.mItem item ON item.RowID =dtl.wItemRid 
        LEFT JOIN dbo.mItemCategory ct ON item.wCategoryRid =ct.RowID
        LEFT JOIN dbo.mLookUp ml ON ml.wCode =dtl.wHandleStatus AND ml.wType ='PURCHASE_HANDLE_STATUS' AND ml.wLangCd =@pLang
        LEFT JOIN dbo.mLookUp mlp ON mlp.wCode =dtl.wStatus AND mlp.wType ='COMMON_STATUS' AND mlp.wLangCd =@pLang
        WHERE dtl.wStatus ='A'

        IF OBJECT_ID('tempdb..#tmpResult') IS NOT NULL BEGIN
            DROP TABLE #tmpResult;
        END
    END;
GO
