SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[AutoGenReferNo]
(
	@pCompNo		AS int = -1,
	@pLocationGrp varchar(15),
	@pType			AS varchar(20),
	@pUserLineGrp nvarchar(10) = '',
	@pRefNo varchar(15) OUTPUT
)
AS
BEGIN
	DECLARE @sIsAutoGen_ReferNo AS varchar(5) = '', @sSearchKey AS varchar(50), @dRefNo varchar(15) = '';
	SET @sSearchKey = 'IS_AUTOGEN_' + @pType + '_REFNO' + (CASE WHEN @pUserLineGrp = '' THEN '' ELSE '_' + @pUserLineGrp END);

	SELECT TOP 1 @sIsAutoGen_ReferNo = wValue FROM dbo.mSysTable WHERE wCompNo = @pCompNo AND wType = 'COMP_CTRL' AND wItemCode = @sSearchKey;
	IF ISNULL(@sIsAutoGen_ReferNo, '') = ''
		SELECT TOP 1 @sIsAutoGen_ReferNo = wValue FROM dbo.mSysTable WHERE wCompNo = 0 AND wType = 'COMP_CTRL' AND wItemCode = @sSearchKey;

	IF @sIsAutoGen_ReferNo = 'Y' OR @pType IN ('F_SIOU', 'Y_SIOU', 'C_SIOU', 'F_TOURNO', 'CHIPI_D')
	BEGIN
		EXEC [spa].[GetAutoGenRefNo]
		--(		
			@pCompNo		= @pCompNo,
			@pLocationGrp	= @pLocationGrp,
			@pType			= @pType, -- IOU, SIOU, CHIPI, CAPITALM, IOURMB,CAPITALH	
			@rtn			= @dRefNo OUTPUT
		--)

		SET @pRefNo = @dRefNo;
	END
END
GO
