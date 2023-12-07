SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[GetBPlayComm] 

	/*
		版面:B數管理
		---------------
		wIsDiffRate - B數佣金設定 (股東佣差)
		IF SecretPlay, then wIsDiffRate = 'N'
		IF Not SecretPlay, then Get mBPlaySet - wIsDiffRate
		2020-01-10  OP#35022,加@pPeriodCodeIn參數， mBPlaySet加wYearMth 過濾
		2020-06-23 OP#29498 佣金設定優化 (跟貨幣), eSettleItemSet改爲eSettleItemSetV2,  去掉wChipCode，wPlayType這兩個Field
	*/
	--exec [spq].[GetBPlayComm] 25, '2500000001','C','N',48,'2015-03-31 18:41:11.0608578','','','','','N'
	
	@pCompNo INT
	,@pCageCodeIn VARCHAR(14)
	,@pCapitalType VARCHAR(15)
	,@pCustType CHAR(1)
	,@pAgentRatio NUMERIC(18, 4)
	,@pCurDateTime DATETIME2
	,@pChipCode VARCHAR(10)
	,@pCurrCode VARCHAR(3)
	,@pPlayType VARCHAR(10)
	,@pAgentCodeIn VARCHAR(14) = ''
	,@pIsSecretPlay CHAR(1) = 'N'
	,@pPeriodCodeIn VARCHAR(14)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	IF(ISNULL(@pPeriodCodeIn, '') = '')
	BEGIN
		DECLARE @sDate DATE
		SELECT @sDate = ecs.wDate 
		FROM dbo.eCompShift ecs
		WHERE ecs.wCompNo = @pCompNo
		AND ecs.wCageCodeIn = @pCageCodeIn
		AND ecs.wComplete = 0

		SELECT TOP 1 @pPeriodCodeIn = msp.wPeriodCodeIn
		FROM dbo.mSettlePeriod msp
		WHERE msp.wCompNo = @pCompNo
		AND @sDate BETWEEN msp.wStartDate AND msp.wEndDate
	END

	/*
	DECLARE @Result TABLE (
		RowID BIGINT,
		wCompNo INT,
		wPlayType VARCHAR(10),
		wCapitalType VARCHAR(15),
		wCustType CHAR(1),
		wAgentRatio NUMERIC(18, 4),
		wShareRatio NUMERIC(18, 4),
		wCommRate NUMERIC(18, 4)	NOT null,
		wEffectDate DATETIME2(7),
		wExpireDate DATETIME2(7),
		wUpdBy BIGINT,
		wUpdDt DATETIME2(7),
		wCompCName NVARCHAR(30),
		wUpdByCName NVARCHAR(30),
		wForeignType CHAR(1),
		wForeignCommRate NUMERIC(18, 4)	NOT NULL,
		wChipCode VARCHAR(10),
		wCurrCode VARCHAR(3),
		wConsumeRate NUMERIC(18, 4)	NOT NULL,        
		wRewardCommRate NUMERIC(18, 4) NOT NULL,
		wIsDiffRate CHAR(1)
	)
	SELECT * FROM @Result r
	RETURN
	--*/

	CREATE TABLE #Result_GetBPlayComm (
		RowID BIGINT,
		wCompNo INT,
		wPlayType VARCHAR(10),
		wCapitalType VARCHAR(15),
		wCustType CHAR(1),
		wAgentRatio NUMERIC(18, 4),
		wShareRatio NUMERIC(18, 4),
		wCommRate NUMERIC(18, 4),
		wEffectDate DATETIME2(7),
		wExpireDate DATETIME2(7),
		wUpdBy BIGINT,
		wUpdDt DATETIME2(7),
		wCompCName NVARCHAR(30),
		wUpdByCName NVARCHAR(30),
		wForeignType CHAR(1),
		wForeignCommRate NUMERIC(18, 4),
		wChipCode VARCHAR(10),
		wCurrCode VARCHAR(3),
		wConsumeRate NUMERIC(18, 4),
		wRewardCommRate NUMERIC(18, 4),
		wIsDiffRate CHAR(1)
	)



	INSERT INTO #Result_GetBPlayComm
	SELECT bps.RowID
		,bps.wCompNo
		,bps.wPlayType
		,bps.wCapitalType
		,bps.wCustType
		,bps.wAgentRatio
		,bps.wShareRatio
		,bps.wCommRate
		,bps.wEffectDate
		,ISNULL(bps.wExpireDate, DATEADD(hour, 9, getutcdate())) AS wExpireDate
		,bps.wUpdBy
		,bps.wUpdDt
		,mc.wCName AS wCompCName
		,mu.wCName AS wUpdByCName
		,CASE WHEN bps.wForeignCommRate > 0 THEN 'Y' ELSE 'N' END 
		,bps.wForeignCommRate
		,ISNULL(bps.wChipCode, '') AS wChipCode
		,ISNULL(bps.wCurrCode, '') AS wCurrCode
		,ISNULL(bps.wConsumeRate, 0) AS wConsumeRate
		,0 AS wRewardCommRate
		,bps.wIsDiffRate
	FROM dbo.mBPlaySet AS bps
	INNER JOIN dbo.mBPlayCapitalTypeMap bm
	ON bps.wCapitalType = bm.wCapitalType_Comm
	LEFT OUTER JOIN dbo.mCompany AS mc
		ON bps.wCompNo = mc.wCompNo
	LEFT OUTER JOIN dbo.mUsr AS mu
		ON bps.wUpdBy = mu.RowID
	WHERE bps.wCompNo = @pCompNo
		AND bm.wCapitalType = @pCapitalType
		AND bps.wCustType = @pCustType
		AND bps.wAgentRatio = @pAgentRatio
		AND bps.wEffectDate <= @pCurDateTime
		AND ISNULL(bps.wExpireDate,DATEADD(HOUR,1,dbo.fnUTC8Now())) >= @pCurDateTime
		AND bps.wYearMth = (select wYear + wMonth FROM [dbo].[mSettlePeriod] where wPeriodCodeIn = @pPeriodCodeIn)

		-- For 菲律賓
		AND (
				(ISNULL(bps.wChipCode,'') = ISNULL(@pChipCode,'')
				AND ISNULL(bps.wCurrCode,'') = ISNULL(@pCurrCode,'')
				AND ISNULL(bps.wPlayType,'') = ISNULL(@pPlayType,'')) 
				OR 
				@pCompNo NOT IN (SELECT wCompNo FROM fnGetCompRollMode() WHERE wAllSelectMode='1')
			)

	IF @pIsSecretPlay = 'Y' --AND 'Func off' = 'ON'
    BEGIN
		
		CREATE TABLE #tmpCommRate (
			wCompNo INT,
			wCageCodeIn VARCHAR(14),
			wRollTypeCode VARCHAR(10),
			wPlayType VARCHAR(5),
			wChipCode VARCHAR(10),
			wCurrCode VARCHAR(3),
			wAgentCodeIn VARCHAR(14),
			wLvlAgentCodeIn VARCHAR(14),
			wCommRate NUMERIC(18, 6),
			wDrinkRate NUMERIC(18, 6),
			wIsRewards VARCHAR(1),
			wIsDefault VARCHAR(1)
		)

		DECLARE @sSettlePeriod varchar(6)
		SELECT @sSettlePeriod = FORMAT(wDate,'yyyyMM') FROM dbo.eCompShift ecs WHERE ecs.wCompNo = @pCompNo AND ecs.wCageCodeIn = @pCageCodeIn AND ecs.wComplete = 0

		INSERT INTO #tmpCommRate
		EXEC spq.GetCommRate_BPlay 
				@pCompNo = @pCompNo, -- int
				@pCageCodeIn = @pCageCodeIn, -- varchar(14)
				@pYearMth = @sSettlePeriod, -- varchar(6)
				@pAgentCodeIn = @pAgentCodeIn, -- varchar(14)
				@pDnAgentCodeIn = @pAgentCodeIn, -- varchar(14)
				@pLocationGrp = '', -- varchar(15)
				@pGetAll = 'Y', -- varchar(1)
				@pGetCompDefault = 'Y' -- varchar(1)

SELECT * FROM #tmpCommRate tcr

		--Update PlayType = '' when macau
		DECLARE @sPlayType VARCHAR(10) = @pPlayType
		,@sLocationGrp VARCHAR(15) = ''
		,@sChipCode_A VARCHAR(10) = ''
		,@sRewardCommRate NUMERIC(18, 4) = 0

		SELECT @sPlayType = CASE WHEN mc.wLocationGrp IN ('mac01','kor01','aust01') THEN '' ELSE @sPlayType END , @sLocationGrp = mc.wLocationGrp FROM dbo.mCompany mc WHERE mc.wCompNo = @pCompNo  
		--SELECT @sChipCode_A = wChipCode FROM dbo.mRollCombo mrc WHERE mrc.wLocationGrp = @sLocationGrp AND mrc.wPlayType = @sPlayType AND mrc.wCurrCode = @pCurrCode AND mrc.wShowType = '' AND (mrc.wCompNoAvailable = '' OR mrc.wCompNoAvailable LIKE '%' + CONVERT(varchar(10),@pCompNo) + '%')
		SELECT @sChipCode_A = mc.wSecretPlayGrpChip FROM dbo.mChip mc WHERE mc.wCompNo = @pCompNo AND mc.wCageCodeIn = @pCageCodeIn AND mc.wChipCode = @pChipCode AND mc.wStatus = 'A'
		
		SELECT TOP 1 @sRewardCommRate = (tcr.wCommRate * 100) FROM #tmpCommRate tcr
		WHERE 
			tcr.wIsRewards = 'Y'
			AND tcr.wCurrCode = @pCurrCode
			AND tcr.wChipCode = @sChipCode_A
			AND tcr.wPlayType = @sPlayType
			AND tcr.wRollTypeCode = CASE WHEN @pCapitalType = 'I' THEN 'I' ELSE 'C' END

		IF (SELECT COUNT(*) FROM #Result_GetBPlayComm) < 1
		BEGIN
			INSERT INTO #Result_GetBPlayComm
					( RowID ,
					  wCompNo ,
					  wPlayType ,
					  wCapitalType ,
					  wCustType ,
					  wAgentRatio ,
					  wShareRatio ,
					  wCommRate ,
					  wEffectDate ,
					  wExpireDate ,
					  wUpdBy ,
					  wUpdDt ,
					  wCompCName ,
					  wUpdByCName ,
					  wForeignType ,
					  wForeignCommRate ,
					  wChipCode ,
					  wCurrCode ,
					  wConsumeRate,
					  wRewardCommRate,
					  wIsDiffRate
					)
			SELECT 0 AS RowID ,
				   0 AS wCompNo ,
				   @pPlayType AS wPlayType ,
				   @pCapitalType AS wCapitalType ,
				   @pCustType AS wCustType ,
				   @pAgentRatio AS wAgentRatio ,
				   0 AS wShareRatio ,
				   tcr.wCommRate * 100 AS wCommRate,
				   dbo.fnUTC8Now() AS wEffectDate ,
				   dbo.fnUTC8Now() AS wExpireDate ,
				   0 AS wUpdBy ,
				   dbo.fnUTC8Now() AS wUpdDt ,
				   '' AS wCompCName ,
				   '' AS wUpdByCName ,
				   '' AS wForeignType ,
				   0 AS wForeignCommRate ,
				   '' AS wChipCode ,
				   wCurrCode ,
				   tcr.wDrinkRate * 100 AS wConsumeRate,
				   @sRewardCommRate AS wRewardCommRate,
				   'N'
			FROM #tmpCommRate tcr
			WHERE (tcr.wCurrCode = @pCurrCode OR tcr.wCurrCode = '')
			AND tcr.wRollTypeCode = CASE WHEN @pCapitalType = 'I' THEN 'I' ELSE 'C' END 
			AND tcr.wCompNo = @pCompNo
			AND (tcr.wPlayType = @sPlayType OR tcr.wPlayType = '')
			AND (tcr.wChipCode = @sChipCode_A OR tcr.wChipCode = '')
			AND tcr.wIsRewards = 'N'
		END 
		ELSE
        BEGIN

			UPDATE rs SET rs.wCommRate = tcr.wCommRate * 100 + rs.wForeignCommRate
			, rs.wConsumeRate = tcr.wDrinkRate * 100
			, rs.wRewardCommRate = @sRewardCommRate
			, rs.wIsDiffRate = 'N'
			FROM #Result_GetBPlayComm rs
			INNER JOIN #tmpCommRate tcr
			ON (tcr.wCurrCode = @pCurrCode OR tcr.wCurrCode = '')
			AND tcr.wRollTypeCode = CASE WHEN rs.wCapitalType = 'I' THEN 'I' ELSE 'C' END 
			AND tcr.wCompNo = @pCompNo		
			AND (tcr.wPlayType = @sPlayType OR tcr.wPlayType = '')			
			AND (tcr.wChipCode = @sChipCode_A OR tcr.wChipCode = '')	
			AND tcr.wIsRewards = 'N'

		END

	END 

	SELECT * FROM #Result_GetBPlayComm

	IF object_id('tempdb..#Result_GetBPlayComm') IS NOT NULL
		DROP TABLE #Result_GetBPlayComm

	IF object_id('tempdb..#tmpCommRate') IS NOT NULL
		DROP TABLE #tmpCommRate

END

GO
