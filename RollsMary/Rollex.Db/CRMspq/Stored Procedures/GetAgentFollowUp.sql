


CREATE PROCEDURE [CRMspq].[GetAgentFollowUp]
    (
		/*
			exec CRMspq.GetAgentFollowUp 0, '', 0, 0, ''
		*/
		@pRowID	 bigint	= 0,
		@pAgentCodeIn varchar(14)='',		
		@pDeptRID bigint =0,
		@pTeamRID bigint =0,
		@pLineGrp NVARCHAR(10)=''		
    )
AS
    BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;	
	
	    SELECT	
			e.RowID, 
			e.wAgentCodeIn, 
			a.wAgentCode,	
			a.wAgentCode_Old,	
			a.wAgentCode_Display, 
			a.wCName as wAgentCName,	
			dept.wCName as wDeptCName,
			dept.wEName as wDeptEName,
			e.wTeamRID, 
			t.wCName as wTeamCName,
			t.wName as wTeamEName,
			t.wCountryCode,
			c.wCName as wCountryCName,
			c.wEName as wCountryEName,
			e.wIsDenyContact, 			
			e.wRemark, 
			e.wSortSeqNo,
			e.wLineGrp,
			e.wUpdBy, 
			u.wCName as wUpdName,
			e.wUpdDt 			
		FROM
			dbo.eCRMAgentFollowUp e 
		INNER JOIN
			dbo.mAgent a on a.wAgentCodeIn=e.wAgentCodeIn
		LEFT JOIN
			dbo.mUsr u on u.RowID=e.wUpdBy		
		INNER JOIN 
			dbo.mTeam t on t.RowId=e.wTeamRID
		INNER JOIN 
			dbo.mDepartment dept on dept.RowID=t.wDeptRID
		INNER JOIN 
			dbo.mCountry c on c.wCountryCode=t.wCountryCode
		WHERE 
			(e.RowID=@pRowID OR ISNULL(@pRowID, 0) = 0)	
		AND 
			(dept.RowID=@pDeptRID OR ISNULL(@pDeptRID, 0) = 0)		
		AND 
			(e.wTeamRID=@pTeamRID OR ISNULL(@pTeamRID, 0) = 0)					
		AND 
			(e.wLineGrp=@pLineGrp OR isnull(@pLineGrp,'')='')	
		AND 
			(e.wAgentCodeIn=@pAgentCodeIn OR ISNULL(@pAgentCodeIn, '') = '')			
    END;