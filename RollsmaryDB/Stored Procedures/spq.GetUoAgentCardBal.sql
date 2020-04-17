SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetUoAgentCardBal]
(
	@pAgentCodeIn varchar(14),
	@pStoreCashChip	decimal	output
)
AS
BEGIN
	SELECT TOP 1 @pStoreCashChip = wStoreCashChip FROM mAgentBal WHERE wAgentCodeIn = @pAgentCodeIn
	SET @pStoreCashChip = ISNULL(@pStoreCashChip,0);
END
GO
