CREATE PROCEDURE [spq].[GetHotelRoomPricing]
    (
      @pHotelRid BIGINT ,
      @pwStatus CHAR(1) ,
      @pwLangCd VARCHAR(10) = 'en-GB' ,
      @pPageSize INT = 999 ,
      @pPageNum INT = 1
    )
AS
    BEGIN

	-- SET NOCOUNT ON added to prevent extra result sets from

	-- interfering with SELECT statements.

        SET NOCOUNT ON;

		SET @pHotelRid = ISNULL(@pHotelRid, 0);

    -- Insert statements for procedure here

        WITH    tResult
                  AS ( SELECT   mhrp.RowID ,
                                mhr.wHotelRid ,
                                mhrp.wHotelRoomRid ,
                                mh.wName wHotelName ,
                                mhr.wName ,
                                mhrp.wIsSpecialDate wIsSpecialPeriod ,
                                mhrp.wStartDate ,
                                mhrp.wEndDate ,
                                mhrp.wCurrCode ,
                                LUPCUR.wTitle AS wCurrencyName ,
                                mhrp.wSunRoomPrice ,
                                mhrp.wMonRoomPrice ,
                                mhrp.wTueRoomPrice ,
                                mhrp.wWedRoomPrice ,
                                mhrp.wThuRoomPrice ,
                                mhrp.wFriRoomPrice ,
                                mhrp.wSatRoomPrice ,
                                mhrp.wSunRoomCost ,
                                mhrp.wMonRoomCost ,
                                mhrp.wTueRoomCost ,
                                mhrp.wWedRoomCost ,
                                mhrp.wThuRoomCost ,
                                mhrp.wFriRoomCost ,
                                mhrp.wSatRoomCost ,
                                mhrp.wSunBreakfastPrice ,
                                mhrp.wMonBreakfastPrice ,
                                mhrp.wTueBreakfastPrice ,
                                mhrp.wWedBreakfastPrice ,
                                mhrp.wThuBreakfastPrice ,
                                mhrp.wFriBreakfastPrice ,
                                mhrp.wSatBreakfastPrice ,
                                mhrp.wSeqNo ,
                                mhrp.wCrtDt ,
                                mhrp.wCrtBy ,
                                mhrp.wUpdDt ,
                                mhrp.wUpdBy ,
                                mhrp.wStatus ,
                                CASE WHEN @pwLangCd = 'en-gb' THEN usr.wName
                                     ELSE usr.wCName
                                END AS wUpdByCName ,
                                CASE WHEN @pwLangCd = 'en-gb' THEN crusr.wName
                                     ELSE crusr.wCName
                                END AS wCreatedByCName
                       FROM     dbo.eHotelRoomPricing mhrp
                                INNER JOIN mHotelRoom mhr ON mhrp.wHotelRoomRid = mhr.RowID
                                                             AND mhr.wStatus = 'A'
                                INNER JOIN mHotel mh ON mh.RowID = mhr.wHotelRid
                                                        AND mh.wStatus = 'A'
                                LEFT JOIN dbo.mLookUp LUPCUR ON LUPCUR.wCode = mhrp.wCurrCode
                                                              AND LUPCUR.wType = 'CURRENCY'
                                                              AND LUPCUR.wLangCd = @pwLangCd
                                INNER JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = mhrp.wUpdBy
                                INNER JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = mhrp.wCrtBy
                       WHERE    ( @pwStatus = ''
                                  OR @pwStatus IS NULL
                                  OR @pwStatus = mhrp.wStatus
                                )
								AND ( @pHotelRid = 0
									  OR @pHotelRid = mhr.wHotelRid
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
            ORDER BY wCrtDt DESC
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS

		  FETCH NEXT @pPageSize ROWS ONLY;



    END;