SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetFunction_ByFunctionCd]
(
	@pFunctionCd	VARCHAR(40),
	@pActionType	VARCHAR(15) = '',
	@pParentCd		VARCHAR(40) = ''
)
AS
BEGIN
	SET NOCOUNT ON;
	SELECT wFunctionCd ,wParentCd ,wNamespace ,wActionType ,wStatus ,wDllName ,wSort ,wChkStaffCard ,wChkActionCode ,wChkAuthStaffCard ,wChkAuthActionCode ,
		wChkIVR ,wIsKeepLog ,wReqAgentLock ,wDesc
		FROM [dbo].[mFunction]
		WHERE wFunctionCd = @pFunctionCd AND (ISNULL(@pParentCd,'') = '' OR wParentCd = @pParentCd) AND( ISNULL(@pActionType,'') = '' OR wActionType = @pActionType) AND
			   wStatus = 'A';

END
GO
