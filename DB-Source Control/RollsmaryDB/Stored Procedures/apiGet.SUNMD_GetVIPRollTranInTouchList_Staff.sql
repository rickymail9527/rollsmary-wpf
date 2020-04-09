SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


Create PROCEDURE [apiGet].[SUNMD_GetVIPRollTranInTouchList_Staff] (
	
    @pRollTranNo VARCHAR(20) 
	
--/*
--	Sun MD Api
--	exec [apiGet].[SUNMD_GetVIPLiveOnSiteRollTranList] 10,0,''
--*/
)


AS
BEGIN
	SET NOCOUNT ON

	
	SELECT vt.RowID, vs.wUsrRID, u.wUsrId, u.wCName, u.wName
	FROM eVIPRollTranInTouch vt
	INNER JOIN eVIPServiceStaff vs
	ON vt.RowID = vs.wTableRid AND wTableName ='eVIPRollTranInTouch'
	INNER JOIN mUsr u
	ON u.RowID = vs.wUsrRID
	WHERE vt.wRollTranNo = @pRollTranNo
	
END



GO
