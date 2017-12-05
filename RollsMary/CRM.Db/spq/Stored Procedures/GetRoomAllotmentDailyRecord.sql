CREATE PROCEDURE [spq].[GetRoomAllotmentDailyRecord]
    (
      @pHotelRid BIGINT = NULL ,
      @pFromDate DATE = NULL ,
      @pToDate DATE = NULL ,
      @pRoomRid BIGINT = NULL ,
      @pAllotmentGroupRid BIGINT = NULL ,
      @pServiceCounterRid BIGINT = NULL ,
      @pStatus CHAR(1) = '' ,
      @pPageSize INT = 999 ,
      @pPageNum INT = 1 ,
      @pLangCd VARCHAR(10) = 'en-gb'
    )
AS
    BEGIN
-- SET NOCOUNT ON added to prevent extra result sets from
-- interfering with SELECT statements.
        SET NOCOUNT ON;
        IF @pServiceCounterRid IS NULL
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
                                        CASE WHEN @pLangCd = 'en-gb'
                                             THEN USR.wName
                                             ELSE USR.wCName
                                        END AS wUpdByCName ,
                                        CASE WHEN @pLangCd = 'en-gb'
                                             THEN CRUSR.wName
                                             ELSE CRUSR.wCName
                                        END AS wCreatedByCName
                               FROM     ( SELECT    *
                                          FROM      dbo.eAllotmentHotelDaily (NOLOCK)
                                          WHERE     ( @pStatus = ''
                                                      OR @pStatus IS NULL
                                                      OR wStatus = @pStatus
                                                    )
                                                    AND ( @pFromDate IS NULL
                                                          OR wDate >= @pFromDate
                                                        )
                                                    AND ( @pToDate IS NULL
                                                          OR wDate <= @pToDate
                                                        )
                                                    AND ( @pRoomRid IS NULL
                                                          OR wRoomRid = @pRoomRid
                                                        )
                                                    AND ( @pAllotmentGroupRid IS NULL
                                                          OR wAllotmentGroupRid = @pAllotmentGroupRid
                                                        )
                                        ) AHD
                                        INNER JOIN ( SELECT *
                                                     FROM   dbo.mHotelRoom (NOLOCK)
                                                     WHERE  ( @pRoomRid IS NULL
                                                              OR RowID = @pRoomRid
                                                            )
                                                   ) MHTR ON MHTR.RowID = AHD.wRoomRid
                                        INNER JOIN ( SELECT *
                                                     FROM   mHotel (NOLOCK)
                                                     WHERE  ( @pHotelRid IS NULL
                                                              OR RowID = @pHotelRid
                                                            )
                                                   ) MHT ON MHT.RowID = MHTR.wHotelRid
                                        INNER JOIN ( SELECT *
                                                     FROM   dbo.mAllotmentGroup (NOLOCK)
                                                     WHERE  ( @pAllotmentGroupRid IS NULL
                                                              OR RowID = @pAllotmentGroupRid
                                                            )
                                                   ) ALT ON ALT.RowID = AHD.wAllotmentGroupRid
                                        LEFT JOIN RollsMary.dbo.mUsr (NOLOCK) USR ON USR.RowID = AHD.wUpdBy
                                        LEFT JOIN RollsMary.dbo.mUsr (NOLOCK) CRUSR ON CRUSR.RowID = AHD.wCrtBy
                                        LEFT JOIN ( SELECT  *
                                                    FROM    dbo.mLookUp (NOLOCK)
                                                    WHERE   wType = 'CURRENCY'
                                                            AND wLangCd = @pLangCd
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
                                        wAllotmentStatus = '', -- 比前面一个Select少一个字段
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
                                        CASE WHEN @pLangCd = 'en-gb'
                                             THEN USR.wName
                                             ELSE USR.wCName
                                        END AS wUpdByCName ,
                                        CASE WHEN @pLangCd = 'en-gb'
                                             THEN CRUSR.wName
                                             ELSE CRUSR.wCName
                                        END AS wCreatedByCName
                               FROM     ( SELECT    *
                                          FROM      dbo.eAllotmentHotelDaily (NOLOCK)
                                          WHERE     ( @pStatus = ''
                                                      OR @pStatus IS NULL
                                                      OR wStatus = @pStatus
                                                    )
                                                    AND ( @pFromDate IS NULL
                                                          OR wDate >= @pFromDate
                                                        )
                                                    AND ( @pToDate IS NULL
                                                          OR wDate <= @pToDate
                                                        )
                                                    AND ( @pRoomRid IS NULL
                                                          OR wRoomRid = @pRoomRid
                                                        )
                                                    AND ( @pAllotmentGroupRid IS NULL
                                                          OR wAllotmentGroupRid = @pAllotmentGroupRid
                                                        )
                                        ) AHD
                                        INNER JOIN ( SELECT *
                                                     FROM   dbo.mHotelRoom (NOLOCK)
                                                     WHERE  ( @pRoomRid IS NULL
                                                              OR RowID = @pRoomRid
                                                            )
                                                   ) MHTR ON MHTR.RowID = AHD.wRoomRid
                                        INNER JOIN ( SELECT *
                                                     FROM   mHotel (NOLOCK)
                                                     WHERE  ( @pHotelRid IS NULL
                                                              OR RowID = @pHotelRid
                                                            )
                                                   ) MHT ON MHT.RowID = MHTR.wHotelRid
                                        INNER JOIN ( SELECT *
                                                     FROM   dbo.mAllotmentGroup (NOLOCK)
                                                     WHERE  ( @pAllotmentGroupRid IS NULL
                                                              OR RowID = @pAllotmentGroupRid
                                                            )
                                                   ) ALT ON ALT.RowID = AHD.wAllotmentGroupRid
                                        INNER JOIN ( SELECT *
                                                     FROM   dbo.mAllotmentGroupDtl (NOLOCK)
                                                     WHERE  wCounterRid = @pServiceCounterRid
                                                   ) ALTDTL ON ALTDTL.wAllotmentGroupRid = ALT.RowID
                                        LEFT JOIN RollsMary.dbo.mUsr (NOLOCK) USR ON USR.RowID = AHD.wUpdBy
                                        LEFT JOIN RollsMary.dbo.mUsr (NOLOCK) CRUSR ON CRUSR.RowID = AHD.wCrtBy
                                        LEFT JOIN ( SELECT  *
                                                    FROM    dbo.mLookUp (NOLOCK)
                                                    WHERE   wType = 'CURRENCY'
                                                            AND wLangCd = @pLangCd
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