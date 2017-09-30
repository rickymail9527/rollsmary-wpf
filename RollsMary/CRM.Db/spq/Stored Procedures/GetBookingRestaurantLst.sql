
CREATE PROCEDURE [spq].[GetBookingRestaurantLst]
    (
      @pRefNo VARCHAR(30) ,
      @pFromDt DATETIME2 ,
      @pToDt DATETIME2 ,
      @pDebitCounterRidXML XML ,
      @pDebitAgentCodeIn VARCHAR(14) ,
      @pDebitDt DATETIME2 ,
      @pReqDeptCd VARCHAR(30) ,
      @pFollowUpDeptCd VARCHAR(30) ,
      @pBookingRid BIGINT ,
      @pReqAgentCodeIn AS VARCHAR(14) ,
      @pBookingDt AS DATETIME2 ,
      @pBookingStatusXML AS XML ,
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

        DECLARE @vFromDebitDt DATETIME2 = '0001-01-01' ,
            @vToDebitDt DATETIME2 = '9999-12-31' ,
            @vFromBookingDt DATETIME2 = '0001-01-01' ,
            @vToBookingDt DATETIME2 = '9999-12-31' ,
            @vDebitCounterRidCount INT ,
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
        SET @pFromDt = ISNULL(@pFromDt, '0001-01-01');
        SET @pToDt = ISNULL(@pToDt, '9999-12-31');  		  
        SET @pDebitAgentCodeIn = ISNULL(@pDebitAgentCodeIn, '');
        IF @pDebitDt IS NOT NULL
            BEGIN
                SET @vFromDebitDt = @pDebitDt;                                    
                SET @vToDebitDt = DATEADD(dd, 1, @pDebitDt);                                  
            END;
        SET @pReqDeptCd = ISNULL(@pReqDeptCd, '');
        SET @pFollowUpDeptCd = ISNULL(@pFollowUpDeptCd, '');
        SET @pReqAgentCodeIn = ISNULL(@pReqAgentCodeIn, '');
        IF @pBookingDt IS NOT NULL
            BEGIN
                SET @vFromBookingDt = @pBookingDt;
                SET @vToBookingDt = DATEADD(dd, 1, @pBookingDt);
            END;
        SET @pLangCd = LOWER(ISNULL(@pLangCd, 'en-GB'));
        SET @pPageSize = ISNULL(@pPageSize, 999);
        SET @pPageNum = ISNULL(@pPageNum, 1);
        SET @pBookingRid = ISNULL(@pBookingRid, 0);
        SET @pSort = CASE WHEN ISNULL(@pSort, '') = '' THEN '|wDebitDt_DESC|'
                          ELSE @pSort
                     END;
           
        WITH    tResult
                  AS ( SELECT   erb.[RowID] ,
                                erb.[wBookingRid] ,
                                erb.[wRestaurantRid] ,
                                erb.[wNoOfPpl] ,
                                erb.[wCrtBy] ,
                                erb.[wCrtDt] ,
                                erb.[wUpdDt] ,
                                erb.[wUpdBy] ,
                                erb.[wBookingStatus] ,
                                erb.[wUnqualifiedRid] ,
                                erb.[wBookingDt] ,
                                eb.[wDebitDt] ,
                                eb.[wRefNo] ,
                                eb.[wDebitCounterRid] AS wDebitServiceCounter ,
                                eb.[wReqDepartment] ,
                                eb.[wReqCounterRid] AS wRequestedServiceCounterid ,
                                daAgent.[wAgentCodeIn] ,
                                daAgent.[wAgentCode_Display] ,
                                mrs.[wName] AS wRestName ,
                                sc.[wName] AS wDebitServiceCounterName ,
                                scr.[wName] AS wRequestedServiceCounter ,
                                CASE WHEN @pLangCd = 'en-gb' THEN usr.[wName]
                                     ELSE usr.[wCName]
                                END AS wUpdByCName ,
                                CASE WHEN @pLangCd = 'en-gb' THEN crusr.[wName]
                                     ELSE crusr.[wCName]
                                END AS wCreatedByCName ,
                                rqAgent.[wAgentCode_Display] AS wReqAgentCode_Display ,
                                CASE WHEN @pLangCd = 'en-gb' THEN rqusr.[wName]
                                     ELSE rqusr.[wCName]
                                END AS wReqUserRidByCName ,
                                eb.[wDeptFollwedCd] ,
                                CASE WHEN @pLangCd = 'en-gb' THEN sfusr.[wName]
                                     ELSE sfusr.[wCName]
                                END AS wStaffFollwedRidByCName ,
                                eb.[wAsstBooker] ,
                                eb.[wAssBookerTel] ,
                                erb.[wReserveName] ,
                                erb.[wReservePhoneNo] ,
                                erb.[wDiningArea] ,
                                erb.[wIsMinCharge] ,
                                erb.[wMinCharge] ,
                                erb.[wRemark] ,
                                CASE WHEN @pLangCd = 'en-gb' THEN daAgent.wEName
                                     ELSE daAgent.wCName
                                END AS wAgentCodeByName ,
                                CASE WHEN @pLangCd = 'en-gb' THEN rqAgent.wEName
                                     ELSE rqAgent.wCName
                                END AS wReqAgentCodeByName ,
                                CASE WHEN @pLangCd = 'en-gb' THEN mec.wEName
                                     ELSE mec.wCName
                                END AS wEventCodeByName
                       FROM     ( SELECT    *
                                  FROM      dbo.eBookingRestaurant br
                                  WHERE     ( @pBookingRid < 1
                                              OR wBookingRid = @pBookingRid
                                            )
                                ) erb
                                INNER JOIN dbo.eBooking eb ON eb.RowID = erb.wBookingRid
                                LEFT JOIN dbo.eBookingTravelPackage ebtp ON ebtp.RowID = eb.wTravePkgRid
                                INNER JOIN dbo.mServiceCounter sc ON sc.RowID = eb.wDebitCounterRid
                                LEFT JOIN dbo.mServiceCounter scr ON scr.RowID = eb.wReqCounterRid
                                INNER JOIN [RollsMary].[dbo].[mAgent] daAgent ON daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn
                                INNER JOIN [RollsMary].[dbo].[mAgent] rqAgent ON rqAgent.wAgentCodeIn = eb.wReqAgentCodeIn
                                LEFT JOIN dbo.[mRestaurant] mrs ON mrs.RowID = erb.wRestaurantRid
                                LEFT JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = erb.wUpdBy
                                LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = erb.wCrtBy
                                LEFT JOIN [RollsMary].[dbo].[mUsr] rqusr ON rqusr.RowID = eb.wReqUserRid
                                LEFT JOIN [RollsMary].[dbo].[mUsr] sfusr ON sfusr.RowID = eb.wStaffFollwedRid
                                LEFT JOIN dbo.mEventCode mec ON mec.RowID = eb.wEventCodeRid
                                LEFT JOIN @vData_DebitCounterRid v ON v.SelectionItem = eb.wDebitCounterRid
                                LEFT JOIN @vData_BookingStatus vs ON vs.SelectionItem = erb.wBookingStatus
                       WHERE    ( @pRefNo = ''
                                  OR @pRefNo = eb.wRefNo
                                )
                                AND ( @vFromDebitDt <= eb.wDebitDt
                                      AND @vToDebitDt >= eb.wDebitDt
                                    )
                                AND ( @vDebitCounterRidCount <= 0
                                      OR v.SelectionItem IS NOT NULL
                                    )
                                AND ( @pDebitAgentCodeIn = ''
                                      OR @pDebitAgentCodeIn = eb.wDebitAgentCodeIn
                                    )
                                AND ( @pReqDeptCd = ''
                                      OR @pReqDeptCd = eb.wReqDepartment
                                    )
                                AND ( @pFollowUpDeptCd = ''
                                      OR @pFollowUpDeptCd = eb.wDeptFollwedCd
                                    )
                                AND ( @vBookingStatusCount <= 0
                                      OR vs.SelectionItem IS NOT NULL
                                    )
                                AND ( @pReqAgentCodeIn = ''
                                      OR @pReqAgentCodeIn = eb.wReqAgentCodeIn
                                    )
                                AND ( @pFromDt <= erb.wCrtDt
                                      AND @pToDt >= erb.wCrtDt
                                    )
                                AND ( @vFromBookingDt <= erb.wBookingDt
                                      AND @vToBookingDt >= erb.wBookingDt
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
            ORDER BY CASE WHEN CHARINDEX('|wRefNo_DESC|', @pSort) = 1 THEN tResult.wRefNo
                     END DESC ,
                    CASE WHEN CHARINDEX('|wRefNo|', @pSort) = 1 THEN tResult.wRefNo
                    END ,
                    CASE WHEN CHARINDEX('|wDebitDt_DESC|', @pSort) = 1 THEN tResult.wDebitDt
                    END DESC ,
                    CASE WHEN CHARINDEX('|wDebitDt|', @pSort) = 1 THEN tResult.wDebitDt
                    END ,
                    CASE WHEN CHARINDEX('|wBookingDt_DESC|', @pSort) = 1 THEN tResult.wBookingDt
                    END DESC ,
                    CASE WHEN CHARINDEX('|wBookingDt|', @pSort) = 1 THEN tResult.wBookingDt
                    END
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS  
		FETCH NEXT @pPageSize ROWS ONLY
        OPTION  ( RECOMPILE );
    END;