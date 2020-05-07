SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustomerByRowID]
	/*
		版面:	運營管理Dtl->客人控件

		EXEC spq.GetCustomer_UserControl '1000010180', ''
	*/
	@pRowID bigint
	--@pRollTranNo VARCHAR(14) = ''
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT mc.RowID,
		mc.wCustCName,
		mc.wCustCName  AS wCustName_Display, --CASE WHEN (ISNULL(mc.wIsTelbet, 'N') = 'Y') THEN mc.wCustCName + '(' + ISNULL(mc.wTelbCustomerID, '') + ')' ELSE mc.wCustCName END AS wCustName_Display,
		mc.wIDNo,
		mc.wCustEName,
		--isnull(mc.wIsTelbet, 'N') AS wIsTelbet,
		CAST(NULL AS CHAR(1)) AS  wHasPhoto ,--CASE WHEN ISNULL(Doc.wStatus, 'N') = 'N' THEN 'N' ELSE 'Y' END AS wHasPhoto,
		mc.wRemark,
		mc.wCompNo,
		mc.wCageCodeIn,
		mc.wAgentCodeIn,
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
		mc.wEliteCodeIn,
		mc.wGroup,
		mc.wImportRid,
		mc.wGameOpUserId,
		mc.wCreateDateTime,
		mc.wToUpdateRID,
		mc.wUpLvlCustomerRid
	FROM dbo.mCustomer AS mc WITH(NOLOCK)
	--LEFT OUTER JOIN (
	--	SELECT *
	--	FROM eDocument
	--	WHERE wRefTable = 'mCustomer'
	--		AND wCategory = 'CUSTOMER'
	--		AND wStatus = 'A'
	--	) AS Doc
	--	ON mc.RowID = Doc.wRefRID
	WHERE  @pRowID = mc.RowID
	ORDER BY mc.wUpdDt DESC
END





GO
