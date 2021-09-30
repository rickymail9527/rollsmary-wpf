SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	
CREATE PROCEDURE [apiGet].[SUN_GetCreditNoticeGroupList]
	/*
		
		EXEC apiGet.SUN_GetCreditNoticeGroupList
	*/
AS
BEGIN
	SET NOCOUNT ON;

	/*
		CREATE TABLE resultTable
		(
			NoticeGrp 		VARCHAR(30),
			NoticeGrpCName 	NVARCHAR(50) 
		)
	*/

	SELECT 
	lui.RecCode AS NoticeGrp,
	lui.Title AS NoticeGrpCName
	FROM dbo.LookUpItem lui
	WHERE lui.RecType = 'CREDIT_NOTICE_GRP'
	ORDER BY lui.SeqNo
	
END
GO
