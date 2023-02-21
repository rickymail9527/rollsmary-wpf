
CREATE PROCEDURE [CRMspq].[GetGift]
	-- exec CRMspq.GetGift 0, '', ''
	(
		@pRowID BIGINT = 0,		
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
		m.wLineGrp, 
		m.wName, 
		m.wStatus,	
		m.wUpdBy, 
		m.wUpdDt,
		u.wCName AS wUpdName			
	FROM
		dbo.mCRMGift m
	LEFT JOIN 
		mUsr u ON u.RowID=m.wUpdBy     
	WHERE 
		(m.RowID=@pRowID OR ISNULL(@pRowID, 0)=0)	
		AND	(ISNULL(@pName,'')='' OR m.wName LIKE N'%' +@pName +N'%')		
		AND (isnull(@pLineGrp,'')='' or m.wLineGrp=@pLineGrp)
		AND (isnull(@pStatus,'')='' or m.wStatus=@pStatus)
END