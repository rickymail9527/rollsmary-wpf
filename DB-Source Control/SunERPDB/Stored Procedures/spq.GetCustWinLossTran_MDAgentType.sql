SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE [spq].[GetCustWinLossTran_MDAgentType]
/*
	版面：IPAD抄錶
	Remark: 抄錶下面的庄、閒等List
	
	EXEC [spq].[GetCustWinLossReading] 1
*/
	@pCustWinLossTranRID	BIGINT
AS
    SET NOCOUNT ON;
	
	SELECT pt.MDAgentType AS wMDAgentType
	FROM dbo.PitTran pt
	WHERE pt.RowID = @pCustWinLossTranRID

--	SELECT ecwlt.wMDAgentType
--	FROM RollsMary.dbo.eCustWinLossTran ecwlt
--	WHERE ecwlt.RowID = @pCustWinLossTranRID

RETURN 0


GO
