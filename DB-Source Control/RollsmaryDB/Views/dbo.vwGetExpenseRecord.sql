SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW [dbo].[vwGetExpenseRecord]
AS WITH cteBookingDtl AS
   (
	  SELECT
		 e.wBookingRid,
		 e.wCurrCode,
		 e.wTotalAmt,
		 e.wPaymentMethod,
		 '' AS wPropertyName
	  FROM CRM.dbo.eBookingAirTicket AS e
	  UNION
	  SELECT
		 e.wBookingRid,
		 e.wCurrCode,
		 e.wTotalAmt,
		 e.wPaymentMethod,
		 '' AS wPropertyName
	  FROM CRM.dbo.eBookingCheckInService AS e
	  UNION
	  SELECT e.wBookingRid, e.wCurrCode, e.wTotalAmt, e.wPaymentMethod, '' AS wPropertyName FROM CRM.dbo.eBookingFerry AS e
	  UNION
	  SELECT e.wBookingRid, e.wCurrCode, e.wTotalAmt, e.wPaymentMethod, '' AS wPropertyName FROM CRM.dbo.eBookingHeli AS e
	  UNION
	  SELECT e.wBookingRid, e.wCurrCode, e.wTotalAmt, e.wPaymentMethod, '' AS wPropertyName FROM CRM.dbo.eBookingLeading AS e
	  UNION
	  SELECT
		 e.wBookingRid,
		 e.wCurrCode,
		 e.wTotalAmt,
		 e.wPaymentMethod,
		 '' AS wPropertyName
	  FROM CRM.dbo.eBookingPickUpService AS e
	  UNION
	  SELECT
		 e.wBookingRid,
		 e.wCurrCode,
		 e.wTotalAmt,
		 e.wPaymentMethod,
		 '' AS wPropertyName
	  FROM CRM.dbo.eBookingPrivatePlane AS e
	  UNION
	  SELECT
		 e.wBookingRid,
		 e.wCurrCode,
		 e.wTotalAmount AS wTotalAmt,
		 e.wPaymentMethod,
		 mh.wName AS wPropertyName
	  FROM CRM.dbo.eBookingRoom AS e
	  LEFT JOIN CRM.dbo.mHotel AS mh ON mh.RowID = e.wHotelRid
	  UNION
	  SELECT
		 e.wBookingRid,
		 e.wCurrCode,
		 0 AS wTotalAmt,
		 '' AS wPaymentMethod,
		 mr.wName AS wPropertyName
	  FROM CRM.dbo.eBookingRestaurant AS e
	  LEFT JOIN CRM.dbo.mRestaurant AS mr ON mr.RowID = e.wRestaurantRid
	  UNION
	  SELECT e.wBookingRid, e.wCurrCode, e.wTotalAmt, e.wPaymentMethod, '' AS wPropertyName FROM CRM.dbo.eBookingShow AS e
	  UNION
	  SELECT
		 e.wBookingRid,
		 e.wCurrCode,
		 e.wTotalAmt,
		 e.wPaymentMethod,
		 '' AS wPropertyName
	  FROM CRM.dbo.eBookingTourGuide AS e
	  UNION
	  SELECT
		 e.wBookingRid,
		 e.wCurrCode,
		 e.wTotalAmt,
		 e.wPaymentMethod,
		 '' AS wPropertyName
	  FROM CRM.dbo.eBookingTravelPackage AS e
	  UNION
	  SELECT e.wBookingRid, e.wCurrCode, e.wTotalAmt, e.wPaymentMethod, '' AS wPropertyName FROM CRM.dbo.eBookingVisa AS e
	  UNION
	  SELECT
		 e.wBookingRid,
		 e.wCurrCode,
		 e.wTotalAmount AS wTotalAmt,
		 e.wPaymentMethod,
		 mh.wName AS wPropertyName
	  FROM CRM.dbo.eHotelChange AS e
	  LEFT JOIN CRM.dbo.eBookingRoom AS ebr ON ebr.RowID = e.wRoomBookingRid
	  LEFT JOIN CRM.dbo.mHotel AS mh ON mh.RowID = ebr.wHotelRid
	  UNION
	  SELECT
		 e.wBookingRid,
		 e.wCurrcode,
		 e.wTotalAmt,
		 e.wPaymentMethod,
		 '' AS wPropertyName
	  FROM CRM.dbo.eAdditionalExpense AS e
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
FROM CRM.dbo.eBooking AS eb
LEFT JOIN cteBookingDtl AS bd ON eb.RowID = bd.wBookingRid
LEFT JOIN dbo.eExpTran AS eet ON eet.wBookingRid = eb.RowID
LEFT JOIN CRM.dbo.mLookUp AS mlu ON bd.wPaymentMethod = mlu.wCode
							 AND mlu.wType = 'PAYMENT_TYPE'
							 AND mlu.wLangCd = 'zh-TW'
LEFT JOIN CRM.dbo.mEventCode AS mec ON mec.RowID = eb.wEventCodeRid
LEFT JOIN dbo.mUsr AS fu ON fu.RowID = eb.wStaffFollwedRid
LEFT JOIN dbo.mDepartment AS fd ON fd.wCode = eb.wDeptFollwedCd
LEFT JOIN dbo.mUsr AS ru ON ru.RowID = eb.wReqUserRid
LEFT JOIN dbo.mDepartment AS rd ON rd.wCode = eb.wReqDepartment
LEFT JOIN CRM.dbo.mServiceCounter AS msc ON msc.RowID = eb.wDebitCounterRid
WHERE eb.wBookingType <> 'HOTEL';




GO
