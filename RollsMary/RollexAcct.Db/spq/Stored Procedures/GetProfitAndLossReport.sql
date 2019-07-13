
/*
	損益表(會計)
	exec spq.GetProfitAndLossReport 0, '', '2015-01-01', '2015-01-31', '', 'MAIN', 'mac01', ''
	exec spq.GetProfitAndLossReport 10, '', '2015-01-01', '2015-01-31', '', 'MAIN', 'mac01'
*/
CREATE PROCEDURE [spq].[GetProfitAndLossReport] (
	@pCompNo AS INT -- 0 for all 	
	,@pDeptCode AS NVARCHAR(10) -- '' for all
	,@pFromDate AS DATETIME -- null for all 	
	,@pToDate AS DATETIME -- null for all	
	,@pLineGrp AS NVARCHAR(10) -- '' for all	
	,@pCurrCode AS NVARCHAR(10) -- '' for @pCurrCode = MAIN
	,@pLocationGrp AS Nvarchar(15)
	,@pSettleCurrCode as varchar(10) = 'MAIN' -- 'MAIN' = HKD, 'MAIN2' = RMB
	)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @vFromDate VARCHAR(6)
		,@vToDate VARCHAR(6)

	SET @vFromDate = IsNull(CONVERT(NVARCHAR(6), @pFromDate, 112), N'000000')
	SET @vToDate = IsNull(CONVERT(NVARCHAR(6), @pToDate, 112), N'999999')

	
	if @pSettleCurrCode = 'MAIN2' begin
		set @pSettleCurrCode = 'RMB' 
	end else if @pSettleCurrCode = 'MAIN' begin
		set @pSettleCurrCode = 'HKD'
	end else if @pSettleCurrCode = '' and @pCurrCode = 'ALL' begin
		set @pSettleCurrCode = 'HKD'
	end

	PRINT (@vFromDate)
	PRINT (@vToDate)
		--select @vToDate, @vFromDate
		;with CurrList as (
			select * from FxRate
			where wToCurrCode = @pSettleCurrCode)
		(
			SELECT IsNull(t1.RowID, 0) AS RowID
				,t1.wCompNo
				,c.wAcctCode
				,c.wParentAcctCode
				,c.wLevel
				,c.wAcctGrp
				,c.wBankAcct
				,c.wAcctNo
				,c.wAcctName
				,c.wHidden
				,c.wAcctType
				,c.wRepType
				,c.wNormBal
				,c.wTotalLvl
				,c.wExtraLine
				,c.wSplAcct
				,c.wSysFlag
				,c.wCurrCode
				,t1.wUpdBy
				,t1.wUpdDt
				,IsNull(t1.wDeptName, N'') AS wDeptName
				,IsNull(t1.wDeptCode, N'') AS wDeptCode
				,IsNull(t1.wCurAmt, 0) AS wCurAmt
				,IsNull(t1.wPerAmt, 0) AS wPerAmt
			FROM GlCoa c
			LEFT JOIN (SELECT 
					-- if wCompNo = -1, the company in CompExpShare don't have records or wCompGrp not set
					-- the amount will not show in 什支表
					case when ISNULL(b.wCompNo, 0) != 0 then
						ISNULL(ces.wCompGrp, -1)
					else
						ISNULL(b.wCompNo, @pCompNo) 
					end AS wCompNo
					,b.RowID
					,b.wYearMth
					,b.wYear
					,b.wMonth
					,b.wAcctCode
					,b.wDeptCode
					,b.wCurrCode
					,cast(b.wCurAmt * ISNULL(pfr.wCurrRate, ISNULL(dfr.wCurrRate, 1)) as numeric(18,6)) as wCurAmt
					,cast(b.wPerAmt * ISNULL(pfr.wCurrRate, ISNULL(dfr.wCurrRate, 1)) as numeric(18,6)) as wPerAmt
					,b.wUpdBy
					,b.wUpdDt
					,d.wDeptName
					,comp.wCName
				FROM GlBalance b
				LEFT JOIN GlDept d
					ON d.wDeptCode = b.wDeptCode
				LEFT JOIN dbo.RollsMary_Company comp
					ON comp.wCompNo = b.wCompNo
				LEFT JOIN CompExpShare ces
					on ces.wCompNo = b.wCompNo
				LEFT JOIN CurrList pfr
					on b.wCurrCode = pfr.wCurrCode
						and b.wYear = pfr.wYear
						and b.wMonth = pfr.wMonth
				LEFT JOIN CurrList dfr
					on b.wCurrCode = dfr.wCurrCode
						and dfr.wYear = ''
						and dfr.wMonth = ''
				WHERE b.wDeptCode = (CASE WHEN @pDeptCode = '' THEN b.wDeptCode ELSE @pDeptCode END)
					AND ((b.wCurrCode = @pCurrCode or @pCurrCode = 'ALL') and b.wCurrCode != 'MAIN')
					AND (b.wLocationGrp = @pLocationGrp OR @pLocationGrp = '')
					AND (b.wCompNo = @pCompNo OR @pCompNo = 0)
					AND ((ces.wExpireYearMth = '' or IsNull(ces.wExpireYearMth, N'999999') >= @vFromDate)
						AND IsNull(ces.wEffectYearMth, N'000000') <= @vFromDate)
				) AS t1
				ON c.wAcctCode = t1.wAcctCode
			WHERE c.wAcctGrp >= 5
				AND c.wAcctGrp <= 9
				AND (
					IsNull(c.wExpireYearMth, N'999999') >= @vFromDate
					AND IsNull(c.wEffectYearMth, N'000000') <= @vToDate
					)
				AND (IsNull(t1.wCompNo, @pCompNo) = (CASE WHEN @pCompNo = 0 THEN IsNull(t1.wCompNo, @pCompNo) ELSE @pCompNo END))
				AND (
					t1.wYearMth >= @vFromDate
					AND t1.wYearMth <= @vToDate
					)
				AND t1.wCurAmt <> 0				
			)
	
	UNION ALL
	
	(
		SELECT 0 AS RowID
			,0 AS wCompNo
			,c.wAcctCode
			,c.wParentAcctCode
			,c.wLevel
			,c.wAcctGrp
			,c.wBankAcct
			,c.wAcctNo
			,c.wAcctName
			,c.wHidden
			,c.wAcctType
			,c.wRepType
			,c.wNormBal
			,c.wTotalLvl
			,c.wExtraLine
			,c.wSplAcct
			,c.wSysFlag
			,c.wCurrCode
			,c.wUpdBy
			,c.wUpdDt
			,N'' AS wDeptName
			,N'' AS wDeptCode
			,0 AS wCurAmt
			,0 AS wPerAmt
		FROM GlCoa c
		WHERE c.wAcctGrp >= 5
			AND c.wAcctGrp <= 9
			AND (
				IsNull(c.wExpireYearMth, N'999999') >= @vFromDate
				AND IsNull(c.wEffectYearMth, N'000000') <= @vToDate
				)
		)
END