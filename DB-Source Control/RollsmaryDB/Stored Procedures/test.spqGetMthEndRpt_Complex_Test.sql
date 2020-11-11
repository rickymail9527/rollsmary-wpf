SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--select * from mAgent where wAgentCode_old='gg68'

CREATE PROCEDURE [test].[spqGetMthEndRpt_Complex_Test]
(	
	/*	
		exec dbo.spqGetMthEndRpt_Complex '201509', '1000010378','', 'Y'	
		exec test.spqGetMthEndRpt_Complex_Test '201509', '1000010378','', 'Y'	
				
	*/
	@pYearMth varchar(6),
	@pAgentCodeIn varchar(14),
	@pLineGrp nvarchar(10),	
	@pTryRunMode VARCHAR(1)= 'N'
)
AS
BEGIN
	SET NOCOUNT ON
	declare @sSettleTranNo varchar(14)
	/*
	-- edmx
	Select 
			cast(0 as bigint) as RowID,	
			cast('' as varchar(14)) as wAgentCodeIn,
			cast('' as nvarchar(18)) as wShareGrp,
			cast('' as nvarchar(20)) as wAgentCode,
			cast('' as nvarchar(30)) as wAgentCName,
			cast('' as varchar(14)) as wSettleTranNo,
			cast('' as varchar(10)) as wSortID,
			cast('' as varchar(20)) as wType,
			cast('' as varchar(15)) as wLocationGrp,
			cast('' as nvarchar(50)) as wLocationGrpName,
			cast(0 as numeric(22,4)) as wHKD,
			cast(0 as numeric(22,4)) as wHKD_NonShare,
			cast(0 as numeric(22,4)) as wCNY,
			cast(0 as numeric(22,4)) as wPHP,
			cast(0 as numeric(22,4)) as wAUD,
			cast(0 as numeric(22,4)) as wKRW

	return
	*/
	CREATE TABLE #TmpResultSet
		(		
			wSettleTranNo	varchar(14),
			wSortID			varchar(10),
			wType			varchar(20),
			wAgentCodeIn	varchar(14),
			wLocationGrp	varchar(15),
			wCurrCode	 	varchar(3),
			wRolling		numeric(22,4) default(0),
			wComm			numeric(18,4) default(0),
			wSharePoint		numeric(18,4) default(0),
			wNonSharePoint	numeric(18,4) default(0)						
		)
	CREATE TABLE #sTranDtlSum
		(		
			RowID			bigint,
			wLocationGrp	varchar(15),
			wSettleTranNo	varchar(14),
			wAgentCodeIn	varchar(14),
			wTranType		varchar(10),
			wSettleCompNo	int,
			wCurrCode		varchar(3),
			wRolling		numeric(22,4),
			wComm			numeric(18,4),
			wRemark			nvarchar(100),
			wPoint			numeric(18,4)			
		)
	CREATE TABLE #sRtnList
		(	RowID				bigint IDENTITY(1,1) NOT NULL,	
			wAgentCodeIn		varchar(14),
			wShareGrp			nvarchar(18),
			wAgentCode			nvarchar(20),
			wAgentCName         nvarchar(30),
			wSettleTranNo		varchar(14),
			wSortID				varchar(10),
			wType				varchar(20),			
			wLocationGrp		varchar(15),
			wLocationGrpName	nvarchar(50) default(''),			
			wHKD				numeric(22,4) default(0),
			wHKD_NonShare		numeric(22,4) default(0),
			wCNY				numeric(22,4) default(0),
			wPHP				numeric(22,4) default(0),
			wAUD				numeric(22,4) default(0),
			wKRW				numeric(22,4) default(0)
		)
	CREATE TABLE #sSettleTranNoLst
		(		
			wSettleTranNo	varchar(14)
		)

	DECLARE @sLineGrpLst TABLE
    (
        wLineGrp nvarchar(10)
    );

	Declare @sInclude smallint

	IF (@pLineGrp = '')
	BEGIN
		SET @sInclude = 0;
		INSERT INTO @sLineGrpLst
			Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @pYearMth, '') Where wLineGrp != '';
	END
	ELSE
	BEGIN
		SET @sInclude = 1;
		INSERT INTO @sLineGrpLst SELECT @pLineGrp
	END	

	if @pTryRunMode ='Y'
	begin
		;with cteRollDtl as 
			(
			SELECT  e.wAgentCodeIn, m.wLocationGrp,
					e.wCurrCode, sum(wC_Roll+wS_Roll+wI_Roll+wCI_Roll) as wRolling,
					sum(wC_Comm+wS_Comm+wI_Comm+wCI_Comm) as wComm,
					max(wSettleTranNO) as wSettleTranNo
			FROM eSettleTranDtl_TryRun e with (nolock)
			inner join mAgent a with (nolock) on a.wAgentCodeIn =e.wAgentCodeIn
			INNER JOIN mCompany m with (nolock) on m.wCompNo=e.wSettleCompNo
			Left Join @sLineGrpLst g on g.wLineGrp In (a.wLineGrp, a.wViewGrp)
			where wTranType ='D' and e.wAgentCodeIn=wDnAgentCodeIn 
				and e.wAgentCodeIn =@pAgentCodeIn 
				and wYearMth =@pYearMth 
				And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
						And e.wSettleLineGrp = @pLineGrp
			group by e.wAgentCodeIn, m.wLocationGrp, e.wCurrCode

		  )
		  insert into #TmpResultSet(
								wSettleTranNo,
								wSortID,
								wType,	
								wAgentCodeIn, 
								wLocationGrp, 
								wCurrCode, 
								wRolling, wComm)
			Select	wSettleTranNo,	
					'10' ,
					'Roll' as wType,	
					wAgentCodeIn, 
					wLocationGrp, 
					wCurrCode, 
					wRolling, 0				
			from cteRollDtl 
			union
			Select	wSettleTranNo,	
					'20' ,
					'CommDtl' as wType,	
					wAgentCodeIn, 
					wLocationGrp, 
					wCurrCode, 
					0 as wRolling,
					wComm			
			from cteRollDtl 
	end
	else
	begin
		;with cteRollDtl as 
		(
		SELECT  e.wAgentCodeIn, m.wLocationGrp,
				e.wCurrCode, sum(wC_Roll+wS_Roll+wI_Roll+wCI_Roll) as wRolling,
				sum(wC_Comm+wS_Comm+wI_Comm+wCI_Comm) as wComm,
				max(wSettleTranNO) as wSettleTranNo
		FROM eSettleTranDtl e with (nolock)
		inner join mAgent a with (nolock) on a.wAgentCodeIn =e.wAgentCodeIn 		
		INNER JOIN mCompany m with (nolock) on m.wCompNo=e.wSettleCompNo
		Left Join @sLineGrpLst g on g.wLineGrp In (a.wLineGrp, a.wViewGrp)
		where wTranType ='D' and e.wAgentCodeIn=wDnAgentCodeIn 
			and e.wAgentCodeIn =@pAgentCodeIn 
			and wYearMth =@pYearMth 
			And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
					And e.wSettleLineGrp = @pLineGrp
		group by e.wAgentCodeIn, m.wLocationGrp, e.wCurrCode

	  )
	  insert into #TmpResultSet(
							wSettleTranNo,
							wSortID,
							wType,	
							wAgentCodeIn, 
							wLocationGrp, 
							wCurrCode, 
							wRolling, wComm)
		Select	wSettleTranNo,	
				'10' ,
				'Roll' as wType,	
				wAgentCodeIn, 
				wLocationGrp, 
				wCurrCode, 
				wRolling, 0				
		from cteRollDtl 
		union
		Select	wSettleTranNo,	
				'20' ,
				'CommDtl' as wType,	
				wAgentCodeIn, 
				wLocationGrp, 
				wCurrCode, 
				0 as wRolling,
				wComm			
		from cteRollDtl 
	end

	-- Handle for Agent is NO Rolling / Commission
	if (ISNULL((Select count(*) from #TmpResultSet ),0)=0)
	begin
		 insert into #TmpResultSet(
							wSettleTranNo,
							wSortID,
							wType,	
							wAgentCodeIn, 
							wLocationGrp, 
							wCurrCode, 
							wRolling, wComm)
		Select	'',	'10','Roll', @pAgentCodeIn, 'mac01', 'HKD', 0, 0
		union
		Select	'',	'20','CommDtl', @pAgentCodeIn, '', 'HKD', 0, 0

	end
	if @pTryRunMode ='Y'
	begin
		insert into #sSettleTranNoLst (wSettleTranNo)
			Select e.wSettleTranNo
			FROM eSettleTran_TryRun e with (nolock)
			inner join mAgent a with (nolock) on a.wAgentCodeIn =e.wAgentCodeIn 		
			Left Join @sLineGrpLst g on g.wLineGrp In (a.wLineGrp, a.wViewGrp)
			where e.wAgentCodeIn =@pAgentCodeIn 
				and wYearMth =@pYearMth 
				And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
						And e.wSettleLineGrp = @pLineGrp		
			group by wSettleTranNo 
	end
	else
	begin
		insert into #sSettleTranNoLst (wSettleTranNo)
			Select e.wSettleTranNo
			FROM eSettleTran e with (nolock)
			inner join mAgent a with (nolock) on a.wAgentCodeIn =e.wAgentCodeIn 		
			Left Join @sLineGrpLst g on g.wLineGrp In (a.wLineGrp, a.wViewGrp)
			where e.wAgentCodeIn =@pAgentCodeIn 
				and wYearMth =@pYearMth 
				And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
						And e.wSettleLineGrp = @pLineGrp		
			group by wSettleTranNo 
	end
	
	Select * from #sSettleTranNoLst
		
	Select Top 1 @sSettleTranNo =wSettleTranNo from #sSettleTranNoLst 
	
	/*  
	insert into #TmpResultSet (wSettleTranNo,	
							wSortID,
							wType,	
							wAgentCodeIn, 
							wLocationGrp, 
							wCurrCode, 
							wComm)
		select  @sSettleTranNo , '50', 'CommPaid' as wType, 
				@pAgentCodeIn, wLocationGrp , wCurrCode , sum(wComm)
		from #sTranDtlSum
		group by wAgentCodeIn, wLocationGrp , wCurrCode
	*/

	insert into #TmpResultSet (wSettleTranNo,	
							wSortID,
							wType,	
							wAgentCodeIn, 
							wLocationGrp, 
							wCurrCode, 
							wComm)
		Select max(wSettleTranNo), '15','RollTotal',
				@pAgentCodeIn, '', wCurrCode, sum(wRolling)
		from #TmpResultSet
		where wType='Roll'
		group by wCurrCode
		union
		Select max(wSettleTranNo), '21','CommTotal',
				@pAgentCodeIn, '', wCurrCode, sum(wComm)
		from #TmpResultSet
		where wType='CommDtl'
		group by wCurrCode
	

	-- Final Paid Commission
	declare @zSettleTranNo varchar(14)
	DECLARE cuList CURSOR local static read_only		
	FOR 
		SELECT wSettleTranNo FROM #sSettleTranNoLst
	OPEN cuList
	FETCH NEXT FROM cuList INTO @zSettleTranNo
	WHILE (@@FETCH_STATUS = 0)
	BEGIN
		insert into #sTranDtlSum (RowID, wLocationGrp, wSettleTranNo, wAgentCodeIn, 
									wTranType, wSettleCompNo, wCurrCode, wRolling,
									wComm, wRemark, wPoint)
			exec spqGetSettleTranDtlSum @pYearMth, @zSettleTranNo, @pAgentCodeIn , '','', @pTryRunMode, 'H_Paid'
		FETCH NEXT FROM cuList INTO  @zSettleTranNo
	END
	CLOSE cuList
	DEALLOCATE cuList


	insert into #TmpResultSet (wSettleTranNo,	
							wSortID,
							wType,	
							wAgentCodeIn, 
							wLocationGrp, 
							wCurrCode, 
							wComm)
    select @sSettleTranNo, '99', 'CommPaid', @pAgentCodeIn , '', wCurrCode, sum(wComm)
	from #sTranDtlSum 
	group by wCurrCode 

	-- 贈送積分
	insert into #TmpResultSet (wSettleTranNo,	
							wSortID,
							wType,	
							wAgentCodeIn, 
							wLocationGrp, 
							wSharePoint,
							wNonSharePoint)
	SELECT @sSettleTranNo, '30', 'Bonus', e.wAgentCodeIn, m.wLocationGrp, 
	sum((case when m.wDrinkGrp =0 then wPoints else 0 end)) as wShareGrp,
	sum((case when m.wDrinkGrp =1 then wPoints else 0 end)) as wNonShareGrp
	FROM eBonusPoints e with (nolock)
	inner join mAgent a with (nolock) on a.wAgentCodeIn =e.wAgentCodeIn
	inner join mCompany m with (nolock) on m.wCompNo =e.wCompNo
	Left Join @sLineGrpLst g on g.wLineGrp In (a.wLineGrp, a.wViewGrp)
	where wYearMth =@pYearMth 
			and e.wAgentCodeIn=@pAgentCodeIn
			And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))					
	group by e.wAgentCodeIn, m.wLocationGrp 

	--前累欠費,前累積分,本月積分,消費, 卡消費, 積分結餘, 超額消費
	if @pTryRunMode ='Y' 
	begin 
		;with cteTranDtl as 
		(SELECT wLocationGrp, sum((case when wDrinkGrp = 0 then wBFDrink else 0 end)) as wBFDrink_ShareGrp,
			sum((case when wDrinkGrp = 1 then wBFDrink else 0 end)) as wBFDrink_NonShareGrp,
			sum((case when wDrinkGrp = 0 then wBFExp else 0 end)) as wBFExp_ShareGrp,
			sum((case when wDrinkGrp = 1 then wBFExp else 0 end)) as wBFExp_NonShareGrp,
			sum((case when wDrinkGrp = 0 then wCurTotDrink else 0 end)) as wCurTotDrink_ShareGrp,
			sum((case when wDrinkGrp = 1 then wCurTotDrink else 0 end)) as wCurTotDrink_NonShareGrp,
			sum((case when wDrinkGrp = 0 then wCurTotExp else 0 end)) as wCurTotExp_ShareGrp,
			sum((case when wDrinkGrp = 1 then wCurTotExp else 0 end)) as wCurTotExp_NonShareGrp,
			sum((case when wDrinkGrp = 0 then wCurTotExp_Card else 0 end)) as wCurTotExp_Card_ShareGrp,
			sum((case when wDrinkGrp = 1 then wCurTotExp_Card else 0 end)) as wCurTotExp_Card_NonShareGrp,
			sum((case when wDrinkGrp = 0 then wDrinkRemain else 0 end)) as wDrinkRemain_ShareGrp,
			sum((case when wDrinkGrp = 1 then wDrinkRemain else 0 end)) as wDrinkRemain_NonShareGrp,
			sum((case when wDrinkGrp = 0 then wExpRemain else 0 end)) as wExpRemain_ShareGrp,
			sum((case when wDrinkGrp = 1 then wExpRemain else 0 end)) as wExpRemain_NonShareGrp
		FROM eSettleTranDtl_TryRun e with (nolock) 
		inner join mAgent a with (nolock) on a.wAgentCodeIn =e.wAgentCodeIn
		Left Join @sLineGrpLst g on g.wLineGrp In (a.wLineGrp, a.wViewGrp)
		where wTranType ='H' 
			and  e.wAgentCodeIn =@pAgentCodeIn and wSettleTranNo in (Select wSettleTranNo from #sSettleTranNoLst)
			And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
					And e.wSettleLineGrp = @pLineGrp 
		group by wLocationGrp )
		insert into #TmpResultSet (wSettleTranNo,	
								wSortID,
								wType,	
								wAgentCodeIn, 
								wLocationGrp, 
								wSharePoint,
								wNonSharePoint)
		Select @sSettleTranNo,'31' as wSortID, 'BFDrink' as wType, @pAgentCodeIn, wlocationGrp,
			sum((case when wBFDrink_ShareGrp<>0 then wBFDrink_ShareGrp else 0 end)) as wShareGrp,
			sum((case when wBFDrink_NonShareGrp<>0 then wBFDrink_NonShareGrp else 0 end)) as wNonShareGrp
		from cteTranDtl 
		where (wBFDrink_ShareGrp<>0 or wBFDrink_NonShareGrp<>0)
		group by wLocationGrp 		
		union
		Select @sSettleTranNo, '32' as wSortID, 'BFExp' as wType, @pAgentCodeIn, wlocationGrp,
			sum((case when wBFExp_ShareGrp<>0 then wBFExp_ShareGrp else 0 end)) as wShareGrp,
			sum((case when wBFExp_NonShareGrp<>0 then wBFExp_NonShareGrp else 0 end)) as wNonShareGrp
		from cteTranDtl 
		where (wBFExp_ShareGrp<>0 or wBFExp_NonShareGrp<>0)
		group by wLocationGrp
		union
		Select @sSettleTranNo, '33' as wSortID, 'CurTotDrink' as wType, @pAgentCodeIn, wlocationGrp,
			sum((case when wCurTotDrink_ShareGrp<>0 then wCurTotDrink_ShareGrp else 0 end)) as wShareGrp,
			sum((case when wCurTotDrink_NonShareGrp<>0 then wCurTotDrink_NonShareGrp else 0 end)) as wNonShareGrp
		from cteTranDtl 
		where (wCurTotDrink_ShareGrp<>0 or wCurTotDrink_NonShareGrp<>0)
		group by wLocationGrp
		union
		Select @sSettleTranNo, '34' as wSortID, 'CurTotExp' as wType, @pAgentCodeIn, wlocationGrp,
			sum((case when wCurTotExp_ShareGrp<>0 then wCurTotExp_ShareGrp else 0 end)) as wShareGrp,
			sum((case when wCurTotExp_NonShareGrp<>0 then wCurTotExp_NonShareGrp else 0 end)) as wNonShareGrp
		from cteTranDtl 
		where (wCurTotExp_ShareGrp<>0 or wCurTotExp_NonShareGrp<>0)
		group by wLocationGrp		
		union
		Select @sSettleTranNo, '35' as wSortID, 'CurTotExp_Card' as wType, @pAgentCodeIn, wlocationGrp,
			sum((case when wCurTotExp_Card_ShareGrp<>0 then wCurTotExp_Card_ShareGrp else 0 end)) as wShareGrp,
			sum((case when wCurTotExp_Card_NonShareGrp<>0 then wCurTotExp_Card_NonShareGrp else 0 end)) as wNonShareGrp
		from cteTranDtl 
		where (wCurTotExp_Card_ShareGrp<>0 or wCurTotExp_Card_NonShareGrp<>0)
		group by wLocationGrp	
		union
		Select @sSettleTranNo, '36' as wSortID, 'DrinkRemain' as wType, @pAgentCodeIn, wlocationGrp,
			sum((case when wDrinkRemain_ShareGrp<>0 then wDrinkRemain_ShareGrp else 0 end)) as wShareGrp,
			sum((case when wDrinkRemain_NonShareGrp<>0 then wDrinkRemain_NonShareGrp else 0 end)) as wNonShareGrp
		from cteTranDtl 
		where (wDrinkRemain_ShareGrp<>0 or wDrinkRemain_NonShareGrp<>0)
		group by wLocationGrp
		union
		Select @sSettleTranNo, '37' as wSortID, 'ExpRemain' as wType, @pAgentCodeIn, wlocationGrp,
			sum((case when wExpRemain_ShareGrp<>0 then wExpRemain_ShareGrp else 0 end)) as wShareGrp,
			sum((case when wExpRemain_NonShareGrp<>0 then wExpRemain_NonShareGrp else 0 end)) as wNonShareGrp
		from cteTranDtl 
		where (wExpRemain_ShareGrp<>0 or wExpRemain_NonShareGrp<>0)
		group by wLocationGrp
	
		--調配積分, 調配佣金
		insert into #TmpResultSet (wSettleTranNo,	
								wSortID,
								wType,	
								wAgentCodeIn, 
								wLocationGrp, 
								wComm,
								wSharePoint)
		select @sSettleTranNo, '38' as wSortID, 'HPoint' as wType, @pAgentCodeIn, wLocationGrp,
				sum(wComm), 0 
		from eSettleTranDtlSum_TryRun e with (nolock) 
		inner join mCompany m with (nolock) on m.wCompNo=e.wSettleCompNo
		where  wSettleTranNo in (Select wSettleTranNo from #sSettleTranNoLst)
			    and wAgentCodeIn=@pAgentCodeIn 
				and wTrantype in ('H_ExpPoint', 'H_ImpPoint')
		group by wLocationGrp
		union
		select @sSettleTranNo, '39' as wSortID, 'HComm' as wType, @pAgentCodeIn, wLocationGrp,
				0 as wComm,
				sum(e.wPoint) as wSharePoint
		from eSettleTranDtlSum_TryRun e with (nolock) 
		inner join mCompany m with (nolock) on m.wCompNo=e.wSettleCompNo
		where  wSettleTranNo in (Select wSettleTranNo from #sSettleTranNoLst)
			    and wAgentCodeIn=@pAgentCodeIn 
				and wTrantype in ('H_ExpComm', 'H_ImpComm')
		group by wLocationGrp
	
		-- 本月已扣M息
		-- 前欠M息
		insert into #TmpResultSet (wSettleTranNo,	
								wSortID,
								wType,	
								wAgentCodeIn, 
								wLocationGrp, 
								wComm)
		Select @sSettleTranNo, '45' as wSortID, 'Penalty' as wType, @pAgentCodeIn, wLocationGrp,			
				sum(e.wPenalty) as wComm
		from eSettleTran_TryRun e with (nolock) 
		where  wSettleTranNo in (Select wSettleTranNo from #sSettleTranNoLst)
				 and wAgentCodeIn=@pAgentCodeIn 
		group by wLocationGrp 
		union
		Select @sSettleTranNo, '46' as wSortID, 'PenaltyDeduct' as wType, @pAgentCodeIn, wLocationGrp,			
				sum(e.wPenaltyDeduct) as wComm
		from eSettleTran e with (nolock) 
		where  wSettleTranNo in (Select wSettleTranNo from #sSettleTranNoLst) and wAgentCodeIn=@pAgentCodeIn 
		group by wLocationGrp
	end
	else
	begin
		;with cteTranDtl as 
		(SELECT wLocationGrp, sum((case when wDrinkGrp = 0 then wBFDrink else 0 end)) as wBFDrink_ShareGrp,
			sum((case when wDrinkGrp = 1 then wBFDrink else 0 end)) as wBFDrink_NonShareGrp,
			sum((case when wDrinkGrp = 0 then wBFExp else 0 end)) as wBFExp_ShareGrp,
			sum((case when wDrinkGrp = 1 then wBFExp else 0 end)) as wBFExp_NonShareGrp,
			sum((case when wDrinkGrp = 0 then wCurTotDrink else 0 end)) as wCurTotDrink_ShareGrp,
			sum((case when wDrinkGrp = 1 then wCurTotDrink else 0 end)) as wCurTotDrink_NonShareGrp,
			sum((case when wDrinkGrp = 0 then wCurTotExp else 0 end)) as wCurTotExp_ShareGrp,
			sum((case when wDrinkGrp = 1 then wCurTotExp else 0 end)) as wCurTotExp_NonShareGrp,
			sum((case when wDrinkGrp = 0 then wCurTotExp_Card else 0 end)) as wCurTotExp_Card_ShareGrp,
			sum((case when wDrinkGrp = 1 then wCurTotExp_Card else 0 end)) as wCurTotExp_Card_NonShareGrp,
			sum((case when wDrinkGrp = 0 then wDrinkRemain else 0 end)) as wDrinkRemain_ShareGrp,
			sum((case when wDrinkGrp = 1 then wDrinkRemain else 0 end)) as wDrinkRemain_NonShareGrp,
			sum((case when wDrinkGrp = 0 then wExpRemain else 0 end)) as wExpRemain_ShareGrp,
			sum((case when wDrinkGrp = 1 then wExpRemain else 0 end)) as wExpRemain_NonShareGrp
		FROM eSettleTranDtl e with (nolock)
		inner join mAgent a with (nolock) on a.wAgentCodeIn =e.wAgentCodeIn
		Left Join @sLineGrpLst g on g.wLineGrp In (a.wLineGrp, a.wViewGrp) 
		where wTranType ='H' 
			and  e.wAgentCodeIn =@pAgentCodeIn and wSettleTranNo in (Select wSettleTranNo from #sSettleTranNoLst)
			And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
					And e.wSettleLineGrp = @pLineGrp  
		group by wLocationGrp )
		insert into #TmpResultSet (wSettleTranNo,	
								wSortID,
								wType,	
								wAgentCodeIn, 
								wLocationGrp, 
								wSharePoint,
								wNonSharePoint)
		Select @sSettleTranNo,'31' as wSortID, 'BFDrink' as wType, @pAgentCodeIn, wlocationGrp,
			sum((case when wBFDrink_ShareGrp<>0 then wBFDrink_ShareGrp else 0 end)) as wShareGrp,
			sum((case when wBFDrink_NonShareGrp<>0 then wBFDrink_NonShareGrp else 0 end)) as wNonShareGrp
		from cteTranDtl 
		where (wBFDrink_ShareGrp<>0 or wBFDrink_NonShareGrp<>0)
		group by wLocationGrp 		
		union
		Select @sSettleTranNo, '32' as wSortID, 'BFExp' as wType, @pAgentCodeIn, wlocationGrp,
			sum((case when wBFExp_ShareGrp<>0 then wBFExp_ShareGrp else 0 end)) as wShareGrp,
			sum((case when wBFExp_NonShareGrp<>0 then wBFExp_NonShareGrp else 0 end)) as wNonShareGrp
		from cteTranDtl 
		where (wBFExp_ShareGrp<>0 or wBFExp_NonShareGrp<>0)
		group by wLocationGrp
		union
		Select @sSettleTranNo, '33' as wSortID, 'CurTotDrink' as wType, @pAgentCodeIn, wlocationGrp,
			sum((case when wCurTotDrink_ShareGrp<>0 then wCurTotDrink_ShareGrp else 0 end)) as wShareGrp,
			sum((case when wCurTotDrink_NonShareGrp<>0 then wCurTotDrink_NonShareGrp else 0 end)) as wNonShareGrp
		from cteTranDtl 
		where (wCurTotDrink_ShareGrp<>0 or wCurTotDrink_NonShareGrp<>0)
		group by wLocationGrp
		union
		Select @sSettleTranNo, '34' as wSortID, 'CurTotExp' as wType, @pAgentCodeIn, wlocationGrp,
			sum((case when wCurTotExp_ShareGrp<>0 then wCurTotExp_ShareGrp else 0 end)) as wShareGrp,
			sum((case when wCurTotExp_NonShareGrp<>0 then wCurTotExp_NonShareGrp else 0 end)) as wNonShareGrp
		from cteTranDtl 
		where (wCurTotExp_ShareGrp<>0 or wCurTotExp_NonShareGrp<>0)
		group by wLocationGrp		
		union
		Select @sSettleTranNo, '35' as wSortID, 'CurTotExp_Card' as wType, @pAgentCodeIn, wlocationGrp,
			sum((case when wCurTotExp_Card_ShareGrp<>0 then wCurTotExp_Card_ShareGrp else 0 end)) as wShareGrp,
			sum((case when wCurTotExp_Card_NonShareGrp<>0 then wCurTotExp_Card_NonShareGrp else 0 end)) as wNonShareGrp
		from cteTranDtl 
		where (wCurTotExp_Card_ShareGrp<>0 or wCurTotExp_Card_NonShareGrp<>0)
		group by wLocationGrp	
		union
		Select @sSettleTranNo, '36' as wSortID, 'DrinkRemain' as wType, @pAgentCodeIn, wlocationGrp,
			sum((case when wDrinkRemain_ShareGrp<>0 then wDrinkRemain_ShareGrp else 0 end)) as wShareGrp,
			sum((case when wDrinkRemain_NonShareGrp<>0 then wDrinkRemain_NonShareGrp else 0 end)) as wNonShareGrp
		from cteTranDtl 
		where (wDrinkRemain_ShareGrp<>0 or wDrinkRemain_NonShareGrp<>0)
		group by wLocationGrp
		union
		Select @sSettleTranNo, '37' as wSortID, 'ExpRemain' as wType, @pAgentCodeIn, wlocationGrp,
			sum((case when wExpRemain_ShareGrp<>0 then wExpRemain_ShareGrp else 0 end)) as wShareGrp,
			sum((case when wExpRemain_NonShareGrp<>0 then wExpRemain_NonShareGrp else 0 end)) as wNonShareGrp
		from cteTranDtl 
		where (wExpRemain_ShareGrp<>0 or wExpRemain_NonShareGrp<>0)
		group by wLocationGrp
	
		--調配積分, 調配佣金
		insert into #TmpResultSet (wSettleTranNo,	
								wSortID,
								wType,	
								wAgentCodeIn, 
								wLocationGrp, 
								wComm,
								wSharePoint)
		select @sSettleTranNo, '38' as wSortID, 'HPoint' as wType, @pAgentCodeIn, wLocationGrp,
				sum(wComm), 0 
		from eSettleTranDtlSum e with (nolock) 
		inner join mCompany m with (nolock) on m.wCompNo=e.wSettleCompNo
		where  wSettleTranNo in (Select wSettleTranNo from #sSettleTranNoLst)
				 and wAgentCodeIn=@pAgentCodeIn 
				 and wTrantype in ('H_ExpPoint', 'H_ImpPoint')
		group by wLocationGrp
		union
		select @sSettleTranNo, '39' as wSortID, 'HComm' as wType, @pAgentCodeIn, wLocationGrp,
				0 as wComm,
				sum(e.wPoint) as wSharePoint
		from eSettleTranDtlSum e with (nolock) 
		inner join mCompany m with (nolock) on m.wCompNo=e.wSettleCompNo
		where  wSettleTranNo in (Select wSettleTranNo from #sSettleTranNoLst)
				 and wAgentCodeIn=@pAgentCodeIn 
				 and wTrantype in ('H_ExpComm', 'H_ImpComm')
		group by wLocationGrp
	
		-- 本月已扣M息
		-- 前欠M息
		insert into #TmpResultSet (wSettleTranNo,	
								wSortID,
								wType,	
								wAgentCodeIn, 
								wLocationGrp, 
								wComm)
		Select @sSettleTranNo, '45' as wSortID, 'Penalty' as wType, @pAgentCodeIn, wLocationGrp,			
				sum(e.wPenalty) as wComm
		from eSettleTran e with (nolock) 
		where  wSettleTranNo in (Select wSettleTranNo from #sSettleTranNoLst)
				 and wAgentCodeIn=@pAgentCodeIn 
		group by wLocationGrp 
		union
		Select @sSettleTranNo, '46' as wSortID, 'PenaltyDeduct' as wType, @pAgentCodeIn, wLocationGrp,			
				sum(e.wPenaltyDeduct) as wComm
		from eSettleTran e with (nolock) 
		where  wSettleTranNo in (Select wSettleTranNo from #sSettleTranNoLst) and wAgentCodeIn=@pAgentCodeIn 
		group by wLocationGrp
	end
	-- move Ca Ca Yan to Manila
	update e set wLocationGrp ='philip02'
	from #TmpResultSet e 
	where wLocationGrp ='philip01'
		 			
	-- Result  
	--Select * from #TmpResultSet order by wSortID 

	insert into #sRtnList (wAgentCodeIn, wSettleTranNo, wSortID, wType, wLocationGrp, 
							wHKD , wHKD_NonShare, wCNY, wPHP, wAUD , wKRW)
	select wAgentCodeIn, max(wSettleTranNo), wSortID, wType, wLocationGrp,
		  sum(case when wType='Roll' and wCurrCode='HKD' then wRolling else 
						(case when wType='CommDtl' and wCurrCode='HKD' then wComm else 0 end) end) as wHKD,
						0 as wHKD_NonShare,
		  sum(case when wType='Roll' and wCurrCode='CNY' then wRolling else 
						(case when wType='CommDtl' and wCurrCode='CNY' then wComm else 0 end) end) as wCNY,
		  sum(case when wType='Roll' and wCurrCode='PHP' then wRolling else 
						(case when wType='CommDtl' and wCurrCode='PHP' then wComm else 0 end) end) as wPHP,
		  sum(case when wType='Roll' and wCurrCode='AUD' then wRolling else 
						(case when wType='CommDtl' and wCurrCode='AUD' then wComm else 0 end) end) as wAUD,
		  sum(case when wType='Roll' and wCurrCode='KRW' then wRolling else 
						(case when wType='CommDtl' and wCurrCode='KRW' then wComm else 0 end) end) as wKRW
	from #TmpResultSet 
	where wType in ('Roll','CommDtl')
	group by wAgentCodeIn, wSortID, wType, wLocationGrp 
	union
	select wAgentCodeIn, max(wSettleTranNo), wSortID, wType, '' as wLocationGrp,
		  sum((case when wCurrCode='HKD' then wComm else 0 end)) as wHKD,
		  0 as wHKD_NonShare,
		  sum((case when wCurrCode='CNY' then wComm else 0 end)) as wCNY,
		  sum((case when wCurrCode='PHP' then wComm else 0 end)) as wPHP,
		  sum((case when wCurrCode='AUD' then wComm else 0 end)) as wAUD,
		  sum((case when wCurrCode='KRW' then wComm else 0 end)) as wKRW
	from #TmpResultSet 
	where wType ='RollTotal'
	group by wAgentCodeIn, wSortID, wType
	union
	select wAgentCodeIn, max(wSettleTranNo), wSortID, wType, '' as wLocationGrp,
		  sum((case when wCurrCode='HKD' then wComm else 0 end)) as wHKD,
		  0 as wHKD_NonShare,
		  sum((case when wCurrCode='CNY' then wComm else 0 end)) as wCNY,
		  sum((case when wCurrCode='PHP' then wComm else 0 end)) as wPHP,
		  sum((case when wCurrCode='AUD' then wComm else 0 end)) as wAUD,
		  sum((case when wCurrCode='KRW' then wComm else 0 end)) as wKRW
	from #TmpResultSet 
	where wType ='CommTotal'
	group by wAgentCodeIn, wSortID, wType
	union
	select wAgentCodeIn, max(wSettleTranNo), wSortID, wType, '' as wLocationGrp,
		  sum((case when wLocationGrp ='mac01' then wSharePoint else 0 end)) as wHKD,
		  sum((case when wLocationGrp ='mac01' then wNonSharePoint else 0 end)) as wHKD_NonShare,
		  0 as wCNY,
		  sum((case when wLocationGrp in ('philip01', 'philip02') then wSharePoint else 0 end)) as wPHP,
		  sum((case when wLocationGrp in ('aust01') then wSharePoint else 0 end)) as wAUD,
		  sum((case when wLocationGrp in ('kor01') then wSharePoint else 0 end)) as wKRW
	from #TmpResultSet 
	where wType in ('Bonus', 'BFDrink', 'CurTotDrink', 'CurTotExp', 
					'CurTotExp_Card','DrinkRemain', 'ExpRemain', 'Penalty','PenaltyDeduct',
					'HPoint', 'HComm')
	group by wAgentCodeIn, wSortID, wType
	union
	select wAgentCodeIn, max(wSettleTranNo), wSortID, wType, '' as wLocationGrp,
		  sum((case when wCurrCode='HKD' then wComm else 0 end)) as wHKD,
		  0 as wHKD_NonShare,
		  sum((case when wCurrCode='CNY' then wComm else 0 end)) as wCNY,
		  sum((case when wCurrCode='PHP' then wComm else 0 end)) as wPHP,
		  sum((case when wCurrCode='AUD' then wComm else 0 end)) as wAUD,
		  sum((case when wCurrCode='KRW' then wComm else 0 end)) as wKRW
	from #TmpResultSet 
	where wType ='CommPaid'
	group by wAgentCodeIn, wSortID, wType

	insert into #sRtnList (wAgentCodeIn, wSettleTranNo, wSortID, wType, wLocationGrp, 
							wHKD , wHKD_NonShare, wCNY, wPHP, wAUD , wKRW)
	select wAgentCodeIn, max(wSettleTranNo), '39' as wSortID, 'DrinkBal' as wType, '' as wLocationGrp,
		  sum(wHKD) as wHKD,
		  sum(wHKD_NonShare) as wHKD_NonShare,
		  sum(wCNY) as wCNY,
		  sum(wPHP) as wPHP,
		  sum(wAUD) as wAUD,
		  sum(wKRW) as wKRW
	from #sRtnList  
	where wType in ('DrinkRemain', 'HPoint')
	group by wAgentCodeIn
    
	update e set wLocationGrpName =isnull(m.wTitle, ''),
				wShareGrp =a.wShareGrp,
				wAgentCode =a.wAgentCode,
				wAgentCName =a.wCName 
	from #sRtnList e
	left join vwCountry m with (nolock) on m.wLocationGrp=e.wLocationGrp 
	inner join mAgent a with (nolock) on a.wAgentCodeIn =e.wAgentCodeIn 

	Select * from #sRtnList
	order by wSortID, wLocationGrp  

	IF OBJECT_ID('tempdb..#TmpResultSet') IS NOT NULL
		DROP TABLE #TmpResultSet
	IF OBJECT_ID('tempdb..#sTranDtlSum') IS NOT NULL
		DROP TABLE #sTranDtlSum
	IF OBJECT_ID('tempdb..#sRtnList') IS NOT NULL
		DROP TABLE #sRtnList 
	IF OBJECT_ID('tempdb..#sSettleTranNoLst') IS NOT NULL
		DROP TABLE #sSettleTranNoLst 
END
GO
