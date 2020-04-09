SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [cel].[GetGroupExpenseSummaryByDateAndRegion] (
     @pDate DATE ,
     @pRegion VARCHAR(20)
    )
AS
BEGIN
    DECLARE @m_sCheckInDate DATE = @pDate;
    DECLARE @m_sRegionCode VARCHAR(20) = @pRegion;
    DECLARE @m_iGroupNoOfRoom INT = 0;
    DECLARE @m_iLocationNoOfRoom INT = 0;
    DECLARE @m_iLocationNoOfExpense INT = 0;
    DECLARE @m_nLocationTotalExpenseAmount NUMERIC(22, 2);

    SELECT @m_iGroupNoOfRoom = COUNT(1)
        FROM CRM.dbo.eHotelCheckIn a WITH (NOLOCK)
            INNER JOIN CRM.dbo.eBookingRoom b WITH (NOLOCK) ON a.wRoomBookingRid = b.RowID
            INNER JOIN CRM.dbo.eBooking c WITH (NOLOCK) ON b.wBookingRid = c.RowID
        WHERE a.wBookingDate = @m_sCheckInDate
            AND a.wStatus = 'A'
            AND b.wPaymentMethod <> 'OS' -- 唔包海外點
            AND b.wBookingStatus IN ( 'C', 'CI', 'CO' ) /*C = Completed, CI = Check In, CO = Check Out*/
            AND c.wDebitAgentCodeIn <> '9500026289';

    SELECT @m_iLocationNoOfRoom = COUNT(1)
        FROM CRM.dbo.eHotelCheckIn a WITH (NOLOCK)
            INNER JOIN CRM.dbo.eBookingRoom b WITH (NOLOCK) ON a.wRoomBookingRid = b.RowID
            INNER JOIN CRM.dbo.eBooking c WITH (NOLOCK) ON b.wBookingRid = c.RowID
            INNER JOIN CRM.dbo.mHotel d WITH (NOLOCK) ON b.wHotelRid = d.RowID
        WHERE a.wBookingDate = @m_sCheckInDate
            AND a.wStatus = 'A'
            AND b.wPaymentMethod <> 'OS' -- 唔包海外點
            AND b.wBookingStatus IN ( 'C', 'CI', 'CO' ) /*C = Completed, CI = Check In, CO = Check Out*/
            AND c.wDebitAgentCodeIn <> '9500026289'
            AND d.wRegion = @m_sRegionCode;

	/*step 1 - exclude Additional Expenses*/
    SELECT @m_iLocationNoOfExpense = COUNT(*), @m_nLocationTotalExpenseAmount = ISNULL(SUM(a.wAmountActual_CRM), 0)
        FROM RollsMary.dbo.eExpTran a WITH (NOLOCK)
            INNER JOIN CRM.dbo.eBooking b WITH (NOLOCK) ON a.wReferId = CONVERT(VARCHAR(20), b.RowID)
            INNER JOIN CRM.dbo.mServiceCounter c WITH (NOLOCK) ON b.wDebitCounterRid = c.RowID
        WHERE a.wDate = @m_sCheckInDate
            AND a.wExpGroup IN ( 'CRM', 'RCRM' ) /*Rollsmary CRM code*/
            AND c.wRegion = @m_sRegionCode
            AND b.wBookingType NOT IN ( 'ADDITIONALEXPENSES' )
            AND ISNULL(b.wCancelReasonCd, '') NOT IN ( '01' ) /*01 = 員工入數出錯*/
            AND a.wIsDeposit = 'N' /*not include 按金*/
            AND a.wDeductType NOT IN ( 'RC0', 'TP', 'OS' ); /*RC0 = 公司送房 (0消費), TP = 旅遊套票, OS = 海外點*/

	/*step 2 - Additional Expenses*/
    SELECT @m_iLocationNoOfExpense = @m_iLocationNoOfExpense + COUNT(*),
            @m_nLocationTotalExpenseAmount = @m_nLocationTotalExpenseAmount + ISNULL(SUM(a.wAmountActual_CRM), 0)
        FROM RollsMary.dbo.eExpTran a WITH (NOLOCK)
            INNER JOIN CRM.dbo.eBooking b WITH (NOLOCK) ON a.wReferId = CONVERT(VARCHAR(20), b.RowID)
            INNER JOIN CRM.dbo.mServiceCounter c WITH (NOLOCK) ON b.wDebitCounterRid = c.RowID
            INNER JOIN CRM.dbo.eAdditionalExpense d WITH (NOLOCK) ON b.RowID = d.wBookingRid
            INNER JOIN CRM.dbo.mExpenseType e WITH (NOLOCK) ON d.wExpenseType = e.RowID
            LEFT JOIN CRM.dbo.mExpenseSubtype f WITH (NOLOCK) ON d.wExpenseSubtype = f.RowID
        WHERE a.wDate = @m_sCheckInDate
            AND a.wExpGroup IN ( 'CRM', 'RCRM' ) /*Rollsmary CRM code*/
            AND c.wRegion = @m_sRegionCode
            AND b.wBookingType = 'ADDITIONALEXPENSES'
            AND ISNULL(b.wCancelReasonCd, '') NOT IN ( '01' ) /*01 = 員工入數出錯*/
            AND a.wIsDeposit = 'N' /*not include 按金*/
            AND a.wDeductType NOT IN ( 'RC0', 'TP', 'OS' ) /*RC0 = 公司送房 (0消費), TP = 旅遊套票, OS = 海外點*/
            AND e.wName NOT IN ( N'找消費', N'搬消費' )
            AND ISNULL(e.wName, '') NOT IN ( N'員工餐', N'猶太珠寶員工餐', N'找消費', N'搬消費', N'餘額' );

	/*step 3 - Limo records*/
    IF @m_sRegionCode = 'MFM'
    BEGIN
        SELECT @m_iLocationNoOfExpense = @m_iLocationNoOfExpense + COUNT(*),
                @m_nLocationTotalExpenseAmount = @m_nLocationTotalExpenseAmount + ISNULL(SUM(refAmount), 0)
            FROM LSLimo.limoDb.limo.[Order] a WITH (NOLOCK)
                INNER JOIN LSLimo.limoDb.limo.OrderTran b WITH (NOLOCK) ON a.orderId = b.limoSysId
            WHERE a.[status] = 'COMPLETED'
                AND b.expDatetime BETWEEN CONCAT(@m_sCheckInDate, ' 00:00:00.000')
                                  AND     CONCAT(@m_sCheckInDate, ' 23:59:59.999')
                AND a.domainCd IN ( 'BDMACAU', 'CSDEPT', 'MACAU', 'MDMACAU' );
    END;
    ELSE
        IF @m_sRegionCode = 'MNL'
        BEGIN
            SELECT @m_iLocationNoOfExpense = @m_iLocationNoOfExpense + COUNT(*),
                    @m_nLocationTotalExpenseAmount = @m_nLocationTotalExpenseAmount + ISNULL(SUM(refAmount), 0)
                FROM LSLimo.limoDb.limo.[Order] a WITH (NOLOCK)
                    INNER JOIN LSLimo.limoDb.limo.OrderTran b WITH (NOLOCK) ON a.orderId = b.limoSysId
                WHERE a.[status] = 'COMPLETED'
                    AND b.expDatetime BETWEEN CONCAT(@m_sCheckInDate, ' 00:00:00.000')
                                      AND     CONCAT(@m_sCheckInDate, ' 23:59:59.999')
                    AND a.domainCd IN ( 'MANILA' );
        END;

    SELECT @m_iGroupNoOfRoom AS groupNoOfRoom, @m_iLocationNoOfRoom AS locationNoOfRoom, @m_iLocationNoOfExpense AS locationNoOfExpense,
            @m_nLocationTotalExpenseAmount AS locationTotalExpenseAmount;

END;
GO
GRANT EXECUTE ON  [cel].[GetGroupExpenseSummaryByDateAndRegion] TO [ITUserSU]
GO
GRANT ALTER ON  [cel].[GetGroupExpenseSummaryByDateAndRegion] TO [ITUserSU]
GO
GRANT CONTROL ON  [cel].[GetGroupExpenseSummaryByDateAndRegion] TO [ITUserSU]
GO
GRANT TAKE OWNERSHIP ON  [cel].[GetGroupExpenseSummaryByDateAndRegion] TO [ITUserSU]
GO
GRANT VIEW DEFINITION ON  [cel].[GetGroupExpenseSummaryByDateAndRegion] TO [ITUserSU]
GO
