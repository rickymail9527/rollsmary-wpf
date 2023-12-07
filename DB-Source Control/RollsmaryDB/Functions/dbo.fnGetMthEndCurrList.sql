SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[fnGetMthEndCurrList]
(	
	/*
		Select * from [dbo].[fnGetMthEndCurrList]('201703')	
	*/
	@pSettlePeriod VARCHAR(6)
)
RETURNS
@sSettleCurrList Table
    (
    	wYearMth			VARCHAR(6),
		wType				VARCHAR(10),
		wCurrCode			VARCHAR(3), 
		wToCurrCode			VARCHAR(3), 
		wFxRate				NUMERIC(12,6) default 0, 
		wFxRateDivide		NUMERIC(12,6) default 0, 
		wFxRateDaily		NUMERIC(12,6) default 0, 
		wFxRateDivideDaily	NUMERIC(12,6) default 0
    )
AS
BEGIN
	DECLARE @sTempCurrList_MEC TABLE
	(	
		wCurrCode VARCHAR(3)
	);

	DECLARE @sCurrList_MEC TABLE
	(	
		wCurrCode	VARCHAR(3),
		wToCurrCode VARCHAR(3)
	);

	DECLARE @tempMthRate TABLE
	(
		wCurrCode VARCHAR(3),
		wToCurrCode VARCHAR(3), 
		wFxRate NUMERIC(12,6) default 0,
		wFxRateDivide NUMERIC(12,6) default 0,
		wType VARCHAR(10)
	);

	DECLARE @tempDailyRate TABLE
	(
		wCurrCode VARCHAR(3),
		wToCurrCode VARCHAR(3), 
		wFxRate NUMERIC(12,6) default 0,
		wFxRateDivide NUMERIC(12,6) default 0,
		wType VARCHAR(10)
	);

	if (select COUNT(*) from eMthEndFxRate where wYearMth = @pSettlePeriod AND wType = 'MTH_END_SETTLE') > 0 
	BEGIN
		INSERT INTO @sSettleCurrList ( wYearMth, wType, wCurrCode, wToCurrCode, wFxRate, wFxRateDivide, wFxRateDaily, wFxRateDivideDaily )
		SELECT 
			wYearMth,
			'' AS wType, 
			wCurrCode, 
			wToCurrCode, 
			wFxRate, 
			wFxRateDivide, 
			wFxRateDaily, 
			wFxRateDivideDaily
		from eMthEndFxRate WITH (NOLOCK)
		where 
			wYearMth = @pSettlePeriod
		AND 
			wType = 'MTH_END_SETTLE'		
	end
	else
	begin
		DECLARE @sCurrCodeAvailable VARCHAR(max)

		SELECT @sCurrCodeAvailable = COALESCE(@sCurrCodeAvailable, '') + mc.wCurrCodeAvailable + ',' 
		FROM dbo.mCompany mc
		WHERE mc.wStatus = 'A'
		GROUP BY mc.wCurrCodeAvailable

		IF LEN(ISNULL(@sCurrCodeAvailable, '')) > 0 BEGIN
			SET @sCurrCodeAvailable = SUBSTRING(@sCurrCodeAvailable, 0, LEN(@sCurrCodeAvailable));
		END 

		insert into @sTempCurrList_MEC
		SELECT DISTINCT item
		FROM dbo.fnSplit(@sCurrCodeAvailable, ',')

		insert into @sCurrList_MEC (wCurrCode, wToCurrCode)
		select tcl.wCurrCode, tcl2.wCurrCode
		from @sTempCurrList_MEC tcl
		inner join @sTempCurrList_MEC tcl2
			on tcl.wCurrCode <> tcl2.wCurrCode
		order by tcl.wCurrCode


		-- Month
		;with cteMthRate as (
			select 
				mc.wCurrCode, 
				mc.wFxRate, 
				mc.wFxRateDivide,
				mc.wToCurrCode, mc.wType
			FROM mCurrencyPeriod mc WITH (NOLOCK)
			where
				wType = 'MONTH'
				and wYearMth = @pSettlePeriod
		)
		INSERT INTO @tempMthRate ( wCurrCode, wToCurrCode, wFxRate, wFxRateDivide, wType )		
		select 
			cl.wCurrCode,
			cl.wToCurrCode, 
			mc.wFxRate,
			mc.wFxRateDivide,
			mc.wType
		from @sCurrList_MEC cl
		LEFT OUTER JOIN cteMthRate mc
			on cl.wCurrCode = mc.wCurrCode
			and cl.wToCurrCode = mc.wToCurrCode
		order by cl.wCurrCode


		-- Day
		;with cteMthRate as (
			SELECT 
				mcp.wCurrCode, 
				mcp.wFxRate, 
				mcp.wFxRateDivide, 
				mcp.wToCurrCode,
				mcp.wType
			FROM dbo.mCurrencyPeriod mcp WITH (NOLOCK)
			WHERE 
				mcp.wDate = DATEADD(DAY,-1, DATEFROMPARTS(SUBSTRING(@pSettlePeriod, 1, 4), SUBSTRING(@pSettlePeriod, 5, 2), '1'))
				AND mcp.wCurrCode NOT IN ('AUD', 'KRW')
				AND mcp.wToCurrCode NOT IN ('AUD', 'KRW')
				AND mcp.wCurrCode != mcp.wToCurrCode
			UNION
			SELECT 
				mcp.wCurrCode, 
				SUM(mcp.wFxRate) / COUNT(mcp.wDate) AS wFxRate, 
				SUM(mcp.wFxRateDivide) / COUNT(mcp.wDate) AS wFxRateDivide, 
				mcp.wToCurrCode,
				mcp.wType
			FROM dbo.mCurrencyPeriod mcp WITH (NOLOCK)
			WHERE 
				mcp.wDate BETWEEN DATEADD(MONTH,-1, DATEFROMPARTS(SUBSTRING(@pSettlePeriod, 1, 4), SUBSTRING(@pSettlePeriod, 5, 2), '26'))
				AND DATEFROMPARTS(SUBSTRING(@pSettlePeriod, 1, 4), SUBSTRING(@pSettlePeriod, 5, 2), '25')
				AND (mcp.wCurrCode IN ('AUD', 'KRW')
				OR mcp.wToCurrCode IN ('AUD', 'KRW'))
				AND mcp.wCurrCode != mcp.wToCurrCode
			GROUP BY 
				mcp.wCurrCode, 
				mcp.wToCurrCode,
				mcp.wType
		)
		INSERT INTO @tempDailyRate ( wCurrCode, wToCurrCode, wFxRate, wFxRateDivide, wType )			
		select 
			cl.wCurrCode,
			cl.wToCurrCode, 
			mc.wFxRate,
			mc.wFxRateDivide,
			mc.wType
		from @sCurrList_MEC cl
		LEFT OUTER JOIN cteMthRate mc
			on cl.wCurrCode = mc.wCurrCode
			and cl.wToCurrCode = mc.wToCurrCode
		order by cl.wCurrCode

		INSERT INTO @sSettleCurrList ( wYearMth, wType, wCurrCode, wToCurrCode, wFxRate, wFxRateDivide, wFxRateDaily, wFxRateDivideDaily )
		select 		
			--CAST(@pSettlePeriod as varchar(6)) as wYearMth,
			@pSettlePeriod,
			'' AS wType,
			cl.wCurrCode,
			cl.wToCurrCode,
			isnull(mr.wFxRate, 1) as wFxRate,
			isnull(mr.wFxRateDivide, 1) as wFxRateDivide,
			isnull(dr.wFxRate, 1) as wFxRateDaily,
			isnull(dr.wFxRateDivide, 1) as wFxRateDivideDaily
		from @sCurrList_MEC cl
		inner join @tempMthRate mr
			on cl.wCurrCode = mr.wCurrCode
			and cl.wToCurrCode = mr.wToCurrCode
		inner join @tempDailyRate dr
			on cl.wCurrCode = dr.wCurrCode
			and cl.wToCurrCode = dr.wToCurrCode
		order by cl.wCurrCode
	END

	RETURN
END




GO
