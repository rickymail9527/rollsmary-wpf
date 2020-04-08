SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/*
		版面: Layer 2 pop up
		EXEC [spq].[GetAgentContactByAgentCodeIn] '1000031235'
	*/
CREATE PROCEDURE [spq].[GetAgentContactByAgentCodeIn]
    @pAgentCodeIn VARCHAR(14)
AS
BEGIN
    SET NOCOUNT ON;	

    SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '');

		
	SELECT  
		ac.RowID, 
		ac.wAgentCodeIn, 
		ma.wAgentCode_Display,
		ac.wCurDateTime, 
		ac.wDeptRid, 
		md.wCName AS wDepartmentCName,
		md.wEName AS wDepartmentEName,
		ac.wTeamRid, 
		mt.wName AS wTeamName,
		ac.wContactMethod, 
		ac.wContactCategory,
		ac.wContactPersonRid, 
		u.wCName AS wContactPersonCName,
		ac.wContactNumber, 
		ac.wContactLocation, 
		ac.wContactDateTime, 
		ac.wContactContent,
		ac.wCurrCode, 
		ac.wExpenseAmt, 
		ac.wTeamShare, 
		ac.wDeptShare, 
		ac.wRemark, 
		ac.wStatus, 
		ac.wUpdBy, 
		ac.wUpdDt,
		ac.wCrtBy, 
		ac.wContactStatus
	FROM dbo.eAgentContact ac
	LEFT JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = ac.wAgentCodeIn
	LEFT JOIN dbo.mDepartment md
		ON md.RowID = ac.wDeptRid
	LEFT JOIN dbo.mTeam mt
		ON ac.wTeamRid = mt.RowID
		AND mt.wYearMth = ''
	LEFT JOIN dbo.mUsr u 
		ON u.RowID = ac.wContactPersonRid
	WHERE    
		( @pAgentCodeIn = '' OR ac.wAgentCodeIn = @pAgentCodeIn)
	ORDER BY
		ac.wContactDateTime DESC
		
END;




GO
