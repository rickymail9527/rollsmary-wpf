SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSettleTranDtlFxRate_Complex]
(
	/*
		exec spq.GetSettleTranDtlFxRate_Complex '5000010878', '201506', 'N'
	*/
	@pAgentCodeIn varchar(14),
	@pYearMth varchar(6),
	@pTryRunMode  VARCHAR(1)= 'N' --'Y' is use eSettleTranDtl_TryRun
)
AS
BEGIN
	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))

	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchSettleTran_TryRun VARCHAR(1),
				@sUseArchSettleTran VARCHAR(1);

		SET @sTable = 'eSettleTran_TryRun';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchSettleTran_TryRun OUTPUT;	--varchar(1)

		SET @sTable = 'eSettleTran';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchSettleTran OUTPUT;	--varchar(1)
	Create table #sSettleTranFxRateComplex
    (	
		wSeqNo int,
		wSettleTranNo varchar(14),
		wLocationGrp varchar(15),
		wTableType varchar(10),
		wYearMth varchar(6),
		wFrCurrCode varchar(3),
		wToCurrCode varchar(3),
		wFxRate numeric(12,6),
		wFrCurrCName nvarchar(20),
		wToCurrCName nvarchar(20),
		wLocationName nvarchar(20),
    );
    --------------------------------------------------------------------------------------	
	Create table #sSettleTranNoLst
	(
		wLocationGrp varchar(15),
		wSettleTranNo varchar(14)		
	)
	
	Create table #sSettlePointRateLst
	(
		wLocationGrp varchar(15),
		wSettleTranNo varchar(14),
		wGlobalPointFxRateToLocal numeric(12,6),
		wGlobalPointUse_InHKD_Real numeric(12,6),
		wLocationName nvarchar(20)
	)
	Create table #sRtnLst
	(
		RowID bigint IDENTITY(1,1) NOT NULL, 
		wType varchar(20),
		wSeqNo int,
		wTypeDesc nvarchar(30),
		wLocationNameLst nvarchar(100),		
		wFrCurrCName nvarchar(20),
		wToCurrCName nvarchar(20),
		wRate numeric(12,6)
		
	)
	-- dbml
	/*
	DECLARE @sRtnLst Table
	(
		RowID bigint IDENTITY(1,1) NOT NULL,
		wType varchar(20),
		wSeqNo int,
		wTypeDesc nvarchar(30),
		wLocationNameLst nvarchar(100),		
		wFrCurrCName nvarchar(20),
		wToCurrCName nvarchar(20),
		wRate numeric(12,6)
		
	)
	Select * from @sRtnLst
	return
	*/
	 
	if @pTryRunMode ='Y'
	BEGIN
		WITH cteAllSettleTran_TryRun AS (
			 SELECT wSettleTranNo, wAgentCodeIn, wCompNo, wYearMth FROM dbo.eSettleTran_TryRun AS esttr with (nolock)
			 UNION ALL
			 SELECT wSettleTranNo, wAgentCodeIn, wCompNo, wYearMth FROM arch.vwSettleTran_TryRun AS vsttr with (nolock) WHERE @sUseArchSettleTran_TryRun = 'Y'
		)
		insert into #sSettleTranNoLst (wLocationGrp, wSettleTranNo)
		  Select m.wLocationGrp, wSettleTranNo 
			from cteAllSettleTran_TryRun e 
			inner join mCompany m with (nolock) on m.wCompNo =e.wCompNo  
			where e.wAgentCodeIn =@pAgentCodeIn and e.wYearMth =@pYearMth 
			group by m.wLocationGrp, wSettleTranNo
	end
	else
	BEGIN
		WITH cteAllSettleTran AS (
			SELECT wSettleTranNo, wAgentCodeIn, wYearMth, wCompNo FROM dbo.eSettleTran AS est with (nolock)
			UNION ALL
			SELECT wSettleTranNo, wAgentCodeIn, wYearMth, wCompNo FROM arch.vwSettleTran AS vst with (nolock) WHERE @sUseArchSettleTran = 'Y'
		)
		insert into #sSettleTranNoLst (wLocationGrp, wSettleTranNo)
		  Select m.wLocationGrp, wSettleTranNo 
			from cteAllSettleTran e
			inner join mCompany m with (nolock) on m.wCompNo =e.wCompNo  
			where e.wAgentCodeIn =@pAgentCodeIn and e.wYearMth =@pYearMth 
			group by m.wLocationGrp, wSettleTranNo
	end
	DECLARE @sSettleTranNo varchar(14), @sLocationGrp varchar(15)
	DECLARE dk_cursor CURSOR FOR
		SELECT wLocationGrp, wSettleTranNo 
			From #sSettleTranNoLst				
	OPEN dk_cursor;
	FETCH NEXT FROM dk_cursor INTO @sLocationGrp, @sSettleTranNo
	WHILE @@FETCH_STATUS = 0
	BEGIN			
		-- Exchange Rate List
		insert into #sSettleTranFxRateComplex (wSeqNo, wSettleTranNo, wLocationGrp , wTableType, wYearMth, wFrCurrCode, wToCurrCode , wFxRate, wFrCurrCName, wToCurrCName)
			exec dbo.spqGetSettleTranDtlFxRate @pAgentCodeIn, @sLocationGrp, @sSettleTranNo, @pTryRunMode		
		-- Point Rate List
		if @pTryRunMode ='Y' 
		BEGIN
			WITH cteAllSettleTran_TryRun AS (
				SELECT wSettleTranNo, wAgentCodeIn, wGlobalPointFxRateToLocal, wGlobalPointUse_InForeignCurr FROM dbo.eSettleTran_TryRun AS esttr with (nolock)
				UNION ALL
				SELECT wSettleTranNo, wAgentCodeIn, wGlobalPointFxRateToLocal, wGlobalPointUse_InForeignCurr FROM arch.vwSettleTran_TryRun AS vsttr with (nolock)
		     )
			insert into #sSettlePointRateLst (wLocationGrp, wSettleTranNo, wGlobalPointFxRateToLocal, wGlobalPointUse_InHKD_Real)
			select @sLocationGrp , @sSettleTranNo,	wGlobalPointFxRateToLocal,
				round(e.wGlobalPointUse_InForeignCurr * e.wGlobalPointFxRateToLocal / 0.8, 0, 1) as	wGlobalPointUse_InHKD_Real 
			from  cteAllSettleTran_TryRun e
			where e.wAgentCodeIn = @pAgentCodeIn and e.wSettleTranNo =@sSettleTranNo 
		end
		else
		BEGIN
			WITH cteAllSettleTran AS (
			    SELECT wGlobalPointFxRateToLocal, wAgentCodeIn, wSettleTranNo, wStatus, wGlobalPointUse_InForeignCurr FROM dbo.eSettleTran AS est with (nolock) 
			    UNION ALL
			    SELECT wGlobalPointFxRateToLocal, wAgentCodeIn, wSettleTranNo, wStatus, wGlobalPointUse_InForeignCurr FROM arch.vwSettleTran AS vst with (nolock) 
			)
			insert into #sSettlePointRateLst (wLocationGrp, wSettleTranNo, wGlobalPointFxRateToLocal, wGlobalPointUse_InHKD_Real)
			select @sLocationGrp , @sSettleTranNo,	wGlobalPointFxRateToLocal,
				round(e.wGlobalPointUse_InForeignCurr * e.wGlobalPointFxRateToLocal / 0.8, 0, 1) as	wGlobalPointUse_InHKD_Real 
			from cteAllSettleTran e
			where e.wAgentCodeIn = @pAgentCodeIn and e.wSettleTranNo =@sSettleTranNo 
		end

		FETCH NEXT FROM dk_cursor INTO @sLocationGrp, @sSettleTranNo
	END
	CLOSE dk_cursor;
	DEALLOCATE dk_cursor;

	;with cteCompany as
	(Select m.wLocation, m.wLocationGrp, l.wTitle from mCompany m with (nolock)
		inner join mLookUp l with (nolock) on l.wCode =m.wLocation and l.wType ='COUNTRY'
		where  l.wType ='COUNTRY'
	  group by m.wLocation, m.wLocationGrp, l.wTitle 
	)
	update s set s.wLocationName =m.wTitle 
	from  #sSettleTranFxRateComplex s
	inner join cteCompany m with (nolock) on m.wLocationGrp = s.wLocationGrp 
	

	;with cteCompany as
	(Select m.wLocation, m.wLocationGrp, l.wTitle from mCompany m with (nolock)
		inner join mLookUp l with (nolock) on l.wCode =m.wLocation and l.wType ='COUNTRY'
		where  l.wType ='COUNTRY'
	  group by m.wLocation, m.wLocationGrp, l.wTitle 
	)
	update s set s.wLocationName =m.wTitle 
	from  #sSettlePointRateLst s
	inner join cteCompany m with (nolock) on m.wLocationGrp = s.wLocationGrp 

	;with cteFxRate as(
		SELECT wLocationGrp, wFrCurrCName, wToCurrCName , wLocationName, wFxRate 
		FROM #sSettleTranFxRateComplex 
		group by wLocationGrp, wFrCurrCName, wToCurrCName , wLocationName, wFxRate 
	)
	insert into #sRtnLst (wType, wSeqNo, wTypeDesc,  wFrCurrCName, wToCurrCName, wRate, wLocationNameLst) 
	  select 'Currency' as wType, 10 , N'兌換' as wTypeDesc, wFrCurrCName , wToCurrCName, wFxRate ,
			STUFF((
			SELECT ', ' + CAST(wLocationName AS NVARCHAR(100))
			FROM cteFxRate 
			WHERE (wFrCurrCName=t.wFrCurrCName and wToCurrCName=t.wToCurrCName and  wFxRate=t.wFxRate) 
			order by wLocationGrp 
			FOR XML PATH(''),TYPE 
			).value('.','NVARCHAR(100)') ,1,2,'') as wLocationNameLst
		from cteFxRate t
		group by wFrCurrCName , wToCurrCName, wFxRate 	
	
	;with cteGobalPoint as (
		Select wGlobalPointFxRateToLocal, wLocationName
		from #sSettlePointRateLst
		where isnull(wGlobalPointFxRateToLocal,0)<>0
		group by wGlobalPointFxRateToLocal, wLocationName
	)
	insert into #sRtnLst (wType, wSeqNo, wTypeDesc,  wFrCurrCName, wToCurrCName, wRate, wLocationNameLst) 
		select 'GlobalPoint' as wType, 20, N'消費匯率' as wTypeDesc, '', '', wGlobalPointFxRateToLocal as wRate,
			STUFF((
			SELECT ', ' + CAST(wLocationName AS NVARCHAR(100))
			FROM cteGobalPoint
			WHERE (wGlobalPointFxRateToLocal=t.wGlobalPointFxRateToLocal) 		
			FOR XML PATH(''),TYPE 
			).value('.','NVARCHAR(100)') ,1,2,'') as wLocationNameLst
		from cteGobalPoint  t		
		group by wGlobalPointFxRateToLocal
	
	;with ctePointUse as (
		Select wGlobalPointUse_InHKD_Real, wLocationName
		from #sSettlePointRateLst
		where isnull(wGlobalPointUse_InHKD_Real,0)<>0
		group by wGlobalPointUse_InHKD_Real, wLocationName
	)
	insert into #sRtnLst (wType, wSeqNo, wTypeDesc,  wFrCurrCName, wToCurrCName, wRate, wLocationNameLst) 
	select 'PointUse' as wType, 30, N'澳門積分使用' as wTypeDesc, '', '', wGlobalPointUse_InHKD_Real as wRate,
	    STUFF((
		SELECT ', ' + CAST(wLocationName AS NVARCHAR(100))
		FROM #sSettlePointRateLst
		WHERE (wGlobalPointUse_InHKD_Real=t.wGlobalPointUse_InHKD_Real) 		
		FOR XML PATH(''),TYPE 
		).value('.','NVARCHAR(100)') ,1,2,'') as wLocationNameLst
	from ctePointUse t
	where isnull(wGlobalPointUse_InHKD_Real,0)<>0
	group by wGlobalPointUse_InHKD_Real


	select * from #sRtnLst

	IF OBJECT_ID('tempdb..#sSettleTranFxRateComplex') IS NOT NULL
		DROP TABLE #sSettleTranFxRateComplex
	IF OBJECT_ID('tempdb..#sSettleTranNoLst') IS NOT NULL
		DROP TABLE #sSettleTranNoLst
	IF OBJECT_ID('tempdb..#sSettlePointRateLst') IS NOT NULL
		DROP TABLE #sSettlePointRateLst	
	IF OBJECT_ID('tempdb..#sRtnLst') IS NOT NULL
		DROP TABLE #sRtnLst	
END




GO
