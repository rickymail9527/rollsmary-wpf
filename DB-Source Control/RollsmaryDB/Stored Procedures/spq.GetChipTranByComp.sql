SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--exec [spq].[GetChipTranByComp] '1000010180','','',0,'',''
CREATE PROCEDURE [spq].[GetChipTranByComp]
  --2020-06-01 OP#38394,HIDE前外團櫃
    @pAgentCodeIn VARCHAR(14),
	@pYearMth VARCHAR(6),
    @pLocationGrp VARCHAR(15) ,
    @pCompNo INT ,
	@pCageCodeIn	VARCHAR(14),
    @pCurrCode CHAR(3)
AS
    BEGIN
    SET NOCOUNT ON;
	--Declare @REsult table
	--(
	--	wCompNo int,
	--	wCompCName Nvarchar(40),
	--	wCageCodeIn Nvarchar(14),
	--	wCageCName Nvarchar(40),
	--	wCurrCode char(3),
	--	wCurrCName Nvarchar(40),
	--	wIAmount NUMERIC(18,4),
	--	wIAmountHKD NUMERIC(18,4)
	--)
	--select * from @REsult

    SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '');
    SET @pLocationGrp = ISNULL(@pLocationGrp, '')
    SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '')
    SET @pCurrCode = ISNULL(@pCurrCode, '')
	SET @pYearMth = ISNULL(@pYearMth, '')

	DECLARE @sCutOffDate DATETIME
	SET @sCutOffDate = CONVERT(DATE, Getdate())

	CREATE TABLE #sCurrRate(
	wCurrCode varchar(3),
	wFxRate numeric(12,6)
	) 

	DECLARE @rtn TABLE (
		wCompNo int,
		wCompCName NVARCHAR(40),	
		wCageCodeIn	Nvarchar(14)	,
		wCageCName NVARCHAR(40),	
		wCurrCode VARCHAR(3),
		wCurrCName NVARCHAR(10),		
		wIAmount NUMERIC(18, 4),		
		wIAmountHKD NUMERIC(18, 4)
		)

	INSERT INTO #sCurrRate
		SELECT mc.wCurrCode, isnull(
		(SELECT TOP 1 wFxRate FROM dbo.mCurrencyPeriod mcp
			WHERE mc.wCurrCode = mcp.wCurrCode 
			AND mcp.wDate <= @sCutOffDate 
			AND mcp.wToCurrCode = 'HKD'
			AND mcp.wType = 'DATE'
			ORDER BY mcp.wDate DESC), 
		--isnull(
		--(SELECT TOP 1 wFxRate FROM dbo.mCurrencyPeriod mcp
		--WHERE mc.wCurrCode = mcp.wCurrCode 
		--AND mcp.wYearMth <= @pYearMth 
		--AND mcp.wToCurrCode = 'HKD'
		--AND mcp.wType = 'MONTH'
		--ORDER BY mcp.wYearMth DESC), 
			isnull( (SELECT TOP 1 wFxRate FROM dbo.mCurrencyPeriod mcp
				WHERE mc.wCurrCode = mcp.wCurrCode 
				AND mcp.wType = 'DEFAULT'
				ORDER BY mcp.wYearMth DESC),1)		 
		) 
	FROM dbo.mCurrency mc

	--外線團
	SELECT RowID,wCompNo,wLineGrp,wEffectYearMth,wExpireYearMth
	INTO #sCompanyLineGrp
	FROM dbo.mCompanyLineGrp AS mclg 
	WHERE mclg.wLineGrp <> '' AND mclg.wHaveCounter = 1 and wLineGrp in('R',N'外OW','F') and wExpireYearMth <> ''
	ORDER BY wLineGrp DESC,mclg.wExpireYearMth DESC

    ;WITH cteComp
    AS ( 
		SELECT   
			mCompany.wCompNo ,
            wLocation ,
            wLocationGrp ,
            mCompany.wCName,
			mCage.wCageCodeIn,
			mCage.wCName AS wCageCName
        FROM mCompany(NOLOCK)
		INNER JOIN mCage 
		ON mCage.wCompNo = mCompany.wCompNo
        WHERE
			mCompany.wStatus = 'A'
            AND ( ISNULL(@pLocationGrp, '') = ''
                    OR wLocationGrp = @pLocationGrp
                )
            AND ( @pCompNo = 0
                    OR mCompany.wCompNo = @pCompNo
                )
			AND ( @pCageCodeIn = 0
                    OR mCage.wCageCodeIn = @pCageCodeIn
                )
        ),
	cteAllChipTran 
	AS (
		SELECT RowID, wCompNo, wCurrCode, wCashChip, wNNChip, wTotSetAmt_Cash, wTotSetAmt_NN, wCageCodeIn, wAgentCodeIn, wTranType, wType, wPeriodCodeIn
		FROM dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCurrCode, wCashChip, wNNChip, wTotSetAmt_Cash, wTotSetAmt_NN, wCageCodeIn, wAgentCodeIn, wTranType, wType, wPeriodCodeIn 
		FROM arch.vwChipTran AS vct WITH (nolock) 
	),
	cteChipTran
    AS ( 
		SELECT
            ct.wCompNo ,
			c.wCName as wCompCName,
			c.wCageCodeIn,
			c.wCageCName,
            ct.wCurrCode,
			mcc.wCName AS wCurrCName,
			isnull(wCashChip, 0) + isnull(wNNChip, 0) - isnull(wTotSetAmt_Cash, 0) - isnull(wTotSetAmt_NN, 0) as wIAmount,
			(isnull(wCashChip, 0) + isnull(wNNChip, 0) - isnull(wTotSetAmt_Cash, 0) - isnull(wTotSetAmt_NN, 0)) * ISNULL(mcp.wFxRate, 1) as wIAmountHKD
        FROM cteAllChipTran ct ( NOLOCK )
        left JOIN cteComp c 
			ON ct.wCompNo = c.wCompNo 
			AND c.wCageCodeIn = ct.wCageCodeIn
		LEFT JOIN dbo.mCurrency mcc
			ON mcc.wCurrCode = ct.wCurrCode
		LEFT JOIN #sCurrRate mcp
			ON ct.wCurrCode = mcp.wCurrCode
		INNER JOIN dbo.mAgent AS a WITH (NOLOCK) ON ct.wAgentCodeIn = a.wAgentCodeIn
		LEFT JOIN [dbo].[mSettlePeriod] sp ON sp.wPeriodCodeIn = ct.wPeriodCodeIn
		OUTER APPLY(SELECT TOP 1 RowID FROM #sCompanyLineGrp AS mclg --外線團
			WHERE a.wLineGrp = mclg.wLineGrp
				AND ct.wCompNo = mclg.wCompNo 
				AND sp.wYear + sp.wMonth BETWEEN mclg.wEffectYearMth AND mclg.wExpireYearMth) AS mclg2
        WHERE    
			( 
				@pCurrCode = ''
                OR ct.wCurrCode = @pCurrCode
                )
            AND ( @pAgentCodeIn = ''
                OR ct.wAgentCodeIn = @pAgentCodeIn
                )
			AND ct.wTranType = 'CS'
			AND ct.wType = 'I'	
			AND NOT ((ISNULL(a.wLineGrp,'') = 'R' OR ISNULL(a.wLineGrp,'') = N'OW線' OR ISNULL(a.wLineGrp,'') = 'F') AND mclg2.RowID IS NOT NULL)  --2020-06-01 OP#38394, Hide R線,外OW線&F線前外團櫃數記錄
        )
	INSERT INTO @rtn (
		wCompNo,
		wCompCName,
		wCageCodeIn,
		wCageCName,
		wCurrCode,
		wCurrCName,
		wIAmount,
		wIAmountHKD
		)
	select 
		wCompNo,
		wCompCName,
		wCageCodeIn,
		wCageCName,
		wCurrCode,
		wCurrCName,
		SUM(wIAmount) as wIAmount,
		SUM(wIAmountHKD) as wIAmount_HKD
	from cteChipTran
	group by
		wCompNo,
		wCompCName,
		wCageCodeIn,
		wCageCName,
		wCurrCode,
		wCurrCName

	INSERT INTO @rtn (
		wCompNo,
		wCompCName,
		wCageCodeIn,
		wCageCName,
		wCurrCode,
		wCurrCName,
		wIAmount,
		wIAmountHKD
		)
	select 
		0,
		N'集團',
		'',
		N'集團',
		'',
		'',
		SUM(isnull(CASE WHEN @pCurrCode = 'HKD' THEN wIAmount ELSE 0 END, 0)) AS wIAmount,
		SUM(isnull(wIAmountHKD, 0)) AS wIAmountHKD
	FROM @rtn

	select * from @rtn order by wCompNo

	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
	DROP TABLE #sCurrRate
	IF OBJECT_ID('tempdb..#sCompanyLineGrp') IS NOT NULL
	DROP TABLE #sCompanyLineGrp;
END
GO
