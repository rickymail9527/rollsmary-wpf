CREATE PROCEDURE [spq].[GetRptBPlaySHRSettleDrinkInOut]
	/*
		B數股東B分出入報表 (RBPLAYDRINKINOUTRPT)

		EXEC [spq].[GetRptBPlaySHRSettleDrinkInOut] 
			@pYearMth = '201507', -- varchar(6)
			@pAgentCodeIn = '', -- varchar(14)
			@pLocationGrp = '', -- varchar(15)
			@pIsTryMonthEnd = 'Y', -- varchar(1)
			@pLineGrp=''
	*/


    @pYearMth varchar(6) ='',
	@pAgentCodeIn varchar(14) ='', 
	@pLocationGrp varchar(15) = '',
	@pIsTryMonthEnd	varchar(1) = 'Y',
	@pLineGrp	VARCHAR(10)		--20170516 R#30577 加上wLineGrp處理

AS
    BEGIN

	-- dbml
	/*
	DECLARE @sResult TABLE (
		wAgentCodeIn VARCHAR(14),
		wAgentCode_Display NVARCHAR(30),
		wCName NVARCHAR(30),
		wCurrCode VARCHAR(3),
		wCurrCName NVARCHAR(20),
		wBPlayPoint NUMERIC(18,4), -- 本月B分
		wBPlayPoint_Instant NUMERIC(18,4), -- 即出B分
		wBPlayPoint_MthEnd NUMERIC(18,4), -- 月結抵消B分
		wBPlayPoint_Remain NUMERIC(18,4), -- 扣卡金額
		wLocation VARCHAR(50)
	)
	SELECT * FROM @sResult sr RETURN
	--*/

	CREATE TABLE #sBPoint (
		wAgentCodeIn VARCHAR(14),
		wLocation VARCHAR(50),
		wCurrCode VARCHAR(3),
		wAmount NUMERIC(18,4)
	)

	CREATE TABLE #sMthEndBPoint (
		wAgentCodeIn VARCHAR(14),
		wLocation VARCHAR(50),
		wCurrCode VARCHAR(3),
		wAmount NUMERIC(18,4)
	)

	CREATE TABLE #sInstantBPoint (
		wAgentCodeIn VARCHAR(14),
		wLocation VARCHAR(50),
		wCurrCode VARCHAR(3),
		wAmount NUMERIC(18,4)
	)


	INSERT INTO #sBPoint ( wAgentCodeIn, wCurrCode, wAmount, wLocation )
	SELECT 
		wBPlayAgentCodeIn, wSettleCurrCode, SUM(wSettleDrink), mc.wLocation
	FROM dbo.eBPlayTranSettle ebpts
	INNER JOIN dbo.mCompany mc
		ON mc.wCompNo = ebpts.wCompNo
	WHERE ebpts.wRollTranYearMth = @pYearMth
		AND (ebpts.wBPlayAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
		AND (mc.wLocationGrp = @pLocationGrp OR @pLocationGrp = '')
		AND ebpts.wType = 'POINTPAY'
	GROUP BY ebpts.wBPlayAgentCodeIn, ebpts.wSettleCurrCode, mc.wLocation	


	IF (ISNULL(@pIsTryMonthEnd, 'N') = 'Y')
	BEGIN
		INSERT INTO #sMthEndBPoint ( wAgentCodeIn, wCurrCode, wAmount, wLocation )
		SELECT 
			bp.wToAgentCodeIn, bp.wCurrCode, SUM(bp.wAmount), mc.wLocation
		FROM eSettleTranBPointPay_TryRun bp
		INNER JOIN dbo.eSettleTranDtl_TryRun estdtr
			ON estdtr.wSettleTranNo = bp.wSettleTranNo
			AND estdtr.wAgentCodeIn = bp.wToAgentCodeIn
		INNER JOIN dbo.mCompany mc
			ON mc.wCompNo = estdtr.wSettleCompNo
		WHERE 
			bp.wYearMth = @pYearMth
			AND (@pAgentCodeIn = '' OR bp.wToAgentCodeIn = @pAgentCodeIn)
			AND (mc.wLocationGrp = @pLocationGrp OR @pLocationGrp = '')
			AND bp.wIsVoid = 'N'
		GROUP BY bp.wToAgentCodeIn, bp.wCurrCode, mc.wLocation
	END 
	ELSE
	BEGIN
		INSERT INTO #sMthEndBPoint ( wAgentCodeIn, wCurrCode, wAmount, wLocation )
		SELECT 
			bp.wToAgentCodeIn, bp.wCurrCode, SUM(bp.wAmount), mc.wLocation
		FROM eSettleTranBPointPay bp
		INNER JOIN dbo.eSettleTranDtl estdtr
			ON estdtr.wSettleTranNo = bp.wSettleTranNo
			AND estdtr.wAgentCodeIn = bp.wToAgentCodeIn
		INNER JOIN dbo.mCompany mc
			ON mc.wCompNo = estdtr.wSettleCompNo
		WHERE 
			bp.wYearMth = @pYearMth
			AND (@pAgentCodeIn = '' OR bp.wToAgentCodeIn = @pAgentCodeIn)
			AND (mc.wLocationGrp = @pLocationGrp OR @pLocationGrp = '')
			AND bp.wIsVoid = 'N'
		GROUP BY bp.wToAgentCodeIn, bp.wCurrCode, mc.wLocation
	END
	

	INSERT INTO #sBPoint ( wAgentCodeIn, wCurrCode, wAmount, wLocation )
	SELECT 
		wBPlayAgentCodeIn, wSettleCurrCode, SUM(wSettleDrink), mc.wLocation
	FROM dbo.eBPlayTranSettle ebpts
	INNER JOIN dbo.mCompany mc
		ON mc.wCompNo = ebpts.wCompNo
	WHERE ebpts.wRollTranYearMth = @pYearMth
		AND (ebpts.wBPlayAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
		AND (mc.wLocationGrp = @pLocationGrp OR @pLocationGrp = '')
		AND ebpts.wType = 'POINTPAY'
		AND ebpts.wSettleInstantTranNo != ''
	GROUP BY ebpts.wBPlayAgentCodeIn, ebpts.wSettleCurrCode, mc.wLocation


	SELECT 
		ma.wAgentCodeIn,
		ma.wAgentCode_Display,
		ma.wCName,
		ebpts.wCurrCode AS wCurrCode,
		mc.wCName AS wCurrCName,
		ebpts.wAmount AS wBPlayPoint,
		ISNULL(sibp.wAmount, 0) AS wBPlayPoint_Instant,
		ISNULL(smebp.wAmount, 0) AS wBPlayPoint_MthEnd,
		ebpts.wAmount - ISNULL(sibp.wAmount, 0) - ISNULL(smebp.wAmount, 0) AS wBPlayPoint_Remain,
		ebpts.wLocation
	FROM dbo.mAgent ma
	INNER JOIN #sBPoint ebpts
		ON ebpts.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN #sInstantBPoint sibp
		ON sibp.wAgentCodeIn = ma.wAgentCodeIn
		AND sibp.wCurrCode = ebpts.wCurrCode
		AND sibp.wLocation = ebpts.wLocation
	LEFT JOIN #sMthEndBPoint smebp
		ON smebp.wAgentCodeIn = ma.wAgentCodeIn
		AND smebp.wCurrCode = ebpts.wCurrCode
		AND smebp.wLocation = ebpts.wLocation
	INNER JOIN dbo.mCurrency mc
		ON mc.wCurrCode = ebpts.wCurrCode
	WHERE 
		(ma.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
		AND (@pLineGrp = '' OR ma.wLineGrp = @pLineGrp OR ma.wViewGrp = @pLineGrp)		--20170516 R#30577 加上wLineGrp處理
		

   
	IF object_id('tempdb..#sBPoint') is not null
		DROP TABLE #sBPoint
	IF object_id('tempdb..#sMthEndBPoint') is not null
		DROP TABLE #sMthEndBPoint
	if object_id('tempdb..#sInstantBPoint') is not null
		DROP TABLE #sInstantBPoint
END;