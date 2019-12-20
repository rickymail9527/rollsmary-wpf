SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetPreviewPrintOutInfo]
	-- Add the parameters for the stored procedure here
	@pAgentCodeIn AS VARCHAR(14),
	@pCompNo AS INT,
	@pCageCodeIn AS VARCHAR(14)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    -- Insert statements for procedure here
	DECLARE @sAgentCName NVARCHAR(50),
			@sLineGrpCompCName NVARCHAR(40);

	SELECT @sAgentCName = ma.wAgentCodeIn
	FROM dbo.mAgent ma
	WHERE ma.wAgentCodeIn = @pAgentCodeIn;

	SELECT @sLineGrpCompCName = wLineGrpCompCName
	FROM dbo.mCompanyLineGrp mclg
	WHERE mclg.wCompNo = @pCompNo
	AND mclg.wCageCodeIn = @pCageCodeIn
	AND mclg.wExpireYearMth = ''
	AND mclg.wLineGrp = ''

	SELECT @sAgentCName AS wAgentCName, @sLineGrpCompCName AS wLineGrpCompCName;
END
GO
