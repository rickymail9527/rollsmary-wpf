CREATE PROCEDURE [spq].[GetTicketPricing]
    (
      @pwStatus CHAR(1) ,
      @pwRouteRId BIGINT = 0 ,
      @pwTicketType VARCHAR(10) = '' ,
      @pwTravelClass VARCHAR(10) = '' ,
      @pwVehicleType VARCHAR(5) ,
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
                  AS ( SELECT   ROW_NUMBER() OVER ( ORDER BY tp.RowID ) AS wSeqNo ,
                                tp.RowID ,
                                tp.wRouteId
	 -- ,rt.wTicketType wTicketTypeCode
                                ,
                                tp.wTicketType wTicketTypeCode ,
                                lpty.wTitle wTicketType ,
                                tp.wClassCd wClassCdCode ,
                                lpfc.wTitle wClassCd ,
                                tp.wIsSpecialPeriod ,
                                tp.wCurrCode ,
                                lpcc.wTitle wCurrency ,
                                tp.wAmount
	  --,r.wRouteFrom + ' to ' + r.wRouteTo AS wRoute
	  --,rt.wRouteRid
                                ,
                                tp.wCost ,
                                tp.wHandlingFee ,
                                tp.wStartDate ,
                                tp.wEndDate ,
                                tp.wStatus ,
                                lps.wTitle AS wStatusName
	  --,tp.wIsCharteredFlight
                                ,
                                tp.wCharteredAmount ,
                                tp.wCharteredCost ,
                                tp.wCharteredHandlingFee ,
                                tp.wCrtDt ,
                                tp.wCrtBy ,
                                tp.wUpdDt ,
                                tp.wUpdBy ,
                                CASE WHEN @pwLangCd = 'en-gb' THEN usr.wName
                                     ELSE usr.wCName
                                END AS wUpdByCName ,
                                CASE WHEN @pwLangCd = 'en-gb' THEN crusr.wName
                                     ELSE crusr.wCName
                                END AS wCreatedByCName ,
                                CASE WHEN @pwVehicleType = 'ferry'
                                     THEN CASE WHEN r.wIsTwoWay = 'Y'
                                               THEN r.wRouteFrom + ' ' + isnull(rFrFerry.wTitle,'') + '<->'
                                                    + r.wRouteTo + ' ' + isnull(rToFerry.wTitle,'') 
                                               ELSE r.wRouteFrom + ' ' + isnull(rFrFerry.wTitle,'') + '->'
                                                    + r.wRouteTo + ' ' + isnull(rToFerry.wTitle,'') 
                                          END
                                     ELSE r.wRouteFrom + ' ' + isnull(rFrHeli.wTitle,'') + ' to ' + r.wRouteTo +' ' + isnull(rToHeli.wTitle,'')
                                END AS wRoute
                       FROM     [CRM].[dbo].eTicketPricing tp
                                LEFT JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = tp.wUpdBy
                                LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = tp.wCrtBy
                                LEFT JOIN dbo.mLookUp lpty ON lpty.wCode = tp.wTicketType
                                                              AND lpty.wLangCd = @pwLangCd
                                                              AND lpty.wType = 'FERRY_TICKET_TYPE'
                                LEFT JOIN dbo.mLookUp lpfc ON lpfc.wCode = tp.wClassCd
                                                              AND lpfc.wLangCd = @pwLangCd
                                                              AND lpfc.wType = 'FERRY_CLASS'
                                LEFT JOIN dbo.mLookUp lpcc ON lpcc.wCode = tp.wCurrCode
                                                              AND lpcc.wLangCd = @pwLangCd
                                                              AND lpcc.wType = 'CURRENCY'
                                LEFT JOIN dbo.mLookUp lps ON lps.wCode = tp.wStatus
                                                             AND lps.wLangCd = @pwLangCd
                                                             AND lps.wType = 'COMMON_STATUS'
                                INNER JOIN dbo.mRoute r ON r.RowID = tp.wRouteId
								LEFT JOIN dbo.mLookUp rFrFerry ON r.wRouteFrom = rFrFerry.wCode AND r.wVehicle='FERRY'
                                                             AND rFrFerry.wLangCd = @pwLangCd
                                                             AND rFrFerry.wType = 'FERRY_ROUTE_LOCATION' 															 
								LEFT JOIN dbo.mLookUp rToFerry ON r.wRouteTo = rToFerry.wCode AND r.wVehicle='FERRY'
                                                             AND rToFerry.wLangCd = @pwLangCd
                                                             AND rToFerry.wType = 'FERRY_ROUTE_LOCATION'
								LEFT JOIN dbo.mLookUp rFrHeli ON r.wRouteFrom = rFrHeli.wCode AND r.wVehicle='HELI'
                                                             AND rFrHeli.wLangCd = @pwLangCd
                                                             AND rFrHeli.wType = 'HELICOPTER_ROUTE_LOCATION'
								LEFT JOIN dbo.mLookUp rToHeli ON r.wRouteTo = rToHeli.wCode AND r.wVehicle='HELI'
                                                             AND rToHeli.wLangCd = @pwLangCd
                                                             AND rToHeli.wType = 'HELICOPTER_ROUTE_LOCATION'
                       WHERE    ( @pwStatus = ''
                                  OR @pwStatus IS NULL
                                  OR @pwStatus = tp.wStatus
                                )
                                AND ( @pwVehicleType = ''
                                      OR @pwVehicleType IS NULL
                                      OR @pwVehicleType = tp.wVehicleType
                                    )
                                AND ( @pwTicketType = ''
                                      OR @pwTicketType IS NULL
                                      OR @pwTicketType = tp.wTicketType
                                    )
                                AND ( @pwRouteRId = 0
                                      OR @pwRouteRId IS NULL
                                      OR @pwRouteRId = tp.wRouteId
                                    )
                                AND ( @pwTravelClass = ''
                                      OR @pwTravelClass IS NULL
                                      OR @pwTravelClass = tp.wClassCd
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