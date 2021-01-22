SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentIsCreateQualified](
/*
	Remark:2018-07-23 OP#20576,會計開戶條件，普通開戶
		   改這個sp需要check一下相關的sp是否需要修改：
				    (1)[spa].[CheckAgentIsCreateQualifiedEveryDay]
				    (2)[spq].[CheckAgentIsCreateQualified]
					(3)[spq].[CheckAgentIsCanCancelCredit]

		   普通開戶和特批開戶IsSpecialCreateQualified = 'F'不給轉碼
		   普通開戶IsSpecialCreateQualified = 'I'提款/轉賬后如果存款未達到條件,需要提示，但可以提款/轉賬

*/
	@pAgentCodeIn		VARCHAR(14),
	@pCheckType			VARCHAR(10), --ROLLING(轉碼)/CASHCHIP（提款）
	@pCashChipXML		XML
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sDocHandle						INT,
			@sCreateDate					DATETIME2(7),
			@sAgentCreateCheckStartDateTime DATETIME2(7) = '2018-09-01 00:00:00',
			@sOneDayDateTimeEnd				DATETIME2(7),
			@sDateTime						DATETIME2(7) = dbo.fnUTC8Now(),
			@sTable							VARCHAR(50),
			@sUseArchCreditTran				VARCHAR(1),
			@sUseArchRollTran				VARCHAR(1),
			@sIsCreateQualified				VARCHAR(1), --是否滿足條件，Y/N
			@sIsSpecialCreateQualified		VARCHAR(1),
			@sIsQualified					VARCHAR(1) = 'Y', --默認是滿足條件
			@sIsShowRemindMsg				VARCHAR(1) = 'N' --是否可以進行轉碼和提款等操作,默認是滿足條件的

	/* --dbml
		SELECT @sIsQualified AS  wIsQualified,@sIsShowRemindMsg AS wIsShowRemindMessage
		return
	*/

	CREATE TABLE #tmpCurrRate(
		wCurrCode	 VARCHAR(3),
		wToCurrCode  VARCHAR(3),
		wFxRate		 DECIMAL(18, 6)
	);

	CREATE TABLE #sAgentSpecialCreate(	
		wAgentCodeIn				VARCHAR(14),
		wOrgCashChipQualified		VARCHAR(1), --存款扣之前是否滿足條件 Y/N，存款要求45天內每一分鐘都需要滿足條件
		wNewCashChipQualified		VARCHAR(1), --存款扣之后是否滿足條件 Y/N，存款要求45天內每一分鐘都需要滿足條件
	)

	CREATE TABLE #sDataSet_GetAgentIsCreateQualified(	
		wCashChipCurrCode	VARCHAR(3),
		wCashChipAmount		NUMERIC(18,4)
	)

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pCashChipXML

	INSERT INTO #sDataSet_GetAgentIsCreateQualified (wCashChipCurrCode, wCashChipAmount)
	SELECT wCashChipCurrCode, wCashChipAmount
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		wCashChipCurrCode VARCHAR(3), wCashChipAmount NUMERIC(18,4)
	)

	IF EXISTS(SELECT 1 FROM dbo.mSysTable WHERE wItemCode = 'IS_ENABLE_SPECIALCREATEACCT' AND wValue = 'Y')
	BEGIN
			
		SELECT @sAgentCreateCheckStartDateTime = CONVERT(DATETIME2,ISNULL(mst.wValue,'2018-09-01 00:00:00'))
		FROM dbo.mSysTable mst WITH(NOLOCK)
		WHERE mst.wItemCode = 'AGENTCREATECHECK_DATE'

		SELECT @sCreateDate = ma.wCreateDate
		FROM dbo.mAgent ma WITH(NOLOCK)
		WHERE ma.wAgentCodeIn = @pAgentCodeIn AND
				ma.wType = 'AGENT' AND
				ma.wStatus = 'A'

		IF @sCreateDate >= @sAgentCreateCheckStartDateTime
		BEGIN
			SELECT @sIsSpecialCreateQualified = mae.wIsSpecialCreateQualified
			FROM dbo.mAgentExt mae WITH(NOLOCK)
			WHERE wAgentCodeIn = @pAgentCodeIn

			IF @sIsSpecialCreateQualified = 'F'
			BEGIN
				SET @sIsQualified = 'N'
				IF @pCheckType = 'ROLLING'
				BEGIN
					SET @sIsShowRemindMsg = 'Y'
				END
			END
			ELSE
			BEGIN
				IF @pCheckType = 'CASHCHIP' AND @sIsSpecialCreateQualified = 'I'
				BEGIN
					INSERT INTO #sAgentSpecialCreate (wAgentCodeIn,wOrgCashChipQualified,wNewCashChipQualified)
					SELECT ma.wAgentCodeIn,'N','N'
					FROM dbo.mAgent ma WITH(NOLOCK)
					INNER JOIN dbo.mAgentExt mae WITH(NOLOCK) ON mae.wAgentCodeIn = ma.wAgentCodeIn
					WHERE ma.wAgentCodeIn = @pAgentCodeIn AND
							ma.wType = 'AGENT' AND
							ma.wStatus IN ('A','I') AND
							mae.wIsSpecialCreateQualified = 'I' AND
							DATEDIFF(DAY,ma.wCreateDate,@sDateTime) >= 1 AND--24小時之後才需要判斷存款
							DATEDIFF(DAY,ma.wCreateDate,@sDateTime) <= 45

					IF EXISTS(SELECT 1 FROM #sAgentSpecialCreate)
					BEGIN
						INSERT INTO #tmpCurrRate (wCurrCode, wToCurrCode, wFxRate)
						SELECT wCurrCode,wToCurrCode,wFxRate
						FROM dbo.fnGetCurrList_All('','','','')

						--判斷存款
						;WITH cteAgentBal AS(
							SELECT mab.wAgentCodeIn, mab.wCurrCode, mab.wStoreCashChip, 'ORG' AS wType
							FROM dbo.mAgentBal mab WITH(NOLOCK)
							WHERE mab.wAgentCodeIn = @pAgentCodeIn

							UNION ALL

							SELECT @pAgentCodeIn, wCashChipCurrCode, (ISNULL(wCashChipAmount,0) * (-1)), 'NEW' AS wType
							FROM #sDataSet_GetAgentIsCreateQualified
						),cteAgentStoreCashChip AS(
							SELECT sasc.wAgentCodeIn,mc.wLocation,mab.wCurrCode,SUM(IIF(mab.wType = 'NEW',0,mab.wStoreCashChip)) AS wOrgStoreCashChip,SUM(mab.wStoreCashChip) AS wNewStoreCashChip,
									(CASE mc.wLocation WHEN 'macau' THEN 'HKD'
														WHEN 'philippines' THEN 'PHP'
														WHEN 'cambodia' THEN 'USD' END) AS wToCurrCode
							FROM #sAgentSpecialCreate sasc
							INNER JOIN dbo.mAgent ma WITH(NOLOCK) ON ma.wAgentCodeIn = sasc.wAgentCodeIn
							INNER JOIN dbo.mCompany mc WITH(NOLOCK) ON mc.wCompNo = ma.wCompNo
							INNER JOIN cteAgentBal mab WITH (NOLOCK) ON mab.wAgentCodeIn = sasc.wAgentCodeIn
							WHERE mab.wAgentCodeIn = @pAgentCodeIn AND
									mc.wLocation IN ('macau','philippines','cambodia')
							GROUP BY sasc.wAgentCodeIn,mc.wLocation,mab.wCurrCode 
						),cteCashChipToCurrCode AS(
							SELECT cascc.wAgentCodeIn, cascc.wLocation, cascc.wToCurrCode, 
									SUM(cascc.wOrgStoreCashChip * ISNULL(tcr.wFxRate,1)) AS wOrgCashChipAmt, 
									SUM(cascc.wNewStoreCashChip * ISNULL(tcr.wFxRate,1)) AS wNewCashChipAmt
							FROM cteAgentStoreCashChip cascc 
							LEFT JOIN #tmpCurrRate tcr ON tcr.wCurrCode = cascc.wCurrCode AND tcr.wToCurrCode = cascc.wToCurrCode
							GROUP BY cascc.wAgentCodeIn, cascc.wLocation, cascc.wToCurrCode
						),cteCashChipQualified AS(
							SELECT ccctc.wAgentCodeIn, 
									IIF(((ccctc.wLocation = 'macau' AND ccctc.wOrgCashChipAmt >= 1000000) OR
										(ccctc.wLocation = 'philippines' AND ccctc.wOrgCashChipAmt >= 5000000) OR
										(ccctc.wLocation = 'cambodia' AND ccctc.wOrgCashChipAmt >= 10000)),'Y','N') AS wOrgCashChipQualified,
									IIF(((ccctc.wLocation = 'macau' AND ccctc.wNewCashChipAmt >= 1000000) OR
										(ccctc.wLocation = 'philippines' AND ccctc.wNewCashChipAmt >= 5000000) OR
										(ccctc.wLocation = 'cambodia' AND ccctc.wNewCashChipAmt >= 10000)),'Y','N') AS wNewCashChipQualified
							FROM cteCashChipToCurrCode ccctc
							WHERE ((ccctc.wLocation = 'macau' AND ccctc.wOrgCashChipAmt >= 1000000) OR
									(ccctc.wLocation = 'philippines' AND ccctc.wOrgCashChipAmt >= 5000000) OR
									(ccctc.wLocation = 'cambodia' AND ccctc.wOrgCashChipAmt >= 10000)) OR
								   ((ccctc.wLocation = 'macau' AND ccctc.wNewCashChipAmt >= 1000000) OR
									(ccctc.wLocation = 'philippines' AND ccctc.wNewCashChipAmt >= 5000000) OR
									(ccctc.wLocation = 'cambodia' AND ccctc.wNewCashChipAmt >= 10000))
						)
						UPDATE sasc
						SET sasc.wOrgCashChipQualified = cccq.wOrgCashChipQualified, sasc.wNewCashChipQualified = cccq.wNewCashChipQualified
						FROM #sAgentSpecialCreate sasc
						INNER JOIN cteCashChipQualified cccq ON cccq.wAgentCodeIn = sasc.wAgentCodeIn

						IF EXISTS(SELECT 1 FROM #sAgentSpecialCreate sasc WHERE sasc.wOrgCashChipQualified = 'N' AND sasc.wNewCashChipQualified = 'N')
						BEGIN
							--如果一開始存款就沒達到條件，不需要提示
							SET @sIsQualified = 'N'
							SET @sIsShowRemindMsg = 'N'
						END

						IF EXISTS(SELECT 1 FROM #sAgentSpecialCreate sasc WHERE sasc.wOrgCashChipQualified = 'Y' AND sasc.wNewCashChipQualified = 'N')
						BEGIN
							--如果提款后，沒達到條件，需要提示
							SET @sIsQualified = 'N'
							SET @sIsShowRemindMsg = 'Y'
						END

					END
				END
			END
		END
	END

	SELECT @sIsQualified AS  wIsQualified,@sIsShowRemindMsg AS wIsShowRemindMessage

	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
	DROP TABLE #tmpCurrRate

	IF OBJECT_ID('tempdb..#sAgentSpecialCreate') IS NOT NULL
	DROP TABLE #sAgentSpecialCreate

	IF OBJECT_ID('tempdb..#sAgentSpecialCreate') IS NOT NULL
	DROP TABLE #sDataSet_GetAgentIsCreateQualified
END 
GO
