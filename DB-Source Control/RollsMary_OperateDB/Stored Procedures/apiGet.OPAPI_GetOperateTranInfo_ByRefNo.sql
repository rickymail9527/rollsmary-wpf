SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[OPAPI_GetOperateTranInfo_ByRefNo](
/*
	版面：WebAPI.OpAPI O
	FROM:  P#14753 [OpsMan Api] 上載客人圖片

	EXEC [apiGet].[OPAPI_GetOperateTranInfo_ByRefNo]  YTA010069
*/
	@pRefNo VARCHAR(20)
)
AS
BEGIN
	SET NOCOUNT ON;
	SELECT t.RowID AS wOperateTranRID,
		   t.wCageCodeIn,t.wCompNo, wCustomerRID, wCustCName, wRefNo, wFaceGroupGuid 
		FROM [dbo].[eOperateTran] AS t 
		WHERE t.wRefNo = @pRefNo;

END
GO
