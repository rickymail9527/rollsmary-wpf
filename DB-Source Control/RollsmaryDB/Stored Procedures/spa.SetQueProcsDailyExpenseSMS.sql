SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetQueProcsDailyExpenseSMS]
	@pDate DATETIME,
	@pAgentCodeIn varchar(14),
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN

	DECLARE @vXML XML,
			@sYear AS VARCHAR(4),
			@sMonth AS VARCHAR(2),
			@sYearMth AS VARCHAR(6),
			@sSettleYearMth AS VARCHAR(6),
			@sDefaultMainCompNo INT,
			@sMthEndCount int

	if isdate(@pDate) = 0  begin
		set @pDate = GETDATE()-1;
	END
    
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(NULL, 'mac01')

	-- Get Month Period
	SELECT 
		@sYear = ms.wYear, 
		@sMonth = ms.wMonth,
		@sYearMth = ms.wYear + ms.wMonth
	FROM mSettlePeriod ms
	INNER JOIN mCompany c
		ON c.wCompNo = ms.wCompNo
		AND c.wStatus = 'A'
	INNER JOIN (
			select 
				max(cs.wDate) as wDate, cs.wCompNo , cs.wCageCodeIn
			from eCompShift cs
			INNER JOIN dbo.mCage mc
			ON cs.wCompNo = mc.wCompNo
			AND cs.wCageCodeIn = mc.wCageCodeIn
			AND mc.wCageCode = '001'
			where 
				cs.wComplete = 0
				and cs.wCompNo = @sDefaultMainCompNo 
			group by cs.wCompNo, cs.wCageCodeIn) cs
		on ms.wCompNo = cs.wCompNo
		AND ms.wCageCodeIn = cs.wCageCodeIn
	WHERE
		wStartDate <= CONVERT(DATE,cs.wDate)
		AND wEndDate >= CONVERT(DATE,cs.wDate)

	set @sSettleYearMth = case when CONVERT(int,@sMonth) -1 < 1 then CAST(CONVERT(int,@sYear) - 1 AS VARCHAR(4)) else @sYear end +
						  case when CONVERT(int,@sMonth) -1 < 1 then '12' else RIGHT('00'+CAST(CONVERT(int,@sMonth) -1 AS VARCHAR(2)),2)  end

	--- Check if month end exist
	Select @sMthEndCount=COUNT(*)
			From eSettleTran s 
		Where s.wYearMth = @sSettleYearMth And s.wSettleLineGrp=''

	if (@sMthEndCount > 0) begin
		set @sSettleYearMth = @sYearMth
	end

	SELECT @vXML=
		(SELECT 
				@pDate as pDate,
				@sSettleYearMth AS pSettleYearMth,
				@pAgentCodeIn as pAgentCodeIn
		FOR XML RAW('Record'), ROOT('DataSet'))


	--select @vXML
	EXEC [spa].[SetQueProcs] 'DAILYEXPSMS', @vXML,@pErrCode OUTPUT, @pErrMsg OUTPUT
	IF @pErrCode <> 0 RAISERROR (@pErrMsg, 16, 1);

END
GO
