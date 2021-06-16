SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[GetTelebetRequestAccountLst](
-- exec [spq].[GetTelebetRequestAccountLst]
    @pFromDate DATETIME2,
	@pToDate DATETIME2,
	@pFirstName NVARCHAR(50) = '',
	@pAddress NVARCHAR(100) = '',
	@pTelbDialCode VARCHAR(5) = '',
	@pTelbTel  VARCHAR(20) = '',
	@pApprovedStatus VARCHAR(1) = '',
	@pWorldCheckStatus VARCHAR(1) = '',
	@pRecStatus VARCHAR(1) = '',
	@pPageSize INT = 20,
	@pPageNum INT =1
) AS 
BEGIN
SET NOCOUNT ON;
SET @pPageSize	= ISNULL(@pPageSize, 20);
SET @pPageNum	= ISNULL(@pPageNum, 1);

;WITH cteAllTelebetAccount AS(
   SELECT RowID, CrtTimestamp, LastName, FirstName, TelbDisplayName, TelbDialCode, TelbTel, Ratio, CurrCode, 
   CreditAmount, IsReadyRemittance, ContactIM, ApprovedStatus, WorldCheckStatus, RecStatus, [Address], Remark, UpdBy, UpdDT
   FROM [dbo].[TelebetRequestAccount]
),cteCnt AS(
   SELECT COUNT(RowID) AS wCnt FROM cteAllTelebetAccount
)
,cteData AS(
	SELECT RowID, CrtTimestamp, LastName, FirstName, TelbDisplayName, TelbDialCode, TelbTel, Ratio, CurrCode, 
		CreditAmount, IsReadyRemittance, ContactIM, ApprovedStatus, WorldCheckStatus, RecStatus, [Address], Remark, UpdBy, UpdDT
	FROM cteAllTelebetAccount
	WHERE  (CrtTimestamp >= ISNULL(@pFromDate, '1990-01-01')) 
	  AND (CrtTimestamp <= ISNULL(@pToDate, '2099-12-31')) 
      AND (ISNULL(@pFirstName,'') = '' OR ISNULL(@pFirstName,'') = FirstName)
	  AND (ISNULL(@pAddress,'') = '' OR [Address] LIKE ('%' + ISNULL(@pAddress,'')+ '%'))
	  AND (ISNULL(@pTelbDialCode,'') = '' OR TelbDialCode = ISNULL(@pTelbDialCode,''))
	  AND (ISNULL(@pTelbTel,'') = '' OR TelbTel LIKE ('%' + ISNULL(@pTelbTel,'')+ '%'))
	  AND (ISNULL(@pApprovedStatus,'') = '' OR ISNULL(@pApprovedStatus,'') = ApprovedStatus)
	  AND (ISNULL(@pWorldCheckStatus,'') = '' OR ISNULL(@pWorldCheckStatus,'') = WorldCheckStatus)
	  AND (ISNULL(@pRecStatus,'') = '' OR ISNULL(@pRecStatus,'') = RecStatus)
	ORDER BY CrtTimestamp DESC
	OFFSET (@pPageNum-1)*@pPageSize ROWS
	FETCH NEXT @pPageSize ROWS ONLY
) 
SELECT tf.*,cc.wCnt
FROM  cteData tf, cteCnt cc 

END
GO
