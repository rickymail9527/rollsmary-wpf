CREATE PROCEDURE [spq].[GetOperateTranInfo_IdentifyFace](
/*
	版面： 場面管理Dtl->FaceProcess
	Remark: 取得識別信息
*/
	@pXML XML
)
AS
BEGIN	
	SET NOCOUNT ON;
	DECLARE @sDocHandle INT;

	DECLARE @sKeyList TABLE(
		wKey  nvarchar(50),
		wTableName nvarchar(100)
	);

	EXEC sp_xml_preparedocument  @sDocHandle OUTPUT,@pXML;

	INSERT INTO @sKeyList(wKey, wTableName)
		SELECT wKey, wTableName 
			FROM OPENXML(@sDocHandle, 'DataSet/Record', 1)
			WITH(
				wKey nvarchar(50),
				wTableName nvarchar(100)
			);

	SELECT RowID, t.wAgentCodeIn, wCustomerRID, wCustCName, wRefNo, wFaceGroupGuid 
		FROM [dbo].[eOperateTran] AS t LEFT OUTER JOIN
			 @sKeyList AS fg ON t.wFaceGroupGuid = fg.wKey AND fg.wTableName = 'eOperateTran_wFaceGroupGuid'
			 LEFT OUTER JOIN @sKeyList AS r ON t.wRefNo = r.wKey AND r.wTableName = 'eOperateTran_wRefNo' 
		WHERE fg.wKey IS NOT NULL OR R.wKey IS NOT NULL;
	
END