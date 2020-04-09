SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [test].[UO_GetCurrencyRate]
(	
	/*
	Uo Apps 2015, 
	5.1   Get Daily Foreign Exchange Rates 
	即日貨幣兌換
	*/

	-- exec [test].[UO_GetCurrencyRate] 'AUD'
	@pFrCurrCode	varchar(3)='HKD'
	--@pCompNo		INT = 10
	--@pShowType		VARCHAR(10) = 'DATE',		-- DATE = 日RATE
	--@pDate			DATE						-- 日RATE日期
)
AS
BEGIN
	SET NOCOUNT ON
	if isnull(@pFrCurrCode,'')=''
		set @pFrCurrCode='HKD'

	create table #sExchangeList 
	(	wFrCurrCode varchar(3),
		wToCurrCode	varchar(3),
		wFxRate	numeric(12,6) default(0),
		wDate	date 
	)
	insert into #sExchangeList (wFrCurrCode , wToCurrCode , wFxRate, wDate)
		select 
	 		s.wCurrCode as wFromCurrCode, 
			t.wCurrCode as wToCurrCode,
			0 as wFxRate, 
			null as wDate
		from 
			dbo.mCurrency s with (nolock)
		cross join 
			mCurrency t with (nolock)
		where s.wCurrCode =@pFrCurrCode
			and s.wCurrCode <>t.wCurrCode

	;with cteCurrList as (
		SELECT 
			wCurrCode, wFxRate, wToCurrCode, wDate
		FROM (
			SELECT 
				wCurrCode, 
				wFxRate, 
				wToCurrCode, 
				wDate,
				row_number() over(partition by wToCurrCode order by wDate desc) as roworder
			FROM 
				mCurrencyPeriod 
			WHERE 
				(wCurrCode =@pFrCurrCode)
				AND wType = 'DATE'
				AND (wCurrCode <>wToCurrCode)
		) temp
		WHERE roworder = 1
	)
	update s set
		s.wFxRate =c.wFxRate,
		s.wDate=c.wDate
	from 
		#sExchangeList s
	inner join 
		cteCurrList c on c.wCurrCode =s.wFrCurrCode and c.wToCurrCode =s.wToCurrCode 

	Select 
		--wFrCurrCode, 
		wToCurrCode as wCurrCode, 
		wFxRate, 
		wDate
	from 
		#sExchangeList
	order by 
		wToCurrCode


	IF OBJECT_ID('tempdb..#sExchangeList') IS NOT NULL
		DROP TABLE #sExchangeList
	/*
	SELECT 
		wCurrCode, wFxRate, wToCurrCode, wDate
	FROM (
		SELECT 
			wCurrCode, 
			wFxRate, 
			wToCurrCode, 
			wDate,
			row_number() over(partition by wCurrCode order by wDate desc) as roworder
		FROM 
			mCurrencyPeriod 
		WHERE 
			wToCurrCode ='HKD' 
			AND wType = 'DATE'
	) temp
	WHERE roworder = 1
	*/

END
GO
