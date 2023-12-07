SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [util].[spzCheckSettleItmSet]
(
	/*
		exec util.spzCheckSettleItmSet 0, '201302', 'mac01', 'Y',0

		2020-06-29 OP#29498, eSettleItemSet 改為用 eSettleItemSetV2
		2020-07-09 Fix failed varchar to data type int
	*/
	@pCompNo int,
	@pYearMth varchar(6),
	@pLocationGrp varchar(15) = '',
	@pPreview varchar(1) ='N',
	@pRtn int output
)
AS
BEGIN
	SET NOCOUNT ON 
	-- (*) Frequency Problem, (#) Need Check but not frequecy have problem
	-----------------------------------------------------------------------------------
	-- Check Reward 01 which have settting 
		Select * from eSettleItemSetV2 s Left Join eSettleItemSetV2 s1 on s.wAgentCodeIn = s1.wAgentCodeIn
			Where s.wRewardsCodeIn01 !='' And s.wRewardsCommRate01 =0 And s.wRewardsDrinkRate01=0 And
				(s1.wRewardsCodeIn01 !='' And (s1.wRewardsCommRate01 <>0 or s1.wRewardsDrinkRate01<>0)) And s1.RowID is null
			--Select * from eSettleItemSet Where wRewardsCodeIn01 !='' And (wRewardsCommRate01 <>0 or wRewardsDrinkRate01<>0)
	-----------------------------------------------------------------------------------
	-----------------------------------------------------------------------------------
	-- Check Introducer 02 which have settting 
		Select * from eSettleItemSetV2 s Left Join eSettleItemSetV2 s1 on s.wAgentCodeIn = s1.wAgentCodeIn
			Where s.wIntroducerCodeIn02 !='' And s.wIntroCommRate02 =0 And s.wIntroDrinkRate02=0 And
				(s1.wIntroducerCodeIn02 !='' And (s1.wIntroCommRate02 <>0 or s1.wIntroDrinkRate02<>0)) And s1.RowID is null
			--Select * from eSettleItemSet Where wIntroducerCodeIn02 !='' And (wIntroCommRate02 <>0 or wIntroDrinkRate02<>0)
	-----------------------------------------------------------------------------------
	-- Check Introducer 01 which have settting 
		Select * from eSettleItemSetV2 s Left Join eSettleItemSetV2 s1 on s.wAgentCodeIn = s1.wAgentCodeIn
			Where s.wIntroducerCodeIn01 !='' And s.wIntroCommRate01 =0 And s.wIntroDrinkRate01=0 And
				(s1.wIntroducerCodeIn01 !='' And (s1.wIntroCommRate01 <>0 or s1.wIntroDrinkRate01<>0)) And s1.RowID is null
			--Select * from eSettleItemSet Where wIntroducerCodeIn01 !='' And (wIntroCommRate01 <>0 or wIntroDrinkRate01<>0)
			/*
				Update eSettleItemSet Set wIntroducerCodeIn02 ='' Where wIntroCommRate02 =0 And wIntroDrinkRate02=0
				Update eSettleItemSet Set wIntroducerCodeIn01 ='' Where wIntroducerCodeIn01 !='' And wIntroCommRate01 =0 And wIntroDrinkRate01=0
				Update eSettleItemSet Set wIntroCommRate01 =0, wIntroDrinkRAte01=0 
				Where  wIntroducerCodeIn01 ='' And (wIntroCommRate01 <>0 Or wIntroDrinkRate01<>0 )
			*/
	-----------------------------------------------------------------------------------
	-- Find Out Introducer 01 and 02 which have setting (have 15 record)
		/*
			Select * from eSettleItemSet Where wIntroducerCodeIn01 !='' And (wIntroCommRate01 <>0 or wIntroDrinkRate01<>0)
				And (wIntroducerCodeIn01 = wAgentCodeIn01 or wIntroducerCodeIn01 = wAgentCodeIn02 or
					wIntroducerCodeIn01 = wAgentCodeIn03 or wIntroducerCodeIn01 = wAgentCodeIn04 or
					wIntroducerCodeIn01 = wAgentCodeIn05 or wIntroducerCodeIn01 = wAgentCodeIn06 or
					wIntroducerCodeIn01 = wAgentCodeIn07 or wIntroducerCodeIn01 = wAgentCodeIn08 or
					wIntroducerCodeIn01 = wAgentCodeIn09 or wIntroducerCodeIn01 = wAgentCodeIn10)
		*/
	-----------------------------------------------------------------------------------
	-- Find SettleItemSet Which have same agent but missing intro
		Select s1.* from eSettleItemSetV2 s1 inner join eSettleItemSetV2 s2 on s1.wCompNo=s2.wCompNo 
			And s1.wAgentCodeIn = s2.wAgentCodeIn And s1.wRollTypeCode=s2.wRollTypeCode 
			And s1.wEffectYearMth=s2.wEffectYearMth
		Where (s2.wIntroducerCodeIn01 !='' And (s2.wIntroCommRate01 <>0 or s2.wIntroDrinkRate01<>0))
			And s1.wIntroducerCodeIn01 != s2.wIntroducerCodeIn01 Order by wCompNo, wAgentCodeIn
		/*
			Update s1 Set wIntroducerCodeIn01 = s2.wIntroducerCodeIn01
			From eSettleItemSet s1
				inner join eSettleItemSet s2 on s1.wAgentCodeIn = s2.wAgentCodeIn
			Where (s2.wIntroducerCodeIn01 !='' And (s2.wIntroCommRate01 <>0 or s2.wIntroDrinkRate01<>0))
				And s1.wIntroducerCodeIn01 != s2.wIntroducerCodeIn01
		*/		
	-----------------------------------------------------------------------------------
	-- (*) Find PeriodCodeIn not match with CompNo (PeriodCodeIn first 2 character not match with wCompNo)
		Select m.wAgentCode, 
			CONCAT(s.wCompNo, '_', REPLACE(s.wPeriodCodeIn, SUBSTRING(s.wPeriodCodeIn, 1, CHARINDEX('_', s.wPeriodCodeIn)), '')), s.* 
			From eSettleItemSetV2 s inner join mAgent m on m.wAgentCodeIn=s.wAgentCodeIn 
			--Where SUBSTRING(s.wPeriodCodeIn, 1, CHARINDEX('_', s.wPeriodCodeIn)) <> s.wCompNo
			Where SUBSTRING(s.wPeriodCodeIn, 1, CHARINDEX('_', s.wPeriodCodeIn)-1) <> s.wCompNo  --2020-07-09 Fix failed varchar to data type int
		/*
			Update s set wPeriodCodeIn=CAST(wCompNo as nvarchar(2)) +SUBSTRING(wPeriodCodeIn,3,10)
				From eSettleItemSet s Where LEFT(wPeriodCodeIn,2) <> CAST(wCompNo as nvarchar(2))
		*/
	-----------------------------------------------------------------------------------
	-- (*) check duplicate Setting at same period
		Select wCompNo, wType, wRollTypeCode,wAgentCodeIn, wLineGrp
				From eSettleItemSetV2 s 
				Where s.wEffectYearMth <= '201305' And (s.wExpireYearMth='' or s.wExpireYearMth>= '201305' )
			Group by wCompNo, wType, wRollTypeCode,wAgentCodeIn, wLineGrp having COUNT(*)>1
			Order by wCompNo, wType, wRollTypeCode,wAgentCodeIn, wLineGrp
	-----------------------------------------------------------------------------------
	-- Find Settleitemset which have different period setting (have xx record)
		/*
			Select * from eSettleItemSet Where CAST(wCompNo as nvarchar(2))+ wAgentCodeIn+wRollTypeCode+wType+wLineGrp In
				(Select CAST(wCompNo as nvarchar(2))+wAgentCodeIn+wRollTypeCode+wType+wLineGrp from eSettleItemSet 
				Where wExpireYearMth !='')
				Order by wLineGrp, wType, wAgentCodeIn, wCompNo, wRollTypeCode, wEffectYearMth	
		*/
	-----------------------------------------------------------------------------------
	-- (*) Check wAllLevelAgentCodeIn mismatch (wAllLevelAgentCodeIn Not Match with mAgentLevel)
		Select m.wStatus, m.wType, m.wAllLevelAgentCodeIn, s.wAllLevelAgentCodeIn, m.* from mAgent m 
			inner join
				(Select wAgentCodeIn, '|'+[1]+
					(CASE WHEN [2] is not null THEN '|'+[2] ELSE '' END)+
					(CASE WHEN [3] is not null THEN '|'+[3] ELSE '' END)+
					(CASE WHEN [4] is not null THEN '|'+[4] ELSE '' END)+
					(CASE WHEN [5] is not null THEN '|'+[5] ELSE '' END)+
					(CASE WHEN [6] is not null THEN '|'+[6] ELSE '' END)+
					(CASE WHEN [7] is not null THEN '|'+[7] ELSE '' END)+
					(CASE WHEN [8] is not null THEN '|'+[8] ELSE '' END)+
					(CASE WHEN [9] is not null THEN '|'+[9] ELSE '' END)+'|' as wAllLevelAgentCodeIn
					from (
							select wAgentCodeIn, wExpireYearMth, wLvlAgentCodeIn, wAgentLevel 
								From mAgentLevel where wExpireYearMth = ''
						) as p
					pivot (min(wLvlAgentCodeIn) for wAgentLevel in ([1], [2], [3], [4], [5], [6], [7], [8], [9])) as pLevel) as s
					on s.wAgentCodeIn=m.wAgentCodeIn
			Where m.wAllLevelAgentCodeIn <> s.wAllLevelAgentCodeIn
	-----------------------------------------------------------------------------------
	-- (#) Find SettleItemSet Which have same agent but not same level setting
		Select m.wAgentCode, s1.* from eSettleItemSetV2 s1
			inner join eSettleItemSetV2 s2 on s1.wAgentCodeIn = s2.wAgentCodeIn And s1.wLineGrp=s2.wLineGrp And s1.wRollTypeCode = s2.wRollTypeCode
			Left join mAgent m on m.wAgentCodeIn = s1.wAgentCodeIn
		Where 
			s1.wCompNo = 10 And s1.wRollTypeCode = 'C' And
			((s1.wAgentCodeIn01 <> s2.wAgentCodeIn01) or (s1.wAgentCodeIn02 <> s2.wAgentCodeIn02) or
			(s1.wAgentCodeIn03 <> s2.wAgentCodeIn03) or (s1.wAgentCodeIn04 <> s2.wAgentCodeIn04) or
			(s1.wAgentCodeIn05 <> s2.wAgentCodeIn05) or (s1.wAgentCodeIn06 <> s2.wAgentCodeIn06) or
			(s1.wAgentCodeIn07 <> s2.wAgentCodeIn07) or (s1.wAgentCodeIn08 <> s2.wAgentCodeIn08) or
			(s1.wAgentCodeIn09 <> s2.wAgentCodeIn09) or (s1.wAgentCodeIn10 <> s2.wAgentCodeIn10) or
			(s1.wIntroducerCodeIn01 <> s2.wIntroducerCodeIn01) or	
			 (s1.wIntroducerCodeIn02 <> s2.wIntroducerCodeIn02)) 
			 And (s1.wEffectYearMth <= '201305' And (s1.wExpireYearMth='' or s1.wExpireYearMth>= '201305'))
			 And (s2.wEffectYearMth <= '201305' And (s2.wExpireYearMth='' or s2.wExpireYearMth>= '201305'))
			 Order by s1.wAgentCodeIn
	-----------------------------------------------------------------------------------
	-- Find SettleItemSet Which have same agent but not same value at same copy group (Group P)
		Select m.wAgentCode, s1.wAgentCodeIn, s1.wRollTypeCode, s1.wLineGrp, s1.wUpdDt, s1.wStatus From eSettleItemSetV2 s1
			inner join eSettleItemSetV2 s2 on s1.wAgentCodeIn = s2.wAgentCodeIn And s1.wRollTypeCode=s2.wRollTypeCode 
					And s1.wLineGrp=s2.wLineGrp
			inner join mAgent m on m.wAgentCodeIn=s1.wAgentCodeIn
			Left join 
				(select wLineGrp from dbo.fnSettleExcludeLineGrp('', '201305', @pLocationGrp))
					as g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
		Where 
			g.wLineGrp is null
			And s1.wStatus='C' And s2.wStatus='C' And s1.wType='I' And s2.wType='I' 		
			And (s1.wEffectYearMth <= '201305' And (s1.wExpireYearMth='' or s1.wExpireYearMth>= '201305'))
			And (s2.wEffectYearMth <= '201305' And (s2.wExpireYearMth='' or s2.wExpireYearMth>= '201305'))
			And s1.wLineGrp='' And s2.wLineGrp=''
			And s1.wCompNo = 10 And s2.wCompNo In (50,90,21,23,16,19)
			--And s1.wCompNo = 60 And s2.wCompNo In (70,18,22)	
			And ((s1.wCompCommRate <> s2.wCompCommRate) Or (s1.wCompDrinkRate <> s2.wCompDrinkRate) Or
			(s1.wCommRate01 <> s2.wCommRate01) or (s1.wCommRate02 <> s2.wCommRate02) or
			(s1.wCommRate03 <> s2.wCommRate03) or (s1.wCommRate04 <> s2.wCommRate04) or
			(s1.wCommRate05 <> s2.wCommRate05) or (s1.wCommRate06 <> s2.wCommRate06) or
			(s1.wCommRate07 <> s2.wCommRate07) or (s1.wCommRate08 <> s2.wCommRate08) or 
			(s1.wCommRate09 <> s2.wCommRate09) or (s1.wCommRate10 <> s2.wCommRate10) or 
			(s1.wIntroCommRate01 <> s2.wIntroCommRate01) or
			(s1.wIntroCommRate02 <> s2.wIntroCommRate02) or
			(s1.wDrinkRate01 <> s2.wDrinkRate01) or (s1.wDrinkRate02 <> s2.wDrinkRate02) or
			(s1.wDrinkRate03 <> s2.wDrinkRate03) or (s1.wDrinkRate04 <> s2.wDrinkRate04) or
			(s1.wDrinkRate05 <> s2.wDrinkRate05) or (s1.wDrinkRate06 <> s2.wDrinkRate06) or
			(s1.wDrinkRate07 <> s2.wDrinkRate07) or (s1.wDrinkRate08 <> s2.wDrinkRate08) or
			(s1.wDrinkRate09 <> s2.wDrinkRate09) or (s1.wDrinkRate10 <> s2.wDrinkRate10) or
			(s1.wIntroDrinkRate01 <> s2.wIntroDrinkRate01) or
			(s1.wIntroDrinkRate02 <> s2.wIntroDrinkRate02))
			 Group by m.wAgentCode, s1.wAgentCodeIn, s1.wRollTypeCode, s1.wLineGrp, s1.wUpdDt, s1.wStatus
			 Order by m.wAgentCode, s1.wAgentCodeIn, s1.wRollTypeCode, s1.wLineGrp
		/*
			exec spzCopySettleItemSet 10, '', '7000029753', '201210', 'C', 'O', '', 'Y', 0
		*/
	-----------------------------------------------------------------------------------
	-- (*) Find Agent Code Which AgentCodeInXX is empty but have CommRate and Drink Rate (have 205 record [Status='C'])
		Select m.wAgentCode, c.wCName as wCompCName,
			(CASE WHEN (s.wAgentCodeIn01 ='' And (s.wCommRate01<>0 or s.wDrinkRate01<>0)) THEN '1;' ELSE '' END) +
			(CASE WHEN (s.wAgentCodeIn02 ='' And (s.wCommRate02<>0 or s.wDrinkRate02<>0)) THEN '2;' ELSE '' END) +
			(CASE WHEN (s.wAgentCodeIn03 ='' And (s.wCommRate03<>0 or s.wDrinkRate03<>0)) THEN '3;' ELSE '' END) +
			(CASE WHEN (s.wAgentCodeIn04 ='' And (s.wCommRate04<>0 or s.wDrinkRate04<>0)) THEN '4;' ELSE '' END) +
			(CASE WHEN (s.wAgentCodeIn05 ='' And (s.wCommRate05<>0 or s.wDrinkRate05<>0)) THEN '5;' ELSE '' END) +
			(CASE WHEN (s.wAgentCodeIn06 ='' And (s.wCommRate06<>0 or s.wDrinkRate06<>0)) THEN '6;' ELSE '' END) +
			(CASE WHEN (s.wAgentCodeIn07 ='' And (s.wCommRate07<>0 or s.wDrinkRate07<>0)) THEN '7;' ELSE '' END) +
			(CASE WHEN (s.wAgentCodeIn08 ='' And (s.wCommRate08<>0 or s.wDrinkRate08<>0)) THEN '8;' ELSE '' END) +
			(CASE WHEN (s.wAgentCodeIn09 ='' And (s.wCommRate09<>0 or s.wDrinkRate09<>0)) THEN '9;' ELSE '' END) +
			(CASE WHEN (s.wAgentCodeIn10 ='' And (s.wCommRate10<>0 or s.wDrinkRate10<>0)) THEN '10;' ELSE '' END),			
			s.* from eSettleItemSetV2 s 
			inner Join mAgent m on m.wAgentCodeIn=s.wAgentCodeIn 			
			Left Join mCompany c on c.wCompNo =s.wCompNo
		Where 
			((s.wAgentCodeIn01 ='' And (s.wCommRate01<>0 or s.wDrinkRate01<>0)) Or 
			(s.wAgentCodeIn02 ='' And (s.wCommRate02<>0 or s.wDrinkRate02<>0)) Or
			(s.wAgentCodeIn03 ='' And (s.wCommRate03<>0 or s.wDrinkRate03<>0)) Or
			(s.wAgentCodeIn04 ='' And (s.wCommRate04<>0 or s.wDrinkRate04<>0)) Or
			(s.wAgentCodeIn05 ='' And (s.wCommRate05<>0 or s.wDrinkRate05<>0)) Or
			(s.wAgentCodeIn06 ='' And (s.wCommRate06<>0 or s.wDrinkRate06<>0)) Or 
			(s.wAgentCodeIn07 ='' And (s.wCommRate07<>0 or s.wDrinkRate07<>0)) Or
			(s.wAgentCodeIn08 ='' And (s.wCommRate08<>0 or s.wDrinkRate08<>0)) Or
			(s.wAgentCodeIn09 ='' And (s.wCommRate09<>0 or s.wDrinkRate09<>0)) Or
			(s.wAgentCodeIn10 ='' And (s.wCommRate10<>0 or s.wDrinkRate10<>0))
			)
			And s.wType<>'D' And (s.wStatus ='O' Or (s.wStatus='C' And (s.wEffectYearMth>='201305' or s.wExpireYearMth='')))
		Order by m.wAgentCode
		/*
			Update s Set 
				-- CommRate -----------------------
				wCommRate02=(CASE WHEN @sAgentLevel02 is null THEN 0 ELSE wCommRate02 +
								(CASE WHEN @sAgentLevel03 is null THEN wCommRate03+wCommRate04+wCommRate05+wCommRate06+wCommRate07+wCommRate08+wCommRate09 ELSE 0 END) + 
								(CASE WHEN @sAgentLevel10 is null THEN wCommRate10 ELSE 0 END) END),
				wCommRate03=(CASE WHEN @sAgentLevel03 is null THEN 0 ELSE wCommRate03 +
								(CASE WHEN @sAgentLevel04 is null THEN wCommRate04+wCommRate05+wCommRate06+wCommRate07+wCommRate08+wCommRate09 ELSE 0 END) END), 
				wCommRate04=(CASE WHEN @sAgentLevel04 is null THEN 0 ELSE wCommRate04 +
								(CASE WHEN @sAgentLevel05 is null THEN wCommRate05+wCommRate06+wCommRate07+wCommRate08+wCommRate09 ELSE 0 END) END), 		
				wCommRate05=(CASE WHEN @sAgentLevel05 is null THEN 0 ELSE wCommRate05 +
								(CASE WHEN @sAgentLevel06 is null THEN wCommRate06+wCommRate07+wCommRate08+wCommRate09 ELSE 0 END) END), 
				wCommRate06=(CASE WHEN @sAgentLevel06 is null THEN 0 ELSE wCommRate06 +
								(CASE WHEN @sAgentLevel07 is null THEN wCommRate07+wCommRate08+wCommRate09 ELSE 0 END) END), 
				wCommRate07=(CASE WHEN @sAgentLevel07 is null THEN 0 ELSE wCommRate07 +
								(CASE WHEN @sAgentLevel08 is null THEN wCommRate08+wCommRate09 ELSE 0 END) END), 
				wCommRate08=(CASE WHEN @sAgentLevel08 is null THEN 0 ELSE wCommRate08 +
								(CASE WHEN @sAgentLevel09 is null THEN wCommRate09 ELSE 0 END) END), 
				wCommRate09=(CASE WHEN @sAgentLevel09 is null THEN 0 ELSE wCommRate09 END),
				wCommRate10=(CASE WHEN @sAgentLevel10 is null THEN 0 ELSE wCommRate10 END),
				-- DrinkRate ----------------------
				wDrinkRate02=(CASE WHEN @sAgentLevel02 is null THEN 0 ELSE wDrinkRate02 +
								(CASE WHEN @sAgentLevel03 is null THEN wDrinkRate03+wDrinkRate04+wDrinkRate05+wDrinkRate06+wDrinkRate07+wDrinkRate08+wDrinkRate09 ELSE 0 END) + 
								(CASE WHEN @sAgentLevel10 is null THEN wDrinkRate10 ELSE 0 END) END),
				wDrinkRate03=(CASE WHEN @sAgentLevel03 is null THEN 0 ELSE wDrinkRate03 +
								(CASE WHEN @sAgentLevel04 is null THEN wDrinkRate04+wDrinkRate05+wDrinkRate06+wDrinkRate07+wDrinkRate08+wDrinkRate09 ELSE 0 END) END), 
				wDrinkRate04=(CASE WHEN @sAgentLevel04 is null THEN 0 ELSE wDrinkRate04 +
								(CASE WHEN @sAgentLevel05 is null THEN wDrinkRate05+wDrinkRate06+wDrinkRate07+wDrinkRate08+wDrinkRate09 ELSE 0 END) END), 		
				wDrinkRate05=(CASE WHEN @sAgentLevel05 is null THEN 0 ELSE wDrinkRate05 +
								(CASE WHEN @sAgentLevel06 is null THEN wDrinkRate06+wDrinkRate07+wDrinkRate08+wDrinkRate09 ELSE 0 END) END), 
				wDrinkRate06=(CASE WHEN @sAgentLevel06 is null THEN 0 ELSE wDrinkRate06 +
								(CASE WHEN @sAgentLevel07 is null THEN wDrinkRate07+wDrinkRate08+wDrinkRate09 ELSE 0 END) END), 
				wDrinkRate07=(CASE WHEN @sAgentLevel07 is null THEN 0 ELSE wDrinkRate07 +
								(CASE WHEN @sAgentLevel08 is null THEN wDrinkRate08+wDrinkRate09 ELSE 0 END) END), 
				wDrinkRate08=(CASE WHEN @sAgentLevel08 is null THEN 0 ELSE wDrinkRate08 +
								(CASE WHEN @sAgentLevel09 is null THEN wDrinkRate09 ELSE 0 END) END), 
				wDrinkRate09=(CASE WHEN @sAgentLevel09 is null THEN 0 ELSE wDrinkRate09 END),
				wDrinkRate10=(CASE WHEN @sAgentLevel10 is null THEN 0 ELSE wDrinkRate10 END),
			From eSettleItemSet s
			Where 
				((s.wAgentCodeIn01 ='' And (s.wCommRate01<>0 or s.wDrinkRate01<>0)) Or 
				(s.wAgentCodeIn02 ='' And (s.wCommRate02<>0 or s.wDrinkRate02<>0)) Or
				(s.wAgentCodeIn03 ='' And (s.wCommRate03<>0 or s.wDrinkRate03<>0)) Or
				(s.wAgentCodeIn04 ='' And (s.wCommRate04<>0 or s.wDrinkRate04<>0)) Or
				(s.wAgentCodeIn05 ='' And (s.wCommRate05<>0 or s.wDrinkRate05<>0)) Or
				(s.wAgentCodeIn06 ='' And (s.wCommRate06<>0 or s.wDrinkRate06<>0)) Or 
				(s.wAgentCodeIn07 ='' And (s.wCommRate07<>0 or s.wDrinkRate07<>0)) Or
				(s.wAgentCodeIn08 ='' And (s.wCommRate08<>0 or s.wDrinkRate08<>0)) Or
				(s.wAgentCodeIn09 ='' And (s.wCommRate09<>0 or s.wDrinkRate09<>0)) Or
				(s.wAgentCodeIn10 ='' And (s.wCommRate10<>0 or s.wDrinkRate10<>0)) 
				)
				And s.wType<>'D' And s.wStatus='O'
		*/
	-----------------------------------------------------------------------------------
	-- (#) Find Agent Code Which have wAgentCodeInXX duplicate with other wAgentCodeInXX field at eSettleItemSet
		Select * from eSettleItemSetV2 s
			Where (wAgentCodeIn01 In (wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, 
					wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02))
			And wAgentCodeIn01 != '' And wEffectYearMth <= '201305' And (wExpireYearMth='' or wExpireYearMth>= '201305')
		Select * from eSettleItemSetV2 s
			Where (wAgentCodeIn02 In (wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10,
					wIntroducerCodeIn01, wIntroducerCodeIn02))
			And wAgentCodeIn02 != '' And wEffectYearMth <= '201305' And (wExpireYearMth='' or wExpireYearMth>= '201305')
		Select * from eSettleItemSetV2 s
			Where (wAgentCodeIn03 In (wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10,
					wIntroducerCodeIn01, wIntroducerCodeIn02))	
			And wAgentCodeIn03 != '' And wEffectYearMth <= '201305' And (wExpireYearMth='' or wExpireYearMth>= '201305')
		Select * from eSettleItemSetV2 s
			Where (wAgentCodeIn04 In (wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10,
					wIntroducerCodeIn01, wIntroducerCodeIn02))	
			And wAgentCodeIn04 != '' And wEffectYearMth <= '201305' And (wExpireYearMth='' or wExpireYearMth>= '201305')
		Select * from eSettleItemSetV2 s
			Where (wAgentCodeIn05 In (wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10,
					wIntroducerCodeIn01, wIntroducerCodeIn02))	
			And wAgentCodeIn05 != '' And wEffectYearMth <= '201305' And (wExpireYearMth='' or wExpireYearMth>= '201305')
		Select * from eSettleItemSetV2 s
			Where (wAgentCodeIn06 In (wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10,
					wIntroducerCodeIn01, wIntroducerCodeIn02))	
			And wAgentCodeIn06 != '' And wEffectYearMth <= '201305' And (wExpireYearMth='' or wExpireYearMth>= '201305')
		Select * from eSettleItemSetV2 s
			Where (wAgentCodeIn07 In (wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10,
					wIntroducerCodeIn01, wIntroducerCodeIn02))	
			And wAgentCodeIn07 != '' And wEffectYearMth <= '201305' And (wExpireYearMth='' or wExpireYearMth>= '201305')
		Select * from eSettleItemSetV2 s
			Where (wAgentCodeIn08 In (wAgentCodeIn09, wAgentCodeIn10,
					wIntroducerCodeIn01, wIntroducerCodeIn02))	
			And wAgentCodeIn08 != '' And wEffectYearMth <= '201305' And (wExpireYearMth='' or wExpireYearMth>= '201305')
		Select * from eSettleItemSetV2 s
			Where (wAgentCodeIn09 In (wAgentCodeIn10,
					wIntroducerCodeIn01, wIntroducerCodeIn02))	
			And wAgentCodeIn09 != '' And wEffectYearMth <= '201305' And (wExpireYearMth='' or wExpireYearMth>= '201305')
		Select * from eSettleItemSetV2 s
			Where (wAgentCodeIn10 In (wIntroducerCodeIn01, wIntroducerCodeIn02))	
			And wAgentCodeIn10 != '' And wEffectYearMth <= '201305' And (wExpireYearMth='' or wExpireYearMth>= '201305')
		Select * from eSettleItemSetV2 s
			Where (wIntroducerCodeIn01 In (wIntroducerCodeIn02))	
			And wIntroducerCodeIn01 != '' And wEffectYearMth <= '201305' And (wExpireYearMth='' or wExpireYearMth>= '201305')	
	-----------------------------------------------------------------------------------
	-- (*) wEffectYearMth > wExpireYearMTh (wcf call same record to save 2 times)
		Select m.wAgentCode, s.wCompNo, wPeriodCodeIn, s.RowID, s.wType, s.wAgentCodeIn, wRollTypeCode, s.wStatus, wEffectYearMth, wExpireYearMth ,
			wCommRate01,wCommRate02,wCommRate03,wCommRate04,wCommRate05,wCommRate06,wCommRate07,wCommRate08,wCommRate09,wCommRate10,
			wDrinkRate01,wDrinkRate02,wDrinkRate03,wDrinkRate04,wDrinkRate05,wDrinkRate06,wDrinkRate07,wDrinkRate08,wDrinkRate09,wDrinkRate10
			from eSettleItemSetV2 s inner join mAgent  m on m.wAgentCodeIn=s.wAgentCodeIn 
			Where wEffectYearMth > wExpireYearMth And wExpireYearMth !=''
		Union all
		Select m.wAgentCode, s.wCompNo, wPeriodCodeIn, s.RowID, s.wType, s.wAgentCodeIn, wRollTypeCode, s.wStatus, wEffectYearMth, wExpireYearMth ,
			wCommRate01,wCommRate02,wCommRate03,wCommRate04,wCommRate05,wCommRate06,wCommRate07,wCommRate08,wCommRate09,wCommRate10,
			wDrinkRate01,wDrinkRate02,wDrinkRate03,wDrinkRate04,wDrinkRate05,wDrinkRate06,wDrinkRate07,wDrinkRate08,wDrinkRate09,wDrinkRate10
			from eSettleItemSetV2 s  inner join mAgent  m on m.wAgentCodeIn=s.wAgentCodeIn Where 
			s.wPeriodCodeIn+s.wAgentCodeIn+s.wEffectYearMth+s.wRollTypeCode In
			(Select wPeriodCodeIn+wAgentCodeIn+wEffectYearMth+wRollTypeCode 
				from eSettleItemSetV2 Where wEffectYearMth > wExpireYearMth And wExpireYearMth !='')
			And wExpireYearMth=''
		Order by wAgentCodeIn, wEffectYearMth, wExpireYearMth desc, wCompNo
		/*
			Select * from eSettleItemSet Where wEffectYearMth > wExpireYearMth And wExpireYearMth !=''
			Delete from eSettleITemSet Where wEffectYearMth > wExpireYearMth And wExpireYearMth !=''
		*/
	-----------------------------------------------------------------------------------------
	-- (*) Check agent missing SettleItemSet record (have v line record)
		;With TmpAgentComp as (
			Select wAgentCodeIn, wAgentCode, c.wCompNo from mAgent m 
			Cross Join mCompany c
			Where m.wType ='AGENT' And m.wStatus ='A' And wAgentLevel>2 And Right(wAgentCode,1) between '0' and '9'
				And Left(wAgentCode,1) between 'a' and 'z'
				And c.wStatus='A'
			)
		Select p.wCName, * from TmpAgentComp c
			Left Join eSettleItemSetV2 s on s.wAgentCodeIn=c.wAgentCodeIn And s.wCompNo=c.wCompNo
			Left join mCompany p on p.wCompNo=c.wCompNo
			Where s.RowID is null and p.wCompno <>95
			Order by c.wAgentCodeIn, c.wCompNo
	-----------------------------------------------------------------------------------------
	--- Check the agent which upper level is not match with the real level (上線Level 同原本有差別)
		--- eg. AP66 -> AP1 -> AP, but AP169 -> AP66 -> AP (not match)
		Select a.wAgentCode, a.wLvlAgentCode, a.wLvlAgentCode_Up, a.wAgentCodeIn, a.wAgentCodeIn_UP, b.wLvlAgentCode_Up,b.wAgentCodeIn_UP 
		From
		(Select m.wAgentCode, m1.wAgentCode as wLvlAgentCode, m2.wAgentCode as wLvlAgentCode_Up, a.wAgentCodeIn,
			a.wLvlAgentCodeIn as wLvlAgentCodeIn, a1.wLvlAgentCodeIn as wAgentCodeIn_UP from mAgentLevel a
			inner join mAgentLevel a1 on a1.wExpireYearMth='' And a1.wAgentCodeIn=a.wAgentCodeIn And a1.wAgentLevel=a.wAgentLevel-1
			inner join mAgent m on m.wAgentCodeIn=a.wAgentCodeIn
			inner join mAgent m1 on m1.wAgentCodeIn=a.wLvlAgentCodeIn
			inner join mAgent m2 on m2.wAgentCodeIn=a1.wLvlAgentCodeIn
			Where a.wAgentLevel >1 And a.wExpireYearMth='' And a.wAgentCodeIn<>a.wLvlAgentCodeIn And m.wStatus='A'
			--And a1.wAgentCodeIn = '1600030151'
		) as a
		inner Join 
		(Select m1.wAgentCode as wLvlAgentCode, m2.wAgentCode as wLvlAgentCode_Up, 
			a.wLvlAgentCodeIn as wAgentCodeIn, a1.wLvlAgentCodeIn as wAgentCodeIn_UP from mAgentLevel a
			inner join mAgentLevel a1 on a1.wExpireYearMth='' And a1.wAgentCodeIn=a.wAgentCodeIn And a1.wAgentLevel=a.wAgentLevel-1
			inner join mAgent m on m.wAgentCodeIn=a.wAgentCodeIn
			inner join mAgent m1 on m1.wAgentCodeIn=a.wLvlAgentCodeIn
			inner join mAgent m2 on m2.wAgentCodeIn=a1.wLvlAgentCodeIn
			Where a.wAgentLevel >1 And a.wExpireYearMth='' And a.wAgentCodeIn<>a.wLvlAgentCodeIn And m.wStatus='A'
			--And a1.wAgentCodeIn = '1600030151'
			Group by m1.wAgentCode, m2.wAgentCode, a.wLvlAgentCodeIn, a1.wLvlAgentCodeIn
		) as b on a.wLvlAgentCode=b.wLvlAgentCode
		Where a.wLvlAgentCode_Up<>b.wLvlAgentCode_Up
		Order by a.wAgentCode, a.wLvlAgentCode, a.wLvlAgentCode_Up, a.wAgentCodeIn, a.wAgentCodeIn_UP  
	-----------------------------------------------------------------------------------------
	-- check the settlement Level (max Level not equal to previous level +1)
		Select m.wAgentCode, s.*, s1.wCurrentLevel, s1.wNextLevel from eSettleItemSetLevel s 
		inner join
			(Select wAgentCodeIn, wEffectYearMth, wExpireYearMth, MAX(wAgentLevel) as wCurrentLevel, MAX(wAgentLevel)+1 as wNextLevel 
			 from eSettleItemSetLevel Where wAgentCodeIn!=wLvlAgentCodeIn And wAgentLevel !=99
			 Group by wAgentCodeIn, wEffectYearMth, wExpireYearMth) s1 
			 on s1.wAgentCodeIn = s.wAgentCodeIn and s1.wEffectYearMth=s.wEffectYearMth and s1.wExpireYearMth=s.wExpireYearMth
		inner join mAgent m on m.wAgentCodeIn = s.wAgentCodeIn
		Where s.wAgentCodeIn=s.wLvlAgentCodeIn And s.wAgentLevel <>s1.wNextLevel And s.wAgentLevel Not In (99,3)
		Order by s.wAgentCodeIn, s.wEffectYearMth
	-----------------------------------------------------------------------------------------
	-- (*) Check the settlement level have duplicate record
		Select m.wAgentCode, m.wAgentCode_Old, v.* from eSettleItemSetLevel v
			inner Join 
			(select wAgentCodeIn, wLvlAgentCodeIn, COUNT(*) as wcount from eSettleItemSetLevel  Where wExpireYearMth='' 
				group by wAgentCodeIn, wLvlAgentCodeIn, wAgentLEvel having COUNT(*)>1) as v2
			on v2.wAgentCodeIn =v.wAgentCodeIn and v2.wLvlAgentCodeIn=v.wLvlAgentCodeIn
			inner join mAgent m on m.wAgentCodeIn=v.wAgentCodeIn
			Where v.wExpireYearMth='' and v.wAgentCodeIn Not In ('1000028089')
			Order by v.wAgentCodeIn, v.wEffectYearMth, v.wAgentLevel
		/*
			Delete from eSettleItemSetLevel Where Rowid =2100020951
			Update eSettleItemsetLevel Set wExpireYearMth='201304' Where wAgentCodeIn='2800020189' And wEffectYearMth='201304'
		*/
	-----------------------------------------------------------------------------------------
	-- Check eSettleItemSet - wagentLevel07<>eSettleItemSetLevel
		select s.*, sv.wAgentLevel from eSettleItemSetV2 s
			--inner join eAgentLevel v on v.wAgentCodeIn=s.wAgentCodeIn And v.wLvlAgentCodeIn=s.wAgentCodeIn
			--		And (v.wEffectYearMth <= s.wEffectYearMth And (v.wExpireYearMth = '' Or v.wExpireYearMth >= s.wEffectYearMth))
			inner join eSettleItemSetLevel sv on sv.wAgentCodeIn=s.wAgentCodeIn And sv.wLvlAgentCodeIn=s.wAgentCodeIn
					And (sv.wEffectYearMth <= s.wEffectYearMth And (sv.wExpireYearMth = '' Or sv.wExpireYearMth >= s.wEffectYearMth))
		  where s.wType ='I'
				--And (s.wAgentCodeIn01= s.wAgentCodeIn and s.wAgentLevel07 != sv.wAgentLevel)
				--And (s.wAgentCodeIn07= s.wAgentCodeIn and s.wAgentLevel07 != sv.wAgentLevel)
				--And (s.wAgentCodeIn07= s.wAgentCodeIn and s.wAgentLevel07 != sv.wAgentLevel)
				--And (s.wAgentCodeIn07= s.wAgentCodeIn and s.wAgentLevel07 != sv.wAgentLevel)
				--And (s.wAgentCodeIn07= s.wAgentCodeIn and s.wAgentLevel07 != sv.wAgentLevel)
				--And (s.wAgentCodeIn07= s.wAgentCodeIn and s.wAgentLevel07 != sv.wAgentLevel)
				And (s.wAgentCodeIn07= s.wAgentCodeIn and s.wAgentLevel07 != sv.wAgentLevel)
	-----------------------------------------------------------------------------------------
	--- Check Agent Code Which have not Agent Level, Settle Level, Settle Setting (have 1 record)
		Select m.wAgentCode, m.wAgentCodeIn, m.wCreateDate, m.wStatus, a.wAgentLevelCount, b.wSettleItemSetLevelCount, 
			c.wSettleItemSetCount
		From mAgent m
		Left Join 
			(Select wAgentCodeIn, COUNT(*) as wAgentLevelCount from mAgentLevel 
				Where wEffectYearMth <= '201305' And (wExpireYearMth='' or wExpireYearMth>= '201305') 
				Group by wAgentCodeIn) as a on a.wAgentCodeIn=m.wAgentCodeIn
		Left Join 
			(Select wAgentCodeIn, COUNT(*) as wSettleItemSetLevelCount from eSettleItemSetLevel 
				Where wEffectYearMth <= '201305' And (wExpireYearMth='' or wExpireYearMth>= '201305') 
				Group by wAgentCodeIn) as b on b.wAgentCodeIn=m.wAgentCodeIn
		Left Join 
			(Select wAgentCodeIn, COUNT(*) as wSettleItemSetCount from eSettleItemSetV2 
				Where wEffectYearMth <= '201305' And (wExpireYearMth='' or wExpireYearMth>= '201305') 
				Group by wAgentCodeIn) as c on c.wAgentCodeIn=m.wAgentCodeIn
		Where m.wType='AGENT' 
			And LEFT(wagentCode,1)!=N'舊'
			And RIGHT(wagentCode,1) not between 'a' and 'z'
			And Left(wagentCode,1) between 'a' and 'z'
			And m.wAgentLevel>2
			And m.wStatus='A' --And wCreateDate <='05/31/2013'
			And (a.wAgentCodeIn is null or b.wAgentCodeIn is null or c.wAgentCodeIn is null)
		Order by wAgentCode
	-----------------------------------------------------------------------------------------
	-- Check the below Level Min Effect Period > upper Level (have 12 record, difficult to correct, abort)
		declare @sLevel int = 4
		select t2.* , t1.*
			From
				(select v.wAgentCodeIn, v.wLvlAgentCodeIn, m.wAgentCode, m1.wAgentCode as wUpperAgent, MIN(wEffectYearMth) as wMinEffectYearMth from mAgentLevel v 
					inner join mAgent m on m.wAgentCodeIn=v.wAgentCodeIn 
					inner join mAgent m1 on m1.wAgentCodeIn=v.wLvlAgentCodeIn 
				 Where v.wAgentCodeIn!=v.wLvlAgentCodeIn and v.wAgentLevel =@sLevel
				 Group  by v.wAgentCodeIn, v.wLvlAgentCodeIn, m.wAgentCode, m1.wAgentCode) t1 
			Left Join		  
				(select v.wAgentCodeIn, m.wAgentCode, MIN(wEffectYearMth) as wMinEffectYearMth from mAgentLevel v inner join mAgent m on m.wAgentCodeIn=v.wAgentCodeIn 
				 Where v.wAgentCodeIn=v.wLvlAgentCodeIn and v.wAgentLevel =@sLevel
				 Group  by v.wAgentCodeIn, m.wAgentCode) t2
				on t2.wAgentCodeIn = t1.wLvlAgentCodeIn
			Where t2.wMinEffectYearMth is null or t1.wMinEffectYearMth < t2.wMinEffectYearMth
	-----------------------------------------------------------------------------------------
	-- Check settle Item Level but not exist at Agent Level (22 rec) (no use)
		--Select sv.*	,m.wAgentCode, wCName			
		--	From
		--	(Select v.* From eSettleItemSetLevel v Left Join mAgent m on m.wAgentCodeIn = v.wAgentCodeIn
		--		Where v.wEffectYearMth <= '201207' And (v.wExpireYearMth='' or v.wExpireYearMth>= '201207')
		--		And LEFT(wAgentCode,1) between 'a' and 'z' 
		--		And v.wType Not In ('INTRO1','INTRO2')) as sv
		--	Left Join
		--	(Select v.* From mAgentLevel v inner join mAgent m on m.wAgentCodeIn = v.wAgentCodeIn
		--		Where (wEffectYearMth <= '201207' And (wExpireYearMth='' or wExpireYearMth>= '201207'))
		--		And v.wType Not In ('INTRO1','INTRO2')
		--		And v.wAgentCodeIn In ((Select wAgentCodeIn from mAgent Where 
		--			LEFT(wAgentCode,1) between 'a' and 'z'))
		--		) as v
		--	on v.wAgentCodeIn = sv.wAgentCodeIn And v.wLvlAgentCodeIn = sv.wLvlAgentCodeIn	
		--	Left Join mAgent m on m.wAgentCodeIn=sv.wAgentCodeIn
		--	Where v.RowID is null 
		--		And sv.wAgentCodeIn Not In(
		--			'1000018475','1000018784','1500018722','1600018381','1600018461','1600018761','2100010477',
		--			'2100010497','2100010499','2100018435','2100018450','2100018516','2100018524','2100018547',
		--			'2100018604','2100018648','2100018779','2100018858','2100018877','2100018886','2100029568',
		--			'2100029611','2100029749','4000018416','5000010491','5000018415','5000029544','5000029546','7000018697')
		--	Order by m.wAgentCode
	-----------------------------------------------------------------------------------------	
	-- Check Agent Level exist but not exist at settle Item Level
		Select v.*, m.wAgentCode, wCName		
			From
			(Select (CASE WHEN v.wAgentCodeIn=v.wLvlAgentCodeIn THEN 88 ELSE v.wAgentLevel END) as wLevelKey,v.* 
					From mAgentLevel v --inner join mAgent m on m.wAgentCodeIn = v.wAgentCodeIn
				Where (wEffectYearMth <= '201305' And (wExpireYearMth='' or wExpireYearMth>= '201305'))
				And v.wAgentCodeIn In ((Select wAgentCodeIn from mAgent Where wType ='AGENT' And 
					RIGHT(wagentCode,1) not between 'a' and 'z' And LEFT(wAgentCode,1) between 'a' and 'z'))
				And v.wType Not In ('INTRO1','INTRO2')) as v
			Left Join
			(Select (CASE WHEN v.wAgentCodeIn=v.wLvlAgentCodeIn THEN 88 ELSE v.wAgentLevel END) as wLevelKey, v.* 
				From eSettleItemSetLevel v --Left Join mAgent m on m.wAgentCodeIn = v.wAgentCodeIn
				Where (wEffectYearMth <= '201305' And (wExpireYearMth='' or wExpireYearMth>= '201305'))
				And v.wType Not In ('INTRO1','INTRO2')) as sv	
			on v.wLevelKey=sv.wLevelKey And v.wAgentCodeIn = sv.wAgentCodeIn And v.wLvlAgentCodeIn = sv.wLvlAgentCodeIn	 
			Left Join mAgent m on m.wAgentCodeIn=v.wAgentCodeIn
			Where sv.RowID is null And m.wStatus='A'
			And v.RowID Not In (1001272097,1001274333)
			Order by m.wAgentCode		
		/*
			Select wStatus, * from mAgent Where wagentCode In (Select wagentCode From mAgent where wtype='AGENT'
				Group by wAgentCode having count(*)>1) and wAgentCode Not In('Q1119','ZZ9516')
			//
			declare @sAgentCodeIn varchar(14)
			SET @sAgentCodeIn = '4000029580'
			select al.*, m.wAgentCode from mAgentLevel al inner join mAgent m on m.wAgentCodeIn=al.wLvlAgentCodeIn 
				Where al.wAgentCodeIn =@sAgentCodeIn order by al.wAgentLevel
			select * from eSettleItemSetLevel sl inner join mAgent m on m.wAgentCodeIn=sl.wLvlAgentCodeIn 
				Where sl.wAgentCodeIn =@sAgentCodeIn order by sl.wAgentLevel
			select * from eSettleItemSet Where wAgentCodeIn =@sAgentCodeIn order by wRollTypeCode, wCompNo, wEffectYearMth			
			exec spzAgentRecExist '', @sAgentCodeIn, 0
			-- exec spzCreateSettleItemSet 0, 0, '201305', '1000000000', '', 'I', 'Y', 'N', ''	
			-- exec spzCreateSettleItemSetLevel 10, '9000028691', 'N', 0
		*/	 
		/*
			declare @sAgentCodeIn varchar(14)
			SET @sAgentCodeIn = '5000029606'
			Delete from mAgent Where wAgentCodeIn =@sAgentCodeIn
			Delete from mAgentLevel Where wAgentCodeIn =@sAgentCodeIn
			Delete from eSettleItemSet Where wAgentCodeIn =@sAgentCodeIn
			Delete from eSettleItemSetLevel Where wAgentCodeIn =@sAgentCodeIn
		*/
END




GO
