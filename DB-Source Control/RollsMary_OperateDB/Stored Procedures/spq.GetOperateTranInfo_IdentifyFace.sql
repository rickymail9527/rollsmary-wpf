SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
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
		wKey  NVARCHAR(50),
		wTableName NVARCHAR(100)
	);

	EXEC sp_xml_preparedocument  @sDocHandle OUTPUT,@pXML;

	INSERT INTO @sKeyList(wKey, wTableName)
		SELECT wKey, wTableName 
			FROM OPENXML(@sDocHandle, 'DataSet/Record', 1)
			WITH(
				wKey NVARCHAR(50),
				wTableName NVARCHAR(100)
			);

	SELECT t.RowID, t.wAgentCodeIn, t.wCustomerRID, t.wCustCName, c.wNickName AS wCustNickName,
			ISNULL(c.wIsBlackList,'N') AS wIsBlackList,c.wBlackListRemark,  -- Task #37422加黑名單SETTING, REMARK 20171130
			t.wRefNo, t.wFaceGroupGuid 
		FROM [dbo].[eOperateTran] AS t LEFT OUTER JOIN
			 @sKeyList AS fg ON t.wFaceGroupGuid = fg.wKey AND fg.wTableName = 'eOperateTran_wFaceGroupGuid'
			 LEFT OUTER JOIN @sKeyList AS r ON t.wRefNo = r.wKey AND r.wTableName = 'eOperateTran_wRefNo' 
			 INNER JOIN dbo.mCustomer c ON c.RowID = t.wCustomerRID
		WHERE fg.wKey IS NOT NULL OR R.wKey IS NOT NULL;
	
END

GO
