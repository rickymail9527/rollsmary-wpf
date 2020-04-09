SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustWinLossTranForLiveGameMember](
	@pCustWinLossTranRID BIGINT
	/*
		版面：場面管理-->客人入場編號修改-->穫取基本信息去Call Api
			  R#56133,OP#25532,[UI] 輸入完成後需要CALL OUT SCM API "/api/v3/common/livegameMember"
		
		EXEC [spq].[GetCustWinLossTranForLiveGameMember] 10000000022150
	*/
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT ecwt.RowID,
		mtcs.ZoneCD AS wZoneCD,
		ecwt.wAdmissionID,
		ecwt.wAgentCodeIn,
		ma.wAgentCode_Old,
		ma.wAgentCode,
		ma.wCName AS wAgentCName,
		ecwt.wCustomerRid,
		mc.wTelbCustomerID,
		mc.wCustCName
	FROM dbo.eCustWinLossTran ecwt WITH (NOLOCK)
	INNER JOIN dbo.mAgent ma WITH (NOLOCK)
		ON ma.wAgentCodeIn = ecwt.wAgentCodeIn
	LEFT JOIN SUNERP.dbo.TelebetCompSet mtcs
		ON mtcs.CompNo = ecwt.wCompNo
			AND mtcs.CageCodeIn = ecwt.wCageCodeIn
	LEFT JOIN dbo.mCustomer mc WITH (NOLOCK)
		ON mc.RowID = ecwt.wCustomerRid
	WHERE ecwt.RowID = @pCustWinLossTranRID


END
GO
