SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSysTable_IVR] ( 
	/*
		exec spq.GetSysTable_IVR 'CISCO_CLICK_TO_CALL_URL', 10
		exec spq.GetSysTable_IVR 'CISCO_API_KEY', 0
	*/
	@pItemCode VARCHAR(50),
	@pCompNo INT 
)
AS
BEGIN
	DECLARE @sCompNo INT
	DECLARE @sLocationGrp VARCHAR(15)
	
	SET @sCompNo = @pCompNo;
	SET @sLocationGrp = '';

	-- CISCO_CLICK_TO_CALL_URL
	IF (@pItemCode = 'CISCO_CLICK_TO_CALL_URL' OR @pItemCode = 'CORE_PBX_URL') BEGIN
		IF ISNULL((SELECT wValue FROM dbo.mSysTable WHERE wItemCode = @pItemCode AND wCompNo = @sCompNo), '') = '' BEGIN
			SET @sCompNo = 0;
			SET @sLocationGrp = ISNULL((SELECT wLocationGrp FROM dbo.mCompany WHERE wCompNo = @pCompNo), '.')			
		END
	END

	-- Result
	SELECT TOP 1 RowID,
			wItemCode,
			wDesc,
			wValue,
			wType,
			wCompNo,
			wLocationGrp
	FROM    [dbo].[mSysTable]
	WHERE   wItemCode = @pItemCode
			AND wCompNo = @sCompNo
			AND (@sLocationGrp = '' Or wLocationGrp = @sLocationGrp OR wLocationGrp = '[PREFIX]' + @sLocationGrp)
	OPTION  ( RECOMPILE );
END;
GO
