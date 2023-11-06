SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	欠前消費報表
*/

CREATE PROCEDURE [spq].[GetRptExpenseBF]
(
	/*
		exec spqGetExpenseBF 0, '', '2013', '02', 'N', 'N', '','N'
		exec spqGetExpenseBF 0, 'A', '2013', '02', 'N', 'N', '','N'
		exec spqGetExpenseBF 0, 'CC32', '2013', '02', 'N', 'N', '','N'
		exec spqGetExpenseBF 0, '001-1', '2013', '02', 'N', 'N', '','N'
		exec spqGetExpenseBF 'macau', 'mac01', 0, '001-1', '2013', '02', 'N', 'N', '','N'
		exec [spq].[GetRptExpenseBF] 'macau', 'mac01', 0,'', '2019', '12', 'Y', 'N', '','N'
		
		--2020-06-17 OP#36183 欠前消息系統優化 ，新增卡消費
	*/
	@pLocation VARCHAR(50)='macau',
	@pLocationGrp varchar(15)='mac01',
	@pCompNo int = 0,
	@pAgentCodeIn varchar(14) = '',
	@pYear varchar(4), 
	@pMonth varchar(2),	
	@pShowSettle varchar(1),		-- Y/N
	@pShowCurrent varchar(1),		-- Y/N
	@pLineGrp nvarchar(10),
	@pIncludeInactiveAccount AS			VARCHAR(1)

)
AS
BEGIN
	SET NOCOUNT ON
/*	
	DECLARE @Result table(
		wAgentCode nvarchar(20), 
		wAgentName nvarchar(30), 
		wAgentCode_Display nvarchar(30), 
		wCompName nvarchar(30), 
		wCageCName nvarchar(30),
		wInAmt NUMERIC(18,4) default 0,
		wTotSetAmt NUMERIC(18,4) default 0, 
		wBalAmt NUMERIC(18,4) default 0, 
		wYearMth varchar(6), 
		wRemark nvarchar(150), 
		wCurrCode  varchar(3) NULL DEFAULT '',
		wExpGroup varchar(10)
	)

	Select * from @Result
--*/
	DECLARE @sBFList TABLE
    (	
		wCompNo int,
		wCageCodeIn varchar(14),
        wAgentCodeIn varchar(14),
        wAgentCode nvarchar(20),        
        wAgentName nvarchar(30),
        wCompName nvarchar(30),
		wCageCName nvarchar(30),
        wInAmt NUMERIC(18,4) default 0,
        wTotSetAmt NUMERIC(18,4) default 0,
        wBalAmt NUMERIC(18,4) default 0,
        wYearMth varchar(6),      
        wRemark nvarchar(150),
        wBFYearMth varchar(6),
        wBFRID bigint,
        wSettleRID bigint,
		wAgentCode_Display nvarchar(30),
		wCurrCode varchar(3) NULL DEFAULT '',
		wExpGroup varchar(10) 
    );	
    DECLARE @sLineGrpLst TABLE
    (
        wLineGrp nvarchar(10)
    );

	--Declare @sAgentCodeIn varchar(14)
	--SET @sAgentCodeIn = '';
	--IF (@pAgentCode != '') BEGIN
	--	SET @sAgentCodeIn = isnull((Select wAgentCodeIn From mAgent ag 
	--								Where wStatus='A' And wType='AGENT' And (@pAgentCode = '' or ag.wAgentCode = @pAgentCode or ag.wAgentCode_Old = @pAgentCode)), '')
	--END
--select @sAgentCodeIn;return;
	-- SHR_MODE ----------------------------------------------------------------	
    --DECLARE @sTmpLevelList TABLE (
	CREATE TABLE #sTmpLevelList (
    	wAgentCodeIn varchar(14)
    )

    Declare @sSHRInterfaceOn VARCHAR(1) = 'N'	
    IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN	
		SET @sSHRInterfaceOn = 'Y';
		INSERT INTO #sTmpLevelList 
			SELECT wAgentCodeIn FROM dbo.fnGetLevelListWithFilter(null, @pYear+@pMonth, 'N', 'N', '', @pAgentCodeIn, 0, 'Y')
    END 
	ELSE BEGIN
		INSERT INTO #sTmpLevelList Select @pAgentCodeIn
	END
    ----------------------------------------------------------------------------

	-----------------------------------------------------------------------------------------
	declare @sEndDate datetime;
	--Select @sEndDate=wEndDate From mSettlePeriod Where wCompNo =10 And wYear + wMonth = @pYear+@pMonth ;
	--------------------------------------------------------------------------------------
	-- Get Line Group Info
	Declare @sInclude smallint
	---
	IF (@pLineGrp = '')
	BEGIN
		SET @sInclude = 0;
		INSERT INTO @sLineGrpLst
			Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @pYear + @pMonth, '') Where wLineGrp != '';		
	END
	ELSE
	BEGIN
		SET @sInclude = 1;
		INSERT INTO @sLineGrpLst SELECT @pLineGrp
	END
 --select * from @sLineGrpLst	
/********************/

    ;WITH cteAllBFTran AS
    (
	   SELECT wAgentCodeIn, wInAmt, wRemark, RowID, wCurrCode, wCompNo, wCageCodeIn, wPeriodCodeIn, wPeriodCodeIn_Process, wActionType,
	   wItemGrp, wStatus, wLastSettleDate,wExpGroup FROM dbo.eBFTran AS ebt
	   UNION ALL
	   SELECT wAgentCodeIn, wInAmt, wRemark, RowID, wCurrCode, wCompNo, wCageCodeIn, wPeriodCodeIn, wPeriodCodeIn_Process, wActionType,
	   wItemGrp, wStatus, wLastSettleDate,wExpGroup FROM arch.vwBFTran AS vbt
    )
    SELECT *
    INTO #sAllBFTran
    FROM cteAllBFTran AS abt
    WHERE @pAgentCodeIn = ''
		OR abt.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sTmpLevelList);

	--------------------------------------------------------------------------------------
	IF (@pShowSettle = 'N')
	BEGIN
		IF (@pShowCurrent = 'Y')
		BEGIN
			with Company as (select wCompNo, wCName,wLocation,wLocationGrp from dbo.mCompany),
			cteAllBFTranSettle AS (
				    SELECT wBFRID, wAmount, wSettleRID FROM dbo.eBFTranSettle AS ebts with (nolock) 
				    UNION ALL
				    SELECT wBFRID, wAmount, wSettleRID FROM arch.vwBFTranSettle AS vbts with (nolock) 
				 )
			Insert into @sBFList					
				Select m.wCompNo, cg.wCageCodeIn,
					ag.wAgentCodeIn, ag.wAgentCode, ag.wCName as wAgentName, m.wCName as wCompName,
					cg.wCName as wCageCName,
					isnull(e.wInAmt,0) as wInAmt, isnull(s.wTotSetAmt,0) as wTotSetAmt,
					(isnull(e.wInAmt,0)- isnull(s.wTotSetAmt,0)) as wBalAmt, 
					p.wYear+p.wMonth as wYearMth, e.wRemark, p.wYear+p.wMonth, e.RowID, 0,
					ag.wAgentCode_Display, e.wCurrCode,e.wExpGroup
				From #sAllBFTran e 
				inner Join Company m on m.wCompNo = e.wCompNo
				inner join dbo.mCage cg on cg.wCageCodeIn = e.wCageCodeIn
				inner join dbo.mSettlePeriod p on e.wPeriodCodeIn = p.wPeriodCodeIn 
				inner join dbo.mSettlePeriod p1 on e.wPeriodCodeIn_Process = p1.wPeriodCodeIn
				inner join dbo.mSettlePeriod pg on pg.wCompNo=e.wCompNo AND pg.wCageCodeIn = e.wCageCodeIn
					And pg.wYear=@pYear And pg.wMonth=@pMonth
				inner join dbo.mAgent ag on e.wAgentCodeIn = ag.wAgentCodeIn 
				left Join
					(Select bs.wBFRID, SUM(bs.wAmount) as wTotSetAmt
					from cteAllBFTranSettle bs 
						inner join #sAllBFTran m on bs.wSettleRID = m.RowID 
						inner join dbo.mSettlePeriod p on p.wPeriodCodeIn = m.wPeriodCodeIn 					
						inner join dbo.mAgent ag on m.wAgentCodeIn = ag.wAgentCodeIn
					where (p.wYear < @pYear Or (p.wYear = @pYear And p.wMonth <=@pMonth))	
						  And (@pAgentCodeIn ='' Or ag.wAgentCodeIn In (Select wAgentCodeIn From #sTmpLevelList))
					Group by bs.wBFRID 
					) as s on s.wBFRID = e.RowID 
				Left Join @sLineGrpLst g on g.wLineGrp in (ag.wLineGrp,ag.wViewGrp)
				Where e.wActionType='' And wItemGrp = 'BFEXP'
					And (@pAgentCodeIn ='' Or ag.wAgentCodeIn In (Select wAgentCodeIn From #sTmpLevelList))
					And (p1.wYear = @pYear And p1.wMonth =@pMonth)
					And (e.wStatus = 'O' or e.wLastSettleDate is null or e.wLastSettleDate > pg.wEndDate )
					And (isnull(e.wInAmt,0)- isnull(s.wTotSetAmt,0))<>0
					And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
					And (@pLocation='' Or m.wLocation=@pLocation)
					And (@pLocationGrp='' Or m.wLocationGrp=@pLocationGrp)
					AND (ag.wStatus='A' OR (@pIncludeInactiveAccount='Y' AND ag.wStatus <> 'T'));
		END
		ELSE
		BEGIN
			with Company as (select wCompNo, wCName,wLocation,wLocationGrp from dbo.mCompany),
			cteAllBFTranSettle AS (
				    SELECT wBFRID, wAmount, wSettleRID FROM dbo.eBFTranSettle AS ebts with (nolock) 
				    UNION ALL
				    SELECT wBFRID, wAmount, wSettleRID FROM arch.vwBFTranSettle AS vbts with (nolock) 
				 )
			Insert into @sBFList					
				Select m.wCompNo, cg.wCageCodeIn, ag.wAgentCodeIn, ag.wAgentCode, ag.wCName as wAgentName, 
					m.wCName as wCompName, cg.wCName as wCageCName,
					isnull(e.wInAmt,0) as wInAmt, isnull(s.wTotSetAmt,0) as wTotSetAmt,
					(isnull(e.wInAmt,0)- isnull(s.wTotSetAmt,0)) as wBalAmt, 
					p.wYear+p.wMonth as wYearMth, e.wRemark, p.wYear+p.wMonth, e.RowID, 0,
					ag.wAgentCode_Display, e.wCurrCode ,e.wExpGroup
				From #sAllBFTran e 
				inner Join Company m on m.wCompNo = e.wCompNo
				inner join dbo.mCage cg on cg.wCageCodeIn = e.wCageCodeIn
				inner join dbo.mSettlePeriod p on e.wPeriodCodeIn = p.wPeriodCodeIn 
				inner join dbo.mSettlePeriod p1 on e.wPeriodCodeIn_Process = p1.wPeriodCodeIn
				inner join dbo.mSettlePeriod pg on pg.wCompNo=e.wCompNo AND pg.wCageCodeIn = e.wCageCodeIn
					And pg.wYear=@pYear And pg.wMonth=@pMonth
				inner join dbo.mAgent ag on e.wAgentCodeIn = ag.wAgentCodeIn 
				left Join
					(Select bs.wBFRID, SUM(bs.wAmount) as wTotSetAmt 
					from cteAllBFTranSettle bs 
						inner join #sAllBFTran m on bs.wSettleRID = m.RowID 
						inner join dbo.mSettlePeriod p on p.wPeriodCodeIn = m.wPeriodCodeIn 					
						inner join dbo.mAgent ag on m.wAgentCodeIn = ag.wAgentCodeIn
					where (p.wYear < @pYear Or (p.wYear = @pYear And p.wMonth <=@pMonth))				
						  And (@pAgentCodeIn ='' Or ag.wAgentCodeIn In (Select wAgentCodeIn From #sTmpLevelList))
					Group by bs.wBFRID 
					) as s on s.wBFRID = e.RowID 
				Left Join @sLineGrpLst g on g.wLineGrp in (ag.wLineGrp,ag.wViewGrp)
				Where e.wActionType='' And wItemGrp = 'BFEXP'
					And (@pAgentCodeIn ='' Or ag.wAgentCodeIn In (Select wAgentCodeIn From #sTmpLevelList))
					And (p1.wYear < @pYear Or (p1.wYear = @pYear And p1.wMonth <=@pMonth))
					And (e.wStatus = 'O' or e.wLastSettleDate is null or e.wLastSettleDate > pg.wEndDate )
					And (isnull(e.wInAmt,0)- isnull(s.wTotSetAmt,0))<>0
					And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
					And (@pLocation='' Or m.wLocation=@pLocation)
					And (@pLocationGrp='' Or m.wLocationGrp=@pLocationGrp)
					AND (ag.wStatus='A' OR (@pIncludeInactiveAccount='Y' AND ag.wStatus <> 'T'));
		END		
	END
	ELSE
	BEGIN
		-- BF Tran
		with Company as (select wCompNo, wCName,wLocation,wLocationGrp from dbo.mCompany),
		cteAllBFTranSettle AS (
				    SELECT wBFRID, wAmount, wSettleRID FROM dbo.eBFTranSettle AS ebts with (nolock) 
				    UNION ALL
				    SELECT wBFRID, wAmount, wSettleRID FROM arch.vwBFTranSettle AS vbts with (nolock) 
				 )
		Insert into @sBFList					
			Select m.wCompNo, cg.wCageCodeIn, ag.wAgentCodeIn, ag.wAgentCode, ag.wCName as wAgentName, 
				m.wCName as wCompName, cg.wCName as wCageCName,
				isnull(e.wInAmt,0) as wInAmt, isnull(s.wTotSetAmt,0) as wTotSetAmt,
				(isnull(e.wInAmt,0)- isnull(s.wTotSetAmt,0)) as wBalAmt, 
				p.wYear+p.wMonth as wYearMth, e.wRemark, p.wYear+p.wMonth, e.RowID, 0,
				ag.wAgentCode_Display, e.wCurrCode,e.wExpGroup
			From #sAllBFTran e 
			inner Join Company m on m.wCompNo = e.wCompNo
			inner join dbo.mCage cg on cg.wCageCodeIn = e.wCageCodeIn
			inner join dbo.mSettlePeriod p on e.wPeriodCodeIn = p.wPeriodCodeIn 
			inner join dbo.mSettlePeriod p1 on e.wPeriodCodeIn_Process = p1.wPeriodCodeIn
			inner join dbo.mSettlePeriod pg on pg.wCompNo=e.wCompNo AND pg.wCageCodeIn =e.wCageCodeIn
				AND pg.wCageCodeIn = e.wCageCodeIn
				And pg.wYear=@pYear And pg.wMonth=@pMonth
			inner join dbo.mAgent ag on e.wAgentCodeIn = ag.wAgentCodeIn 
			left Join
				(Select bs.wBFRID, SUM(bs.wAmount) as wTotSetAmt 
				from cteAllBFTranSettle bs 
					inner join #sAllBFTran m on bs.wSettleRID = m.RowID 
					inner join dbo.mSettlePeriod p on p.wPeriodCodeIn = m.wPeriodCodeIn 					
					inner join dbo.mAgent ag on m.wAgentCodeIn = ag.wAgentCodeIn
				where (p.wYear < @pYear Or (p.wYear = @pYear And p.wMonth <@pMonth))				
					  And (@pAgentCodeIn ='' Or ag.wAgentCodeIn In (Select wAgentCodeIn From #sTmpLevelList))
				Group by bs.wBFRID 
				) as s on s.wBFRID = e.RowID 
			Left Join @sLineGrpLst g on g.wLineGrp in (ag.wLineGrp,ag.wViewGrp)
			Where e.wActionType='' And wItemGrp = 'BFEXP'
				And (@pAgentCodeIn ='' Or ag.wAgentCodeIn In (Select wAgentCodeIn From #sTmpLevelList))
				And (p1.wYear < @pYear Or (p1.wYear = @pYear And p1.wMonth <=@pMonth))
				And (e.wStatus = 'O' or e.wLastSettleDate is null or e.wLastSettleDate >= pg.wStartDate)
				And isnull(e.wInAmt,0) <> 0
				And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
				And (@pLocation='' Or m.wLocation=@pLocation)
				And (@pLocationGrp='' Or m.wLocationGrp=@pLocationGrp)
				AND (ag.wStatus='A' OR (@pIncludeInactiveAccount='Y' AND ag.wStatus <> 'T'));
		-- Get Settle
		with Company as (select wCompNo, wCName,wLocation,wLocationGrp from dbo.mCompany),
		cteAllBFTran AS (
				    SELECT ebt.RowID, ebt.wPeriodCodeIn FROM dbo.eBFTran AS ebt
				    UNION ALL
				    SELECT vbt.RowID, vbt.wPeriodCodeIn FROM arch.vwBFTran AS vbt
		  ),
		  cteAllBFTranSettle AS (
				    SELECT wBFRID, wAmount, wSettleRID FROM dbo.eBFTranSettle AS ebts with (nolock) 
				    UNION ALL
				    SELECT wBFRID, wAmount, wSettleRID FROM arch.vwBFTranSettle AS vbts with (nolock) 
				 )
		Insert into @sBFList
			Select m.wCompNo, cg.wCageCodeIn, ag.wAgentCodeIn, ag.wAgentCode, ag.wCName as wAgentName, 
				m.wCName as wCompName, cg.wCName as wCageCName,
				0 as wInAmt, isnull(bs.wAmount,0) as wTotSetAmt, (bs.wAmount * -1) as wBalAmt, 
				p.wYear+p.wMonth as wYearMth, e.wRemark, bfp.wYear+bfp.wMonth, bs.wBFRID, bs.wSettleRID,
				ag.wAgentCode_Display, e.wCurrCode,e.wExpGroup
			From #sAllBFTran e 
				inner Join cteAllBFTranSettle bs on bs.wSettleRID = e.RowID
				inner Join cteAllBFTran bf on bf.RowID = bs.wBFRID
				inner Join Company m on m.wCompNo = e.wCompNo
				inner join dbo.mCage cg on cg.wCageCodeIn = e.wCageCodeIn
				inner join dbo.mSettlePeriod p on e.wPeriodCodeIn = p.wPeriodCodeIn 
				inner join dbo.mSettlePeriod p1 on e.wPeriodCodeIn_Process = p1.wPeriodCodeIn
				inner join dbo.mSettlePeriod bfp on bfp.wPeriodCodeIn = bf.wPeriodCodeIn
				inner join dbo.mAgent ag on e.wAgentCodeIn = ag.wAgentCodeIn 
				Left Join @sLineGrpLst g on g.wLineGrp in (ag.wLineGrp,ag.wViewGrp)
			Where e.wActionType!='' And e.wItemGrp = 'BFEXP' 	
				  And (@pAgentCodeIn ='' Or ag.wAgentCodeIn In (Select wAgentCodeIn From #sTmpLevelList))
				  And p1.wYear = @pYear And p1.wMonth =@pMonth
				  And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
				  And (@pLocation='' Or m.wLocation=@pLocation)
				  And (@pLocationGrp='' Or m.wLocationGrp=@pLocationGrp)
				  AND (ag.wStatus='A' OR (@pIncludeInactiveAccount='Y' AND ag.wStatus <> 'T'));				  
		---- bFTran
			--with Company2 as (select wCompNo, wCName from mCompany)
			--Insert into @sBFList	
			--	Select m.wCompNo, ag.wAgentCodeIn, ag.wAgentCode, ag.wCName as wAgentName, m.wCName as wCompName,
			--		isnull(e1.wInAmt,0) as wInAmt, isnull(s.wTotSetAmt,0) as wTotSetAmt,
			--		(isnull(e1.wInAmt,0)- isnull(s.wTotSetAmt,0)) as wBalAmt, 
			--		p.wYear+p.wMonth as wYearMth, e1.wRemark, p.wYear+p.wMonth, e.wBFRID, 0
			--	From (Select distinct wBFRID From @sBFList) e
			--	inner Join eBFTran e1 on e1.RowID = e.wBFRID 
			--	inner join mAgent ag on ag.wAgentCodeIn = e1.wAgentCodeIn
			--	inner Join Company2 m on m.wCompNo = e1.wCompNo
			--	inner join mSettlePeriod p on e1.wPeriodCodeIn = p.wPeriodCodeIn			
			--	left Join
			--		(Select bs.wBFRID, SUM(bs.wAmount) as wTotSetAmt 
			--		 From (Select distinct wBFRID From @sBFList) as b 
			--			inner join eBFTranSettle bs on bs.wBFRID = b.wBFRID
			--			inner join eBFTran m on m.RowID = bs.wSettleRID
			--			inner join mSettlePeriod p on p.wPeriodCodeIn = m.wPeriodCodeIn 					
			--		where (wYear < @pYear Or (wYear = @pYear And wMonth <@pMonth))
			--		Group by bs.wBFRID 
			--		) as s on s.wBFRID = e.wBFRID 		
	END	
	-----------------------------------------------------------------------------------------
	Select wAgentCode, wAgentName, wAgentCode_Display, wCompName, wCageCName,
		wInAmt, wTotSetAmt, wBalAmt, wYearMth, wRemark, wCurrCode,wExpGroup
		From @sBFList
		Order by wAgentCode, wCompNo, wCageCName, wBFYearMth, wSettleRID

	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList

	  IF OBJECT_ID('tempdb..#sAllBFTran') IS NOT NULL
		DROP TABLE #sAllBFTran;
END
GO
