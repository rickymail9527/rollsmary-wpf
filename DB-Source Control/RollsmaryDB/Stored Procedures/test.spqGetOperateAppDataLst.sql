SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[spqGetOperateAppDataLst]
(
	/*
		select * from magent where wAgentCode_Old='aar7' and wtype ='agent'
		exec test.spqGetOperateAppDataLst '2013-12-31', '2014-01-30' , 'N,N,1'
		exec test.spqGetOperateAppDataLst '2013-12-31', '2014-01-30' , 'N,Y'
	*/
	@pFromDatetime		DATETIME2 = '2013-12-01',
    @pToDatetime		DATETIME2 = '9999-12-31',
	@pParams			varchar(8000)  -- Split with ',' --> 1 : 'Y' = show current data(在場，離場) only
														 --> 2 : 'Y' = show settle data(結算) only
														 --> 3 : '0' = show all wMain, '1' - 主要來貨, '2' - 其他來貨
)
AS
BEGIN
	SET NOCOUNT ON;
    Declare @sCurrCode  nvarchar(5)
	Declare @sCurrCName  nvarchar(20)
	Declare @sShowCurrDataOnly nvarchar(1)
	Declare @sShowSettleDataOnly nvarchar(1)
	Declare @sShowIntroduceMode nvarchar(2)
	Declare @sIsMainIntroduce varchar(1)	

	SET @sShowCurrDataOnly = 'N'
	SET @sShowSettleDataOnly = 'N'
	SET @sShowIntroduceMode = '-1'

	SELECT @sShowCurrDataOnly = t.item from (select * from fnSplit(@pParams, ',') where RowID = 1) t
	SELECT @sShowSettleDataOnly = t.item from (select * from fnSplit(@pParams, ',') where RowID = 2) t
	SELECT @sShowIntroduceMode = t.item from (select * from fnSplit(@pParams, ',') where RowID = 3) t
	SET @sIsMainIntroduce = (CASE WHEN @sShowIntroduceMode = 0 THEN '' WHEN @sShowIntroduceMode = 1 THEN 'Y' ELSE 'N' END)
	--print('test:' + @sShowCurrDataOnly)
	select @sShowIntroduceMode
	SET @sCurrCode = 'HKD'
	SET @sCurrCName = '港幣'
	-- 有太股的 operateTran
    ;WITH cteMainCompTran AS (
    	--SELECT
     --   	DISTINCT
     --   	otc.wOperateTranRID, oc.RowID AS wOperateCompRID
     --   FROM
     --   	eOperateTranComp otc
     --   INNER JOIN
     --   	mOperateComp oc ON otc.wOperateCompRID = oc.RowID
     --   WHERE
     --   	oc.wMain = 1
    	SELECT
        	otc.wOperateTranRID, min(oc.RowID) AS wOperateCompRID
        FROM
        	eOperateTranComp otc
		INNER JOIN
        	eOperateTran ot ON ot.RowID = otc.wOperateTranRID
        INNER JOIN
        	mOperateComp oc ON otc.wOperateCompRID = oc.RowID
        WHERE
			(@sShowIntroduceMode != '-1' And (@sIsMainIntroduce='' Or (wIsMainIntroduce = @sIsMainIntroduce))) Or
			(@sShowIntroduceMode = '-1' And oc.wMain=1)
		Group by otc.wOperateTranRID
    ), --第一場
    cteOperateTran AS (
		/* 	OperateTran wStatus: 設定中，未開場, 2: 在場, 3: 離場, 	4: 結算	
			OperateTranDtl wOperateStatus: 1 設定中, 2 要求開場, 3 要求修改, 4 要求取消, 5 要求加彩, 6 要求離場, 9 已取消, 10 已離場	 */	
		Select ot.RowID as wOperateTranRID, ot.wLastSeqNo, otds.wGameSite, otds.wCapitalCurrCode, otds.wPlayType, 
				wFxRate = dbo.fnZeroThanOneElseValue(otds.wCapitalFxRate) / dbo.fnZeroThanOneElseValue(otds.wCapitalFxRateDiv) 
                			* dbo.fnZeroThanOneElseValue(otds.wCustFxRate) / dbo.fnZeroThanOneElseValue(otds.wCustFxRateDiv),
                wToCompFxRate = dbo.fnZeroThanOneElseValue(otds.wCapitalToCompFxRate) / dbo.fnZeroThanOneElseValue(otds.wCapitalToCompFxRateDiv) 
                			* dbo.fnZeroThanOneElseValue(otds.wCustToCompFxRate) / dbo.fnZeroThanOneElseValue(otds.wCustToCompFxRateDiv),
				sum(isnull(otde.wCapital,0)) as wCapital, sum(isnull(otd.wRolling,0)) as wRolling, sum(isnull(otd.wWinLoss,0)) as wWinLoss,
				isnull(otde.wGunterLogin, '') as wGunterLogin, isnull(otde.wGunterPassword, '') as wGunterPassword, otds.wExternalAgentCodeName
			From eOperateTran ot		
				inner Join eOperateTranDtl otds on otds.wOperateTranRID = ot.RowID And otds.wSeqNo = 1	
				Left Join eOperateTranDtl otde on otde.wOperateTranRID = ot.RowID And otde.wSeqNo = ot.wLastSeqNo
				Left Join eOperateTranDtl otd on otd.wOperateTranRID = ot.RowID 
					And Not ((otd.wStatusOperate ='4' And otd.wStatusPlace ='2') Or otd.wStatusOperate ='9')
			Where ot.wStatus != '1'
				And ((ot.wEndDate is null Or ot.wEndDate BETWEEN @pFromDatetime AND @pToDatetime) or @sShowCurrDataOnly = 'Y')
				And (ot.wStatus In ('2','3') or @sShowCurrDataOnly = 'N')
				And (ot.wStatus In ('4') or @sShowSettleDataOnly = 'N')
			Group by ot.RowID, ot.wLastSeqNo, otds.wGameSite, otds.wCapitalCurrCode, 
            	otds.wCapitalFxRate, otds.wCapitalFxRateDiv, otds.wCustFxRate, otds.wCustFxRateDiv, 
                otds.wCapitalToCompFxRate, otds.wCapitalToCompFxRateDiv, otds.wCustToCompFxRate, otds.wCustToCompFxRateDiv, 
                otds.wPlayType, otde.wGunterLogin, otde.wGunterPassword, otds.wExternalAgentCodeName
    )
    
	SELECT
--    	ot.RowID, ot.wRefNo, ot.wAgentCodeIn, otd.wCapitalCurrCode as wCurrCode, c.wCName as wCurrCName, 
--		otd.wCapitalCurrCode, 
----        wFxRate,
--        wFxRate = otd.wToCompFxRate, 
--        isnull(otd.wCapital,0) as wCapital, isnull(otd.wRolling,0) as wRolling, isnull(otd.wWinLoss,0) as wWinLoss,
--        ot.wCapitalHKD, ot.wRollingHKD, ot.wWinLossHKD,

--		-- 成數, 來貨人用
--        ot.wMutiplyPercentage,
--		wOpCapitalSubmittedHKD = ot.wRollingHKD * (ot.wMutiplyPercentage / 100),
--        -- 太股佔成, 上下數用
--        wCompRatio = ISNULL(otc.wRatio, 0),
        
--        wDateTime = isnull(ot.wEndDate, ot.wStartDate), 
--		ot.wCurDateTime,
--		ot.wStartDate,
--		ot.wEndDate,
--		ot.wIntroducer,
--        ot.wCompCommRate,
--        wGameSite = lu.wTitle,
--        -- NULL 係未結算, 0 係平手, 所以唔用ISNULL
--		wCompWinLossHKD = otsc.wRealWinLossHKD + otsc.wRealWinLossDiffHKD,
--		wCompRollingHKD = CASE ot.wStatus WHEN '4' THEN (otd.wRolling * otd.wToCompFxRate) * (ISNULL(otc.wRatio, 0) / 100) ELSE 0 END,
--		wCompCapitalHKD = CASE ot.wStatus WHEN '4' THEN (otd.wCapital * otd.wToCompFxRate) ELSE 0 END,
--		wCustWinLossHKD = ots.wRealWinLossHKD,
--        ot.wStatus,
--        wPlayType = CASE otd.wPlayType WHEN 'TEL' THEN '電投' WHEN 'LIVE' THEN '現場' END,
--		wPlayTypeURL = CASE otd.wPlayType WHEN  'TEL' THEN 'https://www.ms818.com/mobile' WHEN 'LIVE' THEN '' END,
--        ot.wLastSeqNo, isnull(otd.wGunterLogin, '') as wGunterLogin, isnull(otd.wGunterPassword, '') as wGunterPassword,
--        wAgentCode = a.wAgentCode, wAgentCName = ISNULL(a.wCName, otd.wExternalAgentCodeName)
		
		wCompWinLossHKD = sum(otsc.wRealWinLossHKD + otsc.wRealWinLossDiffHKD)/10000,
		wOpCapitalSubmittedHKD =sum(CASE ot.wStatus WHEN '4' THEN ot.wRollingHKD * (ot.wMutiplyPercentage / 100)  ELSE 0 END)/10000,
		wCustWinLossHKD = sum(ots.wRealWinLossHKD)/10000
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
    	eOperateTranComp otc ON ot.rowid = otc.wOperateTranRID AND otc.wOperateCompRID = fil.wOperateCompRID
    LEFT JOIN
    	eOperateTranSettle otsc ON ot.RowID = otsc.wOperateTranRID AND otsc.wType = 'COMP' AND fil.wOperateCompRID = otsc.wOperateCompRID
	LEFT JOIN
    	eOperateTranSettle ots ON ot.RowID = ots.wOperateTranRID AND ots.wType = 'CUST'
    LEFT JOIN
    	mLookUp lu ON otd.wGameSite = lu.wCode AND lu.wType = 'OPERATESITE' AND lu.wActive = 'Y'	
	--Where ot.wIntroducer='1000031423' --and ot.wRefNo='YTA003141'
	--ORDER BY
 --   	ots.wDate, ot.wRefNo
END



GO
