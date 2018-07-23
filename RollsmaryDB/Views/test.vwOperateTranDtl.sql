SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW [test].[vwOperateTranDtl]
AS

WITH cteOperateTranSeqNo AS (
	SELECT
    	wOperateTranRID,
        wLastSeqNo = MAX(wSeqNo),
        wRolling = SUM(wRolling),
        wWinLoss = SUM(wWinLoss)
    FROM
    	eOperateTranDtl
    WHERE
    	wStatusOperate != '9'
    GROUP BY
    	wOperateTranRID
)
--,cteMainCompInvolve AS (
--	SELECT DISTINCT
--			otd.wOperateTranRID
--        FROM
--			eOperateTranComp otd
--		INNER JOIN
--           	mOperateComp oc ON otd.wOperateCompRID = oc.RowID
--		WHERE
--            oc.wMain = 1
--)
select	
		otd.RowID, otd.wOperateTranRID, otd.wSeqNo, otd.wCompNo, otd.wCageCodeIn, otd.wCurDateTime, 
        otd.wDate, otd.wShift, otd.wGunterID, otd.wPeriodCodeIn, otd.wGameSite, otd.wGameSiteTax, 
        otd.wAgentCodeIn, otd.wIntroducer, otd.wRollTranNo, otd.wMutiplyPercentage, otd.wCommType, 
        otd.wCommRate, otd.wTableName, otd.wPlayType, otd.wRemark, otd.wStatusPlace, 
        otd.wStatusOperate, otd.wStatusSMS, otd.wCapital, otd.wCapitalTemp, otd.wCapitalTempSMS,
        otd.wCapitalCurrCode, otd.wCapitalFxRate, 
        otd.wCustAmount, otd.wCustCurrCode, otd.wCustFxRate, otd.wAmount, otd.wRolling, 
        otd.wWinLoss, otd.wUpdBy, otd.wUpdDt, 
        otd.wStartBy, otd.wEndBy, otd.wSendAgentSMS, otd.wOpenBalance, otd.wOpenBalanceRemark, 
        otd.wMainDailySeqNo,
        
        otd.wGunterLogin, otd.wGunterPassword, otd.wExternalAgentCodeName,
        otd.wFollowStaff, otd.wCapitalFxRateDiv, otd.wCustFxRateDiv, otd.wCapitalTempRemark,
        otd.wCustToCompFxRate, otd.wCustToCompFxRateDiv,
        otd.wCapitalToCompFxRate, otd.wCapitalToCompFxRateDiv,
        otd.wOnTableCapitalAmt,
        wAgentCode =ISNULL(ma.wAgentCode, otd.wExternalAgentCodeName),
		wAgentCode_Display = ISNULL(ma.wAgentCode_Display, otd.wExternalAgentCodeName),
		wAgentCName = ISNULL(ma.wCName, otd.wExternalAgentCodeName),
		mab.wAgentCode_Display as wIntroducerAgentCode_Display,
		p.wCName as wUpdCName, p.wName as wUpdEName,
        pS.wCName as wStartByCName,
        pE.wCName AS wEndByCName,
        
        ot.wIsMainIntroduce,
		ot.wCustomerRID,
		ot.wRollingHKD as wttlRolling,
		ot.wWinLossHKD as wttlWinLose,
		ot.wCapitalHKD as wttlCapital,
        wTotalCurRolling = ISNULL(seq.wRolling, 0),
        wTotalCurWinLoss = ISNULL(seq.wWinLoss, 0),
        wLastSeqCapital = otdLast.wCapital,
        wLastSeqCustCurrency = otdLast.wCustCurrCode,
        wLastSeqCapitalCurrency = otdLast.wCapitalCurrCode,
        wLastSeqCustFxRate = dbo.fnZeroThanOneElseValue(otdLast.wCustFxRate) / dbo.fnZeroThanOneElseValue(otd.wCustFxRateDiv),
        wLastSeqCapitalFxRate = dbo.fnZeroThanOneElseValue(otdLast.wCapitalFxRate) / dbo.fnZeroThanOneElseValue(otd.wCapitalFxRateDiv),
        wLastSeqCommRate = otdLast.wCommRate,
        wLastSeqCustCurrencyCName = curCust.wCName,
        wLastSeqCapitalCurrencyCName = curCap.wCName,
		ot.wRefNo,
        ot.wSPIOURefNo,
		ot.RowID as wHRowID,
		ot.wCompCommRate,
        ot.wEndDate,
        wCustCName = ISNULL(c.wCustCName, ot.wCustCName),
        seq.wLastSeqNo,
        wGameSiteName = lu.wTitle,
        wIntroducerAgentCName = mab.wCName,
		wNewGameSite = CAST('' AS NVARCHAR(50)),
		wHaveStaff = ISNULL(comp.wHavePlaceStaff, 0),
        --wHaveStaff = ISNULL((CASE WHEN cteInvolve.wOperateTranRID is null THEN convert(smallint, 0) ELSE comp.wHavePlaceStaff END), 0),
        wIsAdminMode = 'N'
	From 
		eOperateTran ot
	Inner Join
		eOperateTranDtl otd on ot.RowID=otd.wOperateTranRID
    LEFT JOIN
    	cteOperateTranSeqNo seq ON ot.RowID = seq.wOperateTranRID
    LEFT JOIN
    	eOPerateTranDtl otdLast ON ot.RowID = otdLast.wOperateTranRID AND otdLast.wSeqNo = seq.wLastSeqNo
	LEFT Join 
		mAgent as ma on otd.wAgentCodeIn=ma.wAgentCodeIn
	LEFT Join 
		mAgent as mab on otd.wIntroducer=mab.wAgentCodeIn
	Left Join 
    	mUsr p on p.RowId = otd.wUpdBy
	Left Join 
    	mUsr pS on pS.RowId = otd.wStartBy
	Left Join 
    	mUsr pE on pE.RowId = otd.wEndBy
    LEFT JOIN
    	mCustomer c ON c.RowID = ot.wCustomerRID AND ot.wAgentCodeIn = c.wAgentCodeIn AND c.wStatus = 'A'
	LEFT JOIN
    	mLookup lu ON lu.wType = 'OPERATESITE' AND lu.wCode = otd.wGameSite
    LEFT JOIN
    	mCurrency curCust ON curCust.wCurrCode = otdLast.wCustCurrCode
    LEFT JOIN
    	mCurrency curCap ON curCap.wCurrCode = otdLast.wCapitalCurrCode
    LEFT JOIN
    	mCompany comp ON otd.wGameSite = comp.wCompNo AND comp.wStatus = 'A' AND comp.wHaveStaff = 1
	--LEFT JOIN
	--	cteMainCompInvolve cteInvolve on cteInvolve.wOperateTranRID = ot.RowID




GO
