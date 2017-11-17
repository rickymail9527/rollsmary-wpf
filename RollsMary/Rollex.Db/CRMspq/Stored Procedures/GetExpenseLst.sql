
create PROCEDURE [CRMspq].[GetExpenseLst]
	-- exec CRMspq.GetExpenseLst 10000000010002, '', '', 'Y'    -- For Combox Box
	-- exec CRMspq.GetExpenseLst 0, '', 'A', 'N'				 -- ALL Active Status only
	-- exec CRMspq.GetExpenseLst 0, '', 'S', 'N'				 -- ALL Suspend Status only
	-- exec CRMspq.GetExpenseLst 0, '', '',  'N'				 -- ALL return
	(
		@pRowID BIGINT = 0,		
		@pLineGrp NVARCHAR(10)='',
		@pStatus varchar(1)='',
		@pIncludeRowIDAndActive varchar(1)='N'		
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
		m.wStatus				
	FROM
		dbo.mCRMExpense m
	WHERE 
		(ISNULL(@pRowID, 0)=0 or m.RowID=@pRowID or @pIncludeRowIDAndActive='Y' )	
		AND (isnull(@pLineGrp,'')='' or m.wLineGrp=@pLineGrp)
		AND (isnull(@pStatus,'')='' or (m.wStatus=@pStatus and @pIncludeRowIDAndActive='N'))
		AND (@pIncludeRowIDAndActive='N' or (@pIncludeRowIDAndActive='Y' and (m.RowID=@pRowID or m.wStatus='A') ) )
END