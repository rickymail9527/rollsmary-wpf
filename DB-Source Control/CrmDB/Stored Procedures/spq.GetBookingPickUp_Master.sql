SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetBookingPickUp_Master]
    (
      @pBookingRid BIGINT = 0 ,
      @pTravelPackageRid BIGINT = 0 ,
      @pLangCd VARCHAR(10) = 'en-GB'
    )
AS
    BEGIN    
	-- SET NOCOUNT ON added to prevent extra result sets from    
	-- interfering with SELECT statements.    
        SET NOCOUNT ON;    
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
   
        SELECT  ps.[RowID] ,
                ps.[wBookingRid] ,
                eb.[wRefNo] ,
                eb.[wTravePkgRid] ,
                ps.[wTravelAgencyRid] ,
                mta.wName AS wAgencyName ,
                ps.[wOrderNo] ,
                ps.[wRelatedOrderNo] ,
                ps.[wDisplayName] ,
                ps.[wServiceType] ,
                ps.[wApplyDt] ,
                ps.[wDriverName] ,
                ps.[wDriverPhone] ,
                ps.[wCarNo] ,
                ps.[wCurrCode] ,
                ps.[wPaymentMethod] ,
                ps.[wExpenseAmt] ,
                ps.[wTotalAmt] ,
                ps.[wTotalCost] ,
                ps.[wUnitPrice] ,
                ps.[wAdditionalExp] ,
                ps.[wQuantity] ,
                ps.[wRemark] ,
                ps.[wUseBlackCard] ,
                ps.[wStatus] ,
                ps.[wBookingStatus] ,
                ps.[wReceiptNo] ,
                ps.[wDepartAirport] ,
                ps.[wDepartDt] ,
                ps.[wDestination] ,
                ps.[wFlightNo] ,
                ps.[wArrivalDt] ,
                ps.[wCrtBy] ,
                ps.[wCrtDt] ,
                ps.[wUpdBy] ,
                ps.[wUpdDt] ,
                ps.wSeqNo ,
                ps.[wUnqualifiedRid] ,
                '' AS wServiceTypeTitle ,
                CASE WHEN @pLangCd = 'en-gb' THEN usr.wName
                     ELSE usr.wCName
                END AS wUpdByCName ,
                CASE WHEN @pLangCd = 'en-gb' THEN crusr.wName
                     ELSE crusr.wCName
                END AS wCreatedByCName
        FROM    dbo.eBookingPickUpService ps
                INNER JOIN dbo.eBooking eb ON eb.RowID = ps.wBookingRid                                              
                LEFT JOIN dbo.mTravelAgency mta ON mta.RowID = ps.wTravelAgencyRid
				LEFT JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = ps.wUpdBy
                LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = ps.wCrtBy
        WHERE   ( @pBookingRid = 0
                  OR @pBookingRid IS NULL
                  OR @pBookingRid = ps.wBookingRid
                )
                AND ( @pTravelPackageRid = 0
                      OR @pTravelPackageRid IS NULL
                      OR @pTravelPackageRid = 0
                      OR @pTravelPackageRid = eb.wTravePkgRid
                    );   
    END; 
GO
