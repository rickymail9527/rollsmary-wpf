SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetBookingRestaurant_Master]
    (
      @pBookingStatus VARCHAR(5) ,
      @pLangCd VARCHAR(10) ,
      @pTravelPackageRid BIGINT ,
      @pTravelPackageStatus VARCHAR(3) ,
      @pBookingRid BIGINT
    )
AS
    BEGIN

        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        
        SET @pLangCd = LOWER(ISNULL(@pLangCd, 'en-GB'));
        SET @pTravelPackageRid = ISNULL(@pTravelPackageRid, 0);
        SET @pTravelPackageStatus = ISNULL(@pTravelPackageStatus, '');
        SET @pBookingRid = ISNULL(@pBookingRid, 0);
        SET NOCOUNT ON;  
   
        WITH    tResult
                  AS ( SELECT   erb.[RowID] ,
                                erb.[wBookingRid] ,
                                erb.[wRestaurantRid] ,
                                erb.[wNoOfPpl] ,
                                erb.[wBookingDt] ,
                                erb.[wDiningArea] ,
                                erb.[wRemark] ,
                                erb.[wCrtBy] ,
                                erb.[wCrtDt] ,
                                erb.[wUpdDt] ,
                                erb.[wUpdBy] ,
                                erb.wBookingStatus ,
                                erb.wUnqualifiedRid ,
                                eb.wDebitDt ,
                                eb.wRefNo ,
                                eb.wTravePkgRid ,
                                eb.wDebitCounterRid AS wDebitServiceCounter ,
                                eb.wReqDepartment AS wRequestedDepartment ,
                                eb.wReqCounterRid AS wRequestedServiceCounterid ,
                                eb.wDebitAgentCodeIn wDebitAccount ,
                                daAgent.wAgentCode_Display ,
                                eb.wDebitCustomerRid wDebitClient ,
                                CASE WHEN @pLangCd = 'en-gb'
                                     THEN dcAgent.wEName
                                     ELSE dcAgent.wCName
                                END AS wDebitClientName ,
                                eb.wDebitCounterRid ,
                                mrs.wName AS wRestName ,
                                sc.wName AS wDebitServiceCounterName ,
                                scr.wName AS requestedServiceCounter ,
                                CASE WHEN @pLangCd = 'en-gb' THEN usr.wName
                                     ELSE usr.wCName
                                END AS wUpdByCName ,
                                CASE WHEN @pLangCd = 'en-gb' THEN crusr.wName
                                     ELSE crusr.wCName
                                END AS wCreatedByCName ,
                                raAgent.wAgentCode_Display AS wRequestedAccount ,
                                erb.wReserveName ,
                                erb.wReservePhoneNo ,
                                erb.wIsMinCharge ,
                                erb.wMinCharge ,
                                erb.wAcceptBTM ,
                                erb.wAdditionalExp ,
                                erb.wTravelAgencyRid
                       FROM     ( SELECT    *
                                  FROM      dbo.eBookingRestaurant br
                                  WHERE     ( @pBookingRid < 1
                                              OR wBookingRid = @pBookingRid
                                            )                                            
                                ) erb
                                INNER JOIN dbo.eBooking eb ON eb.RowID = erb.wBookingRid
                                LEFT JOIN dbo.eBookingTravelPackage ebtp ON ebtp.RowID = eb.wTravePkgRid
                                INNER JOIN dbo.mServiceCounter sc ON sc.RowID = eb.wDebitCounterRid
                                LEFT JOIN dbo.mServiceCounter scr ON scr.RowID = eb.wReqCounterRid
                                INNER JOIN [RollsMary].[dbo].[mAgent] daAgent ON daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn
                                LEFT JOIN [RollsMary].[dbo].[mAgent] dcAgent ON dcAgent.wAgentCodeIn = eb.wDebitCustomerRid
                                LEFT JOIN [RollsMary].[dbo].[mAgent] raAgent ON raAgent.wAgentCodeIn = eb.wReqAgentCodeIn
                                LEFT JOIN dbo.[mRestaurant] mrs ON mrs.RowID = erb.wRestaurantRid
                                LEFT JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = erb.wUpdBy
                                LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = erb.wCrtBy
                       WHERE    ( @pBookingStatus = ''
                                  OR @pBookingStatus IS NULL
                                  OR @pBookingStatus = erb.wBookingStatus
                                )
                                AND ( @pTravelPackageRid = ''
                                      OR @pTravelPackageRid IS NULL
                                      OR @pTravelPackageRid = 0
                                      OR @pTravelPackageRid = ebtp.RowID
                                    )
                                AND ( @pTravelPackageStatus = ''
                                      OR @pTravelPackageStatus IS NULL
                                      OR @pTravelPackageStatus = ebtp.wBookingStatus
                                    )
                     ),
                tCount
                  AS ( SELECT   wRecordCount = COUNT(*)
                       FROM     tResult
                     )
            SELECT  tResult.* ,
                    wRecordCount
            FROM    tResult ,
                    tCount
            ORDER BY wUpdDt DESC;
  
    END;
GO
