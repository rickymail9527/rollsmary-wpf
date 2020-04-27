SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	exec spq.GetCounterRollingRollTran 10 ,'', '-1'
	exec [spqGetCounterRollingRollTran] 10 ,'', '-1'
*/
CREATE PROCEDURE [spq].[GetRollTranDtl]
(
	@pTranNo varchar(14) -- get outstanding when = -1, otherwise get by tranNo
)
AS
BEGIN
	SET NOCOUNT ON;
	WITH cteAllRollTranDtl AS
	(
		Select RowID, wCompNo, wTranNo, wRolling from arch.vwRollTranDtl WITH (nolock)
		UNION ALL
		Select RowID, wCompNo, wTranNo, wRolling from dbo.eRollTranDtl WITH (nolock)
	)
	SELECT  rtd.wCompNo, rtd.wTranNo, SUM(rtd.wRolling) AS wRolling
	FROM    cteAllRollTranDtl AS rtd
	WHERE rtd.wTranNo = @pTranNo
	GROUP BY rtd.wCompNo, rtd.wTranNo
END
GO
