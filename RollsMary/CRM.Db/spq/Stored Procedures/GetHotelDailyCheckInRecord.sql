CREATE PROCEDURE [spq].[GetHotelDailyCheckInRecord]
    @pStatus CHAR(1) = NULL ,
    @pHotelRid BIGINT = NULL ,
    @pFromDate DATE = NULL ,
    @pToDate DATE = NULL ,
    @pRoomRid BIGINT = NULL ,
    @pAllotmentGroupRid BIGINT = NULL ,
    @pLangCd VARCHAR(10) = 'en-GB' ,
    @pPageSize INT = 999 ,
    @pPageNum INT = 1
AS
    BEGIN
        SET NOCOUNT ON;
        WITH    tResult
                  AS ( SELECT   CAST(( CASE WHEN RBK.wHotelRoomRid < 1 THEN 1
                                            ELSE 0
                                       END ) AS BIT) AS IsAgencyRoom ,
                                CHK.RowID ,
                                CHK.wHotelRid ,
                                HTL.wName AS wHotelName ,
                                CHK.wBookingDate ,
                                CHK.wRoomBookingRid ,
                                CHK.wRoomNo ,
                                CHK.wExtraRoom ,
                                CHK.wIncludeBreakfast ,
                                CHK.wCrtBy ,
                                ALT.wName AS wAllotmentType ,
                                HM.wName AS wRoomType ,
                                CHK.wCost ,
                                CHK.wPrice ,
                                CHK.wCurrCode ,
                                CHK.wDismiss ,
                                CHK.wExtent ,
                                CHK.wStatus ,
                                CHK.wCrtDt ,
                                ( CASE WHEN @pLangCd = 'en-gb' THEN USR.wName
                                       ELSE USR.wCName
                                  END ) AS wUpdByCName ,
                                CHK.wUpdDt ,
                                CONCAT(EBK.wRefNo, '-',
                                       REPLICATE('0',
                                                 3 - LEN(RTRIM(RBK.wSeqNo)))
                                       + RTRIM(RBK.wSeqNo)) AS wRoomBookingRefNo
                       FROM     ( SELECT    *
                                  FROM      dbo.eHotelCheckIn (NOLOCK)
                                  WHERE     ( ISNULL(@pStatus, ' ') = ' '
                                              OR wStatus = @pStatus
                                            )
                                            AND ( @pAllotmentGroupRid IS NULL
                                                  OR wAllotmentGroupRid = @pAllotmentGroupRid
                                                )
                                            AND ( @pRoomRid IS NULL
                                                  OR wRoomRid = @pRoomRid
                                                )
                                            AND ( @pFromDate IS NULL
                                                  OR wBookingDate >= @pFromDate
                                                )
                                            AND ( @pToDate IS NULL
                                                  OR wBookingDate <= @pToDate
                                                )
                                            AND wStatus = 'A'
                                ) CHK
                                INNER JOIN ( SELECT *
                                             FROM   [dbo].[mHotel] (NOLOCK)
                                             WHERE  @pHotelRid IS NULL
                                                    OR RowID = @pHotelRid
                                           ) HTL ON HTL.RowID = CHK.wHotelRid
                                LEFT JOIN [dbo].[mAllotmentGroup] (NOLOCK) ALT ON ALT.RowID = CHK.wAllotmentGroupRid
                                LEFT JOIN [dbo].[mHotelRoom] HM ( NOLOCK ) ON HM.RowID = CHK.wRoomRid
                                INNER JOIN dbo.eBookingRoom (NOLOCK) RBK ON RBK.RowID = CHK.wRoomBookingRid
                                INNER JOIN dbo.eBookingHotel (NOLOCK) HOTEL ON HOTEL.RowID = RBK.wHotelBookingRid
                                                              AND HOTEL.wStatus = 'A'
                                INNER JOIN dbo.eBooking (NOLOCK) EBK ON EBK.RowID = HOTEL.wBookingRid
                                LEFT JOIN [RollsMary].[dbo].[mUsr] (NOLOCK) USR ON USR.RowID = CHK.wUpdBy
                     ),
                tCount
                  AS ( SELECT   COUNT(1) AS wRecordCount
                       FROM     tResult
                     )
            SELECT  tResult.* ,
                    wRecordCount
            FROM    tResult ,
                    tCount
            ORDER BY tResult.wCrtDt DESC
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
	FETCH NEXT @pPageSize ROWS ONLY
        OPTION  ( RECOMPILE );
    END;