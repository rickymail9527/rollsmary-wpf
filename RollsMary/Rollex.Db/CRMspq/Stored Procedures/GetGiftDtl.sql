
CREATE PROCEDURE [CRMspq].[GetGiftDtl]
	-- exec CRMspq.GetGiftDtl 0, '', ''
	(
		@pRowID BIGINT = 0,
		@pGiftRID BIGINT = 0,				
		@pName NVARCHAR(30)='',
		@pStatus varchar(1)='',
		@pLineGrp nvarchar(10)=''
	)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;	
	
	SELECT
		m.RowID, 
		m.wName, 
		m.wGiftRID,
		h.wName as wGiftName,
		h.wStatus as wGiftStatus, 		
		m.wStatus,	
		u.wCName AS wUpdName,
		m.wUpdBy,
		m.wUpdDt,
		m.wLineGrp		
	FROM
		dbo.mCRMGiftDtl m
	INNER JOIN 
		dbo.mCRMGift h on h.RowID=m.wGiftRID
	LEFT JOIN 
		dbo.mUsr u ON u.RowID=m.wUpdBy
	WHERE 
		(m.RowID=@pRowID OR ISNULL(@pRowID, 0)=0)	
		AND	(ISNULL(@pName,'')='' OR m.wName LIKE N'%' +@pName +N'%')				
		AND (ISNULL(@pGiftRID, 0)=0 or m.wGiftRID=@pGiftRID)
		AND (ISNULL(@pStatus,'')='' or m.wStatus =@pStatus)
		AND (ISNULL(@pLineGrp,'')='' or m.wLineGrp =@pLineGrp)
END