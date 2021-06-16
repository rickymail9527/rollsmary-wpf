SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetShowTicketBookingDetailsByPkgId]
    (
      @pBookingStatus VARCHAR(3) ,
      @pwPackageId BIGINT ,
      @pwTravelPackageStatus VARCHAR(3) ,
      @pwLangCd VARCHAR(10) = 'en-GB' ,
      @pPageSize INT = 999 ,
      @pPageNum INT = 1  
    )
AS
    BEGIN  
 -- SET NOCOUNT ON added to prevent extra result sets from  
 -- interfering with SELECT statements.  
        SET NOCOUNT ON;  
   
    -- Insert statements for procedure here  
        WITH    tResult
                  AS ( SELECT   ROW_NUMBER() OVER ( ORDER BY stb.RowID ) AS wSeqNo ,
                                stb.[RowID] ,
                                stb.[wBookingRid] ,
                                eb.[wRefNo] ,
                                eb.wTravePkgRid ,
                                stb.[wShowRid] ,
                                stb.[wOrderNo] ,
                                eb.[wDebitDt] ,
                                stb.[wTravelAgencyRid] ,
                                stb.[wSupplier] ,
                                stb.[wShowDt] ,
                                stb.[wCurrCode] ,
                                stb.[wTotalQuantity] ,
                                stb.[wTotalAmt] ,
                                stb.[wExpenseAmt] ,
                                stb.[wTotalCost] ,
                                stb.[wPaymentMethod] ,
                                stb.[wReceiptNo] ,
                                stb.[wUseBlackCard] ,
                                stb.[wRemark] ,
                                stb.[wStatus] ,
                                lups.wTitle wBookingShowStatusTitle ,
                                stb.[wBookingStatus] ,
                                stb.[wCrtBy] ,
                                stb.[wCrtDt] ,
                                stb.[wUpdBy] ,
                                stb.[wUpdDt] ,
                                stb.wHaveTicket ,
                                stb.wScalpedTicket ,
                                stb.wGetTicketTime ,
                                stb.wOtherName ,
                                ms.wName AS showName ,
                                ms.wIsFullDay AS wIsShowFullDay ,
                                ms.wPerformanceDt AS showPerformaceDate ,
                                eb.wDebitAgentCodeIn wDebitAccount ,
                                lupd.wTitle AS requestedDepartment ,
                                eb.wReqCounterRid AS requestedServiceCounterid ,
                                MSC.wName AS requestedServiceCounter ,
                                CASE WHEN @pwLangCd = 'en-gb'
                                     THEN daAgent.wEName
                                     ELSE daAgent.wCName
                                END AS wDebitAccountName ,
                                '' AS wDebitClientName ,
                                SC.wName AS wDebitServiceCounterName ,
                                CASE WHEN @pwLangCd = 'en-gb' THEN usr.wName
                                     ELSE usr.wCName
                                END AS wUpdByCName ,
                                CASE WHEN @pwLangCd = 'en-gb' THEN crusr.wName
                                     ELSE crusr.wCName
                                END AS wCreatedByCName
                       FROM     dbo.eBookingShow stb
                                INNER JOIN dbo.mShow ms ON ms.RowID = stb.wShowRid
                                                           AND stb.wStatus = 'A'
                                INNER JOIN dbo.eBooking eb ON eb.RowID = stb.wBookingRid
                                INNER JOIN eBookingTravelPackage ebtp ON ebtp.RowID = eb.wTravePkgRid
                                INNER JOIN dbo.mServiceCounter SC ON SC.RowID = eb.wDebitCounterRid
                                LEFT JOIN dbo.mServiceCounter MSC ON MSC.RowID = eb.wReqCounterRid
                                INNER JOIN dbo.mLookUp lups ON lups.wCode = stb.wBookingStatus
                                                              AND lups.wLangCd = @pwLangCd
                                                              AND lups.wType = 'PERFORMANCE_TICKET_STATUS'
                                INNER JOIN dbo.mLookUp lupd ON lupd.wCode = eb.wReqDepartment
                                                              AND lupd.wLangCd = @pwLangCd
                                                              AND lupd.wType = 'DEPARTMENT'
                                INNER JOIN [RollsMary].[dbo].[mAgent] daAgent ON daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn                                
                                LEFT JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = stb.wUpdBy
                                LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = stb.wCrtBy
                       WHERE    ( @pBookingStatus = ''
                                  OR @pBookingStatus IS NULL
                                  OR @pBookingStatus = stb.wBookingStatus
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
