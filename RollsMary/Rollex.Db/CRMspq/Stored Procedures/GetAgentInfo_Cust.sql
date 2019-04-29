CREATE PROCEDURE  [CRMspq].[GetAgentInfo_Cust]
(	
	-- exec CRMspq.[GetAgentInfo_Cust] '','AA9999'
	-- exec CRMspq.[GetAgentInfo_Cust] '1000010280','A', ''
	-- exec CRMspq.[GetAgentInfo_Cust] '','', ''

	@pAgentCodeIn	VARCHAR(14),		-- 戶口AgentCodeIn
	@pStatus VARCHAR(1) = '',
	@pLineGrp nvarchar(10)=''
)
AS
BEGIN
	SET NOCOUNT ON

	SELECT 
		cust.RowID    
		,cust.wCustCName    
		,cust.wStatus      
	FROM 
		dbo.mCustomer cust
	inner join 
		dbo.mAgent m on m.wAgentCodeIn=cust.wAgentCodeIn
	where 
		cust.wType='CUST' 
		AND cust.wAgentCodeIn =@pAgentCodeIn and isnull(@pAgentCodeIn,'')<>''
		AND (cust.wStatus = 'A' or isnull(@pStatus,'')='')
		AND (m.wLineGrp=@pLineGrp or isnull(@pLineGrp,'')='')
	order by 
		cust.wCustCName
		
END