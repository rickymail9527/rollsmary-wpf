SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [apiGet].[RS_APP_GetSubAgentLevelInfo]
(	

	/*
		Finance App
		4.8 Get Sub Agent Level Info 下線管理-下線列表
		下線列表
	*/

	-- exec [apiGet].[Finance_GetSubAgentLevelInfo] '1000010234'	
	
	@pAgentCodeIn	VARCHAR(14),		
	@pPageNo		INT = 0,
	@pPageSize		INT = 100,
	@pAppType VARCHAR(20)=''       

)
AS
BEGIN
	SET NOCOUNT ON

	--FOR DBML
	
	--Select 
	--	cast(1	as int )			as wLevel,
	--	cast('' as varchar(14))		as wAgentCodeIn,
	--	cast(1	as int)				as wAgentLevel,
	--	cast('' as nvarchar(40))	as wAgentCode,
	--	cast('' as nvarchar(30))	as wAgentCode_Display,
	--	cast('' as nvarchar(60))	as wAgentCName,
	--	cast('' as varchar(14))		as wAgentCodeIn_Up,
	--	cast(1	as int)				as wAgentLevel_Up, 
	--	cast('' as nvarchar(40))	as wAgentCode_Up,
	--	cast('' as nvarchar(30))	as wAgentCode_Display_Up,
	--	cast(''	as nvarchar(60))	as wAgentCName_Up,
	--	cast(1	as int)				as wDirectDownLine,
	--	cast(1	as int)				as wTotalDownLine,
	--	CAST(GETDATE() AS DATETIME2) AS wCreateDate	
	--return
	
	
	CREATE TABLE #sAgentLevelInfo
	(
		wLevel			int,
		wAgentCodeIn	varchar(14),
		wAgentLevel		int,
		wAgentCodeIn_Up	varchar(14), 
		wAgentLevel_Up	int, 
		wDirectDownLine	int,
		wTotalDownLine	int
	)
	declare @sCurLevel int,	@sYearMth varchar(6)
	-- Get Current YearMth
	SELECT 
		@sYearMth = wYear + wMonth 
	FROM RollsMary.dbo.mSettlePeriod 
	WHERE wCompNo = 10 AND CAST(GETDATE() AS DATE) BETWEEN wStartDate AND wEndDate 
	
	
	-- Get Agent Level
	Select 
		@sCurLevel=wAgentLevel 
	from 
		RollsMary.dbo.mAgent with (nolock) 
	where 
		wAgentCodeIn=@pAgentCodeIn

	--
	;with cteAgentLevel as
	(
		SELECT
			wAgentCodein 
		FROM 
			RollsMary.dbo.mAgentLevel with (index(PK_Agent) nolock)
		WHERE 
			wLvlAgentCodeIn = @pAgentCodeIn 
		AND 
			(wEffectYearMth <= @sYearMth AND (wExpireYearMth='' OR wExpireYearMth > = @sYearMth)) 
		GROUP BY 
			wAgentCodein
	)
	insert into #sAgentLevelInfo (wLevel, wAgentCodeIn, wAgentLevel, wAgentCodeIn_Up, wAgentLevel_Up, wDirectDownLine, wTotalDownLine)
		Select	(m.wAgentLevel- @sCurLevel),
				m.wAgentCodeIn, 
				m.wAgentLevel,			
				m.wUpLvlAgentCodeIn as wAgentCodeIn_Up, 
				m.wAgentLevel - 1,
				0, 0
		from 
			RollsMary.dbo.mAgent m with (nolock)
		inner join 
			cteAgentLevel lv on lv.wAgentCodeIn=m.wAgentCodeIn
		WHERE
			(m.wAgentLevel >= 3 AND m.wStatus IN ('A','I'))
		order by
			m.wAgentLevel

	-- Agent 直接 under (eg. AA1 > AA9999 > AA123456, 不包 AA123456)
	;with cteDirectLine as 
	(
		Select 
			wAgentCodeIn_Up,
			count(*) as wDirectDownLine
		from 
			#sAgentLevelInfo s
		group by
			wAgentCodeIn_Up
	)
	update s 
		set s.wDirectDownLine=d.wDirectDownLine
	from 
		#sAgentLevelInfo s
	inner join 
		cteDirectLine d on d.wAgentCodeIn_Up=s.wAgentCodeIn

	-- Agent under (成條線)
	;with cteTotalDownLine as
	(
		select 
			lv.wLvlAgentCodeIn, count(*) as wTotalDownLine
		from 
			RollsMary.dbo.mAgentLevel lv with (nolock)
		inner join
			#sAgentLevelInfo s on s.wAgentCodeIn=lv.wLvlAgentCodeIn
		where 
			lv.wAgentCodeIn!=lv.wLvlAgentCodeIn
			AND 
				(wEffectYearMth <= @sYearMth AND (wExpireYearMth='' OR wExpireYearMth > = @sYearMth))
			AND
				lv.wAgentCodeIn in (Select wAgentCodeIn from #sAgentLevelInfo)
		group by
			lv.wLvlAgentCodeIn
	)
	update s set 
		s.wTotalDownLine=tt.wTotalDownLine
	from 
		#sAgentLevelInfo s
	inner join
		cteTotalDownLine tt on tt.wLvlAgentCodeIn=s.wAgentCodeIn
		
	-- return
	select 
		s.wLevel,
		s.wAgentCodeIn,
		s.wAgentLevel,
		wAgentCode=m.wAgentCode,
		wAgentCode_Display=m.wAgentCode_Display,
		wAgentCName=m.wCName,
		wAgentCodeIn_Up,		
		wAgentLevel_Up,
		wAgentCode_Up=up.wAgentCode,
		wAgentCode_Display_Up=up.wAgentCode_Display,
		wAgentCName_Up=up.wCName,
		wDirectDownLine,
		wTotalDownLine,
		m.wCreateDate
	from 
		#sAgentLevelInfo s
	inner join 
		RollsMary.dbo.mAgent m with (nolock) on m.wAgentCodeIn =s.wAgentCodeIn
	inner join 
		RollsMary.dbo.mAgent up with (nolock) on up.wAgentCodeIn =s.wAgentCodeIn_Up
	WHERE m.wStatus IN ('A','I')
	order by 
		wLevel, m.wAgentCode

	------------------------------------------------------
	IF OBJECT_ID('tempdb..#sAgentLevelInfo') IS NOT NULL
		DROP TABLE #sAgentLevelInfo

END
GO
