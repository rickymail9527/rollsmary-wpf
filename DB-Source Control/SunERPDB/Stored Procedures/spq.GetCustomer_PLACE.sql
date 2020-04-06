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
	SELECT c.RowID,
	    '' AS wCompNo,   --Table MemberClubRelate not yet create
		'' AS wCageCodeIn, --Table MemberClubRelate not yet create
		cr.AgentCodeIn AS wAgentCodeIn,
		c.CustName AS wCustCName,
		'' AS wCustEName,
		c.NickName AS wNickName,
		'' AS wFeatureRemark,
		'' AS wLikeRemark,
		'' AS wAddress,
		'' AS wOccupation,
		'' AS wPost,
		c.Sex AS wSex,
		c.BirthDate AS wBirthDate,
		c.Nationality AS wBirthNationality,
		ci.IDType AS wIDType,
		ci.IDNationality AS wIDNationality,
		c.RecStatus AS wStatus,
		'' AS wType,
		c.UpdBy AS wUpdBy,
		c.UpdDt AS wUpdDt,
		ci.IDNo AS wIDNo,
		'' AS wEliteCodeIn,
		'' AS wGroup,
		'' AS wImportRid
	FROM Customer c
	INNER JOIN CustomerID ci
	ON c.RowID = ci.CustomerRID
	INNER JOIN CustomerRelate cr
	ON c.RowID = cr.CustomerRID
	--INNER JOIN cteRollTran crt
	--	ON (
	--			mc.wAgentCodeIn = crt.wAgentCodeIn
	--			OR mc.wCustCName = @pCustName
	--			)
	WHERE (cr.AgentCodeIn = @pAgentCodeIn
		OR (ISNULL(@pAgentCodeIn, '') = ''))
		AND c.CustName = @pCustName
	ORDER BY c.CustName
END


GO
