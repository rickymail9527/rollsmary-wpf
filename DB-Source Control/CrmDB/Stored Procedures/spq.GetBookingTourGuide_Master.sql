SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetBookingTourGuide_Master]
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

        SET @pLangCd = LOWER(ISNULL(@pLangCd, 'zh-tw'));
        SET @pBookingRid = ISNULL(@pBookingRid, 0);

	-- Insert statements for procedure here  
        SELECT  bt.RowID ,
                bt.wBookingRid ,
                eb.wRefNo ,
                bt.wRegion ,
                bt.wTravelAgencyRid ,
                mta.wName AS wAgencyName ,
                bt.wOrderNo ,
                bt.wStartDt ,
                bt.wEndtDt ,
                bt.wPaymentMethod ,
                bt.wPeriod ,
                bt.wReceiptNo ,
                bt.wExpenseAmt ,
                bt.wTotalAmt ,
                bt.wCost ,
                bt.wAdditionalExp ,
                bt.wCurrCode ,
                bt.wRemark ,
                bt.wStatus ,
                bt.wLang ,
                bt.wBookingStatus ,
                bt.wCrtBy ,
                bt.wCrtDt ,
                bt.wUpdBy ,
                bt.wUpdDt ,
                bt.wSeqNo ,
                bt.wUnqualifiedRid ,
                CASE WHEN @pLangCd = 'en-gb' THEN usr.wName
                     ELSE usr.wCName
                END AS wUpdByCName ,
                CASE WHEN @pLangCd = 'en-gb' THEN crusr.wName
                     ELSE crusr.wCName
                END AS wCreatedByCName ,
                bt.wIsUseBlackCard
        FROM    dbo.eBookingTourGuide bt
                INNER JOIN dbo.eBooking eb ON eb.RowID = bt.wBookingRid                                              
                LEFT JOIN dbo.mTravelAgency mta ON mta.RowID = bt.wTravelAgencyRid
                LEFT JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = bt.wUpdBy
                LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = bt.wCrtBy
        WHERE   ( @pBookingRid = 0
                  OR @pBookingRid IS NULL
                  OR @pBookingRid = bt.wBookingRid
                )
                AND ( @pTravelPackageRid IS NULL
                      OR @pTravelPackageRid = 0
                      OR @pTravelPackageRid = eb.wTravePkgRid
                    );
    END;  
GO
