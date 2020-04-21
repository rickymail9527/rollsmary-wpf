SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetFerryDetailsByPackageId]
    (
      @pwFerryStatus VARCHAR(3) ,
      @pwPackageId BIGINT ,
      @pwTravelPackageStatus VARCHAR(3) ,
      @pPageSize INT = 999 ,
      @pPageNum INT = 1 ,
      @pwLangCd VARCHAR(10) = 'en-GB'
    )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;
	
    -- Insert statements for procedure here
        WITH    tResult
                  AS ( SELECT   ebf.RowID ,
                                ebf.wBookingRid ,
                                ebf.wClassCd ,
                                ebf.wTicketType ,
                                ebf.wPaymentMethod ,
                                ebf.wRouteRid ,
                                r.wRouteFrom + ' to ' + r.wRouteTo wRoute ,
                                ebf.wDepartDt ,
                                ebf.wCurrCode ,
                                ebf.wExpAmt ,
                                ebf.wQuantity ,
                                ebf.wTotalAmt ,
                                ebf.wCost ,
                                ebf.wRemark ,
                                ebf.wCrtDt ,
                                ebf.wCrtBy ,
                                ebf.wUpdDt ,
                                ebf.wUpdBy ,
                                ebf.wOrderNo ,
                                ebf.wReceiptNo ,
                                ebf.wUnitAmt ,
                                ebf.wSeqNo ,
                                ebf.wUseBlackCard ,
                                'F' + CAST(ebf.wTicketId AS VARCHAR(20)) AS TicketId ,
                                ebf.wTicketId ,
                                ebf.wBookingStatus ,
                                eb.wDebitDt ,
                                eb.wRefNo ,
                                eb.wDebitCounterRid wDebitServiceCounter ,
                                SC.wName AS wDebitServiceCounterName ,
                                eb.wDebitAgentCodeIn wDebitAccount ,
                                CASE WHEN @pwLangCd = 'en-gb'
                                     THEN daAgent.wEName
                                     ELSE daAgent.wCName
                                END AS wDebitAccountName ,
                                eb.wDebitCustomerRid wDebitClient ,
                                '' AS wDebitClientName ,
                                eb.wTravePkgRid ,
                                CASE WHEN @pwLangCd = 'en-gb' THEN usr.wName
                                     ELSE usr.wCName
                                END AS wUpdByCName ,
                                CASE WHEN @pwLangCd = 'en-gb' THEN crusr.wName
                                     ELSE crusr.wCName
                                END AS wCreatedByCName
                       FROM     eBookingFerry ebf
                                INNER JOIN eBooking eb ON eb.RowID = ebf.wBookingRid
                                                          AND ebf.wStatus = 'A'
                                INNER JOIN eBookingTravelPackage ebtp ON ebtp.RowID = eb.wTravePkgRid
                                INNER JOIN dbo.mServiceCounter SC ON SC.RowID = eb.wDebitCounterRid
                                LEFT JOIN dbo.mRoute r ON r.RowID = ebf.wRouteRid
                                LEFT JOIN [RollsMary].[dbo].[mAgent] daAgent ON daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn                                
                                LEFT JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = ebf.wUpdBy
                                LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = ebf.wCrtBy
                       WHERE    ( @pwFerryStatus = ''
                                  OR @pwFerryStatus IS NULL
                                  OR @pwFerryStatus = ebf.wBookingStatus
                                )
                                AND ( @pwPackageId = ''
                                      OR @pwPackageId IS NULL
                                      OR @pwPackageId = 0
                                      OR @pwPackageId = eb.wTravePkgRid
                                    )
                                AND ( @pwTravelPackageStatus = ''
                                      OR @pwTravelPackageStatus IS NULL
                                      OR @pwTravelPackageStatus = ebtp.wBookingStatus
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
            ORDER BY wUpdDt DESC
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
		   FETCH NEXT @pPageSize ROWS ONLY;
    END;

GO
