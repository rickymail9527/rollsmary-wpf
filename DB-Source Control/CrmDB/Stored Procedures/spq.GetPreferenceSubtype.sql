SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPreferenceSubtype]
    (
      @pwStatus VARCHAR(2) ,
      @pwLangCd VARCHAR(10) = 'en-gb' ,
      @pwPreferenceTypeId BIGINT ,
      @pPageSize INT = 999 ,
      @pPageNum INT = 1
    )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;
	
    -- Insert statements for procedure here
        WITH    tResult
                  AS ( SELECT   ma.RowID ,
                                ma.wPreferenceTypeRid ,
                                ma.wName ,
                                ma.wCode ,
                                ma.wSeqNo ,
                                ma.wStatus ,
                                ma.wCrtDt ,
                                ma.wCrtBy ,
                                ma.wUpdDt ,
                                ma.wUpdBy ,
                                CASE WHEN @pwLangCd = 'en-gb' THEN usr.wName
                                     ELSE usr.wCName
                                END AS wUpdByCName ,
                                CASE WHEN @pwLangCd = 'en-gb' THEN crusr.wName
                                     ELSE crusr.wCName
                                END AS wCreatedByCName ,
                                ls.wTitle AS wStatusName
                       FROM     [CRM].[dbo].[mPreferenceSubtype] ma
                                INNER JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = ma.wUpdBy
                                INNER JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = ma.wCrtBy
                                INNER JOIN dbo.mPreferenceType mp ON mp.RowID = ma.wPreferenceTypeRid
                                INNER JOIN dbo.mLookUp ls ON ls.wCode = ma.wStatus
                                                             AND ls.wLangCd = @pwLangCd
                                                             AND ls.wType = 'COMMON_STATUS'
                       WHERE    ( @pwStatus = ''
                                  OR @pwStatus IS NULL
                                  OR @pwStatus = ma.wStatus
                                )
                                AND ( @pwPreferenceTypeId = ''
                                      OR @pwPreferenceTypeId IS NULL
                                      OR @pwPreferenceTypeId = 0
                                      OR @pwPreferenceTypeId = ma.wPreferenceTypeRid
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




GO
