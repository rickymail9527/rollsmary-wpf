SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCompRelateAgentCodeIn] 
	/*
		exec spq.GetCompRelateAgentCodeIn 0, 'ZZ'
		exec spq.GetCompRelateAgentCodeIn 70, 'ZZ'
		exec spq.GetCompRelateAgentCodeIn 60, 'ZZ'
	*/
	@pCompNo INT,
	@pShareGrp NVARCHAR(10)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	/*
	DECLARE @ResultData TABLE
	(
		wCompNo			INT,
		wShareGrp		NVARCHAR(10),
		wAgentCodeIn	VARCHAR(14)
	);
	SELECT * FROM @ResultData
	RETURN;
	--*/

	DECLARE @sIsCompRelate VARCHAR(1) = 'N';

	SELECT @sIsCompRelate = mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'IS_COMPRELATE'
		
	SELECT scrl.wCompNo, scrl.wShareGrp, scrl.wAgentCodeIn 
	FROM dbo.mAgentCompRelate scrl
	WHERE 
		@sIsCompRelate = 'Y'
		AND scrl.wIsDefault = 'Y'
		AND scrl.wCompNo = @pCompNo
		AND scrl.wShareGrp = @pShareGrp

END
GO
