SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[OPDB_GetValue_GetRptFollower]
(  
	/*
	版面:	報表->轉碼系統->跟單人報表
	Remark: 		@ExportExcelReport   function
	exec [apiGet].[OPDB_GetValue_GetRptFollower] '<DataSet> <Record wKey="81" /> <Record wKey="84" /><Record wKey="98" /></DataSet>'
	*/
  
	@pXML XML

)
AS
    BEGIN
        SET NOCOUNT ON;

		DECLARE  @sDocHandle INT; 
		EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

	--/* FOR edmx */
	/*
		DECLARE  @TB TABLE(
		wOperateTranDtlRowID BIGINT,
		wOperateTranRowID BIGINT,
		wIntroducer VARCHAR(14),
		wOperateRefNo VARCHAR(20),
		wGameSite VARCHAR(30),
		wTitle NVARCHAR(100),
		wCompNo INT,
		wAgentCodeIn VARCHAR(14),
		wAgentCode_Display NVARCHAR(60),
		wAgentCName NVARCHAR(60),
		wCompCName NVARCHAR(60),
		wLocation VARCHAR(50),
		wLocationGrp VARCHAR(15)

		)
		SELECT * FROM @TB
	*/
		SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY wKey ) ,
					*
			INTO    #DataSet
			FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
			WITH ( wKey BIGINT );
	
        SELECT 
			   ISNULL(eotd.RowID,'')	 AS wOperateTranDtlRowID,
				ISNULL(eot.RowID,'') AS wOperateTranRowID,
				ISNULL(eot.wIntroducer,'') AS wIntroducer,
				ISNULL(eot.wRefNo,'') AS wOperateRefNo,
				ISNULL(eotd.wGameSite,'') AS wGameSite,
				'' AS wTitle,
				
				ISNULL(eot.wAgentCodeIn,'') AS wAgentCodeIn ,
				'' AS wAgentCode_Display ,
				'' AS wAgentCName,
				ISNULL(eot.wCompNo,'') AS wCompNo ,
				'' AS wCompCName,
				''AS wLocation,
				'' AS wLocationGrp							                                                    
        FROM    
				 #DataSet AS  ecwls
                 LEFT JOIN  dbo.eOperateTranDtl eotd   ON ecwls.wKey = eotd.RowID   
				 LEFT JOIN dbo.eOperateTran eot ON eotd.wOperateTranRID = eot.RowID   
				 WHERE ISNULL(eotd.RowID,'')<>''       
    END;




GO
