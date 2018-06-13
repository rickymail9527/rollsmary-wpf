SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetManilaSettleItemSet]
				
	@pCompNo			INT,
	@pAgentCodeIn		varchar(14),
	@pPeriodCodeIn		VARCHAR(14),
	@pCurrCode			VARCHAR(3),
	@pFxRate			NUMERIC(12,6),
	@pChipCode			VARCHAR(10),
	@pPlayType			VARCHAR(10),
	@pYearMth			VARCHAR(6),
	@pUpdBy				BIGINT,
	@pUpdDt				DATETIME
 --   @pRtnCode 				INT = 0 OUTPUT,
	--@pErrMessage			NVARCHAR(MAX) = '' OUTPUT

	--EXEC spa.SetManilaSettleItemSet 10,'1000010182','10_201508_00','HKD','1','PHP','LIVE','201502',1001,'2015-07-03 12:35:52.993'
AS
BEGIN
	SET NOCOUNT ON;

	CREATE TABLE #sCompRollTypeList 
    (
		RowID int,
    	wCompNo int,
		wCageCodeIn VARCHAR(14),		
		wRollTypeCode varchar(5),
		wPeriodCodeIn nvarchar(20),
		wIsUseLocalCurr char(1)
    );

	BEGIN TRAN tranSettleItemSet
		declare @vAgentCodeIn01 varchar(14), @vAgentCodeIn02 varchar(14), @vAgentCodeIn03 varchar(14), @vAgentCodeIn04 varchar(14), 
					@vAgentCodeIn05 varchar(14), @vAgentCodeIn06 varchar(14), @vAgentCodeIn07 varchar(14),@vAgentCodeIn08 varchar(14), @vAgentCodeIn09 varchar(14), @vAgentCodeIn10 varchar(14),
					@vAgentLevel01 int,	@vAgentLevel02 int, @vAgentLevel03 int, @vAgentLevel04 int,
					@vAgentLevel05 int, @vAgentLevel06 int, @vAgentLevel07 int, @vAgentLevel08 int, @vAgentLevel09 int, @vAgentLevel10 int
		declare	@wCompCommRate NUMERIC(18,4) , @wCommRate01 NUMERIC(18,4) , @wCommRate02 NUMERIC(18,4) , @wCommRate03 NUMERIC(18,4) , 
		@wCommRate04 NUMERIC(18,4) , @wCommRate05 NUMERIC(18,4) , @wCommRate06 NUMERIC(18,4) , @wCommRate07 NUMERIC(18,4) ,@wCommRate08 NUMERIC(18,4) , @wCommRate09 NUMERIC(18,4) , @wCommRate10 NUMERIC(18,4) ,
		@wIntroCommRate01 NUMERIC(18,4) ,	@wIntroCommRate02 NUMERIC(18,4) , @wCompDrinkRate NUMERIC(18,4) ,
		@wDrinkRate01 NUMERIC(18,4) , @wDrinkRate02 NUMERIC(18,4) , @wDrinkRate03 NUMERIC(18,4) , @wDrinkRate04 NUMERIC(18,4) , @wDrinkRate05 NUMERIC(18,4) ,
		@wDrinkRate06 NUMERIC(18,4) , @wDrinkRate07 NUMERIC(18,4) , @wDrinkRate08 NUMERIC(18,4) , @wDrinkRate09 NUMERIC(18,4) , @wDrinkRate10 NUMERIC(18,4) ,  
		@wIntroDrinkRate01 NUMERIC(18,4) , @wIntroDrinkRate02 NUMERIC(18,4),		
		@wSettleCurrCode varchar(3), @wRollTypeCode varchar(5), @wIsUseLocalCurr char(1), @wCageCodeIn varchar(14), @wRewardsCommRate01 NUMERIC(18,4), @wRewardsDrinkRate01 NUMERIC(18,4)

		DECLARE @sLocationGrp varchar(15), @sStatus char(1)
		SELECT @sLocationGrp  = wLocationGrp FROM dbo.mCompany mc WHERE mc.wCompNo = @pCompNo
		set @sStatus = 'O';

		if (select COUNT(*) from mRollCombo where wChipCode = @pChipCode and wCurrCode = @pCurrCode and wPlayType = @pPlayType and wLocationGrp = @sLocationGrp and wShowType in ('B', 'BX', 'BG', 'BE')) > 0 
		begin
			set @sStatus = 'C';
		end

		DECLARE @vRowID bigint
		declare @vCompCodeIn nvarchar(10) = '';

		--SET @pPeriodCodeIn = CAST(@pCompNo AS VARCHAR) + RIGHT(@pPeriodCodeIn,10)
		;with AgentLevel as (
			select wAgentCodeIn, [1], [2], [3], [4], [5], [6], [7], [8], [9], [10]
				from (
						select wAgentCodeIn, wExpireYearMth, wLvlAgentCodeIn, wIsShareGrp, 
							(wAgentLevel-isnull(wShareLevel,0)) as wAgentLevelSet From mAgentLevel
							where wAgentCodeIn = @pAgentCodeIn and wExpireYearMth = '' And isnull(wIsShareGrp,'') != 'Y'
						) as p
				pivot (min(wLvlAgentCodeIn) for wAgentLevelSet in ([1], [2], [3], [4], [5], [6], [7], [8], [9], [10])) as pLevel
			
			)
		, AgentLevel01 as (
			select wAgentCodeIn, [101], [102], [103], [104], [105], [106], [107], [108], [109], [110]
				from (
						select  wAgentCodeIn, wExpireYearMth, wIsShareGrp, 
							wAgentLevel, 100+(wAgentLevel-isnull(wShareLevel,0)) as wAgentLevelSet From mAgentLevel	
							where wAgentCodeIn = @pAgentCodeIn and wExpireYearMth = '' And isnull(wIsShareGrp,'') != 'Y'
						) as p
				pivot (min(wAgentLevel) for wAgentLevelSet in ([101], [102], [103], [104], [105], [106], [107], [108], [109], [110])) as pLevel				
			)
		select @vAgentCodeIn01 = isnull([1],''), @vAgentCodeIn02 = isnull([2],''), @vAgentCodeIn03 = isnull([3],''), @vAgentCodeIn04 = isnull([4],''), 
				@vAgentCodeIn05 = isnull([5],''), @vAgentCodeIn06 = isnull([6],''), @vAgentCodeIn07 = isnull([7],''), @vAgentCodeIn08 = isnull([8],''),
				@vAgentCodeIn09 = isnull([9],''),@vAgentCodeIn10 = isnull([10],''),
				@vAgentLevel01 = [101], @vAgentLevel02 = [102], @vAgentLevel03 = [103], @vAgentLevel04 = [104], @vAgentLevel05 = [105],
				@vAgentLevel06 = [106], @vAgentLevel07 = [107], @vAgentLevel08 = [108], @vAgentLevel09 = [109], @vAgentLevel10 = [110]
			From Agentlevel a Left Join AgentLevel01 b on a.wAgentCodeIn=b.wAgentCodeIn
		
		if @vAgentCodeIn10 = '' begin	
			if @vAgentCodeIn03 = @pAgentCodeIn And (@vAgentLevel03 - @vAgentLevel02)=1 begin			
				-- if same sharelevel
				set @vAgentCodeIn10 = @vAgentCodeIn03
				set @vAgentLevel10 = @vAgentLevel03
				set @vAgentCodeIn03 = ''
				set @vAgentLevel03 = null;
			end		
			if @vAgentCodeIn04 = @pAgentCodeIn begin
				set @vAgentCodeIn10 = @vAgentCodeIn04
				set @vAgentLevel10 = @vAgentLevel04
				set @vAgentCodeIn04 = ''
				set @vAgentLevel04 = null;
			end
			if @vAgentCodeIn05 = @pAgentCodeIn begin
				set @vAgentCodeIn10 = @vAgentCodeIn05
				set @vAgentLevel10 = @vAgentLevel05
				set @vAgentCodeIn05 = ''; 
				set @vAgentLevel05 = null;                   
			end
			if @vAgentCodeIn06 = @pAgentCodeIn begin
				set @vAgentCodeIn10 = @vAgentCodeIn06 
				set @vAgentLevel10 = @vAgentLevel06
				set @vAgentCodeIn06 = '';
				set @vAgentLevel06 = null;
			end
			if @vAgentCodeIn07 = @pAgentCodeIn begin
				set @vAgentCodeIn10 = @vAgentCodeIn07
				set @vAgentLevel10 = @vAgentLevel07
				set @vAgentCodeIn07 = ''
				set @vAgentLevel07 = null;
			end
			if @vAgentCodeIn08 = @pAgentCodeIn begin
				set @vAgentCodeIn10 = @vAgentCodeIn08
				set @vAgentLevel10 = @vAgentLevel08
				set @vAgentCodeIn08 = ''; 
				set @vAgentLevel08 = null;                   
			end
			if @vAgentCodeIn09 = @pAgentCodeIn begin
				set @vAgentCodeIn10 = @vAgentCodeIn09 
				set @vAgentLevel10 = @vAgentLevel09
				set @vAgentCodeIn09 = '';
				set @vAgentLevel09 = null;
			end
		END
				
		if exists(select RowID from mAgent where wAgentCodeIn='1000000000') begin
			set @vCompCodeIn='1000000000';
		END
            
		INSERT into #sCompRollTypeList
		Select 
			ROW_NUMBER() OVER (order by wSortSeq),
			fg.wCompNo, 
			fg.wCageCodeIn,
			mr.wRollTypeCode,
			CONCAT(mc.wCompNo, substring(@pPeriodCodeIn, CHARINDEX('_', @pPeriodCodeIn), mc.wCompNo)) as wPeriodCodeIn,
			(CASE WHEN 
				(isnull(ms.wValue, '') != '' And
				(Select count(*) from mAgentLevel Where wAgentCodeIn = @pAgentCodeIn And wLvlAgentCodeIn In 
				(SELECT item as wUpperAgentCodeIn FROM dbo.fnSplit(ms.wValue,',') Where item!='')) > 0) 
			THEN 'Y' else 'N' END) as wIsUseLocalCurr
		FROM dbo.fnGetCompRollMode() fg
		INNER JOIN dbo.mCompany mc 
			ON mc.wCompNo = fg.wCompNo
		INNER JOIN dbo.mRollType mr
			ON mr.wCompNo = fg.wCompNo
		INNER JOIN dbo.mCage mc2
			ON mc2.wCompNo = mc.wCompNo
			AND mc2.wCageCodeIn = fg.wCageCodeIn
		left join mSysTable ms
			on ms.wLocationGrp = mc.wLocationGrp
			and ms.wItemCode = 'LINE_SETTLE_USE_LOCALCURR'
		where 
			fg.wCreateSettleSetWhenRoll = '1'
			AND mr.wStatus = 'A'
			AND mc.wLocationGrp = @sLocationGrp
		order by 
			wSortSeq

		declare @sLoopStart int = 0,
				@sLoopCount INT = (
				SELECT COUNT(*)
				FROM #sCompRollTypeList
				)
		WHILE (@sLoopStart < @sLoopCount)
		BEGIN
		
			SELECT 
				@pCompNo = wCompNo, 
				@wCageCodeIn = wCageCodeIn,
				@wRollTypeCode = wRollTypeCode, 
				@pPeriodCodeIn = wPeriodCodeIn, 
				@wIsUseLocalCurr = wIsUseLocalCurr 
			FROM #sCompRollTypeList
			where RowID = @sLoopStart+1;

			--FIND Def CommRate
			select top 1 @vRowID = RowID, @wCompCommRate = wCompCommRate, @wCommRate01 = wCommRate01, 
				@wCommRate02 = (CASE WHEN @vAgentCodeIn02 != ''
								THEN wCommRate02+ (CASE WHEN @vAgentCodeIn10 = '' THEN wCommRate03+ 
										wCommRate04+ wCommRate05+ wCommRate06+ wCommRate07+ 
										isnull(wCommRate08, 0)+ isnull(wCommRate09, 0)+ isnull(wCommRate10, 0) ELSE 0 END)
								ELSE 0 END),
				@wCommRate03 = (CASE WHEN @vAgentCodeIn03 != '' THEN wCommRate03 ELSE 0 END),
				@wCommRate04 = (CASE WHEN @vAgentCodeIn04 != '' THEN wCommRate04 ELSE 0 END), 
				@wCommRate05 = (CASE WHEN @vAgentCodeIn05 != '' THEN wCommRate05 ELSE 0 END), 
				@wCommRate06 = (CASE WHEN @vAgentCodeIn06 != '' THEN wCommRate06 ELSE 0 END), 
				@wCommRate07 = (CASE WHEN @vAgentCodeIn07 != '' THEN isnull(wCommRate07, 0) ELSE 0 END), 
				@wCommRate08 = (CASE WHEN @vAgentCodeIn08 != '' THEN isnull(wCommRate08, 0)ELSE 0 END), 
				@wCommRate09 = (CASE WHEN @vAgentCodeIn09 != '' THEN isnull(wCommRate09, 0) ELSE 0 END), 
				@wCommRate10 = (CASE WHEN @vAgentCodeIn10 != '' THEN 
									(CASE WHEN @vAgentCodeIn02 = '' THEN wCommRate02 ELSE 0 END) +
									(CASE WHEN @vAgentCodeIn03 = '' THEN wCommRate03 ELSE 0 END) +
									(CASE WHEN @vAgentCodeIn04 = '' THEN wCommRate04 ELSE 0 END) +
									(CASE WHEN @vAgentCodeIn05 = '' THEN wCommRate05 ELSE 0 END) +
									(CASE WHEN @vAgentCodeIn06 = '' THEN wCommRate06 ELSE 0 END) +
									(CASE WHEN @vAgentCodeIn07 = '' THEN isnull(wCommRate07, 0) ELSE 0 END) +
									(CASE WHEN @vAgentCodeIn08 = '' THEN isnull(wCommRate08, 0) ELSE 0 END) +
									(CASE WHEN @vAgentCodeIn09 = '' THEN isnull(wCommRate09, 0) ELSE 0 END) +
									wCommRate10
								ELSE 0 END),
				@wIntroCommRate01 = wIntroCommRate01, @wIntroCommRate02 = wIntroCommRate02,
				@wCompDrinkRate = wCompDrinkRate, @wDrinkRate01 = wDrinkRate01, 
				@wDrinkRate02 = (CASE WHEN @vAgentCodeIn02 != ''
								THEN wDrinkRate02+ (CASE WHEN @vAgentCodeIn10 = '' THEN wDrinkRate03+ 
										wDrinkRate04+ wDrinkRate05+ wDrinkRate06+ wDrinkRate07 
										+ wDrinkRate08+ wDrinkRate09+ wDrinkRate10 ELSE 0 END)
								ELSE 0 END),	
				@wDrinkRate03 = (CASE WHEN @vAgentCodeIn03 != '' THEN wDrinkRate03 ELSE 0 END),
				@wDrinkRate04 = (CASE WHEN @vAgentCodeIn04 != '' THEN wDrinkRate04 ELSE 0 END),
				@wDrinkRate05 = (CASE WHEN @vAgentCodeIn05 != '' THEN wDrinkRate05 ELSE 0 END),
				@wDrinkRate06 = (CASE WHEN @vAgentCodeIn06 != '' THEN wDrinkRate06 ELSE 0 END),
				@wDrinkRate07 = (CASE WHEN @vAgentCodeIn07 != '' THEN isnull(wDrinkRate07, 0) ELSE 0 END),
				@wDrinkRate08 = (CASE WHEN @vAgentCodeIn08 != '' THEN isnull(wDrinkRate08, 0) ELSE 0 END),
				@wDrinkRate09 = (CASE WHEN @vAgentCodeIn09 != '' THEN isnull(wDrinkRate09, 0) ELSE 0 END),
				@wDrinkRate10 = (CASE WHEN @vAgentCodeIn10 != '' THEN 		  
									(CASE WHEN @vAgentCodeIn02 = '' THEN wDrinkRate02 ELSE 0 END) +
									(CASE WHEN @vAgentCodeIn03 = '' THEN wDrinkRate03 ELSE 0 END) +
									(CASE WHEN @vAgentCodeIn04 = '' THEN wDrinkRate04 ELSE 0 END) +
									(CASE WHEN @vAgentCodeIn05 = '' THEN wDrinkRate05 ELSE 0 END) +
									(CASE WHEN @vAgentCodeIn06 = '' THEN wDrinkRate06 ELSE 0 END) +
									(CASE WHEN @vAgentCodeIn07 = '' THEN isnull(wDrinkRate07, 0) ELSE 0 END) +
									(CASE WHEN @vAgentCodeIn08 = '' THEN isnull(wDrinkRate08, 0) ELSE 0 END) +
									(CASE WHEN @vAgentCodeIn09 = '' THEN isnull(wDrinkRate09, 0) ELSE 0 END) +
									wDrinkRate10 
								ELSE 0 END),
				@wIntroDrinkRate01 = wIntroDrinkRate01, @wIntroDrinkRate02 = wIntroDrinkRate02,
				@wRewardsCommRate01 = wRewardsCommRate01, @wRewardsDrinkRate01 = wRewardsDrinkRate01
			from eSettleItemSet 
			where wCompNo=@pCompNo AND wCageCodeIn = @wCageCodeIn and wSettleType = 'M' and wType= 'D' 
				and wRollTypeCode = @wRollTypeCode and wLineGrp = ''						
				and (wEffectYearMth <= @pYearMth And (wExpireYearMth = '' Or wExpireYearMth >= @pYearMth))
				AND wChipCode = @pChipCode AND wCurrCode = @pCurrCode AND wPlayType = @pPlayType
			order by wPeriodCodeIn DESC

			SET @wCompCommRate = ISNULL(@wCompCommRate,0)
			SET @wCommRate01 = ISNULL(@wCommRate01,0)
			SET @wCommRate02 = ISNULL(@wCommRate02,0)
			SET @wCommRate03 = ISNULL(@wCommRate03,0) 
			SET @wCommRate04 = ISNULL(@wCommRate04,0)
			SET @wCommRate05 = ISNULL(@wCommRate05,0)
			SET @wCommRate06 = ISNULL(@wCommRate06,0)
			SET @wCommRate07 = ISNULL(@wCommRate07,0)
			SET @wCommRate08 = ISNULL(@wCommRate08,0) 
			SET @wCommRate09 = ISNULL(@wCommRate09,0) 
			SET @wCommRate10 = ISNULL(@wCommRate10,0)
			SET @wIntroCommRate01 = ISNULL(@wIntroCommRate01,0)
			SET @wIntroCommRate02 = ISNULL(@wIntroCommRate02,0) 
			SET @wCompDrinkRate = ISNULL(@wCompDrinkRate,0)
			SET @wDrinkRate01 = ISNULL(@wDrinkRate01,0)
			SET @wDrinkRate02 = ISNULL(@wDrinkRate02,0)
			SET @wDrinkRate03 = ISNULL(@wDrinkRate03,0)
			SET @wDrinkRate04 = ISNULL(@wDrinkRate04,0)
			SET @wDrinkRate05 = ISNULL(@wDrinkRate05,0)
			SET @wDrinkRate06 = ISNULL(@wDrinkRate06,0)
			SET @wDrinkRate07 = ISNULL(@wDrinkRate07,0) 
			SET @wDrinkRate08 = ISNULL(@wDrinkRate08,0)
			SET @wDrinkRate09 = ISNULL(@wDrinkRate09,0)
			SET @wDrinkRate10 = ISNULL(@wDrinkRate10,0)
			SET @wIntroDrinkRate01 = ISNULL(@wIntroDrinkRate01,0)
			SET @wIntroDrinkRate02 = ISNULL(@wIntroDrinkRate02,0)
			SET @wSettleCurrCode = ISNULL(@wSettleCurrCode,0)
			SET @wRewardsCommRate01 = ISNULL(@wRewardsCommRate01,0)
			SET @wRewardsDrinkRate01 = ISNULL(@wRewardsDrinkRate01,0) 

			IF (Select count(*) from eSettleItemSet 
					Where wExpireYearMth='' And wType='I' And wCompNo=@pCompNo AND wCageCodeIn = @wCageCodeIn And wAgentCodeIn=@pAgentCodeIn And 
						wCurrCode=@pCurrCode And wChipCode=@pChipCode And wPlayType=@pPlayType And wRollTypeCode=@wRollTypeCode)=0 BEGIN
				---								
				--exec dbo.spaGetRowID @pCompNo, 'eSettleItemSet', 1, @vRowID output
				exec spa.GetRowID @pCompNo, 'eSettleItemSet', @vRowID output

				INSERT INTO [dbo].[eSettleItemSet]
					([RowID],[wItemSetCodeIn],[wCompNo],[wPeriodCodeIn],[wCurrCode],[wFxRate],[wChipCode],[wSettleType],[wType],[wAgentCodeIn],[wCompCodeIn]
					,[wAgentCodeIn01],[wAgentCodeIn02],[wAgentCodeIn03],[wAgentCodeIn04],[wAgentCodeIn05],[wAgentCodeIn06],[wAgentCodeIn07]
					,[wAgentCodeIn08],[wAgentCodeIn09],[wAgentCodeIn10]
					,[wIntroducerCodeIn01],[wIntroducerCodeIn02],[wRollTypeCode],[wCompCommRate]
					,[wCommRate01],[wCommRate02],[wCommRate03],[wCommRate04],[wCommRate05],[wCommRate06],[wCommRate07],[wCommRate08],[wCommRate09],[wCommRate10]
					,[wIntroCommRate01],[wIntroCommRate02],[wCompDrinkRate]
					,[wDrinkRate01],[wDrinkRate02],[wDrinkRate03],[wDrinkRate04],[wDrinkRate05],[wDrinkRate06],[wDrinkRate07],[wDrinkRate08],[wDrinkRate09],[wDrinkRate10]
					,[wIntroDrinkRate01],[wIntroDrinkRate02],[wStatus],[wUpdBy],[wUpdDt]
					,[wDrinkToCashRate],[wDrinkPeriod],[wDrinkStatus],[wUpdBy_Drink],[wUpdDt_Drink]
					,[wEffectYearMth],[wExpireYearMth],[wDrinkToCashRate_Share],[wLineGrp], [wAgentLevel01], [wAgentLevel02]
					,[wAgentLevel03],[wAgentLevel04],[wAgentLevel05],[wAgentLevel06],[wAgentLevel07],[wAgentLevel08],[wAgentLevel09],[wAgentLevel10]
					,[wSettleCurrCode],[wPlayType], [wCageCodeIn],[wRewardsCodeIn01],[wRewardsCommRate01],[wRewardsDrinkRate01])
				Select 
					@vRowID,'' ,@pCompNo, @pPeriodCodeIn, @pCurrCode, @pFxRate,  @pChipCode, 'M', 'I', @pAgentCodeIn, @vCompCodeIn 
					,@vAgentCodeIn01, @vAgentCodeIn02, @vAgentCodeIn03, @vAgentCodeIn04, @vAgentCodeIn05, @vAgentCodeIn06, @vAgentCodeIn07 
					,@vAgentCodeIn08, @vAgentCodeIn09, @vAgentCodeIn10 
					,'', '', @wRollTypeCode, @wCompCommRate 
					,@wCommRate01, @wCommRate02, @wCommRate03, @wCommRate04, @wCommRate05, @wCommRate06, @wCommRate07, @wCommRate08, @wCommRate09, @wCommRate10  
					,@wIntroCommRate01, @wIntroCommRate02, @wCompDrinkRate 
					,@wDrinkRate01, @wDrinkRate02, @wDrinkRate03, @wDrinkRate04, @wDrinkRate05, @wDrinkRate06, @wDrinkRate07, @wDrinkRate08, @wDrinkRate09, @wDrinkRate10 
					,@wIntroDrinkRate01, @wIntroDrinkRate02, @sStatus, @pUpdBy, @pUpdDt 
					,0, 0, 'O', @pUpdBy, @pUpdDt 
					,@pYearMth, '', 0, '', @vAgentLevel01, @vAgentLevel02, @vAgentLevel03, @vAgentLevel04
					,@vAgentLevel05, @vAgentLevel06, @vAgentLevel07,@vAgentLevel08, @vAgentLevel09, @vAgentLevel10, null,@pPlayType, @wCageCodeIn, '',@wRewardsCommRate01,@wRewardsDrinkRate01
			END

			SET @sLoopStart = @sLoopStart + 1
		END	
			
		


	COMMIT TRAN tranSettleItemSet
	--END TRY
	--BEGIN CATCH
	--	WHILE @@trancount <> 0 BEGIN
 --       	ROLLBACK TRAN
 --       END

	--	DECLARE @vLogInfo NVARCHAR(MAX), @sProc VARCHAR(100)
 --       DECLARE @sRtnCodeLog INT;
 --       DECLARE @sErrMessageLog NVARCHAR(MAX)
 --   	SELECT @sProc = OBJECT_NAME(@@PROCID)
	--	--SET @pRtnCode = -1
 -- --      SET @pErrMessage = 'UNHANDLED_EXCEPTION';
	--	--EXEC spa.WriteErrorLog @pCompNo, @pCompNo, @sProc, @vLogInfo, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
 --       --SET @pErrMessage += 'LOG: ' + CAST(@sRtnCodeLog AS NVARCHAR(5)) + @sErrMessageLog
	--END CATCH
END




GO
