SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[OPDB_GetOperateTranStatus_ByRefNo]
(
	/*
	版面:	貸款管理-->營運貸款管理Lst
	Remark: RollsMary調用RollsMary_Operate的時候用到
	*/
	@pXML XML
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sDocHandle	INT

	DECLARE @sKeyList TABLE (
	    wKey	NVARCHAR(100)
	);

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	INSERT INTO @sKeyList(wKey)
	SELECT
	    wKey
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		wKey	NVARCHAR(100)
	);

	SELECT DISTINCT
		opt.wRefNo, opt.wStatus as wOperateStatus,
		(CASE WHEN opt.wStatus = '1' THEN N'設定中' WHEN opt.wStatus = '2' THEN N'在場' WHEN opt.wStatus = '3' THEN N'離場' WHEN opt.wStatus = '4' THEN N'結算' END) as wOperateStatusDesc
		FROM  [dbo].[eOperateTran] AS opt INNER JOIN
				@sKeyList AS k ON  opt.wRefNo = k.wKey
END

GO
