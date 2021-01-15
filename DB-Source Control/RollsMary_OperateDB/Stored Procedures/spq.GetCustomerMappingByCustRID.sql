SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustomerMappingByCustRID](
/*
	版面： 營運管理-> 營運管理DTL->上載並識別圖片->相似客人
	Remark: [spq].[GetCustomerMappingByCustRID] 1
*/

	@pCustRID BIGINT 
)
AS
BEGIN	
	SET NOCOUNT ON;
	DECLARE @sDocHandle INT;


	SELECT cm.RowID,cm.wCustomerRID,cust.wCustCName,cust.wNickName,ISNULL(cust.wIsBlackList,'N') AS wIsBlackList,cust.wBlackListRemark,cust.wAgentCodeIn,
		   CAST(NULL AS NVARCHAR(30)) AS wAgentCName,CAST(NULL AS NVARCHAR(30)) AS wAgentCode_Display,CAST(NULL AS NVARCHAR(20)) AS wAgentCode,
		   cm.wMappingCustRID,mapCust.wCustCName AS wMappingCustCName,mapCust.wNickName AS wMappingNickName ,ISNULL(mapCust.wIsBlackList,'N') AS wMappingIsBlackList,mapCust.wBlackListRemark AS wMappingBlackListRemark,
		   mapCust.wAgentCodeIn AS wMappingAgentCodeIn,
		   CAST(NULL AS NVARCHAR(30)) AS wMappingAgentCName,CAST(NULL AS NVARCHAR(30)) AS wMappingAgentCode_Display,CAST(NULL AS NVARCHAR(20)) AS wMappingAgentCode,
		   cm.wUpdBy,cm.wUpdDt,CAST(NULL AS VARCHAR(1)) AS RecordState
	FROM dbo.mCustomerMapping AS cm 
	LEFT JOIN dbo.mCustomer AS cust ON cm.wCustomerRID = cust.RowID
	LEFT JOIN dbo.mCustomer AS mapCust ON cm.wMappingCustRID = mapCust.RowID 
	WHERE cm.wCustomerRID = @pCustRID 
     



END


GO
