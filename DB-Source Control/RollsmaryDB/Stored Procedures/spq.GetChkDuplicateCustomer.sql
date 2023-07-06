SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetChkDuplicateCustomer](
	@pAgentCodeIn     AS varchar(14),
	@pCustCName       AS nvarchar(30),
	@pStatus          AS varchar(2),
	@pTelbCustomerID  AS varchar(30)

	/*
		EXEC [spq].[GetChkDuplicateCustomer]  @pAgentCodeIn = '1000050316' ,  --varchar(14)
											   @pCustCName = '', --nvarchar(30)
											   @pStatus = 'A', --varchar(2)
											   @pTelbCustomerID = '' --varchar(30)
	*/
	-- 2020-06-30,JIRA#SUNERP-1516  Rollex舊版去掉mAgentPhoto & mCustomerPhoto 改爲Rollsmary_Doc.dbo.eDocument 
)
AS
BEGIN
	SET NOCOUNT ON;
	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '');
	SET @pCustCName = ISNULL(@pCustCName, '');
	SET @pStatus = ISNULL(@pStatus, '');
	SET @pTelbCustomerID = ISNULL(@pTelbCustomerID, '');
	;WITH cteVwCustomer
	as(
		SELECT
		mc.wAgentCodeIn,
		mc.wCustCName,
		mc.wStatus,
		mc.wTelbCustomerID
	FROM dbo.mCustomer AS mc
	LEFT JOIN (
		SELECT mcb.wCustomerRID,
			SUM(mcb.wTelBChip) AS wTelBChip
		FROM dbo.mCustomerBal mcb
		WHERE mcb.wCurrCode = 'CNY'
		GROUP BY mcb.wCustomerRID
		) a
		ON mc.RowID = a.wCustomerRID
	--LEFT OUTER JOIN dbo.mCustomerPhoto AS mcp
	--	ON mc.RowID = mcp.wRefRid
	LEFT OUTER JOIN dbo.mAgent AS ma
		ON mc.wAgentCodeIn = ma.wAgentCodeIn
	LEFT OUTER JOIN dbo.mUsr AS mu
		ON mc.wUpdBy = mu.RowID
	)

	SELECT COUNT(*) AS RecordCount
	FROM cteVwCustomer 
	WHERE (@pAgentCodeIn='' OR wAgentCodeIn=@pAgentCodeIn) AND
	(@pCustCName='' OR wCustCName=@pCustCName) AND
	(@pStatus='' OR wStatus=@pStatus) AND
	(@pTelbCustomerID='' OR wTelbCustomerID=@pTelbCustomerID)
END
GO
