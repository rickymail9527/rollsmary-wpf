SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetMthEndRpt_Complex]
(	
	/*	
		exec spq.GetMthEndRpt_Complex '201510', '2100029926','F', 'N',''
		exec spq.GetMthEndRpt_Complex '201504', '5000012026','', 'N'	
		exec spq.GetMthEndRpt_Complex '201404', '1000010276','', 'N'			
	*/
	@pYearMth varchar(6),
	@pAgentCodeIn varchar(14),
	@pLineGrp nvarchar(10),	
	@pTryRunMode VARCHAR(1)= 'N',
	@pShowType VARCHAR(1)= 'A'		-- A= A + BX 數, B= B 數 Only, '' = All
)
AS
BEGIN
	SET NOCOUNT ON

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheSettleTran_TryRun VARCHAR(1),
			@sUseArcheSettleTran VARCHAR(1);

	SET @sTable = 'eSettleTran_TryRun';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheSettleTran_TryRun OUTPUT;

	SET @sTable = 'eSettleTran';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheSettleTran OUTPUT;
							
	declare @sSettleTranNo varchar(14)
	
	/*
	-- dbml
	Select 
			cast(0 as bigint) as RowID,	
			cast('' as varchar(14)) as wAgentCodeIn,
			cast('' as nvarchar(18)) as wShareGrp,
			cast('' as nvarchar(20)) as wAgentCode,
			cast('' as nvarchar(50)) as wAgentCName,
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
			cast(0 as numeric(22,4)) as wKRW,
			--2023-06-26 Osborn add wVND,wUSD
			cast(0 as numeric(22,4)) as wVND,
			cast(0 as numeric(22,4)) as wUSD,
			cast(0 as numeric(22,4)) as wDnHKD,			
			cast(0 as numeric(22,4)) as wDnCNY,
			cast(0 as numeric(22,4)) as wDnPHP,
			cast(0 as numeric(22,4)) as wDnAUD,
			--2023-06-26 Osborn add wDnVND,wDnUSD
			cast(0 as numeric(22,4)) as wDnVND,
			cast(0 as numeric(22,4)) as wDnUSD,
			cast(0 as numeric(22,4)) as wDnKRW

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
			wRollingDn		numeric(22,4) default(0),
			wComm			numeric(18,4) default(0),
			wCommDn			numeric(18,4) default(0),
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
			wSettleCageCodeIn	varchar(14),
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
			wAgentCName         nvarchar(50),
			wSettleTranNo		varchar(14),
			wSortID				varchar(10),
			wType				varchar(20),			
			wLocationGrp		varchar(15),
			wLocationGrpName	nvarchar(50) default(''),			
			wHKD				numeric(22,4) default(0),
			wHKD_NonShare		numeric(22,4) default(0),
			wCNY				numeric(22,4) default(0),
			wPHP				numeric(22,4) default(0),
			--2023-06-26 Osborn add wVND,wUSD
			wVND				numeric(22,4) default(0),
			wUSD				numeric(22,4) default(0),
			wAUD				numeric(22,4) default(0),
			wKRW				numeric(22,4) default(0),
			wDnHKD				numeric(22,4) default(0),			
			wDnCNY				numeric(22,4) default(0),
			wDnPHP				numeric(22,4) default(0),
			--2023-06-26 Osborn add wDnVND,wDnUSD
			wDnVND				numeric(22,4) default(0),
			wDnUSD				numeric(22,4) default(0),
			wDnAUD				numeric(22,4) default(0),
			wDnKRW				numeric(22,4) default(0)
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
		;with cteAllSettleTranDtl_TryRun AS (
			SELECT RowID, wAgentCodeIn, wCurrCode, wC_RollOrg, wS_RollOrg, wI_RollOrg, wCI_RollOrg, wC_CommOrg, wS_CommOrg,
			wI_CommOrg, wCI_CommOrg, wSettleTranNo, wSettleCompNo, wSettleCageCodeIn, wTranType, wDnAgentCodeIn, wYearMth,
			wSettleLineGrp, wShowType 
			FROM dbo.eSettleTranDtl_TryRun AS estd WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wCurrCode, wC_RollOrg, wS_RollOrg, wI_RollOrg, wCI_RollOrg, wC_CommOrg, wS_CommOrg,
			wI_CommOrg, wCI_CommOrg, wSettleTranNo, wSettleCompNo, wSettleCageCodeIn, wTranType, wDnAgentCodeIn, wYearMth,
			wSettleLineGrp, wShowType  
			FROM arch.vwSettleTranDtl_TryRun AS vstd WITH (nolock) WHERE @sUseArcheSettleTran_TryRun = 'Y'
		), cteRollDtl as 
			(
			SELECT  e.wAgentCodeIn, m.wLocationGrp,
					e.wCurrCode AS  wCurrCode, 
					--sum(wC_Roll+wS_Roll+wI_Roll+wCI_Roll) as wRolling,
					--sum(wC_Comm+wS_Comm+wI_Comm+wCI_Comm) as wComm,
					sum(isnull(wC_RollOrg,0)+isnull(wS_RollOrg,0)+isnull(wI_RollOrg,0)+isnull(wCI_RollOrg,0)) as wRolling,
					sum(isnull(wC_CommOrg,0)+isnull(wS_CommOrg,0)+isnull(wI_CommOrg,0)+isnull(wCI_CommOrg,0)) as wComm,
					max(wSettleTranNO) as wSettleTranNo
			FROM cteAllSettleTranDtl_TryRun e with (nolock)
			inner join mAgent a with (nolock) on a.wAgentCodeIn =e.wAgentCodeIn
			INNER JOIN mCompany m with (nolock) on m.wCompNo=e.wSettleCompNo
			INNER JOIN mCage cg with (nolock) on cg.wCageCodeIn=e.wSettleCageCodeIn
			Left Join @sLineGrpLst g on g.wLineGrp In (a.wLineGrp, a.wViewGrp)
			where wTranType ='D' 
				and e.wAgentCodeIn=wDnAgentCodeIn 
				and e.wAgentCodeIn =@pAgentCodeIn 
				and wYearMth =@pYearMth 
				And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
				And e.wSettleLineGrp = @pLineGrp
				And (@pShowType ='' 
						or (@pShowType ='A' and isnull(e.wShowType,'') in ('', 'BX', 'E')) 
						or (@pShowType='B' and e.wShowType IN ('B', 'BE'))
				    )
			group by e.wAgentCodeIn, m.wLocationGrp, e.wCurrCode

		  ),
		   cteRollDtlDnDtl as (
			SELECT  e.wAgentCodeIn, m.wLocationGrp,
					e.wCurrCode AS  wCurrCode, 
					--sum(wC_Roll+wS_Roll+wI_Roll+wCI_Roll) as wRolling,
					--sum(wC_Comm+wS_Comm+wI_Comm+wCI_Comm) as wComm,
					sum(CASE WHEN e.wShowType IN ('B','BE') THEN 0 ELSE isnull(wC_RollOrg,0)+isnull(wS_RollOrg,0)+isnull(wI_RollOrg,0)+isnull(wCI_RollOrg,0) END) as wRolling,
					sum(CASE WHEN e.wShowType IN ('B','BE') THEN 0 ELSE  ISNULL(wC_CommOrg,0)+isnull(wS_CommOrg,0)+isnull(wI_CommOrg,0)+isnull(wCI_CommOrg,0) END) as wComm,
					max(wSettleTranNO) as wSettleTranNo
			FROM cteAllSettleTranDtl_TryRun e with (nolock)
			inner join mAgent a with (nolock) on a.wAgentCodeIn =e.wAgentCodeIn
			INNER JOIN mCompany m with (nolock) on m.wCompNo=e.wSettleCompNo
			INNER JOIN mCage cg with (nolock) on  cg.wCageCodeIn=e.wSettleCageCodeIn
			Left Join @sLineGrpLst g on g.wLineGrp In (a.wLineGrp, a.wViewGrp)
			where wTranType ='D' 
				and e.wAgentCodeIn != wDnAgentCodeIn       -- 下線Only
				and e.wAgentCodeIn =@pAgentCodeIn 
				and wYearMth =@pYearMth 
				And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
				And e.wSettleLineGrp = @pLineGrp
				And (@pShowType ='' 
						or (@pShowType='A' and isnull(e.wShowType,'') in ('', 'BX', 'E')) 
						or (@pShowType='B' and e.wShowType IN ('B', 'BE'))
				    )
			group by e.wAgentCodeIn, m.wLocationGrp, e.wCurrCode,e.wShowType

		  ), cteRollDtlDn as (
			SELECT  wAgentCodeIn, wLocationGrp,
					wCurrCode AS  wCurrCode, 
					--sum(wC_Roll+wS_Roll+wI_Roll+wCI_Roll) as wRolling,
					--sum(wC_Comm+wS_Comm+wI_Comm+wCI_Comm) as wComm,
					sum(wRolling) as wRolling,
					sum(wComm) as wComm,
					max(wSettleTranNO) as wSettleTranNo
			FROM cteRollDtlDnDtl 
			group by wAgentCodeIn, wLocationGrp, wCurrCode

		  )
		  insert into #TmpResultSet(
								wSettleTranNo,
								wSortID,
								wType,	
								wAgentCodeIn, 
								wLocationGrp, 
								wCurrCode, 
								wRolling, wComm,
								wRollingDn, wCommDn)
		
			Select	ISNULL(up.wSettleTranNo,dn.wSettleTranNo),	
					'10' ,
					'Roll' as wType,	
					ISNULL(up.wAgentCodeIn,dn.wAgentCodeIn), 
					ISNULL(up.wLocationGrp,dn.wLocationGrp), 
					ISNULL(up.wCurrCode,dn.wCurrCode), 
					ISNULL(up.wRolling,0), 0,
					isnull(dn.wRolling, 0) as wRollingDn, 0				
			from cteRollDtl up
			FULL OUTER join cteRollDtlDn dn on up.wAgentCodeIn =dn.wAgentCodeIn and up.wLocationGrp =dn.wLocationGrp and up.wCurrCode =dn.wCurrCode 
			union all
			Select	ISNULL(up.wSettleTranNo,dn.wSettleTranNo),	
					'20' ,
					'CommDtl' as wType,	
					ISNULL(up.wAgentCodeIn,dn.wAgentCodeIn), 
					ISNULL(up.wLocationGrp,dn.wLocationGrp), 
					ISNULL(up.wCurrCode,dn.wCurrCode), 
					0 as wRolling, ISNULL(up.wComm,0),
					0 as wRollingDn, isnull(dn.wComm, 0) as wCommDn			
			from cteRollDtl up
			FULL OUTER join cteRollDtlDn dn on up.wAgentCodeIn =dn.wAgentCodeIn and up.wLocationGrp =dn.wLocationGrp and up.wCurrCode =dn.wCurrCode 
			 
	end
	else
	begin
	;with cteAllSettleTranDtl AS (
			SELECT RowID, wAgentCodeIn, wCurrCode, wC_RollOrg, wS_RollOrg, wI_RollOrg, wCI_RollOrg, wC_CommOrg, wS_CommOrg,
			wI_CommOrg, wCI_CommOrg, wSettleTranNo, wSettleCompNo, wSettleCageCodeIn, wTranType, wDnAgentCodeIn, wYearMth,
			wSettleLineGrp, wShowType 
			FROM dbo.eSettleTranDtl AS estd WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wCurrCode, wC_RollOrg, wS_RollOrg, wI_RollOrg, wCI_RollOrg, wC_CommOrg, wS_CommOrg,
			wI_CommOrg, wCI_CommOrg, wSettleTranNo, wSettleCompNo, wSettleCageCodeIn, wTranType, wDnAgentCodeIn, wYearMth,
			wSettleLineGrp, wShowType  
			FROM arch.vwSettleTranDtl AS vstd WITH (nolock) WHERE @sUseArcheSettleTran = 'Y'
		  ),cteRollDtl as 
			(
			SELECT  e.wAgentCodeIn, m.wLocationGrp,
					e.wCurrCode AS  wCurrCode, 
					--sum(wC_Roll+wS_Roll+wI_Roll+wCI_Roll) as wRolling,
					--sum(wC_Comm+wS_Comm+wI_Comm+wCI_Comm) as wComm,
					sum(isnull(wC_RollOrg,0)+isnull(wS_RollOrg,0)+isnull(wI_RollOrg,0)+isnull(wCI_RollOrg,0)) as wRolling,
					sum(isnull(wC_CommOrg,0)+isnull(wS_CommOrg,0)+isnull(wI_CommOrg,0)+isnull(wCI_CommOrg,0)) as wComm,
					max(wSettleTranNO) as wSettleTranNo
			FROM cteAllSettleTranDtl e with (nolock)
			inner join mAgent a with (nolock) on a.wAgentCodeIn =e.wAgentCodeIn
			INNER JOIN mCompany m with (nolock) on m.wCompNo=e.wSettleCompNo
			INNER JOIN mCage cg with (nolock) on cg.wCageCodeIn =e.wSettleCageCodeIn
			Left Join @sLineGrpLst g on g.wLineGrp In (a.wLineGrp, a.wViewGrp)
			where wTranType ='D' 
				and e.wAgentCodeIn=wDnAgentCodeIn 
				and e.wAgentCodeIn =@pAgentCodeIn 
				and wYearMth =@pYearMth 
				And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
						And e.wSettleLineGrp = @pLineGrp
				And (@pShowType ='' 
						or (@pShowType='A' and isnull(e.wShowType,'') in ('', 'BX', 'E')) 
						or (@pShowType='B' and e.wShowType IN ('B','BE'))
				    )
			group by e.wAgentCodeIn, m.wLocationGrp, e.wCurrCode

		  ),
		   cteRollDtlDnDtl as (
			SELECT  e.wAgentCodeIn, m.wLocationGrp,
					e.wCurrCode AS  wCurrCode, 
					--sum(wC_Roll+wS_Roll+wI_Roll+wCI_Roll) as wRolling,
					--sum(wC_Comm+wS_Comm+wI_Comm+wCI_Comm) as wComm,
					sum(CASE WHEN e.wShowType IN ('B','BE') THEN 0 ELSE isnull(wC_RollOrg,0)+isnull(wS_RollOrg,0)+isnull(wI_RollOrg,0)+isnull(wCI_RollOrg,0) END) as wRolling,
					sum(CASE WHEN e.wShowType IN ('B','BE') THEN 0 ELSE  ISNULL(wC_CommOrg,0)+isnull(wS_CommOrg,0)+isnull(wI_CommOrg,0)+isnull(wCI_CommOrg,0) END) as wComm,
					max(wSettleTranNO) as wSettleTranNo
			FROM cteAllSettleTranDtl e with (nolock)
			inner join mAgent a with (nolock) on a.wAgentCodeIn =e.wAgentCodeIn
			INNER JOIN mCompany m with (nolock) on m.wCompNo=e.wSettleCompNo
			INNER JOIN mCage cg with (nolock) on cg.wCageCodeIn = e.wSettleCageCodeIn
			Left Join @sLineGrpLst g on g.wLineGrp In (a.wLineGrp, a.wViewGrp)
			where wTranType ='D' 
				and e.wAgentCodeIn != wDnAgentCodeIn       -- 下線Only
				and e.wAgentCodeIn =@pAgentCodeIn 
				and wYearMth =@pYearMth 
				And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
				And e.wSettleLineGrp = @pLineGrp
				And (@pShowType ='' 
						or (@pShowType='A' and isnull(e.wShowType,'') in ('', 'BX', 'E')) 
						or (@pShowType='B' and e.wShowType IN ('B','BE'))
				    )
			group by e.wAgentCodeIn, m.wLocationGrp, e.wCurrCode,e.wShowType

		  ), cteRollDtlDn as (
			SELECT  wAgentCodeIn, wLocationGrp,
					wCurrCode AS  wCurrCode, 
					--sum(wC_Roll+wS_Roll+wI_Roll+wCI_Roll) as wRolling,
					--sum(wC_Comm+wS_Comm+wI_Comm+wCI_Comm) as wComm,
					sum(wRolling) as wRolling,
					sum(wComm) as wComm,
					max(wSettleTranNO) as wSettleTranNo
			FROM cteRollDtlDnDtl 
			group by wAgentCodeIn, wLocationGrp, wCurrCode

		  )
		  insert into #TmpResultSet(
								wSettleTranNo,
								wSortID,
								wType,	
								wAgentCodeIn, 
								wLocationGrp, 
								wCurrCode, 
								wRolling, wComm,
								wRollingDn, wCommDn)
			Select	ISNULL(up.wSettleTranNo,dn.wSettleTranNo),	
					'10' ,
					'Roll' as wType,	
					ISNULL(up.wAgentCodeIn,dn.wAgentCodeIn), 
					ISNULL(up.wLocationGrp,dn.wLocationGrp), 
					ISNULL(up.wCurrCode,dn.wCurrCode), 
					ISNULL(up.wRolling,0), 0,
					isnull(dn.wRolling, 0) as wRollingDn, 0				
			from cteRollDtl up
			FULL OUTER join cteRollDtlDn dn on up.wAgentCodeIn =dn.wAgentCodeIn and up.wLocationGrp =dn.wLocationGrp and up.wCurrCode =dn.wCurrCode 
			union all
			Select	ISNULL(up.wSettleTranNo,dn.wSettleTranNo),	
					'20' ,
					'CommDtl' as wType,	
					ISNULL(up.wAgentCodeIn,dn.wAgentCodeIn), 
					ISNULL(up.wLocationGrp,dn.wLocationGrp), 
					ISNULL(up.wCurrCode,dn.wCurrCode), 
					0 as wRolling, ISNULL(up.wComm,0),
					0 as wRollingDn, isnull(dn.wComm, 0) as wCommDn			
			from cteRollDtl up
			FULL OUTER join cteRollDtlDn dn on up.wAgentCodeIn =dn.wAgentCodeIn and up.wLocationGrp =dn.wLocationGrp and up.wCurrCode =dn.wCurrCode 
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
							wRolling, wComm, wRollingDn, wCommDn)
		Select	'',	'10','Roll', @pAgentCodeIn, 'mac01', 'HKD', 0, 0,0,0
		union all
		Select	'',	'20','CommDtl', @pAgentCodeIn, '', 'HKD'  , 0, 0,0,0

	end
	if @pTryRunMode ='Y'
	BEGIN
		WITH cteAllSettleTran_TryRun AS (
		  SELECT wSettleTranNo, wAgentCodeIn, wYearMth, wSettleLineGrp, wStatus FROM dbo.eSettleTran_TryRun AS esttr with (nolock)
		  UNION ALL
		  SELECT wSettleTranNo, wAgentCodeIn, wYearMth, wSettleLineGrp, wStatus FROM arch.vwSettleTran_TryRun AS vsttr with (nolock) WHERE @sUseArcheSettleTran_TryRun = 'Y'
	     )
		insert into #sSettleTranNoLst (wSettleTranNo)
			Select e.wSettleTranNo
			FROM cteAllSettleTran_TryRun e
			inner join mAgent a with (nolock) on a.wAgentCodeIn =e.wAgentCodeIn 		
			Left Join @sLineGrpLst g on g.wLineGrp In (a.wLineGrp, a.wViewGrp)
			where e.wAgentCodeIn =@pAgentCodeIn 
				and wYearMth =@pYearMth 
				And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
						And e.wSettleLineGrp = @pLineGrp		
				AND e.wStatus <> 'X'
			group by wSettleTranNo 
	end
	else
	BEGIN
		WITH cteAllSettleTran AS (
			SELECT wSettleTranNo, wAgentCodeIn, wYearMth, wSettleLineGrp, wStatus FROM dbo.eSettleTran AS est with (nolock)
			UNION ALL
			SELECT wSettleTranNo, wAgentCodeIn, wYearMth, wSettleLineGrp, wStatus FROM arch.vwSettleTran AS vst with (nolock) WHERE @sUseArcheSettleTran = 'Y'
		)
		insert into #sSettleTranNoLst (wSettleTranNo)
			Select e.wSettleTranNo
			FROM cteAllSettleTran e 
			inner join mAgent a with (nolock) on a.wAgentCodeIn =e.wAgentCodeIn 		
			Left Join @sLineGrpLst g on g.wLineGrp In (a.wLineGrp, a.wViewGrp)
			where e.wAgentCodeIn =@pAgentCodeIn 
				and wYearMth =@pYearMth 
				And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
						And e.wSettleLineGrp = @pLineGrp	
				AND e.wStatus <> 'X'	
			group by wSettleTranNo 
	end
		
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
							wComm, wCommDn)
		Select max(wSettleTranNo), '15','RollTotal',
				@pAgentCodeIn, '', wCurrCode, sum(wRolling), sum(wRollingDn)
		from #TmpResultSet
		where wType='Roll'
		group by wCurrCode
		union all
		Select max(wSettleTranNo), '21','CommTotal',
				@pAgentCodeIn, '', wCurrCode, sum(wComm), sum(wCommDn)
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
		-- Get 實出/收金額
		insert into #sTranDtlSum (RowID, wLocationGrp, wSettleTranNo, wAgentCodeIn, 
									wTranType, wSettleCompNo, wSettleCageCodeIn, wCurrCode, wRolling,
									wComm, wRemark, wPoint)
			exec spq.GetSettleTranDtlSum @pYearMth, @zSettleTranNo, @pAgentCodeIn , '',@pLineGrp, @pTryRunMode, 'H_Paid'
		
		-- Get 佣金匯率差額
		insert into #sTranDtlSum (RowID, wLocationGrp, wSettleTranNo, wAgentCodeIn, 
									wTranType, wSettleCompNo, wSettleCageCodeIn, wCurrCode, wRolling,
									wComm, wRemark, wPoint)
			exec spq.GetSettleTranDtlSum @pYearMth, @zSettleTranNo, @pAgentCodeIn , '',@pLineGrp, @pTryRunMode, 'H_SupComm'			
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
	where wTranType='H_Paid'
	group by wCurrCode 
	union all
	select @sSettleTranNo, '47', 'FxDiff', @pAgentCodeIn , '', wCurrCode, sum(wComm)
	from #sTranDtlSum 
	where wTranType='H_SupComm'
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
	--inner join mCage cg with (nolock) on cg.wCageCodeIn =e.wCageCodeIn
	Left Join @sLineGrpLst g on g.wLineGrp In (a.wLineGrp, a.wViewGrp)
	where wYearMth =@pYearMth 
			and e.wAgentCodeIn=@pAgentCodeIn
			And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))					
	group by e.wAgentCodeIn, m.wLocationGrp 

	--前累欠費,前累積分,本月積分,消費, 卡消費, 積分結餘, 超額消費
	if @pTryRunMode ='Y' 
	begin 
		;with cteAllSettleTranDtl_TryRun AS (
			SELECT RowID, wLocationGrp, wDrinkGrp, wBFDrink, wBFExp, wCurTotDrink, wCurTotExp, wCurTotExp_Card,
			wDrinkRemain, wExpRemain, wAgentCodeIn, wTranType, wSettleTranNo, wSettleLineGrp
			FROM dbo.eSettleTranDtl_TryRun AS estd WITH (nolock)
			UNION ALL
			SELECT RowID, wLocationGrp, wDrinkGrp, wBFDrink, wBFExp, wCurTotDrink, wCurTotExp, wCurTotExp_Card,
			wDrinkRemain, wExpRemain, wAgentCodeIn, wTranType, wSettleTranNo, wSettleLineGrp 
			FROM arch.vwSettleTranDtl_TryRun AS vstd WITH (nolock)
		), cteTranDtl as 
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
		FROM cteAllSettleTranDtl_TryRun e with (nolock) 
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
		union all
		Select @sSettleTranNo, '32' as wSortID, 'BFExp' as wType, @pAgentCodeIn, wlocationGrp,
			sum((case when wBFExp_ShareGrp<>0 then wBFExp_ShareGrp else 0 end)) as wShareGrp,
			sum((case when wBFExp_NonShareGrp<>0 then wBFExp_NonShareGrp else 0 end)) as wNonShareGrp
		from cteTranDtl 
		where (wBFExp_ShareGrp<>0 or wBFExp_NonShareGrp<>0)
		group by wLocationGrp
		union all
		Select @sSettleTranNo, '33' as wSortID, 'CurTotDrink' as wType, @pAgentCodeIn, wlocationGrp,
			sum((case when wCurTotDrink_ShareGrp<>0 then wCurTotDrink_ShareGrp else 0 end)) as wShareGrp,
			sum((case when wCurTotDrink_NonShareGrp<>0 then wCurTotDrink_NonShareGrp else 0 end)) as wNonShareGrp
		from cteTranDtl 
		where (wCurTotDrink_ShareGrp<>0 or wCurTotDrink_NonShareGrp<>0)
		group by wLocationGrp
		union all
		Select @sSettleTranNo, '34' as wSortID, 'CurTotExp' as wType, @pAgentCodeIn, wlocationGrp,
			sum((case when wCurTotExp_ShareGrp<>0 then wCurTotExp_ShareGrp else 0 end)) as wShareGrp,
			sum((case when wCurTotExp_NonShareGrp<>0 then wCurTotExp_NonShareGrp else 0 end)) as wNonShareGrp
		from cteTranDtl 
		where (wCurTotExp_ShareGrp<>0 or wCurTotExp_NonShareGrp<>0)
		group by wLocationGrp		
		union all
		Select @sSettleTranNo, '35' as wSortID, 'CurTotExp_Card' as wType, @pAgentCodeIn, wlocationGrp,
			sum((case when wCurTotExp_Card_ShareGrp<>0 then wCurTotExp_Card_ShareGrp else 0 end)) as wShareGrp,
			sum((case when wCurTotExp_Card_NonShareGrp<>0 then wCurTotExp_Card_NonShareGrp else 0 end)) as wNonShareGrp
		from cteTranDtl 
		where (wCurTotExp_Card_ShareGrp<>0 or wCurTotExp_Card_NonShareGrp<>0)
		group by wLocationGrp	
		union all
		Select @sSettleTranNo, '36' as wSortID, 'DrinkRemain' as wType, @pAgentCodeIn, wlocationGrp,
			sum((case when wDrinkRemain_ShareGrp<>0 then wDrinkRemain_ShareGrp else 0 end)) as wShareGrp,
			sum((case when wDrinkRemain_NonShareGrp<>0 then wDrinkRemain_NonShareGrp else 0 end)) as wNonShareGrp
		from cteTranDtl 
		where (wDrinkRemain_ShareGrp<>0 or wDrinkRemain_NonShareGrp<>0)
		group by wLocationGrp
		union all
		Select @sSettleTranNo, '37' as wSortID, 'ExpRemain' as wType, @pAgentCodeIn, wlocationGrp,
			sum((case when wExpRemain_ShareGrp<>0 then wExpRemain_ShareGrp else 0 end)) as wShareGrp,
			sum((case when wExpRemain_NonShareGrp<>0 then wExpRemain_NonShareGrp else 0 end)) as wNonShareGrp
		from cteTranDtl 
		where (wExpRemain_ShareGrp<>0 or wExpRemain_NonShareGrp<>0)
		group by wLocationGrp

	
		--調配積分, 調配佣金
		;WITH cteAllSettleTranDtlSum_TryRun AS (
			SELECT RowID, wPoint, wTranType, wSettleTranNo, wAgentCodeIn, wComm 
			FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
			UNION ALL
			SELECT RowID, wPoint, wTranType, wSettleTranNo, wAgentCodeIn, wComm 
			FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock)
		),
		cteAllSettleTran_TryRun AS (
			 SELECT wSettleTranNo, wAgentCodeIn, wCompNo, wCageCodeIn, wStatus FROM dbo.eSettleTran_TryRun AS esttr
			 UNION ALL
			 SELECT wSettleTranNo, wAgentCodeIn, wCompNo, wCageCodeIn, wStatus FROM arch.vwSettleTran_TryRun AS vsttr
	     )
		insert into #TmpResultSet (wSettleTranNo,	
								wSortID,
								wType,	
								wAgentCodeIn, 
								wLocationGrp, 
								wComm,
								wSharePoint)
		select @sSettleTranNo, '38' as wSortID, 'HPoint' as wType, @pAgentCodeIn, m.wLocationGrp,				 
				0 as wComm,
				sum(ds.wPoint * (CASE WHEN ds.wTrantype='H_ExpPoint' THEN -1 ELSE 1 END)) as wSharePoint 
		from cteAllSettleTranDtlSum_TryRun ds with (nolock) 
		inner join cteAllSettleTran_TryRun s on s.wSettleTranNo=ds.wSettleTranNo And s.wAgentCodeIn=ds.wAgentCodeIn
		inner join mCompany m with (nolock) on m.wCompNo=s.wCompNo
		inner join mCage cg with (nolock) on cg.wCageCodeIn= s.wCageCodeIn
		where  ds.wSettleTranNo in (Select wSettleTranNo from #sSettleTranNoLst)
			    and ds.wAgentCodeIn=@pAgentCodeIn 
				and ds.wTrantype in ('H_ExpPoint', 'H_ImpPoint')
				AND s.wStatus <> 'X'
		group by m.wLocationGrp
		union all
		select @sSettleTranNo, '39' as wSortID, 'HComm' as wType, @pAgentCodeIn, m.wLocationGrp,
				sum(ds.wComm * (CASE WHEN ds.wTrantype='H_ExpComm' THEN -1 ELSE 1 END)),
				0 as wSharePoint
		from cteAllSettleTranDtlSum_TryRun ds with (nolock) 
		inner join cteAllSettleTran_TryRun s on s.wSettleTranNo=ds.wSettleTranNo And s.wAgentCodeIn=ds.wAgentCodeIn
		inner join mCompany m with (nolock) on m.wCompNo=s.wCompNo
		inner join mCage cg with (nolock) on cg.wCageCodeIn= s.wCageCodeIn
		where  ds.wSettleTranNo in (Select wSettleTranNo from #sSettleTranNoLst)
			    and ds.wAgentCodeIn=@pAgentCodeIn 
				and ds.wTrantype in ('H_ExpComm', 'H_ImpComm')
				AND s.wStatus <> 'X'
		group by m.wLocationGrp;
	
		-- 本月已扣M息
		-- 前欠M息
		WITH cteAllSettleTran_TryRun AS (
			 SELECT wSettleTranNo, wAgentCodeIn, wPenalty, wLocationGrp, wStatus, wCurrCode, wPenaltyDeduct FROM dbo.eSettleTran_TryRun AS esttr with (nolock) 
			 UNION ALL
			 SELECT wSettleTranNo, wAgentCodeIn, wPenalty, wLocationGrp, wStatus, wCurrCode, wPenaltyDeduct FROM arch.vwSettleTran_TryRun AS vsttr with (nolock) 
	     )
		insert into #TmpResultSet (wSettleTranNo,	
								wSortID,
								wType,	
								wAgentCodeIn, 
								wLocationGrp, 
								wCurrCode,
								wComm)
		Select @sSettleTranNo, '45' as wSortID, 'Penalty' as wType, @pAgentCodeIn, wLocationGrp, wCurrCode,			
				sum(e.wPenalty) as wComm
		from cteAllSettleTran_TryRun e
		where  wSettleTranNo in (Select wSettleTranNo from #sSettleTranNoLst)
				 and wAgentCodeIn=@pAgentCodeIn 
				 AND e.wStatus <> 'X'
		group by wLocationGrp,  wCurrCode 
		union all
		Select @sSettleTranNo, '46' as wSortID, 'PenaltyDeduct' as wType, @pAgentCodeIn, wLocationGrp, wCurrCode,			
				sum(e.wPenaltyDeduct) as wComm
		from cteAllSettleTran_TryRun e
		where  wSettleTranNo in (Select wSettleTranNo from #sSettleTranNoLst) 
				and wAgentCodeIn=@pAgentCodeIn 
				AND e.wStatus <> 'X'
		group by wLocationGrp,  wCurrCode;

		-- 積分折現
		WITH cteAllSettleTran_TryRun AS (
			 SELECT wDrinkToCash, wAgentCodeIn, wYearMth, wLocationGrp, wStatus, wCurrCode FROM dbo.eSettleTran_TryRun AS esttr with (nolock) 
			 UNION ALL
			 SELECT wDrinkToCash, wAgentCodeIn, wYearMth, wLocationGrp, wStatus, wCurrCode FROM arch.vwSettleTran_TryRun AS vsttr with (nolock) WHERE @sUseArcheSettleTran_TryRun = 'Y'
	     )
		insert into #TmpResultSet (wSettleTranNo,	
								wSortID,
								wType,	
								wAgentCodeIn, 
								wLocationGrp, 
								wCurrCode,
								wComm)
		Select @sSettleTranNo, '41' as wSortID, 'DrinkToCash' as wType, @pAgentCodeIn, esttr.wLocationGrp,	esttr.wCurrCode, esttr.wDrinkToCash
		from cteAllSettleTran_TryRun esttr
		WHERE esttr.wAgentCodeIn = @pAgentCodeIn
				AND esttr.wYearMth = @pYearMth
				AND esttr.wStatus <> 'X'

		-- 折現積分數
		;WITH cteAllSettleTranDtlSum_TryRun AS (
			SELECT RowID, wPoint, wSettleTranNo, wAgentCodeIn, wTranType, wRemark FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
			UNION ALL
			SELECT RowID, wPoint, wSettleTranNo, wAgentCodeIn, wTranType, wRemark FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock)
		),
		cteAllSettleTran_TryRun AS (
			 SELECT wSettleTranNo, wAgentCodeIn, wCompNo, wCageCodeIn, wStatus FROM dbo.eSettleTran_TryRun AS esttr with (nolock) 
			 UNION ALL
			 SELECT wSettleTranNo, wAgentCodeIn, wCompNo, wCageCodeIn, wStatus FROM arch.vwSettleTran_TryRun AS vsttr with (nolock) 
	     )
		insert into #TmpResultSet (wSettleTranNo,	
								wSortID,
								wType,	
								wAgentCodeIn, 
								wLocationGrp, 
								wComm,
								wSharePoint)
		select @sSettleTranNo, '42' as wSortID, 'DrinkToCash_Point' as wType, @pAgentCodeIn, m.wLocationGrp,				 
				0 as wComm,	sum(ds.wPoint) as wSharePoint 
		from cteAllSettleTranDtlSum_TryRun ds with (nolock) 
		inner join cteAllSettleTran_TryRun s on s.wSettleTranNo=ds.wSettleTranNo And s.wAgentCodeIn=ds.wAgentCodeIn
		inner join mCompany m with (nolock) on m.wCompNo=s.wCompNo
		inner join mCage cg with (nolock) on cg.wCageCodeIn= s.wCageCodeIn
		where  ds.wSettleTranNo in (Select wSettleTranNo from #sSettleTranNoLst)
			    and ds.wAgentCodeIn=@pAgentCodeIn 
				and ds.wTrantype in ('H_OrgPre') And ds.wRemark='DrinkToCash'
				AND s.wStatus <> 'X'
		group by m.wLocationGrp
	end
	else
	begin	
		;with cteAllSettleTranDtl AS (
			SELECT RowID, wLocationGrp, wDrinkGrp, wBFDrink, wBFExp, wCurTotDrink, wCurTotExp, wCurTotExp_Card,
			wDrinkRemain, wExpRemain, wAgentCodeIn, wTranType, wSettleTranNo, wSettleLineGrp 
			FROM dbo.eSettleTranDtl AS estd WITH (nolock)
			UNION ALL
			SELECT RowID, wLocationGrp, wDrinkGrp, wBFDrink, wBFExp, wCurTotDrink, wCurTotExp, wCurTotExp_Card,
			wDrinkRemain, wExpRemain, wAgentCodeIn, wTranType, wSettleTranNo, wSettleLineGrp 
			FROM arch.vwSettleTranDtl AS vstd WITH (nolock)
		), cteTranDtl as 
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
		FROM cteAllSettleTranDtl e with (nolock)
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
		union all
		Select @sSettleTranNo, '32' as wSortID, 'BFExp' as wType, @pAgentCodeIn, wlocationGrp,
			sum((case when wBFExp_ShareGrp<>0 then wBFExp_ShareGrp else 0 end)) as wShareGrp,
			sum((case when wBFExp_NonShareGrp<>0 then wBFExp_NonShareGrp else 0 end)) as wNonShareGrp
		from cteTranDtl 
		where (wBFExp_ShareGrp<>0 or wBFExp_NonShareGrp<>0)
		group by wLocationGrp		
		union all
		Select @sSettleTranNo, '33' as wSortID, 'CurTotDrink' as wType, @pAgentCodeIn, wlocationGrp,
			sum((case when wCurTotDrink_ShareGrp<>0 then wCurTotDrink_ShareGrp else 0 end)) as wShareGrp,
			sum((case when wCurTotDrink_NonShareGrp<>0 then wCurTotDrink_NonShareGrp else 0 end)) as wNonShareGrp
		from cteTranDtl 
		where (wCurTotDrink_ShareGrp<>0 or wCurTotDrink_NonShareGrp<>0)
		group by wLocationGrp		
		union all
		Select @sSettleTranNo, '34' as wSortID, 'CurTotExp' as wType, @pAgentCodeIn, wlocationGrp,
			sum((case when wCurTotExp_ShareGrp<>0 then wCurTotExp_ShareGrp else 0 end)) as wShareGrp,
			sum((case when wCurTotExp_NonShareGrp<>0 then wCurTotExp_NonShareGrp else 0 end)) as wNonShareGrp
		from cteTranDtl 
		where (wCurTotExp_ShareGrp<>0 or wCurTotExp_NonShareGrp<>0)
		group by wLocationGrp
		union all
		Select @sSettleTranNo, '35' as wSortID, 'CurTotExp_Card' as wType, @pAgentCodeIn, wlocationGrp,
			sum((case when wCurTotExp_Card_ShareGrp<>0 then wCurTotExp_Card_ShareGrp else 0 end)) as wShareGrp,
			sum((case when wCurTotExp_Card_NonShareGrp<>0 then wCurTotExp_Card_NonShareGrp else 0 end)) as wNonShareGrp
		from cteTranDtl 
		where (wCurTotExp_Card_ShareGrp<>0 or wCurTotExp_Card_NonShareGrp<>0)
		group by wLocationGrp	
		union all
		Select @sSettleTranNo, '36' as wSortID, 'DrinkRemain' as wType, @pAgentCodeIn, wlocationGrp,
			sum((case when wDrinkRemain_ShareGrp<>0 then wDrinkRemain_ShareGrp else 0 end)) as wShareGrp,
			sum((case when wDrinkRemain_NonShareGrp<>0 then wDrinkRemain_NonShareGrp else 0 end)) as wNonShareGrp
		from cteTranDtl 
		where (wDrinkRemain_ShareGrp<>0 or wDrinkRemain_NonShareGrp<>0)
		group by wLocationGrp		
		union all
		Select @sSettleTranNo, '37' as wSortID, 'ExpRemain' as wType, @pAgentCodeIn, wlocationGrp,
			sum((case when wExpRemain_ShareGrp<>0 then wExpRemain_ShareGrp else 0 end)) as wShareGrp,
			sum((case when wExpRemain_NonShareGrp<>0 then wExpRemain_NonShareGrp else 0 end)) as wNonShareGrp
		from cteTranDtl 
		where (wExpRemain_ShareGrp<>0 or wExpRemain_NonShareGrp<>0)
		group by wLocationGrp
		
		--調配積分, 調配佣金
		;WITH cteAllSettleTran AS (
			SELECT wSettleTranNo, wAgentCodeIn, wCompNo, wCageCodeIn, wStatus FROM dbo.eSettleTran AS est
			UNION ALL
			SELECT wSettleTranNo, wAgentCodeIn, wCompNo, wCageCodeIn, wStatus FROM arch.vwSettleTran AS vst
		), cteAllSettleTranDtlSum AS (
			SELECT RowID, wPoint, wTranType, wSettleTranNo, wAgentCodeIn, wComm 
			FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
			UNION ALL
			SELECT RowID, wPoint, wTranType, wSettleTranNo, wAgentCodeIn, wComm 
			FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock)
		)
		insert into #TmpResultSet (wSettleTranNo,	
								wSortID,
								wType,	
								wAgentCodeIn, 
								wLocationGrp, 
								wComm,
								wSharePoint)
		select @sSettleTranNo, '38' as wSortID, 'HPoint' as wType, @pAgentCodeIn, m.wLocationGrp, 
				0 as wComm,
				sum(ds.wPoint * (CASE WHEN ds.wTrantype='H_ExpPoint' THEN -1 ELSE 1 END)) as wSharePoint 
		from cteAllSettleTranDtlSum ds with (nolock) 
		inner join cteAllSettleTran s on s.wSettleTranNo=ds.wSettleTranNo And s.wAgentCodeIn=ds.wAgentCodeIn
		inner join mCompany m with (nolock) on m.wCompNo=s.wCompNo
		inner join mCage cg with (nolock) on cg.wCageCodeIn= s.wCageCodeIn
		where  ds.wSettleTranNo in (Select wSettleTranNo from #sSettleTranNoLst)
			    and ds.wAgentCodeIn=@pAgentCodeIn 
				and ds.wTrantype in ('H_ExpPoint', 'H_ImpPoint')
				AND s.wStatus <> 'X'
		group by m.wLocationGrp		
		union all
		select @sSettleTranNo, '39' as wSortID, 'HComm' as wType, @pAgentCodeIn, m.wLocationGrp, 
				sum(ds.wComm * (CASE WHEN ds.wTrantype='H_ExpComm' THEN -1 ELSE 1 END)),
				0 as wSharePoint
		from cteAllSettleTranDtlSum ds with (nolock) 
		inner join cteAllSettleTran s on s.wSettleTranNo=ds.wSettleTranNo And s.wAgentCodeIn=ds.wAgentCodeIn
		inner join mCompany m with (nolock) on m.wCompNo=s.wCompNo
		inner join mCage cg with (nolock) on cg.wCageCodeIn= s.wCageCodeIn
		where  ds.wSettleTranNo in (Select wSettleTranNo from #sSettleTranNoLst)
			    and ds.wAgentCodeIn=@pAgentCodeIn 
				and ds.wTrantype in ('H_ExpComm', 'H_ImpComm')
				AND s.wStatus <> 'X'
		group by m.wLocationGrp
	
		-- 本月已扣M息
		-- 前欠M息
		;WITH cteAllSettleTran AS (
			SELECT wSettleTranNo, wAgentCodeIn, wStatus, wLocationGrp, wCurrCode, wPenalty, wPenaltyDeduct FROM dbo.eSettleTran AS est
			UNION ALL
			SELECT wSettleTranNo, wAgentCodeIn, wStatus, wLocationGrp, wCurrCode, wPenalty, wPenaltyDeduct FROM arch.vwSettleTran AS vst
		)
		insert into #TmpResultSet (wSettleTranNo,	
								wSortID,
								wType,	
								wAgentCodeIn, 
								wLocationGrp, 
								wCurrCode,
								wComm)
		Select @sSettleTranNo, '45' as wSortID, 'Penalty' as wType, @pAgentCodeIn, wLocationGrp, wCurrCode,
				sum(e.wPenalty) as wComm
		from cteAllSettleTran e with (nolock) 
		where  wSettleTranNo in (Select wSettleTranNo from #sSettleTranNoLst)
				 and wAgentCodeIn=@pAgentCodeIn 
				 AND e.wStatus <> 'X'
		group by wLocationGrp, wCurrCode
		union all
		Select @sSettleTranNo, '46' as wSortID, 'PenaltyDeduct' as wType, @pAgentCodeIn, wLocationGrp, wCurrCode,
				sum(e.wPenaltyDeduct) as wComm
		from cteAllSettleTran e with (nolock) 
		where  wSettleTranNo in (Select wSettleTranNo from #sSettleTranNoLst) 
				and wAgentCodeIn=@pAgentCodeIn 
				and e.wStatus <> 'X'
		group by wLocationGrp, wCurrCode	
		
		-- 積分折現
		;WITH cteAllSettleTran AS (
			SELECT wAgentCodeIn, wStatus, wLocationGrp, wCurrCode, wDrinkToCash, wYearMth FROM dbo.eSettleTran AS est
			UNION ALL
			SELECT wAgentCodeIn, wStatus, wLocationGrp, wCurrCode, wDrinkToCash, wYearMth FROM arch.vwSettleTran AS vst WHERE @sUseArcheSettleTran = 'Y'
		)
		insert into #TmpResultSet (wSettleTranNo,
								wSortID,
								wType,	
								wAgentCodeIn, 
								wLocationGrp, 
								wCurrCode,
								wComm)
		Select @sSettleTranNo, '41' as wSortID, 'DrinkToCash' as wType, @pAgentCodeIn, esttr.wLocationGrp,	esttr.wCurrCode, esttr.wDrinkToCash
		from cteAllSettleTran esttr 
		WHERE esttr.wAgentCodeIn = @pAgentCodeIn 
				AND esttr.wYearMth = @pYearMth	
				AND esttr.wStatus <> 'X'	

		-- 折現積分數
		;WITH cteAllSettleTran AS (
			SELECT wAgentCodeIn, wStatus, wSettleTranNo, wCompNo, wCageCodeIn FROM dbo.eSettleTran AS est
			UNION ALL
			SELECT wAgentCodeIn, wStatus, wSettleTranNo, wCompNo, wCageCodeIn FROM arch.vwSettleTran AS vst
		), cteAllSettleTranDtlSum AS (
			SELECT RowID, wPoint, wSettleTranNo, wAgentCodeIn, wTranType, wRemark FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
			UNION ALL
			SELECT RowID, wPoint, wSettleTranNo, wAgentCodeIn, wTranType, wRemark FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock)
		)
		insert into #TmpResultSet (wSettleTranNo,	
								wSortID,
								wType,	
								wAgentCodeIn, 
								wLocationGrp, 
								wComm,
								wSharePoint)
		select @sSettleTranNo, '42' as wSortID, 'DrinkToCash_Point' as wType, @pAgentCodeIn, m.wLocationGrp,				 
				0 as wComm,	sum(ds.wPoint) as wSharePoint 
		from cteAllSettleTranDtlSum ds with (nolock) 
		inner join cteAllSettleTran s on s.wSettleTranNo=ds.wSettleTranNo And s.wAgentCodeIn=ds.wAgentCodeIn
		inner join mCompany m with (nolock) on m.wCompNo=s.wCompNo
		inner join mCage cg with (nolock) on cg.wCageCodeIn= s.wCageCodeIn
		where  ds.wSettleTranNo in (Select wSettleTranNo from #sSettleTranNoLst)
			    and ds.wAgentCodeIn=@pAgentCodeIn 
				and ds.wTrantype in ('H_OrgPre') And ds.wRemark='DrinkToCash'
				AND s.wStatus <> 'X'
		group by m.wLocationGrp
	END

	-- move Ca Ca Yan to Manila
	update e set wLocationGrp ='philip02'
	from #TmpResultSet e 
	where wLocationGrp ='philip01'
		 			
	-- Result  
	--Select * from #TmpResultSet order by wSortID 
		
	insert into #sRtnList (wAgentCodeIn, wSettleTranNo, wSortID, wType, wLocationGrp, 
							wHKD , wHKD_NonShare, wCNY, wPHP, wAUD , wKRW,
							wDnHKD , wDnCNY, wDnPHP, wDnAUD , wDnKRW)
	select wAgentCodeIn, max(wSettleTranNo), wSortID, wType, wLocationGrp,
		  sum(case when wType='Roll' and wCurrCode='HKD' then wRolling
				   when wType='CommDtl' and wCurrCode='HKD' then wComm
				   else 0 end) as wHKD,
		  0 as wHKD_NonShare,
		  sum(case when wType='Roll' and wCurrCode='CNY' then wRolling
				   when wType='CommDtl' and wCurrCode='CNY' then wComm 
				   else 0 end) as wCNY,
		  sum(case when wType='Roll' and wCurrCode='PHP' then wRolling 
				   when wType='CommDtl' and wCurrCode='PHP' then wComm 
				   else 0 end) as wPHP,
		  sum(case when wType='Roll' and wCurrCode='AUD' then wRolling 
				   when wType='CommDtl' and wCurrCode='AUD' then wComm 
				   else 0 end) as wAUD,
		  sum(case when wType='Roll' and wCurrCode='KRW' then wRolling
				   when wType='CommDtl' and wCurrCode='KRW' then wComm 
				   else 0 end) as wKRW,
		  sum(case when wType='Roll' and wCurrCode='HKD' then wRollingDn
				   when wType='CommDtl' and wCurrCode='HKD' then wCommDn
				   else 0 end) as wDnHKD,		  
		  sum(case when wType='Roll' and wCurrCode='CNY' then wRollingDn
				   when wType='CommDtl' and wCurrCode='CNY' then wCommDn 
				   else 0 end) as wDnCNY,
		  sum(case when wType='Roll' and wCurrCode='PHP' then wRollingDn 
				   when wType='CommDtl' and wCurrCode='PHP' then wCommDn 
				   else 0 end) as wDnPHP,
		  sum(case when wType='Roll' and wCurrCode='AUD' then wRollingDn 
				   when wType='CommDtl' and wCurrCode='AUD' then wCommDn 
				   else 0 end) as wDnAUD,
		  sum(case when wType='Roll' and wCurrCode='KRW' then wRollingDn
				   when wType='CommDtl' and wCurrCode='KRW' then wCommDn 
				   else 0 end) as wDnKRW
	from #TmpResultSet 
	where wType in ('Roll','CommDtl')
	group by wAgentCodeIn, wSortID, wType, wLocationGrp 
	union all
	select wAgentCodeIn, max(wSettleTranNo), wSortID, wType, '' as wLocationGrp,
		  sum((case when wCurrCode='HKD' then wComm else 0 end)) as wHKD,
		  0 as wHKD_NonShare,
		  sum((case when wCurrCode='CNY' then wComm else 0 end)) as wCNY,
		  sum((case when wCurrCode='PHP' then wComm else 0 end)) as wPHP,
		  sum((case when wCurrCode='AUD' then wComm else 0 end)) as wAUD,
		  sum((case when wCurrCode='KRW' then wComm else 0 end)) as wKRW,
		  sum((case when wCurrCode='HKD' then wCommDn else 0 end)) as wDnHKD,		  
		  sum((case when wCurrCode='CNY' then wCommDn else 0 end)) as wDnCNY,
		  sum((case when wCurrCode='PHP' then wCommDn else 0 end)) as wDnPHP,
		  sum((case when wCurrCode='AUD' then wCommDn else 0 end)) as wDnAUD,
		  sum((case when wCurrCode='KRW' then wCommDn else 0 end)) as wDnKRW
	from #TmpResultSet 
	where wType In ('RollTotal', 'CommTotal', 'CommPaid', 'Penalty','PenaltyDeduct')
	group by wAgentCodeIn, wSortID, wType

	union all
	select wAgentCodeIn, max(wSettleTranNo), wSortID, wType, '' as wLocationGrp,
		  sum((case when wCurrCode='HKD' then wComm else 0 end)) as wHKD,
		  0 as wHKD_NonShare,
		  sum((case when wCurrCode='CNY' then wComm else 0 end)) as wCNY,
		  sum((case when wCurrCode='PHP' then wComm else 0 end)) as wPHP,
		  sum((case when wCurrCode='AUD' then wComm else 0 end)) as wAUD,
		  sum((case when wCurrCode='KRW' then wComm else 0 end)) as wKRW,
		  sum((case when wCurrCode='HKD' then wCommDn else 0 end)) as wDnHKD,		  
		  sum((case when wCurrCode='CNY' then wCommDn else 0 end)) as wDnCNY,
		  sum((case when wCurrCode='PHP' then wCommDn else 0 end)) as wDnPHP,
		  sum((case when wCurrCode='AUD' then wCommDn else 0 end)) as wDnAUD,
		  sum((case when wCurrCode='KRW' then wCommDn else 0 end)) as wDnKRW
	from #TmpResultSet 
	where wType In ('DrinkToCash')
	group by wAgentCodeIn, wSortID, wType

	--union all
	--select wAgentCodeIn, max(wSettleTranNo), wSortID, wType, '' as wLocationGrp,
	--	  sum((case when wCurrCode='HKD' then wComm else 0 end)) as wHKD,
	--	  0 as wHKD_NonShare,
	--	  sum((case when wCurrCode='CNY' then wComm else 0 end)) as wCNY,
	--	  sum((case when wCurrCode='PHP' then wComm else 0 end)) as wPHP,
	--	  sum((case when wCurrCode='AUD' then wComm else 0 end)) as wAUD,
	--	  sum((case when wCurrCode='KRW' then wComm else 0 end)) as wKRW
	--from #TmpResultSet 
	--where wType ='CommTotal'
	--group by wAgentCodeIn, wSortID, wType
	union all
	select wAgentCodeIn, max(wSettleTranNo), wSortID, wType, '' as wLocationGrp,
		  sum((case when wLocationGrp ='mac01' then wSharePoint else 0 end)) as wHKD,
		  sum((case when wLocationGrp ='mac01' then wNonSharePoint else 0 end)) as wHKD_NonShare,
		  0 as wCNY,
		  sum((case when wLocationGrp in ('philip01', 'philip02') then wSharePoint else 0 end)) as wPHP,
		  sum((case when wLocationGrp in ('aust01') then wSharePoint else 0 end)) as wAUD,
		  sum((case when wLocationGrp in ('kor01') then wSharePoint else 0 end)) as wKRW,
		  0 as wDnHKD, 0 as wDnCNY, 0 as wDnPHP, 0 as wDnAUD, 0 as wDnKRW
	from #TmpResultSet 
	--where wType in ('Bonus', 'BFDrink', 'BFExp', 'CurTotDrink', 'CurTotExp', 'CurTotExp_Card', 'ExpRemain', 'HPoint')
	where wType in ('Bonus', 'BFDrink', 'BFExp', 'CurTotDrink', 'CurTotExp', 'CurTotExp_Card', 'HPoint')
	group by wAgentCodeIn, wSortID, wType
	union all
	select wAgentCodeIn, max(wSettleTranNo), wSortID, wType, '' as wLocationGrp,
		  sum((case when wLocationGrp ='mac01' then wComm else 0 end)) as wHKD,
		  0 as wHKD_NonShare,
		  0 as wCNY,
		  sum((case when wLocationGrp in ('philip01', 'philip02') then wComm else 0 end)) as wPHP,
		  sum((case when wLocationGrp in ('aust01') then wComm else 0 end)) as wAUD,
		  sum((case when wLocationGrp in ('kor01') then wComm else 0 end)) as wKRW,
		  0 as wDnHKD, 0 as wDnCNY, 0 as wDnPHP, 0 as wDnAUD, 0 as wDnKRW
	from #TmpResultSet 
	where wType in ('HComm')
	group by wAgentCodeIn, wSortID, wType
	--union all
	--select wAgentCodeIn, max(wSettleTranNo), wSortID, wType, '' as wLocationGrp,
	--	  sum((case when wCurrCode='HKD' then wComm else 0 end)) as wHKD,
	--	  0 as wHKD_NonShare,
	--	  sum((case when wCurrCode='CNY' then wComm else 0 end)) as wCNY,
	--	  sum((case when wCurrCode='PHP' then wComm else 0 end)) as wPHP,
	--	  sum((case when wCurrCode='AUD' then wComm else 0 end)) as wAUD,
	--	  sum((case when wCurrCode='KRW' then wComm else 0 end)) as wKRW
	--from #TmpResultSet 
	--where wType ='FxDiff'
	--group by wAgentCodeIn, wSortID, wType
	--union all
	--select wAgentCodeIn, max(wSettleTranNo), wSortID, wType, '' as wLocationGrp,
	--	  sum((case when wCurrCode='HKD' then wComm else 0 end)) as wHKD,
	--	  0 as wHKD_NonShare,
	--	  sum((case when wCurrCode='CNY' then wComm else 0 end)) as wCNY,
	--	  sum((case when wCurrCode='PHP' then wComm else 0 end)) as wPHP,
	--	  sum((case when wCurrCode='AUD' then wComm else 0 end)) as wAUD,
	--	  sum((case when wCurrCode='KRW' then wComm else 0 end)) as wKRW
	--from #TmpResultSet 
	--where wType ='CommPaid'
	--group by wAgentCodeIn, wSortID, wType

	insert into #sRtnList (wAgentCodeIn, wSettleTranNo, wSortID, wType, wLocationGrp, 
							wHKD , wHKD_NonShare, wCNY, wPHP, wAUD , wKRW)
	select wAgentCodeIn, max(wSettleTranNo), '38' as wSortID, 'ExpRemain' as wType, '' as wLocationGrp,
		  sum((case when wLocationGrp ='mac01' then wSharePoint else 0 end)) as wHKD,
		  sum((case when wLocationGrp ='mac01' then wNonSharePoint else 0 end)) as wHKD_NonShare,
		  0 as wCNY,
		  sum((case when wLocationGrp in ('philip01', 'philip02') then wSharePoint else 0 end)) as wPHP,
		  sum((case when wLocationGrp in ('aust01') then wSharePoint else 0 end)) as wAUD,
		  sum((case when wLocationGrp in ('kor01') then wSharePoint else 0 end)) as wKRW
	from #TmpResultSet 
	where wType = 'ExpRemain' Or (wType ='HPoint' And wSharePoint>0) 
	group by wAgentCodeIn

	insert into #sRtnList (wAgentCodeIn, wSettleTranNo, wSortID, wType, wLocationGrp, 
							wHKD , wHKD_NonShare, wCNY, wPHP, wAUD , wKRW)
	select wAgentCodeIn, max(wSettleTranNo), '39' as wSortID, 'DrinkRemain' as wType, '' as wLocationGrp,
		  sum((case when wLocationGrp ='mac01' then abs(wSharePoint) else 0 end)) as wHKD,
		  sum((case when wLocationGrp ='mac01' then abs(wNonSharePoint) else 0 end)) as wHKD_NonShare,
		  0 as wCNY,
		  sum((case when wLocationGrp in ('philip01', 'philip02') then abs(wSharePoint) else 0 end)) as wPHP,
		  sum((case when wLocationGrp in ('aust01') then abs(wSharePoint) else 0 end)) as wAUD,
		  sum((case when wLocationGrp in ('kor01') then abs(wSharePoint) else 0 end)) as wKRW
	from #TmpResultSet 
	where wType = 'DrinkRemain' Or (wType ='HPoint' And wSharePoint<0) Or (wType ='DrinkToCash_Point' And wSharePoint>0)	
	--where wType = 'DrinkRemain' Or (wType ='DrinkToCash_Point' And wSharePoint>0)	
	group by wAgentCodeIn

	insert into #sRtnList (wAgentCodeIn, wSettleTranNo, wSortID, wType, wLocationGrp, 
							wHKD , wHKD_NonShare, wCNY, wPHP, wAUD , wKRW)
	select wAgentCodeIn, max(wSettleTranNo), '40' as wSortID, 'DrinkToCash_Point' as wType, '' as wLocationGrp,
		  sum((case when wLocationGrp ='mac01' then wSharePoint else 0 end)) as wHKD,
		  sum((case when wLocationGrp ='mac01' then wNonSharePoint else 0 end)) as wHKD_NonShare,
		  0 as wCNY,
		  sum((case when wLocationGrp in ('philip01', 'philip02') then wSharePoint else 0 end)) as wPHP,
		  sum((case when wLocationGrp in ('aust01') then wSharePoint else 0 end)) as wAUD,
		  sum((case when wLocationGrp in ('kor01') then wSharePoint else 0 end)) as wKRW
	from #TmpResultSet 
	where wType ='DrinkToCash_Point' And wSharePoint>0
	group by wAgentCodeIn
	
	insert into #sRtnList (wAgentCodeIn, wSettleTranNo, wSortID, wType, wLocationGrp, 
							wHKD , wHKD_NonShare, wCNY, wPHP, wAUD , wKRW)
	select wAgentCodeIn, max(wSettleTranNo), '41' as wSortID, 'DrinkBal' as wType, '' as wLocationGrp,
		  sum((CASE WHEN wType!='HPoint' Or (wType='HPoint' And wHKD <0) Then wHKD * (CASE WHEN wType='DrinkToCash_Point' THEN -1 ELSE 1 END)
				ELSE 0 END)) as wHKD,
		  sum((CASE WHEN wType!='HPoint' Or (wType='HPoint' And wHKD_NonShare <0) Then wHKD_NonShare 
				ELSE 0 END)) as wHKD_NonShare,
		  sum((CASE WHEN wType!='HPoint' Or (wType='HPoint' And wCNY <0) Then wCNY * (CASE WHEN wType='DrinkToCash_Point' THEN -1 ELSE 1 END) 
				ELSE 0 END)) as wCNY,
		  sum((CASE WHEN wType!='HPoint' Or (wType='HPoint' And wPHP <0) Then wPHP * (CASE WHEN wType='DrinkToCash_Point' THEN -1 ELSE 1 END)
				ELSE 0 END)) as wPHP,
		  sum((CASE WHEN wType!='HPoint' Or (wType='HPoint' And wAUD <0) Then wAUD * (CASE WHEN wType='DrinkToCash_Point' THEN -1 ELSE 1 END)
				ELSE 0 END)) as wAUD,
		  sum((CASE WHEN wType!='HPoint' Or (wType='HPoint' And wKRW <0) Then wKRW * (CASE WHEN wType='DrinkToCash_Point' THEN -1 ELSE 1 END)
				ELSE 0 END)) as wKRW
	from #sRtnList  
	where wType In ('DrinkRemain', 'HPoint', 'DrinkToCash_Point')
	group by wAgentCodeIn
    
	;with cteCountry as 
		(SELECT 
			mc.wCurrCode, wTitle = ISNULL(ml.wTitle,mc.wLocation), mc.wLocation , wLocationGrp = ISNULL(mc.wLocationGrp, ''),
			(CASE WHEN mc.wLocationGrp ='mac01'  THEN 'N' ELSE 'Y' END) as wIsOverseaLocation
			FROM 
				mCompany mc with (nolock)
			LEFT JOIN 
				mLookUp ml with (nolock) on mc.wLocation=ml.wCode 
			WHERE 
				ml.wType='COUNTRY' 
			and 
				ml.wActive='Y'
			and
				mc.wStatus= 'A'
			GROUP BY 
				mc.wCurrCode,ml.wTitle,mc.wLocation,mc.wLocationGrp	
	)	
	update e set wLocationGrpName =isnull(m.wTitle, ''),
				wShareGrp =a.wShareGrp,
				wAgentCode =a.wAgentCode,
				wAgentCName =a.wCName 
	from #sRtnList e
	left join cteCountry m on m.wLocationGrp=e.wLocationGrp 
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
