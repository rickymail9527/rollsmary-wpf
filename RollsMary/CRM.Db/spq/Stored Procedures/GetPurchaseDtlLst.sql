
CREATE PROCEDURE [spq].[GetPurchaseDtlLst]
    @pPurchaseRid BIGINT ,
    @pLang VARCHAR(10) ,
    @pStatus CHAR(1) ,
    @pPageNum INT = 1 ,
    @pPageSize INT = 999
AS
    BEGIN
        SET NOCOUNT ON;	  	
				
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        

        SET @pLang = LOWER(ISNULL(@pLang, ''));
	
        WITH    cteSerialItem
                  AS ( SELECT   wItemRid ,
                                COUNT(*) AS wCount
                       FROM     dbo.mItemSerial
                       WHERE    wPurchaseRid = @pPurchaseRid
                                AND wStatus = 'A'
                       GROUP BY wItemRid
                     ),
                cteData
                  AS ( SELECT   pd_t.RowID ,
                                pd_t.wPurchaseRid ,
                                pd_t.wCurrCode ,
                                pd_t.wCurrRate ,
                                pd_t.wUnitCost ,
                                pd_t.wQty ,
                                pd_t.wStockInQty ,
                                pd_t.wItemRid ,
                                CASE WHEN @pLang = 'en-gb' THEN i.wEName
                                     ELSE i.wCName
                                END AS wItemName ,
                                pd_t.wStatus ,
                                pd_t.wCrtDt ,
                                pd_t.wCrtBy ,
                                CASE WHEN @pLang = 'en-gb' THEN u_c.wName
                                     ELSE u_c.wCName
                                END AS wCrtByName ,
                                pd_t.wUpdDt ,
                                pd_t.wUpdBy ,
                                CASE WHEN @pLang = 'en-gb' THEN u_u.wName
                                     ELSE u_u.wCName
                                END AS wUpdByName ,
                                i.wIsSerialItem ,
                                ISNULL(si.wCount, 0) AS wSerialItemCount ,
                                p.wLotNo ,
                                p.wBatchNo ,
                                'N' AS RecordState,
                                pd_t.wValidDate,
                                pd_t.wHandleStatus,
                                pd_t.wHandleRemark
                       FROM     dbo.ePurchaseDtl pd_t
                                INNER JOIN dbo.ePurchase p ON p.RowID = pd_t.wPurchaseRid
                                INNER JOIN dbo.mItem i ON i.RowID = pd_t.wItemRid
                                LEFT JOIN cteSerialItem si ON si.wItemRid = pd_t.wItemRid
                                LEFT JOIN RollsMary.dbo.mUsr u_c ON u_c.RowID = pd_t.wCrtBy
                                LEFT JOIN RollsMary.dbo.mUsr u_u ON u_u.RowID = pd_t.wUpdBy
                       WHERE    ( @pPurchaseRid = 0
                                  OR pd_t.wPurchaseRid = @pPurchaseRid
                                )
                                AND ( @pStatus = ' '
                                      OR pd_t.wStatus = @pStatus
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