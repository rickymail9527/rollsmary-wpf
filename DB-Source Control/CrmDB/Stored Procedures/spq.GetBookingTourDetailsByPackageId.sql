SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetBookingTourDetailsByPackageId]
    (
      @pwStatus CHAR(1) = NULL ,
      @pBookingStatus VARCHAR(5) = NULL ,
      @pwPackageId BIGINT ,
      @pwTravelPackageStatus VARCHAR(3) ,
      @pwLangCd VARCHAR(10) = 'en-GB' ,
      @pPageSize INT = 999 ,
      @pPageNum INT = 1 ,
      @pwBookingRefRid BIGINT = 0  
    )
AS
    BEGIN  
	-- SET NOCOUNT ON added to prevent extra result sets from  
	-- interfering with SELECT statements.  
        SET NOCOUNT ON;  
   
	-- Insert statements for procedure here  
        WITH    tResult
                  AS ( SELECT   ROW_NUMBER() OVER ( ORDER BY bt.RowID ) AS wSeqNo ,
                                bt.[RowID] ,
                                bt.[wBookingRid] ,
                                eb.[wRefNo] ,
                                bt.[wRegion] ,
                                bt.[wTravelAgencyRid] ,
                                mta.wName AS wAgencyName ,
                                bt.[wOrderNo] ,
                                eb.[wDebitDt] ,
                                bt.[wStartDt] ,
                                bt.[wEndtDt] ,
                                bt.[wPaymentMethod] ,
                                bt.[wReceiptNo] ,
                                bt.[wExpenseAmt] ,
                                bt.[wTotalAmt] ,
                                bt.[wCurrCode] ,
                                bt.[wRemark] ,
                                bt.[wStatus] ,
                                bt.[wLang] ,
                                luplang.wTitle AS wLanguageTitle ,
                                lups.wTitle wBookingTourStatusTitle ,
                                bt.[wBookingStatus] ,
                                bt.[wCrtBy] ,
                                bt.[wCrtDt] ,
                                bt.[wUpdBy] ,
                                bt.[wUpdDt] ,
                                lupd.wTitle AS requestedDepartment ,
                                eb.wReqCounterRid AS requestedServiceCounterid ,
                                eb.wDebitAgentCodeIn ,
                                eb.wTravePkgRid ,
                                scr.wName AS requestedServiceCounter ,
                                CASE WHEN @pwLangCd = 'en-gb'
                                     THEN daAgent.wEName
                                     ELSE daAgent.wCName
                                END AS wDebitAccountName ,
                                '' AS wDebitClientName ,
                                sc.wName AS wDebitServiceCounterName ,
                                CASE WHEN @pwLangCd = 'en-gb' THEN usr.wName
                                     ELSE usr.wCName
                                END AS wUpdByCName ,
                                CASE WHEN @pwLangCd = 'en-gb' THEN crusr.wName
                                     ELSE crusr.wCName
                                END AS wCreatedByCName ,
                                bt.wIsUseBlackCard
                       FROM     dbo.eBookingTourGuide bt
                                INNER JOIN dbo.eBooking eb ON eb.RowID = bt.wBookingRid
                                                              --AND bt.wStatus = 'A'
                                INNER JOIN [RollsMary].[dbo].[mAgent] daAgent ON daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn
                                INNER JOIN eBookingTravelPackage ebtp ON ebtp.RowID = eb.wTravePkgRid
                                INNER JOIN dbo.mServiceCounter sc ON sc.RowID = eb.wDebitCounterRid
                                LEFT JOIN dbo.mServiceCounter scr ON scr.RowID = eb.wReqCounterRid
                                INNER JOIN dbo.mLookUp lups ON lups.wCode = bt.wBookingStatus
                                                              AND lups.wLangCd = @pwLangCd
                                                              AND lups.wType = 'TOUR_GUIDE_STATUS'
                                INNER JOIN dbo.mLookUp lupd ON lupd.wCode = eb.wReqDepartment
                                                              AND lupd.wLangCd = @pwLangCd
                                                              AND lupd.wType = 'DEPARTMENT'
                                LEFT JOIN dbo.mTravelAgency mta ON mta.RowID = bt.wTravelAgencyRid
                                LEFT JOIN dbo.mLookUp luplang ON luplang.wCode = bt.wLang
                                                              AND luplang.wLangCd = @pwLangCd
                                                              AND luplang.wType = 'SPEAK_LANG'
                                LEFT JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = bt.wUpdBy
                                LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = bt.wCrtBy
                       WHERE    ( @pBookingStatus = ''
                                  OR @pBookingStatus IS NULL
                                  OR @pBookingStatus = bt.wBookingStatus
                                )
                                AND ( @pwBookingRefRid = ''
                                      OR @pwBookingRefRid IS NULL
                                      OR @pwBookingRefRid = bt.wBookingRid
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
