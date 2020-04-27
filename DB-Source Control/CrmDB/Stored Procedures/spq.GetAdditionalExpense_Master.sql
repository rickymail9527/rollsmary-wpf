SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAdditionalExpense_Master]
    (
      @pBookingRid BIGINT ,
      @pLangCd VARCHAR(10)
    )
AS
    BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        
        SET @pBookingRid = ISNULL(@pBookingRid, 0);
        SET @pLangCd = LOWER(ISNULL(@pLangCd, 'en-gb'));

        SET NOCOUNT ON;
	
    -- Insert statements for procedure here

        SELECT
      --CASE WHEN b.wBookingType = 'HELI' THEN	'H' + CAST(h.wTicketId AS VARCHAR) WHEN b.wBookingType = 'AIRTICKET' THEN 'A' + CAST(a.wClientTicketId AS VARCHAR) WHEN b.wBookingType = 'ADDITIONALEXPENSES' THEN CAST(ae.RowID AS VARCHAR) END AS wBookingNo,
                CASE WHEN b.wBookingType = 'HELI'
                     THEN 'H' + CAST(h.wTicketId AS VARCHAR)
                     WHEN b.wBookingType = 'AIRTICKET'
                     THEN 'A' + CAST(a.RowID AS VARCHAR)
                     WHEN b.wBookingType = 'ADDITIONALEXPENSES'
                     THEN CAST(ae.RowID AS VARCHAR)
                END AS wBookingNo ,
                b.wDebitDt ,
                sc.wName AS wDebitServiceCounter ,
                b.wDebitCounterRid ,
                daAgent.wAgentCode_Display ,
                b.wDebitAgentCodeIn AS wDebitAccount ,
                CASE WHEN @pLangCd = 'en-gb' THEN dcAgent.wEName
                     ELSE dcAgent.wCName
                END AS wDebitClientName ,
                b.wDebitCustomerRid AS wDebitClient ,
			-- luphtc.wTitle AS PaymentMethodName,
                et.wName AS wExpenseTypeName ,
                est.wName AS wExpenseSubtypeName ,
			--luphts.wTitle AS wStatusName,
                CASE WHEN @pLangCd = 'en-gb' THEN usr.wName
                     ELSE usr.wCName
                END AS wUpdByCName ,
                CASE WHEN @pLangCd = 'en-gb' THEN crusr.wName
                     ELSE crusr.wCName
                END AS wCreatedByCName ,
                b.RowID AS bookingRowID ,
                b.wRefNo ,
                eb.wRefNo AS 'wParentRefNo' ,
                eb.wBookingType AS 'wParentBookingType' ,
                b.wBookingType ,
                ae.*
        FROM    dbo.eAdditionalExpense ae
                INNER JOIN dbo.eBooking b ON b.RowID = ae.wBookingRefRid
                                             AND ae.wStatus = 'A'
                LEFT JOIN dbo.eBooking eb ON eb.RowID = ae.wBookingRid
                                             AND ae.wStatus = 'A'
                LEFT JOIN dbo.eBookingHeli h ON h.wBookingRid = b.RowID
                                                AND h.wStatus = 'A'
                LEFT JOIN dbo.eBookingAirTicket a ON a.wBookingRid = b.RowID
                                                     AND a.wStatus = 'A'
                LEFT JOIN dbo.eBookingRestaurant RST ON RST.wBookingRid = b.RowID
                                                        AND RST.wStatus = 'A'
                INNER JOIN dbo.mServiceCounter sc ON sc.RowID = b.wDebitCounterRid
                LEFT JOIN [RollsMary].[dbo].[mAgent] daAgent ON daAgent.wAgentCodeIn = b.wDebitAgentCodeIn
                LEFT JOIN [RollsMary].[dbo].[mAgent] dcAgent ON dcAgent.wAgentCodeIn = b.wDebitCustomerRid
                LEFT JOIN dbo.mExpenseType et ON et.RowID = ae.wExpenseType
                LEFT JOIN dbo.mExpenseSubtype est ON est.RowID = ae.wExpenseSubtype
                LEFT JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = ae.wUpdBy
                LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = ae.wCrtBy
        WHERE   @pBookingRid <= 0
                OR @pBookingRid = ae.wBookingRefRid;
		
    END; 


	
GO
