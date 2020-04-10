SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[spqGetAgentCardInfo] (
	/*
		exec spqGetAgentCardInfo '1000010180', '', '2013', '02'
	*/
	@pAgentCodeIn AS VARCHAR(14),
	@pCardCodeIn AS VARCHAR(14),
	@pYear AS VARCHAR(4),
	@pMonth AS VARCHAR(2)
	)
AS
BEGIN
	SET NOCOUNT ON

	--------------------------------------------------------------------------------------------------------------------------------
	-- 30 SunCity 主卡, 31 SunCity 附卡	
	;With cteExpTran as (
		SELECT wCardCodeIn,
			sum(wAmount) AS wCardExpAmt,
			SUM((CASE WHEN wExpType = 'I' THEN wAmount ELSE 0 END)) AS wCardExpAmt_Int,
			SUM((CASE WHEN wExpType = 'E' THEN wAmount ELSE 0 END)) AS wCardExpAmt_Ext
		--INTO #sCardExpTran
		FROM eExpTran e
		LEFT JOIN mSettlePeriod sp ON e.wCompNo=sp.wCompNo AND e.wPeriodCodeIn=sp.wPeriodCodeIn
		WHERE wExpGroup = 'UO'
			--AND test.fnGetPeriodCodeInYearMth(wPeriodCodeIn, 'N', 'N') = @pYear + @pMonth
			--AND (CASE WHEN (LEN(wPeriodCodeIn)-LEN(REPLACE(wPeriodCodeIn,'_','')))/LEN('_') >=2 AND LEN(wPeriodCodeIn) >=10
			--		THEN ''
			--		ELSE
			--			SUBSTRING(wPeriodCodeIn, CHARINDEX('_', wPeriodCodeIn) + 1, 6)
			--		END
			--	) = @pYear + @pMonth
			AND sp.wYear + sp.wMonth= @pYear + @pMonth
			AND e.wAgentCodeIn = @pAgentCodeIn
			AND (@pCardCodeIn = '' OR e.wCardCodeIn = @pCardCodeIn)
		GROUP BY e.wCardCodeIn
	)
	SELECT cd.RowID,
		cd.wAgentCodeIn,
		cd.wMainCardCodeIn,
		cd.wCardCodeIn,
		cd.wCardNo,
		(cd.wCName_Last + cd.wCName_First) AS wFullCName,
		cd.wCName_First,
		cd.wCName_Last,
		(cd.wEName_First + ' ' + cd.wEName_Last) AS wFullEName,
		cd.wEName_First,
		cd.wEName_Last,
		cd.wBirthDay,
		cd.wIdNo,
		cd.wTelCountryCode,
		cd.wTelNo,
		cd.wCreditAmt,
		cd.wShowIOU,
		cd.wShowDeposit,
		cd.wShowDepositCard,
		cd.wShowRoll,
		cd.wShowExp,
		cd.wShowComm,
		cd.wShowDrink,
		cd.wType,
		cd.wStatus,
		cd.wExpireDate,
		cd.wUpdBy,
		cd.wUpdDt,
		cd.wRemark,
		(CASE WHEN cd.wType = '30' THEN 1 ELSE 0 END) AS wMainCard,
		p.wCName AS wUpdCName,
		p.wName AS wUpdEName,
		isnull(ce.wCardExpAmt, 0) AS wCardExpAmt,
		isnull(ce.wCardExpAmt_Int, 0) AS wCardExpAmt_Int,
		isnull(ce.wCardExpAmt_Ext, 0) AS wCardExpAmt_Ext,
		acct.wCreditAmt AS wTempCreditAmt
	FROM mAgentCard cd
	LEFT JOIN mAgent m
		ON m.wAgentCodeIn = cd.wAgentCodeIn
	LEFT JOIN mUsr p
		ON p.RowId = cd.wUpdBy
	LEFT JOIN eAgentCardCreditTran acct
		ON acct.wCardCodeIn = cd.wCardCodeIn
			AND acct.wYear = @pYear
			AND acct.wMonth = @pMonth
	LEFT JOIN cteExpTran ce
		ON ce.wCardCodeIn = cd.wCardCodeIn
	WHERE cd.wAgentCodeIn = @pAgentCodeIn
		AND (
			@pCardCodeIn = ''
			OR cd.wCardCodeIn = @pCardCodeIn
			)
		AND (
			cd.wExpireDate > GETDATE()
			OR cd.wExpireDate IS NULL
			)
	ORDER BY cd.wType,
		cd.wCardNo
	--------------------------------------------------------------------------------------------------------------------------------		
	IF OBJECT_ID('tempdb..#sCardExpTran') IS NOT NULL
		DROP TABLE #sCardExpTran
END
GO
