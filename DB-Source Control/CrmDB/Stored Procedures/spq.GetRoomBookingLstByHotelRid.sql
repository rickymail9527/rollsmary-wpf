SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetRoomBookingLstByHotelRid]
    (
      @pBookingHotelRid BIGINT ,
      @pBookingRid BIGINT ,
      @pLangCd VARCHAR(10) 
	)
AS
    BEGIN
        SET NOCOUNT ON;

        SET @pBookingHotelRid = ISNULL(@pBookingHotelRid, 0);
        SET @pBookingRid = ISNULL(@pBookingRid, 0);
        SET @pLangCd = LOWER(ISNULL(@pLangCd, 'en-GB'));
		
		SELECT    
		    ROW_NUMBER() OVER ( ORDER BY r.RowID ) AS wSeqNo,
			r.RowID ,
            r.wBookingRid ,
			ISNULL(hr.wRequestNo, '') AS wRequestNo ,
			ISNULL(mh.wName, '') AS wHotelName ,
			ISNULL(mh.wIsBase, '') wIsBase ,
			r.wUseAgencyAllotment ,
			r.wOrderNo ,
			ISNULL(mhr.wName, '') AS wHotelRoomName ,
			r.wRoomNo ,
			r.wCurrCode ,
			r.wGetKeyPasscode ,
			r.wHasClientGetKey ,
			r.wStartDate ,
			r.wEndtDate ,
			r.wDayOfStay ,
			dbo.fnGetPersonNamesByRoomBookingID(r.RowID, @pLangCd) AS wClient ,
			r.wBookingStatus ,
			wUpdByCName= CASE WHEN @pLangCd = 'en-gb' THEN usr.wName ELSE usr.wCName END ,
			r.wUpdDt,
			r.wHotelRid,
			r.wSeqNo AS wBookingSeqNo  ,
			eb.wRefNo ,
			r.wTotalAmount ,
			eb.wAsstBooker 
		FROM dbo.eBookingRoom  r
		INNER JOIN dbo.eBookingHotel ebh ON ebh.RowID = r.wHotelBookingRid
		LEFT JOIN dbo.eBooking eb ON eb.RowID = r.wBookingRid
		LEFT JOIN RollsMary.dbo.mUsr usr ON usr.RowID = r.wUpdBy
		LEFT JOIN dbo.mHotel mh ON mh.RowID = r.wHotelRid
		LEFT JOIN dbo.mHotelRoom mhr ON mhr.RowID = r.wHotelRoomRid
		LEFT JOIN dbo.eHotelRequest hr ON hr.RowID = ebh.wRequestRid
		WHERE	r.wStatus = 'A'
		    AND(@pBookingHotelRid > 0 OR @pBookingRid > 0 )
		    AND ( ( @pBookingHotelRid <= 0 OR ebh.RowID = @pBookingHotelRid )
		    AND ( @pBookingRid <= 0 OR ebh.wBookingRid = @pBookingRid ));
    END;
GO
