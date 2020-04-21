SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetHotelRequestDtl]
    @pHotelRequestID  BIGINT,
    @pCodes           NVARCHAR(MAX) ,
    @pLangCd          VARCHAR(10)
AS
    BEGIN
        SET NOCOUNT ON;

        SET @pHotelRequestID = IIF(@pHotelRequestID <= 0, NULL, @pHotelRequestID);
        SET @pCodes = ISNULL(@pCodes, '');
        SET @pLangCd = ISNULL(NULLIF(@pLangCd, ''), 'zh-TW');

        SELECT  hrd.RowID ,
				wHotelRid = h.RowID,
                hrd.wHotelCode ,
                hrd.wCounterRid ,
                HotelName = h.wName ,
                AssignedQty = wTotalProvideRoomQty ,
                hrd.wSeqNo ,
                IsVisible = CONVERT(BIT, 1),
				IsEnabledReject = CONVERT(BIT, 1)
        FROM dbo.mHotel h
        INNER JOIN dbo.eHotelRequestDtl hrd ON hrd.wHotelCode = h.wCode
        INNER JOIN mLookUp lupr ON lupr.wCode = h.wRegion AND lupr.wType = 'REGION' AND lupr.wLangCd = @pLangCd
        INNER JOIN mLookUp lupc ON lupc.wCode = h.wCurrCode AND lupc.wType = 'CURRENCY' AND lupc.wLangCd = @pLangCd
        WHERE h.wStatus = 'A'
            AND h.wCode IN ( SELECT splitdata FROM dbo.Split(@pCodes, ','))
            AND ( @pHotelRequestID IS NULL OR hrd.wHotelRequestRid = @pHotelRequestID )
			--不管是否拒絕派房都返回要求酒店
            --AND ( hrd.wIsReject = 'N' ) 
    END;
GO
