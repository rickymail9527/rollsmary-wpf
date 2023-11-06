SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[spzGenSettleItemSetLevel_ForCheck]
	/*
		-- Create Record to test.zSettleItemSetLevel Table
		exec [util].[spzGenSettleItemSetLevel_ForCheck]

		-- then compare with eSettleItemSetLevel Table
		Select * from test.zSettleItemSetLevel t
			Left Join eSettleItemSetLevel v on v.wAgentCodeIn=t.wAgentCodeIn And v.wLvlAgentCodeIn=t.wLvlAgentCodeIn
		Where v.wExpireYearMth='' And v.RowID is null

		2020-06-28, OP#29498, eSettleItemSet 改為用 eSettleItemSetV2
	*/
AS
BEGIN
	SET NOCOUNT ON
	SET XACT_ABORT ON  --  automatically rolls back the current transaction when a Transact-SQL statement raises a run-time error
	Declare @pAgentCodeIn varchar(14)=''
	/*
		-- Create test.zSettleItemSetLevel Table
		SET ANSI_NULLS ON
		GO

		SET QUOTED_IDENTIFIER ON
		GO

		SET ANSI_PADDING ON
		GO

		CREATE TABLE [test].[zSettleItemSetLevel](
			[wRowId] [int] IDENTITY(1,1) NOT NULL,
			[wAgentCodeIn] [varchar](14) NULL,
			[wLvlAgentCodeIn] [varchar](14) NULL,
			[wAgentLevel] [int] NULL,
			[wType] [varchar](10) NULL,
			[wEffectYearMth] [varchar](6) NULL,
			[wExpireYearMth] [varchar](6) NULL,
			[wIsShareGrp] [char](1) NULL,
			[wShareLevel] [int] NULL,
			[wAdd] [varchar](1) NULL DEFAULT (''),
			[wLocation] [int] NULL,
		PRIMARY KEY NONCLUSTERED 
		(
			[wRowId] ASC
		)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [OLTP_DFG]
		) ON [OLTP_DFG]

		GO

		SET ANSI_PADDING ON
		GO	
	*/
	Truncate TAble test.zSettleItemSetLevel 
	----------------------------------------------------------------------------------------
	Insert into test.zSettleItemSetLevel 
		(wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel, wType, wEffectYearMth, wExpireYearMth, wIsShareGrp, wShareLevel, wAdd, wLocation)
	Select v.wAgentCodeIn, v.wLvlAgentCodeIn, v.wAgentLevel, v.wType, v.wEffectYearMth, v.wExpireYearMth, v.wIsShareGrp, v.wShareLevel, '', v.wAgentLevel
			from mAgentLevel v
			inner join mAgent a on a.wAgentCodeIn=v.wAgentCodeIn
		Where a.wType='AGENT' And v.wExpireYearMth=''
			And (@pAgentCodeIn ='' or v.wAgentCodeIn = @pAgentCodeIn) 

	----------------------------------------------------------------------------------------
	-- Level 1
	Insert into test.zSettleItemSetLevel
		(wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel, wType, wEffectYearMth, wExpireYearMth, wIsShareGrp, wShareLevel, wAdd, wLocation)	
		select s.wAgentCodeIn, s.wAgentCodeIn01, s.wAgentLevel01, 'AGENT', s.wEffectYearMth, s.wExpireYearMth, '', null, 'Y', 1
			From eSettleItemSetV2 s 
				Left join test.zSettleItemSetLevel v on v.wAgentCodeIn=s.wAgentCodeIn And v.wLvlAgentCodeIn=s.wAgentCodeIn01
			Where s.wType = 'I' And s.wAgentCodeIn01 !=''
				And (@pAgentCodeIn ='' or s.wAgentCodeIn = @pAgentCodeIn) And s.wExpireYearMth=''	
				And v.wRowId is null
			Group by s.wAgentCodeIn, s.wAgentCodeIn01, s.wAgentLevel01, s.wEffectYearMth, s.wExpireYearMth

	-- Level 2
	Insert into test.zSettleItemSetLevel
		(wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel, wType, wEffectYearMth, wExpireYearMth, wIsShareGrp, wShareLevel, wAdd, wLocation)	
		select s.wAgentCodeIn, s.wAgentCodeIn02, s.wAgentLevel02, 'AGENT', s.wEffectYearMth, s.wExpireYearMth, '', null, 'Y', 2
			From eSettleItemSetV2 s 
				Left join test.zSettleItemSetLevel v on v.wAgentCodeIn=s.wAgentCodeIn And v.wLvlAgentCodeIn=s.wAgentCodeIn02
			Where s.wType = 'I' And s.wAgentCodeIn02 !=''
				And (@pAgentCodeIn ='' or s.wAgentCodeIn = @pAgentCodeIn) And s.wExpireYearMth=''	
				And v.wRowId is null
			Group by s.wAgentCodeIn, s.wAgentCodeIn02, s.wAgentLevel02, s.wEffectYearMth, s.wExpireYearMth

	-- Level 3
	Insert into test.zSettleItemSetLevel
		(wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel, wType, wEffectYearMth, wExpireYearMth, wIsShareGrp, wShareLevel, wAdd, wLocation)	
		select s.wAgentCodeIn, s.wAgentCodeIn03, s.wAgentLevel03, 'AGENT', s.wEffectYearMth, s.wExpireYearMth, '', null, 'Y', 3
			From eSettleItemSetV2 s 
				Left join test.zSettleItemSetLevel v on v.wAgentCodeIn=s.wAgentCodeIn And v.wLvlAgentCodeIn=s.wAgentCodeIn03
			Where s.wType = 'I' And s.wAgentCodeIn03 !=''
				And (@pAgentCodeIn ='' or s.wAgentCodeIn = @pAgentCodeIn) And s.wExpireYearMth=''	
				And v.wRowId is null
			Group by s.wAgentCodeIn, s.wAgentCodeIn03, s.wAgentLevel03, s.wEffectYearMth, s.wExpireYearMth
			
	-- Level 4
	Insert into test.zSettleItemSetLevel
		(wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel, wType, wEffectYearMth, wExpireYearMth, wIsShareGrp, wShareLevel, wAdd, wLocation)	
		select s.wAgentCodeIn, s.wAgentCodeIn04, s.wAgentLevel04, 'AGENT', s.wEffectYearMth, s.wExpireYearMth, '', null, 'Y', 4
			From eSettleItemSetV2 s 
				Left join test.zSettleItemSetLevel v on v.wAgentCodeIn=s.wAgentCodeIn And v.wLvlAgentCodeIn=s.wAgentCodeIn04
			Where s.wType = 'I' And s.wAgentCodeIn04 !=''
				And (@pAgentCodeIn ='' or s.wAgentCodeIn = @pAgentCodeIn) And s.wExpireYearMth=''	
				And v.wRowId is null
			Group by s.wAgentCodeIn, s.wAgentCodeIn04, s.wAgentLevel04, s.wEffectYearMth, s.wExpireYearMth			

	-- Level 5
	Insert into test.zSettleItemSetLevel
		(wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel, wType, wEffectYearMth, wExpireYearMth, wIsShareGrp, wShareLevel, wAdd, wLocation)	
		select s.wAgentCodeIn, s.wAgentCodeIn05, s.wAgentLevel05, 'AGENT', s.wEffectYearMth, s.wExpireYearMth, '', null, 'Y', 5
			From eSettleItemSetV2 s 
				Left join test.zSettleItemSetLevel v on v.wAgentCodeIn=s.wAgentCodeIn And v.wLvlAgentCodeIn=s.wAgentCodeIn05
			Where s.wType = 'I' And s.wAgentCodeIn05 !=''
				And (@pAgentCodeIn ='' or s.wAgentCodeIn = @pAgentCodeIn) And s.wExpireYearMth=''	
				And v.wRowId is null
			Group by s.wAgentCodeIn, s.wAgentCodeIn05, s.wAgentLevel05, s.wEffectYearMth, s.wExpireYearMth	

	-- Level 6
	Insert into test.zSettleItemSetLevel
		(wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel, wType, wEffectYearMth, wExpireYearMth, wIsShareGrp, wShareLevel, wAdd, wLocation)	
		select s.wAgentCodeIn, s.wAgentCodeIn06, s.wAgentLevel06, 'AGENT', s.wEffectYearMth, s.wExpireYearMth, '', null, 'Y', 6
			From eSettleItemSetV2 s 
				Left join test.zSettleItemSetLevel v on v.wAgentCodeIn=s.wAgentCodeIn And v.wLvlAgentCodeIn=s.wAgentCodeIn06
			Where s.wType = 'I' And s.wAgentCodeIn06 !=''
				And (@pAgentCodeIn ='' or s.wAgentCodeIn = @pAgentCodeIn) And s.wExpireYearMth=''	
				And v.wRowId is null
			Group by s.wAgentCodeIn, s.wAgentCodeIn06, s.wAgentLevel06, s.wEffectYearMth, s.wExpireYearMth	
										
	-- Level 7
	Insert into test.zSettleItemSetLevel
		(wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel, wType, wEffectYearMth, wExpireYearMth, wIsShareGrp, wShareLevel, wAdd, wLocation)	
		select s.wAgentCodeIn, s.wAgentCodeIn07, s.wAgentLevel07, 'AGENT', s.wEffectYearMth, s.wExpireYearMth, '', null, 'Y', 7
			From eSettleItemSetV2 s 
				Left join test.zSettleItemSetLevel v on v.wAgentCodeIn=s.wAgentCodeIn And v.wLvlAgentCodeIn=s.wAgentCodeIn07
			Where s.wType = 'I' And s.wAgentCodeIn07 !=''
				And (@pAgentCodeIn ='' or s.wAgentCodeIn = @pAgentCodeIn) And s.wExpireYearMth=''	
				And v.wRowId is null
			Group by s.wAgentCodeIn, s.wAgentCodeIn07, s.wAgentLevel07, s.wEffectYearMth, s.wExpireYearMth	

	-- Level 8
	Insert into test.zSettleItemSetLevel
		(wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel, wType, wEffectYearMth, wExpireYearMth, wIsShareGrp, wShareLevel, wAdd, wLocation)	
		select s.wAgentCodeIn, s.wAgentCodeIn08, s.wAgentLevel08, 'AGENT', s.wEffectYearMth, s.wExpireYearMth, '', null, 'Y', 8
			From eSettleItemSetV2 s 
				Left join test.zSettleItemSetLevel v on v.wAgentCodeIn=s.wAgentCodeIn And v.wLvlAgentCodeIn=s.wAgentCodeIn08
			Where s.wType = 'I' And s.wAgentCodeIn08 !=''
				And (@pAgentCodeIn ='' or s.wAgentCodeIn = @pAgentCodeIn) And s.wExpireYearMth=''	
				And v.wRowId is null
			Group by s.wAgentCodeIn, s.wAgentCodeIn08, s.wAgentLevel08, s.wEffectYearMth, s.wExpireYearMth		

	-- Level 9
	Insert into test.zSettleItemSetLevel
		(wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel, wType, wEffectYearMth, wExpireYearMth, wIsShareGrp, wShareLevel, wAdd, wLocation)	
		select s.wAgentCodeIn, s.wAgentCodeIn09, s.wAgentLevel09, 'AGENT', s.wEffectYearMth, s.wExpireYearMth, '', null, 'Y', 9
			From eSettleItemSetV2 s 
				Left join test.zSettleItemSetLevel v on v.wAgentCodeIn=s.wAgentCodeIn And v.wLvlAgentCodeIn=s.wAgentCodeIn09
			Where s.wType = 'I' And s.wAgentCodeIn09 !=''
				And (@pAgentCodeIn ='' or s.wAgentCodeIn = @pAgentCodeIn) And s.wExpireYearMth=''	
				And v.wRowId is null
			Group by s.wAgentCodeIn, s.wAgentCodeIn09, s.wAgentLevel09, s.wEffectYearMth, s.wExpireYearMth		

	-- Level 10
	Insert into test.zSettleItemSetLevel
		(wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel, wType, wEffectYearMth, wExpireYearMth, wIsShareGrp, wShareLevel, wAdd, wLocation)	
		select s.wAgentCodeIn, s.wAgentCodeIn10, s.wAgentLevel10, 'AGENT', s.wEffectYearMth, s.wExpireYearMth, '', null, 'Y', 10
			From eSettleItemSetV2 s 
				Left join test.zSettleItemSetLevel v on v.wAgentCodeIn=s.wAgentCodeIn And v.wLvlAgentCodeIn=s.wAgentCodeIn10
			Where s.wType = 'I' And s.wAgentCodeIn10 !=''
				And (@pAgentCodeIn ='' or s.wAgentCodeIn = @pAgentCodeIn) And s.wExpireYearMth=''	
				And v.wRowId is null
			Group by s.wAgentCodeIn, s.wAgentCodeIn10, s.wAgentLevel10, s.wEffectYearMth, s.wExpireYearMth		

	-- Introducer 01
	Insert into test.zSettleItemSetLevel
		(wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel, wType, wEffectYearMth, wExpireYearMth, wIsShareGrp, wShareLevel, wAdd, wLocation)	
		select s.wAgentCodeIn, s.wIntroducerCodeIn01, 99, 'INTRO1', s.wEffectYearMth, s.wExpireYearMth, '', null, 'Y', 97
			From eSettleItemSetV2 s 
			Where s.wType = 'I' And s.wIntroducerCodeIn01 !='' 
				And (@pAgentCodeIn ='' or s.wAgentCodeIn = @pAgentCodeIn) And s.wExpireYearMth=''	 
			Group by s.wAgentCodeIn, s.wIntroducerCodeIn01, s.wEffectYearMth, s.wExpireYearMth
	
	-- Introducer 02
	Insert into test.zSettleItemSetLevel
		(wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel, wType, wEffectYearMth, wExpireYearMth, wIsShareGrp, wShareLevel, wAdd, wLocation)	
		select s.wAgentCodeIn, s.wIntroducerCodeIn02, 99, 'INTRO2', s.wEffectYearMth, s.wExpireYearMth, '', null, 'Y', 98
			From eSettleItemSetV2 s 
			where s.wType = 'I' And s.wIntroducerCodeIn02 !='' 
				And (@pAgentCodeIn ='' or s.wAgentCodeIn = @pAgentCodeIn) And s.wExpireYearMth=''		
			Group by s.wAgentCodeIn, s.wIntroducerCodeIn02, s.wEffectYearMth, s.wExpireYearMth;

		-- Introducer 02
	Insert into test.zSettleItemSetLevel
		(wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel, wType, wEffectYearMth, wExpireYearMth, wIsShareGrp, wShareLevel, wAdd, wLocation)	
		select s.wAgentCodeIn, s.wRewardsCodeIn01, 99, 'REWARD1', s.wEffectYearMth, s.wExpireYearMth, '', null, 'Y', 98
			From eSettleItemSetV2 s 
			where s.wType = 'I' And s.wRewardsCodeIn01 !='' 
				And (@pAgentCodeIn ='' or s.wAgentCodeIn = @pAgentCodeIn) And s.wExpireYearMth=''		
			Group by s.wAgentCodeIn, s.wRewardsCodeIn01, s.wEffectYearMth, s.wExpireYearMth;
	
spReturn:
	--IF OBJECT_ID('tempdb..test.zSettleItemSetLevel') IS NOT NULL
	--	DROP TABLE test.zSettleItemSetLevel

	SELECT * from test.zSettleItemSetLevel
END




GO
