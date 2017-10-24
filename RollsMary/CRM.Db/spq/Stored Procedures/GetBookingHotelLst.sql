

CREATE PROCEDURE [spq].[GetBookingHotelLst]
    (
      @pRefNo VARCHAR(30) ,
      @pRegion VARCHAR(3) ,
      @pDebitCounterRidXML XML ,
      @pDebitAgentCodeIn VARCHAR(14) ,
      @pFromStartDate DATETIME2 ,
      @pToStartDate DATETIME2 ,
      @pFromEndDate DATETIME2 ,
      @pToEndDate DATETIME2 ,
      @pBookingStatus VARCHAR(5) ,
      @pSort VARCHAR(200) ,
      @pPageSize INT ,
      @pPageNum INT ,
      @pLangCd VARCHAR(20)
    )
AS
    BEGIN
        SET NOCOUNT ON;

        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;  

        DECLARE @vDebitCounterRidCount AS INT;

        DECLARE @vData_DebitCounterRid AS TABLE ( SelectionItem BIGINT );

        IF CAST(@pDebitCounterRidXML AS NVARCHAR(MAX)) != N'<DataSet/>'
            BEGIN
                INSERT  INTO @vData_DebitCounterRid
                        ( SelectionItem
                        )
                        SELECT  tmp.value('@SelectionItem', 'BIGINT') AS SelectionItem
                        FROM    @pDebitCounterRidXML.nodes('/DataSet/Record') AS T ( tmp );
            END;

        SET @vDebitCounterRidCount = ( SELECT   COUNT(1)
                                       FROM     @vData_DebitCounterRid
                                     );
        SET @pRefNo = ISNULL(@pRefNo, '');
        SET @pRegion = ISNULL(@pRegion, '');
        SET @pDebitAgentCodeIn = ISNULL(@pDebitAgentCodeIn, '');
        SET @pFromStartDate = ISNULL(@pFromStartDate, '0001-01-01');
        SET @pToStartDate = ISNULL(@pToStartDate, '9999-12-31');
        SET @pFromEndDate = ISNULL(@pFromEndDate, '0001-01-01');
        SET @pToEndDate = ISNULL(@pToEndDate, '9999-12-31');
        SET @pSort = CASE WHEN ISNULL(@pSort, '') = '' THEN '||'
                          ELSE @pSort
                     END;
        SET @pLangCd = LOWER(ISNULL(@pLangCd, 'en-gb'));
        SET @pPageSize = ISNULL(@pPageSize, 9999);
        SET @pPageNum = ISNULL(@pPageNum, 1);

        WITH    tResult
                  AS ( SELECT   ebh.wBookingStatus ,
                                eb.wBookingType ,
                                eb.wRefNo ,
                                eb.wReqDepartment ,
                                ebh.RowID AS wBookingHotelRid --BookingHotelNo
                                ,
                                ebh.wBookingRid  -- BookingRowID
                                ,
                                ebh.wQuantity ,
                                ebh.wRoomInProgress ,
                                ebh.wRoomCompleted ,
                                ebh.wRoomNotArrange ,
                                ebh.wRoomCancelled ,
                                ebh.wRegion ,
                                ebh.wIsAgentHotel ,
                                ebh.wStartDate ,
                                ebh.wEndDate ,
                                ebh.wDayOfStay ,
                                ebh.wBedType ,
                                ebh.wPaymentMethod ,
                                ebh.wReceiptNo ,
                                ebh.wRemark ,
                                ebh.wCrtDt ,
                                ebh.wCrtBy ,
                                ebh.wUpdDt ,
                                ebh.wUpdBy ,
                                ebh.wCounterRid ,
                                hr.wRequestNo ,
                                hr.RowID AS wHotelRequestRid ,
                                CASE WHEN @pLangCd = 'en-gb' THEN usr.wName
                                     ELSE usr.wCName
                                END AS wUpdByCName ,
                                CASE WHEN @pLangCd = 'en-gb' THEN crusr.wName
                                     ELSE crusr.wCName
                                END AS wCreatedByCName ,
                                daAgent.wAgentCodeIn ,
                                daAgent.wAgentCode_Display ,
                                '' AS wDebitClientName ,
                                sc.wName AS wDebitServiceCounterName ,
                                CASE WHEN @pLangCd = 'en-gb' THEN daAgent.wEName
                                     ELSE daAgent.wCName
                                END AS wAgentCodeByName ,
						  rqAgent.wAgentCode_Display AS wReqAgentCode_Display ,
                                CASE WHEN @pLangCd = 'en-gb' THEN rqAgent.wEName
                                     ELSE rqAgent.wCName
                                END AS wReqAgentCodeByName
                       FROM     dbo.eBooking eb
                                INNER JOIN ( SELECT *
                                             FROM   dbo.eBookingHotel bh
                                             WHERE  ( @pBookingStatus IS NULL
                                                      OR @pBookingStatus = ''
                                                      OR @pBookingStatus = ' '
                                                      OR wBookingStatus = @pBookingStatus
                                                    )
                                           ) ebh ON ebh.wBookingRid = eb.RowID
                                LEFT JOIN ( SELECT  *
                                            FROM    dbo.eHotelRequest hr
                                            WHERE   ( @pBookingStatus IS NULL
                                                      OR @pBookingStatus = ''
                                                      OR @pBookingStatus = ' '
                                                      OR wStatus = @pBookingStatus
                                                    )
                                          ) hr ON hr.RowID = ebh.wRequestRid
                                INNER JOIN dbo.mServiceCounter sc ON sc.RowID = eb.wDebitCounterRid
                                INNER JOIN [RollsMary].[dbo].[mAgent] daAgent ON daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn
						  LEFT JOIN [RollsMary].[dbo].[mAgent] rqAgent ON rqAgent.wAgentCodeIn = eb.wReqAgentCodeIn
                                LEFT JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = ebh.wUpdBy
                                LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = ebh.wCrtBy
                                LEFT JOIN @vData_DebitCounterRid v ON v.SelectionItem = eb.wDebitCounterRid
                       WHERE    ( @pRefNo = ''
                                  OR @pRefNo = eb.wRefNo
                                )
                                AND ( @pRegion = ''
                                      OR @pRegion = ebh.wRegion
                                    )
                                AND ( @vDebitCounterRidCount <= 0
                                      OR v.SelectionItem IS NOT NULL
                                    )
                                AND ( @pDebitAgentCodeIn = ''
                                      OR @pDebitAgentCodeIn = eb.wDebitAgentCodeIn
                                    )
                                AND ( @pFromStartDate <= ebh.wStartDate
                                      AND @pToStartDate >= ebh.wEndDate
                                    )
                                AND ( @pFromEndDate <= ebh.wEndDate
                                      AND @pToEndDate >= ebh.wEndDate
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
            ORDER BY CASE WHEN CHARINDEX('||', @pSort) = 1 THEN tResult.wCrtDt
                     END DESC ,
                    CASE WHEN CHARINDEX('||', @pSort) = 1 THEN tResult.wRefNo
                    END DESC
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
	FETCH NEXT @pPageSize ROWS ONLY;
    END;