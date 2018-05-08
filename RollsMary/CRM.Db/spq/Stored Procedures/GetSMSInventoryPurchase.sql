
CREATE PROCEDURE [spq].[GetSMSInventoryPurchase]
    @pPurchaseRid BIGINT ,
    @pGuid VARCHAR(50) ,
    @pLangCd VARCHAR(30)
AS
    BEGIN
        SET NOCOUNT ON;

        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;      

        SET @pLangCd = LOWER(@pLangCd);

        WITH cteSMSSendToPeople AS( 
               SELECT TOP 1 
                      a.wAgentCodeIn,
                      wReqByName= CASE WHEN @pLangCd = 'en-gb' THEN u.wName ELSE u.wCName END,
                      mT.wName,
                      u.wUsrId,
                      wServiceCounterTel=CASE WHEN ISNULL(u.wPrivateTel, '') <> '' THEN '+' + REPLACE(ISNULL(u.wPrivateTelCountryCode, ''), '+', '') + '-' + ISNULL(u.wPrivateTel, '') ELSE '' END
               FROM RollsMary.dbo.mAgent AS a
               INNER JOIN RollsMary.dbo.mAgentFollow AS f ON a.wAgentCodeIn = f.wAgentCodeIn AND f.wStatus = 'A'
               INNER JOIN RollsMary.dbo.mAgentFollowDtl AS l ON f.RowID = l.wAgentFollowRid AND l.wStatus = 'A'
               INNER JOIN RollsMary.dbo.mDepartment AS d ON f.wDeptRid = d.RowID
               INNER JOIN RollsMary.dbo.mUsr AS u ON l.wUsrRid = u.RowID
               INNER JOIN RollsMary.dbo.mTeam mT ON f.wTeamRid =mT.RowId
               INNER JOIN dbo.ePurchase eph ON eph.wAgentCodeIn=a.wAgentCodeIn
               WHERE d.wCode = 'DEVELOP' AND d.wUserLineGrp = '' AND eph.RowID=@pPurchaseRid AND NULLIF(f.wYearMth, '') IS NULL AND NULLIF(l.wYearMth, '') IS NULL
        ),
        cteData AS (
            SELECT a_r.wAgentCode_Display AS wReqAgentCode_Display,
                   eph.wAgentCodeIn,
                    CASE WHEN @pLangCd = 'en-gb' THEN a_r.wEName
                         ELSE a_r.wCName
                    END AS wReqAgentName ,
                   sc_debit.wName AS wServiceCounterName,
                   CASE WHEN @pLangCd = 'en-gb' THEN 'Extra Expenses' 
                        ELSE N'外消費'
                   END AS wExpensesType,
                   CASE WHEN @pLangCd = 'en-gb' THEN item.wEName 
                        ELSE item.wCName
                   END AS wItemName,
                   CASE WHEN @pLangCd = 'en-gb' THEN category.wEName 
                        ELSE category.wCName
                   END AS wCategoryName,
                   dtl.wStockInQty AS wQty,
                   wTotal=Convert(DECIMAL(18,2),dtl.wUnitCost * dtl.wStockInQty),
                   eph.wUpdDt AS wArrivalTime,
                   wFollowByName=CASE WHEN sms.wReqByName=NULL OR sms.wReqByName='' THEN '' 
                                      ELSE '['+sms.wName+'-'+sms.wReqByName+']' END ,
                   sms.wServiceCounterTel AS wFollowByTel,
                   '' AS wContent,
                   wTelNo = a_r.wTelSMS,
                   wReqlink='rollsmary://'+ eph.wAgentCodeIn,
                   wFollowlink=CASE WHEN sms.wUsrId=NULL OR sms.wUsrId='' THEN '' ELSE '(user://'+ sms.wUsrId+')' END             
            FROM dbo.ePurchase eph
            INNER JOIN dbo.ePurchaseDtl dtl ON eph.RowID = dtl.wPurchaseRid
            LEFT JOIN dbo.mItem item ON item.RowID =dtl.wItemRid
            LEFT JOIN dbo.mItemCategory category ON item.wCategoryRid = category.RowID
            LEFT JOIN RollsMary.dbo.mAgent a_r ON a_r.wAgentCodeIn = eph.wAgentCodeIn      
            LEFT JOIN dbo.mWarehouse house ON eph.wInWarehouseRid = house.RowID
            LEFT JOIN CRM.dbo.mServiceCounter sc_debit ON sc_debit.RowID = house.wCounterRid
            LEFT JOIN cteSMSSendToPeople sms ON sms.wAgentCodeIn=eph.wAgentCodeIn
            WHERE eph.RowID = @pPurchaseRid
        )
        SELECT * FROM cteData 
    END;