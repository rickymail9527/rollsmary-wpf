SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [util].[spzAssignDefSettleItemSet]
(
	-- exec spzAssignDefSettleItemSet 10, 'XX', '', '201209', '', 'Y'
	--2020-07-27, OP#29498, eSettleItemSet 改為用 eSettleItemSetV2,vwSettleItemSet 改 vwSettleItemSetV2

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

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchSettleItemSet VARCHAR(1);

		SET @sTable = 'eSettleItemSetV2';
		SET @sDateTime = @pYearMth + '01';
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchSettleItemSet OUTPUT;	--varchar(1)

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
		Select m.wAgentCode, m.wAgentCodeIn, m.wAgentLevel From dbo.mAgent m 
			inner join dbo.mAgentLevel l on l.wAgentCodeIn = m.wAgentCodeIn
			Where m.wType = 'AGENT' And m.wAgentLevel=3
				And m.wStatus='A' And l.wLvlAgentCodeIn In 
					(Select wAgentCodeIn From dbo.mAgent Where wType='AGENT' And wAgentCode=@pUpperAgentCode)
				And (@pAgentCode ='' Or m.wAgentCode = @pAgentCode)
	---
    Insert into #sAgentList
		Select m.wAgentCode, m.wAgentCodeIn, m.wAgentLevel From dbo.mAgent m 
			inner join dbo.mAgentLevel l on l.wAgentCodeIn = m.wAgentCodeIn
			Where m.wType = 'AGENT' And m.wAgentLevel>3
				And m.wStatus='A' And l.wLvlAgentCodeIn In 
					(Select wAgentCodeIn From dbo.mAgent Where wType='AGENT' And wAgentCode=@pUpperAgentCode)
				And (@pAgentCode ='' Or m.wAgentCode = @pAgentCode)
--Select @pUpperAgentCode, * from #sShareList
--Select @pUpperAgentCode, * from #sAgentList
    --------------------------------------------------------------------------------------------    
	--- Update Default to Share List
	IF (@pPreview = 'Y')
	BEGIN
		WITH cteAllSettleItemSet AS (
			 SELECT esis.wCompNo, esis.wRollTypeCode, esis.wAgentCodeIn, esis.wCompCommRate, esis.wCompDrinkRate, esis.wCommRate01, esis.wDrinkRate01, esis.wCommRate02,
			 esis.wCommRate03, esis.wCommRate04, esis.wCommRate05, esis.wCommRate06, esis.wCommRate07, esis.wCommRate08, esis.wCommRate09, esis.wCommRate10, esis.wDrinkRate02,
			 esis.wDrinkRate03, esis.wDrinkRate04, esis.wDrinkRate05, esis.wDrinkRate06, esis.wDrinkRate07, esis.wDrinkRate08, esis.wDrinkRate09, esis.wDrinkRate10,
			 esis.wType, esis.wLineGrp, esis.wEffectYearMth, esis.wExpireYearMth, esis.wStatus FROM dbo.eSettleItemSetV2 AS esis
			 UNION ALL
			 SELECT vsis.wCompNo, vsis.wRollTypeCode, vsis.wAgentCodeIn, vsis.wCompCommRate, vsis.wCompDrinkRate, vsis.wCommRate01, vsis.wDrinkRate01, vsis.wCommRate02,
			 vsis.wCommRate03, vsis.wCommRate04, vsis.wCommRate05, vsis.wCommRate06, vsis.wCommRate07, vsis.wCommRate08, vsis.wCommRate09, vsis.wCommRate10, vsis.wDrinkRate02,
			 vsis.wDrinkRate03, vsis.wDrinkRate04, vsis.wDrinkRate05, vsis.wDrinkRate06, vsis.wDrinkRate07, vsis.wDrinkRate08, vsis.wDrinkRate09, vsis.wDrinkRate10,
			 vsis.wType, vsis.wLineGrp, vsis.wEffectYearMth, vsis.wExpireYearMth, vsis.wStatus FROM arch.vwSettleItemSetV2 AS vsis WHERE @sUseArchSettleItemSet = 'Y'
		)
		Select v.wAgentCode, v.wAgentLevel, s.wCompNo, s.wRollTypeCode, 
			   d.wCompCommRate, d.wCompDrinkRate, 
			   d.wCommRate01, d.wDrinkRate01, d.wCommRate02, d.wDrinkRate02, s.* 
			From cteAllSettleItemSet s
			inner join #sShareList v on v.wAgentCodeIn = s.wAgentCodeIn
			inner join dbo.mCompany c on c.wCompNo=s.wCompNo
			inner Join 
				(Select v.wCompNo, v.wRollTypeCode,
					v.wCompCommRate as wCompCommRate, v.wCompDrinkRate as wCompDrinkRate,
					v.wCommRate01 as wCommRate01, v.wDrinkRate01 as wDrinkRate01,
					(v.wCommRate02+v.wCommRate03+ v.wCommRate04+ v.wCommRate05+ v.wCommRate06+ v.wCommRate07
						+ v.wCommRate08+ v.wCommRate09+ v.wCommRate10) as wCommRate02, 
					(v.wDrinkRate02+v.wDrinkRate03+ v.wDrinkRate04+ v.wDrinkRate05+ v.wDrinkRate06+ v.wDrinkRate07
						+ v.wDrinkRate08+ v.wDrinkRate09+ v.wDrinkRate10) as wDrinkRate02
				 From cteAllSettleItemSet v 
				 Where v.wType ='D' And v.wLineGrp=@pLineGrp
					 And v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth)
				) as d on d.wCompNo = s.wCompNo And d.wRollTypeCode = s.wRollTypeCode
			Where s.wEffectYearMth <= @pYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @pYearMth)
				And s.wType = 'I' And s.wStatus = 'O' --And s.wLineGrp=@pLineGrp
				And c.wStatus ='A'
			Order by v.wAgentCode, s.wCompNo, s.wRollTypeCode
		------
		;WITH cteAllSettleItemSet AS (
			 SELECT esis.wCompNo, esis.wRollTypeCode, esis.wAgentCodeIn, esis.wCompCommRate, esis.wCompDrinkRate, esis.wCommRate01, esis.wDrinkRate01, esis.wCommRate02,
			 esis.wCommRate03, esis.wCommRate04, esis.wCommRate05, esis.wCommRate06, esis.wCommRate07, esis.wCommRate08, esis.wCommRate09, esis.wCommRate10, esis.wDrinkRate02,
			 esis.wDrinkRate03, esis.wDrinkRate04, esis.wDrinkRate05, esis.wDrinkRate06, esis.wDrinkRate07, esis.wDrinkRate08, esis.wDrinkRate09, esis.wDrinkRate10,
			 esis.wType, esis.wLineGrp, esis.wEffectYearMth, esis.wExpireYearMth, esis.wStatus FROM dbo.eSettleItemSetV2 AS esis
			 UNION ALL
			 SELECT vsis.wCompNo, vsis.wRollTypeCode, vsis.wAgentCodeIn, vsis.wCompCommRate, vsis.wCompDrinkRate, vsis.wCommRate01, vsis.wDrinkRate01, vsis.wCommRate02,
			 vsis.wCommRate03, vsis.wCommRate04, vsis.wCommRate05, vsis.wCommRate06, vsis.wCommRate07, vsis.wCommRate08, vsis.wCommRate09, vsis.wCommRate10, vsis.wDrinkRate02,
			 vsis.wDrinkRate03, vsis.wDrinkRate04, vsis.wDrinkRate05, vsis.wDrinkRate06, vsis.wDrinkRate07, vsis.wDrinkRate08, vsis.wDrinkRate09, vsis.wDrinkRate10,
			 vsis.wType, vsis.wLineGrp, vsis.wEffectYearMth, vsis.wExpireYearMth, vsis.wStatus FROM arch.vwSettleItemSetV2 AS vsis WHERE @sUseArchSettleItemSet = 'Y'
		)
		Select v.wAgentCode, v.wAgentLevel, s.wCompNo, s.wRollTypeCode, 
			   d.wCompCommRate, d.wCompDrinkRate, 
			   d.wCommRate01, d.wDrinkRate01, 
			   d.wCommRate02, d.wCommRate03, d.wCommRate04, d.wCommRate05, d.wCommRate06, d.wCommRate07, 
			   d.wCommRate08, d.wCommRate09, d.wCommRate10,  
			   d.wDrinkRate02, d.wDrinkRate03, d.wDrinkRate04, d.wDrinkRate05, d.wDrinkRate06, d.wDrinkRate07, 
			   d.wDrinkRate08, d.wDrinkRate09, d.wDrinkRate10, 
			   s.* 
			From cteAllSettleItemSet s
			inner join #sAgentList v on v.wAgentCodeIn = s.wAgentCodeIn
			inner join dbo.mCompany c on c.wCompNo=s.wCompNo
			inner Join 
				(Select v.wCompNo, v.wRollTypeCode, 
					v.wCompCommRate as wCompCommRate, v.wCompDrinkRate as wCompDrinkRate,
					v.wCommRate01 as wCommRate01, v.wDrinkRate01 as wDrinkRate01,
					v.wCommRate02, v.wCommRate03, v.wCommRate04, v.wCommRate05, v.wCommRate06, v.wCommRate07, 
					v.wCommRate08, v.wCommRate09, v.wCommRate10, 
					v.wDrinkRate02, v.wDrinkRate03, v.wDrinkRate04, v.wDrinkRate05, v.wDrinkRate06, v.wDrinkRate07,
					v.wDrinkRate08, v.wDrinkRate09, v.wDrinkRate10 
				 From cteAllSettleItemSet v 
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
		;WITH cteAllSettleItemSet AS (
			 SELECT esis.wCompNo, esis.wRollTypeCode, esis.wAgentCodeIn, esis.wCompCommRate, esis.wCompDrinkRate, esis.wCommRate01, esis.wDrinkRate01, esis.wCommRate02,
			 esis.wCommRate03, esis.wCommRate04, esis.wCommRate05, esis.wCommRate06, esis.wCommRate07, esis.wCommRate08, esis.wCommRate09, esis.wCommRate10, esis.wDrinkRate02,
			 esis.wDrinkRate03, esis.wDrinkRate04, esis.wDrinkRate05, esis.wDrinkRate06, esis.wDrinkRate07, esis.wDrinkRate08, esis.wDrinkRate09, esis.wDrinkRate10,
			 esis.wType, esis.wLineGrp, esis.wEffectYearMth, esis.wExpireYearMth, esis.wStatus FROM dbo.eSettleItemSetV2 AS esis
			 UNION ALL
			 SELECT vsis.wCompNo, vsis.wRollTypeCode, vsis.wAgentCodeIn, vsis.wCompCommRate, vsis.wCompDrinkRate, vsis.wCommRate01, vsis.wDrinkRate01, vsis.wCommRate02,
			 vsis.wCommRate03, vsis.wCommRate04, vsis.wCommRate05, vsis.wCommRate06, vsis.wCommRate07, vsis.wCommRate08, vsis.wCommRate09, vsis.wCommRate10, vsis.wDrinkRate02,
			 vsis.wDrinkRate03, vsis.wDrinkRate04, vsis.wDrinkRate05, vsis.wDrinkRate06, vsis.wDrinkRate07, vsis.wDrinkRate08, vsis.wDrinkRate09, vsis.wDrinkRate10,
			 vsis.wType, vsis.wLineGrp, vsis.wEffectYearMth, vsis.wExpireYearMth, vsis.wStatus FROM arch.vwSettleItemSetV2 AS vsis WHERE @sUseArchSettleItemSet = 'Y'
		)
		Update s Set s.wCompCommRate=d.wCompCommRate, s.wCompDrinkRate=d.wCompDrinkRate,
				s.wCommRate01=d.wCommRate01, s.wDrinkRate01=d.wDrinkRate01,
				s.wCommRate02=d.wCommRate02, s.wDrinkRate03=d.wDrinkRate02, s.wStatus='C',
				s.wUpdBy = @sSysUser, s.wUpdDt=@sCurDateTime
			From dbo.eSettleItemSetV2 s 
			inner join #sShareList v on v.wAgentCodeIn = s.wAgentCodeIn
			inner join dbo.mCompany c on c.wCompNo=s.wCompNo
			inner Join 
				(Select v.wCompNo, v.wRollTypeCode,
					v.wCompCommRate as wCompCommRate, v.wCompDrinkRate as wCompDrinkRate,
					v.wCommRate01 as wCommRate01, v.wDrinkRate01 as wDrinkRate01,
					(v.wCommRate02+ v.wCommRate03+ v.wCommRate04+ v.wCommRate05+ v.wCommRate06+ v.wCommRate07
						+ v.wCommRate08+ v.wCommRate09+ v.wCommRate10) as wCommRate02, 
					(v.wDrinkRate02+ v.wDrinkRate03+ v.wDrinkRate04+ v.wDrinkRate05+ v.wDrinkRate06+ v.wDrinkRate07
						+ v.wDrinkRate08+ v.wDrinkRate09+ v.wDrinkRate10) as wDrinkRate02
				 From cteAllSettleItemSet v 
				 Where v.wType ='D' And v.wLineGrp=@pLineGrp
					 And v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth)
				) as d on d.wCompNo = s.wCompNo And d.wRollTypeCode = s.wRollTypeCode
			Where s.wEffectYearMth <= @pYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @pYearMth)
				And s.wType = 'I' And s.wStatus = 'O' --And s.wLineGrp=@pLineGrp
				And c.wStatus ='A'
		------
		;WITH cteAllSettleItemSet AS (
			 SELECT esis.wCompNo, esis.wRollTypeCode, esis.wAgentCodeIn, esis.wCompCommRate, esis.wCompDrinkRate, esis.wCommRate01, esis.wDrinkRate01, esis.wCommRate02,
			 esis.wCommRate03, esis.wCommRate04, esis.wCommRate05, esis.wCommRate06, esis.wCommRate07, esis.wCommRate08, esis.wCommRate09, esis.wCommRate10, esis.wDrinkRate02,
			 esis.wDrinkRate03, esis.wDrinkRate04, esis.wDrinkRate05, esis.wDrinkRate06, esis.wDrinkRate07, esis.wDrinkRate08, esis.wDrinkRate09, esis.wDrinkRate10,
			 esis.wType, esis.wLineGrp, esis.wEffectYearMth, esis.wExpireYearMth, esis.wStatus, wUpdBy, wUpdDt FROM dbo.eSettleItemSetV2 AS esis
			 UNION ALL
			 SELECT vsis.wCompNo, vsis.wRollTypeCode, vsis.wAgentCodeIn, vsis.wCompCommRate, vsis.wCompDrinkRate, vsis.wCommRate01, vsis.wDrinkRate01, vsis.wCommRate02,
			 vsis.wCommRate03, vsis.wCommRate04, vsis.wCommRate05, vsis.wCommRate06, vsis.wCommRate07, vsis.wCommRate08, vsis.wCommRate09, vsis.wCommRate10, vsis.wDrinkRate02,
			 vsis.wDrinkRate03, vsis.wDrinkRate04, vsis.wDrinkRate05, vsis.wDrinkRate06, vsis.wDrinkRate07, vsis.wDrinkRate08, vsis.wDrinkRate09, vsis.wDrinkRate10,
			 vsis.wType, vsis.wLineGrp, vsis.wEffectYearMth, vsis.wExpireYearMth, vsis.wStatus, wUpdBy, wUpdDt FROM arch.vwSettleItemSetV2 AS vsis WHERE @sUseArchSettleItemSet = 'Y'
		)
		Update s Set s.wCompCommRate=d.wCompCommRate, s.wCompDrinkRate=d.wCompDrinkRate,
				s.wCommRate01=d.wCommRate01, s.wDrinkRate01=d.wDrinkRate01,
				s.wCommRate02=d.wCommRate02, s.wDrinkRate02=d.wDrinkRate02,
				s.wCommRate03=d.wCommRate03, s.wCommRate04=d.wCommRate04, s.wCommRate05=d.wCommRate05, 
				s.wCommRate06=d.wCommRate06, s.wCommRate07=d.wCommRate07, 
				s.wCommRate08=d.wCommRate08, s.wCommRate09=d.wCommRate09, 
				s.wCommRate10=d.wCommRate10, 
				s.wDrinkRate03=d.wDrinkRate03, s.wDrinkRate04=d.wDrinkRate04, s.wDrinkRate05=d.wDrinkRate05, 
				s.wDrinkRate06=d.wDrinkRate06, s.wDrinkRate07=d.wDrinkRate07, 
				s.wDrinkRate08=d.wDrinkRate08, s.wDrinkRate09=d.wDrinkRate09, 
				s.wDrinkRate10=d.wDrinkRate10, 
				s.wStatus='C', s.wUpdBy = @sSysUser, s.wUpdDt=@sCurDateTime
			From cteAllSettleItemSet s
			inner join #sAgentList v on v.wAgentCodeIn = s.wAgentCodeIn
			inner join dbo.mCompany c on c.wCompNo=s.wCompNo
			inner Join 
				(Select v.wCompNo, v.wRollTypeCode, 
					v.wCompCommRate as wCompCommRate, v.wCompDrinkRate as wCompDrinkRate,
					v.wCommRate01 as wCommRate01, v.wDrinkRate01 as wDrinkRate01,
					v.wCommRate02, v.wCommRate03, v.wCommRate04, v.wCommRate05, v.wCommRate06, v.wCommRate07, 
					v.wCommRate08, v.wCommRate09, v.wCommRate10, 
					v.wDrinkRate02, v.wDrinkRate03, v.wDrinkRate04, v.wDrinkRate05, v.wDrinkRate06, v.wDrinkRate07,
					v.wDrinkRate08, v.wDrinkRate09, v.wDrinkRate10
				 From cteAllSettleItemSet v 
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
