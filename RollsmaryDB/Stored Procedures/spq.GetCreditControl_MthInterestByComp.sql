SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCreditControl_MthInterestByComp] 
	@pAgentCodeIn VARCHAR(14)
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
		wMthInterestAmtHKD NUMERIC(18, 4)
	)
	--SELECT * FROM @rtn
	
	set @pAgentCodeIn = ISNULL(@pAgentCodeIn, '')

	INSERT INTO @rtn (
		wCompNo,
		wCompCName,
		wCageCodeIn,
		wCageCName,
		wCurrCode,
		wCurrCName,
		wMthInterestAmt,
		wMthInterestAmtHKD
		)
	SELECT
		ma.wCompNo,
		m.wCName AS wCompCName,
		cg.wCageCodeIn,
		cg.wCName AS wCageCName,
		ma.wCurrCode,
		cu.wCName as wCurrCName,
		SUM(wMthInterestAmt) as wMthInterestAmt,
		SUM(wMthInterestAmt * ISNULL(mcp.wFxRate, 1)) AS wMthInterestAmtHKD
	FROM mAgentBal ma
	inner JOIN dbo.mCompany AS m WITH (NOLOCK)
		ON m.wCompNo = ma.wCompNo	
	inner JOIN dbo.mCage AS cg WITH (NOLOCK)
		ON m.wCompNo = cg.wCompNo
	inner JOIN dbo.mCurrency AS cu
		ON ma.wCurrCode = cu.wCurrCode
	LEFT JOIN
        	dbo.fnGetCurrList('', 'HKD', '', '', '') AS mcp ON ma.wCurrCode = mcp.wCurr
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
		wMthInterestAmtHKD
		)
	select 
		0,
		N'集團',
		'',
		N'集團',
		'',
		'',
		0,
		SUM(isnull(wMthInterestAmtHKD, 0)) AS wIAmountHKD
	FROM @rtn

	select * from @rtn order by wCompNo, wCageCodeIn

	IF OBJECT_ID('tempdb..#RtnList') IS NOT NULL
		DROP TABLE #RtnList
END


GO
