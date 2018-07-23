SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Stored Procedure

CREATE PROCEDURE [apiGet].[RoliPad_CheckIsAgentCodeSrcDuplicate]
(
	@pUpperAgentCodeIn VARCHAR(14),
	@pGroupNo NVARCHAR(20),
	@pAgentNum NVARCHAR(20)
)
AS
BEGIN
	SET NOCOUNT ON;	
	DECLARE @sGroupNo NVARCHAR(15),
			@sShareGrp NVARCHAR(10),
			@sLineGrp NVARCHAR(10),
			@sAgentCode_src NVARCHAR(20),
			@sAgentCode_old NVARCHAR(20)

	SELECT TOP 1 @sGroupNo = ma.wGroupNo, @sShareGrp = ma.wShareGrp, @sLineGrp = ma.wLineGrp FROM dbo.mAgent ma 
	WHERE ma.wAgentCodeIn = @pUpperAgentCodeIn
	
	SET @sAgentCode_src = CASE WHEN @sLineGrp = 'V' THEN @pGroupNo ELSE ISNULL(@sGroupNo, '') END + @pAgentNum;
	SET @sAgentCode_old = ISNULL(@sShareGrp, '') + @pAgentNum
	
	SELECT ma.wAgentCodeIn, ma.wAgentCode_Old, ma.wCName FROM dbo.mAgent ma
	WHERE 
		ma.wType IN ('AGENT', 'STORE', 'STOREC')
		AND ma.wStatus IN ('A', 'I')
		AND (
			(@sAgentCode_src != '' AND ma.wAgentCode_Src = @sAgentCode_src)
			OR @sAgentCode_old = ma.wAgentCode_Old)
END
GO
