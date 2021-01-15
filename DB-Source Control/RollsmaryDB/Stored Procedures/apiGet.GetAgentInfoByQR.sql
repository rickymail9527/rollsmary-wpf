SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [apiGet].[GetAgentInfoByQR]
(	
	-- exec apiGet.[GetAgentInfoByQR] '001組 9512'

	@pAgentCode		NVARCHAR(20)			-- 戶口 (必填)
)
AS
BEGIN
	SET NOCOUNT ON
	select wAgentCodeIn, wAgentCode,wType, wCName from dbo.mAgent where wAgentCode=@pAgentCode

END
GO
