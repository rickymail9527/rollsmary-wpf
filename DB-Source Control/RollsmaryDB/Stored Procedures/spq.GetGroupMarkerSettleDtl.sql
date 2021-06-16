SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetGroupMarkerSettleDtl]
(
	@pAgentCodeIn varchar(14),
	@pCurrCode VARCHAR(3),
	@pYearMth VARCHAR(6),
	@pStatus CHAR(1)			-- O | C | T
)
AS
BEGIN
	SET NOCOUNT ON;

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheGroupMarkerSettle VARCHAR(1);

	SET @sTable = 'eGroupMarkerSettle';
	SET @sDateTime = CONCAT(@pYearMth, '01');
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheGroupMarkerSettle OUTPUT;

	;WITH cteAllGroupMarkerSettle AS (
	   SELECT RowID, wYearMth, wAgentCodeIn, wCurrCode, wStatus FROM dbo.eGroupMarkerSettle AS egms WITH (NOLOCK)
	   UNION ALL
	   SELECT RowID, wYearMth, wAgentCodeIn, wCurrCode, wStatus FROM arch.vwGroupMarkerSettle AS vgms WITH (NOLOCK) WHERE @sUseArcheGroupMarkerSettle = 'Y'
	),
	cteAllGroupMarkerSettleDtl AS (
	   SELECT RowID, wRefRID, wCompNo, wCageCodeIn, wCurrCode, wRolling, wWinLoss, wTips, wSettleAmount, wCompSettleAmt, 
	   wGrpSettleAmt, wExtGrpProfitRate 
	   FROM dbo.eGroupMarkerSettleDtl AS egmsd WITH (NOLOCK)
	   UNION ALL
	   SELECT RowID, wRefRID, wCompNo, wCageCodeIn, wCurrCode, wRolling, wWinLoss, wTips, wSettleAmount, wCompSettleAmt, 
	   wGrpSettleAmt, wExtGrpProfitRate  
	   FROM arch.vwGroupMarkerSettleDtl AS vgmsd WITH (NOLOCK)
	)
	SELECT egmsd.* 
	FROM cteAllGroupMarkerSettleDtl egmsd
	INNER JOIN cteAllGroupMarkerSettle egms
	ON egmsd.wRefRID = egms.RowID
	WHERE (ISNULL(@pYearMth,'') = '' OR egms.wYearMth = @pYearMth)
		AND (ISNULL(@pAgentCodeIn,'') = '' OR egms.wAgentCodeIn = @pAgentCodeIn)
		AND (ISNULL(@pCurrCode,'') = '' OR egms.wCurrCode = @pCurrCode)
		AND (ISNULL(@pStatus,'') = '' OR egms.wStatus = @pStatus)

END

GO
