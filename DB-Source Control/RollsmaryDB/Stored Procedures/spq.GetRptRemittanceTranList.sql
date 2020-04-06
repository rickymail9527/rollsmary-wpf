SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptRemittanceTranList] (
/*
	版面: 匯款交易 報表
*/
	@pAgentCodeIn	AS varchar(14)
	)
AS
BEGIN
	SET NOCOUNT ON;	
	/*
		版面：其他-> 匯款管理
			
	*/

	--DECLARE @srtn TABLE
	--(
	--	[RowID] BIGINT,
	--	[wRefNo] VARCHAR(20),
	--	[wCompNo] INT,
	--	[wCompCName] NVARCHAR(30),
	--	[wCageCodeIn] VARCHAR(14),
	--	[wCurDateTime] DATETIME2(7),
	--	[wDate] DATE,
	--	[wShift] CHAR(1),
	--	[wAgentCodeIn] VARCHAR(14),
	--	[wAgentCode] NVARCHAR(20),
	--	[wAgentCName] NVARCHAR(50),
	--	[wAgentEName] NVARCHAR(40),
	--	[wAgentCode_Display] NVARCHAR(30),
	--	[wTranType] CHAR(2),
	--	[wFromCurrCode] VARCHAR(3),
	--	[wFromCurrCName] NVARCHAR(20),
	--	[wFromCurrEName] NVARCHAR(20),
	--	[wAmount] DECIMAL(18, 4),
	--	[wFromFxRate] DECIMAL(12, 6),
	--	[wFromFxRateDiv] DECIMAL(12, 6),
	--	[wToCurrCode] VARCHAR(3),
	--	[wToCurrCName] NVARCHAR(20),
	--	[wToCurrEName] NVARCHAR(20),
	--	[wHandlingRate] DECIMAL(18, 4),
	--	[wHandlingAmt] DECIMAL(18, 4),
	--	[wTrasferredAmt] DECIMAL(18, 4),
	--	[wSysRemark] NVARCHAR(500),
	--	[wPeriodCodeIn] VARCHAR(14),
	--	[wUpdBy] BIGINT,
	--	[wUpdDt] DATETIME2(7),
	--	[wInputDate] DATE,
	--	[wUpdByCName] NVARCHAR(30),
	--	[wStore] VARCHAR(30),
	--	[wStoreTitle] NVARCHAR(50),
	--	[wLocation] VARCHAR(30),
	--	[wLocationTitle] NVARCHAR(50),
	--	[wRemark] NVARCHAR(1000),
	--	[wAuthByCName] NVARCHAR(30),
	--	[wExchangeStatus] CHAR(1),
	--	[wGuid] VARCHAR(30),
	--	[wIsVoid] CHAR(1),
	--	[wAgentIdentity] VARCHAR(20),
	--	[wRollingKey] DECIMAL(18, 6),
	--	[wRollingKey_Tel] DECIMAL(18, 6),
	--	[wRollingKey_Telbet] DECIMAL(18, 6),
	--	[wRollingKey_Manila] DECIMAL(18, 6),
	--	[wLabel1] VARCHAR(30),
	--	[wLabel1ColorA] VARCHAR(20),
	--	[wLabel1ColorB] VARCHAR(20),
	--	[wLabel1Title] NVARCHAR(100),
	--	[wLabel1TextColor] VARCHAR(20),
	--	[wLabel2] VARCHAR(30),
	--	[wLabel2ColorA] VARCHAR(20),
	--	[wLabel2ColorB] VARCHAR(20),
	--	[wLabel2Title] NVARCHAR(100),
	--	[wLabel2TextColor] VARCHAR(20),
	--	[wLabel3] VARCHAR(30),
	--	[wLabel3ColorA] VARCHAR(20),
	--	[wLabel3ColorB] VARCHAR(20),
	--	[wLabel3Title] NVARCHAR(100),
	--	[wLabel3TextColor] VARCHAR(20)
	--);

	--SELECT * FROM @srtn

	--RETURN

	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn,'');

	DECLARE @sFromDate AS DATETIME = DATEADD(DAY,-90,GETDATE())


	DECLARE @sTable VARCHAR(50),
		@sDateTime VARCHAR(20),			
		@sUseArchRemittanceTran VARCHAR(1);


	SET @sTable = 'eRemittanceTran';
	SET @sDateTime = @sFromDate;
	EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                        @pDateTime = @sDateTime, -- varchar(20)
								@pUseArch = @sUseArchRemittanceTran OUTPUT;	--varchar(1)

	
	;WITH cteAllRemittanceTran AS (
	   SELECT ert.RowID,
			ert.wRefNo,
			ert.wCompNo,
			ert.wCageCodeIn,
			ert.wCurDateTime,
			ert.wDate,
			ert.wShift,
			ert.wAgentCodeIn,
			ert.wTranType,
			ert.wFromCurrCode,
			ert.wAmount,
			ert.wFromFxRate,
			ert.wFromFxRateDiv,
			ert.wToCurrCode,
			ert.wHandlingRate,
			ert.wHandlingAmt,
			ert.wTrasferredAmt,
			ert.wSysRemark,
			ert.wPeriodCodeIn,
			ert.wUpdBy,
			ert.wUpdDt,
			ert.wInputDate,
			ert.wLocation,
			ert.wStore,
			ert.wRemark,
			ert.wIsVoid,
			ert.wExchangeStatus,
			ert.wAuthBy,
			ert.wGuid FROM dbo.eRemittanceTran AS ert
	   UNION ALL
	   SELECT vrt.RowID,
			vrt.wRefNo,
			vrt.wCompNo,
			vrt.wCageCodeIn,
			vrt.wCurDateTime,
			vrt.wDate,
			vrt.wShift,
			vrt.wAgentCodeIn,
			vrt.wTranType,
			vrt.wFromCurrCode,
			vrt.wAmount,
			vrt.wFromFxRate,
			vrt.wFromFxRateDiv,
			vrt.wToCurrCode,
			vrt.wHandlingRate,
			vrt.wHandlingAmt,
			vrt.wTrasferredAmt,
			vrt.wSysRemark,
			vrt.wPeriodCodeIn,
			vrt.wUpdBy,
			vrt.wUpdDt,
			vrt.wInputDate,
			vrt.wLocation,
			vrt.wStore,
			vrt.wRemark,
			vrt.wIsVoid,
			vrt.wExchangeStatus,
			vrt.wAuthBy,
			vrt.wGuid FROM arch.vwRemittanceTran AS vrt WHERE @sUseArchRemittanceTran = 'Y'
    )
	
	SELECT r.RowID,r.wRefNo, r.wCompNo, c.wCName as wCompCName, r.wCageCodeIn, r.wCurDateTime, r.wDate, 
    r.wShift, r.wAgentCodeIn, a.wAgentCode as wAgentCode, a.wCName as wAgentCName, a.wEName as wAgentEName, a.wAgentCode_Display as wAgentCode_Display,
	r.wTranType, r.wFromCurrCode, fmCurr.wCName as wFromCurrCName, fmCurr.wEName as wFromCurrEName, r.wAmount, 
    r.wFromFxRate, r.wFromFxRateDiv, r.wToCurrCode, toCurr.wCName as wToCurrCName, toCurr.wEName as wToCurrEName, r.wHandlingRate, 
    r.wHandlingAmt, r.wTrasferredAmt, r.wSysRemark, r.wPeriodCodeIn, 
    r.wUpdBy, r.wUpdDt, r.wInputDate,
    u.wCName as wUpdByCName, r.wStore, stmlu.wTitle AS wStoreTitle, r.wLocation, lmlu.wTitle AS wLocationTitle, r.wRemark , auth.wCName AS wAuthByCName, r.wExchangeStatus, r.wGuid, r.wIsVoid
	INTO #sRemittanceResult
	FROM
		cteAllRemittanceTran AS r
	INNER JOIN
		mAgent AS a ON r.wAgentCodeIn = a.wAgentCodeIn
	INNER JOIN
		mCompany AS c ON r.wCompNo = c.wCompNo
	LEFT JOIN
		mUsr AS u ON r.wUpdBy = u.RowID
	LEFT JOIN
		mUsr AS auth ON r.wAuthBy = auth.RowID
	INNER JOIN
		mCurrency fmCurr on r.wFromCurrCode = fmCurr.wCurrCode
	INNER JOIN
		mCurrency toCurr on r.wToCurrCode = toCurr.wCurrCode	
	LEFT JOIN
		dbo.mLookUp stmlu ON stmlu.wType = 'REMIT_STORE' AND stmlu.wCode = r.wStore
	LEFT JOIN
		dbo.mLookUp lmlu ON lmlu.wType = 'COUNTRY' AND lmlu.wCode = r.wLocation
	WHERE 
		(r.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '') AND
		r.wInputDate >= @sFromDate AND 
		r.wIsVoid = 'N' 


	CREATE TABLE #sAgentLst (
		wAgentCodeIn VARCHAR(14),
		wAgentIdentity VARCHAR(20) DEFAULT '', 
		wRollingKey NUMERIC(18,6) DEFAULT 0,
		wRollingKey_Tel NUMERIC(18,6) DEFAULT 0 , 
		wRollingKey_Telbet NUMERIC(18,6) DEFAULT 0 , 
		wRollingKey_Manila NUMERIC(18,6) DEFAULT 0,
		wLabel1 VARCHAR(30) DEFAULT '',
		wLabel1ColorA VARCHAR(20) DEFAULT '',
		wLabel1ColorB VARCHAR(20) DEFAULT '',
		wLabel1Title NVARCHAR(100) DEFAULT '',
		wLabel1TextColor VARCHAR(20) DEFAULT '',
		wLabel2 VARCHAR(30) DEFAULT '',
		wLabel2ColorA VARCHAR(20) DEFAULT '',
		wLabel2ColorB VARCHAR(20) DEFAULT '',
		wLabel2Title NVARCHAR(100) DEFAULT '',
		wLabel2TextColor VARCHAR(20) DEFAULT '',
		wLabel3 VARCHAR(30) DEFAULT '',
		wLabel3ColorA VARCHAR(20) DEFAULT '',
		wLabel3ColorB VARCHAR(20) DEFAULT '',
		wLabel3Title NVARCHAR(100) DEFAULT '',
		wLabel3TextColor VARCHAR(20) DEFAULT ''

	)

	INSERT INTO #sAgentLst (wAgentCodeIn)
	SELECT DISTINCT wAgentCodeIn 
	FROM #sRemittanceResult

	--SELECT * FROM #sRemittanceResult
	--SELECT * FROM #sAgentLst


	----------------------------------------------------------------------------------------------------------------------------------------------------------------
	/*
		SHARE					= 股東
		SEC_SHARE				= 二線股東
		GAMBLERS				= 玩家
		AGENT					= 代理
		CREDIT_GAMBLERS			= 批額玩家
		CREDIT_AGENT			= 批額代理
		SEC_GAMBLERS			= 二線玩家
		SEC_AGENT				= 二線代理
		SEC_CREDIT_GAMBLERS		= 二線批額玩家 << cancel 批額
		SEC_CREDIT_AGENT		= 二線批額代理 << cancel 批額

		--1		大額代理						開工本金	300萬以上			AGENT_LARGE
		--2		中額代理						開工本金	100-300萬以上		AGENT_MIDDLE
		--3		小額代理						開工本金	100萬以下			AGENT_SMALL
		--8		非現場大額代理				開工本金100-300萬以上			AGENT_TEL_LARGE
		--9		非現場中額代理				開工本金30-100萬				AGENT_TEL_MIDDLE
		--10	非現場小額代理				開工本金30萬以下				AGENT_TEL_SMALL

		--4		股東														SHARE
	
		--5		大額玩家						開工本金	300萬以上			GAMBLERS_LARGE
		--6		中額玩家						開工本金	100-300萬以上		GAMBLERS_MIDDLE
		--7		小額玩家						開工本金	100萬以下			GAMBLERS_SMALL
		--11	非現場大額玩家				開工本金100-300萬以上			GAMBLERS_TEL_LARGE
		--12	非現場中額玩家				開工本金30-100萬				GAMBLERS_TEL_MIDDLE
		--13	非現場小額玩家				開工本金30萬以下				GAMBLERS_TEL_SMALL
	
		--14	馬尼拉現場大額玩家			開工本金100-300萬以上			GAMBLERS_MANILA_LARGE

	*/
	
	DECLARE @sSort TABLE (
		wAgentCodeIn VARCHAR(14)
		,wCode VARCHAR(20)
		,wRollingKey NUMERIC(18,6)
	)

	---------------------------------------------------
	CREATE TABLE #sAgentIdentity(
		wAgentCodeIn VARCHAR(14),
		wShareLevel int,
		wAgentLevel int,
		wIsCapital VARCHAR(1),
		wDirectCreditCapital VARCHAR(1),
		wIsCredit VARCHAR(1),
		wAgentType VARCHAR(20),
		wIsDownLevel VARCHAR(1),
		wAgentIdentity VARCHAR(20)
	 )

	DECLARE @sXMLStr xml;

	SELECT @sXMLStr = (
				SELECT DISTINCT wAgentCodeIn FROM #sAgentLst
				FOR XML RAW('Record'),
				ROOT('DataSet')
			)

	INSERT INTO #sAgentIdentity
	EXEC [spq].[GetAgentTypeIdentityLst] @sXMLStr

	UPDATE al SET al.wAgentIdentity = ai.wAgentIdentity
	FROM #sAgentLst al INNER JOIN  #sAgentIdentity ai
	ON al.wAgentCodeIn = ai.wAgentCodeIn

	---------------------------------------------------

	--SELECT * FROM @sSort

	--SELECT * FROM #sAgentLst
	
	--現場轉碼
	;WITH cteRolling AS (
		SELECT al.wAgentCodeIn
		,MAX(CASE WHEN ISNULL(rt.wTelbSessionID,0) = 0 THEN dtl.wRolling * dtl.wFxRate * dtl.wFxRateChip ELSE 0 END) AS wRollingKey
		,MAX(CASE WHEN ISNULL(rt.wTelbSessionID,0) <> 0 THEN dtl.wRolling * dtl.wFxRate * dtl.wFxRateChip ELSE 0 END) AS wRollingKey_Tel
		,MAX(CASE WHEN mc.wLocationGrp = 'philip02' AND ISNULL(rt.wTelbSessionID,0) = 0 THEN dtl.wRolling * dtl.wFxRate * dtl.wFxRateChip ELSE 0 END) AS wRollingKey_Manila
		FROM #sAgentLst al 
		INNER JOIN dbo.eRollTranDtl dtl
		ON al.wAgentCodeIn = dtl.wAgentCodeIn
		INNER JOIN dbo.eRollTran rt
		ON rt.wTranNo = dtl.wTranNo
		INNER JOIN dbo.mCompany mc
		ON dtl.wCompNo = mc.wCompNo
		WHERE  dtl.wRollDateTime >= DATEADD(DAY, -90, GETDATE())
				AND dtl.wSetType = 'KEY'
				AND dtl.wRolling > 0
				AND dtl.wSettleInstantTranNo = ''
		GROUP BY al.wAgentCodeIn
	)

	UPDATE al SET 
	al.wRollingKey = cr.wRollingKey
	,al.wRollingKey_Tel = cr.wRollingKey_Tel
	,al.wRollingKey_Manila = cr.wRollingKey_Manila
	FROM #sAgentLst al
	INNER JOIN cteRolling cr
	ON al.wAgentCodeIn = cr.wAgentCodeIn


	--好易投買點
	;WITH cteRolling AS (
		SELECT al.wAgentCodeIn, ISNULL(MAX(ettd.wAmount),0) AS wRollingKey_Telbet
		FROM #sAgentLst al
		INNER JOIN dbo.eTelebetTran ett
		ON al.wAgentCodeIn = ett.wAgentCodeIn
		INNER JOIN dbo.eTelebetTranDtl ettd
		ON ettd.wTelebetTranRid = ett.RowID
		WHERE ettd.wCurDateTime >= DATEADD(DAY, -90, GETDATE())
		AND ettd.wType = 'FUND_IN'
		GROUP BY al.wAgentCodeIn
	)
	
	UPDATE al SET 
	al.wRollingKey_Telbet = cr.wRollingKey_Telbet
	FROM #sAgentLst al
	INNER JOIN cteRolling cr
	ON al.wAgentCodeIn = cr.wAgentCodeIn

	--SELECT * FROM #sAgentLst

	--代理
	UPDATE al SET 
	wLabel1 = CASE 
		WHEN al.wAgentIdentity = 'SHARE' THEN 'SHARE'
		WHEN al.wRollingKey > 0 AND al.wRollingKey > CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END THEN 
		CASE 
			WHEN wRollingKey < 1000000 THEN 'AGENT_SMALL'
			WHEN wRollingKey > 3000000 THEN 'AGENT_LARGE'
			else 'AGENT_MIDDLE' END
		WHEN (CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END) > 0 THEN 
		CASE 
			WHEN CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END < 300000 THEN 'AGENT_TEL_SMALL'
			WHEN CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END > 1000000 THEN 'AGENT_TEL_LARGE'
			else 'AGENT_TEL_MIDDLE' END 
	ELSE ''
	END,
	wLabel1Title = CASE 
		WHEN al.wAgentIdentity = 'SHARE' THEN N'股東'
		WHEN al.wRollingKey > 0 AND al.wRollingKey > CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END THEN 
		CASE 
			WHEN wRollingKey < 1000000 THEN N'小額代理'
			WHEN wRollingKey > 3000000 THEN N'大額代理'
			else N'中額代理' END
		WHEN (CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END) > 0 THEN 
		CASE 
			WHEN CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END < 300000 THEN N'非現場小額代理'
			WHEN CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END > 1000000 THEN N'非現場大額代理'
			else N'非現場中額代理' END 
	ELSE ''
	END,
	-- 如果股東 OR 現場+電話有數..先會出現第二個LABEL
	wLabel2 = CASE WHEN al.wAgentIdentity = 'SHARE' AND (al.wRollingKey > 0 OR CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END > 0) OR
	(al.wRollingKey > 0 AND CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END > 0)
	THEN 		
		CASE WHEN al.wRollingKey > 0 AND al.wRollingKey > CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END THEN 
			CASE 
				WHEN wRollingKey < 1000000 THEN 'AGENT_SMALL'
				WHEN wRollingKey > 3000000 THEN 'AGENT_LARGE'
				else 'AGENT_MIDDLE' END
		WHEN (CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END) > 0 THEN 
			CASE 
				WHEN CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END < 300000 THEN 'AGENT_TEL_SMALL'
				WHEN CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END > 1000000 THEN 'AGENT_TEL_LARGE'
				else 'AGENT_TEL_MIDDLE' END 
		END
	ELSE ''
	END,
	wLabel2Title = CASE WHEN al.wAgentIdentity = 'SHARE' AND (al.wRollingKey > 0 OR CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END > 0) OR
	(al.wRollingKey > 0 AND CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END > 0)
	THEN 		
		CASE WHEN al.wRollingKey > 0 AND al.wRollingKey > CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END THEN 
			CASE 
				WHEN wRollingKey < 1000000 THEN N'小額代理'
				WHEN wRollingKey > 3000000 THEN N'大額代理'
				else N'中額代理' END
		WHEN (CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END) > 0 THEN 
			CASE 
				WHEN CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END < 300000 THEN N'非現場小額代理'
				WHEN CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END > 1000000 THEN N'非現場大額代理'
				else N'非現場中額代理' END 
		END
	ELSE ''
	END,
	-- 如果股東 AND 現場+電話有數..先會出現第三個LABEL
	wLabel3 = CASE WHEN al.wAgentIdentity = 'SHARE' AND al.wRollingKey > 0 AND CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END > 0 THEN 		
		CASE WHEN al.wRollingKey > 0 AND al.wRollingKey < CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END THEN 
			CASE 
				WHEN wRollingKey < 1000000 THEN 'AGENT_SMALL'
				WHEN wRollingKey > 3000000 THEN 'AGENT_LARGE'
				else 'AGENT_MIDDLE' END
		WHEN (CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END) > 0 THEN 
			CASE 
				WHEN CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END < 300000 THEN 'AGENT_TEL_SMALL'
				WHEN CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END > 1000000 THEN 'AGENT_TEL_LARGE'
				else 'AGENT_TEL_MIDDLE' END 
		END
	ELSE ''
	END,
	wLabel3Title = CASE WHEN al.wAgentIdentity = 'SHARE' AND al.wRollingKey > 0 AND CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END > 0 THEN 		
		CASE WHEN al.wRollingKey > 0 AND al.wRollingKey < CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END THEN 
			CASE 
				WHEN wRollingKey < 1000000 THEN N'小額代理'
				WHEN wRollingKey > 3000000 THEN N'大額代理'
				else N'中額代理' END
		WHEN (CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END) > 0 THEN 
			CASE 
				WHEN CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END < 300000 THEN N'非現場小額代理'
				WHEN CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END > 1000000 THEN N'非現場大額代理'
				else N'非現場中額代理' END 
		END
	ELSE ''
	END
	FROM #sAgentLst al WHERE al.wAgentIdentity IN ('SHARE','SEC_SHARE','AGENT','CREDIT_AGENT','SEC_AGENT','SEC_CREDIT_AGENT')

	--SELECT * FROM #sAgentLst

	-- 玩家
	UPDATE al SET 
	wLabel1 = CASE 
		WHEN al.wRollingKey_Manila > 1000000 THEN 'GAMBLERS_MANILA_LARGE'
		WHEN al.wRollingKey > 0 AND al.wRollingKey > CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END THEN 
		CASE 
			WHEN wRollingKey < 1000000 THEN 'GAMBLERS_SMALL'
			WHEN wRollingKey > 3000000 THEN 'GAMBLERS_LARGE'
			else 'GAMBLERS_MIDDLE' END
		WHEN (CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END) > 0 THEN 
		CASE 
			WHEN (CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END) < 300000 THEN 'GAMBLERS_TEL_SMALL'
			WHEN (CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END) > 1000000 THEN 'GAMBLERS_TEL_LARGE'
			else 'GAMBLERS_TEL_MIDDLE' END 
	ELSE ''
	END,
	wLabel1Title = CASE 
		WHEN al.wRollingKey_Manila > 1000000 THEN N'馬尼拉現場大額玩家'
		WHEN al.wRollingKey > 0 AND al.wRollingKey > CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END THEN 
		CASE 
			WHEN wRollingKey < 1000000 THEN N'小額玩家'
			WHEN wRollingKey > 3000000 THEN N'大額玩家'
			else N'中額玩家' END
		WHEN (CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END) > 0 THEN 
		CASE 
			WHEN (CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END) < 300000 THEN N'非現場小額玩家'
			WHEN (CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END) > 1000000 THEN N'非現場大額玩家'
			else N'非現場中額玩家' END 
	ELSE ''
	END
	-- 如果馬尼拉現場大額玩家 OR 現場+電話有數..先會出現第二個LABEL
	,wLabel2 = CASE 
		WHEN al.wRollingKey_Manila > 1000000 AND (al.wRollingKey > 0 OR CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END > 0) OR
			(al.wRollingKey > 0 AND CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END > 0) THEN 
		CASE 
			WHEN al.wRollingKey > 0 AND al.wRollingKey > CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END THEN
			CASE 
				WHEN wRollingKey < 1000000 THEN 'GAMBLERS_SMALL'
				WHEN wRollingKey > 3000000 THEN 'GAMBLERS_LARGE'
				else 'GAMBLERS_MIDDLE' END
			WHEN (CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END) > 0 THEN 
			CASE 
				WHEN (CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END) < 300000 THEN 'GAMBLERS_TEL_SMALL'
				WHEN (CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END) > 1000000 THEN 'GAMBLERS_TEL_LARGE'
				else 'GAMBLERS_TEL_MIDDLE' END 
		END
	ELSE ''
	END
	,wLabel2Title = CASE 
		WHEN al.wRollingKey_Manila > 1000000 AND (al.wRollingKey > 0 OR CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END > 0) OR
			(al.wRollingKey > 0 AND CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END > 0) THEN 
		CASE 
			WHEN al.wRollingKey > 0 AND al.wRollingKey > CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END THEN
			CASE 
				WHEN wRollingKey < 1000000 THEN N'小額玩家'
				WHEN wRollingKey > 3000000 THEN N'大額玩家'
				else N'中額玩家' END
			WHEN (CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END) > 0 THEN 
			CASE 
				WHEN (CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END) < 300000 THEN N'非現場小額玩家'
				WHEN (CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END) > 1000000 THEN N'非現場大額玩家'
				else N'非現場中額玩家' END 
		END
	ELSE ''
	END
	-- 如果馬尼拉現場大額玩家 AND 現場+電話有數..先會出現第三個LABEL
	,wLabel3 = CASE 
		WHEN al.wRollingKey_Manila > 1000000 AND (al.wRollingKey > 0 AND CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END > 0) THEN 
		CASE 
			WHEN al.wRollingKey > 0 AND al.wRollingKey < CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END THEN
			CASE 
				WHEN wRollingKey < 1000000 THEN 'GAMBLERS_SMALL'
				WHEN wRollingKey > 3000000 THEN 'GAMBLERS_LARGE'
				else 'GAMBLERS_MIDDLE' END
			WHEN (CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END) > 0 THEN 
			CASE 
				WHEN (CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END) < 300000 THEN 'GAMBLERS_TEL_SMALL'
				WHEN (CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END) > 1000000 THEN 'GAMBLERS_TEL_LARGE'
				else 'GAMBLERS_TEL_MIDDLE' END 
		END
	ELSE ''
	END,
	wLabel3Title = CASE 
		WHEN al.wRollingKey_Manila > 1000000 AND (al.wRollingKey > 0 AND CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END > 0) THEN 
		CASE 
			WHEN al.wRollingKey > 0 AND al.wRollingKey < CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END THEN
			CASE 
				WHEN wRollingKey < 1000000 THEN N'小額玩家'
				WHEN wRollingKey > 3000000 THEN N'大額玩家'
				else N'中額玩家' END
			WHEN (CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END) > 0 THEN 
			CASE 
				WHEN (CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END) < 300000 THEN N'非現場小額玩家'
				WHEN (CASE WHEN al.wRollingKey_Tel > al.wRollingKey_Telbet THEN  al.wRollingKey_Tel ELSE al.wRollingKey_Telbet END) > 1000000 THEN N'非現場大額玩家'
				else N'非現場中額玩家' END 
		END
	ELSE ''
	END
	FROM #sAgentLst al WHERE al.wAgentIdentity NOT IN ('SHARE','SEC_SHARE','AGENT','CREDIT_AGENT','SEC_AGENT','SEC_CREDIT_AGENT')

	UPDATE al SET 
	al.wLabel1ColorA = CASE WHEN wLabel1 != '' THEN '#000000' ELSE '' END 
	,al.wLabel2ColorA = CASE WHEN wLabel2 != '' THEN '#2F75B5' ELSE '' END 
	,al.wLabel3ColorA = CASE WHEN wLabel3 != '' THEN '#808080' ELSE '' END 
	,al.wLabel1ColorB = CASE WHEN wLabel1 != '' THEN '#000000' ELSE '' END 
	,al.wLabel2ColorB = CASE WHEN wLabel2 != '' THEN '#2F75B5' ELSE '' END 
	,al.wLabel3ColorB = CASE WHEN wLabel3 != '' THEN '#808080' ELSE '' END 
	,al.wLabel1TextColor = CASE WHEN wLabel1 != '' THEN '#FFFFFF' ELSE '' END 
	,al.wLabel2TextColor = CASE WHEN wLabel2 != '' THEN '#FFFFFF' ELSE '' END 
	,al.wLabel3TextColor = CASE WHEN wLabel3 != '' THEN '#FFFFFF' ELSE '' END 
	FROM #sAgentLst al
	
 
	--SELECT * FROM #sAgentLst

	SELECT rr.RowID,
           rr.wRefNo,
           rr.wCompNo,
           rr.wCompCName,
           rr.wCageCodeIn,
           rr.wCurDateTime,
           rr.wDate,
           rr.wShift,
           rr.wAgentCodeIn,
           rr.wAgentCode,
           rr.wAgentCName,
           rr.wAgentEName,
           rr.wAgentCode_Display,
           rr.wTranType,
           rr.wFromCurrCode,
           rr.wFromCurrCName,
           rr.wFromCurrEName,
           rr.wAmount,
           rr.wFromFxRate,
           rr.wFromFxRateDiv,
           rr.wToCurrCode,
           rr.wToCurrCName,
           rr.wToCurrEName,
           rr.wHandlingRate,
           rr.wHandlingAmt,
           rr.wTrasferredAmt,
           rr.wSysRemark,
           rr.wPeriodCodeIn,
           rr.wUpdBy,
           rr.wUpdDt,
           rr.wInputDate,
           rr.wUpdByCName,
           rr.wStore,
		   rr.wStoreTitle,
           rr.wLocation,
		   rr.wLocationTitle,
           rr.wRemark,
           rr.wAuthByCName,
           rr.wExchangeStatus,
           rr.wGuid,
           rr.wIsVoid,
           al.wAgentIdentity,
           al.wRollingKey,
           al.wRollingKey_Tel,
           al.wRollingKey_Telbet,
           al.wRollingKey_Manila,
           al.wLabel1,
           al.wLabel1ColorA,
           al.wLabel1ColorB,
           al.wLabel1Title,
           al.wLabel1TextColor,
           al.wLabel2,
           al.wLabel2ColorA,
           al.wLabel2ColorB,
           al.wLabel2Title,
           al.wLabel2TextColor,
           al.wLabel3,
           al.wLabel3ColorA,
           al.wLabel3ColorB,
           al.wLabel3Title,
           al.wLabel3TextColor
	FROM #sRemittanceResult rr
	INNER JOIN #sAgentLst al
	ON rr.wAgentCodeIn = al.wAgentCodeIn
	ORDER BY rr.wCurDateTime desc

	
	IF object_id('tempdb..#sRemittanceResult') IS NOT NULL
		DROP TABLE #sRemittanceResult

	IF object_id('tempdb..#sAgentLst') IS NOT NULL
		DROP TABLE #sAgentLst

	IF object_id('tempdb..#sAgentIdentity') IS NOT NULL
		DROP TABLE #sAgentIdentity

END





GO
