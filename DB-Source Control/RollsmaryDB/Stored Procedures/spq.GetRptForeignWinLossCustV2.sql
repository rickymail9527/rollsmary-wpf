SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptForeignWinLossCustV2]
(
	/*
		exec dbo.spqGetRptForeignWinLossCust '', '01/01/2013', '12/30/2013', 'N', 'S', 2, 0
		exec dbo.spqGetRptForeignWinLossCust '', '01/01/2013', '12/30/2015', 'Y', 'S', 0, 0
		exec dbo.spqGetRptForeignWinLossCust '', '01/01/2013', '12/30/2013', 'Y', 'O', 0, 0
		exec dbo.spqGetRptForeignWinLossCust '', '01/01/2013', '12/30/2013', 'Y', 'S', 0, 9
		exec dbo.spqGetRptForeignWinLossCust '', '01/01/2013', '12/30/2013', 'N', 'O', 1, 0
		exec dbo.spqGetRptForeignWinLossCust '', '01/01/2013', '12/30/2013', 'Y', 'O', 1, 0			
		exec dbo.spqGetRptForeignWinLossCust '7000015206', '01/01/2013', '12/30/2013', 'Y','S', 0, 0
	*/
	@pAgentCodeIn varchar(14),	
	@pFDate			AS		DATETIME,			-- filter settle date
	@pTDate			AS		DATETIME,
	@pShowCompWinLoss as	varchar(1),		-- Y/N
	@pShowType		AS		varchar(1),		-- O - 未結算, S - 已結算
	@pForeignCompRID	AS		BIGINT,
	@pShowCustWinLoss as    varchar(1) = 'Y'			--Y/N
)
AS
BEGIN
	SET NOCOUNT ON		
	CREATE table #ForeignList
	(	
		wForeignTranRID							BIGINT,
		wStartDate								DATETIME2,
		wEndDate								DATETIME2,
		wStartDateTime							DATETIME2,
		wForeignTourNo							VARCHAR(20),
		wRefNo									VARCHAR(20),
		wParticipantName						NVARCHAR(40),
		wExternalAgentCodeName					NVARCHAR(100),
		wForeignAgentCodeIn						VARCHAR(14),

		wCapitalType							VARCHAR(20),
		wCapitalCurrCode						VARCHAR(3),

		wCapital_Cash							NUMERIC(18, 4) default 0,
		wCapital_MCash							NUMERIC(18, 4) default 0,
		wCapital_IOU							NUMERIC(18, 4) default 0,
		wTotalCapital							NUMERIC(22, 4) default 0,
		wWinLoss								NUMERIC(18, 4) default 0,
        wRolling_Cash							NUMERIC(18, 4) default 0,
		wRolling_MCash							NUMERIC(18, 4) default 0,
		wRolling_IOU							NUMERIC(18, 4) default 0,
		wTotalRolling							NUMERIC(22, 4) default 0,

		wCommRate_Cash							NUMERIC(18, 4) default 0,
		wCommRate_MCash							NUMERIC(18, 4) default 0,
		wCommRate_IOU							NUMERIC(18, 4) default 0,

		wCapitalComm_Cash						NUMERIC(18, 4) default 0,
		wCapitalComm_MCash						NUMERIC(18, 4) default 0,
		wCapitalComm_IOU						NUMERIC(18, 4) default 0,
		wCapitalCommission						NUMERIC(18, 4) default 0,
		
		wQuickRepayCommRebateRate				NUMERIC(18, 4) default 0,
		wCapitalQuickRepayCommRebate			NUMERIC(18, 4) default 0,
        wForeignCashRollQuickRepayRebateRate	NUMERIC(18, 4) default 0,
		wCapitalFCashRollQuickRepayRebate		NUMERIC(18, 4) default 0,
		wDiscountRebateRate						NUMERIC(18, 4) default 0,
        wCapitalDiscountRebate					NUMERIC(18, 4) default 0,
		wCapitalAirTicketRebate					NUMERIC(18, 4) default 0,
		wRatio									NUMERIC(18, 4) default 0,

		wDrinkRate								NUMERIC(18, 4) default 0,
		wCapitalDrink							NUMERIC(18, 4) default 0,

		wCapitalExpRebate						NUMERIC(18, 4) default 0,
		wTotalExp								NUMERIC(18, 4) default 0,
		wOverExp								NUMERIC(18, 4) default 0,

		wCapitalCash							NUMERIC(18, 4) default 0,
		wCapitalPettyCash						NUMERIC(18, 4) default 0,
		wCapitalRedEnv							NUMERIC(18, 4) default 0,
		wCapitalTips							NUMERIC(18, 4) default 0,

		wFxRate									NUMERIC(12,6),
		wDateFxRate								NUMERIC(12,6),
		wCompWinLoss							NUMERIC(18, 4) default 0,
		wSettleCompWinLoss						NUMERIC(18, 4) default 0,
		wCreditDay								INT,
		wCreditExpireDate						DATETIME2,

		wCompWinLoss2							NUMERIC(18, 4) default 0,
		wSettleCompWinLoss2						NUMERIC(18, 4) default 0,
		wQuickRepayDay							INT,
        wQuickRepayExpireDate					DATETIME2,
		wSettleCurrCode							VARCHAR(3),

		wRemark									NVARCHAR(2000),
		wGameSite								VARCHAR(30),
		wGameSiteName							NVARCHAR(30),
        wStatus									VARCHAR(1)
	);    

	Declare @sRtnList Table
	(
		wRptType								CHAR(1),
		wSort									SMALLINT,
		wForeignTranRID							BIGINT,
		wStartDate								DATETIME2,
		wEndDate								DATETIME2,
		wStartDateTime							DATETIME2,
		wForeignTourNo							VARCHAR(20),
		wRefNo									VARCHAR(20),
		wAgentCode_Display						NVARCHAR(30),
		wAgentCName								NVARCHAR(50),
		wCustCName								NVARCHAR(30),
		wAgentCodeIn							VARCHAR(14),
		wParticipantName						NVARCHAR(40),
		wExternalAgentCodeName					NVARCHAR(100),
		wForeignAgentCodeIn						VARCHAR(14),

		wCapitalType							VARCHAR(20),
		wCapitalCurrCode						VARCHAR(3),
		wCapitalCurrCodeCName					NVARCHAR(20),

		wCapital_Cash							NUMERIC(18, 4) default 0,
		wCapital_MCash							NUMERIC(18, 4) default 0,
		wCapital_IOU							NUMERIC(18, 4) default 0,
		wTotalCapital							NUMERIC(22, 4) default 0,
		wWinLoss								NUMERIC(18, 4) default 0,
        wRolling_Cash							NUMERIC(18, 4) default 0,
		wRolling_MCash							NUMERIC(18, 4) default 0,
		wRolling_IOU							NUMERIC(18, 4) default 0,
		wTotalRolling							NUMERIC(22, 4) default 0,

		wCommRate_Cash							NUMERIC(18, 4) default 0,
		wCommRate_MCash							NUMERIC(18, 4) default 0,
		wCommRate_IOU							NUMERIC(18, 4) default 0,

		wCapitalComm_Cash						NUMERIC(18, 4) default 0,
		wCapitalComm_MCash						NUMERIC(18, 4) default 0,
		wCapitalComm_IOU						NUMERIC(18, 4) default 0,
		wCapitalCommission						NUMERIC(18, 4) default 0,
		
		wQuickRepayCommRebateRate				NUMERIC(18, 4) default 0,
		wCapitalQuickRepayCommRebate			NUMERIC(18, 4) default 0,
        wForeignCashRollQuickRepayRebateRate	NUMERIC(18, 4) default 0,
		wCapitalFCashRollQuickRepayRebate		NUMERIC(18, 4) default 0,
		wDiscountRebateRate						NUMERIC(18, 4) default 0,
        wCapitalDiscountRebate					NUMERIC(18, 4) default 0,
		wCapitalAirTicketRebate					NUMERIC(18, 4) default 0,
		wRatio									NUMERIC(18, 4) default 0,

		wDrinkRate								NUMERIC(18, 4) default 0,
		wCapitalDrink							NUMERIC(18, 4) default 0,

		wCapitalExpRebate						NUMERIC(18, 4) default 0,
		wTotalExp								NUMERIC(18, 4) default 0,
		wOverExp								NUMERIC(18, 4) default 0,

		wCapitalCash							NUMERIC(18, 4) default 0,
		wCapitalPettyCash						NUMERIC(18, 4) default 0,
		wCapitalRedEnv							NUMERIC(18, 4) default 0,
		wCapitalTips							NUMERIC(18, 4) default 0,

		wFxRate									NUMERIC(12,6),
		wDateFxRate								NUMERIC(12,6),
		wCompWinLoss							NUMERIC(18, 4) default 0,
		wSettleCompWinLoss						NUMERIC(18, 4) default 0,
		wCreditDay								INT,
		wCreditExpireDate						DATETIME2,

		wCompWinLoss2							NUMERIC(18, 4) default 0,
		wSettleCompWinLoss2						NUMERIC(18, 4) default 0,
		wQuickRepayDay							INT,
        wQuickRepayExpireDate					DATETIME2,
		wSettleCurrCode							VARCHAR(3),
		wSettleCurrCodeCName					NVARCHAR(20),

		wRemark									NVARCHAR(2000),
		wGameSite								VARCHAR(30),
		wGameSiteName							NVARCHAR(30),
        wStatus									VARCHAR(1),
		wUpdBy									BIGINT,
        wUpdByName								NVARCHAR(30)
	);	
	--SELECT * from @sRtnList; RETURN
	
	
	SET @pFDate = convert(date, @pFDate);
	SET @pTDate = convert(date, @pTDate);
	--------------------------------------------------------------------------------
	/* 	ForeignTran wStatus: 設定中，未開場, 2: 在場, 3: 離場, 	4: 結算	
		ForeignTranDtl wForeignStatus: 1 設定中, 2 要求開場, 3 要求修改, 4 要求取消, 5 要求加彩, 6 要求離場, 9 已取消, 10 已離場	 */		

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pFDate)

	DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchForeignTran VARCHAR(1);


		SET @sTable = 'eForeignTran';
		SET @sDateTime = @pFDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchForeignTran OUTPUT;	--varchar(1)

	;With cteAllForeignTran AS (
	   SELECT eft.RowID, eft.wStatus, eft.wStartDate, eft.wEndDate, eft.wCurDateTime, eft.wRefNo, eft.wForeignTourNo, eft.wAgentCodeIn FROM dbo.eForeignTran AS eft
	   UNION ALL
	   SELECT vft.RowID, vft.wStatus, vft.wStartDate, vft.wEndDate, vft.wCurDateTime, vft.wRefNo, vft.wForeignTourNo, vft.wAgentCodeIn FROM arch.vwForeignTran AS vft WHERE @sUseArchForeignTran = 'Y'
	),
	cteAllForeignTranDtl AS (
		  SELECT eftd.RowID, eftd.wForeignTranRID, eftd.wAgentCodeIn, eftd.wExternalAgentCodeName, eftd.wCapitalCurrCode, eftd.wCapitalFxRate, eftd.wDateFxRate, eftd.wGameSite,
		  eftd.wWinLoss, eftd.wDiscountRebateRate, eftd.wDrinkRate, eftd.wQuickRepayCommRebateRate, eftd.wForeignCashRollQuickRepayRebateRate, eftd.wCreditDay,
		  eftd.wCreditExpireDate, eftd.wQuickRepayDay, eftd.wQuickRepayExpireDate, eftd.wSeqNo FROM dbo.eForeignTranDtl AS eftd
		  UNION ALL
		  SELECT vftd.RowID, vftd.wForeignTranRID, vftd.wAgentCodeIn, vftd.wExternalAgentCodeName, vftd.wCapitalCurrCode, vftd.wCapitalFxRate, vftd.wDateFxRate, vftd.wGameSite,
		  vftd.wWinLoss, vftd.wDiscountRebateRate, vftd.wDrinkRate, vftd.wQuickRepayCommRebateRate, vftd.wForeignCashRollQuickRepayRebateRate, vftd.wCreditDay,
		  vftd.wCreditExpireDate, vftd.wQuickRepayDay, vftd.wQuickRepayExpireDate, vftd.wSeqNo FROM arch.vwForeignTranDtl AS vftd WHERE @sUseArchForeignTran = 'Y'
	),
	cteAllForeignTranDtlRoll AS (
		  SELECT eftdr.wForeignTranDtlRID, eftdr.wCapitalType, eftdr.wCapital, eftdr.wCommRate, eftdr.wRolling FROM dbo.eForeignTranDtlRoll AS eftdr
		  UNION ALL
		  SELECT vftdr.wForeignTranDtlRID, vftdr.wCapitalType, vftdr.wCapital, vftdr.wCommRate, vftdr.wRolling FROM arch.vwForeignTranDtlRoll AS vftdr
	),
	cteAllForeignTranSettle AS (
	   SELECT
		  efts.wForeignTourNo,
		  efts.wForeignTranRID,
		  efts.wAgentCodeIn,
		  efts.wForeignAgentCodeIn,
		  efts.wParticipantName,
		  efts.wType,
		  efts.wRatio,
		  efts.wCapitalCurrCode,
		  efts.wCapitalRealWinLoss,
		  efts.wSettleCurrCode,
		  efts.wSettleRealWinLoss,
		  efts.wCapitalDiscountRebate,
		  efts.wCapitalAirTicketRebate,
		  efts.wSettleAirTicketRebate,
		  efts.wCapitalRedEnv,
		  efts.wCapitalPettyCash,
		  efts.wCapitalExpRebate,
		  efts.wCapitalTips,
		  efts.wSettleRedEnv,
		  efts.wSettlePettyCash,
		  efts.wSettleExpRebate,
		  efts.wCapitalQuickRepayCommRebate,
		  efts.wCapitalFCashRollQuickRepayRebate,
		  efts.wSettleQuickRepayCommRebate,
		  efts.wSettleFCashRollQuickRepayRebate,
		  efts.wCapitalDrink,
		  efts.wCapitalExpense,
		  efts.wSettleDrink,
		  efts.wSettleDiscountRebate,
		  efts.wSettleExpense,
		  efts.wFxRate,
		  efts.wDateFxRate,
		  efts.wCapitalType,
		  efts.wCapitalCommission,
		  efts.wCapitalCashIn,
		  efts.wCapitalCashOut,
		  efts.wSettleCommission,
		  efts.wSettleCashOut,
		  efts.wSettleCashIn
	   FROM dbo.eForeignTranSettle AS efts
	   UNION ALL
	   SELECT
		  vfts.wForeignTourNo,
		  vfts.wForeignTranRID,
		  vfts.wAgentCodeIn,
		  vfts.wForeignAgentCodeIn,
		  vfts.wParticipantName,
		  vfts.wType,
		  vfts.wRatio,
		  vfts.wCapitalCurrCode,
		  vfts.wCapitalRealWinLoss,
		  vfts.wSettleCurrCode,
		  vfts.wSettleRealWinLoss,
		  vfts.wCapitalDiscountRebate,
		  vfts.wCapitalAirTicketRebate,
		  vfts.wSettleAirTicketRebate,
		  vfts.wCapitalRedEnv,
		  vfts.wCapitalPettyCash,
		  vfts.wCapitalExpRebate,
		  vfts.wCapitalTips,
		  vfts.wSettleRedEnv,
		  vfts.wSettlePettyCash,
		  vfts.wSettleExpRebate,
		  vfts.wCapitalQuickRepayCommRebate,
		  vfts.wCapitalFCashRollQuickRepayRebate,
		  vfts.wSettleQuickRepayCommRebate,
		  vfts.wSettleFCashRollQuickRepayRebate,
		  vfts.wCapitalDrink,
		  vfts.wCapitalExpense,
		  vfts.wSettleDrink,
		  vfts.wSettleDiscountRebate,
		  vfts.wSettleExpense,
		  vfts.wFxRate,
		  vfts.wDateFxRate,
		  vfts.wCapitalType,
		  vfts.wCapitalCommission,
		  vfts.wCapitalCashIn,
		  vfts.wCapitalCashOut,
		  vfts.wSettleCommission,
		  vfts.wSettleCashOut,
		  vfts.wSettleCashIn
	   FROM arch.vwForeignTranSettle AS vfts
	),
	cteCapitalType AS (
		Select distinct eftdr.wForeignTranDtlRID, 
			substring(
				(
					Select ' / '+fd.wCapitalType  AS [text()]
					From cteAllForeignTranDtlRoll fd
					Where fd.wForeignTranDtlRID = eftdr.wForeignTranDtlRID
					For XML PATH ('')
				), 3, 1000) AS wCapitalType
		From cteAllForeignTranDtlRoll eftdr
	)	
	,cteCapital AS (
		SELECT 
			eftdr.wForeignTranDtlRID,
			ct.wCapitalType,

			SUM(CASE WHEN eftdr.wCapitalType = 'C' THEN eftdr.wCapital else 0 END) AS wCapital_Cash,
			SUM(CASE WHEN eftdr.wCapitalType = 'C' THEN eftdr.wCommRate else 0 END) AS wCommRate_Cash,
			SUM(CASE WHEN eftdr.wCapitalType = 'C' THEN eftdr.wRolling else 0 END) AS wRolling_Cash,

			SUM(CASE WHEN eftdr.wCapitalType = 'CM' THEN eftdr.wCapital else 0 END) AS wCapital_MCash,
			SUM(CASE WHEN eftdr.wCapitalType = 'CM' THEN eftdr.wCommRate else 0 END) AS wCommRate_MCash,
			SUM(CASE WHEN eftdr.wCapitalType = 'CM' THEN eftdr.wRolling else 0 END) AS wRolling_MCash,

			SUM(CASE WHEN eftdr.wCapitalType = 'I' THEN eftdr.wCapital else 0 END) AS wCapital_IOU,
			SUM(CASE WHEN eftdr.wCapitalType = 'I' THEN eftdr.wCommRate else 0 END) AS wCommRate_IOU,
			SUM(CASE WHEN eftdr.wCapitalType = 'I' THEN eftdr.wRolling else 0 END) AS wRolling_IOU
		FROM cteAllForeignTranDtlRoll eftdr
		INNER JOIN cteCapitalType ct
			ON ct.wForeignTranDtlRID = eftdr.wForeignTranDtlRID
		INNER JOIN cteAllForeignTranDtl eftd
			ON eftd.RowID = eftdr.wForeignTranDtlRID
		INNER JOIN cteAllForeignTran eft
			ON eft.RowID = eftd.wForeignTranRID
		WHERE (@pAgentCodeIn = '' OR @pAgentCodeIn = eftd.wAgentCodeIn)
				AND ((@pShowType = 'O' And eft.wStatus In ('1', '2', '3') And eft.wStartDate BETWEEN @pFDate AND @pTDate ) Or 
				(@pShowType = 'S' And eft.wStatus = '4' And eft.wEndDate BETWEEN @pFDate AND @pTDate))
		GROUP BY 
			eftdr.wForeignTranDtlRID,
			ct.wCapitalType
	)
	,cteGameSite AS (
		Select 
			l.wCode AS wGameSite,
			l.wTitle AS wGameSiteName
		FROM  dbo.mLookUp l 
		WHERE l.wType = 'F_GAMESITE'
	)	
	,cteForeign as (
		Select 
			p.RowID as wForeignTranRID, 
			p.wStartDate, 
			p.wEndDate, 
			p.wCurDateTime as wStartDateTime,
			p.wRefNo,
			p.wForeignTourNo,
			pd.wExternalAgentCodeName, 
			pd.wCapitalCurrCode,
			pd.wCapitalFxRate as wFxRate,
			pd.wDateFxRate,
			pd.wGameSite, 
			l.wGameSiteName,
			ctc.wCapitalType,
			ctc.wCapital_Cash, 
			ctc.wCapital_MCash, 
			ctc.wCapital_IOU,
			(ctc.wCapital_Cash + ctc.wCapital_MCash + ctc.wCapital_IOU) AS wTotalCapital,
			ctc.wRolling_Cash, 
			ctc.wRolling_MCash, 
			ctc.wRolling_IOU,
			(ctc.wRolling_Cash + ctc.wRolling_MCash + ctc.wRolling_IOU) AS wTotalRolling,
			0 as wRatio, 
			ctc.wCommRate_Cash, 
			ctc.wCommRate_MCash, 
			ctc.wCommRate_IOU, 
			pd.wWinLoss,
			pd.wDiscountRebateRate,
			pd.wDrinkRate,
			pd.wQuickRepayCommRebateRate,
			pd.wForeignCashRollQuickRepayRebateRate,
			pd.wCreditDay,
			pd.wCreditExpireDate,
			pd.wQuickRepayDay,
			pd.wQuickRepayExpireDate,
			p.wStatus
		From cteAllForeignTran p
		Left Join cteAllForeignTranDtl pd 
			ON pd.wForeignTranRID= p.RowID And pd.wSeqNo = 1
		LEFT JOIN cteCapital ctc 
			ON ctc.wForeignTranDtlRID = pd.RowID
		LEFT JOIN cteGameSite l 
			ON pd.wGameSite = CAST(l.wGameSite AS INT)
		Where (@pAgentCodeIn = '' OR @pAgentCodeIn = p.wAgentCodeIn)				
			And ((@pShowType = 'O' And p.wStatus In ('1', '2', '3') And p.wStartDate BETWEEN @pFDate AND @pTDate ) Or 
					(@pShowType = 'S' And p.wStatus = '4' And p.wEndDate BETWEEN @pFDate AND @pTDate))
	)
	, cteForeignSettle AS (
		SELECT
			efts.wForeignTourNo,
			efts.wForeignTranRID, 
			efts.wAgentCodeIn,
			efts.wForeignAgentCodeIn,
			efts.wParticipantName,

			efts.wType, 
			efts.wRatio, 
	
			efts.wCapitalCurrCode, 
			ABS(SUM(CASE WHEN efts.wCapitalType = 'C' THEN efts.wCapitalCommission ELSE 0 END)) AS wCapitalComm_Cash,
			ABS(SUM(CASE WHEN efts.wCapitalType = 'CM' THEN efts.wCapitalCommission ELSE 0 END)) AS wCapitalComm_MCash,
			ABS(SUM(CASE WHEN efts.wCapitalType = 'I' THEN efts.wCapitalCommission ELSE 0 END)) AS wCapitalComm_IOU,
			ABS(SUM(efts.wCapitalCommission)) AS wCapitalCommission, 
			ABS(efts.wCapitalDrink) AS wCapitalDrink,
			efts.wCapitalExpense,
			SUM(efts.wCapitalCashIn) AS wCapitalCashIn,
			SUM(efts.wCapitalCashOut) AS wCapitalCashOut,
			efts.wCapitalRealWinLoss + SUM(efts.wCapitalCommission) +
			CASE WHEN efts.wRatio > 0 THEN
				efts.wCapitalAirTicketRebate													-- 機票回贈
				+ efts.wCapitalRedEnv															-- 紅包
				+ efts.wCapitalPettyCash														-- 零用現金
				+ efts.wCapitalTips																-- 水錢
				- (SUM(efts.wCapitalCashOut) + SUM(efts.wCapitalCashIn))						-- 現金
				-																				-- 超額消費
				CASE WHEN (efts.wCapitalExpRebate - efts.wCapitalDrink + efts.wCapitalExpense) < 0 THEN 
					efts.wCapitalExpRebate - efts.wCapitalDrink + efts.wCapitalExpense
				ELSE 
					0
				END
			ELSE 
				0 
			END AS wCapitalRealWinLoss,
			efts.wCapitalDiscountRebate,
			ABS(efts.wCapitalAirTicketRebate) AS wCapitalAirTicketRebate,
			ABS(efts.wCapitalRedEnv) AS wCapitalRedEnv,
			ABS(efts.wCapitalPettyCash) AS wCapitalPettyCash,
			ABS(efts.wCapitalExpRebate) AS wCapitalExpRebate,
			efts.wCapitalTips,	

			efts.wSettleCurrCode,
			ABS(SUM(efts.wSettleCommission)) AS wSettleCommission,
			efts.wSettleDrink,
			efts.wSettleDiscountRebate,
			efts.wSettleRealWinLoss + SUM(efts.wSettleCommission)	+
			CASE WHEN efts.wRatio > 0 THEN
				efts.wSettleAirTicketRebate 													-- 機票回贈
				+ efts.wSettleRedEnv 															-- 紅包
				+ efts.wSettlePettyCash 														-- 零用現金
				+ (efts.wCapitalTips * efts.wFxRate)											-- 水錢
				+ (SUM(efts.wSettleCashOut) + SUM(efts.wSettleCashIn)) 							-- 現金
				-																				-- 超額消費
				CASE WHEN (efts.wSettleExpRebate - efts.wSettleDrink + efts.wSettleExpense) < 0 THEN 
					efts.wSettleExpRebate - efts.wSettleDrink + efts.wSettleExpense
				ELSE 
					0
				END
			ELSE 
				0
			END AS wSettleRealWinLoss,
			efts.wSettleAirTicketRebate,
			efts.wSettleRedEnv,
			efts.wSettlePettyCash,
			efts.wSettleExpRebate,		
			efts.wCapitalQuickRepayCommRebate,
			efts.wCapitalFCashRollQuickRepayRebate,
			efts.wSettleQuickRepayCommRebate,
			efts.wSettleFCashRollQuickRepayRebate,
			efts.wFxRate,
			efts.wDateFxRate
		FROM cteAllForeignTranSettle efts 
		GROUP BY 
			efts.wForeignTourNo,
			efts.wForeignTranRID, 
			efts.wAgentCodeIn,
			efts.wForeignAgentCodeIn,
			efts.wParticipantName,
			efts.wType,
			efts.wRatio,
			efts.wCapitalCurrCode,
			efts.wCapitalRealWinLoss,
			efts.wSettleCurrCode,
			efts.wSettleRealWinLoss,
			efts.wCapitalDiscountRebate,
			efts.wCapitalAirTicketRebate,
			efts.wSettleAirTicketRebate,
			efts.wCapitalRedEnv,
			efts.wCapitalPettyCash,
			efts.wCapitalExpRebate,
			efts.wCapitalTips,
			efts.wSettleRedEnv,
			efts.wSettlePettyCash,
			efts.wSettleExpRebate,
			efts.wCapitalQuickRepayCommRebate,
			efts.wCapitalFCashRollQuickRepayRebate,
			efts.wSettleQuickRepayCommRebate,
			efts.wSettleFCashRollQuickRepayRebate,
			efts.wCapitalDrink, 
			efts.wCapitalExpense,
			efts.wSettleDrink,
			efts.wSettleDiscountRebate,
			efts.wSettleExpense,
			efts.wFxRate,
			efts.wDateFxRate
	)
	INSERT INTO #ForeignList
	        ( wForeignTranRID, wStartDate, wEndDate, wStartDateTime, wForeignTourNo, wRefNo, wParticipantName, wExternalAgentCodeName, wForeignAgentCodeIn, wCapitalType, wCapitalCurrCode, wCapital_Cash, wCapital_MCash,
	          wCapital_IOU, wTotalCapital, wWinLoss, wRolling_Cash, wRolling_MCash, wRolling_IOU, wTotalRolling, wCommRate_Cash, wCommRate_MCash, wCommRate_IOU, wCapitalComm_Cash,
	          wCapitalComm_MCash, wCapitalComm_IOU, wCapitalCommission, wQuickRepayCommRebateRate, wCapitalQuickRepayCommRebate, wForeignCashRollQuickRepayRebateRate, wCapitalFCashRollQuickRepayRebate,
	          wDiscountRebateRate, wCapitalDiscountRebate, wCapitalAirTicketRebate, wRatio, wDrinkRate, wCapitalDrink, wCapitalExpRebate, wTotalExp, wOverExp, wCapitalCash, wCapitalPettyCash, wCapitalRedEnv,
	          wCapitalTips, wFxRate, wDateFxRate, wCompWinLoss, wSettleCompWinLoss, wCreditDay, wCreditExpireDate, wCompWinLoss2, wSettleCompWinLoss2, wQuickRepayDay, wQuickRepayExpireDate,
	          wSettleCurrCode, wRemark, wGameSite, wGameSiteName, wStatus)
	SELECT
		t.wForeignTranRID,
        t.wStartDate,
        t.wEndDate,
        t.wStartDateTime,
		t.wForeignTourNo,
        t.wRefNo,
		efts.wParticipantName,
        t.wExternalAgentCodeName,
		efts.wForeignAgentCodeIn,
        
        t.wCapitalType,
		t.wCapitalCurrCode,

        t.wCapital_Cash,
        t.wCapital_MCash,
        t.wCapital_IOU,
        t.wTotalCapital,
		t.wWinLoss,
        t.wRolling_Cash,
        t.wRolling_MCash,
        t.wRolling_IOU,
        t.wTotalRolling,		
        
        t.wCommRate_Cash,
        t.wCommRate_MCash,
        t.wCommRate_IOU,
		efts.wCapitalComm_Cash,
		efts.wCapitalComm_MCash,
		efts.wCapitalComm_IOU,
		efts.wCapitalCommission,
		
		t.wQuickRepayCommRebateRate,
		efts.wCapitalQuickRepayCommRebate,
        t.wForeignCashRollQuickRepayRebateRate,
		efts.wCapitalFCashRollQuickRepayRebate,
		t.wDiscountRebateRate,
        efts.wCapitalDiscountRebate,
		efts.wCapitalAirTicketRebate,
		efts.wRatio,

		t.wDrinkRate,
		efts.wCapitalDrink,

		efts.wCapitalExpRebate,
		efts.wCapitalExpense AS wTotalExp,
		efts.wCapitalDrink + efts.wCapitalExpRebate + efts.wCapitalExpense AS wOverExp,

		efts.wCapitalCashIn + efts.wCapitalCashOut AS wCapitalCash,
		efts.wCapitalPettyCash,
		efts.wCapitalRedEnv,
		efts.wCapitalTips * -1 AS wCapitalTips,

		t.wFxRate,
		t.wDateFxRate,
		efts.wCapitalRealWinLoss * -1 AS wCompWinLoss,
		efts.wSettleRealWinLoss * -1 AS wSettleCompWinLoss,
        t.wCreditDay,
        t.wCreditExpireDate,

		(efts.wCapitalRealWinLoss - efts.wCapitalQuickRepayCommRebate - efts.wCapitalFCashRollQuickRepayRebate) * -1 AS wCompWinLoss2,
		(efts.wSettleRealWinLoss + efts.wSettleQuickRepayCommRebate + efts.wSettleFCashRollQuickRepayRebate) * -1 AS wSettleCompWinLoss2,
        t.wQuickRepayDay,
        t.wQuickRepayExpireDate,
		efts.wSettleCurrCode,
		'' AS wRemark,
		t.wGameSite,
        t.wGameSiteName,
        t.wStatus
	FROM cteForeign t
	Left Join cteForeignSettle efts
		ON efts.wForeignTranRID = t.wForeignTranRID
		And efts.wType = 'COMP' and efts.wRatio > 0

	INSERT INTO @sRtnList
	SELECT 
		'D' AS wRptType,
		2 AS wSort,
		f.wForeignTranRID,
		f.wStartDate,
		f.wEndDate,
		f.wStartDateTime,
		f.wForeignTourNo,
		f.wRefNo,
		ma.wAgentCode_Display,
		ma.wCName AS wAgentCName,
		mc.wCustCName,
		eft.wAgentCodeIn,
		f.wParticipantName,
		f.wExternalAgentCodeName,
		f.wForeignAgentCodeIn,
		
		f.wCapitalType,
		f.wCapitalCurrCode,
		mcr.wCName AS wCapitalCurrCodeCName,

		f.wCapital_Cash,
		f.wCapital_MCash,
		f.wCapital_IOU,
		f.wTotalCapital,
		f.wWinLoss,
		f.wRolling_Cash,
		f.wRolling_MCash,
		f.wRolling_IOU,
		f.wTotalRolling,

		f.wCommRate_Cash,
		f.wCommRate_MCash,
		f.wCommRate_IOU,

		f.wCapitalComm_Cash,
		f.wCapitalComm_MCash,
		f.wCapitalComm_IOU,
		f.wCapitalCommission,

		f.wQuickRepayCommRebateRate,
		f.wCapitalQuickRepayCommRebate,
		f.wForeignCashRollQuickRepayRebateRate,
		f.wCapitalFCashRollQuickRepayRebate,
		f.wDiscountRebateRate,
		f.wCapitalDiscountRebate,
		f.wCapitalAirTicketRebate,
		f.wRatio,

		f.wDrinkRate,
		f.wCapitalDrink,

		f.wCapitalExpRebate,
		f.wTotalExp,
		f.wOverExp,

		f.wCapitalCash,
		f.wCapitalPettyCash,
		f.wCapitalRedEnv,
		f.wCapitalTips,

		f.wFxRate,
		f.wDateFxRate,
		f.wCompWinLoss,
		f.wSettleCompWinLoss,
		f.wCreditDay,
		f.wCreditExpireDate,

		f.wCompWinLoss2,
		f.wSettleCompWinLoss2,
		f.wQuickRepayDay,
		f.wQuickRepayExpireDate,
		f.wSettleCurrCode,
		mcr2.wCName AS wSettleCurrCodeCName,

		f.wRemark,
		f.wGameSite,
		f.wGameSiteName,
		f.wStatus,
		eft.wUpdBy,
		mu.wCName AS wUpdByName
     
	FROM #ForeignList f
	INNER JOIN dbo.eForeignTran eft
		ON eft.wRefNo = f.wRefNo
	INNER JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = eft.wAgentCodeIn
	LEFT JOIN dbo.mCustomer mc
		ON mc.RowID = eft.wCustomerRID
	LEFT JOIN dbo.mUsr mu
		ON mu.RowID = eft.wUpdBy
	INNER JOIN dbo.mCurrency mcr
		ON mcr.wCurrCode = f.wCapitalCurrCode
	INNER JOIN dbo.mCurrency mcr2
		ON mcr2.wCurrCode = f.wSettleCurrCode 


	SELECT * FROM @sRtnList srl

	if object_id('tempdb..#ForeignList') is not null
    drop table #ForeignList

END
GO
