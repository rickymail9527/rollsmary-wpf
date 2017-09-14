CREATE PROCEDURE [spq].[GetShiftHandover]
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
                  AS ( SELECT   ms.RowID ,
                                ms.wShiftDt ,
                                ms.wDepartment ,
                                ms.wShiftRid ,
                                ms.wCounterRid ,
                                ms.wStatus ,
                                ms.wRemark ,
                                ms.wCrtDt ,
                                ms.wUpdDt ,
                                ms.wCrtBy ,
                                ms.wUpdBy ,
                                ms.wSeqNo ,
                                msh.wName AS wShiftPeriod ,
                                look.wTitle AS wDepartmentName ,
                                sc.wName AS wServiceCounterName ,
                                CASE WHEN @pwLangCd = 'en-gb' THEN usr.wName
                                     ELSE usr.wCName
                                END AS wUpdByCName ,
                                CASE WHEN @pwLangCd = 'en-gb' THEN crusr.wName
                                     ELSE crusr.wCName
                                END AS wCreatedByCName
                       FROM     mShiftHandover AS ms
                                INNER JOIN [CRM].[dbo].[mLookUp] look ON look.wCode = ms.wDepartment
                                                              AND look.wType = 'DEPARTMENT'
                                                              AND look.wLangCd = @pwLangCd
                                INNER JOIN [CRM].[dbo].[mShift] msh ON msh.RowID = ms.wShiftRid
                                INNER JOIN [CRM].[dbo].[mServiceCounter] sc ON sc.RowID = ms.wCounterRid
                                LEFT JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = ms.wUpdBy
                                LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = ms.wCrtBy
                       WHERE    ( @pwStatus = ''
                                  OR @pwStatus = '\0'
                                  OR @pwStatus IS NULL
                                  OR @pwStatus = ms.wStatus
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