SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [apiGet].[TG_GetAgentBal]
(	
	/*
		Travel Global (TG):
		1.1   Get Agent Balance Summary (存卡概況)
	*/

	-- exec  [apiGet].[TG_GetAgentBal] '9000013335'
	
	@pAgentCodeIn	varchar(14)=''
)
AS
BEGIN
	SET NOCOUNT ON
	--FOR DBML
	/*
	declare  @sRtnLst as TABLE
	(   	
		wAgentCodeIn varchar(14),
		wCurrCode	varchar(3),
		wAmount		numeric(18,4) default(0),
		wStatus		varchar(10),
		wRemainTime	int	
    );
	select * from @sRtnLst
	return
	*/
	
	declare @sStatus varchar(10) 
	declare @sLastLockTime DateTime2(7)
	declare @sRemainTime int

	--Checking------------------------------------------------------------------------------------------------
		-- 連續輸入密碼 超過指定X 次, 會暫時停止交易/密碼核實
		-- Load config
		declare @sMaxPwdContinueFail int
		declare @sPwdContinueFailInTime int 	
		declare @sIsHoldTran varchar(1)
		SELECT  @sMaxPwdContinueFail = cast(wValue as int) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'SC_API_MAX_PWD_CONTINUE_FAIL'			--超過指定X 次
		SELECT  @sPwdContinueFailInTime = cast(wValue as int) FROM dbo.mSysTable mst WHERE mst.wItemCode = 'SC_API_PWD_CONTINUE_FAIL_IN_TIME'	--超過指定時間 y 分鐘 
			
	
		declare @sGetCurDateTime datetime2(7)= dbo.fnUTC8Now()
		
		declare @sLogTable AS table (
			RowID bigint,
			wStartDateTime datetime2(7)
		)
		insert into @sLogTable (RowID, wStartDateTime)		
			select Top (@sMaxPwdContinueFail)
				d.RowID,					
				d.wStartDateTime
			from 
				dbo.eApiAuthTranDtl d with (nolock)
			inner join 
				dbo.eApiAuthTran h with (nolock) on h.RowID=d.wRefRowID
			where 
				h.wStatus='O'
				and h.wAgentCodeIn=@pAgentCodeIn				
				and d.wProcessID in ('ACCOUNT_LOCK')  
				and DATEDIFF(SECOND,  d.wStartDateTime, @sGetCurDateTime) < @sPwdContinueFailInTime * 60
			order by 
				wStartDateTime desc
				
		if (exists (Select * from @sLogTable))
		begin
			set @sIsHoldTran='Y'							
		end
		set @sRemainTime=0

		if @sIsHoldTran='Y'
		begin
			Select Top 1 @sLastLockTime=max(wStartDateTime) from @sLogTable
			Set @sRemainTime = (@sPwdContinueFailInTime * 60) - DATEDIFF(SECOND, @sLastLockTime, @sGetCurDateTime)
			set @sStatus='T'
		end
		else
			set @sStatus='A'	

	-----------------------------------------------------------------

	;WITH cteDayRate AS (
		SELECT 
			wCurr AS wCurrCode
			,wToCurr AS wToCurrCode
			,wFxRate
		FROM 
			dbo.fnGetCurrListByDate('', 'HKD', dbo.fnUTC8Now())
	),
	cteAgentBalSum AS (
		SELECT 
			ab.wAgentCodeIn
			,ab.wCurrCode
			,SUM(ISNULL(ab.wStoreCashChip,0) - ISNULL(ab.wHoldChipAmt,0)) AS wBalAmount
		FROM 
			dbo.mAgentBal ab (nolock)
		WHERE
			(@pAgentCodeIn='' or ab.wAgentCodeIn= @pAgentCodeIn)
			AND ab.wCurrCode NOT IN ('KRW')
		GROUP BY 
			ab.wAgentCodeIn,ab.wCurrCode
	), 
	cteAgentBalSum_HKD AS (
		SELECT 
			ab.wAgentCodeIn
			, SUM(ab.wBalAmount * dr.wFxRate) AS wBalAmountHKD
		FROM 
			cteAgentBalSum ab 
		INNER JOIN 
			cteDayRate dr ON ab.wCurrCode = dr.wCurrCode
		GROUP BY 
			ab.wAgentCodeIn 
	),
	cteAgent as (
		Select 
			@pAgentCodeIn as wAgentCodeIn
	)
	Select 
		ag.wAgentCodeIn,
		cast('HKD' as varchar(3)) as wCurrCode,
		isnull(cast(wBalAmountHKD as numeric(18,4)),0) as wAmount,
		@sStatus as wStatus,
		@sRemainTime as wRemainTime
	from 
		cteAgent ag
	left join 
		cteAgentBalSum_HKD t on t.wAgentCodeIn=ag.wAgentCodeIn	
	
end
GO
