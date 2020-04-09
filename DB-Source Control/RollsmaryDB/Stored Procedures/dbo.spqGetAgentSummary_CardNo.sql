SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetAgentSummary_CardNo]
(
	@pCardNo	AS varchar(50) = '',
	@pYear		AS varchar(4),
	@pMonth		AS varchar(2),
	@pAgentCode	AS nvarchar(20) OUTPUT,
	@pCName		AS nvarchar(30) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sAgentCodeIn AS VARCHAR(14), @sCardCodeIn as varchar(14);

	SELECT @sAgentCodeIn = a.wAgentCodeIn, @pAgentCode = a.wAgentCode, @pCName = a.wCName , @sCardCodeIn = c.wCardCodeIn
		FROM mAgentCard AS c LEFT OUTER JOIN
			 mAgent AS a ON c.wAgentCodeIn = a.wAgentCodeIn 
		WHERE wCardNo = @pCardNo;

	PRINT @sAgentCodeIn;
	-- Insert statements for procedure here
    PRINT @sAgentCodeIn;
    PRINT @sCardCodeIn;
	EXEC [dbo].[spqGetAgentSummary_AmountByCage]
	--(
		@pAgentCodeIn	= @sAgentCodeIn,
		@pYear			= @pYear,
		@pMonth			= @pMonth,
		@pCardCodeIn    = @sCardCodeIn,
        @pShowCommDrink = 'Y'

	--)
END




GO
