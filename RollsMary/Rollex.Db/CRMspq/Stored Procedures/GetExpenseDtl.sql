
CREATE PROCEDURE [CRMspq].[GetExpenseDtl]
	-- exec CRMspq.GetExpenseDtl 0, '', ''
	(
		@pRowID BIGINT = 0,	
		@pSearchKey NVARCHAR(20)='',	
		@pName NVARCHAR(30)='',
		@pLineGrp NVARCHAR(10)='',
		@pStatus varchar(1)=''		
	)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;	

	SELECT
		m.RowID,
		m.wExpRID, 
		isnull(h.wName,'') as wExpName,		
		m.wName, 
		m.wSearchKey,
		m.wGiftRID,
		isnull(g.wName,'') as wGiftName,
		m.wGiftDtlRID,
		isnull(gdtl.wName,'') as wGiftDtlName,
		m.wStatus,	
		m.wLineGrp, 
		m.wUpdBy, 
		m.wUpdDt,
		isnull(u.wCName,'') AS wUpdName			
	FROM
		dbo.mCRMExpenseDtl m
	INNER JOIN 
		dbo.mCRMExpense h ON h.RowID=m.wExpRID
	LEFT JOIN 
		dbo.mUsr u ON u.RowID=m.wUpdBy     
	LEFT JOIN 
		dbo.mCRMGift g ON g.RowID=m.wGiftRID
	LEFT JOIN 
		dbo.mCRMGiftDtl gdtl ON gdtl.RowID=m.wGiftDtlRID
	WHERE 
		(m.RowID=@pRowID OR ISNULL(@pRowID, 0)=0)
		AND	(ISNULL(@pSearchKey,'')='' or m.wSearchKey LIKE N'%'+ @pSearchKey +N'%')	
		AND	(ISNULL(@pName,'')='' OR m.wName LIKE N'%' +@pName +N'%')		
		AND (isnull(@pLineGrp,'')='' or m.wLineGrp=@pLineGrp)
		AND (isnull(@pStatus,'')='' or m.wStatus=@pStatus)
END