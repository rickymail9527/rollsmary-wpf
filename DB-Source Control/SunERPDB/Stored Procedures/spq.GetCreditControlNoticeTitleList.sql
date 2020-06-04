SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlNoticeTitleList]
/*
	Description:
	************
	聯絡報告 -- 通報類型List
	
	Example Execution:
	******************
		EXEC [SUNERP].[spq].[GetCreditControlNoticeTitleList]
	*/
    
AS
BEGIN
	SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE
	(
		Title NVARCHAR(50), 
		NoticeFlowType VARCHAR(10)
	);

	*/

	SELECT Title,
	CASE WHEN RecCode = 'SOLUTIONFAILACC' THEN 'NOTICEFLOW2' 
	WHEN RecCode = 'SOLUTIONREPEATFAILACC' THEN 'NOTICEFLOW3' 
	WHEN RecCode 
	IN ('AGGRAVATEFAILACC',
	'DEPTSOLUTIONFAILACC',
	'PRESFAILACC',
	'PRESAGGRAVATEFAILACC')	THEN  'NOTICEFLOW4' ELSE 'NOTICEFLOW1' 
	END AS NoticeFlowType
	FROM dbo.LookUpItem WHERE RecType = 'CREDIT_NOTICE_TITLE'
	


	
END


GO
