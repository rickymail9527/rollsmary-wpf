CREATE PROCEDURE [spq].[GetAllotmentsofFerryRecord]
    (
	   @pRouteRid BIGINT,
	   @pTicketType  VARCHAR (30),
	   @pStatus  VARCHAR (5),
	   @pPageSize INT = 999,
	   @pPageNum INT = 1,
	   @pLangCd Varchar(10) ='en-GB',
	   @pIsVisibleCnt  BIT = 0,
	   @pSvCtrCode NVARCHAR(100) = null,
	   @pTicketNo NVARCHAR(100) = NULL,
	   @pInitialsTkt NVARCHAR(10)=NULL
    )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;	
    -- Insert statements for procedure here

	--wTicketNo is number
	IF @pInitialsTkt=''
	BEGIN
	  WITH tResult AS (  
	  SELECT  
	  ROW_NUMBER() OVER ( ORDER BY afr.RowID)  AS wSeqNo,
	   afr.RowID
      ,afr.wTicketNo
      ,mcc.wName AS wCounterCName
	  ,afr.wStatus
      ,afr.wExpiryDate wValidDate
      ,afr.wTicketType wTicketTypeCode
	  ,lpty.wTitle wTicketType
      ,afr.wRouteRid
	  ,afr.wClassCd wFerryClassCode
	  ,lpfc.wTitle wFerryClass
	  ,afr.wAmount
	  ,afr.wAllotmentStatus wAllotmentStatusCode
	  ,afr.wRemark
	  ,lps.wTitle wAllotmentStatus
	  ,afr.wCurrCode
	  ,lpc.wCode wCurrency
	  ,afr.wCrtDt
	  ,afr.wCrtBy
      ,afr.wUpdDt
      ,afr.wUpdBy
	  ,CASE WHEN @pLangCd = 'en-gb' THEN usr.wName ELSE usr.wCName END AS wUpdByCName
	  ,CASE WHEN @pLangCd = 'en-gb' THEN crusr.wName ELSE crusr.wCName END AS wCreatedByCName
	  ,CASE WHEN r.wIsTwoWay='Y' THEN 				
				isnull(rFrFerry.wTitle,'') + '<->' + isnull(rToFerry.wTitle, '')
			ELSE 				
				isnull(rFrFerry.wTitle,'') + '->' + isnull(rToFerry.wTitle, '')
	   END AS wRoute
	  ,CAST(0 AS bit) AS wIsSelected
	  ,eb.wRefNo
	  ,afr.wBookingRid
        FROM    
		[crm].[dbo].[eAllotmentTicket] afr
		        LEFT join [RollsMary].[dbo].[mUsr] usr on usr.RowID=afr.wUpdBy 
				LEFT join [RollsMary].[dbo].[mUsr] crusr on crusr.RowID=afr.wCrtBy
				left join dbo.mRoute r on r.RowID = afr.wRouteRid
				LEFT join dbo.mLookUp lpty on lpty.wCode = afr.wTicketType AND lpty.wLangCd= @pLangCd AND lpty.wType = 'FERRY_TICKET_TYPE'
				LEFT join dbo.mLookUp lpfc on lpfc.wCode = afr.wClassCd AND lpfc.wLangCd= @pLangCd AND lpfc.wType = 'FERRY_CLASS'
				left join dbo.mLookUp lps on lps.wCode = afr.wAllotmentStatus AND lps.wLangCd= @pLangCd AND lps.wType = 'FERRY_TICKET_STATUS'	
				LEFT join dbo.mLookUp lpc on lpc.wCode = afr.wCurrCode AND lpc.wLangCd= @pLangCd AND lpc.wType = 'CURRENCY'
				left join dbo.eBooking eb on eb.rowid=afr.wBookingRid
				LEFT JOIN dbo.mServiceCounter mcc ON mcc.RowID = afr.wCounterRid
				LEFT JOIN dbo.mLookUp rFrFerry ON r.wRouteFrom = rFrFerry.wCode AND r.wVehicle='FERRY'
                                                             AND rFrFerry.wLangCd = @pLangCd
                                                             AND rFrFerry.wType = 'FERRY_ROUTE_LOCATION' 															 
				LEFT JOIN dbo.mLookUp rToFerry ON r.wRouteTo = rToFerry.wCode AND r.wVehicle='FERRY'
                                                             AND rToFerry.wLangCd = @pLangCd
                                                             AND rToFerry.wType = 'FERRY_ROUTE_LOCATION'
		WHERE (((@pIsVisibleCnt IS NOT NULL AND @pIsVisibleCnt = 1) AND (afr.wAllotmentStatus <> 'T' AND afr.wAllotmentStatus <> 'C' AND afr.wAllotmentStatus <> 'U')) OR
		(((@pIsVisibleCnt IS NOT NULL AND @pIsVisibleCnt = 0)) AND (@pStatus = ''
            OR @pStatus IS NULL
            OR @pStatus =afr.wAllotmentStatus)
        ))AND
		(@pTicketNo = ''
             OR @pTicketNo  IS NULL
              OR @pTicketNo =afr.wTicketNo
         )AND 
		 ( @pSvCtrCode = ''
              OR @pSvCtrCode IS NULL
              OR @pSvCtrCode = afr.wSvCtrCode
          )AND 
		 ( 
			 afr.wInitialsTkt=''
          )AND (@pRouteRid = 0
				OR @pRouteRid IS NULL
				OR @pRouteRid = afr.wRouteRid)
		 ),tCount AS (
		SELECT wRecordCount = COUNT(*) FROM tResult
	)
	SELECT tResult.*, wRecordCount
		FROM tResult,tCount
		  ORDER BY wCrtDt DESC
		  OFFSET @pPageSize * (@pPageNum - 1) ROWS
		  FETCH NEXT @pPageSize ROWS ONLY;
	END;
	--wTicketNo is letter+ number
	ELSE 
	BEGIN
		 WITH tResult AS (  
	  SELECT  
	  ROW_NUMBER() OVER ( ORDER BY afr.RowID)  AS wSeqNo,
	   afr.RowID
      ,afr.wTicketNo
      ,mcc.wName AS wCounterCName
	  ,afr.wStatus
      ,afr.wExpiryDate wValidDate
      ,afr.wTicketType wTicketTypeCode
	  ,lpty.wTitle wTicketType
      ,afr.wRouteRid
	  ,afr.wClassCd wFerryClassCode
	  ,lpfc.wTitle wFerryClass
	  ,afr.wAmount
	  ,afr.wAllotmentStatus wAllotmentStatusCode
	  ,afr.wRemark
	  ,lps.wTitle wAllotmentStatus
	  ,afr.wCurrCode
	  ,lpc.wCode wCurrency
	  ,afr.wCrtDt
	  ,afr.wCrtBy
      ,afr.wUpdDt
      ,afr.wUpdBy
	  ,CASE WHEN @pLangCd = 'en-gb' THEN usr.wName ELSE usr.wCName END AS wUpdByCName
	  ,CASE WHEN @pLangCd = 'en-gb' THEN crusr.wName ELSE crusr.wCName END AS wCreatedByCName
	  --,CASE WHEN r.wIsTwoWay='Y' THEN r.wRouteFrom + '<->' + r.wRouteTo ELSE r.wRouteFrom + '->' + r.wRouteTo END AS wRoute
	  ,CASE WHEN r.wIsTwoWay='Y' THEN 				
				isnull(rFrFerry.wTitle,'') + '<->' + isnull(rToFerry.wTitle, '')
			ELSE 				
				isnull(rFrFerry.wTitle,'') + '->' + isnull(rToFerry.wTitle, '')
	   END AS wRoute
	  ,CAST(0 AS bit) AS wIsSelected
	  ,eb.wRefNo
	  ,afr.wBookingRid
        FROM    
		[crm].[dbo].[eAllotmentTicket] afr
		        LEFT join [RollsMary].[dbo].[mUsr] usr on usr.RowID=afr.wUpdBy 
				LEFT join [RollsMary].[dbo].[mUsr] crusr on crusr.RowID=afr.wCrtBy
				left join dbo.mRoute r on r.RowID = afr.wRouteRid
				LEFT join dbo.mLookUp lpty on lpty.wCode = afr.wTicketType AND lpty.wLangCd= @pLangCd AND lpty.wType = 'FERRY_TICKET_TYPE'
				LEFT join dbo.mLookUp lpfc on lpfc.wCode = afr.wClassCd AND lpfc.wLangCd= @pLangCd AND lpfc.wType = 'FERRY_CLASS'
				left join dbo.mLookUp lps on lps.wCode = afr.wAllotmentStatus AND lps.wLangCd= @pLangCd AND lps.wType = 'FERRY_TICKET_STATUS'	
				LEFT join dbo.mLookUp lpc on lpc.wCode = afr.wCurrCode AND lpc.wLangCd= @pLangCd AND lpc.wType = 'CURRENCY'
				left join dbo.eBooking eb on eb.rowid=afr.wBookingRid
				LEFT JOIN dbo.mServiceCounter mcc ON mcc.RowID = afr.wCounterRid
				LEFT JOIN dbo.mLookUp rFrFerry ON r.wRouteFrom = rFrFerry.wCode AND r.wVehicle='FERRY'
                                                             AND rFrFerry.wLangCd = @pLangCd
                                                             AND rFrFerry.wType = 'FERRY_ROUTE_LOCATION' 															 
				LEFT JOIN dbo.mLookUp rToFerry ON r.wRouteTo = rToFerry.wCode AND r.wVehicle='FERRY'
                                                             AND rToFerry.wLangCd = @pLangCd
                                                             AND rToFerry.wType = 'FERRY_ROUTE_LOCATION'
		WHERE (((@pIsVisibleCnt IS NOT NULL AND @pIsVisibleCnt = 1) AND (afr.wAllotmentStatus <> 'T' AND afr.wAllotmentStatus <> 'C' AND afr.wAllotmentStatus <> 'U')) OR
		(((@pIsVisibleCnt IS NOT NULL AND @pIsVisibleCnt = 0)) AND (@pStatus = ''
            OR @pStatus IS NULL
            OR @pStatus =afr.wAllotmentStatus)
        ))AND 
		(@pTicketNo = ''
              OR @pTicketNo IS NULL
              --OR convert(bigint,@pToTicketNo) >= convert(bigint,afr.wTicketNo)
			  OR @pTicketNo =afr.wTicketNo
         )AND 
		 ( @pSvCtrCode = ''
              OR @pSvCtrCode IS NULL
              OR @pSvCtrCode = afr.wSvCtrCode
          )AND 
		 ( @pInitialsTkt = ''
             OR @pInitialsTkt IS NULL
             OR @pInitialsTkt = afr.wInitialsTkt
          )AND (@pRouteRid = 0
				OR @pRouteRid IS NULL
				OR @pRouteRid = afr.wRouteRid)
			AND (ISNULL(@pTicketType, '') = '' OR @pTicketType = afr.wTicketType)
		 ),tCount AS (
		SELECT wRecordCount = COUNT(*) FROM tResult
	)
	SELECT tResult.*, wRecordCount
		FROM tResult,tCount
		  ORDER BY wCrtDt DESC
		  OFFSET @pPageSize * (@pPageNum - 1) ROWS
		  FETCH NEXT @pPageSize ROWS ONLY;
	END;
    END;