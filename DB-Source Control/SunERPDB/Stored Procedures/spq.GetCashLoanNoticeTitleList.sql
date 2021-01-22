SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCashLoanNoticeTitleList]
/*
	Description:
	************
	現金借貸 -- 聯絡報告 -- 現金通報類型List
	
	Example Execution:
	******************
		EXEC [SUNERP].[spq].[GetCashLoanNoticeTitleList]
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
	CASE WHEN RecCode = 'CASHLOANFAILACC' THEN 'NOTICEFLOW4' 
	WHEN RecCode 
	IN ('CASHLOANNOSOLUTIONACC',
	'CASHLOANSOLUTIONFOLLOWUPACC')	
	THEN  'NOTICEFLOW1' 
	ELSE 'NOTICEFLOW1' 
	END AS NoticeFlowType
	FROM dbo.LookUpItem WHERE RecType = 'CASHLOAN_NOTICE_TITLE'
	


	
END
GO
