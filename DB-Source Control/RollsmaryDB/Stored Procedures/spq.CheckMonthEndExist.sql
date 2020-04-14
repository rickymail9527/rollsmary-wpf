SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[CheckMonthEndExist]
(
	@pAgentCodeIn  varchar(14),
	@pPeriodCodeIn varchar(14),
	@pLocationGrp  varchar(15),
	@pIsMonthEndExist AS int OUTPUT
)
AS
BEGIN
	SELECT @pIsMonthEndExist = dbo.fnIsMonthEndExist(@pAgentCodeIn, @pPeriodCodeIn, @pLocationGrp);
END
GO
