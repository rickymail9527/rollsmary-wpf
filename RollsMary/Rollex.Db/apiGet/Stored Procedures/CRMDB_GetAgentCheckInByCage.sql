
CREATE PROCEDURE  [apiGet].[CRMDB_GetAgentCheckInByCage]
(	
	-- CRM Dashboard
	-- 11.0 Get Agent Check In By Cage
	-- exec [apiGet].[CRMDB_GetAgentCheckInByCage] '1000010180'
	@pAgentCodeIn	VARCHAR(14)		-- AgentCodeIn
)
AS
BEGIN
	SET NOCOUNT ON
	--dbml
	/*
	declare @sRtnList table (
		wCompNo				int not null,
		wCompanyName		nvarchar(60) default(''),
		wNoOfCheckIn		int not null default(0)
	)
	select * from  @sRtnList
	return
	*/

	;with cteCheckIn as (
		select 
			wCompNo,
			count(*) as wNoOfCheckIn
		from 
			dbo.eRollTran with (nolock)
		where 
			wAgentCodeIn=@pAgentCodeIn
		group by 
			wCompNo
	)		
	Select 
		mc.wCompNo, 
		mc.wCName as wCompanyName, 			
		wNoOfCheckIn
	from 
		cteCheckIn e
	inner join 
		dbo.mCompany mc with (nolock) on mc.wCompNo=e.wCompNo
	order by
		wNoOfCheckIn desc
END