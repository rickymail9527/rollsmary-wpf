SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetHoldChipIntList](
    @pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;
		
	SELECT ecit.RowID,
            ecit.wYear,
            ecit.wMonth,
            ecit.wAgentCodeIn,
            ecit.wCurrCode,
            ecit.wFxRate,
            ecit.wInterest,
            ecit.wNormInterst,
            ecit.wLocationGrp
	FROM dbo.eChipIntTmp ecit
	WHERE ecit.wAgentCodeIn = @pAgentCodeIn
		AND ecit.wRecType = 'HOLD_INT'
		AND ecit.wStatus = 'O'
	
END
GO
