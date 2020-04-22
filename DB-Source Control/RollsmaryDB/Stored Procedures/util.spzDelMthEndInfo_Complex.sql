SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[spzDelMthEndInfo_Complex]
(
	/*		
		-- Preview
		exec util.spzDelMthEndInfo_Complex null, null, 0, '201601', '', '', '', 'N'
		exec util.spzDelMthEndInfo_Complex null, null, 0, '201601', '1000010018', '', '', 'N'
		-- Process
		exec util.spzDelMthEndInfo_Complex null, null, 0, '201601', '', '', '', 'Y'
		exec util.spzDelMthEndInfo_Complex null, null, 0, '201601', '1000010018', '', '', 'Y'

		DECLARE	@return_value int,
				@pRtnCode int,
				@pErrMessage nvarchar(2000)				

		EXEC	@return_value = [util].spzDelMthEndInfo_Complex
				@pRtnCode = @pRtnCode OUTPUT,
				@pErrMessage = @pErrMessage OUTPUT,
				@pCompNo = 0,
				@pYearMth = '201601',
				@pAgentCodeIn = '',
				@pLineGrp = '',
				@pLocationGrp = '',
				@pProcessDel = 'Y'

		SELECT	@pRtnCode as N'@pRtnCode',
				@pErrMessage as N'@pErrMessage'

		SELECT	'Return Value' = @return_value
	GO
	*/
	@pRtnCode int output,
	@pErrMessage nvarchar(2000) output,
	@pCompNo int,
	@pYearMth varchar(6),
	@pAgentCodeIn varchar(14),
	@pLineGrp nvarchar(10),
	@pLocationGrp varchar(15) ='',
	@pProcessDel varchar(1) =''		-- Y/N
)
AS
BEGIN
	SET NOCOUNT ON 
	SET XACT_ABORT ON  --  automatically rolls back the current transaction when a Transact-SQL statement raises a run-time error
	DECLARE @sLineGrpLst TABLE
    (
        wLineGrp nvarchar(10)
    );
	CREATE TABLE #sSettleTranNoLst
	(		
		wSettleTranNo	varchar(14)
	)
	--------------------------------------------------------------------------------------------
	-- Get SettleTranNoLst
	Insert into #sSettleTranNoLst (wSettleTranNo)
		Select e.wSettleTranNo
		FROM eSettleTran e with (nolock)
		where 
			(@pAgentCodeIn ='' Or e.wAgentCodeIn =@pAgentCodeIn)
			And (@pLocationGrp ='' Or e.wLocationGrp = @pLocationGrp)
			And (@pCompNo = 0 Or e.wCompNo = @pCompNo)
			And wYearMth =@pYearMth 
			And e.wSettleLineGrp = @pLineGrp		
		group by wSettleTranNo 
--Select * from #sSettleTranNoLst
	--------------------------------------------------------------------------------------------
	DECLARE @sCompNoMain int
	--DECLARE @sSettleTranNo varchar(14),
	SET @sCompNoMain = (CASE WHEN @pCompNo !=0 THEN @pCompNo ELSE 10 END)
	--Set @sSettleTranNo = CAST(@sCompNoMain as nvarchar(2)) + '_' + @pYearMth + '_M' + @pLineGrp; 
	----------------------------------------------------------------------------------------
	-- Skip all trigger
	declare @sContext_info varbinary(128)
	set @sContext_info = cast('skipTableLog' as varbinary(128))
	set Context_info @sContext_info
	----------------------------------------------------------------------------------------	
	--- Checking before delete
	declare @sNextYearMth varchar(6)
	SET @sNextYearMth = Convert(varchar(6), dateadd(month, 1, Convert(Date, SUBSTRING(@pYearMth, 1,4) +'/'+ SUBSTRING(@pYearMth,5,2) + '/1')), 112)
	----------------------------
	IF ((@pLocationGrp !='' Or @pCompNo != 0) And @pLineGrp ='') BEGIN -- 是 SunCity, @pLocationGrp must be empty, @pCompNo must be zero
		set @pRtnCode = 1
		set @pErrMessage = N'Sucity 月結, @pLocationGrp must be empty, @pCompNo must be zero'
		GOTO SPReturn;
	END
	IF (@pLineGrp !='') BEGIN -- For SunCity Complex 月結 Only
		set @pRtnCode = 1
		set @pErrMessage = N'For SunCity Complex 月結 Only'
		GOTO SPReturn;
	END
	--------------------------
	IF (@pProcessDel = 'Y') BEGIN
		--IF (@pLocationGrp = 'mac01' And @pLineGrp = '') BEGIN
		--	if (Select count(*) from eSettleTran Where wLocationGrp != @pLocationGrp And wSettleLineGrp = @pLineGrp And wYearMth = @pYearMth) > 0 begin
		--		set @pRtnCode = 1
		--		set @pErrMessage = N'必需先刪除海外結算, 澳門積分被海外使用中'
		--		GOTO SPReturn;
		--	end
		--END
		--IF (@pLocationGrp != '') BEGIN
		--	IF (Select count(*) from eSettleTran t
		--		Where t.wLocationGrp = @pLocationGrp And t.wYearMth = @pYearMth And t.wSettleLineGrp=@pLineGrp And t.wCompNo != @pCompNo) > 0 BEGIN
		--	SET @pRtnCode = 2
		--	SET @pErrMessage= N'用戶的公司不同於月結公司,不能移除'
		--	GOTO SPReturn;		
		--END
		---
		IF (Select count(*) from eSettleTran t
				Where t.wSettleTranNo In (Select wSettleTranNo From #sSettleTranNoLst) And t.wStatus Not In ('O','X')) > 0 BEGIN
			SET @pRtnCode = 1
			SET @pErrMessage= N'Month End Record already Complete or Cancel (已出糧)'
			--raiserror ('Month End Record already Complete or Cancel (已出糧)', 11, 1);
			GOTO SPReturn;
		END
		IF (Select count(*) from eSettleTran t
				Where t.wSettleTranNo In (Select wSettleTranNo From #sSettleTranNoLst)) = 0 BEGIN
			SET @pRtnCode = 1
			SET @pErrMessage= N'Month End Not Existed (月結不存在)'
			--raiserror ('Month End Record already Complete or Cancel (已出糧 or 取消)', 11, 1);
			GOTO SPReturn;
		END
		---
		IF (Select count(*) from eBFTran t
			 Where t.wSettleTranNo In (Select wSettleTranNo From #sSettleTranNoLst) And t.wActionType ='' And t.wItemGrp ='BFEXP' And t.wTotSetAmt <> 0) > 0 BEGIN
			SET @pRtnCode = 3
			SET @pErrMessage='BF Exp Record already Settled'
			--raiserror ('BF Exp Record already Settled', 11, 1);
			GOTO SPReturn;
		END
		IF (Select count(*) from eBFTran t
			 Where t.wSettleTranNo In (Select wSettleTranNo From #sSettleTranNoLst) And t.wActionType ='' And t.wItemGrp ='DRINK' And t.wTotSetAmt <> 0) > 0 BEGIN
			 SET @pRtnCode = 4
			 SET @pErrMessage='BF DRINK Record already Settled'
			--raiserror ('BF DRINK Record already Settled', 11, 1);
			GOTO SPReturn;
		END
		IF (Select count(*) from eSettleTran t Where t.wSettleLineGrp = @pLineGrp And t.wYearMth = @sNextYearMth) >0 BEGIN
			--raiserror ('Next Month End Record already Exist', 11, 1);return;
			 SET @pRtnCode = 5
			 SET @pErrMessage='Next Month End Record already Exist'
			 GOTO SPReturn;
		END
	END
	
	--------------------------------------------------------------------------------------------	
	Declare @sInclude smallint	
	---
	IF (@pLineGrp = '')
	BEGIN
		SET @sInclude = 0;
		INSERT INTO @sLineGrpLst
			Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @pYearMth, @pLocationGrp) Where wLineGrp != '';
	END
	ELSE
	BEGIN
		SET @sInclude = 1;
		INSERT INTO @sLineGrpLst SELECT @pLineGrp
	END	
/********************		
select * from @sLineGrpLst	
********************/

	--------------------------------------------------------------------------------------------	
	IF (@pProcessDel = 'N')
	BEGIN
		--- Settle Tran (Header And Detail)
		Select 'eSettleTran', COUNT(*), Sum(CASE WHEN s.wStatus!='O' THEN 1 ELSE 0 END) as wSettleCount 
			From eSettleTran s
				Left Join mAgent a on a.wAgentCodeIn = s.wAgentCodeIn
			Where s.wSettleTranNo In (Select wSettleTranNo From #sSettleTranNoLst)
				And (@pAgentCodeIn = '' Or s.wAgentCodeIn=@pAgentCodeIn)	
				And s.wStatus!='X'
		union all	
		--- Settle Tran (Header And Detail)
		Select 'eSettleTranDtl', COUNT(*), 0 as wSettleCount 
			From eSettleTranDtl s
				Left Join mAgent a on a.wAgentCodeIn = s.wAgentCodeIn
			Where s.wSettleTranNo In (Select wSettleTranNo From #sSettleTranNoLst)
				And (@pAgentCodeIn = '' Or s.wAgentCodeIn=@pAgentCodeIn)
		union all
		--- Settle Tran (Summary)
		Select 'eSettleTranDtlSum', COUNT(*), 0 as wSettleCount 
			From eSettleTranDtlSum su
				inner join eSettleTran s on s.wSettleTranNo=su.wSettleTranNo And s.wAgentCodeIn=su.wAgentCodeIn
				Left Join mAgent a on a.wAgentCodeIn = s.wAgentCodeIn
			Where su.wSettleTranNo In (Select wSettleTranNo From #sSettleTranNoLst)
				And (@pAgentCodeIn = '' Or su.wAgentCodeIn=@pAgentCodeIn)
		union all
		--- BF Exp & Settle
		Select 'eBFTran_EXP', COUNT(*), Sum(CASE WHEN t.wTotSetAmt <> 0 THEN 1 ELSE 0 END) as wSettleCount  
			from eBFTran t
				Left Join mAgent a on a.wAgentCodeIn = t.wAgentCodeIn
			Where t.wSettleTranNo In (Select wSettleTranNo From #sSettleTranNoLst) 
				And t.wActionType ='' And t.wItemGrp ='BFEXP' 
				And (@pAgentCodeIn = '' Or t.wAgentCodeIn=@pAgentCodeIn)
		union all
		Select 'eBFTran_EXPSET', COUNT(*), 0 as wSettleCount  
			from eBFTran t
				Left Join mAgent a on a.wAgentCodeIn = t.wAgentCodeIn
			Where t.wSettleTranNo In (Select wSettleTranNo From #sSettleTranNoLst)
				And wActionType ='ADJ' And wItemGrp ='BFEXP' 
				And (@pAgentCodeIn = '' Or t.wAgentCodeIn=@pAgentCodeIn)
		union all
		Select 'eBFTranSettle', COUNT(*), 0 as wSettleCount  
			from eBFTranSettle s 
				LEft Join eBFTran t on s.wSettleRID=t.RowID 
				Left Join mAgent a on a.wAgentCodeIn = t.wAgentCodeIn
			Where t.wSettleTranNo In (Select wSettleTranNo From #sSettleTranNoLst) 
				And t.wItemGrp = 'BFEXP'
				And (@pAgentCodeIn = '' Or t.wAgentCodeIn=@pAgentCodeIn)
		union all
		--- Drink & Settle
		Select 'eBFTran_DRINK', COUNT(*), Sum(CASE WHEN t.wTotSetAmt <> 0 THEN 1 ELSE 0 END) as wSettleCount  
			From eBFTran t
				Left Join mAgent a on a.wAgentCodeIn = t.wAgentCodeIn
			Where t.wSettleTranNo In (Select wSettleTranNo From #sSettleTranNoLst)
				And wActionType ='' And wItemGrp ='DRINK' 
				And (@pAgentCodeIn = '' Or t.wAgentCodeIn=@pAgentCodeIn)
		union all
		Select 'eBFTran_DRINKSET', COUNT(*), 0 as wSettleCount 
			from eBFTran t 
				Left Join mAgent a on a.wAgentCodeIn = t.wAgentCodeIn
			Where t.wSettleTranNo In (Select wSettleTranNo From #sSettleTranNoLst)
				And wActionType ='ADJ' And wItemGrp ='DRINK' 
				And (@pAgentCodeIn = '' Or t.wAgentCodeIn=@pAgentCodeIn)
		union all
		Select 'eBFTranSettle', COUNT(*), 0 as wSettleCount 
			from eBFTranSettle s 
				LEft Join eBFTran t on s.wSettleRID=t.RowID 
				Left Join mAgent a on a.wAgentCodeIn = t.wAgentCodeIn
			Where t.wSettleTranNo In (Select wSettleTranNo From #sSettleTranNoLst)
				And t.wItemGrp = 'DRINK' 
				And (@pAgentCodeIn = '' Or t.wAgentCodeIn=@pAgentCodeIn)	
		union all
		--- IOU Penalty
		Select 'eIOUPenalty', COUNT(*), 0 as wSettleCount  
			From eIOUPenalty t
				Left Join mAgent a on a.wAgentCodeIn = t.wAgentCodeIn
			Where t.wSettleTranNo In (Select wSettleTranNo From #sSettleTranNoLst)
				And wActionType ='ADJ' 
				And (@pAgentCodeIn = '' Or t.wAgentCodeIn=@pAgentCodeIn)				
			union all
		Select 'eIOUPenaltySettle', COUNT(*), 0 as wSettleCount 
			From eIOUPenaltySettle s 
				Left Join eIOUPenalty t on s.wSettleRID=t.RowID 
				Left Join mAgent a on a.wAgentCodeIn = t.wAgentCodeIn	
			Where t.wSettleTranNo In (Select wSettleTranNo From #sSettleTranNoLst)
				And (@pAgentCodeIn = '' Or t.wAgentCodeIn=@pAgentCodeIn)
			union all
		--- IOU Bonus Detail
		Select 'eIOUBonusDtl', COUNT(*), 0 as wSettleCount 
			From eIOUBonusDtl t
				Left Join mAgent a on a.wAgentCodeIn = t.wAgentCodeIn_Gain
			Where t.wSettleTranNo In (Select wSettleTranNo From #sSettleTranNoLst)
				And (@pAgentCodeIn = '' Or t.wAgentCodeIn_Gain=@pAgentCodeIn)
			union all
		--- Bonus Points Settle
		Select 'eBonusPointsSettle', COUNT(*), 0 as wSettleCount 
			From eBonusPointsSettle t
				Left Join eBonusPoints p on p.RowID = t.wBonusRID
				Left Join mAgent a on a.wAgentCodeIn = p.wAgentCodeIn
			Where t.wSettleTranNo In (Select wSettleTranNo From #sSettleTranNoLst)
				And (@pAgentCodeIn = '' Or p.wAgentCodeIn=@pAgentCodeIn)
			UNION all
		--- Settle BPointPay
		Select 'eSettleTranBPointPay', COUNT(*), 0 as wSettleCount 
			From eSettleTranBPointPay t
				Left Join mAgent a on a.wAgentCodeIn = t.wToAgentCodeIn
			Where t.wSettleTranNo In (Select wSettleTranNo From #sSettleTranNoLst)
				And (@pAgentCodeIn = '' Or t.wToAgentCodeIn=@pAgentCodeIn)
		---
		SET @pRtnCode = 0
		SET @pErrMessage=''
	END
	ELSE IF (@pProcessDel = 'Y')
	BEGIN
		BEGIN TRY
			BEGIN TRAN
			------------------------------------------------------------------------------------------------------------
			--- BF Drink
			Delete from s From eBFTranSettle s Left Join eBFTran t on s.wSettleRID=t.RowID	Where t.RowID is null		
			Delete from s From eBFTranSettle s 
				Left Join eBFTran t on s.wSettleRID=t.RowID 
				Left Join mAgent a on a.wAgentCodeIn = t.wAgentCodeIn
				Left Join @sLineGrpLst g on g.wLineGrp In (a.wLineGrp, a.wViewGrp)
				Where t.wSettleTranNo In (Select wSettleTranNo From #sSettleTranNoLst)
					And (@pAgentCodeIn = '' Or t.wAgentCodeIn=@pAgentCodeIn)	
					And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))						
			Delete from t From eBFTran t 
				Left Join mAgent a on a.wAgentCodeIn = t.wAgentCodeIn
				Left Join @sLineGrpLst g on g.wLineGrp In (a.wLineGrp, a.wViewGrp)
				Where t.wSettleTranNo In (Select wSettleTranNo From #sSettleTranNoLst)
					And (@pAgentCodeIn = '' Or t.wAgentCodeIn=@pAgentCodeIn)	
					And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
			---
			Update t Set wTotSetAmt=isnull(s.wTotSetAmt,0), wLastSettleDate=isnull(s.wLastSettleDate,null),
						 wStatus = (CASE WHEN wInAmt=isnull(s.wTotSetAmt,0) THEN 'C' ELSE 'O' END)
				From eBFTran t
					Left Join 
						(Select z.wBFRID, SUM(z.wAmount) as wTotSetAmt, MAX(t.wDate) as wLastSettleDate 
							From eBFTranSettle z 
							Left Join eBFTran t on t.RowID=z.wSettleRID 
							Group by z.wBFRID) as s
					on s.wBFRID = t.RowID
				Where t.wActionType = '' And ((t.wTotSetAmt is null or t.wTotSetAmt<>isnull(s.wTotSetAmt,0)) or 
										     (isnull(t.wLastSettleDate,GETDATE())<>isnull(s.wLastSettleDate,GETDATE())));
			------------------------------------------------------------------------------------------------------------
			--- IOU Penalty
			Delete from s From eIOUPenaltySettle s Left Join eIOUPenalty t on s.wSettleRID=t.RowID	Where t.RowID is null
			Delete from s From eIOUPenaltySettle s 
				Left Join eIOUPenalty t on s.wSettleRID=t.RowID
				Left Join mAgent a on a.wAgentCodeIn = t.wAgentCodeIn
				Left Join @sLineGrpLst g on g.wLineGrp In (a.wLineGrp, a.wViewGrp)		
				Where t.wSettleTranNo In (Select wSettleTranNo From #sSettleTranNoLst)
					And (@pAgentCodeIn = '' Or t.wAgentCodeIn=@pAgentCodeIn)	
					And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))				
			Delete from t From eIOUPenalty t 
				Left Join mAgent a on a.wAgentCodeIn = t.wAgentCodeIn
				Left Join @sLineGrpLst g on g.wLineGrp In (a.wLineGrp, a.wViewGrp)	
			Where t.wSettleTranNo In (Select wSettleTranNo From #sSettleTranNoLst)
					And (@pAgentCodeIn = '' Or t.wAgentCodeIn=@pAgentCodeIn)	
					And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))			
			---
			Update t Set wTotSettleAmt=isnull(s.wTotSetAmt,0), wLastSettleDate=isnull(s.wLastSettleDate, null),
						 wStatus = (CASE WHEN wInAmt=isnull(s.wTotSetAmt,0) THEN 'C' ELSE 'O' END)
				From eIOUPenalty t
					Left Join 
						(Select s.wPenaltyRID, SUM(s.wAmount) as wTotSetAmt, MAX(t.wDate) as wLastSettleDate 
							From eIOUPenaltySettle s 
							Left Join eIOUPenalty t on t.RowID=s.wSettleRID 
							Group by s.wPenaltyRID) as s
					on s.wPenaltyRID = t.RowID
				Where t.wActionType = '' And ((t.wTotSettleAmt is null or t.wTotSettleAmt<>isnull(s.wTotSetAmt,0)) or 
										     (isnull(t.wLastSettleDate,GETDATE())<>isnull(s.wLastSettleDate,GETDATE())));
			------------------------------------------------------------------------------------------------------------
			--- IOU Bonus Detail
			Delete from t From eIOUBonusDtl t 
					Left Join mAgent a on a.wAgentCodeIn = t.wAgentCodeIn_Gain
					Left Join @sLineGrpLst g on g.wLineGrp In (a.wLineGrp, a.wViewGrp)	
				Where t.wYearMth_Create = @pYearMth 
					And t.wSettleTranNo In (Select wSettleTranNo From #sSettleTranNoLst)
					And (@pAgentCodeIn = '' Or t.wAgentCodeIn_Gain=@pAgentCodeIn)	
					And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null));
			---
			Update eIOUBonusDtl Set wSettleTranNo ='' 
				Where wYearMth_Create != @pYearMth 
					And wSettleTranNo In (Select wSettleTranNo From #sSettleTranNoLst)
			------------------------------------------------------------------------------------------------------------		
			--- Bonus Points Settle
			Delete from t From eBonusPointsSettle t 
					Left Join eBonusPoints p on p.RowID = t.wBonusRID
					Left Join mAgent a on a.wAgentCodeIn = p.wAgentCodeIn
					Left Join @sLineGrpLst g on g.wLineGrp In (a.wLineGrp, a.wViewGrp)
				Where t.wSettleTranNo In (Select wSettleTranNo From #sSettleTranNoLst)
					And (@pAgentCodeIn = '' Or p.wAgentCodeIn=@pAgentCodeIn)	
					And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null));
			---
			Update p Set wSettlePoints=isnull(s.wTotSetPoints,0)
				From eBonusPoints p
					Left Join 
						(Select s.wBonusRID, SUM(s.wAmount) as wTotSetPoints From eBonusPointsSettle s 
							Group by s.wBonusRID) as s
					on s.wBonusRID = p.RowID
				Where (p.wSettlePoints is null or (p.wSettlePoints <> isnull(s.wTotSetPoints,0))) 
			------------------------------------------------------------------------------------------------------------		
			/* 未coding
			--- Settle BPointPay
			Delete from t From eSettleTranBPointPay t 					
					Left Join mAgent a on a.wAgentCodeIn = t.wToAgentCodeIn
					Left Join @sLineGrpLst g on g.wLineGrp In (a.wLineGrp, a.wViewGrp)
				Where t.wSettleTranNo In (Select wSettleTranNo From #sSettleTranNoLst)
					And (@pAgentCodeIn = '' Or t.wToAgentCodeIn=@pAgentCodeIn)	
					And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null));
			---
			-- Need reverse process spa.SetProcessMthEndSettleBPoint
			*/
			------------------------------------------------------------------------------------------------------------					
			--- Settlement Detail
			Delete from su From eSettleTranDtlSum su
				inner join eSettleTran t on t.wSettleTranNo=su.wSettleTranNo And t.wAgentCodeIn=su.wAgentCodeIn
				--Left Join mAgent a on a.wAgentCodeIn = t.wAgentCodeIn
				--Left Join @sLineGrpLst g on g.wLineGrp In (a.wLineGrp, a.wViewGrp)		
			 Where su.wSettleTranNo In (Select wSettleTranNo From #sSettleTranNoLst)
					And t.wSettleLineGrp=@pLineGrp;					
					--And (@pAgentCodeIn = '' Or t.wAgentCodeIn=@pAgentCodeIn)	
					--And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
			------------------------------------------------------------------------------------------------------------					
			--- Settlement Detail
			Delete from t From eSettleTranDtl t
				--Left Join mAgent a on a.wAgentCodeIn = t.wAgentCodeIn
				--Left Join @sLineGrpLst g on g.wLineGrp In (a.wLineGrp, a.wViewGrp)		
			 Where t.wSettleTranNo In (Select wSettleTranNo From #sSettleTranNoLst)
					And t.wSettleLineGrp=@pLineGrp;
					--And (@pAgentCodeIn = '' Or t.wAgentCodeIn=@pAgentCodeIn)	
					--And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
			------------------------------------------------------------------------------------------------------------
			--- Settlement
			Delete from t From eSettleTran t
				--Left Join mAgent a on a.wAgentCodeIn = t.wAgentCodeIn
				--Left Join @sLineGrpLst g on g.wLineGrp In (a.wLineGrp, a.wViewGrp)				
			 Where t.wSettleTranNo In (Select wSettleTranNo From #sSettleTranNoLst)
					And t.wSettleLineGrp=@pLineGrp;
					--And (@pAgentCodeIn = '' Or t.wAgentCodeIn=@pAgentCodeIn)	
					--And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
			------------------------------------------------------------------------------------------------------------			
			COMMIT;	
			SET @pRtnCode = 0
			SET @pErrMessage=''
		END TRY
		BEGIN CATCH
			if @@TRANCOUNT <> 0 ROLLBACK;
			SET @pRtnCode = 6
		END CATCH			
	END

SPReturn:
	Select @pRtnCode, @pErrMessage	--- for sp test
	--------------------------------------------------------------------------------------------	
	/*
	--
	Select COUNT(*), SUM(s.wCommissionCutoff) as wTotComm 
		from eSettleTran s Where s.wTranType ='H' And s.wSettleTranNo ='10_201206_M'
	--- BF Exp & Settle		
	Select COUNT(*), SUM((CASE WHEN s.wCommissionCutOff <0 THEN s.wCommissionCutOff ELSE 0 END)*-1) as wExpRemain, 
		sum(s.wBFExpDeduct) as wBFExpDeduct from eSettleTran s 
		Where s.wTranType ='H' And s.wSettleTranNo ='10_201206_M'
	Select COUNT(*), SUM((CASE WHEN s.wActionType ='' THEN s.wInAmt ELSE 0 END)) as wExpRemain,
		SUM((CASE WHEN s.wActionType ='ADJ' THEN s.wOutAmt ELSE 0 END)) as wBFExpDeduct
		From eBFTran s Where s.wSettleTranNo ='10_201206_M' and s.wItemGrp='BFEXP'
	Select SUM(s.wAmount) as wBFExpDeduct from eBFTranSettle s Left Join eBFTran t on t.RowID=s.wSettleRID 
		Where t.wSettleTranNo ='10_201206_M' And t.wItemGrp='BFEXP' And t.wActionType='ADJ'
	Select s.*, g.wTotSet from eBFTran s Left Join
		(Select wSettleRID, SUM(t.wAmount) as wTotSet from  eBFTranSettle t Left Join eBFTran s on t.wSettleRID=s.RowID 
			Where s.wSettleTranNo ='10_201206_M' And s.wItemGrp='BFEXP'
			And s.wActionType ='ADJ' Group by wSettleRID) as g on g.wSettleRID=s.RowID
		Where s.wSettleTranNo ='10_201206_M' And s.wItemGrp='BFEXP'
			And s.wActionType ='ADJ' And s.wOutAmt <> ISNULL(g.wTotSet,0)
	--- BF Drink & Settle	
	Select COUNT(*), SUM(s.wDrinkRemain) as wTotDrinkRemain, sum(s.wBFDrinkDeduct) as wBFDrinkDeduct from eSettleTran s 
		Where s.wTranType ='H' And s.wSettleTranNo ='10_201206_M'
	Select COUNT(*), SUM((CASE WHEN SUBSTRING(s.wPeriodCodeIn,4,6)<'201206' THEN s.wInAmt ELSE 0 END)) as wBFDrink,
		SUM((CASE WHEN SUBSTRING(s.wPeriodCodeIn,4,6)<'201206' And wExpirePeriod>'201206' THEN s.wInAmt-s.wTotSetAmt ELSE 0 END)) as wBFDrinkRemain,
		SUM((CASE WHEN s.wSettleTranNo ='10_201206_M' And wExpirePeriod>'201206' THEN s.wInAmt ELSE 0 END)) as wDrinkRemain, 
		SUM((CASE WHEN wExpirePeriod>'201206' THEN s.wInAmt-s.wTotSetAmt ELSE 0 END)) as wTotDrinkRemain
		From eBFTran s Where s.wItemGrp='DRINK' And s.wActionType ='' And s.wExpirePeriod >= '201206'
	Select COUNT(*), SUM((CASE WHEN s.wActionType ='' THEN s.wInAmt ELSE 0 END)) as wDrinkRemain,
		SUM((CASE WHEN s.wActionType ='ADJ' THEN s.wOutAmt ELSE 0 END)) as wDrinkDeduct
		From eBFTran s Where s.wSettleTranNo ='10_201206_M' and s.wItemGrp='DRINK'
	Select SUM(s.wAmount) as wDrinkDeduct from eBFTranSettle s Left Join eBFTran t on t.RowID=s.wSettleRID 
		Where t.wSettleTranNo ='10_201206_M' And t.wItemGrp='DRINK' And t.wActionType='ADJ'
	Select s.*, g.wTotSet from eBFTran s Left Join
		(Select wSettleRID, SUM(t.wAmount) as wTotSet from  eBFTranSettle t Left Join eBFTran s on t.wSettleRID=s.RowID 
			Where s.wSettleTranNo ='10_201206_M' And s.wItemGrp='DRINK'
			And s.wActionType ='ADJ' Group by wSettleRID) as g on g.wSettleRID=s.RowID
		Where s.wSettleTranNo ='10_201206_M' And s.wItemGrp='DRINK'
			And s.wActionType ='ADJ' And s.wOutAmt <> ISNULL(g.wTotSet,0)
	--- IOU Penalty
	Select COUNT(*), SUM(s.wPenaltyDeduct) as wPenaltyDeduct from eSettleTran s 
		Where s.wTranType ='H' And s.wSettleTranNo ='10_201206_M'	
	Select COUNT(*), SUM(s.wOutAmt) as wPenaltyDeduct 
		From eIOUPenalty s Where s.wSettleTranNo ='10_201206_M' And s.wActionType ='ADJ'
	Select SUM(s.wAmount) as wPenaltyDeduct from eIOUPenaltySettle s Left Join eIOUPenalty t on t.RowID=s.wSettleRID 
		Where t.wSettleTranNo ='10_201206_M' And t.wActionType='ADJ'
	Select s.*, g.wTotSet from eIOUPenalty s Left Join
		(Select wSettleRID, SUM(t.wAmount) as wTotSet from eIOUPenaltySettle t Left Join eIOUPenalty s on t.wSettleRID=s.RowID 
			Where s.wSettleTranNo ='10_201206_M'
			And s.wActionType ='ADJ' Group by wSettleRID) as g on g.wSettleRID=s.RowID
		Where s.wSettleTranNo ='10_201206_M' 
			And s.wActionType ='ADJ' And s.wOutAmt <> ISNULL(g.wTotSet,0)
	*/
END




GO
