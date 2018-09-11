SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--exec [spq].[GetAgentSummary_MthInterestByComp] '1000010180','CNY'
CREATE PROCEDURE [spq].[GetAgentSummary_MthInterestByComp] 
	@pAgentCodeIn VARCHAR(14),
	@pCurrCode VARCHAR(3)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @rtn TABLE (
		wCompNo int,
		wCompCName NVARCHAR(40),		
		wCageCodeIn VARCHAR(14),
		wCageCName NVARCHAR(40),
		wCurrCode VARCHAR(3),
		wCurrCName NVARCHAR(10),		
		wMthInterestAmt NUMERIC(18, 4),		
		wToCurrCode VARCHAR(3),
		wMthInterestAmtRatedTo NUMERIC(18, 4)
	)
	--Select * from @rtn
	--return;
	
	set @pAgentCodeIn = ISNULL(@pAgentCodeIn, '')

	INSERT INTO @rtn (
		wCompNo,
		wCompCName,
		wCageCodeIn,
		wCageCName,
		wCurrCode,
		wCurrCName,
		wMthInterestAmt,
		wToCurrCode,
		wMthInterestAmtRatedTo
		)
	SELECT
		ma.wCompNo,
		m.wCName AS wCompCName,
		cg.wCageCodeIn,
		cg.wCName AS wCageCName,
		ma.wCurrCode,
		cu.wCName as wCurrCName,
		SUM(wMthInterestAmt) as wMthInterestAmt,
		@pCurrCode as wToCurrCode,
		SUM(wMthInterestAmt * ISNULL(mcp.wFxRate, 1)) AS wMthInterestAmtRatedTo
	FROM mAgentBal ma
	inner JOIN dbo.mCompany AS m WITH (NOLOCK)
		ON m.wCompNo = ma.wCompNo
	inner JOIN dbo.mCage cg
		ON cg.wCageCodeIn = ma.wCageCodeIn	
	inner JOIN dbo.mCurrency AS cu
		ON ma.wCurrCode = cu.wCurrCode
	LEFT JOIN
        	dbo.fnGetCurrListByDate('', @pCurrCode, dbo.fnUTC8Now()) AS mcp ON ma.wCurrCode = mcp.wCurr
	where 
		(@pAgentCodeIn = '' 
			OR ma.wAgentCodeIn = @pAgentCodeIn)
		and wMthInterestAmt > 0
	group by
		ma.wCompNo,
		m.wCName,
		cg.wCageCodeIn,
		cg.wCName,
		ma.wCurrCode,
		cu.wCName


	INSERT INTO @rtn (
		wCompNo,
		wCompCName,
		wCageCodeIn,
		wCageCName,
		wCurrCode,
		wCurrCName,
		wMthInterestAmt,
		wToCurrCode,
		wMthInterestAmtRatedTo
		)
	select 
		0,
		N'集團',
		'',
		N'集團',
		'',
		'',
		0,
		@pCurrCode,
		SUM(isnull(wMthInterestAmtRatedTo, 0)) AS wMthInterestAmtRatedTo
	FROM @rtn

	select * from @rtn order by wCompNo

	IF OBJECT_ID('tempdb..#RtnList') IS NOT NULL
		DROP TABLE #RtnList
END


GO
