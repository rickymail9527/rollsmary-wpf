SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRptBPlaySHRSettleDrinkInOut]
    /*
		B數股東B分出入報表 (RBPLAYDRINKINOUTRPT)

		EXEC [spq].[GetRptBPlaySHRSettleDrinkInOut] 
			@pYearMth = '201507', -- varchar(6)
			@pAgentCodeIn = '', -- varchar(14)
			@pLocationGrp = '', -- varchar(15)
			@pIsTryMonthEnd = 'Y', -- varchar(1)
			@pLineGrp='',
			@pIncludeInactiveAccount = 'N'
	*/


    @pYearMth		VARCHAR(6)  = '',
    @pAgentCodeIn	VARCHAR(14) = '',
    @pLocationGrp	VARCHAR(15) = '',
    @pIsTryMonthEnd VARCHAR(1)  = 'Y',
    @pLineGrp		VARCHAR(10), --20170516 R#30577 加上wLineGrp處理
	@pIncludeInactiveAccount AS			VARCHAR(1) = 'N'

AS
BEGIN

    -- dbml
    
/*	DECLARE @sResult TABLE (
		wAgentCodeIn VARCHAR(14),
		wAgentCode_Display NVARCHAR(30),
		wCName NVARCHAR(50),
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

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))

	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchBPlayTran VARCHAR(1),
				@sUseArchSettleTranBPointPay VARCHAR(1),
				@sUseArchSettleTranBPointPay_TryRun VARCHAR(1);

		SET @sTable = 'eBPlayTran';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchBPlayTran OUTPUT;	--varchar(1)

		SET @sTable = 'eSettleTranBPointPay';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchSettleTranBPointPay OUTPUT;	--varchar(1)

		SET @sTable = 'eSettleTranBPointPay_TryRun';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchSettleTranBPointPay_TryRun OUTPUT;	--varchar(1)

    CREATE TABLE #sBPoint (
	   wAgentCodeIn VARCHAR(14),
	   wLocation	 VARCHAR(50),
	   wCurrCode	 VARCHAR(3),
	   wAmount	 NUMERIC(18, 4)
    );

    CREATE TABLE #sMthEndBPoint (
	   wAgentCodeIn VARCHAR(14),
	   wLocation	 VARCHAR(50),
	   wCurrCode	 VARCHAR(3),
	   wAmount	 NUMERIC(18, 4)
    );

    CREATE TABLE #sInstantBPoint (
	   wAgentCodeIn VARCHAR(14),
	   wLocation	 VARCHAR(50),
	   wCurrCode	 VARCHAR(3),
	   wAmount	 NUMERIC(18, 4)
    );

    WITH cteAllBPlayTranSettle AS (
	   SELECT wBPlayAgentCodeIn, wSettleCurrCode, wCompNo, wSettleDrink, wRollTranYearMth, wType FROM dbo.eBPlayTranSettle AS ebpts
	   UNION ALL
	   SELECT wBPlayAgentCodeIn, wSettleCurrCode, wCompNo, wSettleDrink, wRollTranYearMth, wType FROM arch.vwBPlayTranSettle AS vfpts WHERE @sUseArchBPlayTran = 'Y'
    )
    INSERT INTO #sBPoint (   wAgentCodeIn,
					    wCurrCode,
					    wAmount,
					    wLocation
					)
    SELECT
	   ebpts.wBPlayAgentCodeIn,
	   ebpts.wSettleCurrCode,
	   SUM(ebpts.wSettleDrink),
	   mc.wLocation
    FROM cteAllBPlayTranSettle ebpts
    INNER JOIN dbo.mCompany mc ON mc.wCompNo = ebpts.wCompNo
    WHERE ebpts.wRollTranYearMth = @pYearMth
		AND (   ebpts.wBPlayAgentCodeIn = @pAgentCodeIn
			   OR @pAgentCodeIn = ''
		    )
		AND (   mc.wLocationGrp = @pLocationGrp
			   OR @pLocationGrp = ''
		    )
		AND ebpts.wType = 'POINTPAY'
    GROUP BY ebpts.wBPlayAgentCodeIn,
		   ebpts.wSettleCurrCode,
		   mc.wLocation;

    IF (ISNULL(@pIsTryMonthEnd, 'N') = 'Y')
    BEGIN
	   WITH cteAllSettleTranBPointPay_TryRun AS (
		  SELECT estbpptr.wToAgentCodeIn, estbpptr.wCurrCode, estbpptr.wAmount, estbpptr.wSettleTranNo, estbpptr.wYearMth, estbpptr.wIsVoid 
		  FROM dbo.eSettleTranBPointPay_TryRun AS estbpptr
		  UNION ALL
		  SELECT vstbpptr.wToAgentCodeIn, vstbpptr.wCurrCode, vstbpptr.wAmount, vstbpptr.wSettleTranNo, vstbpptr.wYearMth, vstbpptr.wIsVoid 
		  FROM arch.vwSettleTranBPointPay_TryRun AS vstbpptr WHERE @sUseArchSettleTranBPointPay_TryRun = 'Y'
	   )
	   INSERT INTO #sMthEndBPoint (   wAgentCodeIn,
							    wCurrCode,
							    wAmount,
							    wLocation
							)
	   SELECT
		  bp.wToAgentCodeIn,
		  bp.wCurrCode,
		  SUM(bp.wAmount),
		  mc.wLocation
	   FROM cteAllSettleTranBPointPay_TryRun bp
	   INNER JOIN dbo.eSettleTran_TryRun estdtr ON estdtr.wSettleTranNo = bp.wSettleTranNo
										  AND estdtr.wAgentCodeIn = bp.wToAgentCodeIn
	   INNER JOIN dbo.mCompany mc ON mc.wCompNo = estdtr.wCompNo
	   WHERE bp.wYearMth = @pYearMth
		    AND (	  @pAgentCodeIn = ''
				  OR bp.wToAgentCodeIn = @pAgentCodeIn
			   )
		    AND (	  mc.wLocationGrp = @pLocationGrp
				  OR @pLocationGrp = ''
			   )
		    AND bp.wIsVoid = 'N'
	   GROUP BY bp.wToAgentCodeIn,
			  bp.wCurrCode,
			  mc.wLocation;
    END;
    ELSE
    BEGIN
	   WITH cteAllSettleTranBPointPay AS (
		  SELECT estbpp.wYearMth,
			    estbpp.wToAgentCodeIn,
			    estbpp.wCurrCode,
			    estbpp.wAmount,
			    estbpp.wIsVoid,
			    estbpp.wSettleTranNo FROM dbo.eSettleTranBPointPay AS estbpp
		  UNION ALL
		  SELECT vstbpp.wYearMth,
			    vstbpp.wToAgentCodeIn,
			    vstbpp.wCurrCode,
			    vstbpp.wAmount,
			    vstbpp.wIsVoid,
			    vstbpp.wSettleTranNo FROM arch.vwSettleTranBPointPay AS vstbpp WHERE @sUseArchSettleTranBPointPay = 'Y'
	   )
	   INSERT INTO #sMthEndBPoint (   wAgentCodeIn,
							    wCurrCode,
							    wAmount,
							    wLocation
							)
	   SELECT
		  bp.wToAgentCodeIn,
		  bp.wCurrCode,
		  SUM(bp.wAmount),
		  mc.wLocation
	   FROM cteAllSettleTranBPointPay bp
	   INNER JOIN dbo.eSettleTran estdtr ON estdtr.wSettleTranNo = bp.wSettleTranNo
									AND estdtr.wAgentCodeIn = bp.wToAgentCodeIn
	   INNER JOIN dbo.mCompany mc ON mc.wCompNo = estdtr.wCompNo
	   WHERE bp.wYearMth = @pYearMth
		    AND (	  @pAgentCodeIn = ''
				  OR bp.wToAgentCodeIn = @pAgentCodeIn
			   )
		    AND (	  mc.wLocationGrp = @pLocationGrp
				  OR @pLocationGrp = ''
			   )
		    AND bp.wIsVoid = 'N'
	   GROUP BY bp.wToAgentCodeIn,
			  bp.wCurrCode,
			  mc.wLocation;
    END;

    WITH cteAllBPlayTranSettle AS (
	   SELECT wBPlayAgentCodeIn, wSettleCurrCode, wSettleDrink, wCompNo, wRollTranYearMth, wType, wSettleInstantTranNo FROM dbo.eBPlayTranSettle AS ebpts
	   UNION ALL
	   SELECT wBPlayAgentCodeIn, wSettleCurrCode, wSettleDrink, wCompNo, wRollTranYearMth, wType, wSettleInstantTranNo FROM arch.vwBPlayTranSettle AS vfpts WHERE @sUseArchBPlayTran= 'Y'
    )
    INSERT INTO #sInstantBPoint (	 wAgentCodeIn,
							 wCurrCode,
							 wAmount,
							 wLocation
						  )
    SELECT
	   ebpts.wBPlayAgentCodeIn,
	   ebpts.wSettleCurrCode,
	   SUM(ebpts.wSettleDrink),
	   mc.wLocation
    FROM cteAllBPlayTranSettle ebpts
    INNER JOIN dbo.mCompany mc ON mc.wCompNo = ebpts.wCompNo
    WHERE ebpts.wRollTranYearMth = @pYearMth
		AND (   ebpts.wBPlayAgentCodeIn = @pAgentCodeIn
			   OR @pAgentCodeIn = ''
		    )
		AND (   mc.wLocationGrp = @pLocationGrp
			   OR @pLocationGrp = ''
		    )
		AND ebpts.wType = 'POINTPAY'
		AND ebpts.wSettleInstantTranNo != ''
    GROUP BY ebpts.wBPlayAgentCodeIn,
		   ebpts.wSettleCurrCode,
		   mc.wLocation;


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
    INNER JOIN #sBPoint ebpts ON ebpts.wAgentCodeIn = ma.wAgentCodeIn
    LEFT JOIN #sInstantBPoint sibp ON sibp.wAgentCodeIn = ma.wAgentCodeIn
							   AND sibp.wCurrCode = ebpts.wCurrCode
							   AND sibp.wLocation = ebpts.wLocation
    LEFT JOIN #sMthEndBPoint smebp ON smebp.wAgentCodeIn = ma.wAgentCodeIn
							   AND smebp.wCurrCode = ebpts.wCurrCode
							   AND smebp.wLocation = ebpts.wLocation
    INNER JOIN dbo.mCurrency mc ON mc.wCurrCode = ebpts.wCurrCode
    WHERE (   ma.wAgentCodeIn = @pAgentCodeIn
		    OR @pAgentCodeIn = ''
		)
		AND (   @pLineGrp = ''
			   OR ma.wLineGrp = @pLineGrp
			   OR ma.wViewGrp = @pLineGrp
		    ) --20170516 R#30577 加上wLineGrp處理
		AND (ma.wStatus='A' OR @pIncludeInactiveAccount='Y')	
			; 


    IF OBJECT_ID('tempdb..#sBPoint') IS NOT NULL
	   DROP TABLE #sBPoint;
    IF OBJECT_ID('tempdb..#sMthEndBPoint') IS NOT NULL
	   DROP TABLE #sMthEndBPoint;
    IF OBJECT_ID('tempdb..#sInstantBPoint') IS NOT NULL
	   DROP TABLE #sInstantBPoint;
END;
GO
