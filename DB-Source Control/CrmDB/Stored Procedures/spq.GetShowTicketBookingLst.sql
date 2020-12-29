SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*預訂編號 (default null)
(表演)日期/時間 開始 (default 今天, not allow null)
(表演)日期/時間 結束 (default 今天, not allow null)
到票 (default NO) 未取得相關門票
取票地點 (default by login user, allow multiple choice)
已取票 (default 未取)
扣數戶口 (default null)
扣數櫃台 (default null)
要求部門 (default null)
跟進部門 (default null)
狀態原因 (default 完成)
*/
CREATE PROCEDURE [spq].[GetShowTicketBookingLst]
    (
      @pOrderNo VARCHAR(30) ,
      @pFromDt DATETIME2 ,
      @pToDt DATETIME2 ,
      @pTicketReady CHAR(1) ,
      @pTicketCollectionPointRid BIGINT ,
      @pIsCollected CHAR(1) ,
      @pDebitAgentCodeIn VARCHAR(14) ,
      @pDebitCounterRid BIGINT ,
      @pRequestDeptCd VARCHAR(30) ,
      @pFollowUpDeptCd VARCHAR(30) ,
      @pBookingStatus VARCHAR(5) ,
      @pSort VARCHAR(200) ,
      @pLangCd VARCHAR(10) ,
      @pPageSize INT ,
      @pPageNum INT
    )
AS
    BEGIN  
        SET NOCOUNT ON;
		
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;		

        SET @pOrderNo = ISNULL(@pOrderNo, '');
        SET @pFromDt = ISNULL(@pFromDt, CAST('1900-01-01' AS DATE));
        SET @pToDt = ISNULL(@pToDt, CAST('2099-12-31' AS DATE)); 
        SET @pTicketReady = ISNULL(@pTicketReady, ' ');
        SET @pTicketReady = ISNULL(@pTicketReady, ' ');
        SET @pTicketCollectionPointRid = ISNULL(@pTicketCollectionPointRid, 0);
        SET @pIsCollected = ISNULL(@pIsCollected, ' ');
        SET @pDebitAgentCodeIn = ISNULL(@pDebitAgentCodeIn, '');
        SET @pDebitCounterRid = ISNULL(@pDebitCounterRid, 0);
        SET @pRequestDeptCd = ISNULL(@pRequestDeptCd, '');
        SET @pFollowUpDeptCd = ISNULL(@pFollowUpDeptCd, '');
        SET @pSort = CASE WHEN ISNULL(@pSort, '') = '' THEN '|wOrderNo_DESC|'
                          ELSE @pSort
                     END;
        SET @pLangCd = LOWER(ISNULL(@pLangCd, 'en-GB'));
        SET @pBookingStatus = ISNULL(@pBookingStatus, '');
        SET @pPageSize = ISNULL(@pPageSize, 999);
        SET @pPageNum = ISNULL(@pPageNum, 1);
			                
        WITH    tResult
                  AS ( SELECT   ROW_NUMBER() OVER ( ORDER BY stb.RowID ) AS wSeqNo ,
                                stb.[RowID] ,
                                stb.[wBookingRid] ,
                                eb.[wRefNo] ,
                                stb.[wOrderNo] ,
                                eb.[wDebitDt] ,
                                stb.[wSupplier] ,
                                stb.[wCurrCode] ,
                                stb.[wTotalQuantity] ,
                                stb.[wTotalAmt] ,
                                stb.[wPaymentMethod] ,
                                stb.[wReceiptNo] ,
                                stb.[wUseBlackCard] ,
                                stb.[wStatus] ,
                                stb.[wBookingStatus] ,
                                stb.[wUnqualifiedRid] ,
                                stb.[wCrtBy] ,
                                stb.[wCrtDt] ,
                                stb.[wUpdBy] ,
                                stb.[wUpdDt] ,
                                stb.[wHaveTicket] ,
                                stb.[wOtherName] ,
                                stb.[wScalpedTicket] ,
                                ms.wName AS wShowName ,
                                stb.wShowDt,
                                eb.wReqDepartment ,
                                MSC.wName AS wRequestedServiceCounter ,
								wAgentCodeIn = eb.wDebitAgentCodeIn,
                                daAgent.wAgentCode_Display ,
                                '' AS wDebitClientName ,
                                SC.wName AS wDebitServiceCounterName ,
                                CASE WHEN @pLangCd = 'en-gb' THEN usr.wName
                                     ELSE usr.wCName
                                END AS wUpdByCName ,
                                CASE WHEN @pLangCd = 'en-gb' THEN crusr.wName
                                     ELSE crusr.wCName
                                END AS wCreatedByCName
                       FROM     dbo.eBookingShow stb
                                INNER JOIN dbo.mShow ms ON ms.RowID = stb.wShowRid
                                                           AND stb.wStatus = 'A'
                                INNER JOIN dbo.eBooking eb ON eb.RowID = stb.wBookingRid
                                INNER JOIN dbo.mServiceCounter SC ON SC.RowID = eb.wDebitCounterRid
                                LEFT JOIN dbo.mServiceCounter MSC ON MSC.RowID = eb.wReqCounterRid
                                INNER JOIN [RollsMary].[dbo].[mAgent] daAgent ON daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn                                
                                LEFT JOIN dbo.eTicketCollection tc ON tc.wBookingRid = stb.wBookingRid
                                LEFT JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = stb.wUpdBy
                                LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = stb.wCrtBy
                       WHERE    ( @pOrderNo = ''
                                  OR @pOrderNo = stb.wOrderNo
                                )
                                AND ( @pFromDt <= ms.wStartDate
                                      AND @pToDt >= ms.wEndDate
                                    )
                                AND ( @pTicketReady = ' '
                                      OR @pTicketReady = stb.wHaveTicket
                                    )
                                AND ( @pTicketCollectionPointRid <= 0
                                      OR @pTicketCollectionPointRid = tc.RowID
                                    )
                                AND ( @pIsCollected = ''
                                      OR @pIsCollected = tc.wIsCollected
                                    )
                                AND ( @pDebitAgentCodeIn = ''
                                      OR @pDebitAgentCodeIn = eb.wDebitAgentCodeIn
                                    )
                                AND ( @pDebitCounterRid <= 0
                                      OR wDebitCounterRid = eb.wDebitCounterRid
                                    )
                                AND ( @pRequestDeptCd = ''
                                      OR @pRequestDeptCd = eb.wReqDepartment
                                    )
                                AND ( @pFollowUpDeptCd = ''
                                      OR @pFollowUpDeptCd = eb.wDeptFollwedCd
                                    )
                                AND ( @pBookingStatus = ''
                                      OR @pBookingStatus = stb.wBookingStatus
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
            ORDER BY CASE WHEN CHARINDEX('|wOrderNo_DESC|', @pSort) = 1
                          THEN tResult.wOrderNo
                     END DESC ,
                    CASE WHEN CHARINDEX('|wOrderNo|', @pSort) = 1
                         THEN tResult.wOrderNo
                    END ,
                    CASE WHEN CHARINDEX('|wDebitDt_DESC|', @pSort) = 1
                         THEN tResult.wDebitDt
                    END DESC ,
                    CASE WHEN CHARINDEX('|wDebitDt|', @pSort) = 1
                         THEN tResult.wDebitDt
                    END ,
                    CASE WHEN CHARINDEX('|wShowDt_DESC|', @pSort) = 1
                         THEN tResult.wShowDt
                    END DESC ,
                    CASE WHEN CHARINDEX('|wShowDt|', @pSort) = 1
                         THEN tResult.wShowDt
                    END
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS  
    FETCH NEXT @pPageSize ROWS ONLY;  
    END;

GO
