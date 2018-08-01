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
	SELECT  rtd.RowID, rtd.wCompNo,rtd.wTranNo
	FROM    dbo.eRollTranDtl AS rtd
	WHERE rtd.wTranNo = @pTranNo
END