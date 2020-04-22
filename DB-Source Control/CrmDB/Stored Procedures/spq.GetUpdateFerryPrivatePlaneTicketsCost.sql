SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetUpdateFerryPrivatePlaneTicketsCost]
    (
      @pwVehicleType NVARCHAR(30) ,
      @pwTicType NVARCHAR(30) ,
      @pwFerryClass NVARCHAR(30) ,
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
                  AS ( SELECT   ROW_NUMBER() OVER ( ORDER BY tc.RowID ) AS wSeqNo ,
                                tc.RowID ,
                                tc.wRouteId ,
                                r.wRouteFrom + ' to ' + r.wRouteTo wRoute ,
                                tc.wVehicleType ,
                                tc.wStartDate ,
                                tc.wEndDate ,
                                tc.wTicketType wTicTypeCode ,
                                lkty.wTitle wTicType ,
                                tc.wClassCd wFerryClassCode ,
                                lkfc.wTitle wFerryClass ,
                                tc.wSellingAmt ,
                                tc.wRate ,
                                tc.wTax ,
                                tc.wCrtDt ,
                                tc.wCrtBy ,
                                tc.wUpdDt ,
                                tc.wUpdBy ,
                                tc.wStatus ,
                                tc.wCurrency ,
                                CASE WHEN @pwLangCd = 'en-gb' THEN usr.wName
                                     ELSE usr.wCName
                                END AS wUpdByCName ,
                                CASE WHEN @pwLangCd = 'en-gb' THEN crusr.wName
                                     ELSE crusr.wCName
                                END AS wCreatedByCName
                       FROM     [CRM].[dbo].eUpdateFerryAndPrivatePlaneCost tc
                                INNER JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = tc.wUpdBy
                                LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = tc.wCrtBy
                                LEFT JOIN mLookUp lkty ON lkty.wCode = tc.wTicketType
                                                          AND lkty.wLangCd = @pwLangCd
                                                          AND lkty.wType = CASE
                                                              WHEN @pwVehicleType IS NOT NULL
                                                              AND @pwVehicleType = 'FERRY'
                                                              THEN 'FERRY_TICKET_TYPE'
                                                              END
                                LEFT JOIN mLookUp lkfc ON lkfc.wCode = tc.wClassCd
                                                          AND lkfc.wLangCd = @pwLangCd
                                                          AND lkfc.wType = 'FERRY_CLASS'
                                INNER JOIN dbo.mRoute r ON r.RowID = tc.wRouteId
                       WHERE    ( @pwVehicleType = ''
                                  OR @pwVehicleType IS NULL
                                  OR @pwVehicleType = tc.wVehicleType
                                )
                                AND ( @pwTicType = ''
                                      OR @pwTicType IS NULL
                                      OR @pwTicType = tc.wTicketType
                                    )
                                AND ( @pwFerryClass = ''
                                      OR @pwFerryClass IS NULL
                                      OR @pwFerryClass = tc.wClassCd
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
