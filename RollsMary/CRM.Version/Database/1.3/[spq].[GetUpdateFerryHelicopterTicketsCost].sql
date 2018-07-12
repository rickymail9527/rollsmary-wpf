USE [CRM]
GO

/****** Object:  StoredProcedure [spq].[GetUpdateFerryHelicopterTicketsCost]    Script Date: 7/18/2017 1:27:49 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


ALTER PROCEDURE [spq].[GetUpdateFerryHelicopterTicketsCost]
    (
      @pVehicleType  NVARCHAR (30),
      @pTicType  NVARCHAR (30),
	  @pBookingStatus   VARCHAR (5),
      @pFerryClass  NVARCHAR (30),
	  @pPageSize INT = 999,
	  @pPageNum INT = 1,
      @pLangCd Varchar(10) ='en-GB'
    )
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;
	
	
    -- Insert statements for procedure here
	 WITH tResult AS (	 	
       SELECT 
	    ROW_NUMBER() OVER ( ORDER BY tc.RowID)  AS wSeqNo, 
        tc.RowID,
        tc. wRouteId,	    
        tc.wVehicleType,
        tc.wStartDate,
        tc.wEndDate,
		tc.wTicketType wTicType,
		tc.wClassCd wFerryClass,		
        tc.wSellingAmt,
        tc.wRate,
        tc.wTax,
		tc.wPrice,
        tc.wCrtDt,
        tc.wCrtBy,
        tc.wUpdDt,
        tc.wUpdBy,
		tc.wStatus,
		tc.wCurrency
		,CASE WHEN @pLangCd = 'en-gb' THEN usr.wName ELSE usr.wCName END AS wUpdByCName
		,CASE WHEN @pLangCd = 'en-gb' THEN crusr.wName ELSE crusr.wCName END AS wCreatedByCName
		,CASE WHEN @pVehicleType='ferry' THEN CASE WHEN
			 r.wIsTwoWay='Y' THEN r.wRouteFrom + '<->' + r.wRouteTo
		 ELSE r.wRouteFrom + '->' + r.wRouteTo END
	   ELSE r.wRouteFrom + ' to ' + r.wRouteTo END AS wRoute
        FROM  [CRM].[dbo].eUpdateFerryAndHeliCost  tc  
		inner join [RollsMary].[dbo].[mUsr] usr on usr.RowID=tc.wUpdBy 
		inner join [RollsMary].[dbo].[mUsr] crusr on crusr.RowID=tc.wCrtBy 
		 --LEFT join mLookUp lkty on lkty.wCode = tc.wTicketType AND lkty.wLangCd = @pLangCd And lkty.wType = CASE WHEN  @pVehicleType IS NOT NULL and @pVehicleType = 'FERRY' THEN 'FERRY_TICKET_TYPE' 																			 
		 --Left join mLookUp lkfc on lkfc.wCode = tc.wClassCd AND lkfc.wLangCd = @pLangCd And lkfc.wType = 'FERRY_CLASS'
		 Left join dbo.mRoute r on r.RowID = tc.wRouteId --inner
		  WHERE   
		( @pVehicleType = ''
            OR @pVehicleType IS NULL
            OR @pVehicleType = tc.wVehicleType
        )
		AND (   @pTicType  = ''
            OR @pTicType IS NULL
            OR @pTicType = tc.wTicketType
        )
		AND (  @pFerryClass  = ''
            OR @pFerryClass  IS NULL
            OR  @pFerryClass  = tc.wClassCd
        )
	   AND ( @pBookingStatus = ''
            OR @pBookingStatus IS NULL
            OR @pBookingStatus = tc.wStatus
        )
	
	),tCount AS (
		SELECT wRecordCount = COUNT(*) FROM tResult
	)
	SELECT tResult.*, wRecordCount
		FROM tResult,tCount
		 ORDER BY wUpdDt Desc
		  OFFSET @pPageSize * (@pPageNum - 1) ROWS
		  FETCH NEXT @pPageSize ROWS ONLY;
		  END




GO


