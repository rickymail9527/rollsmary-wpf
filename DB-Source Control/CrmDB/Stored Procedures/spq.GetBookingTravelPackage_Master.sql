SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetBookingTravelPackage_Master]
    (
      @pBookingId BIGINT ,
      @pLangCd VARCHAR(10)
    )
AS
    BEGIN
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        
        SET @pBookingId = ISNULL(@pBookingId, 0);
        SET @pLangCd = LOWER(ISNULL(@pLangCd, 'en-gb'));

        SET NOCOUNT ON;
	
        SELECT  ebtp.RowID ,
                ebtp.wBookingRid ,
                ebtp.wStartDt ,
                ebtp.wEndDt ,
                ebtp.wDeptCd ,
                ebtp.wDestCd ,
                ebtp.wPkgTypeCd ,
                ebtp.wPaymentMethod ,
                ebtp.wCurrCode ,
                ebtp.wExpAmt ,
                ebtp.wTotalAmt ,
                ebtp.wTotalCost ,
                ebtp.wRemark ,
                ebtp.wBookingStatus ,
                ebtp.wUnqualifiedRid ,
                ebtp.wTravelAgencyRid ,
                ebtp.wReceiptNo ,
                ebtp.wSeqNo ,
                ebtp.wCrtDt ,
                ebtp.wCrtBy ,
                ebtp.wUpdDt ,
                ebtp.wUpdBy ,
                CASE WHEN @pLangCd = 'en-gb' THEN usr.wName
                     ELSE usr.wCName
                END AS wUpdByCName ,
                CASE WHEN @pLangCd = 'en-gb' THEN crusr.wName
                     ELSE crusr.wCName
                END AS wCreatedByCName ,
                eb.wRefNo ,
                eb.wBookingType ,
                eb.RowID AS bookingRowID ,
                eb.wDebitCounterRid wDebitServiceCounter ,
                sc.wName AS wDebitServiceCounterName ,
                eb.wDebitAgentCodeIn wDebitAccount ,
                CASE WHEN @pLangCd = 'en-gb' THEN daAgent.wEName
                     ELSE daAgent.wCName
                END AS wDebitAccountName ,
                eb.wDebitCustomerRid wDebitClient ,
                '' AS wDebitClientName ,
                ebtp.wStatus
        FROM    dbo.eBookingTravelPackage ebtp
                INNER JOIN dbo.eBooking eb ON eb.RowID = ebtp.wBookingRid
                INNER JOIN [RollsMary].[dbo].[mAgent] daAgent ON daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn
                INNER JOIN dbo.mServiceCounter sc ON sc.RowID = eb.wDebitCounterRid
                LEFT JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = ebtp.wUpdBy
                LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = ebtp.wCrtBy
        WHERE   ( @pBookingId <= 0
                  OR @pBookingId = ebtp.wBookingRid
                );
    END; 
GO
