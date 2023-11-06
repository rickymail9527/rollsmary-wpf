SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetChipTranDtlTelebet] (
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
	;WITH cteAllChipTranDtlTelebet AS (
		SELECT RowID, wChipTranRid, wTelebetTranRid, wTelebetSessionID FROM dbo.eChipTranDtlTelebet AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wChipTranRid, wTelebetTranRid, wTelebetSessionID FROM arch.vwChipTranDtlTelebet AS vct WITH (nolock) 
	)
	SELECT ectdt.RowID ,
           ectdt.wChipTranRid ,
           ectdt.wTelebetTranRid ,
           ectdt.wTelebetSessionID	
	FROM cteAllChipTranDtlTelebet ectdt
	WHERE ectdt.wChipTranRid = @pChipTranRid
		AND ectdt.wTelebetTranRid = @pTelebetTranRid
		AND ectdt.wTelebetSessionID = @pTelebetSessionID

END

GO
