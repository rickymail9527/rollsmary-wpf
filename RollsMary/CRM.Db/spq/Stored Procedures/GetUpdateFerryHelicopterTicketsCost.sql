
CREATE PROCEDURE [spq].[GetUpdateFerryHelicopterTicketsCost]
    (
      @pVehicleType NVARCHAR(30) ,
      @pTicType NVARCHAR(30) ,
      @pBookingStatus VARCHAR(5) ,
      @pFerryClass NVARCHAR(30) ,
      @pPageSize INT = 999 ,
      @pPageNum INT = 1 ,
      @pLangCd VARCHAR(10) = 'en-GB'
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
                                tc.wRouteID ,
                                tc.wVehicleType ,
                                tc.wStartDate ,
                                tc.wEndDate ,
                                tc.wTicketType wTicType ,
                                tc.wClassCd wFerryClass ,
                                tc.wSellingAmt ,
                                tc.wRate ,
                                tc.wTax ,
                                tc.wPrice ,
                                tc.wCrtDt ,
                                tc.wCrtBy ,
                                tc.wUpdDt ,
                                tc.wUpdBy ,
                                tc.wStatus ,
                                tc.wCurrCode ,
                                CASE WHEN @pLangCd = 'en-gb' THEN usr.wName
                                     ELSE usr.wCName
                                END AS wUpdByCName ,
                                CASE WHEN @pLangCd = 'en-gb' THEN crusr.wName
                                     ELSE crusr.wCName
                                END AS wCreatedByCName ,
                                CASE WHEN @pVehicleType = 'ferry'
                                     THEN CASE WHEN r.wIsTwoWay = 'Y'
                                               THEN r.wRouteFrom + ' ' + isnull(rFrFerry.wTitle,'') + '<->'
                                                    + r.wRouteTo+ + ' ' + isnull(rToFerry.wTitle,'')
                                               ELSE r.wRouteFrom + ' ' + isnull(rFrFerry.wTitle,'') + '->'
                                                    + r.wRouteTo + ' ' + isnull(rToFerry.wTitle,'')
                                          END
                                     ELSE r.wRouteFrom + ' to ' + r.wRouteTo
                                END AS wRoute
                       FROM     [CRM].[dbo].eUpdateFerryAndHeliCost tc
                                LEFT JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = tc.wUpdBy
                                LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = tc.wCrtBy
                                LEFT JOIN dbo.mRoute r ON r.RowID = tc.wRouteID --inner
								LEFT JOIN dbo.mLookUp rFrFerry ON r.wRouteFrom = rFrFerry.wCode AND r.wVehicle='FERRY'
                                                             AND rFrFerry.wLangCd = @pLangCd
                                                             AND rFrFerry.wType = 'FERRY_ROUTE_LOCATION' 							 
								LEFT JOIN dbo.mLookUp rToFerry ON r.wRouteTo = rToFerry.wCode AND r.wVehicle='FERRY'
                                                             AND rToFerry.wLangCd = @pLangCd
                                                             AND rToFerry.wType = 'FERRY_ROUTE_LOCATION'
                       WHERE    ( @pVehicleType = ''
                                  OR @pVehicleType IS NULL
                                  OR @pVehicleType = tc.wVehicleType
                                )
                                AND ( @pTicType = ''
                                      OR @pTicType IS NULL
                                      OR @pTicType = tc.wTicketType
                                    )
                                AND ( @pFerryClass = ''
                                      OR @pFerryClass IS NULL
                                      OR @pFerryClass = tc.wClassCd
                                    )
                                AND ( @pBookingStatus = ''
                                      OR @pBookingStatus IS NULL
                                      OR @pBookingStatus = tc.wStatus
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
            ORDER BY wCrtDt DESC
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
		  FETCH NEXT @pPageSize ROWS ONLY;
    END;