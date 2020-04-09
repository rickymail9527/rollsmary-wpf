SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [apiGet].[UO_GetCurrencyRate]
(	
	/*
	Uo Apps 2015, 
	5.1   Get Daily Foreign Exchange Rates 
	即日貨幣兌換
	*/

	-- exec [apiGet].[UO_GetCurrencyRate] 'AUD'
	@pFrCurrCode	varchar(3)='HKD'
	--@pCompNo		INT = 10
	--@pShowType		VARCHAR(10) = 'DATE',		-- DATE = 日RATE
	--@pDate			DATE						-- 日RATE日期
)
AS
BEGIN
	SET NOCOUNT ON
	
	-- dtml
	--declare  @sRtnLst as TABLE
	--(
	--	wCurrCode_TT	VARCHAR(50),
	--	wCurrCode varchar(3),
	--	wFxRate	numeric(12,6) default(0),
	--	wToCurrCode	varchar(3),		
	--	wDate date null
	--)
	--select * from @sRtnLst
	--return
	
	
	if isnull(@pFrCurrCode,'')=''
		set @pFrCurrCode='HKD'

	create table #sExchangeList 
	(	
		wFrCurrCode varchar(3),
		wToCurrCode	varchar(3),
		wFxRate	numeric(12,6) default(0),
		wDate date null,
		wSortKey int default(0)
	)
	/*-- Hard Code
		港幣
		人民幣
		澳幣
		披索
		韓幣
	*/
	;with cteDefautCurrList as (
		select 'HKD' as wCurrCode, 1 as wSortKey
		union all
		select 'CNY' as wCurrCode, 2 as wSortKey
		union all
		select 'AUD' as wCurrCode, 3 as wSortKey
		union all
		select 'PHP' as wCurrCode, 4 as wSortKey
		union all
		select 'KRW' as wCurrCode, 5 as wSortKey

	)
	insert into #sExchangeList (wFrCurrCode, wToCurrCode, wFxRate, wDate, wSortKey)
		
		select 
	 		s.wCurrCode as wFromCurrCode, 
			t.wCurrCode as wToCurrCode,
			(case when s.wCurrCode =t.wCurrCode then 1 else 0 end) as wFxRate, 
			null as wDate,
			t.wSortKey 
		from 
			cteDefautCurrList s with (nolock)
		cross join 
			cteDefautCurrList t with (nolock)
		where 
			(@pFrCurrCode='' or s.wCurrCode =@pFrCurrCode)
		
		
		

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
		'TT_CURRENCY' as wCurrCode_TT,
		wFrCurrCode as wCurrCode, 		
		wFxRate, 
		wToCurrCode, 
		wDate
	from 
		#sExchangeList
	order by 
		wSortKey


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
GRANT EXECUTE ON  [apiGet].[UO_GetCurrencyRate] TO [ITUserSU]
GO
