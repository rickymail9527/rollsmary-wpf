SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO




CREATE VIEW [testvipRpt].[vwGetExpenseRecord]
AS WITH cteBookingDtl AS
   (
	  SELECT
		 e.wBookingRid,
		 e.wCurrCode,
		 e.wTotalAmt,
		 e.wPaymentMethod,
		 '' AS wPropertyName
	  FROM CRM.vipRpt.vwBookingAirTicket AS e
	  UNION
	  SELECT
		 e.wBookingRid,
		 e.wCurrCode,
		 e.wTotalAmt,
		 e.wPaymentMethod,
		 '' AS wPropertyName
	  FROM CRM.vipRpt.vwBookingCheckInService AS e
	  UNION
	  SELECT e.wBookingRid, e.wCurrCode, e.wTotalAmt, e.wPaymentMethod, '' AS wPropertyName FROM CRM.vipRpt.vwBookingFerry AS e
	  UNION
	  SELECT e.wBookingRid, e.wCurrCode, e.wTotalAmt, e.wPaymentMethod, '' AS wPropertyName FROM CRM.vipRpt.vwBookingHeli AS e
	  UNION
	  SELECT e.wBookingRid, e.wCurrCode, e.wTotalAmt, e.wPaymentMethod, '' AS wPropertyName FROM CRM.vipRpt.vwBookingLeading AS e
	  UNION
	  SELECT
		 e.wBookingRid,
		 e.wCurrCode,
		 e.wTotalAmt,
		 e.wPaymentMethod,
		 '' AS wPropertyName
	  FROM CRM.vipRpt.vwBookingPickUpService AS e
	  UNION
	  SELECT
		 e.wBookingRid,
		 e.wCurrCode,
		 e.wTotalAmt,
		 e.wPaymentMethod,
		 '' AS wPropertyName
	  FROM CRM.vipRpt.vwBookingPrivatePlane AS e
	  UNION
	  SELECT
		 e.wBookingRid,
		 e.wCurrCode,
		 e.wTotalAmount AS wTotalAmt,
		 e.wPaymentMethod,
		 mh.wName AS wPropertyName
	  FROM CRM.vipRpt.vwBookingRoom AS e
	  LEFT JOIN CRM.vipRpt.vwHotel AS mh ON mh.RowID = e.wHotelRid
	  UNION
	  SELECT
		 e.wBookingRid,
		 e.wCurrCode,
		 0 AS wTotalAmt,
		 '' AS wPaymentMethod,
		 mr.wName AS wPropertyName
	  FROM CRM.vipRpt.vwBookingRestaurant AS e
	  LEFT JOIN CRM.vipRpt.vwRestaurant AS mr ON mr.RowID = e.wRestaurantRid
	  UNION
	  SELECT e.wBookingRid, e.wCurrCode, e.wTotalAmt, e.wPaymentMethod, '' AS wPropertyName FROM CRM.vipRpt.vwBookingShow AS e
	  UNION
	  SELECT
		 e.wBookingRid,
		 e.wCurrCode,
		 e.wTotalAmt,
		 e.wPaymentMethod,
		 '' AS wPropertyName
	  FROM CRM.vipRpt.vwBookingTourGuide AS e
	  UNION
	  SELECT
		 e.wBookingRid,
		 e.wCurrCode,
		 e.wTotalAmt,
		 e.wPaymentMethod,
		 '' AS wPropertyName
	  FROM CRM.vipRpt.vwBookingTravelPackage AS e
	  UNION
	  SELECT e.wBookingRid, e.wCurrCode, e.wTotalAmt, e.wPaymentMethod, '' AS wPropertyName FROM CRM.vipRpt.vwBookingVisa AS e
	  UNION
	  SELECT
		 e.wBookingRid,
		 e.wCurrCode,
		 e.wTotalAmount AS wTotalAmt,
		 e.wPaymentMethod,
		 mh.wName AS wPropertyName
	  FROM CRM.vipRpt.vwHotelChange AS e
	  LEFT JOIN CRM.vipRpt.vwBookingRoom AS ebr ON ebr.RowID = e.wRoomBookingRid
	  LEFT JOIN CRM.vipRpt.vwHotel AS mh ON mh.RowID = ebr.wHotelRid
	  UNION
	  SELECT
		 e.wBookingRefRid AS wBookingRid,
		 e.wCurrcode,
		 e.wTotalAmt,
		 e.wPaymentMethod,
		 '' AS wPropertyName
	  FROM CRM.vipRpt.vwAdditionalExpense AS e
   )
SELECT
    eb.RowID,
    eb.wRefNo,
    eb.wBookingType,
    eb.wCancelDt,
    eb.wDebitDt,
    msc.wName AS wDebitCounterName,
    msc.wRollexCompNo AS wDebitCompNo,
    eb.wBookingStatus,
    eb.wReqAgentCodeIn,
    eb.wDebitAgentCodeIn,
    eb.wReqDepartment,
    ISNULL(rd.wCName, '') AS wReqDepartmentName,
    eb.wReqUserRid,
    ISNULL(ru.wCName, '') AS wReqUserName,
    eb.wDeptFollwedCd,
    ISNULL(fd.wCName, '') AS wFollowDepartmentName,
    eb.wStaffFollwedRid,
    ISNULL(fu.wCName, '') AS wFollowUserName,
    eb.wAsstBooker,
    ISNULL(bd.wCurrCode, '') AS wCurrCode,
    ISNULL(bd.wTotalAmt, 0) AS wTotalAmt,
    ISNULL(mlu.wTitle, '') AS wPaymentMethod,
    ISNULL(mec.wEventCode, '') AS wEventCode,
    ISNULL(bd.wPropertyName, '') AS wPropertyName,
    eet.RowID AS wRelateExpenseRid
FROM CRM.vipRpt.vwBooking AS eb
LEFT JOIN cteBookingDtl AS bd ON eb.RowID = bd.wBookingRid
LEFT JOIN dbo.eExpTran AS eet ON eet.wBookingRid = eb.RowID
LEFT JOIN CRM.vipRpt.vwMLookup AS mlu ON bd.wPaymentMethod = mlu.wCode
							 AND mlu.wType = 'PAYMENT_TYPE'
							 AND mlu.wLangCd = 'zh-TW'
LEFT JOIN CRM.vipRpt.vwEventCode AS mec ON mec.RowID = eb.wEventCodeRid
LEFT JOIN dbo.mUsr AS fu ON fu.RowID = eb.wStaffFollwedRid
LEFT JOIN dbo.mDepartment AS fd ON fd.wCode = eb.wDeptFollwedCd AND fd.wUserLineGrp = ''
LEFT JOIN dbo.mUsr AS ru ON ru.RowID = eb.wReqUserRid
LEFT JOIN dbo.mDepartment AS rd ON rd.wCode = eb.wReqDepartment AND rd.wUserLineGrp = ''
LEFT JOIN CRM.vipRpt.vwServiceCounter AS msc ON msc.RowID = eb.wDebitCounterRid
WHERE eb.wBookingType <> 'HOTEL';







GO
