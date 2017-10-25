CREATE PROCEDURE [spq].[GetBookingVisa]
    (
      @pBookingStatus VARCHAR(5) ,
      @pLangCd VARCHAR(10) ,
      @pBookingRid BIGINT ,
      @pTravelPackageRid BIGINT ,
      @pTravelPackageStatus VARCHAR(3)
    )
AS
    BEGIN 
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        
        SET @pLangCd = LOWER(ISNULL(@pLangCd, 'en-gb'));      
        SET @pTravelPackageRid = ISNULL(@pTravelPackageRid, 0);
        SET @pTravelPackageStatus = ISNULL(@pTravelPackageStatus, '');
        SET @pBookingRid = ISNULL(@pBookingRid, 0);                       
        SET NOCOUNT ON;
		       
        WITH    tResult
                  AS ( SELECT DISTINCT
                                ebv.RowId ,
                                eb.wRefNo ,
                                eb.wTravePkgRid ,
                                ebv.wBookingRid ,
                                ebv.wOrderNo ,
                                ebv.wUseBlackCard ,
                                ebv.wApplyDt ,
                                ebv.wPlaceOfIssue ,
                                mta.wName AS wAgencyName ,
                                ebv.wCurrCode ,
                                ebv.wPaymentMethod AS wPaymentMethodCode ,
                                ebv.wExpAmt ,
                                ISNULL(PSDAMT.wAmount, 0) AS wTotalAmt ,
                                ISNULL(PSDAMT.wCost, 0) AS wCost ,
                                ebv.wBookingStatus AS wStatusCode ,
                                ebv.wUnqualifiedRid ,
                                ebv.wStatus ,
                                ebv.wCrtBy ,
                                ebv.wCrtDt ,
                                ebv.wUpdBy ,
                                ebv.wUpdDt ,
                                ebv.wTravelAgencyRid ,
                                ebv.wQuantity ,
                                ebv.wAdditionalExp ,
                                ebv.wRemark ,
                                ebv.wReceiptNo ,
                                eb.wDebitAgentCodeIn AS wDebitAccount ,
                                eb.wDebitDt ,
                                eb.wDebitCounterRid AS wDebitServiceCounter ,
                                SC.wName AS wDebitServiceCounterName ,
                                daAgent.wAgentCode_Display ,
                                '' AS wDebitClientName ,
                                eb.wReqDepartment ,
                                eb.wReqCounterRid AS wServiceCounter ,
                                ebv.wBookingStatus ,
                                ebv.wPaymentMethod ,
                                CASE WHEN @pLangCd = 'en-gb' THEN usr.wName
                                     ELSE usr.wCName
                                END AS wUpdByCName ,
                                CASE WHEN @pLangCd = 'en-gb' THEN crusr.wName
                                     ELSE crusr.wCName
                                END AS wCreatedByCName,
								ISNULL(gt.wReasonCd,'') AS wReasonCd, 
								ISNULL(gt.wIsReceived, 'N') AS wIsReceived
                       FROM     [CRM].[dbo].eBookingVisa ebv
                                INNER JOIN dbo.eBooking eb ON eb.RowID = ebv.wBookingRid
                                INNER JOIN [RollsMary].[dbo].[mAgent] daAgent ON daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn
                                LEFT JOIN dbo.eBookingTravelPackage ebtp ON ebtp.RowID = eb.wTravePkgRid
                                INNER JOIN dbo.mServiceCounter SC ON SC.RowID = eb.wDebitCounterRid
                                LEFT JOIN dbo.mTravelAgency mta ON mta.RowID = ebv.wTravelAgencyRid
                                LEFT JOIN dbo.ePassengerDetails epd ON epd.wBookingRid = ebv.wBookingRid
                                LEFT JOIN ( SELECT  wBookingRid ,
                                                    SUM(wAmount) AS wAmount ,
                                                    SUM(wCost) AS wCost
                                            FROM    dbo.ePassengerDetails (NOLOCK)
                                            WHERE   wStatus = 'A'
                                                    AND wPassengerBookingStatus IN ( 'P', 'C', 'RF' )
                                            GROUP BY wBookingRid
                                          ) PSDAMT ON PSDAMT.wBookingRid = ebv.wBookingRid
                                LEFT JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = ebv.wUpdBy
                                LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = ebv.wCrtBy
								LEFT JOIN dbo.eGift gt ON gt.wRefBookingRid = ebv.wBookingRid
                       WHERE    ( @pBookingStatus = ''
                                  OR @pBookingStatus IS NULL
                                  OR @pBookingStatus = ebv.wBookingStatus
                                )
                                AND ( @pBookingRid <= 0
                                      OR @pBookingRid = ebv.wBookingRid
                                    )
                                AND ( @pTravelPackageRid <= 0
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