SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[FinApp_GetAgentCurrentTelList]
(
/*
	15.1 .Get Agent Tel List  BO 獲取戶口的電話列表

	EXEC [apiGet].[FinApp_GetAgentTelList] @pType = '', @pAuthIdentity = '', @pStatus = '', @pSearchOption = N'131', @pPageNo = 1, @pPageSize = 10, @pTotalCount = 0 
*/
	@pAgentCodeIn			VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    
	SELECT 
        wDialCode, 
        wTel 
    FROM [RollsMary].[dbo].[eUsrSMSTel]
    WHERE wAgentCodeIn = @pAgentCodeIn 
    AND wSMSGrp = 'TEL_GRP_APP' 
    AND wStatus = 'A'
END

GO
