SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUN_GetAgentProfileCustCreditList](
	@pAgentCodeIn	VARCHAR(14) = '',
	@pCustomerRID	BIGINT = 0
	/*
	   	******test1 SCHEMA  2019-06-19即將刪除 舊的AgentProfile SP,  已經不用,刪除Code後就將這個sp 改爲 test1 SCHEMA ********
		版面：個人化設定Api-->10.Get Agent Profile Cust Credit List獨立客人批額列表getAgentProfileCustCreditList 這個api @pCustomerRID傳0
			  個人化設定Api-->11.Get Agent Profile Cust Credit獨立客人批額getAgentProfileCustCredit 這個api需要傳@pCustomerRID
		
		EXEC [apiGet].[SUN_GetAgentProfileCustCreditList] '1000010180',0
	*/
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT apcc.AgentCodeIn,apcc.LocationGrp, CASE apcc.LocationGrp WHEN 'all' THEN '全部' ELSE l.wTitle END AS LocationGrpName,apcc.CustomerRID, CONCAT(c.CustName,IIF(ISNULL(c.NickName,'') = '','',CONCAT('(',c.NickName,')'))) AS CustName, 
		   apcc.CustCreditAmount, apcc.ExpiryDate
	FROM dbo.AgentProfileCustCredit apcc WITH(NOLOCK)
	INNER JOIN dbo.Customer c ON c.RowID = apcc.CustomerRID
	LEFT JOIN RollsMary.dbo.mLookUp l ON l.wCode = apcc.LocationGrp AND wType = 'PROFILE_LOC' AND wActive = 'Y'
	WHERE apcc.AgentCodeIn = @pAgentCodeIn AND
		  (apcc.CustomerRID = @pCustomerRID OR ISNULL(@pCustomerRID,0) = 0) AND
		  apcc.RecStatus = 'A' AND
		  c.RecStatus = 'A'
END
GO
