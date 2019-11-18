SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRollingCentrePreCheckOut]
	@pBatchGuid		VARCHAR(30) 
	,@pTranNo		VARCHAR(14)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @sPitCount INT = 0,
	@sPreTableCheckOut NUMERIC(18,4)
	
	--SELECT @sPitCount = COUNT(*) 
	--FROM SUNERP.dbo.PitTran pt
	--WHERE pt.RollTranNo = @pTranNo
	--AND pt.RecStatus IN ('A', 'P')

	SELECT @sPreTableCheckOut = SUM(wAmount)
	FROM dbo.eRollingCentreDtl rcd
	WHERE rcd.wType = 'TABLECHECKOUT'
		  AND rcd.wStatus = 'S'
		  AND rcd.wBatchGuid = @pBatchGuid
		  AND rcd.wRefNo = @pTranNo
	GROUP BY rcd.wBatchGuid,rcd.wRefNo;


	SELECT @pBatchGuid AS wBatchGuid, @pTranNo AS wRefNo, ISNULL(@sPreTableCheckOut,0) AS wAmount, @sPitCount AS wPitCustCount


END








GO
