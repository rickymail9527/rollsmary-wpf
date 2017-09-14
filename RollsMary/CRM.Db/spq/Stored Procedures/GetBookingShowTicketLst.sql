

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
      @pRefNo VARCHAR(30) ,
      @pHaveTicket CHAR(1) ,
      @pFromDebitDt DATETIME2 ,
      @pToDebitDt DATETIME2 ,
      @pFromShowDt DATETIME2 ,
      @pToShowDt DATETIME2 ,
      @pTicketCollectionCdXML AS XML ,
      @pShowRid BIGINT ,
      @pReqAgentCodeIn AS VARCHAR(14) ,
      @pDebitAgentCodeIn VARCHAR(14) ,
      @pDebitCounterRidXML XML ,
      @pReqDeptCode AS VARCHAR(30) ,
      @pFollowUpDeptCode AS VARCHAR(30) ,
      @pIsTicketCollected AS VARCHAR(10) ,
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

        DECLARE @sDocHandleForDebitCounterRid INT ,
            @sDocHandleForTicketCollectionCd INT ,
            @pDebitCounterRidCount INT ,
            @pTicketCollectionCdCount INT;

        EXEC sp_xml_preparedocument @sDocHandleForDebitCounterRid OUTPUT,
            @pDebitCounterRidXML;

        SELECT  *
        INTO    #sData_DebitCounterRid
        FROM    OPENXML (@sDocHandleForDebitCounterRid, 'DataSet/Record', 1)
		WITH (SelectionItem BIGINT);

        EXEC sp_xml_preparedocument @sDocHandleForTicketCollectionCd OUTPUT,
            @pTicketCollectionCdXML;

        SELECT  *
        INTO    #sData_TicketCollectionCd
        FROM    OPENXML (@sDocHandleForTicketCollectionCd, 'DataSet/Record', 1)
		WITH (SelectionItem VARCHAR(10));

        SET @pDebitCounterRidCount = ( SELECT   COUNT(1)
                                       FROM     #sData_DebitCounterRid
                                     );
        SET @pTicketCollectionCdCount = ( SELECT    COUNT(1)
                                          FROM      #sData_TicketCollectionCd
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
        SET @pBookingStatus = ISNULL(@pBookingStatus, '');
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
                                END AS wUpdByCName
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
                                AND ( @pTicketCollectionCdCount <= 0
                                      OR tc.wTicCollPoint IN (
                                      SELECT    SelectionItem
                                      FROM      #sData_TicketCollectionCd )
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
                                AND ( @pDebitCounterRidCount <= 0
                                      OR eb.wDebitCounterRid IN (
                                      SELECT    SelectionItem
                                      FROM      #sData_DebitCounterRid )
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
                                AND ( @pBookingStatus = ''
                                      OR @pBookingStatus = ebs.wBookingStatus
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
                    END ,
                    tResult.wUpdDt DESC
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS  
    FETCH NEXT @pPageSize ROWS ONLY
        OPTION  ( RECOMPILE );

        EXEC sp_xml_removedocument @sDocHandleForDebitCounterRid;

        IF OBJECT_ID('tempdb..#sData_DebitCounterRid') IS NOT NULL
            DROP TABLE #sData_DebitCounterRid;

        EXEC sp_xml_removedocument @sDocHandleForTicketCollectionCd;

        IF OBJECT_ID('tempdb..#sData_TicketCollectionCd') IS NOT NULL
            DROP TABLE #sData_TicketCollectionCd;
    END;