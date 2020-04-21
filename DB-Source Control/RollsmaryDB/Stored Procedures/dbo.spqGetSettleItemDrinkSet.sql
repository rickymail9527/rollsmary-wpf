SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [dbo].[spqGetSettleItemDrinkSet]
(
	/**************************************************************************************************************
	exec spqGetSettleItemDrinkSet 10, '10_201302_00', 'C', 'D', '', '', 0, '', '' ,'' , '', null, null, -1, ''
	----
	Caution: This process run (Table mAgent, mSettlePeriod, mChip, mRollType, mCompany, mUsr, eSettleItemSet)
	pType (I- Individual, D- Defaul)
	pStatus (W-With Drink Period, WO- WithOut Drink Period)
	@pAgentSrcMode (0-All, 1-Individual)
	***************************************************************************************************************/
    @pCompNo int,
    @pPeriodCodeIn varchar(14),
    @pRollTypeCode varchar(5),
    @pType varchar(5),		 -- D -default, I -Individual
	@pStatus varchar(1),
    @pAgentCodeIn varchar(14) = '',
    @pAgentSrcMode nvarchar(2) = '',
    @pAgentCName nvarchar(30) = '',
    @pAgentEName nvarchar(40) = '',
    @pTel nvarchar(30) = '',
    @pLang nvarchar(5) = '',
    @pOpenFrDate datetime = null,
    @pOpenToDate datetime = null,
    @pDrinkPeriod NUMERIC(18,4) = -1,
    @pLineGrp nvarchar(10)
)
AS
BEGIN
	SET NOCOUNT ON;	
	DECLARE @sAgentLstTemp Table 
    (
    	wAgentCodeIn varchar(14) PRIMARY KEY
    );
    DECLARE @sAgentLstAllTemp Table 
    (
    	wAgentCodeIn varchar(14) PRIMARY KEY
    );
    DECLARE @sAgentLstSrcTemp Table 
    (
    	wAgentCodeIn varchar(14) PRIMARY KEY
    );	    
	DECLARE @sSettleItemSet Table 
    (
		wRid bigint,
		wCompNo int,
    	wAgentCodeIn varchar(14),
    	wAgentCode nvarchar(20) NULL,
    	wAgentCName nvarchar(30),
		wAgentCode_Display nvarchar(40),
    	wPeriodCodeIn varchar(14)		
    );	        
	DECLARE @sLineGrpLst TABLE
    (
        wLineGrp nvarchar(10)
    );    
    --------------------------------------------------------------------------------------
	Declare @sSrcAgentCName nvarchar(50), @sSrcAgentEName nvarchar(50), @sAgentCnt int, @sYearMth varchar(6)
	Declare @sOpenDateFrStr nvarchar(8), @sOpenDateToStr nvarchar(8)
	DECLARE @sIsAllSelectModeCompNo varchar(1), @sIsMacauCompNo VARCHAR(1)
	SET @sSrcAgentCName = (CASE WHEN @pAgentCName != '' THEN '%'+@pAgentCName+'%' ELSE '' END)
	SET @sSrcAgentEName = (CASE WHEN @pAgentEName != '' THEN '%'+@pAgentEName+'%' ELSE '' END)
	SET @sOpenDateFrStr = convert(varchar(8), @pOpenFrDate, 112)
	SET @sOpenDateToStr = convert(varchar(8), @pOpenToDate, 112)
	SET @sYearMth = dbo.fnGetPeriodCodeInYearMth(@pPeriodCodeIn, 'N', 'N');
	SET @sIsAllSelectModeCompNo = (CASE WHEN (SELECT count(*) FROM dbo.fnGetCompRollMode() WHERE wCompNo=@pCompNo AND wAllSelectMode='1') >0 THEN 'Y' ELSE 'N' END)
	SET @sIsMacauCompNo = (CASE WHEN (SELECT count(*) FROM mCompany WHERE wCompNo=@pCompNo and wLocationGrp = 'mac01') >0 THEN 'Y' ELSE 'N' END)
	--------------------------------------------------------------------------------------
	Declare @sInclude smallint
	---
	IF (@pLineGrp = '')
	BEGIN
		SET @sInclude = 0;
		INSERT INTO @sLineGrpLst
			Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @sYearMth, '') Where wLineGrp != '';
	END
	ELSE
	BEGIN
		SET @sInclude = 1;
		INSERT INTO @sLineGrpLst SELECT @pLineGrp
	END	
--select * from @sLineGrpLst
	--------------------------------------------------------------------------------------
	-- Get Search Agent
	IF (@pAgentCodeIn != '' Or @pAgentCName != '' Or @pAgentEName != '' Or @pTel != '' Or @pLang != '' Or @pOpenFrDate is not null)
	BEGIN 				
		-- Find Filter Agent
		Insert into @sAgentLstSrcTemp 
			Select wAgentCodeIn From mAgent m
				Left Join @sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
				Where wType In ('agent', 'SYS') And (@pType = 'D' Or ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))) And
						(@pAgentCodeIn ='' Or (@pAgentCodeIn !='' And wAgentCodeIn = @pAgentCodeIn)) And
						(@pAgentCName ='' Or (@pAgentCName !='' And wCName like '%'+@pAgentCName+'%')) And
						(@pAgentEName ='' Or (@pAgentEName !='' And wEName like '%'+@pAgentEName+'%')) And
						(@pTel ='' Or (@pTel !='' And wTel like '%'+@pTel+'%')) And
						(@pLang ='' Or (@pLang !='' And (wLang1 = @pLang Or wLang2 = @pLang))) And
						(@pOpenFrDate is null Or (@pOpenFrDate is not null And convert(varchar(8), wCreateDate, 112) between @sOpenDateFrStr and @sOpenDateToStr))								
		-- Search Agent Result
		Insert into @sAgentLstTemp Select wAgentCodeIn From @sAgentLstSrcTemp
	END
	ELSE
	BEGIN
		SET @pAgentSrcMode = 99;
		IF (@pType = 'I')
		BEGIN
			-- Get All SettleItemSet
			Insert into @sSettleItemSet
				Select  s.RowID, s.wCompNo, s.wAgentCodeIn, '', '', '', wPeriodCodeIn
					From eSettleItemSet s
					inner Join mAgent m on m.wAgentCodeIn = s.wAgentCodeIn
					Left Join @sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
					Where s.wCompNo = @pCompNo And s.wEffectYearMth <= @sYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @sYearMth)	
						   And (@pRollTypeCode = 'A' or s.wRollTypeCode = @pRollTypeCode)	
						   And (@pType ='' Or (s.wType != 'D' And s.wType = @pType) Or (s.wType = 'D' And s.wLineGrp = @pLineGrp))
						   And (s.wType ='D' or (@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
		END
		ELSE
		BEGIN
			-- Get All SettleItemSet
			Insert into @sSettleItemSet
				Select  s.RowID, s.wCompNo, s.wAgentCodeIn, '', '', '', wPeriodCodeIn
					From eSettleItemSet s
					Where s.wCompNo = @pCompNo And s.wEffectYearMth <= @sYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @sYearMth)	
						   And (@pRollTypeCode = 'A' or s.wRollTypeCode = @pRollTypeCode)	
						   And (@pType ='' Or (s.wType != 'D' And s.wType = @pType) Or (s.wType = 'D' And s.wLineGrp = @pLineGrp))
		END	
	END
--Select * from @sSettleItemSet
	----------------------------------------------------------------------------------------------------------	
	IF (@pAgentSrcMode = 0)
	Begin
		-- Find Below Line
		Insert into @sAgentLstAllTemp
			Select distinct t.wAgentCodeIn
			From
			(
				Select sd.wAgentCodeIn from @sAgentLstTemp t inner join eSettleItemSetLevel sd on t.wAgentCodeIn=sd.wLvlAgentCodeIn
				Where wType = 'AGENT' And wEffectYearMth <= @sYearMth And (wExpireYearMth='' or wExpireYearMth>= @sYearMth)	
			) t	
	End
	ELSE IF (@pAgentSrcMode = 1)
	Begin
		 --Find Filter Agent Only
		 Insert into @sAgentLstAllTemp
				Select distinct wAgentCodeIn From @sAgentLstTemp					
	End
--select * from @sagentLstAlltemp	
	----------------------------------------------------------------------------------------------------------	
	---- Get SetteItemSet Setting & Agent Info
	IF (@pAgentSrcMode != 99)
	BEGIN
		---- eSettletItemSet
		Insert into @sSettleItemSet
			Select s.RowID, s.wCompNo, s.wAgentCodeIn, '', '', '', wPeriodCodeIn
				From @sAgentLstAllTemp t 
				inner join eSettleItemSet s on t.wAgentCodeIn = s.wAgentCodeIn
				Where s.wCompNo = @pCompNo And s.wEffectYearMth <= @sYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @sYearMth)	
				   And (@pRollTypeCode = 'A' or s.wRollTypeCode = @pRollTypeCode)
	END
--select * from @sSettleItemSet
	---- Get Agent Name
	Update s Set wAgentCode = m.wAgentCode, wAgentCName = m.wCName, wAgentCode_Display = m.wAgentCode_Display
		From @sSettleItemSet s inner Join mAgent m on m.wAgentCodeIn = s.wAgentCodeIn
	Delete s From @sSettleItemSet s Where wAgentCode = ''
--select * from @sSettleItemSet;RETURN
	--
	-- Get Record base on Period
	select sis.RowID, sis.wCompNo, sis.wPeriodCodeIn, sis.wChipCode, sis.wRollTypeCode as wRollTypeCode, sis.wSettleType, sis.wType, sis.wAgentCodeIn, 
			sis.wDrinkPeriod, sis.wDrinkStatus as wDrinkStatus, 0 as wConfirm,sis.wCurrCode,sis.wFxRate,
			sd.wAgentCode as wAgentCode, 
			(CASE WHEN @sIsAllSelectModeCompNo='N' 
					THEN 
					case when @sIsMacauCompNo='N' then
							sd.wAgentCName 
						else 
							sd.wAgentCName + ' (' + sis.wCurrCode + ') ' end
					ELSE sd.wAgentCName +' ('+	(CASE WHEN isnull(sis.wPlayType,'')='TEL' THEN N'電投' WHEN isnull(sis.wPlayType,'')='LIVE' THEN N'現場' ELSE '' END)
								  +','+	sis.wChipCode +',' + sis.wCurrCode + ')'
				 END) as wAgentCName, 
			(CASE WHEN @sIsAllSelectModeCompNo='N' 
					THEN 
					case when @sIsMacauCompNo='N' then
							c.wCName 
						else 
							c.wCName + ' (' + sis.wCurrCode + ') ' end 
					ELSE c.wCName +' ('+	(CASE WHEN isnull(sis.wPlayType,'')='TEL' THEN N'電投' WHEN isnull(sis.wPlayType,'')='LIVE' THEN N'現場' ELSE '' END)
								  +','+	sis.wChipCode +',' + sis.wCurrCode +')'
				 END)  as wCompCName, 
			sd.wAgentCode_Display,
			p.wCName as wUpdCName
		From @sSettleItemSet sd
		Left Join eSettleItemSet sis on sis.RowID = sd.wRID
		Left Join mCompany c on c.wCompNo = sis.wCompNo
		Left Join mUsr p on p.RowId = sis.wUpdBy
		Where sd.wAgentCodeIn is not null 
			And (@pType ='' Or (@pType !='' And sis.wType = @pType))
			And (@pStatus ='' Or (@pStatus !='' And sis.wDrinkStatus = @pStatus))
			And (@pDrinkPeriod = -1 or (@pDrinkPeriod !=-1 And sis.wDrinkPeriod = @pDrinkPeriod))
			--And (@pAgentSrcMode=0 or (@pAgentSrcMode=1 And sis.wAgentCodeIn = @pAgentCodeIn)) 
			--And (sis.wAgentCodeIn is not null and a.wAgentCode is not null) 
		--Order by sd.wAgentCode
		Order by c.wCompNo, isnull(sis.wPlayType,''), sis.wChipCode, sis.wCurrCode
END







GO
