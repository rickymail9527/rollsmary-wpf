SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCashLoanOptionsList]
	/*
		EXEC [spq].[GetCashLoanOptionsList]
	*/
    
AS
BEGIN
	SET NOCOUNT ON;
	/*
		DECLARE @sResult TABLE
		(		
			OptionType			varchar(30), 
			OptionCode			VARCHAR(30), 
			Title				NVARCHAR(50), 		
			SeqNo				INT,
			RecDesc				NVARCHAR(50)
		);
	*/

	SELECT
		mlu.RecType AS OptionType,
		mlu.RecCode AS OptionCode,
		mlu.Title AS Title,		
		mlu.SeqNo AS SeqNo,
		mlu.RecDesc
	FROM dbo.LookUpItem mlu
	WHERE 
		mlu.RecType IN (
			'CASHLOAN_FILTER_STATUS',
			'CASHLOAN_FILTER_DEPT',
			'CASHLOAN_FOLLOW_STATUS',
			'CASHLOAN_SIGN_STATUS',
			'CASHLOAN_NOTICE_GRP',
			'CASHLOAN_NOTICE_TITLE'
		)
		AND mlu.RecStatus = 'A'
	ORDER BY mlu.RecType, mlu.SeqNo

END
GO
