SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetBookingFerry_Master]
    (
      @pBookingRefRid BIGINT ,
      @pLangCd VARCHAR(10)
    )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;

        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        

        SET @pLangCd = LOWER(ISNULL(@pLangCd, ''));
        SET @pBookingRefRid = ISNULL(@pBookingRefRid, 0);

    -- Insert statements for procedure here
        SELECT  ebf.RowID ,
                eb.wDebitDt ,
                ebf.wBookingRid ,
                eb.wRefNo ,
                eb.wDebitCounterRid wDebitServiceCounter ,
                sc.wName AS wDebitServiceCounterName ,
                eb.wDebitAgentCodeIn wDebitAccount ,
                eb.wDepositAmt ,
                daAgent.wAgentCode_Display ,
                eb.wDebitCustomerRid wDebitClient ,
                '' AS wDebitClientName ,
                ebf.wPaymentMethod ,
                ebf.wTotalAmt ,
                ebf.wRouteRid ,
                ebf.wDepartDt ,
                ebf.wQuantity ,
                ebf.wClassCd ,
                ebf.wTicketType ,
                ebf.wCurrCode ,
                ebf.wOrderNo ,
                ebf.wReceiptNo ,
                ebf.wUnitAmt ,
                ebf.wSeqNo ,
                ebf.wExpAmt ,
                ebf.wCost ,
                ebf.wRemark ,
                ebf.wStatus ,
                ebf.wBookingStatus ,
                ebf.wUnqualifiedRid ,
                ebf.wUseBlackCard ,
                ebf.wWaived ,
                ebf.wCrtDt ,
                ebf.wCrtBy ,
                ebf.wUpdDt ,
                ebf.wUpdBy ,
                ebf.wTravelAgencyRid ,
                CASE WHEN @pLangCd = 'en-gb' THEN usr.wName
                     ELSE usr.wCName
                END AS wUpdByCName ,
                CASE WHEN @pLangCd = 'en-gb' THEN crusr.wName
                     ELSE crusr.wCName
                END AS wCreatedByCName ,
                CASE WHEN r.wIsTwoWay = 'Y'
                     THEN r.wRouteFrom + '<->' + r.wRouteTo
                     ELSE r.wRouteFrom + '->' + r.wRouteTo
                END AS wRoute ,
                wTicketId
        FROM    [CRM].[dbo].eBookingFerry ebf
                INNER JOIN dbo.eBooking eb ON eb.RowID = ebf.wBookingRid
                INNER JOIN RollsMary.dbo.mAgent daAgent ON daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn
                INNER JOIN dbo.mServiceCounter sc ON sc.RowID = eb.wDebitCounterRid
                LEFT JOIN dbo.mRoute r ON r.RowID = ebf.wRouteRid
                LEFT JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = ebf.wUpdBy
                LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = ebf.wCrtBy
        WHERE   ( @pBookingRefRid <= 0
                  OR @pBookingRefRid = ebf.wBookingRid
                );
    END;
GO
