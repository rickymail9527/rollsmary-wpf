CREATE PROCEDURE [spq].[GetRoomAllotmentDailyRecord]
    (
      @pwHotelRid BIGINT = NULL ,
      @pwFromDate DATE = NULL ,
      @pwToDate DATE = NULL ,
      @pwRoomRid BIGINT = NULL ,
      @pwAllotmentGroupRid BIGINT = NULL ,
      @pwServiceCounterRid BIGINT = NULL ,
      @pwStatus CHAR(1) = '' ,
      @pPageSize INT = 999 ,
      @pPageNum INT = 1 ,
      @pwLangCd VARCHAR(10) = 'en-gb'
    )
AS
    BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from
-- interfering with SELECT statements.
        SET NOCOUNT ON;
        IF @pwServiceCounterRid IS NULL
            BEGIN
                WITH    tResult
                          AS ( SELECT   AHD.RowId ,
                                        AHD.wAllotmentGroupRid ,
                                        MHT.wName AS wHotelName ,
                                        MHTR.wName AS wHotelRoomName ,
                                        ALT.wName AS wAllotmentGroupName ,
                                        wDate ,
                                        AHD.wCurrCode ,
                                        wRoomPrice ,
                                        wBreakfastPrice ,
                                        wRoomCost ,
                                        wIsCustomized ,
                                        AHD.wStatus ,
										(CASE WHEN AHD.wStatus = 'A'THEN 'P'
                                             ELSE 'C' END) AS wAllotmentStatus,
                                        AHD.wCrtDt ,
                                        AHD.wCrtBy ,
                                        AHD.wUpdDt ,
                                        AHD.wUpdBy ,
                                        AHD.wAllotmentQty ,
                                        AHD.wBookedQty ,
                                        AHD.wExtraQty ,
                                        LUPCUR.wTitle AS wCurrencyName ,
                                        ( AHD.wAllotmentQty + AHD.wExtraQty )
                                        - AHD.wBookedQty AS wRoomsLeft ,
                                        CASE WHEN @pwLangCd = 'en-gb'
                                             THEN USR.wName
                                             ELSE USR.wCName
                                        END AS wUpdByCName ,
                                        CASE WHEN @pwLangCd = 'en-gb'
                                             THEN CRUSR.wName
                                             ELSE CRUSR.wCName
                                        END AS wCreatedByCName
                               FROM     ( SELECT    *
                                          FROM      dbo.eAllotmentHotelDaily (NOLOCK)
                                          WHERE     ( @pwStatus = ''
                                                      OR @pwStatus IS NULL
                                                      OR wStatus = @pwStatus
                                                    )
                                                    AND ( @pwFromDate IS NULL
                                                          OR wDate >= @pwFromDate
                                                        )
                                                    AND ( @pwToDate IS NULL
                                                          OR wDate <= @pwToDate
                                                        )
                                                    AND ( @pwRoomRid IS NULL
                                                          OR wRoomRid = @pwRoomRid
                                                        )
                                                    AND ( @pwAllotmentGroupRid IS NULL
                                                          OR wAllotmentGroupRid = @pwAllotmentGroupRid
                                                        )
                                        ) AHD
                                        INNER JOIN ( SELECT *
                                                     FROM   dbo.mHotelRoom (NOLOCK)
                                                     WHERE  ( @pwRoomRid IS NULL
                                                              OR RowID = @pwRoomRid
                                                            )
                                                   ) MHTR ON MHTR.RowID = AHD.wRoomRid
                                        INNER JOIN ( SELECT *
                                                     FROM   mHotel (NOLOCK)
                                                     WHERE  ( @pwHotelRid IS NULL
                                                              OR RowID = @pwHotelRid
                                                            )
                                                   ) MHT ON MHT.RowID = MHTR.wHotelRid
                                        INNER JOIN ( SELECT *
                                                     FROM   dbo.mAllotmentGroup (NOLOCK)
                                                     WHERE  ( @pwAllotmentGroupRid IS NULL
                                                              OR RowID = @pwAllotmentGroupRid
                                                            )
                                                   ) ALT ON ALT.RowID = AHD.wAllotmentGroupRid
                                        LEFT JOIN RollsMary.dbo.mUsr (NOLOCK) USR ON USR.RowID = AHD.wUpdBy
                                        LEFT JOIN RollsMary.dbo.mUsr (NOLOCK) CRUSR ON CRUSR.RowID = AHD.wCrtBy
                                        LEFT JOIN ( SELECT  *
                                                    FROM    dbo.mLookUp (NOLOCK)
                                                    WHERE   wType = 'CURRENCY'
                                                            AND wLangCd = @pwLangCd
                                                  ) LUPCUR ON LUPCUR.wCode = AHD.wCurrCode
                             ),
                        tCount
                          AS ( SELECT   wRecordCount = COUNT(*)
                               FROM     tResult
                             )
                    SELECT  tResult.* ,
                            wRecordCount
                    FROM    tResult ,
                            tCount
                    ORDER BY wDate DESC
                            OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
	FETCH NEXT @pPageSize ROWS ONLY;
            END;
        ELSE
            BEGIN
                WITH    tResult
                          AS ( SELECT   AHD.RowId ,
                                        AHD.wAllotmentGroupRid ,
                                        MHT.wName AS wHotelName ,
                                        MHTR.wName AS wHotelRoomName ,
                                        ALT.wName AS wAllotmentGroupName ,
                                        wDate ,
                                        AHD.wCurrCode ,
                                        wRoomPrice ,
                                        wBreakfastPrice ,
                                        wRoomCost ,
                                        wIsCustomized ,
                                        AHD.wStatus ,
                                        AHD.wCrtDt ,
                                        AHD.wCrtBy ,
                                        AHD.wUpdDt ,
                                        AHD.wUpdBy ,
                                        AHD.wAllotmentQty ,
                                        AHD.wBookedQty ,
                                        AHD.wExtraQty ,
                                        LUPCUR.wTitle AS wCurrencyName ,
                                        ( AHD.wAllotmentQty + AHD.wExtraQty )
                                        - AHD.wBookedQty AS wRoomsLeft ,
                                        CASE WHEN @pwLangCd = 'en-gb'
                                             THEN USR.wName
                                             ELSE USR.wCName
                                        END AS wUpdByCName ,
                                        CASE WHEN @pwLangCd = 'en-gb'
                                             THEN CRUSR.wName
                                             ELSE CRUSR.wCName
                                        END AS wCreatedByCName
                               FROM     ( SELECT    *
                                          FROM      dbo.eAllotmentHotelDaily (NOLOCK)
                                          WHERE     ( @pwStatus = ''
                                                      OR @pwStatus IS NULL
                                                      OR wStatus = @pwStatus
                                                    )
                                                    AND ( @pwFromDate IS NULL
                                                          OR wDate >= @pwFromDate
                                                        )
                                                    AND ( @pwToDate IS NULL
                                                          OR wDate <= @pwToDate
                                                        )
                                                    AND ( @pwRoomRid IS NULL
                                                          OR wRoomRid = @pwRoomRid
                                                        )
                                                    AND ( @pwAllotmentGroupRid IS NULL
                                                          OR wAllotmentGroupRid = @pwAllotmentGroupRid
                                                        )
                                        ) AHD
                                        INNER JOIN ( SELECT *
                                                     FROM   dbo.mHotelRoom (NOLOCK)
                                                     WHERE  ( @pwRoomRid IS NULL
                                                              OR RowID = @pwRoomRid
                                                            )
                                                   ) MHTR ON MHTR.RowID = AHD.wRoomRid
                                        INNER JOIN ( SELECT *
                                                     FROM   mHotel (NOLOCK)
                                                     WHERE  ( @pwHotelRid IS NULL
                                                              OR RowID = @pwHotelRid
                                                            )
                                                   ) MHT ON MHT.RowID = MHTR.wHotelRid
                                        INNER JOIN ( SELECT *
                                                     FROM   dbo.mAllotmentGroup (NOLOCK)
                                                     WHERE  ( @pwAllotmentGroupRid IS NULL
                                                              OR RowID = @pwAllotmentGroupRid
                                                            )
                                                   ) ALT ON ALT.RowID = AHD.wAllotmentGroupRid
                                        INNER JOIN ( SELECT *
                                                     FROM   dbo.mAllotmentGroupDtl (NOLOCK)
                                                     WHERE  wCounterRid = @pwServiceCounterRid
                                                   ) ALTDTL ON ALTDTL.wAllotmentGroupRid = ALT.RowID
                                        LEFT JOIN RollsMary.dbo.mUsr (NOLOCK) USR ON USR.RowID = AHD.wUpdBy
                                        LEFT JOIN RollsMary.dbo.mUsr (NOLOCK) CRUSR ON CRUSR.RowID = AHD.wCrtBy
                                        LEFT JOIN ( SELECT  *
                                                    FROM    dbo.mLookUp (NOLOCK)
                                                    WHERE   wType = 'CURRENCY'
                                                            AND wLangCd = @pwLangCd
                                                  ) LUPCUR ON LUPCUR.wCode = AHD.wCurrCode
                             ),
                        tCount
                          AS ( SELECT   wRecordCount = COUNT(*)
                               FROM     tResult
                             )
                    SELECT  tResult.* ,
                            wRecordCount
                    FROM    tResult ,
                            tCount
	--ORDER BY wHotelName,wHotelRoomName,wAllotmentGroupName,wDate
                    ORDER BY wDate DESC
                            OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
	FETCH NEXT @pPageSize ROWS ONLY;
            END;

    END;