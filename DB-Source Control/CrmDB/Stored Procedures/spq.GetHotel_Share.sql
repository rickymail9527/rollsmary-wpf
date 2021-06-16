SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetHotel_Share]
    @pStatus CHAR(1) ,
    @pLangCd VARCHAR(10)
AS
    BEGIN
        SET NOCOUNT ON;
	
        SET @pStatus = NULLIF(@pStatus, ' ');
        SET @pLangCd = ISNULL(NULLIF(@pLangCd, ''), 'zh-TW');

        SELECT  RowID ,
                wCode ,
                wName ,
                wEname ,
                wJname ,
                wThname ,
                wKname ,
                wRegion,
                wDistrictCd ,
                wCurrCode ,
                wIsBase ,
                wAddress ,
                wRemark ,
                wSmsRemark ,
                wSeqNo ,
                wGetKeyMethod,
                wIsSunTrip,
                wDebitServiceCounter,
                wStatus,
                wIsSelected = CAST(0 AS BIT) ,
                wIsAllowedForDelete = CAST(1 AS BIT) ,
                wPriority = 0
        FROM dbo.mHotel
        WHERE @pStatus IS NULL 
            OR @pStatus = wStatus;
    END;
GO
