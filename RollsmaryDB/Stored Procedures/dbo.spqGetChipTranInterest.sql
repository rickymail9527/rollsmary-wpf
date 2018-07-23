SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
	已派存款回贈
*/
CREATE PROCEDURE [dbo].[spqGetChipTranInterest] (
	/*
		
		exec dbo.spqGetChipTranInterest '201404','F'
		exec dbo.spqGetChipTranInterest '201404',''
		

	*/
	@sYearMth AS VARCHAR(6),
	@spUserLineGrp AS NVARCHAR(10)
	)
AS
BEGIN
	SET NOCOUNT ON

	SELECT 
		ect.wCompNo,
		wCompName = mc.wCName,
		ect.wCurrCode,
		SUM(ect.wCashChip) AS wTtlAmt
	FROM eChipTran ect
	INNER JOIN mCompany mc
		ON ect.wCompNo = mc.wCompNo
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
			OR @spUserLineGrp = ''
			AND exLineGrp.wLineGrp IS NULL
			)
	GROUP BY ect.wCompNo,mc.wCName,
		ect.wCurrCode
END



GO
