SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCustomer_UserControl]
	/*
		版面:查數易,UcCustomer

		EXEC spq.GetCustomer_UserControl '1000010180', '', ''
	*/
	@pAgentCodeIn VARCHAR(14) = '',
	@pGroup VARCHAR(10) = '',
	@pRollTranNo VARCHAR(14) = ''
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @sAgentCodeIn VARCHAR(14);

	SET @sAgentCodeIn = @pAgentCodeIn
	SET @pGroup = ISNULL(@pGroup, '');

	IF @pAgentCodeIn = ''
	BEGIN
		;With cteAllRollTran AS
		(
			Select wAgentCodeIn, wTranNo from arch.vwRollTran WITH (nolock)
			UNION ALL
			Select wAgentCodeIn, wTranNo from dbo.eRollTran WITH (nolock)
		)
		SELECT @sAgentCodeIn = wAgentCodeIn
		FROM cteAllRollTran ert WITH (nolock)
		WHERE @pRollTranNo = ert.wTranNo;
	END

	;WITH cteAllDocument AS (
		SELECT RowID, wStatus, wRefTable, wCategory, wRefRID FROM dbo.eDocument AS ed WITH (nolock)
		--UNION ALL
		--SELECT  RowID, wStatus, wRefTable, wCategory, wRefRID FROM arch.vwDocument AS vd WITH (nolock)
	)
	SELECT mc.RowID,
		mc.wCustCName,
		CASE WHEN (ISNULL(mc.wIsTelbet, 'N') = 'Y') THEN mc.wCustCName + '(' + ISNULL(mc.wTelbCustomerID, '') + ')' ELSE mc.wCustCName END AS wCustName_Display,
		isnull(mc.wIDNo,'') AS wIDNo,
		mc.wIDType,
		mc.wIsCertification,
		mc.wCustEName,
		isnull(mc.wIsTelbet, 'N') AS wIsTelbet,
		CASE WHEN ISNULL(Doc.wStatus, 'N') = 'N' THEN 'N' ELSE 'Y' END AS wHasPhoto,
		mc.wRemark,
		mc.wNickName
	FROM dbo.mCustomer AS mc
	LEFT OUTER JOIN (
		SELECT *
		FROM cteAllDocument
		WHERE wRefTable = 'mCustomer'
			AND wCategory = 'CUSTOMER'
			AND wStatus = 'A'
		) AS Doc
		ON mc.RowID = Doc.wRefRID
	WHERE mc.wAgentCodeIn = @sAgentCodeIn
		AND (
			@pGroup = ''
			OR @pGroup = mc.wGroup
			)
		AND mc.wStatus = 'A'
		AND mc.wCustCName IS NOT NULL
	ORDER BY mc.wUpdDt DESC
END
GO
