SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [apiGet].[SUNMD_GetVIPRollTranInTouchList_Identity] (
	
    @pRollTranNo VARCHAR(20) 
	
--/*
--	Sun MD Api
--	exec [apiGet].[SUNMD_GetVIPLiveOnSiteRollTranList] 10,0,''
--*/
)


AS
BEGIN
	SET NOCOUNT ON

	
	SELECT vt.RowID, vi.wAuthIdentity, mlp.wTitle
	FROM eVIPRollTranInTouch vt
	INNER JOIN eVIPInTouchAgentIdentity vi
	ON vt.RowID = vi.wTableRid AND wTableName ='eVIPRollTranInTouch'
	INNER JOIN mLookUp mlp
	ON mlp.wType ='ACCT_AUTHTYPE' AND  vi.wAuthIdentity = mlp.wCode
	WHERE vt.wRollTranNo = @pRollTranNo
	
END



GO
