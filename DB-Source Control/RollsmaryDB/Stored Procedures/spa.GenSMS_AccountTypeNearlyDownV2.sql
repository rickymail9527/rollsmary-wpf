SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[GenSMS_AccountTypeNearlyDownV2] 
/* 
	版面:每個月15號12:00都會call一次，然後獲取所有的即將降級插入數據到eQueProcs,再發給對應的戶口（R#45597,OP#16177） 
*/ 
AS 
BEGIN 
	IF EXISTS(SELECT 1 FROM dbo.mSysTable WHERE wItemCode = 'IS_ENABLE_SMS_ACCOUNTTYPEUPDOWN_V2' AND wValue = 'Y') 
	BEGIN 
		DECLARE @sDateTime DATETIME2(7) = dbo.fnUTC8Now(), 
			@sDateFm DATE, 
			@sDateTo DATE, 
			@sXML XML, 
			@sCurPeriod VARCHAR(6); 
	 
		SET @sDateTo = CONVERT(DATE,DATEADD(DAY,DATEPART(DAY,@sDateTime) * (-1),@sDateTime)) --取出上一個月的最後一天 
		SET @sDateFm = CONVERT(DATE,DATEADD(DAY,DATEPART(DAY,@sDateTo) * (-1) + 1,@sDateTo)) --取出上一個月的第一天 
		SET @sCurPeriod = FORMAT(@sDateTime, 'yyyyMM'); 
 
		;WITH cteAgentAccountTypeTranV2Max AS( --找到上一個月最後一次升級的時間 
			SELECT wAgentCodeIn, MAX(wUpdDt) AS wUpdDt 
			FROM dbo.eAgentAccountTypeTranV2 WITH(NOLOCK) 
			WHERE wDate BETWEEN @sDateFm AND @sDateTo AND  --找上一個月有升級的記錄 
				  wStatus IN ('U','-') AND 
				  ((wAccountTypeFm IN ('A01','1','2') AND wAccountTypeTo = 'A02') OR (wAccountTypeFm IN('A01','A02','1','2','3','4','5','6') AND wAccountTypeTo = 'A03')) --升到卓越或者至尊才有降的可能 
			GROUP BY wAgentCodeIn 
		),cteAgentAccountTypeTranV2 AS( --找到上一個月最後一次升級的記錄 
			SELECT aatt.RowID AS wAgentAccountTypeTranV2Rid, aatt.wAgentCodeIn, aatt.wAccountTypeTo 
			FROM dbo.eAgentAccountTypeTranV2 aatt WITH(NOLOCK) 
			INNER JOIN cteAgentAccountTypeTranV2Max aattm ON aattm.wAgentCodeIn = aatt.wAgentCodeIn AND aattm.wUpdDt = aatt.wUpdDt 
			WHERE aatt.wDate BETWEEN @sDateFm AND @sDateTo AND  --找上一個月有升級的記錄 
				  aatt.wStatus IN ('U','-') AND 
				  ((aatt.wAccountTypeFm IN ('A01','1','2') AND aatt.wAccountTypeTo = 'A02') OR (aatt.wAccountTypeFm IN('A01','A02','1','2','3','4','5','6') AND aatt.wAccountTypeTo = 'A03')) --升到卓越或者至尊才有降的可能 
		),cteAgentCodeInRolling AS( --找到上一個月有升級戶口的轉碼 
			SELECT aatt.wAgentAccountTypeTranV2Rid,aatt.wAgentCodeIn,aatt.wAccountTypeTo, 
				   SUM(ISNULL(mabrm.wRollingAPlayHKD, 0) + ISNULL(mabrm.wRollingInstantSettledAPlayHKD, 0) + ISNULL(mabrm.wRollingBPlayHKD, 0) + ISNULL(mabrm.wRollingInstantSettledBPlayHKD, 0)) AS wRollingInHKD 
			FROM cteAgentAccountTypeTranV2 aatt 
			INNER JOIN dbo.mAgentLevel mal ON mal.wLvlAgentCodeIn = aatt.wAgentCodeIn 
			LEFT JOIN dbo.mAgentBalRollingMonth mabrm ON mabrm.wAgentCodeIn = mal.wAgentCodeIn AND mabrm.wYearMth = @sCurPeriod 
			WHERE (mal.wEffectYearMth <= @sCurPeriod AND (mal.wExpireYearMth = '' OR mal.wExpireYearMth >= @sCurPeriod)) 
			GROUP BY aatt.wAgentAccountTypeTranV2Rid,aatt.wAgentCodeIn,aatt.wAccountTypeTo 
		),cteAgentCodeIn AS( 
			SELECT ar.wAgentAccountTypeTranV2Rid 
			FROM cteAgentCodeInRolling ar 
			WHERE ar.wRollingInHKD < IIF(ar.wAccountTypeTo = 'A03',500000000,100000000) 
 
		) 
 
		SELECT @sXML = (SELECT a.wAgentAccountTypeTranV2Rid 
						FROM cteAgentCodeIn a 
						FOR XML RAW('Record'), ROOT('DataSet')); 
 
		EXEC [spa].[SetQueProcs] 'ACCOUNTTYPE_NEARLYDOWNV2SMS', @sXML, 0, ''; 
	END 
END 
GO
