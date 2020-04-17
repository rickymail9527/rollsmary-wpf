SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMDV4ExpCatRank]
(@pAgentCodeIn AS VARCHAR(14))
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @sNow DATETIME2 = dbo.fnUTC8Now();

    WITH cteBooking AS
    (
        -- TRAVEL
        SELECT ebat.RowID,
               ebat.wBookingRid,
               mlu.wTitle AS wTitle,
               'TRAVEL' AS wExpCategory
        FROM CRM.dbo.eBookingAirTicket AS ebat
        INNER JOIN CRM.dbo.ePassengerDetails AS pd
            ON pd.wBookingRid = ebat.wBookingRid
               AND pd.wStatus = 'A'
               AND ebat.wStatus = 'A'
        INNER JOIN CRM.dbo.eAirTicketRouteDtl AS rout
            ON rout.wTypeRid = pd.RowID
               AND rout.wType = 'PASSENGER'
               AND rout.wStatus = 'A'
        LEFT JOIN CRM.dbo.mAirport AS aa
            ON aa.RowID = rout.wArrivalAirportRid
        LEFT JOIN CRM.dbo.mLookUp AS mlu
            ON aa.wCity = mlu.wCode
               AND mlu.wType = 'CITY'
               AND mlu.wLangCd = 'zh-tw'
        WHERE ebat.wBookingStatus = 'C'
        UNION ALL
        SELECT ebpp.RowID,
               ebpp.wBookingRid,
               mlu.wTitle AS wTitle,
               'TRAVEL' AS wExpCategory
        FROM CRM.dbo.eBookingPrivatePlane AS ebpp
        INNER JOIN CRM.dbo.ePrivatePlaneRouteDtl AS epprd
            ON epprd.wBookingPrivatePlaneRid = ebpp.RowID
               AND epprd.wStatus = 'A'
               AND ebpp.wStatus = 'A'
        LEFT JOIN CRM.dbo.mAirport AS aa
            ON aa.RowID = epprd.wArrivalAirportRid
        LEFT JOIN CRM.dbo.mLookUp AS mlu
            ON aa.wCity = mlu.wCode
               AND mlu.wType = 'CITY'
               AND mlu.wLangCd = 'zh-tw'
        WHERE ebpp.wBookingStatus = 'C'
        UNION ALL
        -- DINE
        SELECT ebr.RowID,
               ebr.wBookingRid,
               mr.wName AS wTitle,
               'DINE' AS wExpCategory
        FROM CRM.dbo.eBookingRestaurant AS ebr
        INNER JOIN CRM.dbo.mRestaurant AS mr
            ON mr.RowID = ebr.wRestaurantRid
        WHERE ebr.wBookingStatus = 'C'
        UNION ALL
        SELECT eae.RowID,
               eae.wBookingRid,
               mr.wName AS wTitle,
               'DINE' AS wExpCategory
        FROM CRM.dbo.eAdditionalExpense AS eae
        INNER JOIN CRM.dbo.mRestaurant AS mr
            ON mr.RowID = eae.wRestaurantRid
        INNER JOIN CRM.dbo.mExpenseType AS met
            ON met.RowID = eae.wExpenseType
        WHERE met.wCode = '001' --餐廳簽單
              AND eae.wBookingStatus = 'C'
        UNION ALL
        -- STAY
        SELECT DISTINCT
               ebh.RowID,
               ebh.wBookingRid,
               mh.wName AS wTitle,
               'STAY' AS wExpCategory
        FROM CRM.dbo.eBookingHotel AS ebh
        INNER JOIN CRM.dbo.eBookingRoom AS ebr
            ON ebr.wHotelBookingRid = ebh.RowID
        INNER JOIN CRM.dbo.mHotel AS mh
            ON mh.RowID = ebr.wHotelRid
        WHERE ebr.wBookingStatus IN ( 'C', 'CI', 'CO' )
        UNION ALL
        -- ENTERTAINMENT
        SELECT ebs.RowID,
               ebs.wBookingRid,
               mlu.wTitle AS wTitle,
               'ENTERTAINMENT' AS wExpCategory
        FROM CRM.dbo.eBookingShow AS ebs
        INNER JOIN CRM.dbo.mShow AS ms
            ON ms.RowID = ebs.wShowRid
        INNER JOIN CRM.dbo.mLookUp AS mlu
            ON mlu.wCode = ms.wShowCatCode
               AND mlu.wType = 'SHOW_CATEGORY'
               AND mlu.wLangCd = 'zh-tw'
        WHERE ebs.wBookingStatus = 'C'
    ),
         ctePurchase AS
    (
        -- SHOPPING
        SELECT mic.wCName AS wTitle,
               ep.wReceiptDate,
               'SHOPPING' AS wExpCategory
        FROM CRM.dbo.ePurchase AS ep
        INNER JOIN CRM.dbo.ePurchaseDtl AS epd
            ON epd.wPurchaseRid = ep.RowID
        INNER JOIN CRM.dbo.mItem AS mi
            ON mi.RowID = epd.wItemRid
        INNER JOIN CRM.dbo.mItemCategory AS mic
            ON mic.RowID = mi.wCategoryRid
        WHERE ep.wAgentCodeIn <> ''
              AND ep.wPurchaseStatus = 'COMPLETE'
              AND ep.wStatus = 'A'
              AND ep.wAgentCodeIn = @pAgentCodeIn
    ),
         cteAllCategoryCnt AS
    (
        SELECT cd.wTitle,
               COUNT(1) AS wCnt,
               COUNT(IIF(DATEDIFF(MONTH, eb.wExpDt, @sNow) <= 6, 1, NULL)) AS wHalfYearCnt,
               cd.wExpCategory
        FROM CRM.dbo.eBooking AS eb
        INNER JOIN cteBooking AS cd
            ON cd.wBookingRid = eb.RowID
        WHERE eb.wReqAgentCodeIn = @pAgentCodeIn
        GROUP BY cd.wTitle,
                 cd.wExpCategory
        UNION ALL
        SELECT cd.wTitle,
               COUNT(1) AS wCnt,
               COUNT(IIF(DATEDIFF(MONTH, cd.wReceiptDate, @sNow) <= 6, 1, NULL)) AS wHalfYearCnt,
               cd.wExpCategory
        FROM ctePurchase AS cd
        GROUP BY cd.wTitle,
                 cd.wExpCategory
    ),
         cteTmpResult AS
    (
        SELECT ROW_NUMBER() OVER (PARTITION BY ctr.wExpCategory ORDER BY ctr.wCnt DESC) AS RN,
               ctr.wTitle,
               ctr.wCnt,
               ctr.wExpCategory,
               'TOTAL' AS wType
        FROM cteAllCategoryCnt AS ctr
        WHERE ctr.wCnt > 0
        UNION ALL
        SELECT ROW_NUMBER() OVER (PARTITION BY ctr.wExpCategory ORDER BY ctr.wHalfYearCnt DESC) AS RN,
               ctr.wTitle,
               ctr.wHalfYearCnt,
               ctr.wExpCategory,
               'HALFYEAR' AS wType
        FROM cteAllCategoryCnt AS ctr
        WHERE ctr.wHalfYearCnt > 0
    )
    SELECT *
    FROM cteTmpResult AS ctr
    WHERE ctr.RN <= 10;
END;

GO
