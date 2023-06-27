SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[RS_APP_GetAgentLevelInfo]
(	
	/*
	Uo Apps 2015, 
	8.3.1   Get Sub Agent Level Info (上線列表)
	*/
	/*
		exec [apiGet].[RS_APP_GetAgentLevelInfo] '6100021487'
		exec [apiGet].[RS_APP_GetAgentLevelInfo] '1000010180'
		
	*/
	@pAgentCodeIn			VARCHAR(14)
			
)
AS
BEGIN
	SET NOCOUNT ON;
    declare @sYearMth varchar(6)
	set @sYearMth =convert(varchar(6), getdate(),112)
	
    -- FOR DBML
    
	/*
    SELECT
	  	wAgentCode		= CAST('' AS NVARCHAR(20)), 
        wAgentCodeIn	= CAST('' AS VARCHAR(14)), 
        wAgentCName		= CAST('' AS NVARCHAR(50)),     
		wAgentLevel		= CAST(0 AS INT),		
		wCreateDate		= CAST(getdate() as DateTime2)
	RETURN;
    --*/
	select  m.wAgentCode,
			m.wAgentCodeIn,
			m.wCName as wAgentCName,
			m.wAgentLevel ,
			m.wCreateDate
	from RollsMary.dbo.mAgentLevel lvl with (nolock)
	inner join RollsMary.dbo.mAgent m with (nolock) on m.wAgentCodeIn=lvl.wLvlAgentCodeIn 
	where 
		lvl.wAgentCodeIn =@pAgentCodeIn and lvl.wAgentLevel >=3
		and m.wType='AGENT' 
		and isnull(lvl.wExpireYearMth,'') =''
		and (lvl.wEffectYearMth <= @sYearMth and (lvl.wExpireYearMth='' or lvl.wExpireYearMth>=  @sYearMth))
	order by lvl.wAgentLevel

END


GO
