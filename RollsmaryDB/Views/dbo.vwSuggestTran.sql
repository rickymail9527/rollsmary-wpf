SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO










CREATE VIEW [dbo].[vwSuggestTran]
AS
Select s.RowID, s.wCompNo, s.wCageCodeIn, s.wLocation, s.wCurDateTime, s.wAgentCodeIn, 
	s.wCustFeature, s.wRemark, s.wUpdBy, s.wUpdDt, s.wUserLineGrp,s.wStatus,
	a.wAgentCode as wAgentCode, a.wCName as wAgentCName, a.wEName as wAgentEName, a.wLineGrp, a.wViewGrp,
	c.wCName as wCompCName, c.wEName as wCompEName, c.wSortSeq as wCompSeq, k.wCName as wDeptDesc,
	p.wCName as wUpdCName, p.wName as wUpdEName, a.wAgentCode_Display
	FROM eSuggestTran s
	Left Join mAgent a on a.wAgentCodeIn = s.wAgentCodeIn 
	Left Join mCompany c on c.wCompNo=s.wCompNo
	Left Join mDepartment k on k.wCode = s.wLocation and k.wUserLineGrp=s.wUserLineGrp
	Left Join mUsr p on p.RowId = s.wUpdBy 	
	WHERE s.wStatus = 'A'














GO
