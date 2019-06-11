SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[GetCustomer_QLine]
(
	@pAgentCodeIn		VARCHAR(14) = '',
	@pCustCName			nvarchar(30) = ''
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SELECT * FROM dbo.vwCustomer;
END
GO
