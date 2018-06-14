SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [dbo].[spqGetVLineMasterCodeLookup]
(
	@pType		AS varchar(20) = 'compno' --expType, compNo, langCode
)
AS
BEGIN
	SET NOCOUNT ON;
	SET @pType = LOWER(ISNULL(@pType,'compno'));
     IF @pType = 'compNo'
	 BEGIN
		SELECT CAST(wCompNo AS varchar) AS wCode,wCName AS wName, wStatus
			FROM [dbo].[mCompany] 
			GROUP BY wCompNo,wCName,wStatus
	 END
	 ELSE IF @pType = 'expType'
	 BEGIN
		SELECT wExpTypeCode AS wCode, wCName AS wName, wStatus 
			FROM [dbo].[mExpense]
			GROUP BY wExpTypeCode,wCName,wStatus
			order by wExpTypeCode,wCName,wStatus
	 END
	 ELSE IF @pType = 'langCode'
	 BEGIN
		SELECT wCode, wName = wTitle, wStatus = wActive FROM mLookup lu WHERE wType = 'ACCT_SPOKEN' 
	 END

END



GO
