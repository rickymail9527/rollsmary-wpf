SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetDocument]
(
	@pAgentCodeIn		VARCHAR(14),
    @pPageSize			INT = 20,
    @pPageNum			INT = 1
)
AS
BEGIN
	SET NOCOUNT ON;

	/*
    DECLARE @sRtn TABLE (
	   RowID			  BIGINT,
	   wCompNo		  INT,
	   wCageCodeIn	  VARCHAR(14),
	   wRefTable		  VARCHAR(50),
	   wRefRID		  BIGINT,
	   wFileDataStreamID UNIQUEIDENTIFIER,
	   wFileData		  VARBINARY(MAX),
	   wDocName		  NVARCHAR(100),
	   wDocExt		  VARCHAR(5),
	   wType			  VARCHAR(20),
	   wCategory		  VARCHAR(20),
	   wDesc			  NVARCHAR(100),
	   wStatus		  CHAR(1) NOT NULL,
	   wUpdBy		  BIGINT,
	   wUpdDt		  DATETIME2(7),
	   wSysRemark		  NVARCHAR(200),
	   wGuid			  VARCHAR(30),
	   wSizeType		  CHAR(1) NOT NULL,
	   wUpdByCName	  NVARCHAR(30)
    );

    SELECT * FROM @sRtn AS sr; RETURN;
	--*/
    
	DECLARE
    @sDbName AS 		VARCHAR(100),
    @sSql AS			NVARCHAR(MAX)

	SELECT @sDbName = db_name();

	SET @sSql = '
	DECLARE 
		@pAgentCodeIn VARCHAR(14) = ''' + @pAgentCodeIn + '''; ' + '

	SELECT 
    	doc.RowID,doc.wCompNo,doc.wCageCodeIn,doc.wRefTable,doc.wRefRID,doc.wFileDataStreamID,doc.wFileData,doc.wDocName,
		doc.wDocExt,doc.wType,doc.wCategory,doc.wDesc,doc.wStatus,doc.wUpdBy,doc.wUpdDt,doc.wSysRemark,doc.wGuid,doc.wSizeType,
        wUpdByCName = s.wCName
    FROM ' + @sDbName + '_Doc.dbo.eDocument doc
    LEFT JOIN
    	mUsr s ON doc.wUpdBy = s.RowID
    WHERE
    	doc.wRefTable = ''mAgent''
    AND
    	doc.wType = ''DOC''
    AND
    	doc.wRefRID = @pAgentCodeIn
    AND
    	doc.wStatus = ''A''
    ORDER BY
    	doc.wUpdDt DESC
	OFFSET '+CAST (ISNULL(@pPageSize,0) AS VARCHAR(100))+' * ('+ CAST (ISNULL(@pPageNum,0) AS VARCHAR(100))+' - 1) ROWS 
	FETCH NEXT '+CAST (ISNULL(@pPageSize,0) AS VARCHAR(100))+' ROWS ONLY'
	EXECUTE(@sSql)


 --   SELECT 
 --   	doc.RowID, doc.wCompNo, doc.wCageCodeIn, doc.wRefTable, doc.wRefRID, doc.wFileData, doc.wDocName, doc.wDocExt, doc.wType, doc.wCategory, doc.wDesc, doc.wStatus, doc.wUpdBy, doc.wUpdDt,
 --       wUpdByCName = s.wCName, doc.wSysRemark
 --   FROM 
 --   	RollsMary_Doc.dbo.eDocument doc
 --   LEFT JOIN
 --   	mUsr s ON doc.wUpdBy = s.RowID
 --   WHERE
 --   	doc.wRefTable = 'mAgent'
 --   AND
 --   	doc.wType = 'DOC'
 --   AND
 --   	doc.wRefRID = @pAgentCodeIn
 --   AND
 --   	doc.wStatus = 'A'
 --   ORDER BY
 --   	doc.wUpdDt DESC
	--OFFSET @pPageSize * (@pPageNum - 1) ROWS 
	--FETCH NEXT @pPageSize ROWS ONLY
END





GO
