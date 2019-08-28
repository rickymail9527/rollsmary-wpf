SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentRemittanceTranPeriod]
    @pAgentCodeIn AS VARCHAR(14),
    @pFYearMth AS	 VARCHAR(6),
    @pTYearMth AS	 VARCHAR(6)
AS
BEGIN
	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pFYearMth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheRemittanceTran VARCHAR(1);

	SET @sTable = 'eRemittanceTran';
	SET @sDateTime = CONCAT(@pFYearMth, '01');
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheRemittanceTran OUTPUT;
	
    ;WITH cteAllRemittanceTran AS (
	   SELECT ert.wDate, ert.wTranType, ert.wFromCurrCode, ert.wToCurrCode, ert.wTrasferredAmt, ert.wAgentCodeIn, ert.wPeriodCodeIn, ert.wIsVoid FROM dbo.eRemittanceTran AS ert
	   UNION ALL
	   SELECT vrt.wDate, vrt.wTranType, vrt.wFromCurrCode, vrt.wToCurrCode, vrt.wTrasferredAmt, vrt.wAgentCodeIn, vrt.wPeriodCodeIn, vrt.wIsVoid FROM arch.vwRemittanceTran AS vrt WHERE @sUseArcheRemittanceTran = 'Y'
    )
    SELECT
	   ert.wDate,
	   a.wAgentCode AS wAgentCode,
	   ert.wTranType AS [wType],
	   ert.wFromCurrCode AS wFmCurrency,
	   ert.wToCurrCode AS wToCurrency,
	   ert.wTrasferredAmt AS wTransferredAmt
    FROM cteAllRemittanceTran AS ert
    INNER JOIN dbo.mAgent AS a ON ert.wAgentCodeIn = a.wAgentCodeIn
    INNER JOIN dbo.mSettlePeriod ms ON ert.wPeriodCodeIn = ms.wPeriodCodeIn
    WHERE (   @pAgentCodeIn = ''
		    OR ert.wAgentCodeIn = @pAgentCodeIn
		)
		AND ((   ms.wYear + ms.wMonth >= @pFYearMth
			    AND ms.wYear + ms.wMonth <= @pTYearMth
			)
			OR (	  @pFYearMth = ''
				  AND @pTYearMth = ''
			)
		    )
		AND ert.wIsVoid = 'N';
END;
GO
