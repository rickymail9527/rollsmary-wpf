SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetShowTicketBookingInfoByBookingId]
    (
      @pBookingRid BIGINT ,
      @pwLangCd VARCHAR(10) = 'en-gb' ,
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
                  AS ( SELECT DISTINCT
                                1 AS wSeqNo ,
                                stb.[RowID] ,
                                stb.[wBookingRid] ,
                                stb.[wShowRid] ,
                                stb.[wOrderNo] ,
                                eb.[wDebitDt] ,
                                stb.[wTravelAgencyRid] ,
                                stb.[wSupplier] ,
                                stb.[wShowDt] ,
                                stb.[wCurrCode] ,
                                stb.[wTotalAmt] ,
                                stb.[wExpenseAmt] ,
                                stb.[wTotalCost] ,
                                stb.[wPaymentMethod] ,
                                stb.[wReceiptNo] ,
                                stb.[wUseBlackCard] ,
                                stb.[wRemark] ,
                                stb.[wStatus] ,
                                stb.[wBookingStatus] ,
                                stb.[wCrtBy] ,
                                stb.[wCrtDt] ,
                                stb.[wUpdBy] ,
                                stb.[wUpdDt] ,
                                ms.wName AS showName ,
                                ms.wPerformanceDt AS showPerformaceDate ,
                                eb.[wReqDepartment] AS requestedDepartment ,
                                '' AS requestedServiceCounter ,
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
                                INNER JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = stb.wUpdBy
                                INNER JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = stb.wCrtBy
                                INNER JOIN dbo.mServiceCounter SC ON SC.RowID = eb.wDebitCounterRid
                                INNER JOIN [RollsMary].[dbo].[mAgent] daAgent ON daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn                                
                       WHERE    ( @pBookingRid = stb.wBookingRid )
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
