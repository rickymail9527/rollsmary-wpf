SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentSummary_RollingMonthLst]
(
	/*
		版面:查數易-->轉碼概況-->戶口有轉碼月份

		EXEC [spq].[GetAgentSummary_RollingMonthLst] '1000010180',2015,10,'','mac01'
	*/
	@pAgentCodeIn VARCHAR(14),
	@pYear VARCHAR(4),
	@pCompNo INT,
	@pCageCodeIn VARCHAR(14),
	@pLocationGrp VARCHAR(15),
	@pShowSubLevel VARCHAR(1) ='Y',		-- OP#17347 [查數易]轉碼概況加入包下線選項20180322 
	@pWithHiddenPlay CHAR(1) = 'N'		-- OP#44927 保密玩
)
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

		--DECLARE @dbml AS TABLE(
		--	wMonth VARCHAR(2)
		--)
		--SELECT * FROM  @dbml
		--RETURN 

	SET @pShowSubLevel = ISNULL(@pShowSubLevel,'Y')

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYear, '0101'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheRollTran VARCHAR(1);

	SET @sTable = 'eRollTran';
	SET @sDateTime = @pYear + '0101';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheRollTran OUTPUT; 	

	CREATE TABLE  #sAgentCodeIn (
		wAgentCodeIn	VARCHAR(14),
		wEffectYearMth	VARCHAR(6),
		wExpireYearMth	VARCHAR(6)
	)
	
	-- OP#17347 [查數易]轉碼概況加入包下線選項20180322 
	IF	ISNULL(@pShowSubLevel,'Y') = 'Y' BEGIN
		
		INSERT INTO #sAgentCodeIn
		        ( wAgentCodeIn,wEffectYearMth,wExpireYearMth)
		SELECT wAgentCodeIn ,mal.wEffectYearMth,mal.wExpireYearMth
		FROM dbo.mAgentLevel mal
		WHERE  
			mal.wLvlAgentCodeIn = @pAgentCodeIn
		GROUP BY mal.wAgentCodeIn,mal.wEffectYearMth,mal.wExpireYearMth

	END
	ELSE BEGIN
		INSERT INTO #sAgentCodeIn
		        ( wAgentCodeIn,wEffectYearMth,wExpireYearMth )
		SELECT wAgentCodeIn ,mal.wEffectYearMth,mal.wExpireYearMth
		FROM dbo.mAgentLevel AS mal
		WHERE  mal.wAgentCodeIn = @pAgentCodeIn
		GROUP BY mal.wAgentCodeIn,mal.wEffectYearMth,mal.wExpireYearMth
	END


	;WITH cteAllRollTran AS
	(
		SELECT wAgentCodeIn, wTranNo, wChipCode,
		ISNULL(wIsHiddenPlay,'N') AS wIsHiddenPlay
		FROM arch.vwRollTran WITH (NOLOCK) WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		SELECT wAgentCodeIn, wTranNo, wChipCode,
		ISNULL(wIsHiddenPlay,'N') AS wIsHiddenPlay
		FROM dbo.eRollTran WITH (NOLOCK)
	), cteAllRollTranDtl AS
	(
		SELECT wTranNo, wCageCodeIn, wCompNo, wCurrCode, wYear, wMonth, wAgentCodeIn FROM arch.vwRollTranDtl WITH (NOLOCK)
		WHERE @sUseArcheRollTran = 'Y' AND wYear = @pYear
		UNION ALL
		SELECT wTranNo, wCageCodeIn, wCompNo, wCurrCode, wYear, wMonth, wAgentCodeIn FROM dbo.eRollTranDtl WITH (NOLOCK)
		WHERE wYear = @pYear
	)
	SELECT ertd.wMonth
	FROM cteAllRollTran ert WITH (NOLOCK)
	LEFT JOIN cteAllRollTranDtl ertd WITH (NOLOCK)
		ON ert.wTranNo = ertd.wTranNo
	LEFT JOIN dbo.mCompany mcom
		ON ertd.wCompNo = mcom.wCompNo
	LEFT JOIN dbo.mChip mc
		ON ertd.wCompNo = mc.wCompNo
			AND ert.wChipCode = mc.wChipCode
			AND mc.wStatus = 'A'
	LEFT JOIN dbo.mCurrency mcc
		ON mcc.wCurrCode = ertd.wCurrCode
	INNER JOIN #sAgentCodeIn mal		--OP#17347 [查數易]轉碼概況加入包下線選項20180322 	
		ON mal.wAgentCodeIn = ert.wAgentCodeIn     
			AND (mal.wEffectYearMth <= (ertd.wYear+ertd.wMonth) AND 
				(((ertd.wYear+ertd.wMonth) <= mal.wExpireYearMth)  OR mal.wExpireYearMth = ''))
	--LEFT JOIN dbo.mAgentLevel mal		--OP#17347 [查數易]轉碼概況加入包下線選項20180322 	
	--	ON mal.wAgentCodeIn = ertd.wAgentCodeIn
	--	--AND mal.wEffectYearMth <= @pYear+'01'
	--	--AND (mal.wExpireYearMth >= @pYear+'12' OR mal.wExpireYearMth = '')
	--	AND (mal.wEffectYearMth <= (ertd.wYear+ertd.wMonth) AND 
	--		(((ertd.wYear+ertd.wMonth) <= mal.wExpireYearMth)  OR mal.wExpireYearMth = ''))
	WHERE  --mal.wLvlAgentCodeIn = @pAgentCodeIn AND	--OP#17347 [查數易]轉碼概況加入包下線選項20180322 	

		 ertd.wYear = @pYear
		AND (
			mcom.wLocationGrp = @pLocationGrp
			OR @pLocationGrp = ''
			)
		AND (
			ertd.wCageCodeIn = @pCageCodeIn
			OR @pCageCodeIn = ''
			)
		AND (
			ert.wIsHiddenPlay = 'N'
			OR @pWithHiddenPlay = 'Y'
			)
	GROUP BY ertd.wMonth
END


GO
