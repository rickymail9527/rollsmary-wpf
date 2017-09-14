CREATE PROCEDURE [spq].[GetEventCode]
    (
      @pwStatus CHAR(1) ,
      @pwLangCd VARCHAR(10) = 'en-GB' ,
      @pPageSize INT = 999 ,
      @pPageNum INT = 1  
    )
AS
    BEGIN  
        SET NOCOUNT ON;  
        WITH    tResult
                  AS ( SELECT   mec.RowID ,
                                mec.wEventCode ,
                                mec.wCName ,
                                mec.wEName ,
                                mec.wStartDt ,
                                mec.wEndDt ,
                                mec.wRegion ,
                                mec.wYear ,
                                mec.wRemark ,
                                mec.wStatus ,
                                mec.wCrtDt ,
                                mec.wUpdDt ,
                                mec.wCrtBy ,
                                mec.wUpdBy ,
                                look.wTitle AS wRegionName ,
                                CASE WHEN @pwLangCd = 'en-gb' THEN usr.wName
                                     ELSE usr.wCName
                                END AS wUpdByCName ,
                                CASE WHEN @pwLangCd = 'en-gb' THEN crusr.wName
                                     ELSE crusr.wCName
                                END AS wCreatedByCName
                       FROM     mEventCode AS mec
                                LEFT JOIN [CRM].[dbo].[mLookUp] look ON look.wCode = mec.wRegion
                                                              AND look.wLangCd = @pwLangCd
                                                              AND look.wType = 'REGION'
                                LEFT JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = mec.wUpdBy
                                LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = mec.wCrtBy
                       WHERE    ( @pwStatus = ''
                                  OR @pwStatus = '\0'
                                  OR @pwStatus IS NULL
                                  OR @pwStatus = mec.wStatus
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
            ORDER BY wUpdDt DESC
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS  
   FETCH NEXT @pPageSize ROWS ONLY;  
    END;