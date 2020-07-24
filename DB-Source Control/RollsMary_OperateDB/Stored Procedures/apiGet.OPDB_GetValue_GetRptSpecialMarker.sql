SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE [apiGet].[OPDB_GetValue_GetRptSpecialMarker] 
( 
/*
	版面:	報表->轉碼系統->營運借貸報表->借貸現況表
	Remark: 用於關聯eOperateTran的wRefNo和wStatus 		@ExportExcelReport @ExportPDFReport  function
			exec  [apiGet].[OPDB_GetValue_GetRptSpecialMarker] '<DataSet><Record wKey="YTA014531" /> </DataSet>'
*/
@pXML XML 

)
AS
    BEGIN
        SET NOCOUNT ON;

        DECLARE @sDocHandle INT; 
        EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

	--/* FOR edmx */
	/*
		DECLARE  @TB TABLE(
		wRefNo VARCHAR(20),
		wStatus CHAR(1)
		)
		SELECT * FROM @TB
	*/
        SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY wKey ) ,
                *
        INTO    #DataSet
        FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
			WITH ( wKey VARCHAR(20) );
	
        SELECT  eo.wRefNo ,
                eo.wStatus
        FROM    #DataSet  AS iou
                LEFT JOIN eOperateTran  AS eo ON eo.wRefNo = iou.wKey
        WHERE   ISNULL(eo.wRefNo, '') <> '';

        IF OBJECT_ID('tempdb..#DataSet') IS NOT NULL
            DROP TABLE #DataSet;

				  
    END;



GO
