SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetHotel_Report]
      @pLangCd VARCHAR(10)
AS
    BEGIN
        SET @pLangCd = ISNULL(NULLIF(@pLangCd, ''), 'zh-TW');

        SELECT  mh.RowID ,
                mh.wCode ,
                mh.wName ,
                mh.wEname ,
                mh.wJname ,
                mh.wThname ,
                mh.wKname ,
                mh.wRegion,
                mh.wCurrCode ,
                mh.wIsBase ,
                mh.wSeqNo ,
                mh.wStatus
        FROM dbo.mHotel mh
        WHERE mh.wStatus = 'A';
    END
GO
