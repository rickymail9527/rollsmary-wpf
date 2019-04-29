SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE  [apiGet].[CRMDB_GetAgentFollow]
(	
	-- CRM Dashboard
	-- 12.0 Get Agent Follow 跟進組別
	-- exec [apiGet].[CRMDB_GetAgentFollow] '1000010180'
	@pAgentCodeIn	VARCHAR(14)		-- AgentCodeIn
)
AS
BEGIN
	SET NOCOUNT ON
	--dbml
	
	--declare @sRtnList table (
	--	wRid				bigint,
	--	wType				varchar(10),	
	--	wTeamName			nvarchar(80) default(''),
	--	wDepartmentName		nvarchar(100) default(''),
	--	wStaffName			nvarchar(60) default(''),
	--	wStaffFollowStatus  varchar(10) default('')
	--)
	--select * from  @sRtnList
	--return
	

	CREATE TABLE #sAgentFollowLst (
		wRid				bigint,
		wType				varchar(10),	
		wTeamName			nvarchar(80) default(''),
		wDepartmentName		nvarchar(100) default(''),
		wStaffName			nvarchar(60) default(''),
		wStaffFollowStatus  varchar(10) default('')
	)

	INSERT INTO #sAgentFollowLst (wRid, wType, wTeamName, wDepartmentName)
	  SELECT 
			maf.RowID,		
			'H' as wType,		
			mt.wName AS wTeamName,
			md.wCName AS wDepartmentName
		FROM 
			dbo.mAgentFollow maf with (nolock)
		INNER JOIN 
			dbo.mAgent ma with (nolock) on ma.wAgentCodeIn =maf.wAgentCodeIn
		LEFT JOIN 
			dbo.mDepartment md with (nolock) ON md.RowID = maf.wDeptRid
		LEFT JOIN 
			dbo.mTeam mt with (nolock) ON mt.RowID = maf.wTeamRid	AND mt.wYearMth = ''
		WHERE 
			maf.wAgentCodeIn =@pAgentCodeIn 
			and	maf.wStatus = 'A'
			AND maf.wYearMth = ''


	INSERT INTO #sAgentFollowLst (wRid, wType, wStaffName, wStaffFollowStatus)
		SELECT 				
			mafd.wAgentFollowRid,
			'D' as wType,
			mu.wCName,
			mafd.wStatus
		FROM 
			dbo.mAgentFollowDtl mafd with (nolock)
		inner join 
			#sAgentFollowLst f on  f.wRid =mafd.wAgentFollowRid
		INNER JOIN 
			dbo.mUsr mu with (nolock) ON mu.RowID = mafd.wUsrRid
		where 
			mafd.wYearMth = ''

	SELECT * FROM #sAgentFollowLst 

	IF OBJECT_ID('tempdb..#sAgentFollowLst') IS NOT NULL
		DROP TABLE #sAgentFollowLst

END
GO
