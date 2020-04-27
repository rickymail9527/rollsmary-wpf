SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAgentWynnPointSpecialSetByRowID]
(
/*
  版面： 戶口特批的通用設定
  EXEC [spq].[GetAgentWynnPointSpecialSetByRowID] 100001
*/
	@pRowID BIGINT 
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT awp.RowID, awp.CompNo, mc.wCName AS CompCName, awp.CageCodeIn, awp.CrtTimestamp, 
	      awp.CrtBy,mu1.wCName AS CrtByCName, awp.AgentCodeIn,ma.wAgentCode AS AgentCode,
		  ma.wAgentCode_Old AS AgentCodeOld, ma.wAgentCode_Display AS AgentCodeDisplay, 
		  ma.wCName AS AgentCName, awp.RecStatus, awp.EffectYearMth, 
		  awp.ExpiredYearMth, awp.Remark, awp.UpdBy, mu2.wCName AS UpdByCName, awp.UpdDT 
	FROM SUNERP.dbo.AgentWynnPointSpecialSet awp 
	INNER JOIN RollsMary.dbo.mAgent ma ON awp.AgentCodeIn = ma.wAgentCodeIn AND ma.wStatus = 'A'
	INNER JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo = awp.CompNo
	LEFT JOIN RollsMary.dbo.mUsr mu1 ON mu1.RowID = awp.CrtBy
	LEFT JOIN RollsMary.dbo.mUsr mu2 ON mu2.RowID = awp.UpdBy
	WHERE awp.RowID = @pRowID
END

GO
