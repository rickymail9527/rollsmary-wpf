SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [util].[spzCreateSettleItemSet]
(
	/**************************************************************************************************************
	Caution: This process run at Center (Table mAgent, mChip, mRollType, mSeqNo [eSettleItemSet], eSettleItemSet)
	***************************************************************************************************************/
	-- exec spzCreateSettleItemSet 0, 0, '', '201206', '1000000000', '', 'I', 'Y', 'N', ''	
	--2020-06-28, OP#29498, eSettleItemSet 改為用 eSettleItemSetV2， 去掉wChipCode，wPlayType
	@pCompMainNo int,
    @pCompNo int,
	@pCageCodeIn VARCHAR(14),
    @pYearMth varchar(6)='',
    @pUserCodeIn bigint,
    @pAgentCodeIn varchar(14),    
    @pType varchar(5),
    @pPreview varchar(1),
    @pFromHist varchar(1) ='N',
	@pErrMessage varchar(50) = '' OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;	
	
	Create table #sRateList
    (
		wRowId int identity(1,1) primary key,
		wCompNo int,
    	wRollTypeCode varchar(5),
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wCommRate NUMERIC(18,4) default 0,
		wDrinkRate NUMERIC(18,4) default 0
		UNIQUE Clustered (wAgentCodeIn, wLvlAgentCodeIn, wRowId)
    );	
	
	
	Create table #sAgent
    (
		[wType] [varchar](5) NULL,
		[wCompNo] [int] NOT NULL,
		[wPeriodCodeIn] [varchar](14) NOT NULL,
		[wAgentCodeIn] [varchar](14) NOT NULL,
		[wCompCodeIn] [varchar](14) NULL,
		[wAgentCodeIn01] [varchar](14) NULL,
		[wAgentCodeIn02] [varchar](14) NULL,
		[wAgentCodeIn03] [varchar](14)  NULL,
		[wAgentCodeIn04] [varchar](14)  NULL,
		[wAgentCodeIn05] [varchar](14)  NULL,
		[wAgentCodeIn06] [varchar](14)  NULL,
		[wAgentCodeIn07] [varchar](14)  NULL,
		[wAgentCodeIn08] [varchar](14)  NULL,
		[wAgentCodeIn09] [varchar](14)  NULL,
		[wAgentCodeIn10] [varchar](14)  NULL,
		[wIntroducerCodeIn01] [varchar](14)  NULL,
		[wIntroducerCodeIn02] [varchar](14)  NULL,
		[wAgentLevel01] [int] NOT NULL,
		[wAgentLevel02] [int] NOT NULL,
		[wAgentLevel03] [int] NOT NULL,
		[wAgentLevel04] [int] NOT NULL,
		[wAgentLevel05] [int] NOT NULL,
		[wAgentLevel06] [int] NOT NULL,
		[wAgentLevel07] [int] NOT NULL,
		[wAgentLevel08] [int] NOT NULL,
		[wAgentLevel09] [int] NOT NULL,
		[wAgentLevel10] [int] NOT NULL,
		[wLineGrp] nvarchar(10) default ''
    );
	Create table #sItemSet
    (
		[RowID] [bigint] NOT NULL,
		[wItemSetCodeIn] [varchar](14)  NOT NULL,
		[wCompNo] [int] NOT NULL,
		[wCurrCode] [varchar](3)   NULL,
		[wFxRate] NUMERIC(12,6) NULL,
		[wPeriodCodeIn] [varchar](14)  NOT NULL,
		--[wChipCode] [varchar](10)  NOT NULL,
		[wSettleType] [varchar](10)  NOT NULL,
		[wType] [varchar](5)  NULL default '',
		[wAgentCodeIn] [varchar](14)  NOT NULL,
		[wCompCodeIn] [varchar](14)  NULL default '',
		[wAgentCodeIn01] [varchar](14)  NULL default '',
		[wAgentCodeIn02] [varchar](14)  NULL default '',
		[wAgentCodeIn03] [varchar](14)  NULL default '',
		[wAgentCodeIn04] [varchar](14)  NULL default '',
		[wAgentCodeIn05] [varchar](14)  NULL default '',
		[wAgentCodeIn06] [varchar](14)  NULL default '',
		[wAgentCodeIn07] [varchar](14)  NULL default '',
		[wAgentCodeIn08] [varchar](14)  NULL default '',
		[wAgentCodeIn09] [varchar](14)  NULL default '',
		[wAgentCodeIn10] [varchar](14)  NULL default '',
		[wIntroducerCodeIn01] [varchar](14)  NULL default '',
		[wIntroducerCodeIn02] [varchar](14)  NULL default '',
		[wAgentLevel01] [int] NOT NULL,
		[wAgentLevel02] [int] NOT NULL,
		[wAgentLevel03] [int] NOT NULL,
		[wAgentLevel04] [int] NOT NULL,
		[wAgentLevel05] [int] NOT NULL,
		[wAgentLevel06] [int] NOT NULL,
		[wAgentLevel07] [int] NOT NULL,
		[wAgentLevel08] [int] NOT NULL,
		[wAgentLevel09] [int] NOT NULL,
		[wAgentLevel10] [int] NOT NULL,
		-----
		[wRollTypeCode]       VARCHAR (10)  NOT NULL,
		[wCompCommRate]       NUMERIC(18,4) null default 0,
		[wCommRate01]         NUMERIC(18,4) null default 0,
		[wCommRate02]         NUMERIC(18,4) null default 0,
		[wCommRate03]         NUMERIC(18,4) null default 0,
		[wCommRate04]         NUMERIC(18,4) null default 0,
		[wCommRate05]         NUMERIC(18,4) null default 0,
		[wCommRate06]         NUMERIC(18,4) null default 0,
		[wCommRate07]         NUMERIC(18,4) null default 0,
		[wCommRate08]         NUMERIC(18,4) null default 0,
		[wCommRate09]         NUMERIC(18,4) null default 0,
		[wCommRate10]         NUMERIC(18,4) null default 0,
		[wIntroCommRate01]    NUMERIC(18,4) null default 0,
		[wIntroCommRate02]    NUMERIC(18,4) null default 0,
		[wCompDrinkRate]      NUMERIC(18,4) null default 0,
		[wDrinkRate01]        NUMERIC(18,4) null default 0,
		[wDrinkRate02]        NUMERIC(18,4) null default 0,
		[wDrinkRate03]        NUMERIC(18,4) null default 0,
		[wDrinkRate04]        NUMERIC(18,4) null default 0,
		[wDrinkRate05]        NUMERIC(18,4) null default 0,
		[wDrinkRate06]        NUMERIC(18,4) null default 0,
		[wDrinkRate07]        NUMERIC(18,4) null default 0,
		[wDrinkRate08]        NUMERIC(18,4) null default 0,
		[wDrinkRate09]        NUMERIC(18,4) null default 0,
		[wDrinkRate10]        NUMERIC(18,4) null default 0,
		[wIntroDrinkRate01]   NUMERIC(18,4) null default 0,
		[wIntroDrinkRate02]   NUMERIC(18,4) null default 0,
		[wStatus]             VARCHAR (10)  NULL,
		[wUpdBy]              BIGINT        NOT NULL,
		[wUpdDt]              DATETIME      NOT NULL,	
		-----
		[wDrinkToCashRate]		NUMERIC(18,4) null default 0,
		[wDrinkToCashRate_Share]		NUMERIC(18,4) null default 0,
		-----
		[wDrinkPeriod]			INT      NULL default 0,		
		[wDrinkStatus]          NVARCHAR (10)  NULL,
		[wUpdBy_Drink]			BIGINT        NOT NULL,
		[wUpdDt_Drink]			DATETIME      NOT NULL,
		-----
		[wEffectYearMth]		VARCHAR (6)  NULL default '',
		[wExpireYearMth]		VARCHAR (6)  NULL default '',
		[wLineGrp]				nvarchar(10)  NULL default ''
    );	    
	Create table #sRollTypeLst
    (
		wSeqNo			int NOT NULL,
		wRollTypeCode varchar(5)  NOT NULL
    );
    ------------------------------------------------------------------------------------------------------------
    Declare --@sChipCode varchar(10), 
	        @sCurDateTime datetime, @sCashRoll nvarchar(10), @sCompCodeIn bigint
    Declare @sRollType varchar(10), @sRecCount int, @sRID bigint, @sStartRID bigint, @sLastPeriodCodeIn varchar(14)
	Declare @sSyncQ_Filter nvarchar(100), @sSyncQ_LastUpdDt datetime, @sPeriodCodeIn varchar(14) , @sCurCompNo INT, @sCurCageCodeIn VARCHAR(14)	
	Declare @sDefaultMainCompNo int
	SET @sDefaultMainCompNo=dbo.fnGetMainCompNo(null, '')	
		IF (@pCompMainNo = 0)
		BEGIN
			SET @pCompMainNo = @sDefaultMainCompNo;
		END	
	--	
    --Select @sChipCode=wChipCode from dbo.mChip Where wCompNo=@sDefaultMainCompNo And wChipCode='HKD'
    SET @sCurDateTime = getdate();
    SET @sCompCodeIn = '1000000000';	
--Select @pCompNo
    ------------------------------------------------------------------------------------------------------------    
    -- Find Agent Which haven't create Settle Item setting (base on CashRoll Type, D-Default, I-Individual)
    DECLARE rec_cursor CURSOR FOR
		SELECT 
			m.wCompNo,
			mc.wCageCodeIn
		FROM dbo.mCompany m
		INNER JOIN dbo.mCage mc
			ON mc.wCompNo = m.wCompNo 
		WHERE 
			m.wStatus='A' 
			AND (@pCompNo=0 or m.wCompNo=@pCompNo) 
		ORDER by m.wSortSeq
	OPEN rec_cursor;
	FETCH NEXT FROM rec_cursor INTO @sCurCompNo, @sCurCageCodeIn
	WHILE @@FETCH_STATUS = 0
	BEGIN
		--SET @sPeriodCodeIn = CAST(@sCurCompNo as varchar(2)) + '_' + @pYearMth + '_00';
		SET @sPeriodCodeIn = (SELECT msp.wPeriodCodeIn FROM dbo.mSettlePeriod msp WHERE msp.wCompNo = @sCurCompNo AND msp.wCageCodeIn = @sCurCageCodeIn AND msp.wYear + msp.wMonth = @pYearMth)
		IF (@pType = 'D')
		BEGIN
			WITH cteAllSettleItemSet AS (
				SELECT wCompNo, wAgentCodeIn, wType, wLineGrp FROM dbo.eSettleItemSetV2 AS esis
				UNION ALL
				SELECT wCompNo, wAgentCodeIn, wType, wLineGrp FROM arch.vwSettleItemSetV2 AS vsis
			)
			Insert into #sAgent 
				(wType, wCompNo, wPeriodCodeIn, wAgentCodeIn, wCompCodeIn, 
				 wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, 
				 wIntroducerCodeIn01, wIntroducerCodeIn02, 
				 wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10,    
				 wLineGrp)
			Select 'D', @sCurCompNo, @sPeriodCodeIn, @sCompCodeIn as wAgentCodeIn, @sCompCodeIn, 
					'' as wAgentCodeIn01, '', '', '', '', '', '', '', '', '' as wAgentCodeIn10,
					'' as wIntroducerCodeIn01, '' as wIntroducerCodeIn02, 
					null as wAgentLevel01, null, null, null, null, null, null, null, null, null as wAgentLevel10, '' as wLineGrp
					Where (Select count(*) From cteAllSettleItemSet Where wCompNo=@sCurCompNo And wAgentCodeIn=@sCompCodeIn And wType='D' And wLineGrp='') = 0
			-- Other Line
			--IF (@sCurCompNo = 16)
			--BEGIN
				--Insert into #sAgent 
				--	(wType, wCompNo, wPeriodCodeIn, wAgentCodeIn, wCompCodeIn, wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, 
				--	 wAgentCodeIn06, wAgentCodeIn07, wIntroducerCodeIn01, wIntroducerCodeIn02, wLineGrp)    
				Union All
				Select 'D', @sCurCompNo, @sPeriodCodeIn, @sCompCodeIn as wAgentCodeIn, @sCompCodeIn, 
						'' as wAgentCodeIn01, '', '', '', '', '', '', '', '', '' as wAgentCodeIn10,
						'' as wIntroducerCodeIn01, '' as wIntroducerCodeIn02, 
						null as wAgentLevel01, null, null, null, null, null, null, null, null, null as wAgentLevel10, 'V' as wLineGrp
					Where (Select count(*) From cteAllSettleItemSet Where wCompNo=@sCurCompNo And wAgentCodeIn=@sCompCodeIn And wType='D' And wLineGrp='V') = 0
				Union All
				Select 'D', @sCurCompNo, @sPeriodCodeIn, @sCompCodeIn as wAgentCodeIn, @sCompCodeIn, 
						'' as wAgentCodeIn01, '', '', '', '', '', '', '', '', '' as wAgentCodeIn10,
						'' as wIntroducerCodeIn01, '' as wIntroducerCodeIn02, 
						null as wAgentLevel01, null, null, null, null, null, null, null, null, null as wAgentLevel10, 'P' as wLineGrp
					Where (Select count(*) From cteAllSettleItemSet Where wCompNo=@sCurCompNo And wAgentCodeIn=@sCompCodeIn And wType='D' And wLineGrp='P') = 0
			--END	
			--ELSE IF (@sCurCompNo = 21)	
			--BEGIN
			--	Insert into #sAgent 
			--		(wType, wCompNo, wPeriodCodeIn, wAgentCodeIn, wCompCodeIn, wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, 
			--		 wAgentCodeIn06, wAgentCodeIn07, wIntroducerCodeIn01, wIntroducerCodeIn02, wLineGrp)    
			--	Select 'D', @sCurCompNo, @sPeriodCodeIn, @sCompCodeIn as wAgentCodeIn, @sCompCodeIn, '', '', '', '', '', '', '', '', '', 'V'
			--		Where (Select count(*) From [eSettleItemSet] Where wCompNo=@sCurCompNo And wAgentCodeIn=@sCompCodeIn And wType='D' And wLineGrp='V') = 0
				Union All
				Select 'D', @sCurCompNo, @sPeriodCodeIn, @sCompCodeIn as wAgentCodeIn, @sCompCodeIn, 
						'' as wAgentCodeIn01, '', '', '', '', '', '', '', '', '' as wAgentCodeIn10,
						'' as wIntroducerCodeIn01, '' as wIntroducerCodeIn02, 
						null as wAgentLevel01, null, null, null, null, null, null, null, null, null as wAgentLevel10, 'Q' as wLineGrp
					Where (Select count(*) From cteAllSettleItemSet Where wCompNo=@sCurCompNo And wAgentCodeIn=@sCompCodeIn And wType='D' And wLineGrp='Q') = 0
				Union All
				Select 'D', @sCurCompNo, @sPeriodCodeIn, @sCompCodeIn as wAgentCodeIn, @sCompCodeIn, 
						'' as wAgentCodeIn01, '', '', '', '', '', '', '', '', '' as wAgentCodeIn10,
						'' as wIntroducerCodeIn01, '' as wIntroducerCodeIn02, 
						null as wAgentLevel01, null, null, null, null, null, null, null, null, null as wAgentLevel10, 'F' as wLineGrp
					Where (Select count(*) From cteAllSettleItemSet Where wCompNo=@sCurCompNo And wAgentCodeIn=@sCompCodeIn And wType='D' And wLineGrp='F') = 0			
				Union All
				Select 'D', @sCurCompNo, @sPeriodCodeIn, @sCompCodeIn as wAgentCodeIn, @sCompCodeIn, 
						'' as wAgentCodeIn01, '', '', '', '', '', '', '', '', '' as wAgentCodeIn10,
						'' as wIntroducerCodeIn01, '' as wIntroducerCodeIn02, 
						null as wAgentLevel01, null, null, null, null, null, null, null, null, null as wAgentLevel10, 'I' as wLineGrp
					Where (Select count(*) From cteAllSettleItemSet Where wCompNo=@sCurCompNo And wAgentCodeIn=@sCompCodeIn And wType='D' And wLineGrp='I') = 0		
			--END				
		END
		ELSE IF (@pType = 'I')
		BEGIN
			;WITH cteAllSettleItemSet AS (
				SELECT wCompNo, wAgentCodeIn, wType, wLineGrp FROM dbo.eSettleItemSetV2 AS esis
				UNION ALL
				SELECT wCompNo, wAgentCodeIn, wType, wLineGrp FROM arch.vwSettleItemSetV2 AS vsis
			),
			TmpAgentLevel as (
			select pLevel.wAgentCodeIn, pLevel.[1], pLevel.[2], pLevel.[3], pLevel.[4], pLevel.[5], pLevel.[6], pLevel.[7], pLevel.[8], pLevel.[9], pLevel.[10]
				from (
						select wAgentCodeIn, wExpireYearMth, wLvlAgentCodeIn, wIsShareGrp, 
							(wAgentLevel-isnull(wShareLevel,0)) as wAgentLevelSet From dbo.mAgentLevel
							where wIsShareGrp != 'Y' And 
								(wEffectYearMth <= @pYearMth And (wExpireYearMth='' or wExpireYearMth>= @pYearMth))
						) as p
				pivot (min(wLvlAgentCodeIn) for wAgentLevelSet in ([1], [2], [3], [4], [5], [6], [7], [8], [9], [10])) as pLevel
				
			)
			, TmpAgentLevel01 as (
				select pLevel.wAgentCodeIn, pLevel.[101], pLevel.[102], pLevel.[103], pLevel.[104], pLevel.[105], pLevel.[106], pLevel.[107], pLevel.[108], pLevel.[109], pLevel.[110]
					from (
							select  wAgentCodeIn, wExpireYearMth, wIsShareGrp, 
								wAgentLevel, 100+(wAgentLevel-isnull(wShareLevel,0)) as wAgentLevelSet From dbo.mAgentLevel	
								where wIsShareGrp != 'Y' And
									(wEffectYearMth <= @pYearMth And (wExpireYearMth='' or wExpireYearMth>= @pYearMth))
							) as p
					pivot (min(wAgentLevel) for wAgentLevelSet in ([101], [102], [103], [104], [105], [106], [107], [108], [109], [110])) as pLevel				
				)
			---
			Insert into #sAgent 
				(wType, wCompNo, wPeriodCodeIn, wAgentCodeIn, wCompCodeIn, 
				 wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10,    
				 wIntroducerCodeIn01, wIntroducerCodeIn02, 
				 wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10,   
				 wLineGrp) 
				 			
			Select 'I', @sCurCompNo, @sPeriodCodeIn, mv.wAgentCodeIn, @sCompCodeIn, 
					mv.wL1_AgentCodeIn, mv.wL2_AgentCodeIn, mv.wL3_AgentCodeIn, mv.wL4_AgentCodeIn, mv.wL5_AgentCodeIn, mv.wL6_AgentCodeIn, mv.wL7_AgentCodeIn, 
					mv.wL8_AgentCodeIn, mv.wL9_AgentCodeIn, mv.wL10_AgentCodeIn,
					mv.wIntroducerCodeIn, mv.wIntroducerCodeIn2, 
					mv.wL1_AgentLevel, mv.wL2_AgentLevel, mv.wL3_AgentLevel, mv.wL4_AgentLevel, mv.wL5_AgentLevel, mv.wL6_AgentLevel, mv.wL7_AgentLevel,
					mv.wL8_AgentLevel, mv.wL9_AgentLevel, mv.wL10_AgentLevel,
					'' as wLineGrp
				from (Select a.wAgentCodeIn, a.wIntroducerCodeIn, a.wIntroducerCodeIn2,
						max(z1.[1]) as wL1_AgentCodeIn, max(z1.[2]) as wL2_AgentCodeIn, max(z1.[3]) as wL3_AgentCodeIn, max(z1.[4]) as wL4_AgentCodeIn,
						max(z1.[5]) as wL5_AgentCodeIn, max(z1.[6]) as wL6_AgentCodeIn, max(z1.[7]) as wL7_AgentCodeIn, max(z1.[8]) as wL8_AgentCodeIn,
						max(z1.[9]) as wL9_AgentCodeIn, max(z1.[10]) as wL10_AgentCodeIn,
						max(z2.[101]) as wL1_AgentLevel, max(z2.[102]) as wL2_AgentLevel, max(z2.[103]) as wL3_AgentLevel, max(z2.[104]) as wL4_AgentLevel,
						max(z2.[105]) as wL5_AgentLevel, max(z2.[106]) as wL6_AgentLevel, max(z2.[107]) as wL7_AgentLevel, max(z2.[108]) as wL8_AgentLevel,
						max(z2.[109]) as wL9_AgentLevel, max(z2.[110]) as wL10_AgentLevel
						From dbo.mAgent a 
							Left Join TmpAgentLevel z1 on z1.wAgentCodeIn=a.wAgentCodeIn 
							Left Join TmpAgentLevel01 z2 on z2.wAgentCodeIn=a.wAgentCodeIn						
							Left Join 
								(Select distinct s.wAgentCodeIn From cteAllSettleItemSet s Where s.wCompNo=@sCurCompNo And s.wType='I'	
								 And (@pAgentCodeIn = '' Or s.wAgentCodeIn = @pAgentCodeIn)) r
							on a.wAgentCodeIn = r.wAgentCodeIn
						Where a.wType='AGENT' And z1.wAgentCodeIn is not null And (a.wAgentLevel != 1 And a.wIsShareGrp != 'Y')
							And LEFT(a.wAgentCode, 1) between 'a' and 'z'
							And RIGHT(a.wAgentCode,1) not between 'a' and 'z'
							And (@pAgentCodeIn = '' Or a.wAgentCodeIn = @pAgentCodeIn)
							And r.wAgentCodeIn is null
						Group by a.wAgentCodeIn, a.wIntroducerCodeIn, a.wIntroducerCodeIn2) mv	
		END
		--------------------------------------------------------------------------------							
		FETCH NEXT FROM rec_cursor INTO @sCurCompNo, @sCurCageCodeIn
	END;
	CLOSE rec_cursor;
	DEALLOCATE rec_cursor;	
	------------------------------------------------------------------------------------------------
	-- IF Not Record
	IF (Select Count(*) from #sAgent) = 0
	BEGIN
		RETURN
	END				
	------------------------------------------------------------------------------------------------
	-- Find Rolling Type and Insert Tran
	DECLARE rt_cursor CURSOR FOR
		SELECT wRollTypeCode FROM dbo.mRollType WHERE wCompNo = @sDefaultMainCompNo
	OPEN rt_cursor;
	FETCH NEXT FROM rt_cursor INTO @sRollType;
	WHILE @@FETCH_STATUS = 0
	BEGIN
--select 1, @sRollType, count(*) From #sItemSet Where wRollTypeCode = @sCashRoll
		Insert into #sItemSet
			(RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wSettleType, wType, wAgentCodeIn, wCompCodeIn, 
			 wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09,  wAgentCodeIn10,   
			 wIntroducerCodeIn01, wIntroducerCodeIn02, 
			 wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10,
			 wRollTypeCode, wStatus, wUpdBy, wUpdDt, wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, wLineGrp)
		Select 0, '', wCompNo, wPeriodCodeIn, 'M', wType, wAgentCodeIn, wCompCodeIn, 
			wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10,  
			'' as wIntroducerCodeIn01, '' as wIntroducerCodeIn02, 
			wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10,
			@sRollType, 'O', @pUserCodeIn, @sCurDateTime, 'O', @pUserCodeIn, @sCurDateTime, @pYearMth, '', wLineGrp
			From #sAgent
					
		FETCH NEXT FROM rt_cursor INTO @sRollType;
	END;
	CLOSE rt_cursor;	
	DEALLOCATE rt_cursor;	
	------------------------------------------------------------------------------------------------
	-- Switch Field	
	Update #sItemSet set wAgentCodeIn10=wAgentCodeIn03, wAgentLevel10=wAgentLevel03, wAgentCodeIn03= '', wAgentLevel03=null 
		Where wAgentCodeIn03 = wAgentCodeIn And wType ='I' and (wAgentLevel03 - wAgentLevel02) =1
	Update #sItemSet set wAgentCodeIn10=wAgentCodeIn04, wAgentLevel10=wAgentLevel04, wAgentCodeIn04= '', wAgentLevel04=null
		Where wAgentCodeIn04 = wAgentCodeIn And wType ='I'
	Update #sItemSet set wAgentCodeIn10=wAgentCodeIn05, wAgentLevel10=wAgentLevel05, wAgentCodeIn05= '', wAgentLevel05=null
		Where wAgentCodeIn05 = wAgentCodeIn And wType ='I'
	Update #sItemSet set wAgentCodeIn10=wAgentCodeIn06, wAgentLevel10=wAgentLevel06, wAgentCodeIn06= '', wAgentLevel06=null
		Where wAgentCodeIn06 = wAgentCodeIn And wType ='I'
	Update #sItemSet set wAgentCodeIn10=wAgentCodeIn07, wAgentLevel10=wAgentLevel07, wAgentCodeIn07= '', wAgentLevel07=null
		Where wAgentCodeIn07 = wAgentCodeIn And wType ='I'
	Update #sItemSet set wAgentCodeIn10=wAgentCodeIn08, wAgentLevel10=wAgentLevel08, wAgentCodeIn08= '', wAgentLevel08=null
		Where wAgentCodeIn08 = wAgentCodeIn And wType ='I'
	Update #sItemSet set wAgentCodeIn10=wAgentCodeIn09, wAgentLevel10=wAgentLevel09, wAgentCodeIn09= '', wAgentLevel09=null
		Where wAgentCodeIn09 = wAgentCodeIn And wType ='I'
	------------------------------------------------------------------------------------------------
	-------Update CurrCode and FxRate
	Update itemSet SET itemset.wCurrCode  = mc.wCurrCode
	FROM #sItemSet itemset inner join dbo.mCompany mc on itemset.wCompNo = mc.wCompNo

	-----------------------------
			----UPDATE wFxRate 
			Declare @sYearMth varchar(6)
			SET @sYearMth = convert(varchar(6), getdate(), 112);
	
			;With TmpCurrPeriod as (
				Select wCurrCode, wToCurrCode, MAX(wYearMth) as wYearMth
					From dbo.mCurrencyPeriod Where wYearMth <=@sYearMth And wToCurrCode='HKD'
					GROUP BY wCurrCode, wToCurrCode
			)
			,TmpCurrPeriodSet as (
				Select cs.wCurrCode, cs.wFxRate, cs.wFxRateDivide, cs.wToCurrCode
					From dbo.mCurrencyPeriod cs
					inner join TmpCurrPeriod cp on cp.wCurrCode=cs.wCurrCode And cp.wToCurrCode=cs.wToCurrCode And cp.wYearMth=cs.wYearMth
			)
			,CurrPeriodSet as (
				Select c.wCurrCode, 
					isnull(cp.wFxRate, convert(numeric(18,4), 0)) as wFxRate			
				from dbo.mCurrency c	
				Left Join TmpCurrPeriodSet cp on cp.wCurrCode=c.wCurrCode
			)
			UPDATE #sItemSet SET wFxRate = cps.wFxRate
			FROM 
			#sItemSet tItemSet
				inner join 
			CurrPeriodSet cps on tItemSet.wCurrCode=cps.wCurrCode

	---------------------------------
--select * from #sAgent		
--select * from #sItemSet	
	/*
	-- Update Data From Last Period	
	IF (@pFromHist = 'Y')
	BEGIN
		Select top 1 @sLastPeriodCodeIn=sp.wPeriodCodeIn from eSettleItemSet s Left Join mSettlePeriod sp on sp.wPeriodCodeIn=s.wPeriodCodeIn 
			Where s.wCompNo = @pCompNo And s.wPeriodCodeIn != @sPeriodCodeIn And sp.wPeriod='00' 
			Group by sp.wPeriodCodeIn, wYear, wMonth Order by wYear desc, wMonth desc
		IF (@sLastPeriodCodeIn is null)
		BEGIN
			GOTO CREATEREC
		END
		--
		Update #sItemSet Set 
				wCompCommRate = s.wCompCommRate, wCommRate01 = s.wCommRate01, wCommRate02 = s.wCommRate02, wCommRate03 = s.wCommRate03,
				wCommRate04 = s.wCommRate04, wCommRate05 = s.wCommRate05, wCommRate06 = s.wCommRate06, wCommRate07 = s.wCommRate07,
				wIntroCommRate01 = (CASE When t.wIntroducerCodeIn01 != '' THEN s.wIntroCommRate01 ELSE 0 END), 
				wIntroCommRate02 = (CASE When t.wIntroducerCodeIn02 != '' THEN s.wIntroCommRate02 ELSE 0 END), 
				wCompDrinkRate = s.wCompDrinkRate, wDrinkRate01 = s.wDrinkRate01, wDrinkRate02 = s.wDrinkRate02, wDrinkRate03 = s.wDrinkRate03, 
				wDrinkRate04 = s.wDrinkRate04, wDrinkRate05 = s.wDrinkRate05, wDrinkRate06 = s.wDrinkRate06, wDrinkRate07 = s.wDrinkRate07, 
				wIntroDrinkRate01 = (CASE When t.wIntroducerCodeIn01 != '' THEN s.wIntroDrinkRate01 ELSE 0 END),
				wIntroDrinkRate02 = (CASE When t.wIntroducerCodeIn02 != '' THEN s.wIntroDrinkRate02 ELSE 0 END),
				wDrinkToCashRate = s.wDrinkToCashRate,
				wDrinkPeriod = s.wDrinkPeriod
			From #sItemSet t Left Join eSettleItemSet s On s.wCompNo = t.wCompNo And s.wAgentCodeIn = t.wAgentCodeIn And s.wRollTypeCode = t.wRollTypeCode
			Where s.wCompNo = @pCompNo And s.wPeriodCodeIn = @sLastPeriodCodeIn 		
	END
	*/	
CREATEREC:
	------------------------------------------------------------------------------------------------------------
	-- Get RowID
	IF (@pPreview = 'Y')
	BEGIN
		Select @sStartRID +(ROW_NUMBER() OVER (ORDER BY wPeriodCodeIn)), 
				  wItemSetCodeIn, wCompNo, wPeriodCodeIn, wSettleType, wType, wAgentCodeIn, wCompCodeIn, 
				  wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10,   
				  wIntroducerCodeIn01, wIntroducerCodeIn02, 
				  wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10,   
				  wRollTypeCode, wCompCommRate, 
				  wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10,    
				  wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, 
				  wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10,    
				  wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt, wDrinkToCashRate, wDrinkToCashRate_Share,
				  wDrinkPeriod, wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, wLineGrp
			From #sItemSet Order by wAgentCodeIn
	END
	ELSE IF (@pPreview = 'N')
	BEGIN
		Select @sRecCount = count(*)+1 from #sItemSet;	
		EXEC dbo.spaGetRowID @pCompMainNo, 'eSettleItemSetV2', @sRecCount, @rtn = @sRID output ;
		SET @sStartRID = @sRID - (@sRecCount-1)
		-- Insert Record	
		Insert into dbo.eSettleItemSetV2
			( RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn,wCurrCode,wFxRate, wSettleType, wType, wAgentCodeIn, wCompCodeIn, 
			  wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10,    
			  wIntroducerCodeIn01, wIntroducerCodeIn02, 
			  wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10,
			  wRollTypeCode, wCompCommRate, 
			  wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10,    
			  wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, 
			  wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, 
			  wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt, wDrinkToCashRate, wDrinkToCashRate_Share,
			  wDrinkPeriod, wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, wLineGRp)
		Select @sStartRID +(ROW_NUMBER() OVER (ORDER BY wPeriodCodeIn)), 
				  wItemSetCodeIn, wCompNo, wPeriodCodeIn,wCurrCode,wFxRate, wSettleType, wType, wAgentCodeIn, wCompCodeIn, 
				  wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10,
				  wIntroducerCodeIn01, wIntroducerCodeIn02, 
				  wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10,
				  wRollTypeCode, wCompCommRate, 
				  wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, 
				  wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, 
				  wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, 
				  wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt, wDrinkToCashRate, wDrinkToCashRate_Share,
				  wDrinkPeriod, wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, wLineGrp
			From #sItemSet
		UPDATE s set wItemSetCodeIn=s.RowID 
			FROM dbo.eSettleItemSetV2 s
			LEFT JOIN dbo.mSettlePeriod sp ON s.wPeriodCodeIn = sp.wPeriodCodeIn
		WHERE s.wCompNo=@pCompNo 
			--AND dbo.fnGetPeriodCodeInYearMth(wPeriodCodeIn, 'N', 'N') = @pYearMth 
			AND sp.wYear + sp.wMonth = @pYearMth
			AND s.wItemSetCodeIn='';
	END
	-----------------------------------------------------------------------------------------
	-- Add SyncQ
		--Set @sSyncQ_Filter = 'wCompNo=' + CAST(@pCompNo as nvarchar(5)) + ' And wPeriodCodeIn=' + '''' + @sPeriodCodeIn + '''' ;
		--Set @sSyncQ_LastUpdDt = getdate();
		--exec spaInsertSyncQ @pCompMainNo, 'eSettleItemSet', @sSyncQ_Filter , 0, @pUserCodeIn, @sSyncQ_LastUpdDt;	
--Select * from #sItemSet Order by wAgentCodeIn
	----------------------------------------------------------------------------------	
	--Select * from eSettleItemSet Where wPeriodCodeIn = @sPeriodCodeIn;

	IF OBJECT_ID('tempdb..#sRateList') IS NOT NULL 
		DROP TABLE #sRateList
	IF OBJECT_ID('tempdb..#sAgent') IS NOT NULL
		DROP TABLE #sAgent
	IF OBJECT_ID('tempdb..#sItemSet') IS NOT NULL 
		DROP TABLE #sItemSet

END

---------------------------------------------------------------------------------------------------
/****** Object:  StoredProcedure [dbo].[spzCreateSysRec]    Script Date: 11/13/2012 11:50:46 ******/
SET ANSI_NULLS ON





GO
