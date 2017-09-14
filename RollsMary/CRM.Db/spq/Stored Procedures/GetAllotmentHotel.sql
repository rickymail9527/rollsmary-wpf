CREATE PROCEDURE [spq].[GetAllotmentHotel]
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
                  AS ( SELECT   raq.RowID ,
                                mh.wName wHotelName ,
                                mhr.wHotelRid ,
                                mhr.wName wRoomName ,
								mra.wName wRoomAllotmentName,--房間配額名稱
                                raq.wRoomRid ,
                                raq.wIsSpecialDate ,
                                raq.wStartDate ,
                                raq.wEndDate ,
                                raq.wStatus ,
                                raq.wSeqNo ,
                                raq.wCrtDt ,
                                raq.wCrtBy ,
                                raq.wUpdDt ,
                                raq.wUpdBy ,
                                wSunQty=isnull(mraqd.wSunQty, 0) ,
                                wMonQty=isnull(mraqd.wMonQty, 0) ,
                                wTueQty=isnull(mraqd.wTueQty, 0) ,
                                wWedQty=isnull(mraqd.wWedQty, 0) ,
                                wThuQty=isnull(mraqd.wThuQty, 0) ,
                                wFriQty=isnull(mraqd.wFriQty, 0) ,
                                wSatQty=isnull(mraqd.wSatQty, 0) ,
                                CASE WHEN @pwLangCd = 'en-gb' THEN usr.wName
                                     ELSE usr.wCName
                                END AS wUpdByCName ,
                                CASE WHEN @pwLangCd = 'en-gb' THEN crusr.wName
                                     ELSE crusr.wCName
                                END AS wCreatedByCName
                       FROM     dbo.eAllotmentHotel raq
                                INNER JOIN mHotelRoom mhr ON mhr.RowID = raq.wRoomRid
                                INNER JOIN mHotel mh ON mh.RowID = mhr.wHotelRid
                                LEFT JOIN dbo.eAllotmentHotelDtl mraqd ON raq.RowID = mraqd.wAllotmentHotelRid
								LEFT join dbo.mAllotmentGroup mra on mra.RowID = mraqd.wAllotmentGroupRid--房間配額名稱
                                LEFT JOIN RollsMary.dbo.mUsr usr ON usr.RowID = raq.wUpdBy
                                LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = raq.wCrtBy
                       WHERE    ( @pwStatus = ''
                                  OR @pwStatus IS NULL
                                  OR @pwStatus = raq.wStatus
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