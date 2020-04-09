SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [apiGet].[CRM_GetUsrSMSTel]
(	
	-- exec  apiGet.CRM_GetUsrSMSTel '1000010180'
	-- exec  apiGet.CRM_GetUsrSMSTel '', 3300010003
	@pAgentCodeIn	VARCHAR(14),		-- AgentCodeIn
	@pCustomerRid	bigint =0			-- CustomerRid
)
AS
BEGIN
	SET NOCOUNT ON
	/*
	declare @sRtnLst as TABLE
	(
		wSMSGrp varchar(50), 
		wDialCode varchar(50), 
		wTel varchar(20) 
	);
	select * from @sRtnLst
	return	
	*/
	declare @sType varchar(10)

	if (@pAgentCodein !='')
		set @sType='AGENT'
	else
		set @sType='CUST'

	select	wSMSGrp, 
			wDialCode, 
			wTel 
	from eUsrSMSTel with (nolock)
	where (wAgentCodeIn=@pAgentCodeIn OR wCustomerRid=@pCustomerRid) 
		  AND wType=@sType	
		  AND wStatus <> 'T'

END
GO
GRANT EXECUTE ON  [apiGet].[CRM_GetUsrSMSTel] TO [ITUserSU]
GO
