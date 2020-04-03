SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetHotelRequestDtlLst]
    @pHotelRequestRids  NVARCHAR(MAX) ,
    @pLangCd            VARCHAR(10)
AS
    BEGIN
        SET NOCOUNT ON;

		SET @pHotelRequestRids = ISNULL(@pHotelRequestRids, '');
		SET @pLangCd = ISNULL(NULLIF(@pLangCd, ''), 'zh-TW');

        SELECT  hrd.RowID ,
			    hrd.wHotelRequestRid,
			    hrd.wHotelCode ,
			    wServiceCounter = hrd.wCounterRid,
			    AssignedQty = wTotalProvideRoomQty ,
			    hrd.wSeqNo
		FROM dbo.eHotelRequestDtl hrd
		WHERE  CAST(hrd.wHotelRequestRid AS VARCHAR) IN (SELECT splitdata FROM dbo.Split(@pHotelRequestRids, ','))
    END;
GO
