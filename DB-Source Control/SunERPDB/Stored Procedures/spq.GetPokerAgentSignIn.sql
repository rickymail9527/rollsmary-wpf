SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPokerAgentSignIn]
/*
	版面: API
*/
(
    @pAreaCode VARCHAR(15),
	@pPhoneNo VARCHAR(64),
	@pPassword VARCHAR(50),
	@pDeviceID NVARCHAR(200),
    @pErrCode INT = 0 OUTPUT,
    @pErrMsg NVARCHAR(200) OUTPUT
	
	/*
	DECLARE @pErrCode INT,
	        @pErrMsg NVARCHAR(200);
	EXEC [apiGet].[SCM_ActionCageLogin] @pLoginID = 'lily',               -- varchar(15)
	                                    @pLoginPW = 'jr1IR3PSSWebnxjrgDbzd20wO3Q=',               -- varchar(64)
	                                    @pErrCode = @pErrCode OUTPUT, -- int
	                                    @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

	select @pErrCode, @pErrMsg
	*/
)
AS
BEGIN
	SET NOCOUNT ON;
	
	SET @pErrCode = 0
	SET @pErrMsg = ''

	SELECT pa.RowID AS ID, 
	ISNULL(ma.wType,'AGENT') AS AgentType, 
	ISNULL(ma.wAgentCode,'') AS AgentCode, 
	ISNULL(ma.wAgentCode_Old,'') AS AgentCodeOld, 
	(CASE WHEN ma.wType = 'AUTH' THEN ISNULL(pa.AgentCodeIn,'') ELSE '' END) AS AuthAgentCodeIn,
	(CASE WHEN ISNULL(pa.AgentCodeIn,'') = '' THEN pa.RowID ELSE pa.AgentCodeIn END)  AS AgentCodeIn,
	ISNULL(ma.wCName,'') AS AgentCName,
	ISNULL(ma.wEName,'') AS AgentEName,
	ISNULL(ma.wAgentCode_Display,'') AS AgentCode_Display,
	ISNULL(pa.PokerNickName,'') AS PokerNickName,
	(CASE WHEN ISNULL(dim.RowID,0) = 0 THEN 'N' ELSE 'Y' END) AS Registed
	FROM dbo.PokerAgent pa 
	LEFT JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = pa.AgentCodeIn
	LEFT JOIN dbo.DeviceIdentityMapping AS dim ON dim.ReferTable = 'PokerAgent' AND dim.ReferRID = pa.RowID AND dim.IdentityType = 'POKER' AND dim.DeviceID = @pDeviceID
	WHERE  pa.Tel = @pAreaCode+'-'+@pPhoneNo AND pa.Password=@pPassword --AND ISNULL(ma.wAuthIdentity,'') <> 'MDBOSS'

END
GO
