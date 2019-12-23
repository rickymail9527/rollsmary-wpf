SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [apiGet].[SUNMD_GetVIPRollTranInTouchList] (
	
	    @pRollTranNo VARCHAR(20)
	
/*
	Sun MD Api
	exec [apiGet].[SUNMD_GetVIPRollTranInTouchList] '10000000103216'
*/
)


AS
BEGIN
	SET NOCOUNT ON


	 SELECT vt.RowID, vt.wRemark, mlp.wTitle AS wStatus, mlp.wDescr AS wStatusName, 
		vt.wUpdDt, vt.wUpdBy, u.wUsrId AS wUpdUsrId, u.wCName AS wUpdCName, u.wName AS wUpdName
	 FROM eVIPRollTranInTouch vt
	 INNER JOIN  mUsr u
	 ON u.RowID = vt.wUpdBy
	 INNER JOIN mLookUp mlp
	 ON mlp.wType = 'TOUCH_STATUS' AND wCode = vt.wStatus
	 WHERE vt.wRollTranNo = @pRollTranNo
	 ORDER BY vt.wSeq

	

	
END



GO
