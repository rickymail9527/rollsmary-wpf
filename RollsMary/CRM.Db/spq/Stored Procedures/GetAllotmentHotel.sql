CREATE PROCEDURE [spq].[GetAllotmentHotel]
    (
      @pHotelRid BIGINT ,
      @pRoomRid BIGINT ,
      @pAllotmentGroupRid BIGINT ,
      @pIsSpecialDate CHAR(1) ,
      @pStartDate DATETIME2 ,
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

        DECLARE @vFromStartDate AS DATETIME2 = '0001-01-01' ,
            @vToStartDate AS DATETIME2 = '9999-12-31';

        SET @pHotelRid = ISNULL(@pHotelRid, 0);
        SET @pRoomRid = ISNULL(@pRoomRid, 0);
        SET @pAllotmentGroupRid = ISNULL(@pAllotmentGroupRid, 0);
        SET @pIsSpecialDate = ISNULL(@pIsSpecialDate, ' ');	  
        IF @pStartDate IS NOT NULL
            BEGIN
                SET @vFromStartDate = @pStartDate;
                SET @vToStartDate = DATEADD(dd, 1, @pStartDate);
            END;
        SET @pwStatus = ISNULL(@pwStatus, ' ');
	
    -- Insert statements for procedure here
	
        WITH    tResult
                  AS ( SELECT   raq.RowID ,
                                mh.wName wHotelName ,
                                mhr.wHotelRid ,
                                mhr.wName wRoomName ,
                                mra.wName wRoomAllotmentName ,--房間配額名稱
                                raq.wRoomRid ,
                                raq.wIsSpecialDate ,
                                raq.wStartDate AS wStartDt , -- Do not remove the alias which used for custom query
                                raq.wEndDate AS wEndDt , -- Do not remove the alias which used for custom query
                                raq.wStatus ,
                                raq.wSeqNo ,
                                raq.wCrtDt ,
                                raq.wCrtBy ,
                                raq.wUpdDt ,
                                raq.wUpdBy ,
                                wSunQty = ISNULL(mraqd.wSunQty, 0) ,
                                wMonQty = ISNULL(mraqd.wMonQty, 0) ,
                                wTueQty = ISNULL(mraqd.wTueQty, 0) ,
                                wWedQty = ISNULL(mraqd.wWedQty, 0) ,
                                wThuQty = ISNULL(mraqd.wThuQty, 0) ,
                                wFriQty = ISNULL(mraqd.wFriQty, 0) ,
                                wSatQty = ISNULL(mraqd.wSatQty, 0) ,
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
                                LEFT JOIN dbo.mAllotmentGroup mra ON mra.RowID = mraqd.wAllotmentGroupRid--房間配額名稱
                                LEFT JOIN RollsMary.dbo.mUsr usr ON usr.RowID = raq.wUpdBy
                                LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = raq.wCrtBy
                       WHERE    ( @pHotelRid = 0
                                  OR @pHotelRid = mhr.wHotelRid
                                )
                                AND ( @pRoomRid = 0
                                      OR @pRoomRid = raq.wRoomRid
                                    )
                                AND ( @pAllotmentGroupRid = 0
                                      OR @pAllotmentGroupRid = mraqd.wAllotmentGroupRid
                                    )
                                AND ( @pIsSpecialDate = ' '
                                      OR @pIsSpecialDate = raq.wIsSpecialDate
                                    )
                                AND ( @vFromStartDate <= raq.wStartDate
                                      AND @vToStartDate >= raq.wStartDate
                                    )
                                AND ( @pwStatus = ' '
                                      OR @pwStatus = raq.wStatus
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