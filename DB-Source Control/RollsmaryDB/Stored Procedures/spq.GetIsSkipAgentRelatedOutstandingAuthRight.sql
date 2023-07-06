SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIsSkipAgentRelatedOutstandingAuthRight]
	@pUserRid			BIGINT,
	@pViewModelCode		VARCHAR(100)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sIsSkip	VARCHAR(1) = 'N'

	IF (@pViewModelCode IN ('SUNERP_CUSTOMERMANAGEMENT', 'SUNERP_APPROVAL'))
	BEGIN
		SELECT @sIsSkip = 'Y' FROM dbo.mUsr mu
		WHERE 
			mu.RowID = @pUserRid
			AND mu.wRoleCd IN ('Administrator', 'CageT_AD', 'CageMag (C&T)', 'CageTMag (C&T)')
	END
	
	SELECT @sIsSkip AS wIsSkip
END;
GO
