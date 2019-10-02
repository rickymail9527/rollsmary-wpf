SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMonthlyInterest_MissingSMS] (
	@pYearMonth VARCHAR(6) = ''
	/*
		Re-Gen missing SMS
	*/
	)
AS
BEGIN
	SET NOCOUNT ON;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(ISNULL(NULLIF(@pYearMonth, ''), '190001') , '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheSMS VARCHAR(1),
			@sUseArcheChipTran VARCHAR(1);		

	SET @sTable = 'eSMS';
	SET @sDateTime = CONCAT(ISNULL(NULLIF(@pYearMonth, ''), '190001') , '01');
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheSMS OUTPUT;

	SET @sTable = 'eChipTran';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheChipTran OUTPUT;
	;With cteAllSMS AS
	(
		Select RowID, wReferRid, wType, wSendType from dbo.eSMS WITH (nolock)
		UNION ALL
		Select RowID, wReferRid, wType, wSendType from arch.vwSMS WITH (nolock) WHERE @sUseArcheSMS = 'Y'
	), cteAllChipTran AS (
		SELECT ect.RowID, ect.wGuid, ect.wAgentCodeIn, ect.wTranType FROM dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT vct.RowID, vct.wGuid, vct.wAgentCodeIn, vct.wTranType FROM arch.vwChipTran AS vct WITH (nolock) WHERE @sUseArcheChipTran = 'Y'
	), cteAllMonthlyInterest AS (
	   SELECT emi.wAgentCodeIn, emi.wGuid, emi.wYearMth, emi.wStatus FROM dbo.eMonthlyInterest AS emi WITH (nolock)
	   UNION ALL
	   SELECT vmi.wAgentCodeIn, vmi.wGuid, vmi.wYearMth, vmi.wStatus FROM arch.vwMonthlyInterest AS vmi WITH (nolock) 
	)
	SELECT ect.RowID 
	FROM cteAllMonthlyInterest emi
	INNER JOIN cteAllChipTran ect WITH (nolock) ON ect.wGuid = emi.wGuid AND ect.wAgentCodeIn = emi.wAgentCodeIn
	LEFT JOIN cteAllSMS es WITH (nolock) ON es.wReferRid = ect.RowID  AND es.wType = 'SMS_STORE' AND es.wSendType = 'AGENT'
	WHERE emi.wYearMth = @pYearMonth AND emi.wStatus = 'S'
	AND ect.wTranType = 'CS'
	AND es.RowID IS NULL
END


GO
