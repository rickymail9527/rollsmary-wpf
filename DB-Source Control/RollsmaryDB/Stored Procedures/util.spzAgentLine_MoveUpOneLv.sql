SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [util].[spzAgentLine_MoveUpOneLv]
    (
      /* Preview

		---- change [XX6] 's downline from upper [XX6] to [XX組]
		Declare @sDtlRtn int, @sDtlErrMessage nvarchar(2000)
		exec [util].[spzAgentLine_MoveUpOneLv] N'XX6', N'XX64338', '201707', 'N', 'Y', @sDtlRtn output, @sDtlErrMessage output
		select @sDtlRtn, @sDtlErrMessage			
		-------------------------------------------------------------------------------------
		select wAgentCodeIn, wAgentCode, wAgentCode_Display, wAgentCode_Old, wAgentCode_Src, wGroupNo, wSort1, wSort2, wShareGrp, wLineGrp, wAgentLevel, wShareLevel, wAllLevelAgentCodeIn
			From mAgent a
			Where (wAgentCodeIn In (select wAgentCodeIn from mAgentLevel where wLvlAgentCodeIn='9500026263' And wExpireYearMth='')
				or wUpLvlAgentCodeIn In (select wAgentCodeIn from mAgentLevel where wLvlAgentCodeIn='9500026263' And wExpireYearMth=''))		
		-------
		select v.*, b.wAgentCode_Display from mAgentLevel v
			inner join magent b on b.wAgentCodeIn=v.wLvlAgentCodeIn
			where v.wAgentCodeIn In ('1900028884') and wExpireYearMth='' 
			Order by v.wAgentCodeIn, v.wAgentLevel
	*/ @pAgentCode_Line NVARCHAR(20) ,			-- Agent Code	
	  @pAgentCode NVARCHAR(20) ,			-- Agent Code	
      @pEffYearMth VARCHAR(6) ,				-- 201309	
      @pPreview NVARCHAR(1) ,				-- Preview (Y-View, N-Update db)	
	  @pIsDetail VARCHAR(1) = 'N',
      @pRtn INT OUTPUT ,
      @pErrMessage NVARCHAR(2000) OUTPUT
    )
AS
BEGIN
    SET NOCOUNT ON; 
	--Create table #sAgentList
 --   (
	--	wRid int identity(1,1) primary key,
	--	wOldGroupNo nvarchar(15),
	--	wOldAgentNo nvarchar(20),
	--	wOldAgentCode nvarchar(20),
	--	wOldAgentDuplicate int,
	--	wOldAgentCodeUpper nvarchar(20),	 
	--	wNewGroupNo nvarchar(15),
	--	wNewAgentNo nvarchar(20),
	--	wNewAgentCode nvarchar(20),		
	--	wNewAgentDuplicate int,
	--	wNewAgentCodeUpper nvarchar(20),	
	--	wNewShareLevel int,
	--	wNewAgentLevel int,
	--	wEffYearMth varchar(6),
	--	wAgentCodeIn varchar(14),
	--	wAgentCodeInUpper varchar(14),
	--	wStatus varchar(2)
	--	UNIQUE Clustered (wNewAgentLevel, wRid)
 --   );
	 CREATE TABLE #sAgentLevel_INS (
		[RowID] [bigint] NOT NULL IDENTITY(1,1) PRIMARY KEY,
		[wAgentCodeIn] [varchar](14) NOT NULL,
		[wAgentLevel] [int] NOT NULL,
		[wLvlAgentCodeIn] [varchar](14) NOT NULL,
		[wType] [varchar](10) NULL,
		[wEffectYearMth] [varchar](6) NULL DEFAULT (''),
		[wExpireYearMth] [varchar](6) NULL DEFAULT (''),
		[wIsShareGrp] [char](1) NULL DEFAULT ('N'),
		[wShareLevel] [int] NULL,
		[wGroupHasCapital] [bit] NULL DEFAULT ((0)), 
		[wAgentCodeIn_Process] [varchar](14) NOT NULL,
		[wProcessType] [varchar](5) NOT NULL
	)

	CREATE TABLE #sSettleItemSetLevel_INS (
		[RowID] [bigint] NOT NULL IDENTITY(1,1) PRIMARY KEY,
		[wAgentCodeIn] [varchar](14) NOT NULL,
		[wLvlAgentCodeIn] [varchar](14) NOT NULL,
		[wAgentLevel] [int] NOT NULL,
		[wType] [varchar](6) NULL,
		[wEffectYearMth] [varchar](6) NULL,
		[wExpireYearMth] [varchar](6) NULL,
		[wIsShareGrp] [char](1) NULL,
		[wShareLevel] [int] NULL,
		[wAgentCodeIn_Process] [varchar](14) NOT NULL,
		[wAgentCodeIn_CompRelate] [varchar](14) NOT NULL,
		[wProcessType] [varchar](5) NOT NULL
	)

	CREATE TABLE #sSettleItemSet_INS (
		[RowID] [bigint] NOT NULL IDENTITY(1,1) PRIMARY KEY,
		[wItemSetCodeIn] [varchar](14) NOT NULL,
		[wCompNo] [int] NOT NULL,
		[wPeriodCodeIn] [varchar](14) NOT NULL,
		[wChipCode] [varchar](10) NOT NULL DEFAULT (''),
		[wSettleType] [varchar](10) NOT NULL,
		[wType] [varchar](5) NULL,
		[wAgentCodeIn] [varchar](14) NULL,
		[wCompCodeIn] [varchar](10) NULL,
		[wCompCommRate] [numeric](18, 4) NULL,
		[wCompDrinkRate] [numeric](18, 4) NULL,
		[wRollTypeCode] [varchar](5) NULL,
		[wDrinkToCashRate] [numeric](18, 4) NULL,
		[wDrinkPeriod] [int] NULL DEFAULT ((0)),
		[wDrinkStatus] [char](1) NULL,
		[wUpdBy_Drink] [bigint] NOT NULL,
		[wUpdDt_Drink] [datetime2](7) NOT NULL,
		[wEffectYearMth] [varchar](6) NULL DEFAULT (''),
		[wExpireYearMth] [varchar](6) NULL DEFAULT (''),
		[wDrinkToCashRate_Share] [numeric](18, 4) NULL DEFAULT ((0)),
		[wLineGrp] [nvarchar](10) NULL DEFAULT (''),
		[wCurrCode] [varchar](3) NULL,
		[wFxRate] [numeric](12, 6) NULL,
		[wSettleCurrCode] [varchar](3) NULL,
		[wRemark] [nvarchar](100) NULL,
		[wPlayType] [varchar](10) NULL,
		[wCageCodeIn] [varchar](14) NOT NULL DEFAULT (''),
		---
		[wAgentCodeIn01] [varchar](14) NULL,
		[wAgentCodeIn02] [varchar](14) NULL,
		[wAgentCodeIn03] [varchar](14) NULL,
		[wAgentCodeIn04] [varchar](14) NULL,
		[wAgentCodeIn05] [varchar](14) NULL,
		[wAgentCodeIn06] [varchar](14) NULL,
		[wAgentCodeIn07] [varchar](14) NULL,
		[wAgentCodeIn08] [varchar](14) NULL,
		[wAgentCodeIn09] [varchar](14) NULL,
		[wAgentCodeIn10] [varchar](14) NULL,
		[wIntroducerCodeIn01] [varchar](14) NULL,
		[wIntroducerCodeIn02] [varchar](14) NULL,
		[wRewardsCodeIn01] [varchar](14) NULL,
		---	
		[wCommRate01] [numeric](18, 4) NULL,
		[wCommRate02] [numeric](18, 4) NULL,
		[wCommRate03] [numeric](18, 4) NULL,
		[wCommRate04] [numeric](18, 4) NULL,
		[wCommRate05] [numeric](18, 4) NULL,
		[wCommRate06] [numeric](18, 4) NULL,
		[wCommRate07] [numeric](18, 4) NULL,
		[wCommRate08] [numeric](18, 4) NULL,
		[wCommRate09] [numeric](18, 4) NULL,
		[wCommRate10] [numeric](18, 4) NULL,
		[wIntroCommRate01] [numeric](18, 4) NULL,
		[wIntroCommRate02] [numeric](18, 4) NULL,
		[wRewardsCommRate01] [numeric](18, 4) NULL,
		---
		[wDrinkRate01] [numeric](18, 4) NULL,
		[wDrinkRate02] [numeric](18, 4) NULL,
		[wDrinkRate03] [numeric](18, 4) NULL,
		[wDrinkRate04] [numeric](18, 4) NULL,
		[wDrinkRate05] [numeric](18, 4) NULL,
		[wDrinkRate06] [numeric](18, 4) NULL,
		[wDrinkRate07] [numeric](18, 4) NULL,
		[wDrinkRate08] [numeric](18, 4) NULL,
		[wDrinkRate09] [numeric](18, 4) NULL,
		[wDrinkRate10] [numeric](18, 4) NULL,
		[wIntroDrinkRate01] [numeric](18, 4) NULL,
		[wIntroDrinkRate02] [numeric](18, 4) NULL,
		[wRewardsDrinkRate01] [numeric](18, 4) NULL,
		---		
		[wAgentLevel01] [int] NULL,
		[wAgentLevel02] [int] NULL,
		[wAgentLevel03] [int] NULL,
		[wAgentLevel04] [int] NULL,
		[wAgentLevel05] [int] NULL,
		[wAgentLevel06] [int] NULL,
		[wAgentLevel07] [int] NULL,
		[wAgentLevel08] [int] NULL,
		[wAgentLevel09] [int] NULL,
		[wAgentLevel10] [int] NULL,
		---
		[wStatus] [char](1) NULL,
		[wUpdBy] [bigint] NOT NULL,
		[wUpdDt] [datetime2](7) NOT NULL,
		---		
		[wAgentCodeIn_Process] [varchar](14) NOT NULL,
		[wAgentCodeIn_CompRelate] [varchar](14) NOT NULL,		
		[wNew_AgentLevel] [int] NOT NULL,
		[wProcessType] [varchar](5) NOT NULL,
		[wOrg_ExpireYearMth] [varchar](6) NULL DEFAULT ('')
	)

 PRINT '#01-Start:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))
	BEGIN TRY
		----------------------------------------------------------------------------------------------
		DECLARE @sPrvYearMth varchar(6)	
		DECLARE @sAgentCodeIn varchar(14)
		SET @sPrvYearMth = Convert(varchar(6),DATEADD(month, -1, CONVERT(dateTime, Left(@pEffYearMth,4)+'/'+Right(@pEffYearMth,2)+'/01')), 112);
		--
		SET @sAgentCodeIn = '';
		IF (@pAgentCode != '') BEGIN
			SET @sAgentCodeIn = ISNULL((SELECT wAgentCodeIn FROM dbo.mAgent Where wType='AGENT' AND wStatus!='T' AND (wAgentCode=@pAgentCode Or wAgentCode_Old=@pAgentCode Or wAgentCode_Src=@pAgentCode)),'');
			IF (@sAgentCodeIn = '') BEGIN
				SET @pRtn = 1;
				SET @pErrMessage = @pAgentCode + ' Not Found';
				RAISERROR (@pErrMessage, 11, 1);
				RETURN;
			END
		END

--SELECT 1, @sPrvYearMth

		----------------------------------------------------------------------------------------------
		-- Checking
		IF ( LEN(@pEffYearMth) <> 6 )
		BEGIN
			SET @pRtn = 1;
			SET @pErrMessage = '@pYearMth Not Valid';
			RAISERROR (@pErrMessage, 11, 1);
			RETURN;
		END;

		----------------------------------------------------------------------------------------------
		-- Get Comp Relate List
		SELECT 'Y' AS wIsCompRelate, wAgentCodeIn
			INTO #sAgentCompRelateList
			FROM dbo.mAgent
			WHERE wType = 'Agent'
				AND wStatus != 'T'
				AND wAgentCode_Old IN ( N'XX1', N'XX2', N'XX3', N'XX4', N'XX5',
										N'XX6', N'XX7', N'XX8', N'XX9', N'JJ1',
										N'JJ2', N'JJ5', N'ZZ2', N'ZZ4', N'ZZ5',
										N'ZZ7', N'ZZ9', N'EO1', N'EO2', N'EO3',
										N'EO4',
										N'AA1' );

		INSERT INTO #sAgentCompRelateList
		SELECT 'N' AS wIsCompRelate, wAgentCodeIn        
			FROM dbo.mAgent
			WHERE wType = 'Agent'
				AND wStatus != 'T'
				AND wAgentCode_Old IN ( N'EB1', N'EE1', N'XX12', N'JJ3', N'EEO1',
										N'JJS1', N'XXXO1', N'ZZ1', N'ZZ3', N'ZZS1',
										N'XBD1', N'EO5', N'EO8');
		----------------------------------------------------------------------------------------------
		-- Get Process Agent List
		SELECT wAgentCode, wAgentCodeIn, wUpLvlAgentCodeIn, wAgentLevel, wGroupNo,
					wIsShareGrp, wShareLevel, wStatus
			INTO #sAgentProcessList
			FROM dbo.mAgent Where 1<>1

		IF (@pAgentCode_Line != '') BEGIN
			INSERT INTO #sAgentProcessList
			SELECT wAgentCode, wAgentCodeIn, wUpLvlAgentCodeIn, wAgentLevel, wGroupNo,
					wIsShareGrp, wShareLevel, wStatus
				FROM dbo.mAgent
				WHERE ( wAgentCode = @pAgentCode_Line
						OR wAgentCode_Src = @pAgentCode_Line
						OR wAgentCode_Old = @pAgentCode_Line
					  )
					AND wType = 'AGENT'
					AND wStatus != 'T';
		END
		ELSE BEGIN
			/* 201707
				INSERT INTO #sAgentProcessList
				SELECT wAgentCode, wAgentCodeIn, wUpLvlAgentCodeIn, wAgentLevel, wGroupNo,
						wIsShareGrp, wShareLevel, wStatus
					FROM dbo.mAgent
					WHERE  
						wAgentCode_Old IN ( N'XX1', N'XX2', N'XX3', N'XX4', N'XX5',
											N'XX6', N'XX7', N'XX8', N'XX9', N'JJ1',
											N'JJ2', N'JJ5', N'ZZ2', N'ZZ4', N'ZZ5',
											N'ZZ7', N'ZZ9', N'EO1', N'EO2', N'EO3',
											N'EO4',
											N'EB1', N'EE1', N'XX12', N'JJ3', N'EEO1',
											N'JJS1', N'XXXO1', N'ZZ1', N'ZZ3', N'ZZS1',
											N'XBD1', N'EO5', N'EO8' )
						AND wType = 'AGENT'
						AND wStatus != 'T';
			*/
			/* 201801
				INSERT INTO #sAgentProcessList
				SELECT wAgentCode, wAgentCodeIn, wUpLvlAgentCodeIn, wAgentLevel, wGroupNo,
						wIsShareGrp, wShareLevel, wStatus
					FROM dbo.mAgent
					WHERE  
						wAgentCode_Old IN ( N'AA1')
						AND wType = 'AGENT'
						AND wStatus != 'T';
			*/
			SET @pRtn = 1;
			SET @pErrMessage = '@pAgentCode_Line Missing';
			RAISERROR (@pErrMessage, 11, 1);
			RETURN;
		END

-- SELECT 1, * FROM #sAgentProcessList;
		----------------------------------------------------------------------------------------------
		-- Get All Related Agent
		SELECT p.wAgentCodeIn AS wAgentCodeIn_Process,
				( CASE WHEN r.wAgentCodeIn IS NULL THEN 'N'
					   ELSE r.wIsCompRelate
				  END ) AS wIsCompRelate, 
				( CASE WHEN r.wAgentCodeIn IS NULL THEN ''
					   ELSE r.wAgentCodeIn
				  END ) AS wAgentCodeIn_CompRelate, 
				a.wAgentCodeIn,
				a.wAgentCode_Display, a.wCName, a.wAgentLevel, a.wSort1, a.wSort2,
				a.wSort3, a.wType, a.wStatus,
				( a.wAgentLevel - 1 ) AS wNew_AgentLevel,
				( CASE WHEN ( a.wAgentLevel - 1 ) = p.wAgentLevel
					   THEN p.wUpLvlAgentCodeIn
					   ELSE a.wUpLvlAgentCodeIn
				  END ) AS wNew_UpLvlAgentCodeIn,
				REPLACE(a.wAllLevelAgentCodeIn, p.wAgentCodeIn + '|', '') AS wNew_AllLevelAgentCodeIn
			INTO #sAgentList
			FROM dbo.mAgentLevel v
				INNER JOIN #sAgentProcessList p ON p.wAgentCodeIn = v.wLvlAgentCodeIn
				INNER JOIN dbo.mAgent a ON a.wAgentCodeIn = v.wAgentCodeIn
				LEFT JOIN #sAgentCompRelateList r ON r.wAgentCodeIn = p.wAgentCodeIn
			WHERE v.wAgentCodeIn != v.wLvlAgentCodeIn
				AND v.wExpireYearMth = ''
				AND a.wType = 'AGENT'
				AND (@sAgentCodeIn = '' Or a.wAgentCodeIn = @sAgentCodeIn)

		-- Get All Related Auth
		INSERT INTO #sAgentList
				SELECT al.wAgentCodeIn_Process AS wAgentCodeIn_Process,
						'' AS wIsCompRelate, '' AS wAgentCodeIn_CompRelate, a.wAgentCodeIn,
						a.wAgentCode_Display, a.wCName, a.wAgentLevel, a.wSort1,
						a.wSort2, a.wSort3, a.wType, a.wStatus,
						( a.wAgentLevel - 1 ) AS wNew_AgentLevel,
						a.wUpLvlAgentCodeIn AS wNew_UpLvlAgentCodeIn,
						( al.wNew_AllLevelAgentCodeIn + a.wAgentCodeIn + '|' ) AS wNew_AllLevelAgentCodeIn
					FROM dbo.mAgent a
						INNER JOIN #sAgentList al ON al.wAgentCodeIn = a.wUpLvlAgentCodeIn AND al.wType = 'AGENT'
					WHERE a.wType = 'AUTH';

	--select 2, * from #sAgentList Order by wAgentCodeIn_Process, wSort1, wSort2, wSort3, wType 
	PRINT '#02-Process:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))
		----------------------------------------------------------------------------------------------
		DECLARE @sCompNoMain int = 10
		DECLARE @sRecCount int, @sRID bigint, @sStartRID bigint
		DECLARE @sNow datetime2;

		-----------------------------------------------------------------------
		-- Process
		IF (@pPreview = 'Y' AND @pIsDetail = 'N')
		BEGIN
			SELECT *
				FROM #sAgentList
				ORDER BY wAgentCodeIn_Process, wSort1, wSort2, wSort3, wType; 
		END;
		ELSE IF ((@pPreview = 'Y' AND @pIsDetail = 'Y') Or @pPreview = 'N')
		BEGIN
			----------------------------------------------
			-- mAgentLevel
			-- Update/Del Current AgentLevel
			SELECT COALESCE(v.RowID, NULL) as RowID, v.wAgentCodeIn, COALESCE(v.wAgentLevel,NULL) as wAgentLevel, COALESCE(v.wLvlAgentCodeIn,NULL) as wLvlAgentCodeIn, 
					v.wType, v.wEffectYearMth, @sPrvYearMth as wExpireYearMth, v.wIsShareGrp, v.wShareLevel, v.wGroupHasCapital, 
					s.wAgentCodeIn_Process, (CASE WHEN v.wEffectYearMth = @pEffYearMth THEN 'DEL' ELSE 'EDIT' END) AS wProcessType --, @sPrvYearMth AS wNew_ExpireYearMth			
				INTO #sAgentLevel
				FROM dbo.mAgentLevel v
					INNER JOIN #sAgentList s ON s.wAgentCodeIn = v.wAgentCodeIn
				WHERE v.wEffectYearMth <= @pEffYearMth AND v.wExpireYearMth = ''

			-- Create New AgentLevel (Move up one level)
			INSERT INTO #sAgentLevel_INS
				SELECT al.wAgentCodeIn, (CASE WHEN al.wAgentLevel >2 THEN al.wAgentLevel -1 ELSE al.wAgentLevel END) AS wAgentLevel, al.wLvlAgentCodeIn, 
						al.wType, @pEffYearMth AS wEffectYearMth, '' AS wExpireYearMth, al.wIsShareGrp, al.wShareLevel, al.wGroupHasCapital, 
						al.wAgentCodeIn_Process, 'INS' AS wProcessType --, '' AS wNew_ExpireYearMth				
					FROM #sAgentLevel al
					WHERE al.wProcessType IN ('EDIT', 'DEL') AND al.wLvlAgentCodeIn <> al.wAgentCodeIn_Process

	PRINT '#03-#sAgentLevel (ALL) Done:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))
			----------------------------------------------
			-- eSettleItemSetLevel
			-- Update/Del Current SettleItemSetLevel
			;WITH cteAllSettleItemSetLevel AS (
				 SELECT RowID, wAgentCodeIn, wEffectYearMth, wExpireYearMth, wLvlAgentCodeIn, wType, wIsShareGrp, wAgentLevel, wShareLevel FROM dbo.eSettleItemSetLevel AS esisl
				 --UNION ALL
				 --SELECT wAgentCodeIn, wEffectYearMth, wExpireYearMth, wLvlAgentCodeIn, wType, wIsShareGrp, wShareLevel FROM arch.vwSettleItemSetLevel AS vsisl
			)
			SELECT COALESCE(v.RowID, NULL)  as RowID,  v.wAgentCodeIn, v.wLvlAgentCodeIn, COALESCE(v.wAgentLevel, NULL)  as wAgentLevel, 
					v.wType, v.wEffectYearMth, @sPrvYearMth as wExpireYearMth, v.wIsShareGrp, v.wShareLevel,
					s.wAgentCodeIn_Process, s.wAgentCodeIn_CompRelate, (CASE WHEN v.wEffectYearMth = @pEffYearMth THEN 'DEL' ELSE 'EDIT' END) AS wProcessType --, @sPrvYearMth AS wNew_ExpireYearMth			
				INTO #sSettleItemSetLevel
				FROM cteAllSettleItemSetLevel v
					INNER JOIN #sAgentList s ON s.wAgentCodeIn = v.wAgentCodeIn
				WHERE v.wEffectYearMth <= @pEffYearMth AND v.wExpireYearMth = ''

	PRINT '#04-#sSettleItemSetLevel (DEL,EDIT) Done:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))

			-- Create New SettleItemSetLevel (Move up one level)
			INSERT INTO #sSettleItemSetLevel_INS
				SELECT al.wAgentCodeIn, al.wLvlAgentCodeIn, (CASE WHEN al.wType = 'AGENT' AND al.wAgentLevel >2 THEN al.wAgentLevel -1 ELSE al.wAgentLevel END) AS wAgentLevel, 
						al.wType, @pEffYearMth AS wEffectYearMth, '' AS wExpireYearMth, al.wIsShareGrp, al.wShareLevel,
						al.wAgentCodeIn_Process, al.wAgentCodeIn_CompRelate, 'INS' AS wProcessType --, '' AS wNew_ExpireYearMth				
					FROM #sSettleItemSetLevel al
					WHERE al.wProcessType IN ('EDIT', 'DEL') AND al.wLvlAgentCodeIn <> al.wAgentCodeIn_Process
				UNION ALL
				SELECT al.wAgentCodeIn, al.wAgentCodeIn_CompRelate, 99 AS wAgentLevel, 'INTRO2' AS wType, 
						@pEffYearMth AS wEffectYearMth, '' AS wExpireYearMth, '' AS wIsShareGrp, al.wShareLevel,
						al.wAgentCodeIn_Process, al.wAgentCodeIn_CompRelate, 'INS' AS wProcessType --, '' AS wNew_ExpireYearMth				
					FROM #sSettleItemSetLevel al
					WHERE al.wProcessType IN ('EDIT', 'DEL') AND al.wLvlAgentCodeIn = al.wAgentCodeIn AND al.wAgentCodeIn_CompRelate <> ''

	PRINT '#05-#sSettleItemSetLevel (INS) Done:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))
			----------------------------------------------
			-- eSettleItemSet
			-- Update/Del Current eSettleItemSet
			;WITH cteAllSettleItemSet AS (
				 SELECT
					RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, wCompCommRate, wCompDrinkRate, wRollTypeCode,
					wDrinkToCashRate, wDrinkPeriod, wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, wDrinkToCashRate_Share, wLineGrp, wCurrCode,
					wFxRate, wSettleCurrCode, wRemark, wPlayType, wCageCodeIn, wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06,
					wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02, wRewardsCodeIn01, wCommRate01, wCommRate02, wCommRate03,
					wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, wIntroCommRate01, wIntroCommRate02, wRewardsCommRate01, wDrinkRate01, wDrinkRate02,
					wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02, wRewardsDrinkRate01,
					wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10,
					wStatus, wUpdBy, wUpdDt
				 FROM dbo.eSettleItemSet AS esis
				 --UNION ALL
				 --SELECT  
					--RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, wCompCommRate, wCompDrinkRate, wRollTypeCode,
					--wDrinkToCashRate, wDrinkPeriod, wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, wDrinkToCashRate_Share, wLineGrp, wCurrCode,
					--wFxRate, wSettleCurrCode, wRemark, wPlayType, wCageCodeIn, wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06,
					--wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02, wCommRate01, wCommRate02, wCommRate03,
					--wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, wIntroCommRate01, wIntroCommRate02, wDrinkRate01, wDrinkRate02,
					--wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02,
					--wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10,
					--wStatus, wUpdBy, wUpdDt
				 --FROM arch.vwSettleItemSet AS vsis
			)
			SELECT	COALESCE(v.RowID, NULL) as RowID, v.wItemSetCodeIn, v.wCompNo, v.wPeriodCodeIn, v.wChipCode, v.wSettleType, v.wType, v.wAgentCodeIn, v.wCompCodeIn, v.wCompCommRate, v.wCompDrinkRate, 			
					v.wRollTypeCode, v.wDrinkToCashRate, v.wDrinkPeriod, v.wDrinkStatus, v.wUpdBy_Drink, v.wUpdDt_Drink, v.wEffectYearMth, @sPrvYearMth as wExpireYearMth, 
					v.wDrinkToCashRate_Share, v.wLineGrp, v.wCurrCode, v.wFxRate, v.wSettleCurrCode, v.wRemark, v.wPlayType, v.wCageCodeIn,					
					---
					v.wAgentCodeIn01, v.wAgentCodeIn02, v.wAgentCodeIn03, v.wAgentCodeIn04, v.wAgentCodeIn05, v.wAgentCodeIn06, v.wAgentCodeIn07, v.wAgentCodeIn08, v.wAgentCodeIn09, v.wAgentCodeIn10, 
					v.wIntroducerCodeIn01, v.wIntroducerCodeIn02, v.wRewardsCodeIn01,		
					---
					v.wCommRate01, v.wCommRate02, v.wCommRate03, v.wCommRate04, v.wCommRate05, v.wCommRate06, v.wCommRate07, v.wCommRate08, v.wCommRate09, v.wCommRate10, 
					v.wIntroCommRate01, v.wIntroCommRate02,  v.wRewardsCommRate01,
					---
					v.wDrinkRate01, v.wDrinkRate02, v.wDrinkRate03, v.wDrinkRate04, v.wDrinkRate05, v.wDrinkRate06, v.wDrinkRate07, v.wDrinkRate08, v.wDrinkRate09, v.wDrinkRate10, 
					v.wIntroDrinkRate01, v.wIntroDrinkRate02, v.wRewardsDrinkRate01 ,
					---
					v.wAgentLevel01, v.wAgentLevel02, v.wAgentLevel03, v.wAgentLevel04, v.wAgentLevel05, v.wAgentLevel06, v.wAgentLevel07, 
					v.wAgentLevel08, v.wAgentLevel09, v.wAgentLevel10,
					---
					v.wStatus, v.wUpdBy, v.wUpdDt, 
					---
					s.wAgentCodeIn_Process, s.wAgentCodeIn_CompRelate, s.wNew_AgentLevel, CAST('EDIT' AS VARCHAR(5)) AS wProcessType, v.wExpireYearMth AS wOrg_ExpireYearMth
				INTO #sSettleItemSet
				FROM cteAllSettleItemSet v
					INNER JOIN #sAgentList s ON s.wAgentCodeIn = v.wAgentCodeIn
				WHERE v.wEffectYearMth < @pEffYearMth AND (v.wExpireYearMth >=@pEffYearMth Or v.wExpireYearMth = '')	-- eg. EffectYearMth='201706', ExpireYearMth='201707' Or ExpireYearMth=''

	PRINT '#06-#sSettleItemSet (EDIT) Done:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))

			;WITH cteAllSettleItemSet AS (
				 SELECT
					RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, wCompCommRate, wCompDrinkRate, wRollTypeCode,
					wDrinkToCashRate, wDrinkPeriod, wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, wDrinkToCashRate_Share, wLineGrp, wCurrCode,
					wFxRate, wSettleCurrCode, wRemark, wPlayType, wCageCodeIn, wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06,
					wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02, wRewardsCodeIn01, wCommRate01, wCommRate02, wCommRate03,
					wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, wIntroCommRate01, wIntroCommRate02, wRewardsCommRate01, wDrinkRate01, wDrinkRate02,
					wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02, wRewardsDrinkRate01,
					wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10,
					wStatus, wUpdBy, wUpdDt
				 FROM dbo.eSettleItemSet AS esis
				 --UNION ALL
				 --SELECT  
					--RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, wCompCommRate, wCompDrinkRate, wRollTypeCode,
					--wDrinkToCashRate, wDrinkPeriod, wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, wDrinkToCashRate_Share, wLineGrp, wCurrCode,
					--wFxRate, wSettleCurrCode, wRemark, wPlayType, wCageCodeIn, wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06,
					--wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, wIntroducerCodeIn01, wIntroducerCodeIn02, wCommRate01, wCommRate02, wCommRate03,
					--wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, wIntroCommRate01, wIntroCommRate02, wDrinkRate01, wDrinkRate02,
					--wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, wIntroDrinkRate01, wIntroDrinkRate02,
					--wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, wAgentLevel08, wAgentLevel09, wAgentLevel10,
					--wStatus, wUpdBy, wUpdDt
				 --FROM arch.vwSettleItemSet AS vsis
			)
			INSERT INTO #sSettleItemSet
				(RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, wCompCommRate, wCompDrinkRate, 			
					wRollTypeCode, wDrinkToCashRate, wDrinkPeriod, wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, 
					wDrinkToCashRate_Share, wLineGrp, wCurrCode, wFxRate, wSettleCurrCode, wRemark, wPlayType, wCageCodeIn,					
					---
					wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, 
					wIntroducerCodeIn01, wIntroducerCodeIn02, v.wRewardsCodeIn01,				
					---
					wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, 
					wIntroCommRate01, wIntroCommRate02,  v.wRewardsCommRate01,
					---
					wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, 
					wIntroDrinkRate01, wIntroDrinkRate02, v.wRewardsDrinkRate01 ,
					---
					wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, 
					wAgentLevel08, wAgentLevel09, wAgentLevel10,
					---
					wStatus, wUpdBy, wUpdDt, 
					---
					wAgentCodeIn_Process, wAgentCodeIn_CompRelate, wNew_AgentLevel, wProcessType, wOrg_ExpireYearMth
				)
			SELECT	v.RowID, v.wItemSetCodeIn, v.wCompNo, v.wPeriodCodeIn, v.wChipCode, v.wSettleType, v.wType, v.wAgentCodeIn, v.wCompCodeIn, v.wCompCommRate, v.wCompDrinkRate, 			
					v.wRollTypeCode, v.wDrinkToCashRate, v.wDrinkPeriod, v.wDrinkStatus, v.wUpdBy_Drink, v.wUpdDt_Drink, v.wEffectYearMth, v.wExpireYearMth AS wExpireYearMth, 
					v.wDrinkToCashRate_Share, v.wLineGrp, v.wCurrCode, v.wFxRate, v.wSettleCurrCode, v.wRemark, v.wPlayType, v.wCageCodeIn,					
					--- Move up one Level
					v.wAgentCodeIn01, 
					(CASE WHEN s.wNew_AgentLevel = 3 THEN v.wAgentCodeIn10 ELSE v.wAgentCodeIn03 END) AS wAgentCodeIn02, 
					v.wAgentCodeIn04 AS wAgentCodeIn03, 
					v.wAgentCodeIn05 AS wAgentCodeIn04, 
					v.wAgentCodeIn06 AS wAgentCodeIn05, 
					v.wAgentCodeIn07 AS wAgentCodeIn06, 
					v.wAgentCodeIn08 AS wAgentCodeIn07, 
					v.wAgentCodeIn09 AS wAgentCodeIn08, 
					'' AS wAgentCodeIn09, 
					(CASE WHEN s.wNew_AgentLevel = 3 THEN '' ELSE v.wAgentCodeIn10 END) AS wAgentCodeIn10, 
					v.wIntroducerCodeIn01, 
					(CASE WHEN s.wAgentCodeIn_CompRelate = v.wAgentCodeIn02 THEN v.wAgentCodeIn02 ELSE s.wAgentCodeIn_CompRelate END) AS wIntroducerCodeIn02,	
					v.wRewardsCodeIn01,
					---
					v.wCommRate01, 
					(CASE WHEN s.wNew_AgentLevel = 3 THEN v.wCommRate10 ELSE v.wCommRate03 END) AS wCommRate02, 
					v.wCommRate04 AS wCommRate03, 
					v.wCommRate05 AS wCommRate04, 
					v.wCommRate06 AS wCommRate05, 
					v.wCommRate07 AS wCommRate06, 
					v.wCommRate08 AS wCommRate07, 
					v.wCommRate09 AS wCommRate08, 
					0 AS wCommRate09, 
					(CASE WHEN s.wNew_AgentLevel = 3 THEN 0 ELSE v.wCommRate10 END) AS wCommRate10, 
					v.wIntroCommRate01, 
					(CASE WHEN s.wAgentCodeIn_CompRelate = v.wAgentCodeIn02 THEN v.wCommRate02 ELSE 0 END) AS wIntroCommRate02, 
					v.wRewardsCommRate01,
					---
					v.wDrinkRate01, 
					(CASE WHEN s.wNew_AgentLevel = 3 THEN v.wDrinkRate10 ELSE v.wDrinkRate03 END) AS wDrinkRate02, 
					v.wDrinkRate04 AS wDrinkRate03, 
					v.wDrinkRate05 AS wDrinkRate04, 
					v.wDrinkRate06 AS wDrinkRate05, 
					v.wDrinkRate07 AS wDrinkRate06, 
					v.wDrinkRate08 AS wDrinkRate07, 
					v.wDrinkRate09 AS wDrinkRate08, 
					0 AS wDrinkRate09, 
					(CASE WHEN s.wNew_AgentLevel = 3 THEN 0 ELSE v.wDrinkRate10 END) AS wDrinkRate10, 
					v.wIntroDrinkRate01, 
					(CASE WHEN s.wAgentCodeIn_CompRelate = v.wAgentCodeIn02 THEN v.wDrinkRate02 ELSE 0 END) AS wIntroDrinkRate02, 
					v.wRewardsDrinkRate01,
					---
					v.wAgentLevel01, 
					(CASE WHEN s.wNew_AgentLevel = 3 THEN s.wNew_AgentLevel ELSE v.wAgentLevel03 - 1 END) AS wAgentLevel02, 
					v.wAgentLevel04 AS wAgentLevel03, 
					v.wAgentLevel05 AS wAgentLevel04, 
					v.wAgentLevel06 AS wAgentLevel05, 
					v.wAgentLevel07 AS wAgentLevel06, 
					v.wAgentLevel08 AS wAgentLevel07, 
					v.wAgentLevel09 AS wAgentLevel08, 
					NULL AS wAgentLevel09, 
					(CASE WHEN s.wNew_AgentLevel = 3 THEN NULL ELSE v.wAgentLevel10 - 1 END) AS wAgentLevel10,
					---
					v.wStatus, v.wUpdBy, v.wUpdDt, 
					---
					s.wAgentCodeIn_Process, s.wAgentCodeIn_CompRelate, s.wNew_AgentLevel, 'EDIT2' AS wProcessType, v.wExpireYearMth AS wOrg_ExpireYearMth
				FROM cteAllSettleItemSet v
					INNER JOIN #sAgentList s ON s.wAgentCodeIn = v.wAgentCodeIn
				WHERE v.wEffectYearMth >= @pEffYearMth AND (v.wExpireYearMth >=@pEffYearMth Or v.wExpireYearMth = '')	-- eg. EffectYearMth='201707' Or EffectYearMth='201708' , ExpireYearMth='201707' Or ExpireYearMth=''

	PRINT '#07-#sSettleItemSet (EDIT2) Done:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))
	
			-- Create New eSettleItemSet (Move up one level)
			INSERT INTO #sSettleItemSet_INS
				(wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, wCompCommRate, wCompDrinkRate, 			
					wRollTypeCode, wDrinkToCashRate, wDrinkPeriod, wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, 
					wDrinkToCashRate_Share, wLineGrp, wCurrCode, wFxRate, wSettleCurrCode, wRemark, wPlayType, wCageCodeIn,					
					---
					wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, 
					wIntroducerCodeIn01, wIntroducerCodeIn02, wRewardsCodeIn01,	
					---
					wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, 
					wIntroCommRate01, wIntroCommRate02, wRewardsCommRate01,
					---
					wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, 
					wIntroDrinkRate01, wIntroDrinkRate02, wRewardsDrinkRate01 ,
					---
					wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, 
					wAgentLevel08, wAgentLevel09, wAgentLevel10,
					---
					wStatus, wUpdBy, wUpdDt, 
					---
					wAgentCodeIn_Process, wAgentCodeIn_CompRelate, wNew_AgentLevel, wProcessType, wOrg_ExpireYearMth
				)
			SELECT	al.wItemSetCodeIn, al.wCompNo, al.wPeriodCodeIn, al.wChipCode, al.wSettleType, al.wType, al.wAgentCodeIn, al.wCompCodeIn, al.wCompCommRate, al.wCompDrinkRate, 			
					al.wRollTypeCode, al.wDrinkToCashRate, al.wDrinkPeriod, al.wDrinkStatus, al.wUpdBy_Drink, al.wUpdDt_Drink, @pEffYearMth as wEffectYearMth, al.wOrg_ExpireYearMth AS wExpireYearMth, 
					al.wDrinkToCashRate_Share, al.wLineGrp, al.wCurrCode, al.wFxRate, al.wSettleCurrCode, al.wRemark, al.wPlayType, al.wCageCodeIn,					
					--- Move up one Level
					al.wAgentCodeIn01, 
					(CASE WHEN al.wNew_AgentLevel = 3 THEN al.wAgentCodeIn10 ELSE al.wAgentCodeIn03 END) AS wAgentCodeIn02, 
					al.wAgentCodeIn04 AS wAgentCodeIn03, 
					al.wAgentCodeIn05 AS wAgentCodeIn04, 
					al.wAgentCodeIn06 AS wAgentCodeIn05, 
					al.wAgentCodeIn07 AS wAgentCodeIn06, 
					al.wAgentCodeIn08 AS wAgentCodeIn07, 
					al.wAgentCodeIn09 AS wAgentCodeIn08, 
					'' AS wAgentCodeIn09, 
					(CASE WHEN al.wNew_AgentLevel = 3 THEN '' ELSE al.wAgentCodeIn10 END) AS wAgentCodeIn10, 
					al.wIntroducerCodeIn01, 
					(CASE WHEN al.wAgentCodeIn_CompRelate = al.wAgentCodeIn02 THEN al.wAgentCodeIn02 ELSE al.wAgentCodeIn_CompRelate END) AS wIntroducerCodeIn02,	
					al.wRewardsCodeIn01,
					---
					al.wCommRate01, 
					(CASE WHEN al.wNew_AgentLevel = 3 THEN al.wCommRate10 ELSE al.wCommRate03 END) AS wCommRate02, 
					al.wCommRate04 AS wCommRate03, 
					al.wCommRate05 AS wCommRate04, 
					al.wCommRate06 AS wCommRate05, 
					al.wCommRate07 AS wCommRate06, 
					al.wCommRate08 AS wCommRate07, 
					al.wCommRate09 AS wCommRate08, 
					0 AS wCommRate09, 
					(CASE WHEN al.wNew_AgentLevel = 3 THEN 0 ELSE al.wCommRate10 END) AS wCommRate10, 
					al.wIntroCommRate01, 
					(CASE WHEN al.wAgentCodeIn_CompRelate = al.wAgentCodeIn02 THEN al.wCommRate02 ELSE 0 END) AS wIntroCommRate02, 
					al.wRewardsCommRate01,
					---
					al.wDrinkRate01, 
					(CASE WHEN al.wNew_AgentLevel = 3 THEN al.wDrinkRate10 ELSE al.wDrinkRate03 END) AS wDrinkRate02, 
					al.wDrinkRate04 AS wDrinkRate03, 
					al.wDrinkRate05 AS wDrinkRate04, 
					al.wDrinkRate06 AS wDrinkRate05, 
					al.wDrinkRate07 AS wDrinkRate06, 
					al.wDrinkRate08 AS wDrinkRate07, 
					al.wDrinkRate09 AS wDrinkRate08, 
					0 AS wDrinkRate09, 
					(CASE WHEN al.wNew_AgentLevel = 3 THEN 0 ELSE al.wDrinkRate10 END) AS wDrinkRate10, 
					al.wIntroDrinkRate01, 
					(CASE WHEN al.wAgentCodeIn_CompRelate = al.wAgentCodeIn02 THEN al.wDrinkRate02 ELSE 0 END) AS wIntroDrinkRate02, 
					al.wRewardsDrinkRate01,
					---
					al.wAgentLevel01, 
					(CASE WHEN al.wNew_AgentLevel = 3 THEN al.wNew_AgentLevel ELSE al.wAgentLevel03 - 1 END) AS wAgentLevel02, 
					(CASE WHEN al.wAgentLevel04 IS NULL THEN NULL ELSE al.wAgentLevel04 - 1 END) AS wAgentLevel03, 
					(CASE WHEN al.wAgentLevel05 IS NULL THEN NULL ELSE al.wAgentLevel05 - 1 END) AS wAgentLevel04, 
					(CASE WHEN al.wAgentLevel06 IS NULL THEN NULL ELSE al.wAgentLevel06 - 1 END) AS wAgentLevel05, 
					(CASE WHEN al.wAgentLevel07 IS NULL THEN NULL ELSE al.wAgentLevel07 - 1 END) AS wAgentLevel06, 
					(CASE WHEN al.wAgentLevel08 IS NULL THEN NULL ELSE al.wAgentLevel08 - 1 END) AS wAgentLevel07, 
					(CASE WHEN al.wAgentLevel09 IS NULL THEN NULL ELSE al.wAgentLevel09 - 1 END) AS wAgentLevel08, 
					NULL AS wAgentLevel09, 
					(CASE WHEN al.wNew_AgentLevel = 3 THEN NULL ELSE al.wAgentLevel10 - 1 END) AS wAgentLevel10,
					---
					al.wStatus, al.wUpdBy, al.wUpdDt, 
					---
					al.wAgentCodeIn_Process, al.wAgentCodeIn_CompRelate, al.wNew_AgentLevel, 'INS' AS wProcessType, '' AS wOrg_ExpireYearMth
				FROM #sSettleItemSet al
				WHERE al.wProcessType IN ('EDIT')

	PRINT '#08-#sSettleItemSet (INS) Done:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))

			----------------------------------------------
			IF (@pIsDetail = 'Y') BEGIN
				SELECT s.wType, s.wAgentCodeIn, s.wNew_AgentLevel, s.wNew_UpLvlAgentCodeIn, s.wNew_AllLevelAgentCodeIn
					FROM dbo.mAgent a 
						INNER JOIN #sAgentList s ON s.wAgentCodeIn = a.wAgentCodeIn
					WHERE s.wType IN ('AGENT', 'AUTH')
					--ORDER BY a.wSort1, a.wSort2, a.wSort3, a.wType
					ORDER BY  s.wType, a.wAgentCodeIn
				------
				SELECT s.wType, a.wAgentCode_Old, e.wAgentCodeIn, s.wIsCompRelate, s.wAgentCodeIn_CompRelate
					FROM dbo.mAgentExt e
						INNER JOIN dbo.mAgent a ON a.wAgentCodeIn=e.wAgentCodeIn
						INNER JOIN #sAgentList s ON s.wAgentCodeIn = e.wAgentCodeIn
					WHERE s.wType IN ('AGENT', 'AUTH')
					--ORDER BY a.wSort1, a.wSort2, a.wSort3
					ORDER BY s.wType, a.wAgentCodeIn
				------
				SELECT v.*, a.wAgentCode, a.wAgentCode_Old --, a1.wAgentCode, a1.wAgentCode_Old
					FROM 
						(SELECT * FROM #sAgentLevel 
					 		UNION ALL
							SELECT * FROM #sAgentLevel_INS
						) v
					inner join dbo.mAgent a on a.wAgentCodeIn=v.wLvlAgentCodeIn
					inner join dbo.mAgent a1 on a1.wAgentCodeIn=v.wAgentCodeIn
				Order by wAgentCodeIn, v.wProcessType, wAgentLevel
				------
				SELECT v.*, a.wAgentCode, a.wAgentCode_Old --, a1.wAgentCode, a1.wAgentCode_Old
					FROM
						(SELECT * FROM #sSettleItemSetLevel
							UNION ALL
							SELECT * FROM #sSettleItemSetLevel_INS
						) v
					inner join dbo.mAgent a on a.wAgentCodeIn=v.wLvlAgentCodeIn
					inner join dbo.mAgent a1 on a1.wAgentCodeIn=v.wAgentCodeIn
				Order by wAgentCodeIn, v.wProcessType, wAgentLevel
				------
				SELECT *
					FROM
						(SELECT * FROM #sSettleItemSet
							UNION ALL
							SELECT * FROM #sSettleItemSet_INS
							) v 
				Order by v.wAgentCodeIn, v.wProcessType, v.wCompNo, v.wRollTypeCode, v.wCurrCode
			END
		END
		
		-----------------------------------------------------------------------
		IF (@pPreview = 'N') 
		BEGIN
			BEGIN TRY	
				BEGIN TRAN;
				DECLARE @sContext_info VARBINARY(128);
				SET @sContext_info = CAST('skipTableLog' AS VARBINARY(128));
				SET CONTEXT_INFO @sContext_info;	


				SET @sNow = GETDATE();

				------
				-- mAgent (Update Type Agent and Auth Info)
				UPDATE a
					SET a.wAgentLevel = s.wNew_AgentLevel
						,a.wUpLvlAgentCodeIn = s.wNew_UpLvlAgentCodeIn
						,a.wAllLevelAgentCodeIn = s.wNew_AllLevelAgentCodeIn
						,a.wUpdDt = @sNow
					FROM dbo.mAgent a 
						INNER JOIN #sAgentList s ON s.wAgentCodeIn = a.wAgentCodeIn
					WHERE s.wType IN ('AGENT', 'AUTH')

	PRINT '#09-mAgent (UPDATE) Done:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))

				UPDATE a
					SET a.wIsCompRelate = s.wIsCompRelate
						,a.wAgentCodeIn_CompRelate = s.wAgentCodeIn_CompRelate
						,a.wUpdDt = @sNow
					FROM dbo.mAgentExt a 
						INNER JOIN #sAgentList s ON s.wAgentCodeIn = a.wAgentCodeIn
					WHERE s.wType IN ('AGENT', 'AUTH')

	PRINT '#10-mAgentExt (UPDATE) Done:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))
				------
				-- mAgentLevel (Insert)
				SELECT @sRecCount = count(*)
					FROM #sAgentLevel_INS v 
					WHERE v.wProcessType IN ('INS')
				EXEC dbo.spaGetRowID @sCompNoMain, 'mAgentLevel', @sRecCount, @rtn = @sRID output;				
				SET @sStartRID = @sRID - (@sRecCount-1)	

				INSERT INTO dbo.mAgentLevel
					(RowID, wAgentCodeIn, wAgentLevel, wLvlAgentCodeIn, wType, wEffectYearMth, wExpireYearMth, wIsShareGrp, wShareLevel, wGroupHasCapital)
				SELECT @sStartRID +RowID, 
							wAgentCodeIn, wAgentLevel, wLvlAgentCodeIn, wType, wEffectYearMth, wExpireYearMth, wIsShareGrp, wShareLevel, wGroupHasCapital
					FROM #sAgentLevel_INS
					WHERE wProcessType IN ('INS')

	PRINT '#11-mAgentLevel (INSERT) Done:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))

				-- mAgentLevel (Update)
				UPDATE s 
					SET s.wExpireYearMth = v.wExpireYearMth
				FROM dbo.mAgentLevel s
				INNER JOIN #sAgentLevel v ON v.wProcessType = 'EDIT' AND v.RowID = s.RowID

	PRINT '#12-mAgentLevel (UPDATE) Done:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))

				-- mAgentLevel (Delete)
				DELETE s 
				FROM dbo.mAgentLevel s
				INNER JOIN #sAgentLevel v ON v.wProcessType = 'DEL' AND v.RowID = s.RowID
				 
	PRINT '#13-mAgentLevel (DELETE) Done:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))
				------
				-- eSettleItemLevel (INSERT)
				SELECT @sRecCount = count(*)
					FROM #sSettleItemSetLevel_INS v 
					WHERE v.wProcessType IN ('INS')
				EXEC dbo.spaGetRowID @sCompNoMain, 'eSettleItemSetLevel', @sRecCount, @rtn = @sRID output;				
				SET @sStartRID = @sRID - (@sRecCount-1)	

				INSERT INTO dbo.eSettleItemSetLevel
					(RowID, wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel, wType, wEffectYearMth, wExpireYearMth, wIsShareGrp, wShareLevel)
				SELECT @sStartRID +RowID, 
							wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel, wType, wEffectYearMth, wExpireYearMth, wIsShareGrp, wShareLevel
					FROM #sSettleItemSetLevel_INS
					WHERE wProcessType IN ('INS')

	PRINT '#14-eSettleItemSetLevel (INSERT) Done:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))

				-- eSettleItemLevel (Update)
				UPDATE s 
					SET s.wExpireYearMth = v.wExpireYearMth
				FROM dbo.eSettleItemSetLevel s
				INNER JOIN #sSettleItemSetLevel v ON v.wProcessType = 'EDIT' AND v.RowID = s.RowID

	PRINT '#15-eSettleItemSetLevel (UPDATE) Done:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))

				-- eSettleItemLevel (Delete)
				DELETE s 
				FROM dbo.eSettleItemSetLevel s
				INNER JOIN #sSettleItemSetLevel v ON v.wProcessType = 'DEL' AND v.RowID = s.RowID
				 
	PRINT '#16-eSettleItemSetLevel (DELETE) Done:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))

				------
				-- eSettleItemSet (INSERT)
				SELECT @sRecCount = count(*)
					FROM #sSettleItemSet_INS v 
					WHERE v.wProcessType IN ('INS')
				EXEC dbo.spaGetRowID @sCompNoMain, 'eSettleItemSet', @sRecCount, @rtn = @sRID output;				
				SET @sStartRID = @sRID - (@sRecCount-1)	

				INSERT INTO dbo.eSettleItemSet
					(RowID, wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, wCompCommRate, wCompDrinkRate, 			
					wRollTypeCode, wDrinkToCashRate, wDrinkPeriod, wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, 
					wDrinkToCashRate_Share, wLineGrp, wCurrCode, wFxRate, wSettleCurrCode, wRemark, wPlayType, wCageCodeIn,					
					---
					wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, 
					wIntroducerCodeIn01, wIntroducerCodeIn02, wRewardsCodeIn01,		
					---
					wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, 
					wIntroCommRate01, wIntroCommRate02, wRewardsCommRate01,
					---
					wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, 
					wIntroDrinkRate01, wIntroDrinkRate02, wRewardsDrinkRate01,
					---
					wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, 
					wAgentLevel08, wAgentLevel09, wAgentLevel10,
					---
					wStatus, wUpdBy, wUpdDt)
				SELECT @sStartRID +RowID, 
						CAST(@sStartRID +RowID AS VARCHAR(14)) AS wItemSetCodeIn, wCompNo, wPeriodCodeIn, wChipCode, wSettleType, wType, wAgentCodeIn, wCompCodeIn, wCompCommRate, wCompDrinkRate, 			
						wRollTypeCode, wDrinkToCashRate, wDrinkPeriod, wDrinkStatus, wUpdBy_Drink, wUpdDt_Drink, wEffectYearMth, wExpireYearMth, 
						wDrinkToCashRate_Share, wLineGrp, wCurrCode, wFxRate, wSettleCurrCode, wRemark, wPlayType, wCageCodeIn,					
						---
						wAgentCodeIn01, wAgentCodeIn02, wAgentCodeIn03, wAgentCodeIn04, wAgentCodeIn05, wAgentCodeIn06, wAgentCodeIn07, wAgentCodeIn08, wAgentCodeIn09, wAgentCodeIn10, 
						wIntroducerCodeIn01, wIntroducerCodeIn02, wRewardsCodeIn01,				
						---
						wCommRate01, wCommRate02, wCommRate03, wCommRate04, wCommRate05, wCommRate06, wCommRate07, wCommRate08, wCommRate09, wCommRate10, 
						wIntroCommRate01, wIntroCommRate02, wRewardsCommRate01,
						---
						wDrinkRate01, wDrinkRate02, wDrinkRate03, wDrinkRate04, wDrinkRate05, wDrinkRate06, wDrinkRate07, wDrinkRate08, wDrinkRate09, wDrinkRate10, 
						wIntroDrinkRate01, wIntroDrinkRate02, wRewardsDrinkRate01,
						---
						wAgentLevel01, wAgentLevel02, wAgentLevel03, wAgentLevel04, wAgentLevel05, wAgentLevel06, wAgentLevel07, 
						wAgentLevel08, wAgentLevel09, wAgentLevel10,
						---
						wStatus, wUpdBy, @sNow
					FROM #sSettleItemSet_INS
					WHERE wProcessType IN ('INS')

	PRINT '#17-eSettleItemSet (INSERT) Done:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))

				-- eSettleItemSet (Update Agent)
				UPDATE s 
					SET s.wAgentCodeIn02 = v.wAgentCodeIn02,
						s.wAgentCodeIn03 = v.wAgentCodeIn03,
						s.wAgentCodeIn04 = v.wAgentCodeIn04,
						s.wAgentCodeIn05 = v.wAgentCodeIn05,
						s.wAgentCodeIn06 = v.wAgentCodeIn06,
						s.wAgentCodeIn07 = v.wAgentCodeIn07,
						s.wAgentCodeIn08 = v.wAgentCodeIn08,
						s.wAgentCodeIn09 = v.wAgentCodeIn09,
						s.wAgentCodeIn10 = v.wAgentCodeIn10,
						s.wIntroducerCodeIn02 = v.wIntroducerCodeIn02,
						s.wRewardsCodeIn01 = v.wRewardsCodeIn01,
						---
						s.wCommRate02 = v.wCommRate02,
						s.wCommRate03 = v.wCommRate03,
						s.wCommRate04 = v.wCommRate04,
						s.wCommRate05 = v.wCommRate05,
						s.wCommRate06 = v.wCommRate06,
						s.wCommRate07 = v.wCommRate07,
						s.wCommRate08 = v.wCommRate08,
						s.wCommRate09 = v.wCommRate09,
						s.wCommRate10 = v.wCommRate10,
						s.wIntroCommRate02 = v.wIntroCommRate02,
						s.wRewardsCommRate01 = v.wRewardsCommRate01,
						---
						s.wDrinkRate02 = v.wDrinkRate02,
						s.wDrinkRate03 = v.wDrinkRate03,
						s.wDrinkRate04 = v.wDrinkRate04,
						s.wDrinkRate05 = v.wDrinkRate05,
						s.wDrinkRate06 = v.wDrinkRate06,
						s.wDrinkRate07 = v.wDrinkRate07,
						s.wDrinkRate08 = v.wDrinkRate08,
						s.wDrinkRate09 = v.wDrinkRate09,
						s.wDrinkRate10 = v.wDrinkRate10,
						s.wIntroDrinkRate02 = v.wIntroDrinkRate02,
						s.wRewardsDrinkRate01 = v.wRewardsDrinkRate01,
						---
						s.wAgentLevel02 = v.wAgentLevel02,
						s.wAgentLevel03 = v.wAgentLevel03,
						s.wAgentLevel04 = v.wAgentLevel04,
						s.wAgentLevel05 = v.wAgentLevel05,
						s.wAgentLevel06 = v.wAgentLevel06,
						s.wAgentLevel07 = v.wAgentLevel07,
						s.wAgentLevel08 = v.wAgentLevel08,
						s.wAgentLevel09 = v.wAgentLevel09,
						s.wAgentLevel10 = v.wAgentLevel10,
						---
						s.wUpdDt = @sNow
				FROM dbo.eSettleItemSet s
				INNER JOIN #sSettleItemSet v ON v.wProcessType = 'EDIT2' AND v.RowID = s.RowID

	PRINT '#18-eSettleItemSet (UPDATE Agent) Done:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))

				-- eSettleItemSet (Update ExpireYearMth)
				UPDATE s 
					SET s.wExpireYearMth = v.wExpireYearMth,
						s.wUpdDt = @sNow
				FROM dbo.eSettleItemSet s
				INNER JOIN #sSettleItemSet v ON v.wProcessType = 'EDIT' AND v.RowID = s.RowID

	PRINT '#19-eSettleItemSet (UPDATE Expire) Done:' + CAST(convert(varchar(30), getdate(),121) AS varchar(100))

				----------------------------------------------
				COMMIT;
				--ROLLBACK;

				----------------------------------------------
				SET @pRtn = 0;
				SET @pErrMessage = 'OK'; 
				RETURN 0;
	        
			END TRY
			BEGIN CATCH
				DECLARE @error INT ,
					@message NVARCHAR(4000) ,
					@xstate INT;
				SELECT  @error = ERROR_NUMBER(), @message = ERROR_MESSAGE(),
						@xstate = XACT_STATE();

				IF @@trancount <> 0
					ROLLBACK TRAN;
				SET @pRtn = -1;
				SET @pErrMessage = 'Error:' + @message;
				RAISERROR (@pErrMessage, 11, 1);

				RETURN -1;

			END CATCH; 
		END;
	END TRY
	BEGIN CATCH
		DECLARE @error_t INT ,
				@message_t NVARCHAR(4000) ,
				@xstate_t INT;
		SELECT  @error_t = ERROR_NUMBER(), @message_t = ERROR_MESSAGE(),
				@xstate_t = XACT_STATE();

		SET @pRtn = -1;
		SET @pErrMessage = 'Error:' + @message_t;
		RAISERROR (@pErrMessage, 11, 1);

		RETURN -1;
	END CATCH; 

    EXITSP:
    IF OBJECT_ID('tempdb..#sAgentList') IS NOT NULL
        DROP TABLE #sAgentList;

    IF OBJECT_ID('tempdb..#sAgentCompRelateList') IS NOT NULL
        DROP TABLE #sAgentCompRelateList;

    IF OBJECT_ID('tempdb..#sAgentProcessList') IS NOT NULL
        DROP TABLE #sAgentProcessList;

    IF OBJECT_ID('tempdb..#sAgentLevel') IS NOT NULL
        DROP TABLE #sAgentLevel;		

    IF OBJECT_ID('tempdb..#sSettleItemSetLevel') IS NOT NULL
        DROP TABLE #sSettleItemSetLevel;		

    IF OBJECT_ID('tempdb..#sSettleItemSet') IS NOT NULL
        DROP TABLE #sSettleItemSet;			

    IF OBJECT_ID('tempdb..#sAgentLevel_INS') IS NOT NULL
        DROP TABLE #sAgentLevel_INS;		

    IF OBJECT_ID('tempdb..#sSettleItemSetLevel_INS') IS NOT NULL
        DROP TABLE #sSettleItemSetLevel_INS;		

    IF OBJECT_ID('tempdb..#sSettleItemSet_INS') IS NOT NULL
        DROP TABLE #sSettleItemSet_INS;							
END;





/* Checking Script
	DECLARE @sAgentCodeIn VARCHAR(14)='1000068731'
	select v.wAgentCodeIn, wAgentLevel ,wUpLvlAgentCodeIn ,wAllLevelAgentCodeIn ,wUpdDt
	from mAgent v
	Where v.wAgentCodeIn In (@sAgentCodeIn) 
	Order by v.wAgentCodeIn
	----
	SELECT v.wAgentCodeIn, wIsCompRelate, wAgentCodeIn_CompRelate, wUpdDt
	from mAgentExt v
	Where v.wAgentCodeIn In (@sAgentCodeIn) 
	Order by v.wAgentCodeIn
	----
	select v.*, a.wAgentCode, a.wAgentCode_Old, a1.wAgentCode, a1.wAgentCode_Old
	from mAgentLevel v
	inner join mAgent a on a.wAgentCodeIn=v.wLvlAgentCodeIn
	inner join mAgent a1 on a1.wAgentCodeIn=v.wAgentCodeIn
	Where v.wAgentCodeIn In (@sAgentCodeIn) and v.wExpireYearMth=''
	Order by wagentcodein, v.wAgentLevel	  
	----
	select v.*, a.wAgentCode, a.wAgentCode_Old, a1.wAgentCode, a1.wAgentCode_Old
	from esettleitemSetLevel v
	inner join mAgent a on a.wAgentCodeIn=v.wLvlAgentCodeIn
	inner join mAgent a1 on a1.wAgentCodeIn=v.wAgentCodeIn
	Where v.wAgentCodeIn In (@sAgentCodeIn) and v.wExpireYearMth=''
	Order by wagentcodein, v.wAgentLevel	
	----
	select v.wagentcodein, v.wcompno, v.wrolltypecode, v.wcurrcode, v.*, a1.wAgentCode, a1.wAgentCode_Old
	from eSettleItemSet v
	inner join mAgent a1 on a1.wAgentCodeIn=v.wAgentCodeIn
	Where v.wAgentCodeIn In (@sAgentCodeIn) and v.wExpireYearMth=''
	Order by v.wagentcodein, v.wcompno, v.wrolltypecode, v.wcurrcode
*/
GO
