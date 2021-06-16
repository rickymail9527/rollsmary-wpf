
Create PROCEDURE [spq].[GetChipTranDtlTelebet] (
	/*
		版面: Flow

	*/
	@pChipTranRid BIGINT,
	@pTelebetTranRid BIGINT,
	@pTelebetSessionID BIGINT

	/*
		exec [spq].[GetAgentFollow] '1000010180'
	*/
	)
AS
BEGIN
	SELECT ectdt.RowID ,
           ectdt.wChipTranRid ,
           ectdt.wTelebetTranRid ,
           ectdt.wTelebetSessionID	
	FROM dbo.eChipTranDtlTelebet ectdt
	WHERE ectdt.wChipTranRid = @pChipTranRid
		AND ectdt.wTelebetTranRid = @pTelebetTranRid
		AND ectdt.wTelebetSessionID = @pTelebetSessionID

END