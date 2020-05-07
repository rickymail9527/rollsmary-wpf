SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRouteTicket]
    (
      @pwRouteID VARCHAR(50) ,
      @pwTicketType VARCHAR(10) ,
      @pwStatus VARCHAR(1) ,
      @pPageSize INT = 999 ,
      @pPageNum INT = 1 ,
      @pwLangCd VARCHAR(10) = 'en-GB'
    )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;	
   -- Insert statements for procedure here	
        WITH    tResult
                  AS ( SELECT   mr.RowID ,
                                mr.wRouteRid ,
                                rou.wRouteFrom + ' to ' + rou.wRouteTo wRoute ,
                                mr.wTicketType wTicketTypeCode ,
                                lk.wTitle wTicketType ,
                                mr.wStatus ,
                                mr.wSeqNo ,
                                mr.wCrtDt ,
                                mr.wCrtBy ,
                                mr.wUpdDt ,
                                mr.wUpdBy ,
                                CASE WHEN @pwLangCd = 'en-gb' THEN usr.wName
                                     ELSE usr.wCName
                                END AS wUpdByCName ,
                                CASE WHEN @pwLangCd = 'en-gb' THEN crusr.wName
                                     ELSE crusr.wCName
                                END AS wCreatedByCName
                       FROM     [CRM].[dbo].mRouteTicket mr
                                INNER JOIN dbo.mRoute rou ON rou.RowID = mr.wRouteRid
                                INNER JOIN dbo.mLookUp lk ON lk.wCode = mr.wTicketType
                                                             AND lk.wLangCd = @pwLangCd
                                                             AND lk.wType = 'FERRY_TICKET_TYPE'
                                LEFT JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = mr.wUpdBy
                                LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = mr.wCrtBy
                       WHERE    ( @pwRouteID = ''
                                  OR @pwRouteID IS NULL
                                  OR @pwRouteID = '0'
                                  OR @pwRouteID = mr.wRouteRid
                                )
                                AND ( @pwTicketType = ''
                                      OR @pwTicketType IS NULL
                                      OR @pwTicketType = mr.wTicketType
                                    )
                                AND ( @pwStatus = ''
                                      OR @pwStatus IS NULL
                                      OR @pwStatus = mr.wStatus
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
