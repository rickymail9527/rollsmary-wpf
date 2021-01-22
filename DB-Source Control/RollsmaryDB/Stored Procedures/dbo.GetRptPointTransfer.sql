SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE  [dbo].[GetRptPointTransfer]
(
/*
	版面:		報表:   月息&即出積分調配報表 
	Remark:		OP#4953  月息&即出積分調配報表 
	exec  [dbo].[GetRptPointTransfer] '','','',''
*/
	@pYearMth VARCHAR(6),
	@pAgentCodeIn	VARCHAR(14),
	@pLineGrp NVARCHAR(10) ,	
	@pLocationGrp VARCHAR(15) 
)
AS
BEGIN

	SET NOCOUNT ON;
	SET XACT_ABORT ON  --  automatically rolls back the current transaction when a Transact-SQL statement raises a run-time error

		DECLARE @sResult AS TABLE(
				wRowNum		INT,
				wIsTotal	INT,		--0表示Detail,1表示總計;用於排序
				wType	VARCHAR(1), --M表示月息;Q表示即出;
				wAgentCodeIn	VARCHAR(14),
				wAgentCName	NVARCHAR(30),
				wAgentNo	NVARCHAR(20),
				 --馬尼拉匯出積分至澳門
				wRpt_ManilaToMacau_Point_HKD NUMERIC(18,4),
				wRpt_ManilaToMacau_Point_PHP NUMERIC(18,4),
				wRpt_ManilaToMacau_Point_TWD NUMERIC(18,4),
				wRpt_ManilaToMacau_Point_CNY NUMERIC(18,4),
			
				--馬尼拉匯出積分至越南
				wRpt_ManilaToViet_Point_HKD NUMERIC(18,4),
				wRpt_ManilaToViet_Point_PHP NUMERIC(18,4),
				wRpt_ManilaToViet_Point_TWD NUMERIC(18,4),
				wRpt_ManilaToViet_Point_CNY NUMERIC(18,4),

				--馬尼拉匯出積分至澳洲
				wRpt_ManilaToAustralia_Point_HKD NUMERIC(18,4),
				wRpt_ManilaToAustralia_Point_PHP NUMERIC(18,4),
				wRpt_ManilaToAustralia_Point_TWD NUMERIC(18,4),
				wRpt_ManilaToAustralia_Point_CNY NUMERIC(18,4),

				--馬尼拉匯出積分至韓國
				wRpt_ManilaToKorea_Point_HKD NUMERIC(18,4),
				wRpt_ManilaToKorea_Point_PHP NUMERIC(18,4),
				wRpt_ManilaToKorea_Point_TWD NUMERIC(18,4),
				wRpt_ManilaToKorea_Point_CNY NUMERIC(18,4),

				--澳門匯出積分至馬尼拉
				wRpt_MacauToManila_Point_HKD NUMERIC(18,4),
				wRpt_MacauToManila_Point_CNY NUMERIC(18,4),

				--澳門匯出積分至越南
				wRpt_MacauToVietnam_Point_HKD NUMERIC(18,4),
				wRpt_MacauToVietnam_Point_CNY NUMERIC(18,4),

				--澳門匯出積分至澳洲
				wRpt_MacauToAustralia_Point_HKD NUMERIC(18,4),
				wRpt_MacauToAustralia_Point_CNY NUMERIC(18,4),

				--澳門匯出積分至韓國
				wRpt_MacauToKorea_Point_HKD NUMERIC(18,4),
				wRpt_MacauToKorea_Point_CNY NUMERIC(18,4),

				--越南匯出積分至澳門
				wRpt_VietnamToMacau_Point_HKD NUMERIC(18,4),
				wRpt_VietnamToMacau_Point_CNY NUMERIC(18,4),

				--越南匯出積分至馬尼拉
				wRpt_VietnamToManila_Point_HKD NUMERIC(18,4),
				wRpt_VietnamToManila_Point_CNY NUMERIC(18,4),

				--越南匯出積分至澳洲
				wRpt_VietnamToAustralia_Point_HKD NUMERIC(18,4),
				wRpt_VietnamToAustralia_Point_CNY NUMERIC(18,4),

				--越南匯出積分至韓國
				wRpt_VietnamToKorea_Point_HKD NUMERIC(18,4),
				wRpt_VietnamToKorea_Point_CNY NUMERIC(18,4),


				--澳洲匯出積分至澳門
				wRpt_AustraliaToMacau_Point_HKD NUMERIC(18,4),
				wRpt_AustraliaToMacau_Point_CNY NUMERIC(18,4),

				--澳洲匯出積分至馬尼拉
				wRpt_AustraliaToManila_Point_HKD NUMERIC(18,4),
				wRpt_AustraliaToManila_Point_CNY NUMERIC(18,4),

				--澳洲匯出積分至越南
				wRpt_AustraliaToVietnam_Point_HKD NUMERIC(18,4),
				wRpt_AustraliaToVietnam_Point_CNY NUMERIC(18,4),

				--澳洲匯出積分至韓國
				wRpt_AustraliaToKorea_Point_HKD NUMERIC(18,4),
				wRpt_AustraliaToKorea_Point_CNY NUMERIC(18,4)
		)
	
		/*for demo	
		SELECT * FROM @sResult ; 
		RETURN;
		*/

		DECLARE @sLineGrpLst TABLE
		(
			wLineGrp nvarchar(2)
		);

		SET @pYearMth = ISNULL(@pYearMth,'');
		SET @pLineGrp = ISNULL(@pLineGrp,'');
		SET @pLocationGrp = ISNULL(@pLocationGrp,'');
		SET @pAgentCodeIn = ISNULL(@pAgentCodeIn,'');


		SELECT mc.wCurrCode, 
		   wTitle = ISNULL(ml.wTitle,mc.wLocation),
		   mc.wLocation, 
		   wLocationGrp = ISNULL(mc.wLocationGrp, '')
		into #sLocGrp
		FROM 
			mCompany mc 
		LEFT JOIN 
			mLookUp ml on mc.wLocation=ml.wCode 
		WHERE 
			ml.wType='COUNTRY' 
		and 
			ml.wActive='Y'
		and
			mc.wStatus= 'A'
		AND (@pLocationGrp = '' Or wLocationGrp = @pLocationGrp)
		GROUP BY 
		   mc.wCurrCode,ml.wTitle,mc.wLocation,mc.wLocationGrp

		IF (@pLineGrp = '')
		BEGIN
			INSERT INTO @sLineGrpLst
				Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @pYearMth, @pLocationGrp) Where wLineGrp != '';
		END
		ELSE
		BEGIN
			INSERT INTO @sLineGrpLst SELECT @pLineGrp
		END


		;WITH  cteAllSettleTranInstant AS (
			SELECT RowID, wYearMth, wCompNo, wCageCodeIn, wAgentCodeIn, wCurrCode, wC_Roll, wC_Comm, wC_Drink, wMI_Roll,
				wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, wCI_Roll, wCI_Comm, wCI_Drink, wMI_Comm, wMI_Drink,
				wBFDrink, wBFExp, wBFExpDeduct, wPenalty, wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, 
				wDrinkRemain, wDrinkToNextMonth, wDrinkToCash, wExpRemain, wCommission, wCommissionCutoff, wCurDateTime, 
				wGlobalPoint_InHKD, wGlobalPoint_InForeignCurr, wCommissionHKD, wCommissionCutoffHKD, wSettleTranNo
			FROM dbo.eSettleTranInstant AS esti WITH (NOLOCK)
			UNION ALL
			SELECT RowID, wYearMth, wCompNo, wCageCodeIn, wAgentCodeIn, wCurrCode, wC_Roll, wC_Comm, wC_Drink, wMI_Roll,
				wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, wCI_Roll, wCI_Comm, wCI_Drink, wMI_Comm, wMI_Drink,
				wBFDrink, wBFExp, wBFExpDeduct, wPenalty, wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, 
				wDrinkRemain, wDrinkToNextMonth, wDrinkToCash, wExpRemain, wCommission, wCommissionCutoff, wCurDateTime, 
				wGlobalPoint_InHKD, wGlobalPoint_InForeignCurr, wCommissionHKD, wCommissionCutoffHKD, wSettleTranNo 
			FROM arch.vwSettleTranInstant AS vsti WITH (NOLOCK)
		),cteAllSettleTranInstantDtlSum AS (
			SELECT RowID, wAgentCodeIn, wTranType, wItemCode,wPt_LocationGrp,wPt_CurrCode,wPt_ShareAmount,wPt_NonShareAmount,wPt_SettleLocationGrp,wPt_SettleCurrCode, wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY, wRpt_Macau_NonShare_HKD,	wRpt_Macau_NonShare_CNY,
				wRpt_Philip_HKD, wRpt_Philip_CNY,	wRpt_Philip_PHP, wRpt_Aust_AUD,	  wRpt_Aust_HKD, wRpt_Aust_CNY, wRpt_Korea_KRW, wRpt_Korea_CNY, 
				wRpt_Viet_HKD, wRpt_Viet_CNY, wSettleTranNo, wRpt_Philip_TWD,wPt_FxRateDaily FROM dbo.eSettleTranInstantDtlSum AS ertdr WITH (NOLOCK)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wTranType, wItemCode, wPt_LocationGrp,wPt_CurrCode,wPt_ShareAmount,wPt_NonShareAmount,wPt_SettleLocationGrp,wPt_SettleCurrCode, wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY, wRpt_Macau_NonShare_HKD,	wRpt_Macau_NonShare_CNY,
				wRpt_Philip_HKD, wRpt_Philip_CNY,	wRpt_Philip_PHP, wRpt_Aust_AUD,	  wRpt_Aust_HKD, wRpt_Aust_CNY, wRpt_Korea_KRW, wRpt_Korea_CNY, 
				wRpt_Viet_HKD, wRpt_Viet_CNY, wSettleTranNo, wRpt_Philip_TWD,wPt_FxRateDaily FROM arch.vwSettleTranInstantDtlSum AS vrtdr WITH (NOLOCK)
		),
		cteSettleInfo AS (
			SELECT 
				0 AS wIsTotal,'Q' AS wType,
				c.wAgentCodeIn,ma.wCName AS wAgentCName,ma.wAgentCode_Old AS wAgentNo,									 
				SUM((CASE WHEN l.wLocation = 'manila' AND l2.wLocation = 'macau' AND c.wPt_CurrCode = 'HKD'  THEN c.wPt_ShareAmount + c.wPt_NonShareAmount ELSE 0 END)) AS wRpt_ManilaToMacau_Point_HKD,
				SUM((CASE WHEN l.wLocation = 'manila' AND l2.wLocation = 'macau' AND c.wPt_CurrCode = 'PHP'  THEN c.wPt_ShareAmount + c.wPt_NonShareAmount ELSE 0 END)) AS wRpt_ManilaToMacau_Point_PHP,
				SUM((CASE WHEN l.wLocation = 'manila' AND l2.wLocation = 'macau' AND c.wPt_CurrCode = 'TWD'  THEN c.wPt_ShareAmount + c.wPt_NonShareAmount ELSE 0 END)) AS wRpt_ManilaToMacau_Point_TWD,
				SUM((CASE WHEN l.wLocation = 'manila' AND l2.wLocation = 'macau' AND c.wPt_CurrCode = 'CNY'  THEN c.wPt_ShareAmount + c.wPt_NonShareAmount ELSE 0 END)) AS wRpt_ManilaToMacau_Point_CNY,

				SUM((CASE WHEN l.wLocation = 'manila' AND l2.wLocation = 'vietnam' AND c.wPt_CurrCode = 'HKD'  THEN c.wPt_ShareAmount + c.wPt_NonShareAmount ELSE 0 END)) AS wRpt_ManilaToViet_Point_HKD,
				SUM((CASE WHEN l.wLocation = 'manila' AND l2.wLocation = 'vietnam' AND c.wPt_CurrCode = 'PHP'  THEN c.wPt_ShareAmount + c.wPt_NonShareAmount ELSE 0 END)) AS wRpt_ManilaToViet_Point_PHP,
				SUM((CASE WHEN l.wLocation = 'manila' AND l2.wLocation = 'vietnam' AND c.wPt_CurrCode = 'TWD'  THEN c.wPt_ShareAmount + c.wPt_NonShareAmount ELSE 0 END)) AS wRpt_ManilaToViet_Point_TWD,
				SUM((CASE WHEN l.wLocation = 'manila' AND l2.wLocation = 'vietnam' AND c.wPt_CurrCode = 'CNY'  THEN c.wPt_ShareAmount + c.wPt_NonShareAmount ELSE 0 END)) AS wRpt_ManilaToViet_Point_CNY,

				SUM((CASE WHEN l.wLocation = 'manila' AND l2.wLocation = 'australia' AND c.wPt_CurrCode = 'HKD'  THEN c.wPt_ShareAmount + c.wPt_NonShareAmount ELSE 0 END)) AS wRpt_ManilaToAustralia_Point_HKD,
				SUM((CASE WHEN l.wLocation = 'manila' AND l2.wLocation = 'australia' AND c.wPt_CurrCode = 'PHP'  THEN c.wPt_ShareAmount + c.wPt_NonShareAmount ELSE 0 END)) AS wRpt_ManilaToAustralia_Point_PHP,
				SUM((CASE WHEN l.wLocation = 'manila' AND l2.wLocation = 'australia' AND c.wPt_CurrCode = 'TWD'  THEN c.wPt_ShareAmount + c.wPt_NonShareAmount ELSE 0 END)) AS wRpt_ManilaToAustralia_Point_TWD,
				SUM((CASE WHEN l.wLocation = 'manila' AND l2.wLocation = 'australia' AND c.wPt_CurrCode = 'CNY'  THEN c.wPt_ShareAmount + c.wPt_NonShareAmount ELSE 0 END)) AS wRpt_ManilaToAustralia_Point_CNY,

				SUM((CASE WHEN l.wLocation = 'manila' AND l2.wLocation = 'korea' AND c.wPt_CurrCode = 'HKD'  THEN c.wPt_ShareAmount + c.wPt_NonShareAmount ELSE 0 END)) AS wRpt_ManilaToKorea_Point_HKD,
				SUM((CASE WHEN l.wLocation = 'manila' AND l2.wLocation = 'korea' AND c.wPt_CurrCode = 'PHP'  THEN c.wPt_ShareAmount + c.wPt_NonShareAmount ELSE 0 END)) AS wRpt_ManilaToKorea_Point_PHP,
				SUM((CASE WHEN l.wLocation = 'manila' AND l2.wLocation = 'korea' AND c.wPt_CurrCode = 'TWD'  THEN c.wPt_ShareAmount + c.wPt_NonShareAmount ELSE 0 END)) AS wRpt_ManilaToKorea_Point_TWD,
				SUM((CASE WHEN l.wLocation = 'manila' AND l2.wLocation = 'korea' AND c.wPt_CurrCode = 'CNY'  THEN c.wPt_ShareAmount + c.wPt_NonShareAmount ELSE 0 END)) AS wRpt_ManilaToKorea_Point_CNY,

				SUM((CASE WHEN l.wLocation = 'macau' AND l2.wLocation = 'manila' AND c.wPt_CurrCode = 'HKD'  THEN c.wPt_ShareAmount + c.wPt_NonShareAmount ELSE 0 END))  AS wRpt_MacauToManila_Point_HKD,
				SUM((CASE WHEN l.wLocation = 'macau' AND l2.wLocation = 'manila' AND c.wPt_CurrCode = 'CNY'  THEN c.wPt_ShareAmount + c.wPt_NonShareAmount ELSE 0 END))  AS wRpt_MacauToManila_Point_CNY,

				SUM((CASE WHEN l.wLocation = 'macau' AND l2.wLocation = 'vietnam' AND c.wPt_CurrCode = 'HKD'  THEN c.wPt_ShareAmount + c.wPt_NonShareAmount ELSE 0 END))  AS wRpt_MacauToVietnam_Point_HKD,
				SUM((CASE WHEN l.wLocation = 'macau' AND l2.wLocation = 'vietnam' AND c.wPt_CurrCode = 'CNY'  THEN c.wPt_ShareAmount + c.wPt_NonShareAmount ELSE 0 END))  AS wRpt_MacauToVietnam_Point_CNY,

				SUM((CASE WHEN l.wLocation = 'macau' AND l2.wLocation = 'australia' AND c.wPt_CurrCode = 'HKD'  THEN c.wPt_ShareAmount + c.wPt_NonShareAmount ELSE 0 END))  AS wRpt_MacauToAustralia_Point_HKD,
				SUM((CASE WHEN l.wLocation = 'macau' AND l2.wLocation = 'australia' AND c.wPt_CurrCode = 'CNY'  THEN c.wPt_ShareAmount + c.wPt_NonShareAmount ELSE 0 END))  AS wRpt_MacauToAustralia_Point_CNY,

				SUM((CASE WHEN l.wLocation = 'macau' AND l2.wLocation = 'korea' AND c.wPt_CurrCode = 'HKD'  THEN c.wPt_ShareAmount + c.wPt_NonShareAmount ELSE 0 END))  AS wRpt_MacauToKorea_Point_HKD,
				SUM((CASE WHEN l.wLocation = 'macau' AND l2.wLocation = 'korea' AND c.wPt_CurrCode = 'CNY'  THEN c.wPt_ShareAmount + c.wPt_NonShareAmount ELSE 0 END))  AS wRpt_MacauToKorea_Point_CNY,

				SUM((CASE WHEN l.wLocation = 'vietnam' AND l2.wLocation = 'macau' AND c.wPt_CurrCode = 'HKD'  THEN c.wPt_ShareAmount + c.wPt_NonShareAmount ELSE 0 END))  AS wRpt_VietnamToMacau_Point_HKD,
				SUM((CASE WHEN l.wLocation = 'vietnam' AND l2.wLocation = 'macau' AND c.wPt_CurrCode = 'CNY'  THEN c.wPt_ShareAmount + c.wPt_NonShareAmount ELSE 0 END))  AS wRpt_VietnamToMacau_Point_CNY,

				SUM((CASE WHEN l.wLocation = 'vietnam' AND l2.wLocation = 'manila' AND c.wPt_CurrCode = 'HKD'  THEN c.wPt_ShareAmount + c.wPt_NonShareAmount ELSE 0 END))  AS wRpt_VietnamToManila_Point_HKD,
				SUM((CASE WHEN l.wLocation = 'vietnam' AND l2.wLocation = 'manila' AND c.wPt_CurrCode = 'CNY'  THEN c.wPt_ShareAmount + c.wPt_NonShareAmount ELSE 0 END))  AS wRpt_VietnamToManila_Point_CNY,

				SUM((CASE WHEN l.wLocation = 'vietnam' AND l2.wLocation = 'australia' AND c.wPt_CurrCode = 'HKD'  THEN c.wPt_ShareAmount + c.wPt_NonShareAmount ELSE 0 END))  AS wRpt_VietnamToAustralia_Point_HKD,
				SUM((CASE WHEN l.wLocation = 'vietnam' AND l2.wLocation = 'australia' AND c.wPt_CurrCode = 'CNY'  THEN c.wPt_ShareAmount + c.wPt_NonShareAmount ELSE 0 END))  AS wRpt_VietnamToAustralia_Point_CNY,

				SUM((CASE WHEN l.wLocation = 'vietnam' AND l2.wLocation = 'korea' AND c.wPt_CurrCode = 'HKD'  THEN c.wPt_ShareAmount + c.wPt_NonShareAmount ELSE 0 END))  AS wRpt_VietnamToKorea_Point_HKD,
				SUM((CASE WHEN l.wLocation = 'vietnam' AND l2.wLocation = 'korea' AND c.wPt_CurrCode = 'CNY'  THEN c.wPt_ShareAmount + c.wPt_NonShareAmount ELSE 0 END))  AS wRpt_VietnamToKorea_Point_CNY,

				SUM((CASE WHEN l.wLocation = 'australia' AND l2.wLocation = 'macau' AND c.wPt_CurrCode = 'HKD'  THEN c.wPt_ShareAmount + c.wPt_NonShareAmount ELSE 0 END))  AS wRpt_AustraliaToMacau_Point_HKD,
				SUM((CASE WHEN l.wLocation = 'australia' AND l2.wLocation = 'macau' AND c.wPt_CurrCode = 'CNY'  THEN c.wPt_ShareAmount + c.wPt_NonShareAmount ELSE 0 END))  AS wRpt_AustraliaToMacau_Point_CNY,

				SUM((CASE WHEN l.wLocation = 'australia' AND l2.wLocation = 'manila' AND c.wPt_CurrCode = 'HKD'  THEN c.wPt_ShareAmount + c.wPt_NonShareAmount ELSE 0 END))  AS wRpt_AustraliaToManila_Point_HKD,
				SUM((CASE WHEN l.wLocation = 'australia' AND l2.wLocation = 'manila' AND c.wPt_CurrCode = 'CNY'  THEN c.wPt_ShareAmount + c.wPt_NonShareAmount ELSE 0 END))  AS wRpt_AustraliaToManila_Point_CNY,

				SUM((CASE WHEN l.wLocation = 'australia' AND l2.wLocation = 'vietnam' AND c.wPt_CurrCode = 'HKD'  THEN c.wPt_ShareAmount + c.wPt_NonShareAmount ELSE 0 END))  AS wRpt_AustraliaToVietnam_Point_HKD,
				SUM((CASE WHEN l.wLocation = 'australia' AND l2.wLocation = 'vietnam' AND c.wPt_CurrCode = 'CNY'  THEN c.wPt_ShareAmount + c.wPt_NonShareAmount ELSE 0 END))  AS wRpt_AustraliaToVietnam_Point_CNY,

				SUM((CASE WHEN l.wLocation = 'australia' AND l2.wLocation = 'korea' AND c.wPt_CurrCode = 'HKD'  THEN c.wPt_ShareAmount + c.wPt_NonShareAmount ELSE 0 END))  AS wRpt_AustraliaToKorea_Point_HKD,
				SUM((CASE WHEN l.wLocation = 'australia' AND l2.wLocation = 'korea' AND c.wPt_CurrCode = 'CNY'  THEN c.wPt_ShareAmount + c.wPt_NonShareAmount ELSE 0 END))  AS wRpt_AustraliaToKorea_Point_CNY						
			FROM 
				cteAllSettleTranInstantDtlSum c WITH (NOLOCK)
			LEFT JOIN cteAllSettleTranInstant AS ci ON c.wSettleTranNo = ci.wSettleTranNo AND c.wAgentCodeIn = ci.wAgentCodeIn
			INNER JOIN #sLocGrp l
				ON l.wLocationGrp = c.wPt_LocationGrp
			LEFT JOIN #sLocGrp l2
				ON l2.wLocationGrp = c.wPt_SettleLocationGrp
			LEFT JOIN 
				dbo.mAgent ma ON c.wAgentCodeIn = ma.wAgentCodeIn
			LEFT JOIN @sLineGrpLst g ON g.wLineGrp IN (ma.wLineGrp, ma.wViewGrp)
			WHERE 
				  c.wTranType ='PT'			
				  AND ISNULL(c.wPt_LocationGrp,'') <> ISNULL(c.wPt_SettleLocationGrp,'')
				  AND (@pLocationGrp = '' OR c.wPt_LocationGrp = @pLocationGrp)
				  AND (@pAgentCodeIn = '' OR c.wAgentCodeIn = @pAgentCodeIn)
				  AND (@pYearMth = '' OR ci.wYearMth = @pYearMth)
			GROUP BY c.wAgentCodeIn, ma.wCName,ma.wAgentCode_Old
		)
		INSERT INTO @sResult
		        (wRowNum, wIsTotal, wType, wAgentCodeIn, wAgentCName,wAgentNo, wRpt_ManilaToMacau_Point_HKD, wRpt_ManilaToMacau_Point_PHP, wRpt_ManilaToMacau_Point_TWD, wRpt_ManilaToMacau_Point_CNY,
					wRpt_ManilaToViet_Point_HKD, wRpt_ManilaToViet_Point_PHP, wRpt_ManilaToViet_Point_TWD, wRpt_ManilaToViet_Point_CNY, wRpt_ManilaToAustralia_Point_HKD, wRpt_ManilaToAustralia_Point_PHP,
					wRpt_ManilaToAustralia_Point_TWD, wRpt_ManilaToAustralia_Point_CNY, wRpt_ManilaToKorea_Point_HKD, wRpt_ManilaToKorea_Point_PHP, wRpt_ManilaToKorea_Point_TWD, wRpt_ManilaToKorea_Point_CNY, 
					wRpt_MacauToManila_Point_HKD, wRpt_MacauToManila_Point_CNY, wRpt_MacauToVietnam_Point_HKD, wRpt_MacauToVietnam_Point_CNY, wRpt_MacauToAustralia_Point_HKD, wRpt_MacauToAustralia_Point_CNY,
					wRpt_MacauToKorea_Point_HKD, wRpt_MacauToKorea_Point_CNY, wRpt_VietnamToMacau_Point_HKD, wRpt_VietnamToMacau_Point_CNY, wRpt_VietnamToManila_Point_HKD, wRpt_VietnamToManila_Point_CNY,
					wRpt_VietnamToAustralia_Point_HKD, wRpt_VietnamToAustralia_Point_CNY, wRpt_VietnamToKorea_Point_HKD, wRpt_VietnamToKorea_Point_CNY, wRpt_AustraliaToMacau_Point_HKD, wRpt_AustraliaToMacau_Point_CNY, 
					wRpt_AustraliaToManila_Point_HKD, wRpt_AustraliaToManila_Point_CNY, wRpt_AustraliaToVietnam_Point_HKD, wRpt_AustraliaToVietnam_Point_CNY, wRpt_AustraliaToKorea_Point_HKD, wRpt_AustraliaToKorea_Point_CNY )	
		SELECT ROW_NUMBER()OVER(ORDER BY wAgentCodeIn) AS wRowNum,
					wIsTotal, wType, wAgentCodeIn, wAgentCName,wAgentNo, wRpt_ManilaToMacau_Point_HKD, wRpt_ManilaToMacau_Point_PHP, wRpt_ManilaToMacau_Point_TWD, wRpt_ManilaToMacau_Point_CNY,
					wRpt_ManilaToViet_Point_HKD, wRpt_ManilaToViet_Point_PHP, wRpt_ManilaToViet_Point_TWD, wRpt_ManilaToViet_Point_CNY, wRpt_ManilaToAustralia_Point_HKD, wRpt_ManilaToAustralia_Point_PHP,
					wRpt_ManilaToAustralia_Point_TWD, wRpt_ManilaToAustralia_Point_CNY, wRpt_ManilaToKorea_Point_HKD, wRpt_ManilaToKorea_Point_PHP, wRpt_ManilaToKorea_Point_TWD, wRpt_ManilaToKorea_Point_CNY, 
					wRpt_MacauToManila_Point_HKD, wRpt_MacauToManila_Point_CNY, wRpt_MacauToVietnam_Point_HKD, wRpt_MacauToVietnam_Point_CNY, wRpt_MacauToAustralia_Point_HKD, wRpt_MacauToAustralia_Point_CNY,
					wRpt_MacauToKorea_Point_HKD, wRpt_MacauToKorea_Point_CNY, wRpt_VietnamToMacau_Point_HKD, wRpt_VietnamToMacau_Point_CNY, wRpt_VietnamToManila_Point_HKD, wRpt_VietnamToManila_Point_CNY,
					wRpt_VietnamToAustralia_Point_HKD, wRpt_VietnamToAustralia_Point_CNY, wRpt_VietnamToKorea_Point_HKD, wRpt_VietnamToKorea_Point_CNY, wRpt_AustraliaToMacau_Point_HKD, wRpt_AustraliaToMacau_Point_CNY, 
					wRpt_AustraliaToManila_Point_HKD, wRpt_AustraliaToManila_Point_CNY, wRpt_AustraliaToVietnam_Point_HKD, wRpt_AustraliaToVietnam_Point_CNY, wRpt_AustraliaToKorea_Point_HKD, wRpt_AustraliaToKorea_Point_CNY 
				FROM cteSettleInfo AS data
		UNION ALL
		SELECT	NULL AS wRowNum,
					1 AS  wIsTotal,'Q' AS wType, NULL AS  wAgentCodeIn,  N'總計' AS  wAgentCName, NULL AS wAgentNo, 
					SUM(wRpt_ManilaToMacau_Point_HKD) AS wRpt_ManilaToMacau_Point_HKD, SUM(wRpt_ManilaToMacau_Point_PHP) AS wRpt_ManilaToMacau_Point_PHP, SUM(wRpt_ManilaToMacau_Point_TWD) AS wRpt_ManilaToMacau_Point_TWD,
					SUM(wRpt_ManilaToMacau_Point_CNY) AS wRpt_ManilaToMacau_Point_CNY, SUM(wRpt_ManilaToViet_Point_HKD) AS wRpt_ManilaToViet_Point_HKD, SUM(wRpt_ManilaToViet_Point_PHP) AS wRpt_ManilaToViet_Point_PHP,
					SUM(wRpt_ManilaToViet_Point_TWD) AS wRpt_ManilaToViet_Point_TWD, SUM(wRpt_ManilaToViet_Point_CNY) AS wRpt_ManilaToViet_Point_CNY, SUM(wRpt_ManilaToAustralia_Point_HKD) AS wRpt_ManilaToAustralia_Point_HKD, 
					SUM(wRpt_ManilaToAustralia_Point_PHP) AS wRpt_ManilaToAustralia_Point_PHP, SUM(wRpt_ManilaToAustralia_Point_TWD) AS wRpt_ManilaToAustralia_Point_TWD, SUM(wRpt_ManilaToAustralia_Point_CNY) AS wRpt_ManilaToAustralia_Point_CNY, 
					SUM(wRpt_ManilaToKorea_Point_HKD) AS wRpt_ManilaToKorea_Point_HKD, SUM(wRpt_ManilaToKorea_Point_PHP) AS wRpt_ManilaToKorea_Point_PHP, SUM(wRpt_ManilaToKorea_Point_TWD) AS wRpt_ManilaToKorea_Point_TWD, SUM(wRpt_ManilaToKorea_Point_CNY) AS wRpt_ManilaToKorea_Point_CNY,
					SUM(wRpt_MacauToManila_Point_HKD) AS wRpt_MacauToManila_Point_HKD, SUM(wRpt_MacauToManila_Point_CNY) AS wRpt_MacauToManila_Point_CNY, SUM(wRpt_MacauToVietnam_Point_HKD) AS wRpt_MacauToVietnam_Point_HKD, SUM(wRpt_MacauToVietnam_Point_CNY) AS wRpt_MacauToVietnam_Point_CNY,
					SUM(wRpt_MacauToAustralia_Point_HKD) AS wRpt_MacauToAustralia_Point_HKD, SUM(wRpt_MacauToAustralia_Point_CNY) AS wRpt_MacauToAustralia_Point_CNY, SUM(wRpt_MacauToKorea_Point_HKD) AS wRpt_MacauToKorea_Point_HKD, SUM(wRpt_MacauToKorea_Point_CNY) AS wRpt_MacauToKorea_Point_CNY,
					SUM(wRpt_VietnamToMacau_Point_HKD) AS wRpt_VietnamToMacau_Point_HKD, SUM(wRpt_VietnamToMacau_Point_CNY) AS wRpt_VietnamToMacau_Point_CNY, SUM(wRpt_VietnamToManila_Point_HKD) AS wRpt_VietnamToManila_Point_HKD, SUM(wRpt_VietnamToManila_Point_CNY) AS wRpt_VietnamToManila_Point_CNY,
					SUM(wRpt_VietnamToAustralia_Point_HKD) AS wRpt_VietnamToAustralia_Point_HKD, SUM(wRpt_VietnamToAustralia_Point_CNY) AS wRpt_VietnamToAustralia_Point_CNY, SUM(wRpt_VietnamToKorea_Point_HKD) AS wRpt_VietnamToKorea_Point_HKD, SUM(wRpt_VietnamToKorea_Point_CNY) AS wRpt_VietnamToKorea_Point_CNY, 
					SUM(wRpt_AustraliaToMacau_Point_HKD) AS wRpt_AustraliaToMacau_Point_HKD, SUM(wRpt_AustraliaToMacau_Point_CNY) AS wRpt_AustraliaToMacau_Point_CNY, SUM(wRpt_AustraliaToManila_Point_HKD) AS wRpt_AustraliaToManila_Point_HKD, SUM(wRpt_AustraliaToManila_Point_CNY) AS wRpt_AustraliaToManila_Point_CNY, 
					SUM(wRpt_AustraliaToVietnam_Point_HKD) AS wRpt_AustraliaToVietnam_Point_HKD, SUM(wRpt_AustraliaToVietnam_Point_CNY) AS wRpt_AustraliaToVietnam_Point_CNY, SUM(wRpt_AustraliaToKorea_Point_HKD) AS wRpt_AustraliaToKorea_Point_HKD,SUM(wRpt_AustraliaToKorea_Point_CNY) AS wRpt_AustraliaToKorea_Point_CNY  
			    FROM cteSettleInfo AS data		




		SELECT wRowNum, wIsTotal, wType, wAgentCodeIn, wAgentCName,wAgentNo, wRpt_ManilaToMacau_Point_HKD, wRpt_ManilaToMacau_Point_PHP, wRpt_ManilaToMacau_Point_TWD, wRpt_ManilaToMacau_Point_CNY,
					wRpt_ManilaToViet_Point_HKD, wRpt_ManilaToViet_Point_PHP, wRpt_ManilaToViet_Point_TWD, wRpt_ManilaToViet_Point_CNY, wRpt_ManilaToAustralia_Point_HKD, wRpt_ManilaToAustralia_Point_PHP,
					wRpt_ManilaToAustralia_Point_TWD, wRpt_ManilaToAustralia_Point_CNY, wRpt_ManilaToKorea_Point_HKD, wRpt_ManilaToKorea_Point_PHP, wRpt_ManilaToKorea_Point_TWD, wRpt_ManilaToKorea_Point_CNY, 
					wRpt_MacauToManila_Point_HKD, wRpt_MacauToManila_Point_CNY, wRpt_MacauToVietnam_Point_HKD, wRpt_MacauToVietnam_Point_CNY, wRpt_MacauToAustralia_Point_HKD, wRpt_MacauToAustralia_Point_CNY,
					wRpt_MacauToKorea_Point_HKD, wRpt_MacauToKorea_Point_CNY, wRpt_VietnamToMacau_Point_HKD, wRpt_VietnamToMacau_Point_CNY, wRpt_VietnamToManila_Point_HKD, wRpt_VietnamToManila_Point_CNY,
					wRpt_VietnamToAustralia_Point_HKD, wRpt_VietnamToAustralia_Point_CNY, wRpt_VietnamToKorea_Point_HKD, wRpt_VietnamToKorea_Point_CNY, wRpt_AustraliaToMacau_Point_HKD, wRpt_AustraliaToMacau_Point_CNY, 
					wRpt_AustraliaToManila_Point_HKD, wRpt_AustraliaToManila_Point_CNY, wRpt_AustraliaToVietnam_Point_HKD, wRpt_AustraliaToVietnam_Point_CNY, wRpt_AustraliaToKorea_Point_HKD, wRpt_AustraliaToKorea_Point_CNY
		FROM @sResult;


		IF OBJECT_ID('tempdb..#sLocGrp') IS NOT NULL
			DROP TABLE #sLocGrp;
END
		 



GO
