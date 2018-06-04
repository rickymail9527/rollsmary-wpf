SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCustomer_PLACE] (
	@pAgentCodeIn VARCHAR(14),
	@pRollTranNo VARCHAR(14),
	@pCustName NVARCHAR(30),
	@pGroup VARCHAR(10),
	@pStatus CHAR(1)
	)
AS
BEGIN
	SET NOCOUNT ON;

	--WITH cteRollTran
	--AS (
	--	SELECT wAgentCodeIn
	--	FROM eRollTran
	--	WHERE wTranNo = @pRollTranNo
	--	)
	SELECT mc.RowID,
		mc.wCompNo,
		mc.wCageCodeIn,
		mc.wAgentCodeIn,
		mc.wCustCName,
		mc.wCustEName,
		mc.wNickName,
		mc.wFeatureRemark,
		mc.wLikeRemark,
		mc.wAddress,
		mc.wOccupation,
		mc.wPost,
		mc.wSex,
		mc.wBirthDate,
		mc.wBirthNationality,
		mc.wIDType,
		mc.wIDNationality,
		mc.wStatus,
		mc.wType,
		mc.wUpdBy,
		mc.wUpdDt,
		mc.wIDNo,
		mc.wEliteCodeIn,
		mc.wGroup,
		mc.wImportRid
	FROM dbo.mCustomer mc
	--INNER JOIN cteRollTran crt
	--	ON (
	--			mc.wAgentCodeIn = crt.wAgentCodeIn
	--			OR mc.wCustCName = @pCustName
	--			)
	WHERE (mc.wAgentCodeIn = @pAgentCodeIn
		OR (ISNULL(@pAgentCodeIn, '') = ''))
		AND mc.wCustCName = @pCustName
	ORDER BY wCustCName
END
GO
