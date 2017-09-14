
--預訂編號 (default null)
--航班時間開始 (default 今天, not allow null)
--航班時間結束 (default 今天, not allow null)
--扣數日期開始 (default 今天, not allow null)
--扣數日期結束 (default 今天, not allow null)
--航線 (default null)
--扣數日期 (default null)
--扣數戶口 (default null)
--扣數櫃台 (default by login user, allow multiple choice)
--要求部門 (default null)
--跟進部門 (default null)
--單號/確認號 (default null)
--供應商 (default null)
--狀態原因 (default 完成)

CREATE PROCEDURE [util].[GetBookingHeli]
    (
      @pOrderNo VARCHAR(30) ,
      @pFromDebitDt DATETIME2 ,
      @pToDebitDt DATETIME2 ,
      @pFromDepartureDt DATETIME2 ,
      @pToDepartureDt DATETIME2 ,
      @pRouteRid BIGINT ,
      @pDebitDt DATETIME2 ,
      @pDebitCounterRid BIGINT ,
      @pReqDeptCd VARCHAR(30) ,
      @pFollowUpDeptCd VARCHAR(30) ,
      @pReceiptNo VARCHAR(30) ,
      @pSupplierRid BIGINT ,
      @pBookingStatus VARCHAR(5) ,
      @pSort VARCHAR(200) ,
      @pLangCd VARCHAR(10) ,
      @pPageSize INT = 999 ,
      @pPageNum INT = 1 ,
      @pBookingRefRid BIGINT = 0
    )
AS
    BEGIN
        SET NOCOUNT ON;
	
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;		

        SET @pOrderNo = ISNULL(@pOrderNo, '');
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
        SET @pDebitCounterRid = ISNULL(@pDebitCounterRid, 0);		   
        SET @pReqDeptCd = ISNULL(@pReqDeptCd, '');
        SET @pFollowUpDeptCd = ISNULL(@pFollowUpDeptCd, '');
        SET @pReceiptNo = ISNULL(@pReceiptNo, '');		   
        SET @pSupplierRid = ISNULL(@pSupplierRid, 0);		   
        SET @pBookingStatus = ISNULL(@pBookingStatus, '');		   
		
        SET @pLangCd = LOWER(ISNULL(@pLangCd, 'zh-tw'));
        SET @pBookingStatus = ISNULL(@pBookingStatus, '');
        SET @pBookingRefRid = ISNULL(@pBookingRefRid, 0);

        WITH    tResult
                  AS ( SELECT DISTINCT
                                ebh.RowID ,
                                ebh.wBookingRid ,
                                ebh.wTicketId ,
                                eb.wRefNo AS wTicketNo ,
                                ebh.wOrderNo ,
                                eb.wDebitDt ,
                                ebh.wBookingLocation ,
                                ebh.wUseBlackCardFlag ,
                                wPaymentMethod ,
                                wReceiptNo ,
                                ebh.wRouteRid ,
                                r.wRouteFrom + ' to ' + r.wRouteTo wRoute ,
                                eb.wDebitAgentCodeIn wDebitAccount ,
                                daAgent.wAgentCode_Display ,
                                eb.wDebitCustomerRid wDebitClient ,
                                CASE WHEN @pLangCd = 'en-gb'
                                     THEN dcAgent.wEName
                                     ELSE dcAgent.wCName
                                END AS wDebitClientName ,
                                eb.wDebitCounterRid ,
                                sc.wName AS wDebitServiceCounterName ,
                                wDepartDt ,
                                wUnitAmt ,
                                wQuantity ,
                                wExpAmt ,
                                wTotalAmt ,
                                wCost ,
                                ebh.wHandlingFee ,
                                ebh.wCurrCode ,
                                ebh.wStatus ,
                                ebh.wBookingStatus ,
                                ebh.wAdditionalExp ,
                                ebh.wRemark ,
                                ebh.wSeqNo ,
                                ebh.wIsCharteredFlight ,
                                ebh.wCrtDt ,
                                ebh.wCrtBy ,
                                ebh.wUpdDt ,
                                ebh.wUpdBy ,
                                CASE WHEN @pLangCd = 'en-gb' THEN usr.wName
                                     ELSE usr.wCName
                                END AS wUpdByCName ,
                                CASE WHEN @pLangCd = 'en-gb' THEN crusr.wName
                                     ELSE crusr.wCName
                                END AS wCreatedByCName ,
                                ebh.wChangeOrderCount
                       FROM     [dbo].eBookingHeli ebh
                                INNER JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = ebh.wUpdBy
                                INNER JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = ebh.wCrtBy
                                INNER JOIN dbo.eBooking eb ON eb.RowID = ebh.wBookingRid
                                INNER JOIN dbo.mServiceCounter sc ON sc.RowID = eb.wDebitCounterRid
                                INNER JOIN dbo.mRoute r ON r.RowID = ebh.wRouteRid
                                LEFT JOIN [RollsMary].[dbo].[mAgent] daAgent ON daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn
                                LEFT JOIN [RollsMary].[dbo].[mAgent] dcAgent ON dcAgent.wAgentCodeIn = eb.wDebitCustomerRid
                       WHERE    ( @pOrderNo = ''
                                  OR @pOrderNo = ebh.wOrderNo
                                )
                                AND ( @pFromDebitDt <= eb.wDebitDt
                                      AND @pToDebitDt >= eb.wDebitDt
                                    )
                                AND ( @pFromDepartureDt <= ebh.wDepartDt
                                      AND @pToDepartureDt >= ebh.wDepartDt
                                    )
                                AND ( @pRouteRid = ''
                                      OR @pRouteRid = ebh.wRouteRid
                                    )
                                AND ( @pDebitCounterRid = 0
                                      OR @pDebitCounterRid = eb.wDebitCounterRid
                                    )
                                AND ( @pReqDeptCd = ''
                                      OR @pReqDeptCd = eb.wReqDepartment
                                    )
                                AND ( @pFollowUpDeptCd = ''
                                      OR @pFollowUpDeptCd = eb.wDeptFollwedCd
                                    )
                                AND ( @pReceiptNo = ''
                                      OR @pReceiptNo = ebh.wReceiptNo
                                    )
                                --AND ( @pSupplierRid = 0
                                --      OR @pSupplierRid = ebh.wSupplierRid
                                --    )
                                AND ( @pBookingStatus = ''
                                      OR @pBookingStatus = ebh.wBookingStatus
                                    )
                                AND ( @pBookingRefRid <= 0
                                      OR @pBookingRefRid = ebh.wBookingRid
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
            ORDER BY CASE WHEN CHARINDEX('|wTicketNo_DESC|', @pSort) = 1
                          THEN tResult.wTicketNo
                     END DESC ,
                    CASE WHEN CHARINDEX('|wTicketNo|', @pSort) = 1
                         THEN tResult.wTicketNo
                    END ,
                    CASE WHEN CHARINDEX('|wDebitDt_DESC|', @pSort) = 1
                         THEN tResult.wDebitDt
                    END DESC ,
                    CASE WHEN CHARINDEX('|wDebitDt|', @pSort) = 1
                         THEN tResult.wDebitDt
                    END ,
                    CASE WHEN CHARINDEX('|wDepartDt_DESC|', @pSort) = 1
                         THEN tResult.wDepartDt
                    END DESC ,
                    CASE WHEN CHARINDEX('|wDepartDt|', @pSort) = 1
                         THEN tResult.wDepartDt
                    END
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
		   FETCH NEXT @pPageSize ROWS ONLY;
    END;