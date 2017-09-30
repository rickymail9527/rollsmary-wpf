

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
CREATE PROCEDURE [spq].[GetBookingShowTicketLst]
    (
      @pRefNo AS VARCHAR(30) ,
      @pHaveTicket AS CHAR(1) ,
      @pFromDebitDt AS DATETIME2 ,
      @pToDebitDt AS DATETIME2 ,
      @pFromShowDt AS DATETIME2 ,
      @pToShowDt AS DATETIME2 ,
      @pTicketCollectionCdXML AS XML ,
      @pShowRid AS BIGINT ,
      @pReqAgentCodeIn AS VARCHAR(14) ,
      @pDebitAgentCodeIn AS VARCHAR(14) ,
      @pDebitCounterRidXML AS XML ,
      @pReqDeptCode AS VARCHAR(30) ,
      @pFollowUpDeptCode AS VARCHAR(30) ,
      @pIsTicketCollected AS VARCHAR(10) ,
      @pBookingStatusXML AS XML ,
      @pSort AS VARCHAR(200) ,
      @pLangCd AS VARCHAR(10) ,
      @pPageSize AS INT ,
      @pPageNum AS INT 
    )
AS
    BEGIN  
        SET NOCOUNT ON;
		
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

        DECLARE @vDebitCounterRidCount INT ,
            @vTicketCollectionCdCount INT ,
            @vBookingStatusCount AS INT;

        DECLARE @vData_DebitCounterRid AS TABLE ( SelectionItem BIGINT );

        DECLARE @vData_BookingStatus AS TABLE
            (
              SelectionItem VARCHAR(5)
            );

        DECLARE @vData_TicketCollectionCd AS TABLE ( SelectionItem BIGINT );

        IF CAST(@pDebitCounterRidXML AS NVARCHAR(MAX)) != N'<DataSet/>'
            BEGIN
                INSERT  INTO @vData_DebitCounterRid
                        ( SelectionItem
                        )
                        SELECT  tmp.value('@SelectionItem', 'BIGINT') AS SelectionItem
                        FROM    @pDebitCounterRidXML.nodes('/DataSet/Record') AS T ( tmp );
            END;

        IF CAST(@pTicketCollectionCdXML AS NVARCHAR(MAX)) != N'<DataSet/>'
            BEGIN
                INSERT  INTO @vData_TicketCollectionCd
                        ( SelectionItem
                        )
                        SELECT  tmp.value('@SelectionItem', 'BIGINT') AS SelectionItem
                        FROM    @pTicketCollectionCdXML.nodes('/DataSet/Record') AS T ( tmp );
            END;

        IF CAST(@pBookingStatusXML AS NVARCHAR(MAX)) != N'<DataSet/>'
            BEGIN
                INSERT  INTO @vData_BookingStatus
                        ( SelectionItem
                        )
                        SELECT  tmp.value('@SelectionItem', 'VARCHAR(5)') AS SelectionItem
                        FROM    @pBookingStatusXML.nodes('/DataSet/Record') AS T ( tmp );
            END;

        SET @vDebitCounterRidCount = ( SELECT   COUNT(1)
                                       FROM     @vData_DebitCounterRid
                                     );
        SET @vTicketCollectionCdCount = ( SELECT    COUNT(1)
                                          FROM      @vData_TicketCollectionCd
                                        );
        SET @vBookingStatusCount = ( SELECT COUNT(1)
                                     FROM   @vData_BookingStatus
                                   );

        SET @pRefNo = ISNULL(@pRefNo, '');
        SET @pHaveTicket = ISNULL(@pHaveTicket, ' ');
        SET @pFromDebitDt = ISNULL(@pFromDebitDt, '0001-01-01');
        SET @pToDebitDt = ISNULL(@pToDebitDt, '9999-12-31');
        SET @pFromShowDt = ISNULL(@pFromShowDt, '0001-01-01');
        SET @pToShowDt = ISNULL(@pToShowDt, '9999-12-31'); 
        SET @pShowRid = ISNULL(@pShowRid, 0);
        SET @pReqAgentCodeIn = ISNULL(@pReqAgentCodeIn, '');
        SET @pDebitAgentCodeIn = ISNULL(@pDebitAgentCodeIn, '');
        SET @pReqDeptCode = ISNULL(@pReqDeptCode, '');
        SET @pFollowUpDeptCode = ISNULL(@pFollowUpDeptCode, '');
        SET @pIsTicketCollected = ISNULL(@pIsTicketCollected, '');
        SET @pSort = CASE WHEN ISNULL(@pSort, '') = '' THEN '|wDebitDt_DESC|'
                          ELSE @pSort
                     END;
        SET @pLangCd = LOWER(ISNULL(@pLangCd, 'en-GB'));
        SET @pPageSize = ISNULL(@pPageSize, 999);
        SET @pPageNum = ISNULL(@pPageNum, 1);
			                
        WITH    tResult
                  AS ( SELECT   ROW_NUMBER() OVER ( ORDER BY ebs.RowID ) AS wSeqNo ,
                                ebs.[RowID] ,
                                ebs.[wBookingRid] ,
                                eb.[wRefNo] ,
                                mtc.wName AS wTicCollPointByName ,
                                tc.[wIsCollected] ,
                                ebs.[wHaveTicket] ,
                                eb.[wDebitDt] ,
                                SC.wName AS wDebitServiceCounterName ,
                                eb.[wReqDepartment] ,
                                CASE WHEN @pLangCd = 'en-gb' THEN rqusr.wName
                                     ELSE rqusr.wCName
                                END AS wReqUserRidByCName ,
                                eb.wDeptFollwedCd ,
                                CASE WHEN @pLangCd = 'en-gb' THEN sfusr.wName
                                     ELSE sfusr.wCName
                                END AS wStaffFollwedRidByCName ,
                                daAgent.[wAgentCode_Display] ,
                                rqAgent.wAgentCode_Display AS wReqAgentCode_Display ,
                                eb.[wAsstBooker] ,
                                eb.[wAssBookerTel] ,
                                ebs.[wOrderNo] ,
                                ms.[wName] AS wShowName ,
                                ebs.[wOtherName] ,
                                ebs.[wShowDt] ,
                                ebs.[wTotalQuantity] ,
                                ebs.[wCurrCode] ,
                                ebs.[wTotalAmt] ,
                                ta.[wName] AS wTravelAgencyRidByName ,
                                msc.[wName] AS wRequestedServiceCounter ,
                                ebs.[wBookingStatus] ,
                                ebs.[wUpdBy] ,
                                ebs.[wUpdDt] ,
                                daAgent.wAgentCodeIn ,
                                CASE WHEN @pLangCd = 'en-gb' THEN usr.wName
                                     ELSE usr.wCName
                                END AS wUpdByCName ,
                                CASE WHEN @pLangCd = 'en-gb' THEN daAgent.wEName
                                     ELSE daAgent.wCName
                                END AS wAgentCodeByName ,
                                CASE WHEN @pLangCd = 'en-gb' THEN rqAgent.wEName
                                     ELSE rqAgent.wCName
                                END AS wReqAgentCodeByName ,
                                CASE WHEN @pLangCd = 'en-gb' THEN mec.wEName
                                     ELSE mec.wCName
                                END AS wEventCodeByName
                       FROM     dbo.eBookingShow ebs
                                INNER JOIN dbo.eBooking eb ON eb.RowID = ebs.wBookingRid
                                INNER JOIN [RollsMary].[dbo].[mAgent] daAgent ON daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn
                                INNER JOIN dbo.mServiceCounter SC ON SC.RowID = eb.wDebitCounterRid
                                LEFT JOIN dbo.mServiceCounter msc ON msc.RowID = eb.wReqCounterRid
                                LEFT JOIN dbo.mShow ms ON ms.RowID = ebs.wShowRid
                                LEFT JOIN dbo.eTicketCollection tc ON tc.wBookingRid = ebs.wBookingRid
                                LEFT JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = ebs.wUpdBy
                                LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = ebs.wCrtBy
                                LEFT JOIN dbo.mTicketCollectionPoint mtc ON mtc.wCode = tc.wTicCollPoint
                                LEFT JOIN [RollsMary].[dbo].[mUsr] rqusr ON rqusr.RowID = eb.wReqUserRid
                                LEFT JOIN [RollsMary].[dbo].[mAgent] rqAgent ON rqAgent.wAgentCodeIn = eb.wReqAgentCodeIn
                                LEFT JOIN [RollsMary].[dbo].[mUsr] sfusr ON sfusr.RowID = eb.wStaffFollwedRid
                                LEFT JOIN dbo.mTravelAgency ta ON ta.RowID = ebs.wTravelAgencyRid
                                LEFT JOIN @vData_DebitCounterRid v ON eb.wDebitCounterRid = v.SelectionItem
                                LEFT JOIN @vData_TicketCollectionCd vtc ON mtc.RowID = vtc.SelectionItem
						  LEFT JOIN @vData_BookingStatus vs ON vs.SelectionItem = ebs.wBookingStatus
                                LEFT JOIN dbo.mEventCode mec ON mec.RowID = eb.wEventCodeRid
                       WHERE    ( @pRefNo = ''
                                  OR @pRefNo = eb.wRefNo
                                )
                                AND ( @pHaveTicket = ' '
                                      OR @pHaveTicket = ebs.wHaveTicket
                                    )
                                AND ( @pFromDebitDt <= eb.wDebitDt
                                      AND @pToDebitDt >= eb.wDebitDt
                                    )
                                AND ( @pFromShowDt <= ebs.wShowDt
                                      AND @pToShowDt >= ebs.wShowDt
                                    )
                                AND ( @vTicketCollectionCdCount <= 0
                                      OR vtc.SelectionItem IS NOT NULL
                                    )
                                AND ( @pShowRid <= 0
                                      OR @pShowRid = ebs.wShowRid
                                    )
                                AND ( @pReqAgentCodeIn = ''
                                      OR @pReqAgentCodeIn = eb.wReqAgentCodeIn
                                    )
                                AND ( @pDebitAgentCodeIn = ''
                                      OR @pDebitAgentCodeIn = eb.wDebitAgentCodeIn
                                    )
                                AND ( @vDebitCounterRidCount <= 0
                                      OR v.SelectionItem IS NOT NULL
                                    )
                                AND ( @pReqDeptCode = ''
                                      OR @pReqDeptCode = eb.wReqDepartment
                                    )
                                AND ( @pFollowUpDeptCode = ''
                                      OR @pFollowUpDeptCode = eb.wDeptFollwedCd
                                    )
                                AND ( @pIsTicketCollected = ''
                                      OR @pIsTicketCollected = tc.wIsCollected
                                      OR ( @pIsTicketCollected = 'false'
                                           AND tc.wIsCollected IS NULL
                                         )
                                    )
                                AND ( @vBookingStatusCount <= 0
                                      OR vs.SelectionItem IS NOT NULL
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
            ORDER BY CASE WHEN CHARINDEX('|wOrderNo_DESC|', @pSort) = 1 THEN tResult.wOrderNo
                     END DESC ,
                    CASE WHEN CHARINDEX('|wOrderNo|', @pSort) = 1 THEN tResult.wOrderNo
                    END ,
                    CASE WHEN CHARINDEX('|wDebitDt_DESC|', @pSort) = 1 THEN tResult.wDebitDt
                    END DESC ,
                    CASE WHEN CHARINDEX('|wDebitDt|', @pSort) = 1 THEN tResult.wDebitDt
                    END ,
                    CASE WHEN CHARINDEX('|wShowDt_DESC|', @pSort) = 1 THEN tResult.wShowDt
                    END DESC ,
                    CASE WHEN CHARINDEX('|wShowDt|', @pSort) = 1 THEN tResult.wShowDt
                    END ,
                    tResult.wUpdDt DESC
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS  
    FETCH NEXT @pPageSize ROWS ONLY
        OPTION  ( RECOMPILE );
    END;