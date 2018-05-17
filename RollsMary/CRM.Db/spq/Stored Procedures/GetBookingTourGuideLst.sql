CREATE PROCEDURE [spq].[GetBookingTourGuideLst]
    (
      @pRefNo AS VARCHAR(30) ,
      @pFromDebitDt AS DATETIME2 ,
      @pToDebitDt AS DATETIME2 ,
      @pDebitCounterRidXML AS XML ,
      @pReqDeptCode AS VARCHAR(30) ,
      @pFollowUpDeptCode AS VARCHAR(30) ,
      @pDebitAgentCodeIn AS VARCHAR(14) ,
      @pReqAgentCodeIn AS VARCHAR(14) ,
      @pTravelAgencyRid AS BIGINT ,
      @pRegion AS VARCHAR(10) ,
      @pStartDt AS DATETIME2 ,
      @pEndtDt AS DATETIME2 ,
      @pOrderNo AS VARCHAR(20) ,
      @pPaymentMethod AS VARCHAR(10) ,
      @pBookingStatusXML AS XML ,
      @pSort AS VARCHAR(200) ,
      @pLangCd AS VARCHAR(10) ,
      @pPageSize AS INT ,
      @pPageNum AS INT
    )
AS
    BEGIN  
	-- SET NOCOUNT ON added to prevent extra result sets from  
	-- interfering with SELECT statements.  
        SET NOCOUNT ON;  
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;      
        SET @pLangCd = LOWER(ISNULL(@pLangCd, 'zh-tw'));

        DECLARE @vFromStartDt AS DATETIME2 = '0001-01-01' ,
            @vToStartDt AS DATETIME2 = '9999-12-31' ,
            @vFromEndtDt AS DATETIME2 = '0001-01-01' ,
            @vToEndtDt AS DATETIME2 = '9999-12-31' ,
            @vDebitCounterRidCount AS INT ,
            @vBookingStatusCount AS INT;

        DECLARE @vData_DebitCounterRid AS TABLE ( SelectionItem BIGINT );

        DECLARE @vData_BookingStatus AS TABLE
            (
              SelectionItem VARCHAR(5)
            );

        IF CAST(@pDebitCounterRidXML AS NVARCHAR(MAX)) != N'<DataSet/>'
            BEGIN
                INSERT  INTO @vData_DebitCounterRid
                        ( SelectionItem
                        )
                        SELECT  tmp.value('@SelectionItem', 'BIGINT') AS SelectionItem
                        FROM    @pDebitCounterRidXML.nodes('/DataSet/Record') AS T ( tmp );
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
        SET @vBookingStatusCount = ( SELECT COUNT(1)
                                     FROM   @vData_BookingStatus
                                   );
        SET @pRefNo = ISNULL(@pRefNo, '');
        SET @pFromDebitDt = ISNULL(@pFromDebitDt, '0001-01-01');
        SET @pToDebitDt = ISNULL(@pToDebitDt, '9999-12-31');  
        SET @pReqDeptCode = ISNULL(@pReqDeptCode, '');
        SET @pFollowUpDeptCode = ISNULL(@pFollowUpDeptCode, '');
        SET @pDebitAgentCodeIn = ISNULL(@pDebitAgentCodeIn, '');
        SET @pReqAgentCodeIn = ISNULL(@pReqAgentCodeIn, '');
        SET @pTravelAgencyRid = ISNULL(@pTravelAgencyRid, 0);
        SET @pRegion = ISNULL(@pRegion, '');
        IF @pStartDt IS NOT NULL
            BEGIN
                SET @vFromStartDt = @pStartDt;
                SET @vToStartDt = DATEADD(dd, 1, @pStartDt);
            END;		
        IF @pEndtDt IS NOT NULL
            BEGIN
                SET @vFromEndtDt = @pEndtDt;
                SET @vToEndtDt = DATEADD(dd, 1, @pEndtDt);
            END;	
        SET @pOrderNo = ISNULL(@pOrderNo, '');
        SET @pPaymentMethod = ISNULL(@pPaymentMethod, '');
        SET @pSort = CASE WHEN ISNULL(@pSort, '') = '' THEN '||'
                          ELSE @pSort
                     END;
        SET @pLangCd = LOWER(ISNULL(@pLangCd, 'en-gb'));
        SET @pPageSize = ISNULL(@pPageSize, 9999);
        SET @pPageNum = ISNULL(@pPageNum, 1);	
   
	-- Insert statements for procedure here  
        WITH    tResult
                  AS ( SELECT   ROW_NUMBER() OVER ( ORDER BY bt.RowID ) AS wSeqNo ,
                                bt.RowID ,
                                bt.wBookingRid ,
                                eb.wRefNo ,
                                bt.wTravelAgencyRid ,
                                mta.wName AS wAgencyName ,
                                bt.wOrderNo ,
                                eb.wDebitDt ,
                                bt.wTotalAmt ,
                                bt.wCurrCode ,
                                bt.wStatus ,
                                bt.wLang ,
                                bt.wBookingStatus ,
                                bt.wUpdBy ,
                                bt.wUpdDt ,
                                eb.wReqCounterRid AS requestedServiceCounterid ,
                                wAgentCodeIn = eb.wDebitAgentCodeIn ,
                                scr.wName AS requestedServiceCounter ,
                                daAgent.wAgentCode_Display ,
                                '' AS wDebitClientName ,
                                sc.wName AS wDebitServiceCounterName ,
                                CASE WHEN @pLangCd = 'en-gb' THEN usr.wName
                                     ELSE usr.wCName
                                END AS wUpdByCName ,
                                eb.wReqDepartment ,
                                msc.wName AS wRequestedServiceCounter ,
                                CASE WHEN @pLangCd = 'en-gb' THEN rqusr.wName
                                     ELSE rqusr.wCName
                                END AS wReqUserRidByCName ,
                                CASE WHEN @pLangCd = 'en-gb' THEN sfusr.wName
                                     ELSE sfusr.wCName
                                END AS wStaffFollwedRidByCName ,
                                rqAgent.wAgentCode_Display AS wReqAgentCode_Display ,
                                eb.wAsstBooker ,
                                bt.wPaymentMethod ,
                                ta.wName AS wTravelAgencyRidByName ,
                                bt.wRegion ,
                                bt.wStartDt ,
                                bt.wEndtDt ,
                                eb.wDepositAmt ,
                                wClient = bm.wValue,
                                CASE WHEN @pLangCd = 'en-gb' THEN daAgent.wEName
                                     ELSE daAgent.wCName
                                END AS wAgentCodeByName ,
                                CASE WHEN @pLangCd = 'en-gb' THEN rqAgent.wEName
                                     ELSE rqAgent.wCName
                                END AS wReqAgentCodeByName,
                                eb.wDeptFollwedCd
                       FROM     dbo.eBookingTourGuide bt
                                INNER JOIN dbo.eBooking eb ON eb.RowID = bt.wBookingRid
                                INNER JOIN [RollsMary].[dbo].[mAgent] daAgent ON daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn
                                LEFT JOIN [RollsMary].[dbo].[mAgent] rqAgent ON rqAgent.wAgentCodeIn = eb.wReqAgentCodeIn
                                INNER JOIN dbo.mServiceCounter sc ON sc.RowID = eb.wDebitCounterRid
                                LEFT JOIN dbo.mServiceCounter scr ON scr.RowID = eb.wReqCounterRid
                                LEFT JOIN dbo.mTravelAgency mta ON mta.RowID = bt.wTravelAgencyRid
                                LEFT JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = bt.wUpdBy
                                LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = bt.wCrtBy
                                LEFT JOIN [RollsMary].[dbo].[mUsr] rqusr ON rqusr.RowID = eb.wReqUserRid
                                LEFT JOIN [RollsMary].[dbo].[mUsr] sfusr ON sfusr.RowID = eb.wStaffFollwedRid
                                LEFT JOIN dbo.mServiceCounter msc ON msc.RowID = eb.wReqCounterRid
                                LEFT JOIN dbo.mTravelAgency ta ON ta.RowID = bt.wTravelAgencyRid
                                LEFT JOIN stg.eBookingMisc bm ON bm.wBookingRid = bt.wBookingRid AND bm.wLangCd = @pLangCd AND bm.wItemCd = 'CUST_NAME'
                                LEFT JOIN @vData_DebitCounterRid v ON v.SelectionItem = eb.wDebitCounterRid
                                LEFT JOIN @vData_BookingStatus vs ON vs.SelectionItem = bt.wBookingStatus
                       WHERE    ( @pRefNo = ''
                                  OR @pRefNo = eb.wRefNo
                                )
                                AND ( @pFromDebitDt <= eb.wDebitDt
                                      AND @pToDebitDt >= eb.wDebitDt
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
                                AND ( @pDebitAgentCodeIn = ''
                                      OR @pDebitAgentCodeIn = eb.wDebitAgentCodeIn
                                    )
                                AND ( @pReqAgentCodeIn = ''
                                      OR @pReqAgentCodeIn = eb.wReqAgentCodeIn
                                    )
                                AND ( @pTravelAgencyRid = 0
                                      OR @pTravelAgencyRid = bt.wTravelAgencyRid
                                    )
                                AND ( @pRegion = ''
                                      OR @pRegion = bt.wRegion
                                    )
                                AND ( @vFromStartDt <= bt.wStartDt
                                      AND @vToStartDt >= bt.wStartDt
                                    )
                                AND ( @vFromEndtDt <= bt.wEndtDt
                                      AND @vToEndtDt >= bt.wEndtDt
                                    )
                                AND ( @pOrderNo = ''
                                      OR @pOrderNo = bt.wOrderNo
                                    )
                                AND ( @pPaymentMethod = ''
                                      OR @pPaymentMethod = bt.wPaymentMethod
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
            ORDER BY CASE WHEN CHARINDEX('||', @pSort) = 1 THEN tResult.wDebitDt
                     END DESC ,
                    CASE WHEN CHARINDEX('||', @pSort) = 1 THEN tResult.wRefNo
                    END DESC
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS  
	FETCH NEXT @pPageSize ROWS ONLY;  
    END;