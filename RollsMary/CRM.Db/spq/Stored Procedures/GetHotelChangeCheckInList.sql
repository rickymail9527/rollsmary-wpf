CREATE PROCEDURE [spq].[GetHotelChangeCheckInList]
(
    @pAction VARCHAR(10) = '',
    @pLangCd VARCHAR(10) = 'en-GB' ,
    @pPageSize INT = 999 ,
    @pPageNum INT = 1 
)
AS
    BEGIN  
        SET NOCOUNT ON;  
        
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

        SET @pAction = NULLIF(@pAction, '');
        SET @pLangCd = ISNULL(NULLIF(@pLangCd, ''), 'en-GB');

        WITH tResult AS (
            SELECT
                CNG.RowID ,
                CNG.wRoomBookingRid ,
                agnt.wAgentCode_Display ,
                h.wName ,
                bh.wIsAgentHotel ,
                BR.wBedType ,
                BR.wRoomNo ,
                UseAgencyAllotment = CAST(CNG.wUseExtraAllotment AS CHAR(1)) , 
                wReqStaff = IIF( @pLangCd = 'en-GB', USR.wName, USR.wCName),
                CNG.wAction  ,
                wAllotmentName = ag.wName ,
                CNG.wDayOfStay ,
                BR.wTotalAmount ,
                CNG.wNewStartDate ,
                CNG.wNewEndDate ,
                CNG.wOrderNo ,
                BR.wPaymentMethod  ,
                wReqDepartment = ebc.wReqDepartment ,
                CNG.wCrtDt ,
                CNG.wUpdDt ,
                CNG.wCurrCode ,
                wUpdBy = IIF( @pLangCd = 'en-GB', mUpdUsr.wName, mUpdUsr.wCName),
                wAgentCodeIn = eb.wReqAgentCodeIn ,
                wBookingNo = eb.wRefNo,
                CNG.wAmountChange ,
                wRequestDeptCd =ebc.wReqDepartment ,
                CNG.wBookingRid,
                br.wGetKeyMethod
            FROM dbo.eHotelChange AS CNG
            INNER JOIN dbo.eBookingRoom AS br ON br.RowID = CNG.wRoomBookingRid AND br.wStatus = 'A'
            INNER JOIN dbo.eBooking AS eb ON eb.RowID = BR.wBookingRid AND eb.wBookingType = 'ROOM'
            INNER JOIN dbo.eBookingHotel AS bh ON bh.RowID = br.wHotelBookingRid AND br.wStatus = 'A'
            INNER JOIN RollsMary.dbo.mAgent AS agnt ON agnt.wAgentCodeIn = eb.wDebitAgentCodeIn
            INNER JOIN dbo.eBooking AS ebc ON ebc.RowID = CNG.wBookingRid AND ebc.wBookingType = 'CHANGEHOTEL'
            LEFT JOIN dbo.mAllotmentGroup AS ag ON ag.RowID = BR.wAllotmentGroupRid
            LEFT JOIN dbo.mHotel AS h ON h.RowID = br.wHotelRid
            LEFT JOIN RollsMary.dbo.mUsr AS USR ON USR.RowID = ebc.wReqUserRid
            LEFT JOIN RollsMary.dbo.mUsr AS mUpdUsr ON mUpdUsr.RowID = CNG.wUpdBy
            WHERE ( @pAction IS NULL OR wAction = @pAction)
        ),
        tCount AS (
            SELECT wRecordCount = COUNT(1) FROM tResult
        )

        SELECT
            tResult.* ,
            wRecordCount
        FROM tResult , tCount
        ORDER BY tResult.wCrtDt DESC
        OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
        FETCH NEXT @pPageSize ROWS ONLY
        OPTION(RECOMPILE);
    END;