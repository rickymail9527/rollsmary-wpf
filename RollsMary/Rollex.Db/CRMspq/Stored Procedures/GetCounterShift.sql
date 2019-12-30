
CREATE PROCEDURE [CRMspq].[GetCounterShift]
	-- exec CRMspq.GetCounterShift 0, 0, '2015-01-01', '2016-08-01', ''
	(
		@pRowID BIGINT = 0,
		@pCounterRID BIGINT = 0,
		@pFrDate date=null, 
		@pToDate date=null, 
		@pLineGrp nvarchar(10)=''		
	)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;	
	
	if @pFrDate is null and @pToDate is null
	begin
		set @pFrDate ='1900-01-01'
		set @pToDate ='2099-12-31'
	end
	else if @pFrDate is null and @pToDate is not null
	begin
		set @pFrDate ='1900-01-01'		
	end
	else if @pFrDate is not null and @pToDate is null
	begin
		set @pToDate ='2099-12-31'		
	end

	SELECT 
		e.RowID, 
		e.wCounterRID, 
		cnt.wName as wCounterName,
		e.wDate,
		ds.wDeptRID,
		dept.wCName as wDeptCName,
		dept.wEName as wDeptEName, 
		e.wDeptShiftRID, 
		ds.wName as wDeptShiftName,
		ds.wStartDateTime, 
		ds.wEndDateTime,
		(ds.wName
			+' '
			+ format(ds.wStartDateTime, 'HH:mm')
			+' - ' 
			+format(ds.wEndDateTime, 'HH:mm')
		) as wDeptShiftName_Display,		
		e.wRemark, 
		e.wLineGrp, 
		e.wCreateBy, 
		c.wCName as wUpdCName,
		c.wName  as wUpdEName,
		e.wCreateDt, 
		e.wUpdBy, 
		u.wCName as wUpdCName,
		u.wName  as wUpdEName,
		e.wUpdDt           
	FROM 
		dbo.eCRMCounterShift e with (nolock)
	INNER JOIN 
		dbo.mCRMCounter cnt with (nolock) on cnt.RowID=e.wCounterRID
	INNER JOIN
		dbo.mCRMDeptShift ds with (nolock) on ds.RowID=e.wDeptShiftRID
	INNER JOIN
		dbo.mDepartment dept with (nolock) on dept.RowID=ds.wDeptRID
	LEFT JOIN 
		mUsr u with (nolock) ON u.RowID=e.wUpdBy 
	LEFT JOIN 
		mUsr c with (nolock) ON c.RowID=e.wCreateBy 
	WHERE
		(e.RowID=@pRowID OR ISNULL(@pRowID, 0)=0)				
		AND (ISNULL(@pLineGrp, '')='' or e.wLineGrp=@pLineGrp)		
		AND (isnull(@pCounterRID, 0)=0 or e.wCounterRID =@pCounterRID)
		And (e.wDate between @pFrDate and @pToDate)
	ORDER BY
		e.wDate desc
END