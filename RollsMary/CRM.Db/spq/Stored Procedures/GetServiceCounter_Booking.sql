
CREATE PROCEDURE [spq].[GetServiceCounter_Booking]
    (
      @pwDefaultHotelCode  NVARCHAR (20),
      @pwRegion  NVARCHAR (20),
      @pwName  NVARCHAR (20),
      @pwStatus Char,
	  @pwLangCd varchar(10) = 'en-gb',
	  @pPageSize INT = 999,
	  @pPageNum INT = 1
    )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;
	
    -- Insert statements for procedure here
		WITH tResult AS (
       SELECT  
		msv.RowID,
		msv.wCode,
		msv.wName,
		msv.wSmsRoomID,
		msv.wRollexCompNo,
		c.wCName wRollexCompName,
		msv.wRegion,
		lregion.wTitle as RegionTitle,
		msv.wDefaultHotelCode,
		msv.wCollectionPointCd,
		msv.wCurrCode,
		msv.wRemark,
		msv.wStatus,
		msv.wSeqNo,
		msv.wCrtDt,
		msv.wCrtBy,
		msv.wUpdDt,
		msv.wUpdBy
		,CASE WHEN @pwLangCd = 'en-gb' THEN usr.wName ELSE usr.wCName END AS wUpdByCName
		 ,CASE WHEN @pwLangCd = 'en-gb' THEN crusr.wName ELSE crusr.wCName END AS wCreatedByCName
        FROM [CRM].[dbo].mServiceCounter msv
        LEFT join [RollsMary].[dbo].[mUsr] usr on usr.RowID=msv.wUpdBy	
		LEFT join [RollsMary].[dbo].[mUsr] crusr on crusr.RowID=msv.wCrtBy		
		LEFT join mLookUp lregion on lregion.wType = 'REGION' And lregion.wCode = msv.wRegion And lregion.wLangCd = @pwLangCd
	    LEFT join [RollsMary].[dbo].mCompany c on c.wCompNo = msv.wRollexCompNo 

       WHERE   
		( @pwDefaultHotelCode = ''
            OR @pwDefaultHotelCode IS NULL
            OR @pwDefaultHotelCode = msv.wDefaultHotelCode
        )
		AND ( @pwRegion = ''
            OR @pwRegion IS NULL
            OR @pwRegion = msv.wRegion
        )
		AND ( @pwName = ''
            OR @pwName IS NULL
            OR @pwName = msv.wName
        )
		AND ( @pwStatus = ''
            OR @pwStatus IS NULL
            OR @pwStatus = msv.wStatus
        )
		 ),tCount AS (
		    SELECT wRecordCount = COUNT(*) FROM tResult
	          )
	       SELECT tResult.*, wRecordCount
		   FROM tResult,tCount
		    ORDER BY wCrtDt Desc
		   OFFSET @pPageSize * (@pPageNum - 1) ROWS
		   FETCH NEXT @pPageSize ROWS ONLY;
    END;