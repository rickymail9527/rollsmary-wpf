SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustWinLossTranForCreateLiveGameAdmission](
	@pCustWinLossTranRID BIGINT
	/*
		版面：場面管理-->客人入場-->穫取基本信息去Call Api
			  OP#24349, 海外場館現場路址機
		
		EXEC [spq].[GetCustWinLossTranForCreateLiveGameAdmission] 10000000022150
	*/
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT ecwt.RowID,
		mtcs.ZoneCD AS wZoneCD,
		ecwt.wAgentCodeIn,
		ma.wAgentCode_Old,
		ma.wAgentCode,
		ma.wCName AS wAgentCName,
		ecwt.wCustomerRid,
		mc.wCustCName
	FROM dbo.eCustWinLossTran ecwt WITH (NOLOCK)
	INNER JOIN dbo.mAgent ma WITH (NOLOCK)
		ON ma.wAgentCodeIn = ecwt.wAgentCodeIn
	LEFT JOIN SUNERP.dbo.TelebetCompSet mtcs
		ON mtcs.CompNo = ecwt.wCompNo 
			--AND mtcs.CageCodeIn = ecwt.wCageCodeIn --層麗公司只有一個ZoneCD,所以TelebetCompSet只會有一條記錄
	LEFT JOIN dbo.mCustomer mc WITH (NOLOCK)
		ON mc.RowID = ecwt.wCustomerRid
	WHERE ecwt.RowID = @pCustWinLossTranRID


END
GO
