SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [util].[spzAssignDefSettleItemSet]
(
	-- exec spzAssignDefSettleItemSet 10, 'XX', '', '201209', '', 'Y'
	@pCompNo int,							-- Comp No
	@pUpperAgentCode nvarchar(20),			-- Upper Agent Code
	@pAgentCode nvarchar(20),				-- 個別戶口
	@pYearMth varchar(6),					-- 201208
	@pLineGrp nvarchar(10),
	@pPreview varchar(1)
)
AS
BEGIN
	SET NOCOUNT ON 
	CREATE TABLE #sShareList
    (
		wAgentCode nvarchar(20),
		wAgentCodeIn varchar(14),
		wAgentLevel int
    );
	CREATE TABLE  #sAgentList
    (
		wAgentCode nvarchar(20),
        wAgentCodeIn varchar(14),
        wAgentLevel int
    );    
    --------------------------------------------------------------------------------------------
    Declare @sCurDateTime datetime
    Declare @sSysUser bigint
    Set @sCurDateTime = GETDATE();
    Set @sSysUser = 1000000000;
    --------------------------------------------------------------------------------------------
    Insert into #sShareList
		Select m.wAgentCode, m.wAgentCodeIn, m.wAgentLevel From mAgent m 
			inner join mAgentLevel l on l.wAgentCodeIn = m.wAgentCodeIn
			Where m.wType = 'AGENT' And m.wAgentLevel=3
				And m.wStatus='A' And l.wLvlAgentCodeIn In 
					(Select wAgentCodeIn From mAgent Where wType='AGENT' And wAgentCode=@pUpperAgentCode)
				And (@pAgentCode ='' Or m.wAgentCode = @pAgentCode)
	---
    Insert into #sAgentList
		Select m.wAgentCode, m.wAgentCodeIn, m.wAgentLevel From mAgent m 
			inner join mAgentLevel l on l.wAgentCodeIn = m.wAgentCodeIn
			Where m.wType = 'AGENT' And m.wAgentLevel>3
				And m.wStatus='A' And l.wLvlAgentCodeIn In 
					(Select wAgentCodeIn From mAgent Where wType='AGENT' And wAgentCode=@pUpperAgentCode)
				And (@pAgentCode ='' Or m.wAgentCode = @pAgentCode)
--Select @pUpperAgentCode, * from #sShareList
--Select @pUpperAgentCode, * from #sAgentList
    --------------------------------------------------------------------------------------------    
	--- Update Default to Share List
	IF (@pPreview = 'Y')
	BEGIN
		Select v.wAgentCode, v.wAgentLevel, s.wCompNo, s.wRollTypeCode, 
			   d.wCompCommRate, d.wCompDrinkRate, 
			   d.wCommRate01, d.wDrinkRate01, d.wCommRate02, d.wDrinkRate02, s.* 
			From eSettleItemSet s 
			inner join #sShareList v on v.wAgentCodeIn = s.wAgentCodeIn
			inner join mCompany c on c.wCompNo=s.wCompNo
			inner Join 
				(Select v.wCompNo, v.wRollTypeCode,
					v.wCompCommRate as wCompCommRate, v.wCompDrinkRate as wCompDrinkRate,
					v.wCommRate01 as wCommRate01, v.wDrinkRate01 as wDrinkRate01,
					(v.wCommRate02+v.wCommRate03+ v.wCommRate04+ v.wCommRate05+ v.wCommRate06+ v.wCommRate07
						+ v.wCommRate08+ v.wCommRate09+ v.wCommRate10) as wCommRate02, 
					(v.wDrinkRate02+v.wDrinkRate03+ v.wDrinkRate04+ v.wDrinkRate05+ v.wDrinkRate06+ v.wDrinkRate07
						+ v.wDrinkRate08+ v.wDrinkRate09+ v.wDrinkRate10) as wDrinkRate02
				 From eSettleItemSet v 
				 Where v.wType ='D' And v.wLineGrp=@pLineGrp
					 And v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth)
				) as d on d.wCompNo = s.wCompNo And d.wRollTypeCode = s.wRollTypeCode
			Where s.wEffectYearMth <= @pYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @pYearMth)
				And s.wType = 'I' And s.wStatus = 'O' --And s.wLineGrp=@pLineGrp
				And c.wStatus ='A'
			Order by v.wAgentCode, s.wCompNo, s.wRollTypeCode
		------
		Select v.wAgentCode, v.wAgentLevel, s.wCompNo, s.wRollTypeCode, 
			   d.wCompCommRate, d.wCompDrinkRate, 
			   d.wCommRate01, d.wDrinkRate01, 
			   d.wCommRate02, d.wCommRate03, d.wCommRate04, d.wCommRate05, d.wCommRate06, d.wCommRate07, 
			   d.wCommRate08, d.wCommRate09, d.wCommRate10,  
			   d.wDrinkRate02, d.wDrinkRate03, d.wDrinkRate04, d.wDrinkRate05, d.wDrinkRate06, d.wDrinkRate07, 
			   d.wDrinkRate08, d.wDrinkRate09, d.wDrinkRate10, 
			   s.* 
			From eSettleItemSet s
			inner join #sAgentList v on v.wAgentCodeIn = s.wAgentCodeIn
			inner join mCompany c on c.wCompNo=s.wCompNo
			inner Join 
				(Select v.wCompNo, v.wRollTypeCode, 
					v.wCompCommRate as wCompCommRate, v.wCompDrinkRate as wCompDrinkRate,
					v.wCommRate01 as wCommRate01, v.wDrinkRate01 as wDrinkRate01,
					v.wCommRate02, v.wCommRate03, v.wCommRate04, v.wCommRate05, v.wCommRate06, v.wCommRate07, 
					v.wCommRate08, v.wCommRate09, v.wCommRate10, 
					v.wDrinkRate02, v.wDrinkRate03, v.wDrinkRate04, v.wDrinkRate05, v.wDrinkRate06, v.wDrinkRate07,
					v.wDrinkRate08, v.wDrinkRate09, v.wDrinkRate10 
				 From eSettleItemSet v 
				 Where v.wType ='D' And v.wLineGrp=@pLineGrp
					 And v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth)
				) as d on d.wCompNo = s.wCompNo And d.wRollTypeCode = s.wRollTypeCode		
			Where s.wEffectYearMth <= @pYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @pYearMth)
				And s.wType = 'I' And s.wStatus = 'O' --And s.wLineGrp=@pLineGrp	
				And c.wStatus ='A'	
			Order by v.wAgentCode, s.wCompNo, s.wRollTypeCode
	END
	ELSE IF (@pPreview = 'N')
	BEGIN		
		Update s Set wCompCommRate=d.wCompCommRate, wCompDrinkRate=d.wCompDrinkRate,
				wCommRate01=d.wCommRate01, wDrinkRate01=d.wDrinkRate01,
				wCommRate02=d.wCommRate02, wDrinkRate03=d.wDrinkRate02, wStatus='C',
				wUpdBy = @sSysUser, wUpdDt=@sCurDateTime
			From eSettleItemSet s 
			inner join #sShareList v on v.wAgentCodeIn = s.wAgentCodeIn
			inner join mCompany c on c.wCompNo=s.wCompNo
			inner Join 
				(Select v.wCompNo, v.wRollTypeCode,
					v.wCompCommRate as wCompCommRate, v.wCompDrinkRate as wCompDrinkRate,
					v.wCommRate01 as wCommRate01, v.wDrinkRate01 as wDrinkRate01,
					(v.wCommRate02+ v.wCommRate03+ v.wCommRate04+ v.wCommRate05+ v.wCommRate06+ v.wCommRate07
						+ v.wCommRate08+ v.wCommRate09+ v.wCommRate10) as wCommRate02, 
					(v.wDrinkRate02+ v.wDrinkRate03+ v.wDrinkRate04+ v.wDrinkRate05+ v.wDrinkRate06+ v.wDrinkRate07
						+ v.wDrinkRate08+ v.wDrinkRate09+ v.wDrinkRate10) as wDrinkRate02
				 From eSettleItemSet v 
				 Where v.wType ='D' And v.wLineGrp=@pLineGrp
					 And v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth)
				) as d on d.wCompNo = s.wCompNo And d.wRollTypeCode = s.wRollTypeCode
			Where s.wEffectYearMth <= @pYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @pYearMth)
				And s.wType = 'I' And s.wStatus = 'O' --And s.wLineGrp=@pLineGrp
				And c.wStatus ='A'
		------
		Update s Set wCompCommRate=d.wCompCommRate, wCompDrinkRate=d.wCompDrinkRate,
				wCommRate01=d.wCommRate01, wDrinkRate01=d.wDrinkRate01,
				wCommRate02=d.wCommRate02, wDrinkRate02=d.wDrinkRate02,
				wCommRate03=d.wCommRate03, wCommRate04=d.wCommRate04, wCommRate05=d.wCommRate05, 
				wCommRate06=d.wCommRate06, wCommRate07=d.wCommRate07, 
				wCommRate08=d.wCommRate08, wCommRate09=d.wCommRate09, 
				wCommRate10=d.wCommRate10, 
				wDrinkRate03=d.wDrinkRate03, wDrinkRate04=d.wDrinkRate04, wDrinkRate05=d.wDrinkRate05, 
				wDrinkRate06=d.wDrinkRate06, wDrinkRate07=d.wDrinkRate07, 
				wDrinkRate08=d.wDrinkRate08, wDrinkRate09=d.wDrinkRate09, 
				wDrinkRate10=d.wDrinkRate10, 
				wStatus='C', wUpdBy = @sSysUser, wUpdDt=@sCurDateTime
			From eSettleItemSet s
			inner join #sAgentList v on v.wAgentCodeIn = s.wAgentCodeIn
			inner join mCompany c on c.wCompNo=s.wCompNo
			inner Join 
				(Select v.wCompNo, v.wRollTypeCode, 
					v.wCompCommRate as wCompCommRate, v.wCompDrinkRate as wCompDrinkRate,
					v.wCommRate01 as wCommRate01, v.wDrinkRate01 as wDrinkRate01,
					v.wCommRate02, v.wCommRate03, v.wCommRate04, v.wCommRate05, v.wCommRate06, v.wCommRate07, 
					v.wCommRate08, v.wCommRate09, v.wCommRate10, 
					v.wDrinkRate02, v.wDrinkRate03, v.wDrinkRate04, v.wDrinkRate05, v.wDrinkRate06, v.wDrinkRate07,
					v.wDrinkRate08, v.wDrinkRate09, v.wDrinkRate10
				 From eSettleItemSet v 
				 Where v.wType ='D' And v.wLineGrp=@pLineGrp
					 And v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth)
				) as d on d.wCompNo = s.wCompNo And d.wRollTypeCode = s.wRollTypeCode		
			Where s.wEffectYearMth <= @pYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @pYearMth)
				And s.wType = 'I' And s.wStatus = 'O' --And s.wLineGrp=@pLineGrp
				And c.wStatus ='A'
	END
	RETURN
	
	IF OBJECT_ID('tempdb..#sShareList') IS NOT NULL
		DROP TABLE #sShareList
	IF OBJECT_ID('tempdb..#sAgentlist') IS NOT NULL
		DROP TABLE #sAgentlist

END




GO
