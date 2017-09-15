CREATE PROCEDURE [spq].[GetServiceCounter]
    (
      @pDefaultHotelCode  NVARCHAR (20),
      @pRegion  NVARCHAR (20),
      @pName  NVARCHAR (20),
      @pStatus Char,
	  @pLangCd varchar(10) = 'en-gb',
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
		,CASE WHEN @pLangCd = 'en-gb' THEN usr.wName ELSE usr.wCName END AS wUpdByCName
		 ,CASE WHEN @pLangCd = 'en-gb' THEN crusr.wName ELSE crusr.wCName END AS wCreatedByCName
        FROM [CRM].[dbo].mServiceCounter msv
        LEFT join [RollsMary].[dbo].[mUsr] usr on usr.RowID=msv.wUpdBy	
		LEFT join [RollsMary].[dbo].[mUsr] crusr on crusr.RowID=msv.wCrtBy		
		LEFT join mLookUp lregion on lregion.wType = 'REGION' And lregion.wCode = msv.wRegion And lregion.wLangCd = @pLangCd
	    LEFT join [RollsMary].[dbo].mCompany c on c.wCompNo = msv.wRollexCompNo 

       WHERE   
		( @pDefaultHotelCode = ''
            OR @pDefaultHotelCode IS NULL
            OR @pDefaultHotelCode = msv.wDefaultHotelCode
        )
		AND ( @pRegion = ''
            OR @pRegion IS NULL
            OR @pRegion = msv.wRegion
        )
		AND ( @pName = ''
            OR @pName IS NULL
            OR @pName = msv.wName
        )
		AND ( @pStatus = ''
            OR @pStatus IS NULL
            OR @pStatus = msv.wStatus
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