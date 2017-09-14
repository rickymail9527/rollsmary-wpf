CREATE PROCEDURE [spq].[GetSpaDetail]
    @pwStatus VARCHAR(1) ,
    @pwLangCd VARCHAR(10) ,
    @pPageSize INT = 999 ,
    @pPageNum INT = 1
AS
    BEGIN  
-- SET NOCOUNT ON added to prevent extra result sets from  
-- interfering with SELECT statements.  
        SET NOCOUNT ON;
        WITH    tResult
                  AS ( SELECT DISTINCT
                                MS.RowID ,
                                MS.wName ,
                                MS.wPhone ,
                                MS.wPhone AS wPhoneNo ,
         --(CASE WHEN MS.wPhone < 1 THEN '' ELSE CAST(MS.wPhone AS VARCHAR(30)) END) AS wPhoneNo,
                                MS.wHotelRid ,
                                mh.wCode ,
                                MS.wAddress ,
                                MS.wWorkHours ,
                                MS.wRemark ,
                                MS.wStatus ,
                                MS.wSeqNo ,
                                MS.wCrtDt ,
                                MS.wCrtBy ,
                                MS.wUpdDt ,
                                MS.wUpdBy ,
                                mh.wName wTitle ,
                                CASE WHEN @pwLangCd = 'en-gb' THEN usr.wName
                                     ELSE usr.wCName
                                END AS wUpdByCName ,
                                CASE WHEN @pwLangCd = 'en-gb' THEN crusr.wName
                                     ELSE crusr.wCName
                                END AS wCreatedByCName ,
                                CASE WHEN MS.wHotelRid = MS.RowID THEN 1
                                     ELSE 0
                                END AS wIsAgentHotel
                       FROM     dbo.mSpa MS
                                INNER JOIN mLookUp lupr ON lupr.wStatus = lupr.wStatus
                                                           AND lupr.wType = 'REGION'
                                                           AND lupr.wLangCd = @pwLangCd
                                LEFT JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = MS.wUpdBy
                                LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = MS.wCrtBy
                                LEFT JOIN mHotel mh ON mh.RowID = MS.wHotelRid
                       WHERE    ( @pwStatus = ''
                                  OR @pwStatus IS NULL
                                  OR @pwStatus = MS.wStatus
                                )    
  --AND  
  --( @pwLangCd = ''   
  -- OR  @pwLangCd IS NULL  
  --OR   @pwLangCd = mh.wLangCd)  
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