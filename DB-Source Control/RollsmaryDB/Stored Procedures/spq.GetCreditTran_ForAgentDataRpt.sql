SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditTran_ForAgentDataRpt]
	(
	  @pAgentCodeIn VARCHAR(14)
	)
AS
	BEGIN

		;WITH cteAllCreditTran AS (
			SELECT RowID, wCreateDate, wCreditAmtDiff, wMthInterestAmtDiff, wCreditCapitalAmtDiff, wCapitalAmtDiff, wMasterCasinoCreditAmtDiff,
			wCashLoanAmtDiff, wCreditAmtYellowDiff, wCreditAmtForeignDiff, wURemarkDiff, wCreditYellow_TypeDiff, wCreditForeign_TypeDiff,
			wCurrCode, wAgentCodeIn
			FROM dbo.eCreditTran AS ect WITH (nolock)
			UNION ALL
			SELECT RowID, wCreateDate, wCreditAmtDiff, wMthInterestAmtDiff, wCreditCapitalAmtDiff, wCapitalAmtDiff, wMasterCasinoCreditAmtDiff,
			wCashLoanAmtDiff, wCreditAmtYellowDiff, wCreditAmtForeignDiff, wURemarkDiff, wCreditYellow_TypeDiff, wCreditForeign_TypeDiff,
			wCurrCode, wAgentCodeIn FROM arch.vwCreditTran AS vct WITH (nolock)
		)
		SELECT
			ect.wCreateDate,
			mc.wCName AS wCurrency,
			ect.wCreditAmtDiff,
			ect.wCapitalAmtDiff,
			ect.wMthInterestAmtDiff,
			ect.wCreditCapitalAmtDiff,
			ect.wMasterCasinoCreditAmtDiff,
			ect.wCashLoanAmtDiff,
			ect.wCreditAmtYellowDiff,
			ect.wCreditAmtForeignDiff,
			ect.wURemarkDiff,
			ect.wCreditYellow_TypeDiff,
			ect.wCreditForeign_TypeDiff
		FROM
			cteAllCreditTran AS ect
			LEFT JOIN dbo.mCurrency AS mc
			ON mc.wCurrCode = ect.wCurrCode
		WHERE
			ect.wAgentCodeIn = @pAgentCodeIn
		ORDER BY
			ect.wCreateDate DESC;
	END;


GO
