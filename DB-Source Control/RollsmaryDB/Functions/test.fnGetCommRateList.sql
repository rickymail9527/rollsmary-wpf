SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE FUNCTION [test].[fnGetCommRateList]
(	
	/*
		Select * from dbo.fnGetCommRateList(0, '201304', '1000010180', '', '', 'Y')	
		Select * from dbo.fnGetCommRateList(0, '201301', '1000010180', '', '01', 'Y')	
		Select * from dbo.fnGetCommRateList(0, '201301', '1000010180', '1000010180', '', 'N')	
		Select * from dbo.fnGetCommRateList(0, '201301', '1000010180', '', 'mac01', 'N')
		Select * from dbo.fnGetCommRateList(0, '201410', '', '', 'philip02', 'N')
		Select * from dbo.fnGetCommRateList(0, '201304', '', '', '', 'Y')
		Select * from dbo.fnGetCommRateList(0, '201505', '', '', 'mac01', 'N')
		exec spqGetCommRate 0, '201208', '1000010180', '', '', 'Y'
		exec spqGetCommRate 0, '201301', '', '', 'mac01', 'N'
		exec spqGetCommRate 0, '201304', '', '', 'mac01', 'N'
	*/
	@pCompNo int,
    @pYearMth varchar(6),
    @pAgentCodeIn varchar(14),	
	@pDnAgentCodeIn varchar(14), -- 如果有入下線, 就指定睇一個下線既數,
	@pLocationGrp varchar(15) = '',	-- ''- for all locationGrp
	@pGetAll varchar(2)
)
RETURNS
@sRateList Table
    (
    	wCompNo int,
    	wRollTypeCode varchar(5),
		wPlayType varchar(10),
		wChipCode varchar(10),
		wCurrCode varchar(3),		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wCommRate NUMERIC(18,6) default 0,
		wDrinkRate NUMERIC(18,6) default 0
    )
AS
BEGIN
	/*
		remark: if @pWithDownline ='Y' (include Downline)
		1. if @pGetAll ='N' And @pAgentCodeIn ='', get Setting which have rolling Tran at @pYearMth Period
		2. if @pGetAll ='N' And @pAgentCodeIn !='', get Setting which have rolling Tran at @pYearMth Period and related to @pAgentCodeIn 
		3. if @pGetAll ='NT' And @pAgentCodeIn !='', get Setting which have rolling Tran at @pYearMth Period and @pAgentCodeIn 's And 下線 Tree List 
		4. if @pGetAll ='Y', get all Setting base on condition
		5. if @pGetAll ='Y' And @pAgentCodeIn !='', get all Setting base on condition and related to @pAgentCodeIn
		
		** use variable table, it become very slow don't know why
		** not allow to use Temp Table at function
		** can't use where @pCompNo =0 or wCompNo=@pCompNo, it become very slow, and need to handle split
	*/
    DECLARE @sCompList Table 
    (
    	wCompNo int 	
    );
    DECLARE @sAgentList Table 
    (
		wCompNo int,
    	wAgentCodeIn varchar(14),
    	wRollTypeCode varchar(2)
    );
	DECLARE @sIOUBonus Table 
    (	            
		wRid bigint not null,
        wRollTranNo varchar(14), 
        wHoldAgentCodeIn varchar(14), 
        wStatus varchar(2),
        wPartialPercentage numeric(16,6) null default 0,
        wBonusRate numeric(18,6) null default 0
        UNIQUE Clustered (wRollTranNo)
    );
    DECLARE @sSettleItemSet Table
    (
		[RowID] [bigint] NOT NULL,
		[wItemSetCodeIn] [varchar](14) NOT NULL,
		[wCompNo] [int] NOT NULL,
		[wPeriodCodeIn] [varchar](14) NOT NULL,
		[wPlayType] [varchar](10) NULL,
		[wChipCode] [varchar](10) NULL,
		[wCurrCode] [varchar](3) NULL,		
		[wSettleType] [varchar](10) NOT NULL,
		[wType] [varchar](5) NULL,
		[wAgentCodeIn] [varchar](14) NULL,
		[wCompCodeIn] [varchar](10) NULL,
		[wAgentCodeIn01] [varchar](14) NULL,
		[wAgentCodeIn02] [varchar](14) NULL,
		[wAgentCodeIn03] [varchar](14) NULL,
		[wAgentCodeIn04] [varchar](14) NULL,
		[wAgentCodeIn05] [varchar](14) NULL,
		[wAgentCodeIn06] [varchar](14) NULL,
		[wAgentCodeIn07] [varchar](14) NULL,
		[wAgentCodeIn08] [varchar](14) NULL,
		[wAgentCodeIn09] [varchar](14) NULL,
		[wAgentCodeIn10] [varchar](14) NULL,
		[wIntroducerCodeIn01] [varchar](14) NULL,
		[wIntroducerCodeIn02] [varchar](14) NULL,
		[wRollTypeCode] [varchar](10) NULL,
		[wCompCommRate] [float] NULL,
		[wCommRate01] [float] NULL,
		[wCommRate02] [float] NULL,
		[wCommRate03] [float] NULL,
		[wCommRate04] [float] NULL,
		[wCommRate05] [float] NULL,
		[wCommRate06] [float] NULL,
		[wCommRate07] [float] NULL,
		[wCommRate08] [float] NULL,
		[wCommRate09] [float] NULL,
		[wCommRate10] [float] NULL,
		[wIntroCommRate01] [float] NULL,
		[wIntroCommRate02] [float] NULL,
		[wCompDrinkRate] [float] NULL,
		[wDrinkRate01] [float] NULL,
		[wDrinkRate02] [float] NULL,
		[wDrinkRate03] [float] NULL,
		[wDrinkRate04] [float] NULL,
		[wDrinkRate05] [float] NULL,
		[wDrinkRate06] [float] NULL,
		[wDrinkRate07] [float] NULL,
		[wDrinkRate08] [float] NULL,
		[wDrinkRate09] [float] NULL,
		[wDrinkRate10] [float] NULL,
		[wIntroDrinkRate01] [float] NULL,
		[wIntroDrinkRate02] [float] NULL,
		[wLineGrp] nvarchar(10) Null,
		[wStatus] varchar(10) Null
	);
    --------------------------------------------------------------------------------------	
	Declare @sBase int, @sYear varchar(4), @sMonth varchar(2)
	SET @sBase = 10000;
	SET @sYear = left(@pYearMth ,4);
	SET @sMonth = substring(@pYearMth,5,2);	
	--------------------------------------------------------------------------------------
	IF (@pCompNo = 0)
	BEGIN
		Insert into @sCompList Select wCompNo From mCompany 
			Where (@pLocationGrp = '' Or wLocationGrp = @pLocationGrp)
	END
	ELSE
	BEGIN	
		Insert into @sCompList Select @pCompNo
	END	
	--------------------------------------------------------------------------------------	
	-- Get IOU Bonus Tran
	--Insert into @sIOUBonus
	--	Select RowID, wRollTranNo, wHoldAgentCodeIn, wStatus, wPartialPercentage, wDiffAmt From eIOUBonus
	--		Where (wStatus In ('C', 'I') and wCompleteYear = @sYear and wCompleteMonth = @sMonth) or wStatus = 'P'	
	--------------------------------------------------------------------------------------	
	IF (@pGetAll IN ('N','NT'))
	BEGIN
		IF (@pAgentCodeIn = '')
		BEGIN
			;with TmpAgentList as (
				Select rd.wCompNo, t.wAgentCodeIn, rr.wRollTypeCode
					From @sCompList c
						inner Join eRollTranDtl rd on rd.wCompNo = c.wCompNo
						inner Join eRollTran t on t.wCompNo=rd.wCompNo And t.wTranNo=rd.wTranNo
						inner Join eRollTranDtlRatio rr on rr.wReferRID = rd.RowID	
						--Left Join @sIOUBonus b on b.wRollTranNo = t.wTranNo								
					Where rd.wYear = @sYear And rd.wMonth = @sMonth
						  --And rr.wRollRatio !=0 --And b.wRid is null
						  --AND ISNULL(t.wShowType,'') in ('','BX')	
						  AND ((rr.wRollRatio !=0 AND ISNULL(t.wShowType,'') in (''))
									Or ISNULL(t.wShowType,'') in ('BX','B','BG'))				  
					Group by rd.wCompNo, t.wAgentCodeIn, rr.wRollTypeCode --Having (SUM(rr.wRollRatio)<>0 or b.wRid is not null)
			)
			Insert into @sSettleItemSet
				Select v.RowID, v.wItemSetCodeIn, v.wCompNo, v.wPeriodCodeIn, isnull(v.wPlayType,''), v.wChipCode, v.wCurrCode, v.wSettleType, v.wType, v.wAgentCodeIn, v.wCompCodeIn, 
						v.wAgentCodeIn01, v.wAgentCodeIn02, v.wAgentCodeIn03, v.wAgentCodeIn04, v.wAgentCodeIn05, v.wAgentCodeIn06, v.wAgentCodeIn07, 
						v.wAgentCodeIn08, v.wAgentCodeIn09, v.wAgentCodeIn10, 
						v.wIntroducerCodeIn01, v.wIntroducerCodeIn02, v.wRollTypeCode, v.wCompCommRate, 
						v.wCommRate01, v.wCommRate02, v.wCommRate03, v.wCommRate04, v.wCommRate05, v.wCommRate06, v.wCommRate07, 
						v.wCommRate08, v.wCommRate09, v.wCommRate10, 
						v.wIntroCommRate01, v.wIntroCommRate02, v.wCompDrinkRate, 
						v.wDrinkRate01, v.wDrinkRate02, v.wDrinkRate03, v.wDrinkRate04, v.wDrinkRate05, v.wDrinkRate06, v.wDrinkRate07, 
						v.wDrinkRate08, v.wDrinkRate09, v.wDrinkRate10, 
						v.wIntroDrinkRate01, v.wIntroDrinkRate02,
						v.wLineGrp, v.wStatus
				From TmpAgentList as r
					inner Join eSettleItemSet v on v.wCompNo = r.wCompNo And v.wRollTypeCode = r.wRollTypeCode And v.wAgentCodeIn = r.wAgentCodeIn					
				Where v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth) 
					--	And v.wStatus='C'	
		END
		ELSE
		BEGIN
--/*
		Declare	@sSettleItemSetLevel_Temp Table
    (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14)
    )
		Insert into @sSettleItemSetLevel_Temp
				Select wAgentCodeIn, wLvlAgentCodeIn 
						from eSettleItemSetLevel s
					Where s.wEffectYearMth <= @pYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @pYearMth)
							And wLvlAgentCodeIn = @pAgentCodeIn
							And (@pDnAgentCodeIn = '' Or wAgentCodeIn = @pDnAgentCodeIn)
			--)
			;With TmpAgentList as (				
				Select rd.wCompNo, t.wAgentCodeIn, rr.wRollTypeCode
					From @sSettleItemSetLevel_Temp v			
						inner Join eRollTranDtl rd on rd.wAgentCodeIn = v.wAgentCodeIn						
						inner Join eRollTran t on t.wTranNo = rd.wTranNo						
						inner Join eRollTranDtlRatio rr on rr.wReferRID = rd.RowID						
						inner join @sCompList c on c.wCompNo = t.wCompNo
						--Left Join @sIOUBonus b on b.wRollTranNo = t.wTranNo	
					Where rd.wYear = @sYear And rd.wMonth = @sMonth
						  --AND rr.wRollRatio !=0
						  --AND ISNULL(t.wShowType,'') in ('','BX')
						  AND ((rr.wRollRatio !=0 AND ISNULL(t.wShowType,'') in (''))
									Or ISNULL(t.wShowType,'') in ('BX','B','BG'))
					Group by rd.wCompNo, t.wAgentCodeIn, rr.wRollTypeCode --, b.wRid Having (SUM(rr.wRollRatio)<>0 or b.wRid is not null)
			)	
			Insert into @sSettleItemSet 
				Select v.RowID, v.wItemSetCodeIn, v.wCompNo, v.wPeriodCodeIn, isnull(v.wPlayType,''), v.wChipCode, v.wCurrCode, v.wSettleType, v.wType, v.wAgentCodeIn, v.wCompCodeIn, 
						v.wAgentCodeIn01, v.wAgentCodeIn02, v.wAgentCodeIn03, v.wAgentCodeIn04, v.wAgentCodeIn05, v.wAgentCodeIn06, v.wAgentCodeIn07, 
						v.wAgentCodeIn08, v.wAgentCodeIn09, v.wAgentCodeIn10, 
						v.wIntroducerCodeIn01, v.wIntroducerCodeIn02, v.wRollTypeCode, v.wCompCommRate, 
						v.wCommRate01, v.wCommRate02, v.wCommRate03, v.wCommRate04, v.wCommRate05, v.wCommRate06, v.wCommRate07, 
						v.wCommRate08, v.wCommRate09, v.wCommRate10, 
						v.wIntroCommRate01, v.wIntroCommRate02, v.wCompDrinkRate, 
						v.wDrinkRate01, v.wDrinkRate02, v.wDrinkRate03, v.wDrinkRate04, v.wDrinkRate05, v.wDrinkRate06, v.wDrinkRate07, 
						v.wDrinkRate08, v.wDrinkRate09, v.wDrinkRate10, 
						v.wIntroDrinkRate01, v.wIntroDrinkRate02,
						v.wLineGrp, v.wStatus
				From TmpAgentList as r
					inner Join eSettleItemSet v on v.wCompNo = r.wCompNo And v.wRollTypeCode = r.wRollTypeCode And v.wAgentCodeIn = r.wAgentCodeIn					
				Where v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth)	
--*/
/*
			;With TmpSettleItemSetLevel as (
				Select wAgentCodeIn, wLvlAgentCodeIn 
						from eSettleItemSetLevel s
					Where s.wEffectYearMth <= @pYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @pYearMth)
							And wLvlAgentCodeIn = @pAgentCodeIn
							And (@pDnAgentCodeIn = '' Or wAgentCodeIn = @pDnAgentCodeIn)
			)
			,TmpAgentList as (				
				Select rd.wCompNo, t.wAgentCodeIn, rr.wRollTypeCode
					From TmpSettleItemSetLevel v			
						inner Join eRollTranDtl rd on rd.wAgentCodeIn = v.wAgentCodeIn						
						inner Join eRollTran t on t.wTranNo = rd.wTranNo						
						inner Join eRollTranDtlRatio rr on rr.wReferRID = rd.RowID						
						inner join @sCompList c on c.wCompNo = t.wCompNo
						--Left Join @sIOUBonus b on b.wRollTranNo = t.wTranNo	
					Where rd.wYear = @sYear And rd.wMonth = @sMonth
						  --AND rr.wRollRatio !=0
						  --AND ISNULL(t.wShowType,'') in ('','BX')
						  AND ((rr.wRollRatio !=0 AND ISNULL(t.wShowType,'') in (''))
									Or ISNULL(t.wShowType,'') in ('BX','B','BG'))
					Group by rd.wCompNo, t.wAgentCodeIn, rr.wRollTypeCode --, b.wRid Having (SUM(rr.wRollRatio)<>0 or b.wRid is not null)
			)	
			Insert into @sSettleItemSet 
				Select v.RowID, v.wItemSetCodeIn, v.wCompNo, v.wPeriodCodeIn, isnull(v.wPlayType,''), v.wChipCode, v.wCurrCode, v.wSettleType, v.wType, v.wAgentCodeIn, v.wCompCodeIn, 
						v.wAgentCodeIn01, v.wAgentCodeIn02, v.wAgentCodeIn03, v.wAgentCodeIn04, v.wAgentCodeIn05, v.wAgentCodeIn06, v.wAgentCodeIn07, 
						v.wAgentCodeIn08, v.wAgentCodeIn09, v.wAgentCodeIn10, 
						v.wIntroducerCodeIn01, v.wIntroducerCodeIn02, v.wRollTypeCode, v.wCompCommRate, 
						v.wCommRate01, v.wCommRate02, v.wCommRate03, v.wCommRate04, v.wCommRate05, v.wCommRate06, v.wCommRate07, 
						v.wCommRate08, v.wCommRate09, v.wCommRate10, 
						v.wIntroCommRate01, v.wIntroCommRate02, v.wCompDrinkRate, 
						v.wDrinkRate01, v.wDrinkRate02, v.wDrinkRate03, v.wDrinkRate04, v.wDrinkRate05, v.wDrinkRate06, v.wDrinkRate07, 
						v.wDrinkRate08, v.wDrinkRate09, v.wDrinkRate10, 
						v.wIntroDrinkRate01, v.wIntroDrinkRate02,
						v.wLineGrp, v.wStatus
				From TmpAgentList as r
					inner Join eSettleItemSet v on v.wCompNo = r.wCompNo And v.wRollTypeCode = r.wRollTypeCode And v.wAgentCodeIn = r.wAgentCodeIn					
				Where v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth)
*/					
		END
	END
	--------------------------------------------------------------------------------------	
	/*
	ELSE IF (@pGetAll = 'B')
	BEGIN		
		-- Get Level Setting
		;With TmpAgentList as (
			Select rt.wCompNo, rt.wAgentCodeIn
			From eRollTranDtl rd 
				inner join eRollTran rt on rt.wTranNo = rd.wTranNo
				Left Join @sIOUBonus ib on ib.wRollTranNo = rt.wTranNo
			Where rd.wYear+rd.wMonth = @pYearMth And (rt.wStatus ='O' Or ib.wRollTranNo is not null)
			Group by rt.wCompNo, rt.wAgentCodeIn				
		)
		Insert into @sSettleItemSet
				Select v.RowID, v.wItemSetCodeIn, v.wCompNo, v.wPeriodCodeIn, v.wChipCode, v.wSettleType, v.wType, v.wAgentCodeIn, v.wCompCodeIn, v.wAgentCodeIn01, 
						v.wAgentCodeIn02, v.wAgentCodeIn03, v.wAgentCodeIn04, v.wAgentCodeIn05, v.wAgentCodeIn06, v.wAgentCodeIn07, v.wIntroducerCodeIn01, 
						v.wIntroducerCodeIn02, v.wRollTypeCode, v.wCompCommRate, v.wCommRate01, v.wCommRate02, v.wCommRate03, v.wCommRate04, v.wCommRate05, 
						v.wCommRate06, v.wCommRate07, v.wIntroCommRate01, v.wIntroCommRate02, v.wCompDrinkRate, v.wDrinkRate01, v.wDrinkRate02, v.wDrinkRate03, 
						v.wDrinkRate04, v.wDrinkRate05, v.wDrinkRate06, v.wDrinkRate07, v.wIntroDrinkRate01, v.wIntroDrinkRate02,
						v.wLineGrp, v.wStatus
				From TmpAgentList as r
					inner Join eSettleItemSet v on v.wCompNo = r.wCompNo And v.wAgentCodeIn = r.wAgentCodeIn
				Where v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth)	
	END
	*/
	--------------------------------------------------------------------------------------	
	ELSE
	BEGIN
		IF (@pAgentCodeIn = '')
		BEGIN
			-- Get All Level Setting
			Insert into @sSettleItemSet
				Select v.RowID, v.wItemSetCodeIn, v.wCompNo, v.wPeriodCodeIn, isnull(v.wPlayType,''), v.wChipCode, v.wCurrCode, v.wSettleType, v.wType, v.wAgentCodeIn, v.wCompCodeIn, 
						v.wAgentCodeIn01, v.wAgentCodeIn02, v.wAgentCodeIn03, v.wAgentCodeIn04, v.wAgentCodeIn05, v.wAgentCodeIn06, v.wAgentCodeIn07, 
						v.wAgentCodeIn08, v.wAgentCodeIn09, v.wAgentCodeIn10, 
						v.wIntroducerCodeIn01, v.wIntroducerCodeIn02, v.wRollTypeCode, v.wCompCommRate, 
						v.wCommRate01, v.wCommRate02, v.wCommRate03, v.wCommRate04, v.wCommRate05, v.wCommRate06, v.wCommRate07, 
						v.wCommRate08, v.wCommRate09, v.wCommRate10, 
						v.wIntroCommRate01, v.wIntroCommRate02, v.wCompDrinkRate, 
						v.wDrinkRate01, v.wDrinkRate02, v.wDrinkRate03, v.wDrinkRate04, v.wDrinkRate05, v.wDrinkRate06, v.wDrinkRate07, 
						v.wDrinkRate08, v.wDrinkRate09, v.wDrinkRate10, 
						v.wIntroDrinkRate01, v.wIntroDrinkRate02,
						v.wLineGrp, v.wStatus
				From  @sCompList c 
				inner Join eSettleItemSet v on v.wCompNo = c.wCompNo 
				Where v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth)
		END
		ELSE
		BEGIN
			-- Get All Level Setting
			;With TmpAgentList as (
				Select wAgentCodeIn from eSettleItemSetLevel s
					Where s.wEffectYearMth <= @pYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @pYearMth)
							And wLvlAgentCodeIn = @pAgentCodeIn
							And (@pDnAgentCodeIn = '' Or wAgentCodeIn = @pDnAgentCodeIn)
					Group by wAgentCodeIn
			)
			Insert into @sSettleItemSet
				Select v.RowID, v.wItemSetCodeIn, v.wCompNo, v.wPeriodCodeIn, isnull(v.wPlayType,''), v.wChipCode, v.wCurrCode, v.wSettleType, v.wType, v.wAgentCodeIn, v.wCompCodeIn, 
						v.wAgentCodeIn01, v.wAgentCodeIn02, v.wAgentCodeIn03, v.wAgentCodeIn04, v.wAgentCodeIn05, v.wAgentCodeIn06, v.wAgentCodeIn07, 
						v.wAgentCodeIn08, v.wAgentCodeIn09, v.wAgentCodeIn10, 
						v.wIntroducerCodeIn01, v.wIntroducerCodeIn02, v.wRollTypeCode, v.wCompCommRate, 
						v.wCommRate01, v.wCommRate02, v.wCommRate03, v.wCommRate04, v.wCommRate05, v.wCommRate06, v.wCommRate07, 
						v.wCommRate08, v.wCommRate09, v.wCommRate10, 
						v.wIntroCommRate01, v.wIntroCommRate02, v.wCompDrinkRate, 
						v.wDrinkRate01, v.wDrinkRate02, v.wDrinkRate03, v.wDrinkRate04, v.wDrinkRate05, v.wDrinkRate06, v.wDrinkRate07, 
						v.wDrinkRate08, v.wDrinkRate09, v.wDrinkRate10, 
						v.wIntroDrinkRate01, v.wIntroDrinkRate02,
						v.wLineGrp, v.wStatus
				From TmpAgentList as r
					inner Join eSettleItemSet v on v.wAgentCodeIn = r.wAgentCodeIn
					inner Join @sCompList c on c.wCompNo = v.wCompNo
				Where v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth)
		END
	END
	--- Set all Rate Setting to zero if Status is 'O'
	Update @sSettleItemSet Set 
			wCompCommRate=0, 
			wCommRate01=0, wCommRate02=0, wCommRate03=0, wCommRate04=0, wCommRate05=0, wCommRate06=0, wCommRate07=0, wCommRate08=0, wCommRate09=0, wCommRate10=0, 
			wIntroCommRate01=0, wIntroCommRate02=0,
			wCompDrinkRate=0, 
			wDrinkRate01=0, wDrinkRate02=0, wDrinkRate03=0, wDrinkRate04=0, wDrinkRate05=0, wDrinkRate06=0, wDrinkRate07=0, wDrinkRate08=0, wDrinkRate09=0, wDrinkRate10=0, 
			wIntroDrinkRate01=0, wIntroDrinkRate02=0
		Where wStatus='O'
	------------------------------------------------------------------------------------------------------
	-- Get Default (too slow)
	--Insert into @sSettleItemSet
	--Select s.RowID, s.wItemSetCodeIn, s.wCompNo, s.wPeriodCodeIn, s.wChipCode, s.wSettleType, s.wType, s.wAgentCodeIn, s.wCompCodeIn, s.wAgentCodeIn01, 
	--			s.wAgentCodeIn02, s.wAgentCodeIn03, s.wAgentCodeIn04, s.wAgentCodeIn05, s.wAgentCodeIn06, s.wAgentCodeIn07, s.wIntroducerCodeIn01, 
	--			s.wIntroducerCodeIn02, s.wRollTypeCode, v.wCompCommRate, v.wCommRate01, v.wCommRate02, v.wCommRate03, v.wCommRate04, v.wCommRate05, 
	--			v.wCommRate06, v.wCommRate07, v.wIntroCommRate01, v.wIntroCommRate02, v.wCompDrinkRate, v.wDrinkRate01, v.wDrinkRate02, v.wDrinkRate03, 
	--			v.wDrinkRate04, v.wDrinkRate05, v.wDrinkRate06, v.wDrinkRate07, v.wIntroDrinkRate01, v.wIntroDrinkRate02, 
	--			s.wLineGrp, 'C'
	--	From @sSettleItemSet s
	--		Left Join eSettleItemSet v on v.wCompNo=s.wCompNo And v.wRollTypeCode = s.wRollTypeCode And v.wLineGrp = s.wLineGrp
	--	Where s.wStatus ='O' And
	--		  v.wType='D' And (v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth))			  
	------------------------------------------------------------------------------------------------------
	-- Level 0
	Insert into @sRateList
		select s.wCompNo, s.wRollTypeCode, wPlayType, wChipCode, wCurrCode, s.wAgentCodeIn, s.wCompCodeIn, isnull(s.wCompCommRate,0)/@sBase, isnull(s.wCompDrinkRate,0)/@sBase
			From @sSettleItemSet s Where s.wCompCodeIn != '' --And (wCompCommRate <> 0  or wCompDrinkRate <>0)
	-- Level 1
	Insert into @sRateList
		select wCompNo, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn01, isnull(wCommRate01,0)/@sBase, isnull(wDrinkRate01,0)/@sBase
			From @sSettleItemSet Where wAgentCodeIn01 != '' --And (wCommRate01 <> 0  or wDrinkRate01 <>0)
	-- Level 2
	Insert into @sRateList
		select wCompNo, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn02, isnull(wCommRate02,0)/@sBase, isnull(wDrinkRate02,0)/@sBase
			From @sSettleItemSet Where wAgentCodeIn02 != '' --And (wCommRate02 <> 0  or wDrinkRate02 <>0)
	-- Level 3
	Insert into @sRateList
		select wCompNo, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn03, isnull(wCommRate03,0)/@sBase, isnull(wDrinkRate03,0)/@sBase
			From @sSettleItemSet Where wAgentCodeIn03 != '' --And (wCommRate03 <> 0  or wDrinkRate03 <>0)
	-- Level 4
	Insert into @sRateList
		select wCompNo, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn04, isnull(wCommRate04,0)/@sBase, isnull(wDrinkRate04,0)/@sBase
			From @sSettleItemSet Where wAgentCodeIn04 != '' --And (wCommRate04 <> 0  or wDrinkRate04 <>0)
	-- Level 5
	Insert into @sRateList
		select wCompNo, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn05, isnull(wCommRate05,0)/@sBase, isnull(wDrinkRate05,0)/@sBase
			From @sSettleItemSet Where wAgentCodeIn05 != '' --And (wCommRate05 <> 0  or wDrinkRate05 <>0)
	-- Level 6
	Insert into @sRateList
		select wCompNo, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn06, isnull(wCommRate06,0)/@sBase, isnull(wDrinkRate06,0)/@sBase
			From @sSettleItemSet Where wAgentCodeIn06 != '' --And (wCommRate06 <> 0  or wDrinkRate06 <>0)
	-- Level 7
	Insert into @sRateList
		select wCompNo, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn07, isnull(wCommRate07,0)/@sBase, isnull(wDrinkRate07,0)/@sBase
			From @sSettleItemSet Where wAgentCodeIn07 != '' --And (wCommRate07 <> 0  or wDrinkRate07 <>0)
	-- Level 8
	Insert into @sRateList
		select wCompNo, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn08, isnull(wCommRate08,0)/@sBase, isnull(wDrinkRate08,0)/@sBase
			From @sSettleItemSet Where wAgentCodeIn08 != ''
	-- Level 9
	Insert into @sRateList
		select wCompNo, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn09, isnull(wCommRate09,0)/@sBase, isnull(wDrinkRate09,0)/@sBase
			From @sSettleItemSet Where wAgentCodeIn09 != ''
	-- Level 10
	Insert into @sRateList
		select wCompNo, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wAgentCodeIn10, isnull(wCommRate10,0)/@sBase, isnull(wDrinkRate10,0)/@sBase
			From @sSettleItemSet Where wAgentCodeIn10 != ''
	-- Introducer 01
	Insert into @sRateList
		select wCompNo, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wIntroducerCodeIn01, isnull(wIntroCommRate01,0)/@sBase, isnull(wIntroDrinkRate01,0)/@sBase
			From @sSettleItemSet Where wIntroducerCodeIn01 != '' --And (wIntroCommRate01 <> 0  or wIntroDrinkRate01 <>0)
	-- Introducer 02
	Insert into @sRateList
		select wCompNo, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wIntroducerCodeIn02, isnull(wIntroCommRate02,0)/@sBase, isnull(wIntroDrinkRate02,0)/@sBase
			From @sSettleItemSet Where wIntroducerCodeIn02 != '' --And (wIntroCommRate02 <> 0  or wIntroDrinkRate02 <>0)
	---
	------------------------------------------------------------------------------------------------------
	-- Update @sRateList set wCommRate = (isnull(wCommRate,0)/@sBase), wDrinkRate = (isnull(wDrinkRate,0)/@sBase)
	IF (@pDnAgentCodeIn != '') BEGIN
		Delete @sRateList Where wAgentCodeIn != @pDnAgentCodeIn
	END
	IF (@pGetAll != 'NT') BEGIN
		IF (@pAgentCodeIn != '') BEGIN
			Delete @sRateList Where wLvlAgentCodeIn != @pAgentCodeIn
		END
	END
	ELSE BEGIN
		Delete @sRateList Where wLvlAgentCodeIn != wAgentCodeIn
	END

	UPDATE fn SET 
	wPlayType = '',
	wChipCode = '',
	wCurrCode = CASE WHEN wLocationGrp = 'mac01' THEN fn.wCurrCode ELSE '' END
	FROM @sRateList fn INNER JOIN dbo.mCompany mc ON fn.wCompNo = mc.wCompNo
	WHERE wLocationGrp NOT IN ('philip01','philip02')

	DELETE
	FROM @sRateList  WHERE wCompNo IN (SELECT wCompNo FROM  dbo.mCompany WHERE wLocationGrp IN ('philip01','philip02'))
	AND ISNULL(wPlayType,'') = ''
	--WHERE wLocationGrp = 'mac01'

	--Tmp Edit For 查數易
	--DELETE 
	--FROM @sRateList WHERE wCompNo IN (SELECT wCompNo FROM  dbo.mCompany
	--WHERE wLocationGrp = 'mac01') AND wCurrCode = 'CNY'

	RETURN
END




GO
