SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetCurrList]
(
	/*
		Select * from dbo.fnGetCurrList('', '', '201307', '', 'mac01')
		Select * from dbo.fnGetCurrList('RMB', 'HKD', '201307', '', '')
		Select * from dbo.fnGetCurrList('AUD', 'HKD', '201307', '', 'aust01')		
	*/
	@pCurrCode varchar(3),
	@pToCurrCode varchar(3) = 'HKD',
    @pYearMth varchar(6),
	@pLineGrp nvarchar(10),
	@pLocationGrp varchar(15) = ''			-- no use now
)
RETURNS
@sRateList Table
	(
		wCurr varchar(3),
		wCName nvarchar(20),
		wEName varchar(20),
		wFxRate NUMERIC(12,6) default 0,
		wFxRateDivide  NUMERIC(12,6) default 0,
		wToCurr varchar(3)
	)
AS
BEGIN
	Declare @sYearMth varchar(6)
	if @pYearMth = '' begin
		SET @sYearMth = convert(varchar(6), getdate(), 112);
	end	
	else begin
		SET @sYearMth = @pYearMth
	end
    --------------------------------------------------------------------------------------	
	IF (@pCurrCode !='' And @pCurrCode = @pToCurrCode) BEGIN
		-- @pCurrCode = @pToCurrCode
		Insert into @sRateList
			Select top 1 c.wCurrCode, c.wCName, c.wEName, 
				1 as wFxRate, 1 as wFxRateDivide, c.wCurrCode
			From mCurrency c Where wCurrCode = @pCurrCode 
	END
	ELSE BEGIN
		-- if mCurrencyPeriod - wYearMth='', it is default value of currency
		;With TmpCurrPeriod as
		(Select wCurrCode, wToCurrCode, Max(wYearMth) as wYearMth
			From mCurrencyPeriod 
			Where wYearMth <=@sYearMth AND wType != 'DATE' Group by wCurrCode, wToCurrCode
		)
		,TmpCurrPeriodSet as 
			(Select cs.wCurrCode, cs.wFxRate, cs.wFxRateDivide, cs.wToCurrCode
				From mCurrencyPeriod cs
				inner join TmpCurrPeriod cp on cp.wCurrCode=cs.wCurrCode And cp.wToCurrCode=cs.wToCurrCode And cp.wYearMth=cs.wYearMth AND cs.wType != 'DATE'
		)
		Insert into @sRateList
			Select c.wCurrCode, c.wCName, c.wEName, 
				isnull(cp.wFxRate, convert(numeric(12,6),0)) as wFxRate, 
				isnull(cp.wFxRateDivide, convert(numeric(12,6),0)) as wFxRateDivide,
				cp.wToCurrCode
			From mCurrency c	
				Left Join TmpCurrPeriodSet cp on cp.wCurrCode=c.wCurrCode
			Where (@pCurrCode ='' or c.wCurrCode=@pCurrCode)
					And (@pToCurrCode ='' or cp.wToCurrCode=@pToCurrCode)
	END
	RETURN;
END

GO
GRANT SELECT ON  [dbo].[fnGetCurrList] TO [acssupport]
GO
