
ALTER PROCEDURE [spq].[GetPersonTravelDoc]
    (
      @pwCName  NVARCHAR (50),
      @pwIDType  NVARCHAR (30),
      @pwIDNo  NVARCHAR (30),
	  @pwStatus char,
	  @pwLangCd Varchar(10) ='en-GB',
	  @pPageSize INT = 999,
	  @pPageNum INT = 1
    )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;
	  if(@pwLangCd = '' OR @pwLangCd IS NULL)
		SET @pwLangCd = 'en-GB';
    -- Insert statements for procedure here
         WITH tResult AS (   
	 SELECT   
	   ROW_NUMBER() OVER ( ORDER BY mpt.RowID )  AS wSeqNo,
		mpt.RowID,		
		mpt.wPersonRID,
		mpt.wRefRID,
		edoc.wFileData,
		edoc.wDocExt,
		edoc.wFileDataStreamID,
		mp.wAgentCodeIn,
		mp.wCName,
		mp.wEName,
		mpt.wIDType,
		mpt.wIDNo,
		mpt.wIssueAt,
		mpt.wExpiryDate,
		mpt.wRemark,
		mpt.wStatus,
		mpt.wCrtDt,
		mpt.wCrtBy,
		mpt.wUpdDt,
		mpt.wUpdBy,
		mdoc.wTitle AS wDocumentName,
		doc.wTitle as   wIssueName
        ,CASE WHEN @pwLangCd = 'en-gb' THEN usr.wName ELSE usr.wCName END AS wUpdByCName
		,CASE WHEN @pwLangCd = 'en-gb' THEN crusr.wName ELSE crusr.wCName END AS wCreatedByCName
        FROM [CRM].[dbo].mPersonTravelDoc mpt
        inner join [RollsMary].[dbo].[mUsr] usr on usr.RowID=mpt.wUpdBy  
		inner join [RollsMary].[dbo].[mUsr] crusr on crusr.RowID=mpt.wCrtBy     
		inner join dbo.mPerson mp on mp.RowID = mpt.wPersonRID
		Inner join dbo.mLookUp mdoc on mdoc.wCode = mpt.wIDType AND mdoc.wType = 'ID_TYPE'AND mdoc.wLangCd= @pwLangCd
		Left join dbo.mLookUp doc on doc.wCode =mpt.wIssueAt and doc.wType='ID_ISSUE_PLACE'AND doc.wLangCd= @pwLangCd

		Left join [CRM_Doc].[dbo].eDocument edoc on edoc.RowID = mpt.wRefRID AND edoc.wStatus = 'A'
	   WHERE   
		( @pwCName = ''
            OR @pwCName IS NULL
            OR @pwCName = mp.RowID
        )
		AND ( @pwIDType = ''
            OR @pwIDType IS NULL
            OR @pwIDType = mpt.wIDType
        )
		AND ( @pwIDNo = ''
            OR @pwIDNo IS NULL
            OR @pwIDNo = mpt.wIDNo
        )
		AND ( @pwStatus = '\0'
		    OR @pwStatus = ''
            OR @pwStatus IS NULL
            OR @pwStatus = mpt.wStatus
        )

		),tCount AS (
		SELECT wRecordCount = COUNT(*) FROM tResult
	)
	SELECT tResult.*, wRecordCount
		FROM tResult,tCount
		  ORDER BY wUpdDt Desc
		  OFFSET @pPageSize * (@pPageNum - 1) ROWS
		  FETCH NEXT @pPageSize ROWS ONLY;
    END;
