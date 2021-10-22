SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[Finance_AgentFollowLogin]
/*
	版面: API
*/
(
    @pRowID   BIGINT,

    @pErrCode INT = 0 OUTPUT,
    @pErrMsg  NVARCHAR(200) OUTPUT
	
	/*
	DECLARE @pErrCode INT,
	        @pErrMsg NVARCHAR(200);
	EXEC [apiSet].[Finance_AgentFollowLogin] @pRowID = 34000000010004,  -- bigint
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

	SELECT DISTINCT
		CONVERT(varchar(50), usr.RowID) AS wUserCodeIn,
		usr.wCName,
		CASE WHEN af.wDeptRid = 22 THEN 'MD' WHEN af.wDeptRid = 27 THEN 'VIP' ELSE '' END AS wType,
		usr.wADAccount
	FROM Rollsmary.dbo.mUsr usr 
	INNER JOIN Rollsmary.dbo.mAgentFollowDtl afd ON afd.wUsrRid = usr.RowID AND afd.wStatus = 'A' AND afd.wYearMth = '' -- Empty = current following
	INNER JOIN Rollsmary.dbo.mAgentFollow af ON af.RowID = afd.wAgentFollowRid AND af.wStatus = 'A' AND af.wDeptRid IN (22, 27) -- 22 DEVELOP 市場拓展部(MD), 27 HOUSEKEEPER 貴賓服務及客戶關係發展部(VIP)
	WHERE usr.RowID = @pRowID AND usr.wStatus = 'ACTIVE'
	IF @@ROWCOUNT = 0 BEGIN
		SET @pErrCode = 4005
		SET @pErrMsg = 'ERR_CAGE_NOT_FOUND'
	END

END
GO
