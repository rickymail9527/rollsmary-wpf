SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[spzCreateSettleItemSetLevel]
(
	-- exec [util].spzCreateSettleItemSetLevel 10, '1000031466', 'Y', 0
	--2020-06-28, OP#29498, eSettleItemSet 改為用 eSettleItemSetV2
	--@pYearMth varchar(6),
	@pCompMainNo int,
	@pAgentCodeIn varchar(14),
	@pPreview varchar(1),
	@pRtn int output
)
AS
	SET NOCOUNT ON 
	Create table #sLevelList
    (
		wAgentCodeIn varchar(14),	
		wLvlAgentCodeIn varchar(14),
		wAgentLevel int,
		wType varchar(10),
    	wEffectYearMth varchar(6),
    	wExpireYearMth varchar(6),
    );
    Create table #sLevelListShareGrp
    (
		wAgentCodeIn varchar(14),	
		wLvlAgentCodeIn varchar(14),
		wAgentLevel INT,
		wType nvarchar(10),
    	wEffectYearMth varchar(6),
    	wExpireYearMth varchar(6),
    );	
	----------------------------------------------------------------------------------------
	Insert into #sLevelList
	-- Level 1
		select wAgentCodeIn, wAgentCodeIn01, wAgentLevel01, 'AGENT', wEffectYearMth, wExpireYearMth
			From eSettleItemSetV2 s Where wType = 'I' And wAgentCodeIn01 !=''
				And (@pAgentCodeIn ='' or wAgentCodeIn = @pAgentCodeIn) And wExpireYearMth=''	
			Group by wAgentCodeIn, wAgentCodeIn01, wAgentLevel01, wEffectYearMth, wExpireYearMth
	-- Level 2
		union all
		select wAgentCodeIn, wAgentCodeIn02, wAgentLevel02, 'AGENT', wEffectYearMth, wExpireYearMth
			From eSettleItemSetV2 s Where wType = 'I' And wAgentCodeIn02 !=''
				And (@pAgentCodeIn ='' or wAgentCodeIn = @pAgentCodeIn) And wExpireYearMth=''	
			Group by wAgentCodeIn, wAgentCodeIn02, wAgentLevel02, wEffectYearMth, wExpireYearMth
	-- Level 3
		union all
		select wAgentCodeIn, wAgentCodeIn03, wAgentLevel03, 'AGENT', wEffectYearMth, wExpireYearMth
			From eSettleItemSetV2 s Where wType = 'I' And wAgentCodeIn03 !=''
				And (@pAgentCodeIn ='' or wAgentCodeIn = @pAgentCodeIn) And wExpireYearMth=''	
			Group by wAgentCodeIn, wAgentCodeIn03, wAgentLevel03, wEffectYearMth, wExpireYearMth
	-- Level 4
		union all
		select wAgentCodeIn, wAgentCodeIn04, wAgentLevel04, 'AGENT', wEffectYearMth, wExpireYearMth
			From eSettleItemSetV2 s Where wType = 'I' And wAgentCodeIn04 !=''
				And (@pAgentCodeIn ='' or wAgentCodeIn = @pAgentCodeIn) And wExpireYearMth=''	
			Group by wAgentCodeIn, wAgentCodeIn04, wAgentLevel04, wEffectYearMth, wExpireYearMth
	-- Level 5
		union all
		select wAgentCodeIn, wAgentCodeIn05, wAgentLevel05, 'AGENT', wEffectYearMth, wExpireYearMth
			From eSettleItemSetV2 s Where wType = 'I' And wAgentCodeIn05 !='' 
				And (@pAgentCodeIn ='' or wAgentCodeIn = @pAgentCodeIn) And wExpireYearMth=''	
			Group by wAgentCodeIn, wAgentCodeIn05, wAgentLevel05, wEffectYearMth, wExpireYearMth
	-- Level 6
		union all
		select wAgentCodeIn, wAgentCodeIn06, wAgentLevel06, 'AGENT', wEffectYearMth, wExpireYearMth
			From eSettleItemSetV2 s Where wType = 'I' And wAgentCodeIn06 !='' 
				And (@pAgentCodeIn ='' or wAgentCodeIn = @pAgentCodeIn) And wExpireYearMth=''	
			Group by wAgentCodeIn, wAgentCodeIn06, wAgentLevel06, wEffectYearMth, wExpireYearMth
	-- Level 7
		union all
		select wAgentCodeIn, wAgentCodeIn07, wAgentLevel07, 'AGENT', wEffectYearMth, wExpireYearMth
			From eSettleItemSetV2 s Where wType = 'I' And wAgentCodeIn07 !='' 
				And (@pAgentCodeIn ='' or wAgentCodeIn = @pAgentCodeIn) And wExpireYearMth=''				
			Group by wAgentCodeIn, wAgentCodeIn07, wAgentLevel07, wEffectYearMth, wExpireYearMth
	-- Level 8
		union all
		select wAgentCodeIn, wAgentCodeIn08, wAgentLevel08, 'AGENT', wEffectYearMth, wExpireYearMth
			From eSettleItemSetV2 s Where wType = 'I' And wAgentCodeIn08 !='' 
				And (@pAgentCodeIn ='' or wAgentCodeIn = @pAgentCodeIn) And wExpireYearMth=''				
			Group by wAgentCodeIn, wAgentCodeIn08, wAgentLevel08, wEffectYearMth, wExpireYearMth
	-- Level 9
		union all
		select wAgentCodeIn, wAgentCodeIn09, wAgentLevel09, 'AGENT', wEffectYearMth, wExpireYearMth
			From eSettleItemSetV2 s Where wType = 'I' And wAgentCodeIn09 !='' 
				And (@pAgentCodeIn ='' or wAgentCodeIn = @pAgentCodeIn) And wExpireYearMth=''				
			Group by wAgentCodeIn, wAgentCodeIn09, wAgentLevel09, wEffectYearMth, wExpireYearMth
	-- Level 10
		union all
		select wAgentCodeIn, wAgentCodeIn10, wAgentLevel10, 'AGENT', wEffectYearMth, wExpireYearMth
			From eSettleItemSetV2 s Where wType = 'I' And wAgentCodeIn10 !='' 
				And (@pAgentCodeIn ='' or wAgentCodeIn = @pAgentCodeIn) And wExpireYearMth=''				
			Group by wAgentCodeIn, wAgentCodeIn10, wAgentLevel10, wEffectYearMth, wExpireYearMth
	-- Introducer 01
		union all
		select wAgentCodeIn, wIntroducerCodeIn01, 99, 'INTRO1', wEffectYearMth, wExpireYearMth
			From eSettleItemSetV2 s Where wType = 'I' And wIntroducerCodeIn01 !='' 
				And (@pAgentCodeIn ='' or wAgentCodeIn = @pAgentCodeIn) And wExpireYearMth=''	 
			Group by wAgentCodeIn, wIntroducerCodeIn01, wEffectYearMth, wExpireYearMth
	-- Introducer 02
		union all
		select wAgentCodeIn, wIntroducerCodeIn02, 99, 'INTRO2', wEffectYearMth, wExpireYearMth
			From eSettleItemSetV2 s Where wType = 'I' And wIntroducerCodeIn02 !='' 
				And (@pAgentCodeIn ='' or wAgentCodeIn = @pAgentCodeIn) And wExpireYearMth=''		
			Group by wAgentCodeIn, wIntroducerCodeIn02, wEffectYearMth, wExpireYearMth
	-- Reward 01
		union all
		select wAgentCodeIn, s.wRewardsCodeIn01, 99, 'REWARD1', wEffectYearMth, wExpireYearMth
			From eSettleItemSetV2 s Where wType = 'I' And wRewardsCodeIn01 !='' 
				And (@pAgentCodeIn ='' or wAgentCodeIn = @pAgentCodeIn) And wExpireYearMth=''		
			Group by wAgentCodeIn, wRewardsCodeIn01, wEffectYearMth, wExpireYearMth;
	------------------------------------------------------------------------------------------------------
	Insert into #sLevelListShareGrp
		select v.wAgentCodeIn, m1.wAgentCodeIn, m1.wAgentLevel, 'AGENT', v.wEffectYearMth, v.wExpireYearMth
			From #sLevelList v Left Join mAgent m on m.wAgentCodeIn = v.wLvlAgentCodeIn  
			Left join mAgent m1 on m1.wAgentCodeIn = m.wUpLvlAgentCodeIn
			Where m1.wIsShareGrp = 'Y'
	----
	Insert into #sLevelList
	-- Level 1
		select wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel, 'AGENT', wEffectYearMth, wExpireYearMth	
			From #sLevelListShareGrp
	------------------------------------------------------------------------------------------------------
	IF (@pPreview = 'Y')
	BEGIN
		Select * from #sLevelList
	END
	ELSE
	BEGIN
		DECLARE @sRecCount int, @sRID bigint, @sStartRID bigint
		Select @sRecCount = count(*)+1 from #sLevelList;
		EXEC spaGetRowID @pCompMainNo, 'eSettleItemSetLevel', @sRecCount, @rtn = @sRID output ;
		SET @sStartRID = @sRID - (@sRecCount - 1)
		-- Delete Previous Record
		IF (@pAgentCodeIn != '')
		BEGIN
			Delete from eSettleItemSetLevel Where wAgentCodeIn = @pAgentCodeIn
		END
		-- Insert Record	
		Insert into eSettleItemSetLevel
			(RowID, wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel, wType, wEffectYearMth, wExpireYearMth)
		Select @sStartRID +(ROW_NUMBER() OVER (ORDER BY wAgentCodeIn)),
				wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel, wType, wEffectYearMth, wExpireYearMth
			From #sLevelList
		-- Delete duplicate		
		--Delete from eSettleItemSetLevel
		--	Where (wagentCodeIn+ wLvlAgentCodeIn+ wEffectYearMth) In
		--	(Select wagentCodeIn+ wLvlAgentCodeIn+ wEffectYearMth from eSettleItemSetLevel 
		--		Group by wagentCodeIn, wLvlAgentCodeIn, wEffectYearMth having COUNT(*)>1)
		--	And wExpireYearMth !='' 
		--	And (@pAgentCodeIn ='' or wAgentCodeIn = @pAgentCodeIn)
		--Delete from eSettleItemSetLevel
		--	Where (wagentCodeIn+ wLvlAgentCodeIn) In
		--	(Select wagentCodeIn+ wLvlAgentCodeIn from eSettleItemSetLevel 
		--		Group by wagentCodeIn, wLvlAgentCodeIn having COUNT(*)>1)
		--	And (wEffectYearMth ='201207')
		--	And (@pAgentCodeIn ='' or wAgentCodeIn = @pAgentCodeIn)
		/*
			Delete from eSettleItemSetLevel
			Where (wagentCodeIn+ wLvlAgentCodeIn++cast(wAGentLEvel as nvarchar(2))+wType+wEffectYearMTh) In
			(Select wagentCodeIn+ wLvlAgentCodeIn+cast(wAGentLEvel as nvarchar(2))+wType+max(wEffectYearMTh)
			 from eSettleItemSetLevel 
				Where wExpireYearMTh =''
				Group by wagentCodeIn, wLvlAgentCodeIn, wagentlevel, wtype 
				having COUNT(*)>1)
		*/
	END
	




GO
