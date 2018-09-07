
CREATE PROCEDURE [CRMspq].[GetDiary]
	/*  -- Header
		exec CRMspq.GetDiary 'COUNTER', 0, -1, 0, null, null, ''
		-- Detail
		exec CRMspq.GetDiary 'COUNTER', 0, 10000000010001,0, null, null, ''			
	*/
	(
		@pType varchar(10)='',
		@pRowID BIGINT = 0,
		@pParentRID BIGINT = 0,
		@pRefRID BIGINT = 0,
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

	;with cteDtlInfo as (
		Select 
			e.wParentRID,
			count(RowID) as wCnt
		from 
			dbo.eCRMDiary e
		where e.wType =@pType
				And (e.wDate between @pFrDate and @pToDate)
				and  e.wParentRID>0
		group by
			e.wParentRID
			
			
	)
	SELECT	
		e.RowID, 
		e.wParentRID,				
		e.wType,
		cast(isnull(dtl.wCnt,0) as int) as wCnt,		-- For Header
		e.wSeqNo,										-- For Detail
		e.wDate, 
		e.wRefRID, 
		(case when @pParentRID=-1 then cnt.wName else l.wTitle end) as wRefName,
		e.wTitle,		
		e.wDeptRID,	
		isnull(dept.wCName,'') as wDeptCName,	
		e.wAgentCodeIn, 
		isnull(a.wAgentCode,'') as wAgentCode, 
		isnull(a.wCName,'') as wAgentCName, 
		e.wRelateToType,
		e.wRelateToRID,
		cast((case 
				when e.wRelateToType ='CUST' then 
					cust.wCustCName 
				else 
					auth.wCName 
				end ) as nvarchar(30)) as wRelateToCName,
		e.wCaseDate, 
		e.wIsHighPriority, 
		e.wStatus, 
		e.wCreateBy, 
		e.wCreateDt, 
		c.wCName as wCreateCName,
		c.wName  as wCreateEName,
		e.wRemark, 
		e.wLineGrp,
		e.wUpdBy, 
		u.wCName as wUpdCName,
		u.wName  as wUpdEName,
		e.wUpdDt		
	FROM 
		dbo.eCRMDiary e with (nolock)
	LEFT JOIN
		cteDtlInfo dtl on dtl.wParentRID=e.RowID
	LEFT JOIN 
		dbo.mCRMCounter cnt with (nolock) on cnt.RowID=e.wRefRID and  @pParentRID=-1		-- Counter RID
	LEFT JOIN 
		dbo.mCRMLookup l with (nolock) on l.RowID=e.wRefRID and  @pParentRID>0				-- Counter Diary Type	
	LEFT JOIN 
		dbo.mUsr u with (nolock) ON u.RowID=e.wUpdBy 
	LEFT JOIN 
		dbo.mUsr c with (nolock) ON c.RowID=e.wCreateBy 
	LEFT JOIN 
		dbo.mAgent a with (nolock) on a.wAgentCodeIn=e.wAgentCodeIn	
	LEFT JOIN 
		dbo.mAgent auth with (nolock) on auth.wAgentCodeIn=e.wRelateToRID and auth.wType =e.wRelateToType
	LEFT JOIN 
		dbo.mCustomer cust with (nolock) on cust.RowID=e.wRelateToRID  and cust.wType =e.wRelateToType
	LEFT JOIN 
		dbo.mDepartment dept with (nolock) on dept.RowID=e.wDeptRID and  @pParentRID>0
	WHERE
		(isnull(@pType,'')='' or e.wType= @pType)
		AND (e.RowID=@pRowID OR ISNULL(@pRowID, 0)=0)				
		AND (ISNULL(@pLineGrp, '')='' or e.wLineGrp=@pLineGrp)		
		AND (isnull(@pParentRID, 0)=0 or e.wParentRID =@pParentRID)
		AND (isnull(@pRefRID, 0)=0 or e.wRefRID =@pRefRID)
		And (e.wDate between @pFrDate and @pToDate)		
	order by
		e.wDate desc, e.wSeqNo
END