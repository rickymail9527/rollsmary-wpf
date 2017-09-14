/*預訂編號 (default null)
扣數日期開始 (default 今天, not allow null)
扣數日期結束 (default 今天, not allow null)
航班時間開始 (default 今天, not allow null)
航班時間結束 (default 今天, not allow null)
航線 (default null)
扣數日期 (default null)
扣數戶口 (default null)
扣數櫃台 (default null)
要求部門 (default null)
跟進部門 (default null)
單號/確認號 (default null)
供應商 (default null)
艙等 (default null)
取票地點 (default by login user, allow multiple choice)
已取票 (default null)
狀態 (default 完成)
*/
CREATE PROCEDURE [util].[GetBookingFerryLst]
    (
      @pFromDebitDt AS DATETIME2 ,
      @pToDebitDt AS DATETIME2 ,
      @pFromDepartureDt AS DATETIME2 ,
      @pToDepartureDt AS DATETIME2 ,
      @pRouteRid AS BIGINT ,
      @pDebitDt AS DATETIME2 ,
      @pDebitAgentCodeIn AS VARCHAR(14) ,
      @pDebitCounterRid AS BIGINT ,
      @pReqDeptCode AS VARCHAR(30) ,
      @pFollowUpDeptCode AS VARCHAR(30) ,
      @pReceiptNo AS VARCHAR(20) ,
      @pVendorRid AS BIGINT ,
      @pIsWavied AS CHAR(1) ,
      @pClassCd AS VARCHAR(14) ,
      @pTicketCollectionCd AS VARCHAR(50) ,
      @pIsTicketCollected AS CHAR(1) ,
      @pBookingStatus AS VARCHAR(5) ,
      @pBookingRefRid BIGINT ,
      @pSort VARCHAR(200) ,
      @pStatus VARCHAR(20) ,
      @pLangCd VARCHAR(10) ,
      @pPageNum INT ,
      @pPageSize INT             
    )
AS
    BEGIN	
        SET NOCOUNT ON;

        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        

        SET @pFromDebitDt = ISNULL(@pFromDebitDt, CAST('1900-01-01' AS DATE));
        SET @pToDebitDt = ISNULL(@pToDebitDt, CAST('2099-12-31' AS DATE));  
        SET @pFromDepartureDt = ISNULL(@pFromDepartureDt,
                                       CAST('1900-01-01' AS DATE));
        SET @pToDepartureDt = ISNULL(@pToDepartureDt,
                                     CAST('2099-12-31' AS DATE));
        SET @pRouteRid = ISNULL(@pRouteRid, 0);
        IF @pDebitDt IS NOT NULL
            BEGIN
                SET @pFromDebitDt = CAST(@pDebitDt AS DATE);                                    
                SET @pToDebitDt = CAST(DATEADD(dd, 1, @pDebitDt) AS DATE);                                  
            END;	
        SET @pDebitAgentCodeIn = ISNULL(@pDebitAgentCodeIn, '');
        SET @pDebitCounterRid = ISNULL(@pDebitCounterRid, 0);
        SET @pReqDeptCode = ISNULL(@pReqDeptCode, '');
        SET @pFollowUpDeptCode = ISNULL(@pFollowUpDeptCode, 0);
        SET @pReceiptNo = ISNULL(@pReceiptNo, '');
        SET @pVendorRid = ISNULL(@pVendorRid, 0);
        SET @pIsWavied = ISNULL(@pIsWavied, ' ');
        SET @pClassCd = ISNULL(@pClassCd, '');
        SET @pTicketCollectionCd = ISNULL(@pTicketCollectionCd, '');
        SET @pIsTicketCollected = ISNULL(@pIsTicketCollected, ' ');
        SET @pBookingStatus = ISNULL(@pBookingStatus, '');										 		
        SET @pBookingRefRid = ISNULL(@pBookingRefRid, 0);
        
        SET @pSort = CASE WHEN ISNULL(@pSort, '') = '' THEN '|wRefNo_DESC|'
                          ELSE @pSort
                     END;
        SET @pStatus = ISNULL(@pStatus, '');
        SET @pLangCd = LOWER(ISNULL(@pLangCd, 'zh-tw'));
        SET @pPageSize = ISNULL(@pPageSize, 20);
        SET @pPageNum = ISNULL(@pPageNum, 1);
	    
        WITH    tResult
                  AS ( SELECT   ebf.RowID ,
                                eb.wDebitDt ,
                                ebf.wBookingRid ,
                                eb.wRefNo ,
                                eb.wDebitCounterRid wDebitServiceCounter ,
                                sc.wName AS wDebitServiceCounterName ,
                                eb.wDebitAgentCodeIn wDebitAccount ,
                                eb.wDepositAmt ,
                                daAgent.wAgentCode_Display ,
                                eb.wDebitCustomerRid wDebitClient ,
                                CASE WHEN @pLangCd = 'zh-tw'
                                     THEN dcAgent.wCName
                                     ELSE dcAgent.wEName
                                END AS wDebitClientName ,
                                ebf.wPaymentMethod ,
                                ebf.wTotalAmt ,
                                ebf.wRouteRid ,
                                ebf.wDepartDt ,
                                ebf.wQuantity ,
                                ebf.wClassCd ,
                                ebf.wTicketType ,
                                ebf.wCurrCode ,
                                ebf.wOrderNo ,
                                ebf.wReceiptNo ,
                                ebf.wUnitAmt ,
                                ebf.wSeqNo ,
                                ebf.wExpAmt ,
                                ebf.wCost ,
                                ebf.wRemark ,
                                ebf.wStatus ,
                                ebf.wBookingStatus ,
                                ebf.wUnqualifiedRid ,
                                ebf.wUseBlackCard ,
                                ebf.wWaived ,
                                ebf.wCrtDt ,
                                ebf.wCrtBy ,
                                ebf.wUpdDt ,
                                ebf.wUpdBy ,
                                CASE WHEN @pLangCd = 'en-gb' THEN usr.wName
                                     ELSE usr.wCName
                                END AS wUpdByCName ,
                                CASE WHEN @pLangCd = 'en-gb' THEN crusr.wName
                                     ELSE crusr.wCName
                                END AS wCreatedByCName ,
                                CASE WHEN r.wIsTwoWay = 'Y'
                                     THEN r.wRouteFrom + '<->' + r.wRouteTo
                                     ELSE r.wRouteFrom + '->' + r.wRouteTo
                                END AS wRoute ,
                                wTicketId
                       FROM     [CRM].[dbo].eBookingFerry ebf
                                INNER JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = ebf.wUpdBy
                                INNER JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = ebf.wCrtBy
                                INNER JOIN dbo.eBooking eb ON eb.RowID = ebf.wBookingRid
                                INNER JOIN dbo.mServiceCounter sc ON sc.RowID = eb.wDebitCounterRid
                                INNER JOIN dbo.mRoute r ON r.RowID = ebf.wRouteRid
                                LEFT JOIN [RollsMary].[dbo].[mAgent] daAgent
                                WITH ( INDEX ( mAgent_idx2 ) ) ON daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn
                                LEFT JOIN [RollsMary].[dbo].[mAgent] dcAgent
                                WITH ( INDEX ( mAgent_idx2 ) ) ON dcAgent.wAgentCodeIn = eb.wDebitCustomerRid
                                LEFT JOIN dbo.eTicketCollection tc ON tc.wBookingRid = ebf.wBookingRid
                       WHERE    ( @pFromDebitDt <= eb.wDebitDt
                                  AND @pToDebitDt >= eb.wDebitDt
                                )
                                AND ( @pFromDepartureDt <= ebf.wDepartDt
                                      AND @pToDepartureDt >= ebf.wDepartDt
                                    )
                                AND ( @pRouteRid = ''
                                      OR @pRouteRid = ebf.wRouteRid
                                    )
                                AND ( @pDebitAgentCodeIn = ''
                                      OR @pDebitAgentCodeIn = eb.wDebitAgentCodeIn
                                    )
                                AND ( @pDebitCounterRid <= 0
                                      OR @pDebitCounterRid = eb.wDebitCounterRid
                                    )
                                AND ( @pReqDeptCode = ''
                                      OR @pReqDeptCode = eb.wReqDepartment
                                    )
                                AND ( @pFollowUpDeptCode <= 0
                                      OR @pFollowUpDeptCode = eb.wDeptFollwedCd
                                    )
                                AND ( @pReceiptNo = ''
                                      OR @pReceiptNo = ebf.wReceiptNo
                                    )
								--AND( @pVendorRid <= 0
        --                          OR @pVendorRid = eb.wTravePkgRid
        --                        )			
                                AND ( @pIsWavied = ' '
                                      OR @pIsWavied = ebf.wWaived
                                    )
                                AND ( @pClassCd = ''
                                      OR @pClassCd = ebf.wClassCd
                                    )
                                AND ( @pTicketCollectionCd <= 0
                                      OR @pTicketCollectionCd = tc.wTicCollPoint
                                    )
                                AND ( @pIsTicketCollected = ' '
                                      OR @pIsTicketCollected = tc.wIsCollected
                                    )
                                AND ( @pBookingStatus = ''
                                      OR @pBookingStatus = ebf.wBookingStatus
                                    )
                                AND ( @pStatus = ''
                                      OR @pStatus = ebf.wBookingStatus
                                    )
                                AND ( @pBookingRefRid <= 0
                                      OR @pBookingRefRid = ebf.wBookingRid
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
            ORDER BY CASE WHEN CHARINDEX('|wRefNo_DESC|', @pSort) = 1
                          THEN tResult.wRefNo
                     END DESC ,
                    CASE WHEN CHARINDEX('|wRefNo|', @pSort) = 1
                         THEN tResult.wRefNo
                    END ,
                    CASE WHEN CHARINDEX('|wDebitDt_DESC|', @pSort) = 1
                         THEN tResult.wDebitDt
                    END DESC ,
                    CASE WHEN CHARINDEX('|wDebitDt|', @pSort) = 1
                         THEN tResult.wDebitDt
                    END,
                    CASE WHEN CHARINDEX('|wDepartDt_DESC|', @pSort) = 1
                         THEN tResult.wDepartDt
                    END DESC ,
                    CASE WHEN CHARINDEX('|wDepartDt|', @pSort) = 1
                         THEN tResult.wDepartDt
                    END
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
		FETCH NEXT @pPageSize ROWS ONLY
        OPTION  ( RECOMPILE );		
    END;