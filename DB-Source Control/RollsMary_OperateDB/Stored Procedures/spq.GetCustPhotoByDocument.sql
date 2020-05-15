SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustPhotoByDocument]
(
/*
	版面:	營運客人Api
	Remark:  Task #39821 營運客人Api
		exec  [spq].[GetCustPhotoByDocument] '<DataSet><Record  RowID="10000000010450"/> <Record  RowID="10000000010638" /><Record  RowID="10000000010758"/></DataSet>',999,1
*/


	@pXml				XML,
    @pPageSize			INT = 999,
    @pPageNum			INT =1
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE
	@sDbName AS 		VARCHAR(100),
    @sSql AS			NVARCHAR(MAX),
	@sCustStr AS		VARCHAR(MAX),
	@sDocHandle AS		INT  
    
	/*
		SELECT doc.*, ''  AS wUpdByCName 
		FROM RollsMary_Operate_Doc.dbo.eDocument doc
		WHERE doc.wStatus = 'A' AND 
    		 doc.wCategory = 'CUSTOMER' and doc.wType = 'PHOTO'
			 AND wRefRID IN ( 10000000010450,10000000010638,10000000010758 )
		ORDER BY
    		doc.wUpdDt DESC
		OFFSET 999 * (1 - 1) ROWS 
		FETCH NEXT 999 ROWS ONLY

		RETURN;
	*/

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	--  mCustomer
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #sDataSet
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID BIGINT)

	SELECT  DISTINCT @sCustStr = (SELECT CAST( t.RowID AS VARCHAR(15)) + ',' FROM (SELECT DISTINCT CAST(RowID AS VARCHAR(15)) AS RowID FROM #sDataSet ) AS t FOR XML PATH('')) 
	FROM #sDataSet AS c

	SET @sCustStr =  SUBSTRING(@sCustStr,0,LEN(@sCustStr));

	SELECT @sDbName = DB_NAME();

	SET @sSql = 'SELECT doc.*, ''''  AS wUpdByCName 
	FROM ' + @sDbName + '_Doc.dbo.eDocument doc
    WHERE doc.wStatus = ''A'' AND 
    	 doc.wCategory = ''' + 'CUSTOMER''' + ' and doc.wType = ''' +  'PHOTO' +'''
		 AND wRefRID IN ( ' + @sCustStr + ' )		 	
    ORDER BY
    	doc.wUpdDt DESC
	OFFSET '+CAST (ISNULL(@pPageSize,0) AS VARCHAR(100))+' * ('+ CAST (ISNULL(@pPageNum,0) AS VARCHAR(100))+' - 1) ROWS 
	FETCH NEXT '+CAST (ISNULL(@pPageSize,0) AS VARCHAR(100))+' ROWS ONLY' 

	EXECUTE(@sSql) 


	IF OBJECT_ID('tempdb..#sDataSet') IS NOT NULL
		DROP TABLE #sDataSet
END







GO
