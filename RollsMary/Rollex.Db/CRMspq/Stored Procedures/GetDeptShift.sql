
CREATE PROCEDURE [CRMspq].[GetDeptShift]
	-- exec CRMspq.GetDeptShift 0, '', ''
	(
		@pRowID BIGINT = 0,
		@pDeptRID BIGINT =0,		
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
		m.wDeptRID,
		dept.wCName as wDeptCName, 
		dept.wEName as wDeptEName,
		m.wName, 
		m.wStartDateTime,
		m.wEndDateTime,
		(m.wName
			+' '
			+ format(m.wStartDateTime, 'HH:mm')
			+' - ' 
			+format(m.wEndDateTime, 'HH:mm')
		) as wDeptShiftName_Display,	
		m.wStatus,	
		m.wLineGrp, 
		m.wUpdBy, 
		u.wCName AS wUpdName,
		m.wUpdDt		
	FROM
		dbo.mCRMDeptShift m
	INNER JOIN 
		dbo.mDepartment dept on dept.RowID=m.wDeptRID
	LEFT JOIN 
		mUsr u ON u.RowID=m.wUpdBy     
	WHERE 
		(m.RowID=@pRowID OR ISNULL(@pRowID, 0)=0)	
		AND (m.wDeptRID=@pDeptRID OR ISNULL(@pDeptRID, 0)=0)	
		AND	(ISNULL(@pName,'')='' OR m.wName LIKE N'%' +@pName +N'%')		
		AND (isnull(@pLineGrp,'')='' or m.wLineGrp=@pLineGrp)
		AND (isnull(@pStatus,'')='' or m.wStatus=@pStatus)
	ORDER BY 
		dept.wSeqNo
END