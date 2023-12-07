SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetSMSMessageLang]
/*
	版面:	SMS查詢(營運)
	Remark:  用於初始化數據		@LoadSMSDtlMsg  function
*/
	@pRefRowID BIGINT
AS
BEGIN
	SET NOCOUNT ON;
	WITH cteData AS
	(
		SELECT es.[RowID]
			,es.[wRefRowID]
			,es.[wLang]
			,es.[wMessage]
		FROM [dbo].[eSMSMessage] AS es
		LEFT JOIN [dbo].[eSMSDtl] AS el
			ON es.wRefRowID = el.wRefRowID AND
				es.wLang = el.wLang
		WHERE es.wRefRowID = @pRefRowID
	),cteCnt AS(
		SELECT COUNT(*) AS wRecordCount FROM cteData
		)
	SELECT * FROM cteData,cteCnt
END


GO
