SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRptCompNameByLang]
(
	/*
		exec spq.GetRptCompNameByLang 'zh-TW'
		exec spq.GetRptCompNameByLang 'en-GB'
		exec spq.GetRptCompNameByLang 'ko-KR'
		exec spq.GetRptCompNameByLang 'ja-JP'
		exec spq.GetRptCompNameByLang ''
	*/
	@pLangCode varchar(10)=''
)
AS
BEGIN	
	SET NOCOUNT ON;
	
	-- dbmtl
	/*
	declare @sRtnList table (
		wCompNo			int not null, 
		wName			nvarchar(60),
		wShortName		nvarchar(20), 
		wCageCodeIn     varchar(14),
		wCageName       nvarchar(50),
		wLocation		varchar(50), 
		wLocationName	nvarchar(60),
		wLocationGrp	varchar(15), 
		wStatus			char(1),
		wLang			varchar(15)
	)
	Select * from @sRtnList
	return 
	*/
	

	declare @sLangList table (
		wLang varchar(15)
	)
	
	-- Get Default Exist Lang Code
	insert @sLangList (wLang)
		select wLang from mLookUpLang where wType='TT_COMPANY' AND wCode='10' group by wLang



	;with cteCompLst as (
		SELECT 
			cast(mc.wCompNo as varchar) as wCompNo, mc.wCName as wName, mc2.wShortName, mc2.wCageCodeIn, mc2.wCageCodeIn AS wCageName, wLocation, wLocationGrp, mc.wStatus
		FROM 
			dbo.mCompany mc with (nolock)
		INNER JOIN dbo.mCage mc2
			ON mc2.wCompNo = mc.wCompNo
		union all
		SELECT 
			cast(0 as varchar) as wCompNo, N'集團' as wName,  N'集團' as wShortName, cast(0 as varchar) as wCageCodeIn, N'集團' AS wCageName, '' as wLocation,  '' as wLocationGrp, 'A' as wStatus	
	),	
	cteCompList as (
		Select 
			cast(wCompNo as varchar) as wCompNo, wName, wShortName, wCageCodeIn, wCageName, wLocation, wLocationGrp, wStatus, wLang 
		from cteCompLst
		cross join 
			@sLangList 		
	)
	-- Return
	Select 
		cast(wCompNo as int) as wCompNo, 
		(case when isnull(lul.wTitle,'')='' then c.wName else lul.wTitle end) as wName, 
		(case when isnull(shortName.wTitle,'')='' then c.wShortName else shortName.wTitle end) as wShortName,
		c.wCageCodeIn,
		(case when isnull(cage.wTitle,'')='' then c.wCageName else cage.wTitle end) as wCageName,
		wLocation, 
		(case when isnull(loc.wTitle,'')='' then lp.wTitle else loc.wTitle end) as wLocationName,
		wLocationGrp, 
		wStatus, 
		c.wLang
	from 
		cteCompList c
	left join
		dbo.mLookUpLang lul on lul.wType='TT_COMPANY' and lul.wCode=c.wCompNo and lul.wLang=c.wLang
	left join
		dbo.mLookUpLang shortName on shortName.wType='TT_COMP' and shortName.wCode=c.wCompNo and shortName.wLang=c.wLang
	left join
		dbo.mLookUp lp on lp.wType='COUNTRY' and lp.wCode=c.wLocation 
	left join
		dbo.mLookUpLang loc on loc.wType='TT_LOCATION' and loc.wCode=c.wLocation  and loc.wLang=c.wLang
	left join
		dbo.mLookUpLang cage on cage.wType='TT_CAGE' and cage.wCode=c.wCageName  and cage.wLang=c.wLang
	where
		(@pLangCode='' or c.wLang=@pLangCode)
	order by 
		wCompNo
	

END

GO
