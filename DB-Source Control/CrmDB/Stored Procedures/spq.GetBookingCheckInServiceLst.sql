SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetBookingCheckInServiceLst]
    @pRefNo                 VARCHAR(30) ,
    @pFromDebitDt           DATETIME2(7),
    @pToDebitDt             DATETIME2(7),
    @pDebitCounterRidXML    XML ,
    @pReqDeptCode           VARCHAR(30) ,
    @pFollowUpDeptCode      VARCHAR(30) ,
    @pDebitAgentCodeIn      VARCHAR(14) ,
    @pReqAgentCodeIn        VARCHAR(14) ,
    @pSupplier              BIGINT ,
    @pFlightNo              VARCHAR(30) ,
    @pDepartDt              DATETIME2(7),
    @pArrivalTimeToG15nG16  DATETIME2(7),
    @pOrderNo               VARCHAR(20) ,
    @pVIPRoom               CHAR(1) ,
    @pPaymentMethod         VARCHAR(30) ,
    @pBookingStatusXML      XML ,
    @pSort                  VARCHAR(200) ,
    @pPageSize              INT ,
    @pPageNum               INT ,
    @pLangCd                VARCHAR(10)
AS
    BEGIN  
        SET NOCOUNT ON;

        DECLARE @vFromDepartDt              DATE = '0001-01-01' ,
                @vToDepartDt                DATE = '9999-12-31' ,
                @vFromArrivalTimeToG15nG16  DATE = '0001-01-01' ,
                @vToArrivalTimeToG15nG16    DATE = '9999-12-31' ,
                @vDebitCounterCount         INT ,
                @vBookingStatusCount        INT;

        CREATE TABLE #vFilter_DebitCounter ( RowID BIGINT PRIMARY KEY );
        CREATE TABLE #vFilter_BookingStatus ( wBookingStatus VARCHAR(5) PRIMARY KEY );

        INSERT INTO #vFilter_DebitCounter (RowID)
        SELECT tmp.RowID FROM (
            SELECT RowID = T.tmp.value('@SelectionItem', 'BIGINT')
            FROM @pDebitCounterRidXML.nodes('/DataSet/Record') T ( tmp )
        ) tmp WHERE tmp.RowID IS NOT NULL AND tmp.RowID > 0 GROUP BY tmp.RowID;

        INSERT INTO #vFilter_BookingStatus ( wBookingStatus )
        SELECT tmp.wBookingStatus FROM (
            SELECT wBookingStatus = T.tmp.value('@SelectionItem', 'VARCHAR(5)')
            FROM @pBookingStatusXML.nodes('/DataSet/Record') T(tmp)
        ) tmp WHERE tmp.wBookingStatus IS NOT NULL AND tmp.wBookingStatus <> '' GROUP BY tmp.wBookingStatus;

        SET @vDebitCounterCount = ( SELECT COUNT(1) FROM #vFilter_DebitCounter );
        SET @vBookingStatusCount = ( SELECT COUNT(1) FROM #vFilter_BookingStatus );

        SET @pRefNo             = NULLIF(@pRefNo, '');
        SET @pFromDebitDt       = ISNULL(@pFromDebitDt, '0001-01-01');
        SET @pToDebitDt         = ISNULL(@pToDebitDt, '9999-12-31');  
        SET @pReqDeptCode       = NULLIF(@pReqDeptCode, '');
        SET @pFollowUpDeptCode  = NULLIF(@pFollowUpDeptCode, '');
        SET @pDebitAgentCodeIn  = NULLIF(@pDebitAgentCodeIn, '');
        SET @pReqAgentCodeIn    = NULLIF(@pReqAgentCodeIn, '');
        SET @pSupplier          = IIF(@pSupplier <= 0, NULL, @pSupplier);
        SET @pFlightNo          = NULLIF(@pFlightNo, '');
        SET @pOrderNo           = NULLIF(@pOrderNo, '');
        SET @pVIPRoom           = NULLIF(@pVIPRoom, ' ');
        SET @pPaymentMethod     = NULLIF(@pPaymentMethod, '');
        SET @pSort              = ISNULL(NULLIF(@pSort, ''), '||');
        SET @pLangCd            = ISNULL(NULLIF(@pLangCd, ''), 'zh-TW');       
        SET @pPageSize          = ISNULL(IIF(@pPageSize <= 0, NULL, @pPageSize), 100);
        SET @pPageNum           = ISNULL(IIF(@pPageNum <= 0, NULL, @pPageNum), 1);

        IF @pDepartDt IS NOT NULL
        BEGIN
            SET @vFromDepartDt = CONVERT(DATE, @pDepartDt);
            SET @vToDepartDt = DATEADD(DAY, 1, @pDepartDt);
        END;

        IF @pArrivalTimeToG15nG16 IS NOT NULL
        BEGIN
            SET @vFromArrivalTimeToG15nG16 = CONVERT(DATE, @pArrivalTimeToG15nG16);
            SET @vToArrivalTimeToG15nG16 = DATEADD(DAY, 1, @pArrivalTimeToG15nG16);
        END;
        
        ;WITH tResult AS ( 
            SELECT  ecis.RowId ,
                    ecis.wBookingRid ,
                    wAgentCodeIn = eb.wDebitAgentCodeIn ,
                    daAgent.wAgentCode_Display ,
                    eb.wDebitDt ,
                    wCancelBy = ISNULL(eb.wCancelBy, -1),
                    wDebitServiceCounterName = daSC.wName ,
                    ecis.wOrderNo ,
                    tc.wTicCollPoint ,
                    wTicCollPointByName = mtc.wName ,
                    wTotalAmt ,
                    eb.wReqDepartment ,
                    eb.wRefNo ,
                    ecis.wArrivalTimeToG15nG16 ,
                    ecis.wVIPRoom ,
                    wQuantity = CONVERT(INT, ecis.wQuantity) ,
                    ecis.wFlightNo ,
                    ecis.wDepartDt ,
                    ecis.wCrtDt ,
                    ecis.wCrtBy ,
                    ecis.wUpdDt ,
                    ecis.wUpdBy ,
                    ecis.wBookingStatus ,
                    ecis.wPaymentMethod ,
                    wUpdByCName = IIF(@pLangCd = 'en-GB', usr.wName, usr.wCName),
                    wCreatedByCName = IIF(@pLangCd = 'en-GB', crusr.wName, crusr.wCName ),
                    ecis.wStatus ,
                    wRequestedServiceCounter = reqSC.wName ,
                    wReqUserRidByCName = IIF(@pLangCd = 'en-GB', rqusr.wName, rqusr.wCName),
                    eb.wDeptFollwedCd ,
                    wStaffFollwedRidByCName = IIF(@pLangCd = 'en-GB', sfusr.wName, sfusr.wCName),
                    wReqAgentCode_Display = reqAgent.wAgentCode_Display ,
                    eb.wAsstBooker ,
                    wClient = bm.wValue,
                    eb.wDepositAmt ,
                    wTravelAgencyRidByName = ta.wName ,
                    wAgentCodeByName = IIF(@pLangCd = 'en-GB', daAgent.wEName, daAgent.wCName),
                    wReqAgentCodeByName = IIF(@pLangCd = 'en-GB', reqAgent.wEName, reqAgent.wCName),
                    wEventCodeByName = IIF(@pLangCd = 'en-GB', mec.wEName, mec.wCName)
            FROM CRM.dbo.eBookingCheckInService ecis WITH(NOLOCK)
            INNER JOIN dbo.eBooking eb WITH(NOLOCK) ON eb.RowID = ecis.wBookingRid
            INNER JOIN RollsMary.dbo.mAgent daAgent WITH(NOLOCK) ON daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn
            LEFT JOIN RollsMary.dbo.mAgent reqAgent WITH(NOLOCK) ON reqAgent.wAgentCodeIn = eb.wReqAgentCodeIn
            INNER JOIN dbo.mServiceCounter daSC WITH(NOLOCK) ON daSC.RowID = eb.wDebitCounterRid
            LEFT JOIN dbo.mServiceCounter reqSC WITH(NOLOCK) ON reqSC.RowID = eb.wReqCounterRid
            LEFT JOIN dbo.eTicketCollection tc WITH(NOLOCK) ON tc.wBookingRid = ecis.wBookingRid
            LEFT JOIN dbo.mTicketCollectionPoint mtc WITH(NOLOCK) ON mtc.wCode = tc.wTicCollPoint
            LEFT JOIN dbo.mEventCode mec WITH(NOLOCK) ON mec.RowID = eb.wEventCodeRid
            LEFT JOIN dbo.mTravelAgency ta WITH(NOLOCK) ON ta.RowID = ecis.wSupplier
            LEFT JOIN stg.eBookingMisc bm WITH(NOLOCK) ON bm.wBookingRid = ecis.wBookingRid AND bm.wLangCd = @pLangCd AND bm.wItemCd = 'CUST_NAME'
            LEFT JOIN RollsMary.dbo.mUsr usr WITH(NOLOCK) ON usr.RowID = ecis.wUpdBy
            LEFT JOIN RollsMary.dbo.mUsr crusr WITH(NOLOCK) ON crusr.RowID = ecis.wCrtBy
            LEFT JOIN RollsMary.dbo.mUsr rqusr WITH(NOLOCK) ON rqusr.RowID = eb.wReqUserRid
            LEFT JOIN RollsMary.dbo.mUsr sfusr WITH(NOLOCK) ON sfusr.RowID = eb.wStaffFollwedRid
            LEFT JOIN #vFilter_DebitCounter v ON v.RowID = eb.wDebitCounterRid
            LEFT JOIN #vFilter_BookingStatus vs ON vs.wBookingStatus = ecis.wBookingStatus
            WHERE ( @pRefNo IS NULL OR @pRefNo = eb.wRefNo )
                AND (eb.wDebitDt BETWEEN @pFromDebitDt AND @pToDebitDt )
                AND ( @vDebitCounterCount = 0 OR v.RowID IS NOT NULL )
                AND ( @pReqDeptCode IS NULL OR @pReqDeptCode = eb.wReqDepartment )
                AND ( @pFollowUpDeptCode IS NULL OR @pFollowUpDeptCode = eb.wDeptFollwedCd )
                AND ( @pDebitAgentCodeIn IS NULL OR @pDebitAgentCodeIn = eb.wDebitAgentCodeIn )
                AND ( @pReqAgentCodeIn IS NULL OR @pReqAgentCodeIn = eb.wReqAgentCodeIn )
                AND ( @pSupplier IS NULL OR @pSupplier = ecis.wSupplier )
                AND ( @pFlightNo IS NULL OR @pFlightNo = ecis.wFlightNo )
                AND ( ecis.wDepartDt BETWEEN @vFromDepartDt AND @vToDepartDt)
                AND ( ecis.wArrivalTimeToG15nG16 BETWEEN @vFromArrivalTimeToG15nG16 AND @vToArrivalTimeToG15nG16 )
                AND ( @pOrderNo IS NULL OR @pOrderNo = ecis.wOrderNo )
                AND ( @pVIPRoom IS NULL OR @pVIPRoom = ecis.wVIPRoom )
                AND ( @pPaymentMethod IS NULL OR @pPaymentMethod = ecis.wPaymentMethod )
                AND ( @vBookingStatusCount = 0 OR vs.wBookingStatus IS NOT NULL )
        ),
        tCount AS ( 
            SELECT wRecordCount = COUNT(1) FROM tResult
        )

        SELECT  tResult.* ,
                wRecordCount
        FROM    tResult ,
                tCount
        ORDER BY CASE WHEN CHARINDEX('||', @pSort) = 1 THEN tResult.wDebitDt END DESC ,
                CASE WHEN CHARINDEX('||', @pSort) = 1 THEN tResult.wRefNo END DESC
        OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
		FETCH NEXT @pPageSize ROWS ONLY
        OPTION(RECOMPILE);            
    END;
GO
