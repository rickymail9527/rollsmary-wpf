SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetDocumentInfo]
(

	/*
		exec dbo.spqGetDocumentInfo 1000049270, 'mAgent', 'PHOTO'   
		exec dbo.spqGetDocumentInfo 1000049270, 'mAgent', '' 
	*/
	@pRefRID bigint,
	@pRefTable varchar(50),
	@pType varchar(20)
)
AS
BEGIN
	SET NOCOUNT ON;  
	SET XACT_ABORT ON  --  automatically rolls back the current transaction when a Transact-SQL statement raises a run-time error
  
	DECLARE
    @sDbName AS 		VARCHAR(100),
    @sSql	 AS			NVARCHAR(MAX)
	
	

	-- edmx
	/*
	Select 
		cast(0 as bigint) as RowID, 
		cast(0 as int) as wCompNo, 
		cast('' as varchar(14)) as wCageCodeIn, 
		cast('' as varchar(50)) as wRefTable, 
		cast(0 as bigint) as wRefRID, 
		cast('' as nvarchar(100)) as wDocName, 
		cast('' as varchar(5)) as wDocExt, 
		cast('' as varchar(20)) as wType, 
		cast('' as varchar(20)) as wCategory, 
		cast('' as nvarchar(100)) as wDesc, 
		cast('' as char(1)) as wStatus, 
		cast(0 as bigint)	as wUpdBy, 
		cast(null as datetime2(7)) as wUpdDt, 
		cast('' as nvarchar(200)) as wSysRemark,
		cast ('' as nvarchar(30)) as wUpdByCName 	
	return
	*/

	SELECT @sDbName = db_name();
 	set @sSql ='
	DECLARE
		@pRefRID			BIGINT = ' + CAST(ISNULL(@pRefRID,0) AS VARCHAR(100)) + ', ' + '
		@pRefTable			VARCHAR(50) = ''' + @pRefTable + ''', ' + '
		@pType			    VARCHAR(20) = ''' + @pType + ''',
		@wStatus            varchar(1) = ''A''; ' + '

	Select doc.RowID, doc.wCompNo, doc.wCageCodeIn, doc.wRefTable, doc.wRefRID, 
						doc.wDocName, doc.wDocExt, doc.wType, 
						doc.wCategory, doc.wDesc, doc.wStatus, doc.wUpdBy, 
                         doc.wUpdDt, doc.wSysRemark,
						 wUpdByCName = s.wCName
				from '+ @sDbName + '_Doc.dbo.eDocument doc
	LEFT JOIN
    	mUsr s ON doc.wUpdBy = s.RowID
    WHERE
    	doc.wRefTable = @pRefTable
    AND
    	doc.wType = @pType 
    AND
    	doc.wRefRID = @pRefRID
    AND
    	doc.wStatus = @wStatus
    ORDER BY
    	doc.wType'
	
	EXECUTE(@sSql)
END



GO
