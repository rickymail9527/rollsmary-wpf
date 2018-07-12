CREATE PROCEDURE [spq].[GetTelebetTranLst]
(
	@pCustomerRID bigint,
	@pCompNo int,
	@pCageCodeIn varchar(14)
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT ett.RowID, ett.wCompNo, ett.wCageCodeIn, ett.wAgentCodeIn, mc.wTelbCustomerID AS wCustomerID, ett.wCustomerRid, ettd.wType, ettd.wAmount,ett.wCurrCode, ett.wTotWinLoss AS wWinLossAmt,
		ett.wSysStage,ettd.wSysStatus,ett.wTelbTranVer,ett.RowID AS wTelebetTranRid, ettd.RowID AS wTelebetTranDtlRid, ett.wRollTranRid, ett.wSessionID, ett.wUpdBy
	FROM dbo.eTelebetTran ett 
	LEFT JOIN dbo.eTelebetTranDtl ettd ON ett.RowID = ettd.wTelebetTranRid
	LEFT JOIN dbo.mCustomer mc ON ett.wCustomerRid = mc.RowID
	WHERE ett.wCustomerRid = @pCustomerRID AND ett.wCompNo = @pCompNo AND ett.wCageCodeIn = @pCageCodeIn
END