SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetCurrList]
(
	/*
		exec spqGetCurrList '', '', '201308', ''
		exec spqGetCurrList '', 'HKD', '201301', ''
		exec spqGetCurrList '', 'RMB', '201308', ''
		exec spqGetCurrList 'RMB', 'HKD', '201307', ''
	*/
	@pCurrCode varchar(3),
	@pToCurrCode varchar(3) ='HKD',
    @pYearMth varchar(6),
	@pLineGrp nvarchar(10)
)
AS
BEGIN
	SET NOCOUNT ON;		
	Declare @sYearMth varchar(6)
	if @pYearMth = '' begin
		SET @sYearMth = convert(varchar(6), getdate(), 112);
	end	
	else begin
		set @sYearMth = @pYearMth;
	end
    --------------------------------------------------------------------------------------		
	IF (@pCurrCode !='' And @pCurrCode = @pToCurrCode) begin
		-- @pCurrCode = @pToCurrCode
		Select top 1 c.wCurrCode, c.wCName, c.wEName, 
				convert(numeric(18,4), 1) as wFxRate, convert(numeric(18,4), 1) as wFxRateDivide, c.wCurrCode
			From mCurrency c Where wCurrCode = @pCurrCode
	END
	ELSE BEGIN
		-- if mCurrencyPeriod - wYearMth='', it is default value of currency	
		;With TmpCurrPeriod as (
			Select wCurrCode, wToCurrCode, Max(wYearMth) as wYearMth
			From mCurrencyPeriod 
			Where wYearMth <=@sYearMth Group by wCurrCode, wToCurrCode
		)
		,TmpCurrPeriodSet as (
			Select cs.wCurrCode, cs.wFxRate, cs.wFxRateDivide, cs.wToCurrCode
			From mCurrencyPeriod cs
				inner join TmpCurrPeriod cp on cp.wCurrCode=cs.wCurrCode And cp.wToCurrCode=cs.wToCurrCode And cp.wYearMth=cs.wYearMth
		)
		Select c.wCurrCode, c.wCName, c.wEName, 
				isnull(cp.wFxRate, convert(numeric(18,4), 0)) as wFxRate, 
				isnull(cp.wFxRateDivide, convert(numeric(18,4), 0)) as wFxRateDivide,
				cp.wToCurrCode
			from mCurrency c	
			Left Join TmpCurrPeriodSet cp on cp.wCurrCode=c.wCurrCode
		Where (@pCurrCode ='' or c.wCurrCode=@pCurrCode)
				And (@pToCurrCode ='' or cp.wToCurrCode=@pToCurrCode)
	END
END




GO
