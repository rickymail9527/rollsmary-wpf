
IF(SELECT COUNT(1) FROM dbo.mPrintoutAlign AS mpa WHERE wCompNo=-1 AND mpa.wTableName='Return_Aust') = 0
BEGIN
INSERT  INTO dbo.mPrintoutAlign
        ( wCompGroupID ,
          wCompNo ,
          wLineGrp ,
          wTableName ,
          wFieldName ,
          wLeft ,
          wTop ,
          wIsHeader ,
          wWidth ,
          wHeight ,
          wFontSize ,
          wConverter ,
          wConverterParam ,
          wStringFormat
        )
        SELECT  mpa.wCompGroupID ,
                -1 ,
                '' ,
                'Return_Aust' ,
                mpa.wFieldName ,
                mpa.wLeft ,
                mpa.wTop ,
                mpa.wIsHeader ,
                mpa.wWidth ,
                mpa.wHeight ,
                mpa.wFontSize ,
                mpa.wConverter ,
                mpa.wConverterParam ,
                mpa.wStringFormat
        FROM    dbo.mPrintoutAlign AS mpa
        WHERE   mpa.wTableName = 'marker'
                AND mpa.wCompNo = -1
END




IF(SELECT COUNT(1) FROM dbo.mPrintoutAlign AS mpa WHERE wCompNo=31 AND mpa.wTableName='Return_Aust') = 0
BEGIN
INSERT  INTO dbo.mPrintoutAlign
        ( wCompGroupID ,
          wCompNo ,
          wLineGrp ,
          wTableName ,
          wFieldName ,
          wLeft ,
          wTop ,
          wIsHeader ,
          wWidth ,
          wHeight ,
          wFontSize ,
          wConverter ,
          wConverterParam ,
          wStringFormat
        )
        SELECT  mpa.wCompGroupID ,
                31 ,
                '' ,
                'Return_Aust' ,
                mpa.wFieldName ,
                mpa.wLeft ,
                mpa.wTop ,
                mpa.wIsHeader ,
                mpa.wWidth ,
                mpa.wHeight ,
                mpa.wFontSize ,
                mpa.wConverter ,
                mpa.wConverterParam ,
                mpa.wStringFormat
        FROM    dbo.mPrintoutAlign AS mpa
        WHERE   mpa.wTableName = 'marker'
                AND mpa.wCompNo = -1
END