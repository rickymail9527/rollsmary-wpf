SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [util].[spzCopySettleItemSet]
(
	-- exec spzCopySettleItemSet 10, '', '1000010261', '201207', 'C', 'O', '', 'mac01', 'Y', 0
	-- exec spzCopySettleItemSet 10, '', '', '201209', 'C', 'O', 'P', 'mac01', 'Y', 0	 
	-- Copy Exclude V,P,Q,F
	@pCompNo int,							-- Comp No
	@pAgentCode nvarchar(20),				-- Agent Code		(eg. BB3330 to BW3330)
	@pAgentCodeIn varchar(14),
	@pEffYearMth varchar(6),				-- 201206
	@pFrStatus  varchar(5),
	@pToStatus  varchar(5),
	@pLineGrp nvarchar(10),
	@pLocationGrp varchar(15) ='',
	@pPreview varchar(1),
	@pRtn int output
)
AS
BEGIN
	SET NOCOUNT ON 
	DECLARE @sSetList TABLE
    (
		wFrSetRID bigint,
		wToSetRID bigint
	);
	DECLARE @sCompLst TABLE
    (
        wCompNo int
    );    
    DECLARE @sLineGrpLst TABLE
    (
        wLineGrp nvarchar(10)
    );
	--------------------------------------------------------------------------------------
	-- Get Line Group Info
	Declare @sInclude smallint		
	---
	IF (@pLineGrp = '')
	BEGIN
		SET @sInclude = 0;
		INSERT INTO @sLineGrpLst
			Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @pEffYearMth, @pLocationGrp) Where wLineGrp != '';
	END
	ELSE
	BEGIN
		SET @sInclude = 1;
		INSERT INTO @sLineGrpLst SELECT @pLineGrp
	END    
 --select * from @sLineGrpLst	
    --------------------------------------------------------------------------------------------
    -- Get Line Group Info
	Declare @sSettleSetCopyTo varchar(100)
	---
	SET @sSettleSetCopyTo = ISNULL((SELECT wSettleSetCopyTo FROM mCompanyLineGrp g
							Where g.wCompNo = @pCompNo And g.wLineGrp = @pLineGrp And
							(g.wEffectYearMth <= @pEffYearMth And (g.wExpireYearMth='' or g.wExpireYearMth>= @pEffYearMth))),'')
	---
	IF (@sSettleSetCopyTo = '')
	BEGIN
		Select 'No Need to Copy'
		return;
	END
	ELSE
	BEGIN
		INSERT INTO @sCompLst
			SELECT item FROM dbo.fnSplit(@sSettleSetCopyTo,',') Where item!='';
	END	
	--------------------------------------------------------------------------------------------
	Declare @sAgentCodeIn varchar(14), @sPreYearMth varchar(6)
	SET @sAgentCodeIn = (Select wAgentCodeIn From mAgent Where wAgentCode=@pAgentCode)
	IF (@pAgentCodeIn ='')
	BEGIN
		SET @sAgentCodeIn = @pAgentCodeIn
	END
	---
	Set @sPreYearMth = Convert(varchar(6),DATEADD(month, -1, CONVERT(dateTime, Left(@pEffYearMth,4)+'/'+Right(@pEffYearMth,2)+'/01')), 112)
	--------------------------------------------------------------------------------------------
--select * from @sCompLst
	Insert into @sSetList
		Select distinct s1.RowID, s2.RowID From eSettleItemSet s1
			inner join eSettleItemSet s2 on s1.wAgentCodeIn = s2.wAgentCodeIn And s1.wRollTypeCode=s2.wRollTypeCode 
						And s1.wLineGrp=s2.wLineGrp
			inner Join @sCompLst g on g.wCompNo=s2.wCompNo
			inner join mAgent m on m.wAgentCodeIn=s1.wAgentCodeIn
			Left Join @sLineGrpLst gl on gl.wLineGrp In (m.wLineGrp, m.wViewGrp)
		Where 
			((@sInclude=0 And gl.wLineGrp is null) or (@sInclude=1 And gl.wLineGrp is not null))	
			And s1.wCompNo = @pCompNo And s1.wStatus = @pFrStatus And s1.wType ='I' 
			And s2.wStatus=@pToStatus And s2.wType ='I' 
			And (s1.wEffectYearMth <= @pEffYearMth And (s1.wExpireYearMth='' or s1.wExpireYearMth>= @pEffYearMth))
			And (s2.wEffectYearMth <= @pEffYearMth And (s2.wExpireYearMth='' or s2.wExpireYearMth>= @pEffYearMth))
			--And s1.wLineGrp=@pLineGrp And s2.wLineGrp=@pLineGrp			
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
			And (@pAgentCodeIn ='' OR s1.wAgentCodeIn = @pAgentCodeIn)
--Select * from @sSetList
	--------------------------------------------------------------------------------------------	
	--Select s1.wAgentCodeIn, s1.wRollTypeCode, s1.wLineGrp, s1.wUpdDt, s1.wStatus 
	--	From (Select distinct wFrSetRID From @sSetList s) as s
	--	inner join eSettleItemSet s1 on s1.RowID=s.wFrSetRID
	--------------------------------------------------------------------------------------------
	Select s1.* from @sSetList s inner join eSettleItemSet s1 on s1.RowID=s.wToSetRID
	union All
	Select s1.* From (Select distinct wFrSetRID from @sSetList) as s 
			inner join eSettleItemSet s1 on s1.RowID=s.wFrSetRID
		Order by wAgentCodeIn, wRollTypeCode, wLineGrp, wCompNo
	--- eSettleItemSet
	Declare @sToSetRID bigint, @sFrSetRID bigint, @sEffectYearMth varchar(6), @sToEffectYearMth varchar(6)
	Declare @sNewSetRID bigint
	IF (@pPreview = 'N')
	BEGIN
		DECLARE set_cursor CURSOR FOR
			SELECT top 100 s1.RowID, s.wFrSetRID, s1.wEffectYearMth From @sSetList s 
				inner join eSettleItemSet s1 on s1.RowID=s.wToSetRID 
				Order by s1.wAgentCodeIn, s1.wCompNo 
		OPEN set_cursor;
		FETCH NEXT FROM set_cursor INTO @sToSetRID, @sFrSetRID, @sEffectYearMth;
		WHILE @@FETCH_STATUS = 0
		BEGIN
			--
			SET @sNewSetRID = @sToSetRID;
			IF (@sEffectYearMth < @pEffYearMth)
			BEGIN				
				BEGIN
					Update eSettleItemSet Set wExpireYearMth = @sPreYearMth Where RowID = @sToSetRID;
					-- Create New
					EXEC spaGetRowID '10', 'eSettleItemSet', 0, @rtn = @sNewSetRID output;
					Insert into eSettleItemSet
						(RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, 
						 wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10,   
						 wIntroducerCodeIn01, wIntroducerCodeIn02, wRollTypeCode, wCompCommRate, 
						 wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10,  
						 wIntroCommRate01, wIntroCommRate02, wCompDrinkRate, 
						 wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, 
						 wIntroDrinkRate01, wIntroDrinkRate02, wStatus, wUpdBy, wUpdDt, wDrinkToCashRate, wDrinkPeriod, wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, 
						 wDrinkToCashRate_Share, wLineGrp, wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04,
						 wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10, wCurrCode, wFxRate, wCageCodeIn)
					Select @sNewSetRID, @sNewSetRID, s1.wCompNo, ISNULL(msp.wPeriodCodeIn, (CAST(s1.wCompNo as varchar(2))+'_'+@pEffYearMth+'_00')), s1.wChipCode, s1.wSettleType, s1.wType, s1.wAgentCodeIn, s1.wCompCodeIn, 
						s1.wAgentCodeIn01, s1.wAgentCodeIn02, s1.wAgentCodeIn03, s1.wAgentCodeIn04, s1.wAgentCodeIn05, s1.wAgentCodeIn06, s1.wAgentCodeIn07, 
						s1.wAgentCodeIn08, s1.wAgentCodeIn09, s1.wAgentCodeIn10,
						s1.wIntroducerCodeIn01, s1.wIntroducerCodeIn02, s1.wRollTypeCode, s2.wCompCommRate, 
						s2.wCommRate01, s2.wCommRate02, s2.wCommRate03, s2.wCommRate04, s2.wCommRate05, s2.wCommRate06, s2.wCommRate07, 
						s2.wCommRate08, s2.wCommRate09, s2.wCommRate10,
						s2.wIntroCommRate01, s2.wIntroCommRate02, s2.wCompDrinkRate, 
						s2.wDrinkRate01, s2.wDrinkRate02, s2.wDrinkRate03, s2.wDrinkRate04, s2.wDrinkRate05, s2.wDrinkRate06, s2.wDrinkRate07, 
						s2.wDrinkRate08, s2.wDrinkRate09, s2.wDrinkRate10,
						s2.wIntroDrinkRate01, s2.wIntroDrinkRate02, 
						'C', s2.wUpdBy, s2.wUpdDt, s1.wDrinkToCashRate, s1.wDrinkPeriod, s1.wDrinkStatus, s1.wUpdBy_Drink, s1.wUpdDt_Drink, 
						@pEffYearMth, '', s1.wDrinkToCashRate_Share, s1.wLineGrp, s1.wAgentLevel01, s1.wAgentLevel02, s1.wAgentLevel03, s1.wAgentLevel04,
						s1.wAgentLevel05, s1.wAgentLevel06, s1.wAgentLevel07, s1.wAgentLevel08, s1.wAgentLevel09, s1.wAgentLevel10,
 						s1.wCurrCode,s1.wFxRate, s1.wCageCodeIn
						From eSettleItemSet s1
						Left Join eSettleItemSet s2 on s2.RowID = @sFrSetRID
						LEFT JOIN dbo.mSettlePeriod msp ON msp.wCompNo = s1.wCompNo AND msp.wCageCodeIn = s1.wCageCodeIn AND msp.wYear + msp.wMonth = @pEffYearMth
						Where s1.RowID = @sToSetRID
				END
			END
			ELSE
			BEGIN
				Update s1 Set 
					s1.wCompCommRate = s2.wCompCommRate, s1.wCompDrinkRate = s2.wCompDrinkRate,
					s1.wCommRate01 = s2.wCommRate01, s1.wCommRate02 = s2.wCommRate02,
					s1.wCommRate03 = s2.wCommRate03, s1.wCommRate04 = s2.wCommRate04,
					s1.wCommRate05 = s2.wCommRate05, s1.wCommRate06 = s2.wCommRate06,
					s1.wCommRate07 = s2.wCommRate07, s1.wCommRate08 = s2.wCommRate08, 
					s1.wCommRate09 = s2.wCommRate09, s1.wCommRate10 = s2.wCommRate10, 
					s1.wIntroCommRate01 = s2.wIntroCommRate01,
					s1.wIntroCommRate02 = s2.wIntroCommRate02,
					s1.wDrinkRate01 = s2.wDrinkRate01, s1.wDrinkRate02 = s2.wDrinkRate02,
					s1.wDrinkRate03 = s2.wDrinkRate03, s1.wDrinkRate04 = s2.wDrinkRate04,
					s1.wDrinkRate05 = s2.wDrinkRate05, s1.wDrinkRate06 = s2.wDrinkRate06,
					s1.wDrinkRate07 = s2.wDrinkRate07, s1.wDrinkRate08 = s2.wDrinkRate08, 
					s1.wDrinkRate09 = s2.wDrinkRate09, s1.wDrinkRate10 = s2.wDrinkRate10, 
					s1.wIntroDrinkRate01 = s2.wIntroDrinkRate01,
					s1.wIntroDrinkRate02 = s2.wIntroDrinkRate02,
					s1.wUpdBy = s2.wUpdBy, s1.wUpdDt = s2.wUpdDt, s1.wStatus = s2.wStatus
				From eSettleItemSet s1
					Left Join eSettleItemSet s2 on s2.RowID = @sFrSetRID
				Where s1.RowID = @sToSetRID
			END
			--
			FETCH NEXT FROM set_cursor INTO @sToSetRID, @sFrSetRID, @sEffectYearMth;
		END;
		CLOSE set_cursor;
		DEALLOCATE set_cursor;	
		
	END	
	--------------------------------------------------------------------------------------------	
	Set @pRtn = 0;
END




GO
