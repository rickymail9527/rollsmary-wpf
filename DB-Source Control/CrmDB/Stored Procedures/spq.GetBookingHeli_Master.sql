SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO





CREATE PROCEDURE [spq].[GetBookingHeli_Master]
    (
      @pBookingRefRid BIGINT = 0 ,
      @pLangCd VARCHAR(10)
    )
AS
    BEGIN
        SET NOCOUNT ON;
	
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        

        SET @pLangCd = LOWER(ISNULL(@pLangCd, 'zh-tw'));        
        SET @pBookingRefRid = ISNULL(@pBookingRefRid, 0);	
        SELECT  ebh.RowID ,
                ebh.wBookingRid ,
                ebh.wTicketId ,
                eb.wRefNo AS wTicketNo ,
                ebh.wOrderNo ,
                eb.wDebitDt ,
                ebh.wBookingLocation ,
                ebh.wUseBlackCardFlag ,
                wPaymentMethod ,
                wReceiptNo ,
                ebh.wRouteRid ,
                r.wRouteFrom + ' to ' + r.wRouteTo wRoute ,
                eb.wDebitAgentCodeIn wDebitAccount ,
                daAgent.wAgentCode_Display ,
                eb.wDebitCustomerRid wDebitClient ,
                '' AS wDebitClientName ,
                eb.wDebitCounterRid ,
                sc.wName AS wDebitServiceCounterName ,
                wDepartDt ,
                wUnitAmt ,
                wQuantity ,
                wExpAmt ,
                wTotalAmt ,
                wCost ,
                ebh.wHandlingFee ,
                ebh.wCurrCode ,
                ebh.wStatus ,
                ebh.wBookingStatus ,
                ebh.wUnqualifiedRid ,
                ebh.wAdditionalExp ,
                ebh.wRemark ,
                ebh.wSeqNo ,
                ebh.wIsCharteredFlight ,
                ebh.wCrtDt ,
                ebh.wCrtBy ,
                ebh.wUpdDt ,
                ebh.wUpdBy ,
                CASE WHEN @pLangCd = 'en-gb' THEN usr.wName
                     ELSE usr.wCName
                END AS wUpdByCName ,
                CASE WHEN @pLangCd = 'en-gb' THEN crusr.wName
                     ELSE crusr.wCName
                END AS wCreatedByCName ,
                ebh.wChangeOrderCount
        FROM    [dbo].eBookingHeli ebh
                INNER JOIN dbo.eBooking eb ON eb.RowID = ebh.wBookingRid
                INNER JOIN [RollsMary].[dbo].[mAgent] daAgent ON daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn
                INNER JOIN dbo.mServiceCounter sc ON sc.RowID = eb.wDebitCounterRid
                LEFT JOIN dbo.mRoute r ON r.RowID = ebh.wRouteRid
                LEFT JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = ebh.wUpdBy
                LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = ebh.wCrtBy
        WHERE   @pBookingRefRid <= 0
                OR @pBookingRefRid = ebh.wBookingRid;        

    END;

GO
