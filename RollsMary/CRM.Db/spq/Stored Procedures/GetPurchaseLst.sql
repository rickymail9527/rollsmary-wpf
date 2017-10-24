
CREATE PROCEDURE [spq].[GetPurchaseLst]
    @pLotNo VARCHAR(50) ,
    @pVendorRid BIGINT ,
    @pWarehouseRid BIGINT ,
    @pAgentCodeIn VARCHAR(14) ,
    @pFromDt DATETIME2 ,
    @pToDt DATETIME2 ,
    @pPurchaseStatus VARCHAR(30) ,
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
        SET @pFromDt = ISNULL(@pFromDt, '1900-01-01');
        SET @pToDt = ISNULL(@pToDt, '2099-12-31');    
        SET @pPurchaseStatus = ISNULL(@pPurchaseStatus, '');
        SET @pLang = LOWER(ISNULL(@pLang, ''));
	
        WITH    cteData
                  AS ( SELECT   p_t.RowID ,
                                p_t.wLotNo ,
                                p_t.wBatchNo ,
                                p_t.wVendorRid ,
                                p_t.wInWarehouseRid ,
                                p_t.wAgentCodeIn ,
								a.wAgentCode_Display,
								CASE WHEN @pLang = 'en-gb' THEN a.wEName
                                     ELSE a.wCName END AS wAgentName,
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
                                'N' AS RecordState
                       FROM     dbo.ePurchase p_t
                                LEFT JOIN RollsMary.dbo.mUsr u ON u.RowID = p_t.wSettleBy
                                LEFT JOIN RollsMary.dbo.mUsr u_c ON u_c.RowID = p_t.wCrtBy
                                LEFT JOIN RollsMary.dbo.mUsr u_u ON u_u.RowID = p_t.wUpdBy
								LEFT JOIN RollsMary.dbo.mAgent a ON a.wAgentCodeIn = p_t.wAgentCodeIn
                       WHERE    ( @pLotNo = ''
                                  OR p_t.wLotNo = substring(CAST(p_t.wVendorRid as varchar),1,6)+'-' + @pLotNo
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
                                AND ( @pStatus = ' '
                                      OR p_t.wStatus = @pStatus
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