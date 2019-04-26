SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[spqGetOperateAppCompanyWinLossLst]
(
	/*
		exec test.spqGetOperateAppCompanyWinLossLst '11/01/2013', '12/20/2013'
	*/
	@pFromDatetime		DATETIME2 = '2013-12-01',
    @pToDatetime		DATETIME2 = '9999-12-31'
)
AS
BEGIN
	SET NOCOUNT ON;
    Declare @sCurrCode  nvarchar(5)
	Declare @sCurrCName  nvarchar(20)
	SET @sCurrCode = 'HKD'
	SET @sCurrCName = '港幣'
	-- 有太股的 operateTran
    ;WITH cteMainCompTran AS (
    	SELECT
        	DISTINCT
        	otc.wOperateTranRID, oc.RowID AS wOperateCompRID
        FROM
        	eOperateTranComp otc
        INNER JOIN
        	mOperateComp oc ON otc.wOperateCompRID = oc.RowID
        WHERE
        	oc.wMain = 1
    ), --第一場
    cteOperateTran AS (
		/* 	OperateTran wStatus: 設定中，未開場, 2: 在場, 3: 離場, 	4: 結算	
			OperateTranDtl wOperateStatus: 1 設定中, 2 要求開場, 3 要求修改, 4 要求取消, 5 要求加彩, 6 要求離場, 9 已取消, 10 已離場	 */	
		Select ot.RowID as wOperateTranRID, ot.wLastSeqNo, otds.wGameSite, otds.wCapitalCurrCode, otds.wPlayType, 
				dbo.fnCalcFxRate(otds.wCapitalFxRate, otds.wCapitalFxRateDiv, otds.wCustFxRate, otds.wCustFxRateDiv) as wFxRate,
				sum(isnull(otde.wCapital,0)) as wCapital, sum(isnull(otd.wRolling,0)) as wRolling, sum(isnull(otd.wWinLoss,0)) as wWinLoss,
				isnull(otde.wGunterLogin, '') as wGunterLogin, isnull(otde.wGunterPassword, '') as wGunterPassword, otds.wExternalAgentCodeName
			From eOperateTran ot		
				inner Join eOperateTranDtl otds on otds.wOperateTranRID = ot.RowID And otds.wSeqNo = 1	
				Left Join eOperateTranDtl otde on otde.wOperateTranRID = ot.RowID And otde.wSeqNo = ot.wLastSeqNo
				Left Join eOperateTranDtl otd on otd.wOperateTranRID = ot.RowID 
					And Not ((otd.wStatusOperate ='4' And otd.wStatusPlace ='2') Or otd.wStatusOperate ='9')
			Where ot.wStatus != '1' 				
				And (ot.wEndDate is null Or ot.wEndDate BETWEEN @pFromDatetime AND @pToDatetime)
			Group by ot.RowID, ot.wLastSeqNo, otds.wGameSite, otds.wCapitalCurrCode, otds.wCapitalFxRate, otds.wCapitalFxRateDiv, 
					otds.wCustFxRate, otds.wCustFxRateDiv, otds.wPlayType, otde.wGunterLogin, otde.wGunterPassword, otds.wExternalAgentCodeName
    )
	SELECT
    	ot.RowID, ot.wRefNo, ot.wAgentCodeIn, otd.wCapitalCurrCode as wCurrCode, c.wCName as wCurrCName, 
		otd.wCapitalCurrCode, otd.wFxRate, isnull(otd.wCapital,0) as wCapital, isnull(otd.wRolling,0) as wRolling, isnull(otd.wWinLoss,0) as wWinLoss,
        ot.wCapitalHKD, ot.wRollingHKD, ot.wWinLossHKD,
        ot.wMutiplyPercentage, 
        wDateTime = isnull(ot.wEndDate, ot.wStartDate), 
		wOpCapitalSubmittedHKD = ot.wRollingHKD * (ot.wMutiplyPercentage / 100),
		ot.wCurDateTime,
		ot.wStartDate,
		ot.wEndDate,
		ot.wIntroducer,
        ot.wCompCommRate,
        wGameSite = lu.wTitle,
        -- NULL 係未結算, 0 係平手, 所以唔用ISNULL
		wCompWinLossHKD = ots.wRealWinLossHKD + ots.wRealWinLossDiffHKD, --ISNULL(ots.wRealWinLossHKD, 0),
        ot.wStatus,
        wPlayType = CASE otd.wPlayType WHEN 'TEL' THEN '電投' WHEN 'LIVE' THEN '現場' END,
		wPlayTypeURL = CASE otd.wPlayType WHEN  'TEL' THEN 'https://www.ms818.com/mobile' WHEN 'LIVE' THEN '' END,
        ot.wLastSeqNo, isnull(otd.wGunterLogin, '') as wGunterLogin, isnull(otd.wGunterPassword, '') as wGunterPassword,
        wAgentCode = a.wAgentCode, wAgentCName = ISNULL(a.wCName, otd.wExternalAgentCodeName)
    FROM
		cteOperateTran otd
    INNER JOIN
		eOperateTran ot on ot.RowID = otd.wOperateTranRID
	LEFT JOIN
		mCurrency c on c.wCurrCode = otd.wCapitalCurrCode
	LEFT JOIN
    	mAgent a ON ot.wAgentCodeIn = a.wAgentCodeIn
    INNER JOIN
    	cteMainCompTran fil ON ot.RowID = fil.wOperateTranRID
    LEFT JOIN
    	eOperateTranSettle ots ON ot.RowID = ots.wOperateTranRID AND ots.wType = 'COMP' AND fil.wOperateCompRID = ots.wOperateCompRID
    LEFT JOIN
    	mLookUp lu ON otd.wGameSite = lu.wCode AND lu.wType = 'OPERATESITE' AND lu.wActive = 'Y'	
	where ot.wIntroducer ='1000031423'
	ORDER BY
    	ot.wEndDate DESC, ot.wCurDateTime desc
END



GO
