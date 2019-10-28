SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCustomerChipsByCage] (
	@pCustomerRid AS BIGINT,
	@pAgentCodeIn AS VARCHAR(14),
	@pLocationGrp AS VARCHAR(15),
	@pCurrCode AS VARCHAR(3) = ''
	/*
		EXEC [spq].[GetCustomerChipsByCage] 3300020048, '1000048634', '', 'CNY'
	*/
	)
AS
BEGIN
	SET NOCOUNT ON;

	;WITH cteCustChipBal
	AS (
		SELECT mcb.wCustomerRID ,
               mcb.wCompNo ,
               mcb.wTelBChip ,
               mcb.wCurrCode ,
               mcb.wAgentCodeIn,
			   mcb.wChip_Store,
			   mcb.wChip_Win
		FROM dbo.mCustomerBal mcb
		WHERE mcb.wCustomerRID = @pCustomerRid
			AND mcb.wAgentCodeIn = @pAgentCodeIn
			AND mcb.wCurrCode = @pCurrCode
		)
	SELECT ROW_NUMBER() OVER (
			ORDER BY comp.wSortSeq
			) AS RowID,
		comp.wCompNo,
		comp.wCName AS wCompCName,
		mc.wCName AS wCageCName,
		mc.wCageCodeIn,
		comp.wLocationGrp,
		@pCustomerRid AS wCustomerRid,
		ISNULL(cccb.wCurrCode, @pCurrCode) AS wCurrCode,
		@pAgentCodeIn AS wAgentCodeIn,
		ISNULL(cccb.wTelBChip, 0) AS wTelBChip,
		ISNULL(cccb.wChip_Store, 0) AS wChip_Store,
		ISNULL(cccb.wChip_Win, 0) AS wChip_Win,
		
		wWithdrawAmt = CAST(0 AS NUMERIC(18, 4)), 
		wWithdrawAmt_Store = CAST(0 AS NUMERIC(18, 4)),
		wWithdrawAmt_Win = CAST(0 AS NUMERIC(18, 4))
	FROM dbo.mCage mc
	INNER JOIN mCompany comp
		ON comp.wCompNo = mc.wCompNo
			AND comp.wStatus = 'A'
	LEFT JOIN cteCustChipBal cccb
		ON cccb.wCompNo = mc.wCompNo
	WHERE (
			comp.wLocationGrp = @pLocationGrp
			OR ISNULL(@pLocationGrp, '') = ''
			)
	ORDER BY mc.wCompNo

END
GO
