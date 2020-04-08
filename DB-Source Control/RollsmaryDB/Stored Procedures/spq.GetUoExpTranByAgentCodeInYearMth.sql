SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetUoExpTranByAgentCodeInYearMth]
(
	@pAgentCodeIn	varchar(14),
	@pYearMth		varchar(6),
	@pDrinkGroup	int
)
AS
BEGIN
	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchExpTran VARCHAR(1);

		SET @sTable = 'eExpTran';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchExpTran OUTPUT;	--varchar(1)

	;WITH cteAllExpTran AS (
		  SELECT eet.RowID, eet.wCurDateTime, eet.wVoucherNo, eet.wAmount, eet.wAgentCodeIn, eet.wCompNo, eet.wCageCodeIn, eet.wPeriodCodeIn,eet.wCustName, eet.wExpCode, eet.wExpTypeCode 
		  FROM dbo.eExpTran AS eet WITH (NOLOCK)
		  UNION ALL
		  SELECT vet.RowID, vet.wCurDateTime, vet.wVoucherNo, vet.wAmount, vet.wAgentCodeIn, vet.wCompNo, vet.wCageCodeIn, vet.wPeriodCodeIn,vet.wCustName, vet.wExpCode, vet.wExpTypeCode 
		  FROM arch.vwExpTran AS vet WITH (NOLOCK) WHERE @sUseArchExpTran = 'Y'
	)
	SELECT  e.RowID,e.wCurDateTime,e.wVoucherNo,em4.wCName,em2.wCName AS wExpCName,c.wCName AS wCompCName, cg.wCName AS wCageCName,
			e.wCustName,e.wAmount,e.wAgentCodeIn,e.wCompNo, e.wCageCodeIn, e.wPeriodCodeIn
	FROM    cteAllExpTran AS e LEFT OUTER JOIN
			dbo.mCompany AS c ON c.wCompNo = e.wCompNo LEFT OUTER JOIN
			dbo.mCage AS cg ON cg.wCageCodeIn = e.wCageCodeIn LEFT OUTER JOIN
			dbo.mExpense AS em2 WITH (NOLOCK) ON em2.wCompNo = e.wCompNo And em2.wCageCodeIn = e.wCageCodeIn
				AND em2.wExpCode = e.wExpCode AND em2.wType = 'EXPITEM' LEFT OUTER JOIN
			dbo.mExpense AS em4 WITH (NOLOCK) ON em4.wCompNo = e.wCompNo AND em4.wCageCodeIn = e.wCageCodeIn
				AND em4.wExpTypeCode = e.wExpTypeCode AND em4.wType = 'TYPE'
	INNER JOIN dbo.mCompany AS mc ON e.wCompNo = mc.wCompNo AND mc.wStatus = 'A' AND mc.wDrinkGrp = @pDrinkGroup
	INNER JOIN dbo.mSettlePeriod AS sp ON (sp.wYear + sp.wMonth) = @pYearMth AND e.wPeriodCodeIn = sp.wPeriodCodeIn
	WHERE e.wAgentCodeIn = @pAgentCodeIn
	ORDER BY e.wCurDateTime DESC
END
GO
