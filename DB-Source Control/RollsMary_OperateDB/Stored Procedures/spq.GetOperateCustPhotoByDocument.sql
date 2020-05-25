SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetOperateCustPhotoByDocument]
(
/*
	版面:	營運管理Dtl-> 客人相片
	Remark:  營運單客人照片位置要顯示埋所選擇客人名稱對應照片
	exec  [spq].[GetOperateCustPhotoByDocument] '90216','24000000010049',22,1
*/

	@pOpTranRID			BIGINT,
	@pCustomerRID		BIGINT,
    @pPageSize			INT ,
    @pPageNum			INT 
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE
	@sDbName AS 		VARCHAR(100),
    @sSql AS			NVARCHAR(MAX)
    
	/*
		SELECT doc.*, ''  AS wUpdByCName 
		FROM RollsMary_Operate_Doc.dbo.eDocument doc
		WHERE doc.wStatus = 'A' AND 
    		((doc.wRefRID = 0 AND 
			doc.wCategory = 'OPERATETRAND_FACE' and doc.wType = 'PHOTO')	  	
			OR (doc.wRefRID = 0and doc.wCategory = 'CUSTOMER' and doc.wType = 'PHOTO'))
		ORDER BY
    		doc.wUpdDt DESC

		RETURN;
	*/

	SELECT @sDbName = DB_NAME();
    --    LEFT JOIN mUsr s ON doc.wUpdBy = s.RowID
	SET @sSql = 'SELECT doc.*, ''''  AS wUpdByCName 
	FROM ' + @sDbName + '_Doc.dbo.eDocument doc
    WHERE doc.wStatus = ''A'' AND 
    	((doc.wRefRID = '+ CAST (ISNULL(@pOpTranRID,0) AS VARCHAR(100))
	+' AND 
		doc.wCategory = '''+ + 'OPERATETRAND_FACE''' + ' and doc.wType = ''' +  'PHOTO' +''')	  	
		OR ( doc.wRefRID = '+ CAST (ISNULL(@pCustomerRID,0) AS VARCHAR(100))	
	+ ' and doc.wCategory = ''' + 'CUSTOMER''' + ' and doc.wType = ''' +  'PHOTO' +'''))
    ORDER BY
    	doc.wUpdDt DESC
	OFFSET '+CAST (ISNULL(@pPageSize,0) AS VARCHAR(100))+' * ('+ CAST (ISNULL(@pPageNum,0) AS VARCHAR(100))+' - 1) ROWS 
	FETCH NEXT '+CAST (ISNULL(@pPageSize,0) AS VARCHAR(100))+' ROWS ONLY' 

	EXECUTE(@sSql) 




END





GO
