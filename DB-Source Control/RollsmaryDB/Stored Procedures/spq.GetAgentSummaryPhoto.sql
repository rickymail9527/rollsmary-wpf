SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--USE RollsMary
CREATE PROCEDURE [spq].[GetAgentSummaryPhoto]
(
	@pRefRID			BIGINT,
	@pSizeType varchar(1) = 'O'
)
AS
BEGIN
	SET NOCOUNT ON;


	DECLARE
	@sDbName AS 		VARCHAR(100),
    @sSql AS			NVARCHAR(MAX)

	SELECT @sDbName = db_name();
    
	set @sSql = '
	DECLARE @wRefRID BIGINT = '+ CAST (ISNULL(@pRefRID,0) AS VARCHAR(100))+',
	        @wSizeType varchar(1) = ''' + @pSizeType + ''',
			@wCategory varchar(20) = ''AGENT'',
			@wStatus varchar(1) = ''A'',
			 @empty varchar(1) = '''',
			 @wType1 varchar(20) = ''ID'',
			 @wType2 varchar(20) = ''PASSPORT'',
			 @wType3 varchar(20) = ''PHOTO'',
			 @wType4 varchar(20) = ''APPLICATION'',
			 @wType5 varchar(20) = ''SIGNATURE'';
	SELECT doc.RowID,doc.wCompNo,doc.wCageCodeIn,doc.wRefTable,doc.wRefRID,doc.wFileDataStreamID,doc.wFileData,doc.wDocName,
		doc.wDocExt,doc.wType,doc.wCategory,doc.wDesc,doc.wStatus,doc.wUpdBy,doc.wUpdDt,doc.wSysRemark,doc.wGuid,doc.wSizeType, wUpdByCName = s.wCName 
	FROM ' + @sDbName + '_Doc.dbo.eDocument doc
    LEFT JOIN
    	mUsr s ON doc.wUpdBy = s.RowID
    WHERE
    	doc.wRefRID =  @wRefRID
    AND 
		doc.wCategory = @wCategory 
	AND
		doc.wType IN (@wType1, @wType2,@wType3,@wType4, @wType5)
	AND
    	doc.wStatus = @wStatus
	AND 
		(doc.wSizeType = @wSizeType OR doc.wGuid =  @empty OR doc.wGuid is null)
    ORDER BY
    	doc.wUpdDt DESC'

	EXECUTE(@sSql) 

	    --doc.RowID,doc.wCompNo,doc.wCageCodeIn,doc.wRefTable,doc.wRefRID,doc.wFileDataStreamID,doc.wFileData,doc.wDocName,
		--doc.wDocExt,doc.wType,doc.wCategory,doc.wDesc,doc.wStatus,doc.wUpdBy,doc.wUpdDt,doc.wSysRemark,doc.wGuid,doc.wSizeType

 --   SELECT 
		--doc.RowID,doc.wCompNo,doc.wCageCodeIn,doc.wRefTable,doc.wRefRID,doc.wFileDataStreamID,doc.wFileData,doc.wDocName,
		--doc.wDocExt,doc.wType,doc.wCategory,doc.wDesc,doc.wStatus,doc.wUpdBy,doc.wUpdDt,doc.wSysRemark,doc.wGuid,doc.wSizeType
 --       wUpdByCName = s.wCName
 --   FROM 
 --   	RollsMary_Doc.dbo.eDocument doc
 --   LEFT JOIN
 --   	mUsr s ON doc.wUpdBy = s.RowID
 --   WHERE
 --   	doc.wRefRID = @pRefRID
 --   AND 
	--	doc.wCategory = @pCategory
	--AND
	--	doc.wType = @pType
	--AND
 --   	doc.wStatus = 'A'
 --   ORDER BY
 --   	doc.wUpdDt DESC
	--OFFSET @pPageSize * (@pPageNum - 1) ROWS 
	--FETCH NEXT @pPageSize ROWS ONLY
END



GO
