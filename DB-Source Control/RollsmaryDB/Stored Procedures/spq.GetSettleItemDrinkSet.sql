SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSettleItemDrinkSet]
(
	/**************************************************************************************************************
	exec spqGetSettleItemDrinkSet 10, '10_201302_00', 'C', 'D', '', '', 0, '', '' ,'' , '', null, null, -1, ''
	----
	Caution: This process run (TABLE mAgent, mSettlePeriod, mChip, mRollType, mCompany, mUsr, eSettleItemSet)
	pType (I- Individual, D- Defaul)
	pStatus (W-With Drink Period, WO- WithOut Drink Period)
	@pAgentSrcMode (0-All, 1-Individual)

	--2020-06-23 OP#29498 佣金設定優化 (跟貨幣), eSettleItemSet改爲eSettleItemSetV2,  去掉wChipCode，wPlayType這兩個Field
	***************************************************************************************************************/
    @pCompNo		INT,
    @pYearMth 		VARCHAR(6),
    @pRollTypeCode	VARCHAR(5),
    @pType			VARCHAR(5),		 -- D -default, I -Individual
	@pStatus		VARCHAR(10),
    @pAgentCodeIn	VARCHAR(14) = '',
    @pAgentSrcMode	VARCHAR(2) = '',
    @pAgentCName	NVARCHAR(30) = '',
    @pAgentEName	NVARCHAR(40) = '',
    @pTel			NVARCHAR(30) = '',
    @pLang			VARCHAR(5) = '',
    @pOpenFrDate	DATETIME = null,
    @pOpenToDate	DATETIME = null,
    @pDrinkPeriod	NUMERIC(18,4) = -1,
    @pLineGrp		NVARCHAR(10),
	@pPageNum		INT = 1,
	@pPageSize		INT = 20
)
AS
BEGIN
	SET NOCOUNT ON;	
	DECLARE @sAgentLstTemp TABLE 
    (
    	wAgentCodeIn VARCHAR(14) PRIMARY KEY
    );
    DECLARE @sAgentLstAllTemp TABLE 
    (
    	wAgentCodeIn VARCHAR(14) PRIMARY KEY
    );
    DECLARE @sAgentLstSrcTemp TABLE 
    (
    	wAgentCodeIn VARCHAR(14) PRIMARY KEY
    );	    
	DECLARE @sSettleItemSet TABLE 
    (
		wRid BIGINT,
		wCompNo INT,
    	wAgentCodeIn VARCHAR(14),
    	wAgentCode NVARCHAR(20) NULL,
    	wAgentCName NVARCHAR(30),
		wAgentCode_Display NVARCHAR(40),
    	wPeriodCodeIn VARCHAR(14)		
    );	        
	DECLARE @sLineGrpLst TABLE
    (
        wLineGrp NVARCHAR(10)
    );    
    --------------------------------------------------------------------------------------
	Declare @sSrcAgentCName NVARCHAR(50), @sSrcAgentEName NVARCHAR(50), @sAgentCnt INT, @sYearMth VARCHAR(6)
	Declare @sOpenDateFrStr VARCHAR(8), @sOpenDateToStr VARCHAR(8)
	DECLARE @sIsAllSelectModeCompNo VARCHAR(1), @sIsMacauCompNo VARCHAR(1)
	SET @sSrcAgentCName = (CASE WHEN @pAgentCName != '' THEN '%'+@pAgentCName+'%' ELSE '' END)
	SET @sSrcAgentEName = (CASE WHEN @pAgentEName != '' THEN '%'+@pAgentEName+'%' ELSE '' END)
	SET @sOpenDateFrStr = convert(VARCHAR(8), @pOpenFrDate, 112)
	SET @sOpenDateToStr = convert(VARCHAR(8), @pOpenToDate, 112)
	SET @sYearMth = @pYearMth--dbo.fnGetPeriodCodeInYearMth(@pPeriodCodeIn, 'N', 'N');
	SET @sIsAllSelectModeCompNo = (CASE WHEN (SELECT count(*) FROM dbo.fnGetCompRollMode() WHERE wCompNo=@pCompNo AND wAllSelectMode='1') >0 THEN 'Y' ELSE 'N' END)
	SET @sIsMacauCompNo = (CASE WHEN (SELECT count(*) FROM mCompany WHERE wCompNo=@pCompNo and wLocationGrp = 'mac01') >0 THEN 'Y' ELSE 'N' END)
	----

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchSettleItemSet VARCHAR(1),
				@sUseArchSettleItemSetLevel VARCHAR(1);

		SET @sTable = 'eSettleItemSetV2';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchSettleItemSet OUTPUT;	--varchar(1)

		SET @sTable = 'eSettleItemSetLevel';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchSettleItemSetLevel OUTPUT;	--varchar(1)

	--------------------------------------------------------------------------------------
	Declare @sInclude smallint
	---
	IF (@pLineGrp = '')
	BEGIN
		SET @sInclude = 0;
		INSERT INTO @sLineGrpLst
			SELECT wLineGrp FROM dbo.fnSettleExcludeLineGrp('', @sYearMth, '') WHERE wLineGrp != '';
	END
	ELSE
	BEGIN
		SET @sInclude = 1;
		INSERT INTO @sLineGrpLst SELECT @pLineGrp
	END	
--select * FROM @sLineGrpLst
	--------------------------------------------------------------------------------------
	-- Get Search Agent
	IF (@pAgentCodeIn != '' Or @pAgentCName != '' Or @pAgentEName != '' Or @pTel != '' Or @pLang != '' Or @pOpenFrDate is not null)
	BEGIN 				
		-- Find Filter Agent
		INSERT INTO @sAgentLstSrcTemp 
			SELECT wAgentCodeIn FROM mAgent m
				Left Join @sLineGrpLst g ON g.wLineGrp In (m.wLineGrp, m.wViewGrp)
				WHERE wType In ('agent', 'SYS') And (@pType = 'D' Or ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))) And
						(@pAgentCodeIn ='' Or (@pAgentCodeIn !='' And wAgentCodeIn = @pAgentCodeIn)) And
						(@pAgentCName ='' Or (@pAgentCName !='' And wCName like '%'+@pAgentCName+'%')) And
						(@pAgentEName ='' Or (@pAgentEName !='' And wEName like '%'+@pAgentEName+'%')) And
						(@pTel ='' Or (@pTel !='' And wTel like '%'+@pTel+'%')) And
						(@pLang ='' Or (@pLang !='' And (wLang1 = @pLang Or wLang2 = @pLang))) And
						(@pOpenFrDate is null Or (@pOpenFrDate is not null And convert(VARCHAR(8), wCreateDate, 112) between @sOpenDateFrStr and @sOpenDateToStr))								
		-- Search Agent Result
		INSERT INTO @sAgentLstTemp SELECT wAgentCodeIn FROM @sAgentLstSrcTemp
	END
	ELSE
	BEGIN
		SET @pAgentSrcMode = 99;
		IF (@pType = 'I')
		BEGIN
			-- Get All SettleItemSet
			WITH cteAllSettleItemSet AS (
			    SELECT RowID, wRollTypeCode, wType, wEffectYearMth, wExpireYearMth, wPeriodCodeIn, wAgentCodeIn, wCompNo, wLineGrp FROM dbo.eSettleItemSetV2 AS esis
			    UNION ALL
			    SELECT RowID, wRollTypeCode, wType, wEffectYearMth, wExpireYearMth, wPeriodCodeIn, wAgentCodeIn, wCompNo, wLineGrp FROM arch.vwSettleItemSetV2 AS vsis WHERE @sUseArchSettleItemSet = 'Y'
		     )
			INSERT INTO @sSettleItemSet
				SELECT  s.RowID, s.wCompNo, s.wAgentCodeIn, '', '', '', wPeriodCodeIn
					FROM cteAllSettleItemSet s
					inner Join mAgent m ON m.wAgentCodeIn = s.wAgentCodeIn
					Left Join @sLineGrpLst g ON g.wLineGrp In (m.wLineGrp, m.wViewGrp)
					WHERE s.wCompNo = @pCompNo And s.wEffectYearMth <= @sYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @sYearMth)	
						   And (@pRollTypeCode = 'A' or s.wRollTypeCode = @pRollTypeCode)	
						   And (@pType ='' Or (s.wType != 'D' And s.wType = @pType) Or (s.wType = 'D' And s.wLineGrp = @pLineGrp))
						   And (s.wType ='D' or (@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
		END
		ELSE
		BEGIN
			-- Get All SettleItemSet
			WITH cteAllSettleItemSet AS (
			    SELECT RowID, wRollTypeCode, wType, wEffectYearMth, wExpireYearMth, wPeriodCodeIn, wAgentCodeIn, wCompNo, wLineGrp FROM dbo.eSettleItemSetV2 AS esis
			    UNION ALL
			    SELECT RowID, wRollTypeCode, wType, wEffectYearMth, wExpireYearMth, wPeriodCodeIn, wAgentCodeIn, wCompNo, wLineGrp FROM arch.vwSettleItemSetV2 AS vsis WHERE @sUseArchSettleItemSet = 'Y'
		     )
			INSERT INTO @sSettleItemSet
				SELECT  s.RowID, s.wCompNo, s.wAgentCodeIn, '', '', '', wPeriodCodeIn
					FROM cteAllSettleItemSet s
					WHERE s.wCompNo = @pCompNo And s.wEffectYearMth <= @sYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @sYearMth)	
						   And (@pRollTypeCode = 'A' or s.wRollTypeCode = @pRollTypeCode)	
						   And (@pType ='' Or (s.wType != 'D' And s.wType = @pType) Or (s.wType = 'D' And s.wLineGrp = @pLineGrp))
		END	
	END
--SELECT * FROM @sSettleItemSet
	----------------------------------------------------------------------------------------------------------	
	IF (@pAgentSrcMode = 0)
	BEGIN
		-- Find Below Line
		WITH cteAllSettleItemSetLevel AS (
			 SELECT wAgentCodeIn, wEffectYearMth, wExpireYearMth, wLvlAgentCodeIn, wType FROM dbo.eSettleItemSetLevel AS esisl
			 UNION ALL
			 SELECT wAgentCodeIn, wEffectYearMth, wExpireYearMth, wLvlAgentCodeIn, wType FROM arch.vwSettleItemSetLevel AS vsisl WHERE @sUseArchSettleItemSetLevel = 'Y'
		)
		INSERT INTO @sAgentLstAllTemp
			SELECT DISTINCT t.wAgentCodeIn
			FROM
			(
				SELECT sd.wAgentCodeIn FROM @sAgentLstTemp t inner join cteAllSettleItemSetLevel sd ON t.wAgentCodeIn=sd.wLvlAgentCodeIn
				WHERE wType = 'AGENT' And wEffectYearMth <= @sYearMth And (wExpireYearMth='' or wExpireYearMth>= @sYearMth)
			) t	
	END
	ELSE IF (@pAgentSrcMode = 1)
	BEGIN
		 --Find Filter Agent Only
		 INSERT INTO @sAgentLstAllTemp
				SELECT DISTINCT wAgentCodeIn FROM @sAgentLstTemp					
	END
--select * FROM @sagentLstAlltemp	
	----------------------------------------------------------------------------------------------------------	
	---- Get SetteItemSet Setting & Agent Info
	IF (@pAgentSrcMode != 99)
	BEGIN
		---- eSettletItemSet
		WITH cteAllSettleItemSet AS (
			 SELECT RowID, wRollTypeCode, wType, wEffectYearMth, wExpireYearMth, wPeriodCodeIn, wAgentCodeIn, wCompNo FROM dbo.eSettleItemSetV2 AS esis
			 UNION ALL
			 SELECT RowID, wRollTypeCode, wType, wEffectYearMth, wExpireYearMth, wPeriodCodeIn, wAgentCodeIn, wCompNo FROM arch.vwSettleItemSetV2 AS vsis WHERE @sUseArchSettleItemSet = 'Y'
		)
		INSERT INTO @sSettleItemSet
			SELECT s.RowID, s.wCompNo, s.wAgentCodeIn, '', '', '', wPeriodCodeIn
				FROM @sAgentLstAllTemp t 
				inner join cteAllSettleItemSet s ON t.wAgentCodeIn = s.wAgentCodeIn
				WHERE s.wCompNo = @pCompNo And s.wEffectYearMth <= @sYearMth And (s.wExpireYearMth='' or s.wExpireYearMth>= @sYearMth)	
				   And (@pRollTypeCode = 'A' or s.wRollTypeCode = @pRollTypeCode)
	END
--select * FROM @sSettleItemSet
	---- Get Agent Name
	Update s Set wAgentCode = m.wAgentCode, wAgentCName = m.wCName, wAgentCode_Display = m.wAgentCode_Display
		FROM @sSettleItemSet s inner Join mAgent m ON m.wAgentCodeIn = s.wAgentCodeIn
	DELETE s FROM @sSettleItemSet s WHERE wAgentCode = '';
--select * FROM @sSettleItemSet;RETURN
	--
	-- Get Record base ON Period
	WITH cteAllSettleItemSet AS (
		 SELECT RowID, wRollTypeCode, wType, wSettleType, wPeriodCodeIn, wAgentCodeIn, wCompNo, wDrinkPeriod, wDrinkStatus,
		 wCurrCode, wFxRate, wUpdBy FROM dbo.eSettleItemSetV2 AS esis
		 UNION ALL
		 SELECT RowID, wRollTypeCode, wType, wSettleType, wPeriodCodeIn, wAgentCodeIn, wCompNo, wDrinkPeriod, wDrinkStatus,
		 wCurrCode, wFxRate, wUpdBy FROM arch.vwSettleItemSetV2 AS vsis
	),
	cteData
	AS(
		SELECT sis.RowID, sis.wCompNo, sis.wPeriodCodeIn, sis.wRollTypeCode AS wRollTypeCode, sis.wSettleType, sis.wType, sis.wAgentCodeIn, 
				sis.wDrinkPeriod, sis.wDrinkStatus AS wDrinkStatus, 0 AS wConfirm,sis.wCurrCode,sis.wFxRate,
				sd.wAgentCode AS wAgentCode, 
				(CASE WHEN @sIsAllSelectModeCompNo='N' 
						THEN 
						case when @sIsMacauCompNo='N' then
							sd.wAgentCName 
						else 
							sd.wAgentCName + ' (' + sis.wCurrCode + ') ' end
						--ELSE sd.wAgentCName +' ('+	(CASE WHEN isnull(sis.wPlayType,'')='TEL' THEN N'電投' WHEN isnull(sis.wPlayType,'')='LIVE' THEN N'現場' ELSE '' END)
						--				+','+	sis.wChipCode +',' + sis.wCurrCode + ')'
						ELSE sd.wAgentCName +' (' + sis.wCurrCode + ')'
						END) AS wAgentCName, 
				(CASE WHEN @sIsAllSelectModeCompNo='N' 
						THEN 
						case when @sIsMacauCompNo='N' then
							c.wCName 
						else 
							c.wCName + ' (' + sis.wCurrCode + ') ' end
						--ELSE c.wCName +' ('+	(CASE WHEN isnull(sis.wPlayType,'')='TEL' THEN N'電投' WHEN isnull(sis.wPlayType,'')='LIVE' THEN N'現場' ELSE '' END)
						--				+','+	sis.wChipCode +',' + sis.wCurrCode +')'
						ELSE c.wCName +' ('+ sis.wCurrCode +')'
						END)  AS wCompCName, 
				sd.wAgentCode_Display,
				p.wCName AS wUpdCName
			FROM @sSettleItemSet sd
			Left Join cteAllSettleItemSet sis ON sis.RowID = sd.wRID
			Left Join mCompany c ON c.wCompNo = sis.wCompNo
			Left Join mUsr p ON p.RowId = sis.wUpdBy
			WHERE sd.wAgentCodeIn is not null 
				And (@pType ='' Or (@pType !='' And sis.wType = @pType))
				And (@pStatus ='' Or (@pStatus !='' And sis.wDrinkStatus = @pStatus))
				And (@pDrinkPeriod = -1 or (@pDrinkPeriod !=-1 And sis.wDrinkPeriod = @pDrinkPeriod))
		--And (@pAgentSrcMode=0 or (@pAgentSrcMode=1 And sis.wAgentCodeIn = @pAgentCodeIn)) 
		--And (sis.wAgentCodeIn is not null and a.wAgentCode is not null) 
		--Order by sd.wAgentCode
		
		),
		cteCnt 
		AS(
			SELECT COUNT(RowID) AS wCnt
			FROM cteData cd
		)
		SELECT * 
		FROM cteData cd,
			cteCnt  cc
		ORDER BY wAgentCode ASC
		OFFSET @pPageSize * (@pPageNum - 1) ROWS
		FETCH NEXT @pPageSize ROWS ONLY
END

GO
