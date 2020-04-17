SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetChipTranInterest]
(
	/*
		版面：月結-->存款回贈-->週期OptLst

		exec [spq].[GetChipTranInterest] '201404','F'
		exec [spq].[GetChipTranInterest] '201404',''
	*/
	@sYearMth AS VARCHAR(6),
	@spUserLineGrp AS NVARCHAR(10)
	)
AS
BEGIN
	SET NOCOUNT ON

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sYearMth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheChipTran VARCHAR(1);

	SET @sTable = 'eChipTran';
	SET @sDateTime = CONCAT(@sYearMth, '01') ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheChipTran OUTPUT; 
							
	;WITH cteAllChipTran AS (
		SELECT RowID, wCompNo, wCageCodeIn, wCurrCode, wCashChip, wAgentCodeIn, wIsInterest, wInterestYearMth 
		FROM dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wCurrCode, wCashChip, wAgentCodeIn, wIsInterest, wInterestYearMth  
		FROM arch.vwChipTran AS vct WITH (nolock) WHERE @sUseArcheChipTran = 'Y'
	)
	SELECT 
		ect.wCompNo,
		wCompName = mc.wCName,
		ect.wCageCodeIn,
		wCageName = cg.wCName,
		ect.wCurrCode,
		SUM(ect.wCashChip) AS wTtlAmt
	FROM cteAllChipTran ect
	INNER JOIN mCompany mc
		ON ect.wCompNo = mc.wCompNo
	INNER JOIN mCage cg
		ON ect.wCageCodeIn = cg.wCageCodeIn
	INNER JOIN mAgent ma
		ON ma.wAgentCodeIn = ect.wAgentCodeIn
	LEFT JOIN (
		SELECT mclg.wLineGrp
		FROM dbo.mCompanyLineGrp mclg
		WHERE wEffectYearMth <= @sYearMth
			AND (
				wExpireYearMth = ''
				OR wExpireYearMth >= @sYearMth
				)
			AND mclg.wLineGrp != ''
		GROUP BY mclg.wLineGrp
		) exLineGrp
		ON ma.wLineGrp = exLineGrp.wLineGrp
	WHERE ect.wIsInterest = 'Y'
		AND ect.wInterestYearMth = @sYearMth
		AND (
			ma.wLineGrp = @spUserLineGrp
			OR
			ma.wViewGrp = @spUserLineGrp --2017-05-15 R#30577 加上wViewGrp處理
			OR (@spUserLineGrp = ''
			AND exLineGrp.wLineGrp IS NULL)
			)
	GROUP BY ect.wCompNo,mc.wCName, ect.wCageCodeIn, cg.wCName,
		ect.wCurrCode
END

GO
