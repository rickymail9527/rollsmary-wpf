SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustomerByAgentCodeIn] 
(
	@pAgentCodeIn	VARCHAR(14) = '',
	@pRollTranNo	VARCHAR(14) = '',
	@pGroup			NVARCHAR(10) = '',
	@pPageSize		INT = 20,
	@pPageNum		INT = 1
)
AS
BEGIN
	SET NOCOUNT ON;

	IF ISNULL(@pAgentCodeIn, '') = '' AND (NOT ISNULL(@pRollTranNo, '') = '')
		With cteAllRollTran AS
		(
			Select wAgentCodeIn, wTranNo from arch.vwRollTran WITH (nolock)
			UNION ALL
			Select wAgentCodeIn, wTranNo from dbo.eRollTran WITH (nolock)
		)
		SELECT TOP 1 @pAgentCodeIn = wAgentCodeIn FROM cteAllRollTran ert WITH (nolock) WHERE ert.wTranNo = @pRollTranNo;

	;WITH tResult AS (
		SELECT RowID,wCompNo,wCageCodeIn,wAgentCodeIn,wCustCName,wCustEName,wNickName,wFeatureRemark,wLikeRemark,wAddress,wOccupation,wPost,wSex,wBirthDate,wBirthNationality,wIDType
			,wIDNationality,wStatus,wType,wUpdBy,wUpdDt,wIDNo,wEliteCodeIn,wGroup,wImportRid
		FROM [dbo].[mCustomer]
		WHERE wAgentCodeIn = @pAgentCodeIn
			AND wStatus = 'A'
			AND (@pGroup = '' OR (ISNULL(wGroup, '') = ISNULL(@pGroup, '')))
	), tCount AS (
		SELECT wRecordCount = COUNT(*) FROM tResult
	)
	SELECT tResult.*, wRecordCount
		FROM tResult,tCount
		  ORDER BY wCustCName
		  OFFSET @pPageSize * (@pPageNum - 1) ROWS
		  FETCH NEXT @pPageSize ROWS ONLY;
END
GO
