CREATE PROCEDURE [spq].[GetPurchaseLst]
    @pLotNo VARCHAR(50) ,
    @pVendorRid BIGINT ,
    @pWarehouseRid BIGINT ,
    @pAgentCodeIn VARCHAR(14) ,
    @pGuestCodeIn VARCHAR(14),
    @pCategoryRid BIGINT,
    @pFromDt DATETIME2 ,
    @pToDt DATETIME2 ,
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
        SET @pLang = LOWER(ISNULL(@pLang, ''));
        SET @pDepartmentCode = ISNULL(@pDepartmentCode, '');
        SET @pStatus = NULLIF(@pStatus, '');
        SET @pCategoryRid=ISNULL(@pCategoryRid,0);
    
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
        IF @pCategoryRid >0 -- 查询条件有 貨品類別 filter
        BEGIN
          WITH    cteData
                  AS ( SELECT DISTINCT   
                                p_t.RowID ,
                                p_t.wLotNo ,
                                p_t.wBatchNo ,
                                p_t.wVendorRid ,
                                p_t.wInWarehouseRid ,
                                p_t.wAgentCodeIn ,
                                a.wAgentCode_Display ,
                                CASE WHEN @pLang = 'en-gb' THEN a.wEName
                                     ELSE a.wCName
                                END AS wAgentName ,
                                p_t.wCurrCode ,
                                p_t.wCurrRate ,
                                p_t.wCost ,
                                p_t.wType ,
                                p_t.wRemarks ,
                                p_t.wPurchaseStatus ,
                                p_t.wPayExpiryDt ,
                                p_t.wSettleBy ,
                                CASE WHEN @pLang = 'en-gb' THEN u.wName
                                     ELSE u.wCName
                                END AS wSettleByName ,
                                p_t.wSettleDt ,
                                p_t.wStatus ,
                                p_t.wCrtDt ,
                                p_t.wCrtBy ,
                                CASE WHEN @pLang = 'en-gb' THEN u_c.wName
                                     ELSE u_c.wCName
                                END AS wCrtByName ,
                                p_t.wUpdDt ,
                                p_t.wUpdBy ,
                                CASE WHEN @pLang = 'en-gb' THEN u_u.wName
                                     ELSE u_u.wCName
                                END AS wUpdByName ,
                                'N' AS RecordState,
                                p_t.wGuestCodeIn,
                                guest.wAgentCode_Display AS wRelateAgentCode_Display
                       FROM     dbo.ePurchase p_t
                                INNER JOIN dbo.ePurchaseDtl pdtl_t ON p_t.RowID=pdtl_t.wPurchaseRid
                                INNER JOIN dbo.mItem item ON (@pCategoryRid=0 OR (pdtl_t.wItemRid=item.RowID AND item.wCategoryRid=@pCategoryRid))--添加 貨品類別filter
                                INNER JOIN dbo.mWarehouse w ON w.RowID = p_t.wInWarehouseRid
                                LEFT JOIN RollsMary.dbo.mUsr u ON u.RowID = p_t.wSettleBy
                                LEFT JOIN RollsMary.dbo.mUsr u_c ON u_c.RowID = p_t.wCrtBy
                                LEFT JOIN RollsMary.dbo.mUsr u_u ON u_u.RowID = p_t.wUpdBy
                                LEFT JOIN RollsMary.dbo.mAgent a ON a.wAgentCodeIn = p_t.wAgentCodeIn
                                LEFT JOIN RollsMary.dbo.mAgent guest ON guest.wAgentCodeIn =p_t.wGuestCodeIn
                                LEFT JOIN @vData_WarehouseRid v ON v.SelectionItem = p_t.wInWarehouseRid
                       WHERE    ( @pLotNo = ''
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
        ELSE
        BEGIN
          WITH    cteData
                  AS ( SELECT   p_t.RowID ,
                                p_t.wLotNo ,
                                p_t.wBatchNo ,
                                p_t.wVendorRid ,
                                p_t.wInWarehouseRid ,
                                p_t.wAgentCodeIn ,
                                a.wAgentCode_Display ,
                                CASE WHEN @pLang = 'en-gb' THEN a.wEName
                                     ELSE a.wCName
                                END AS wAgentName ,
                                p_t.wCurrCode ,
                                p_t.wCurrRate ,
                                p_t.wCost ,
                                p_t.wType ,
                                p_t.wRemarks ,
                                p_t.wPurchaseStatus ,
                                p_t.wPayExpiryDt ,
                                p_t.wSettleBy ,
                                CASE WHEN @pLang = 'en-gb' THEN u.wName
                                     ELSE u.wCName
                                END AS wSettleByName ,
                                p_t.wSettleDt ,
                                p_t.wStatus ,
                                p_t.wCrtDt ,
                                p_t.wCrtBy ,
                                CASE WHEN @pLang = 'en-gb' THEN u_c.wName
                                     ELSE u_c.wCName
                                END AS wCrtByName ,
                                p_t.wUpdDt ,
                                p_t.wUpdBy ,
                                CASE WHEN @pLang = 'en-gb' THEN u_u.wName
                                     ELSE u_u.wCName
                                END AS wUpdByName ,
                                'N' AS RecordState,
                                p_t.wGuestCodeIn,
                                guest.wAgentCode_Display AS wRelateAgentCode_Display
                       FROM     dbo.ePurchase p_t                             
                                INNER JOIN dbo.mWarehouse w ON w.RowID = p_t.wInWarehouseRid
                                LEFT JOIN RollsMary.dbo.mUsr u ON u.RowID = p_t.wSettleBy
                                LEFT JOIN RollsMary.dbo.mUsr u_c ON u_c.RowID = p_t.wCrtBy
                                LEFT JOIN RollsMary.dbo.mUsr u_u ON u_u.RowID = p_t.wUpdBy
                                LEFT JOIN RollsMary.dbo.mAgent a ON a.wAgentCodeIn = p_t.wAgentCodeIn
                                LEFT JOIN RollsMary.dbo.mAgent guest ON guest.wAgentCodeIn = p_t.wGuestCodeIn
                                LEFT JOIN @vData_WarehouseRid v ON v.SelectionItem = p_t.wInWarehouseRid
                       WHERE    ( @pLotNo = ''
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
    END;