SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentDailyCashOutV2]
(
	@pAgentCodeIn		AS NVARCHAR(14),
	@pTranAgentList		AS XML,
	@pCashOut			AS NUMERIC(18,4),
	@pCashOutHKD		AS NUMERIC(18,4),
	@pCurrCode			AS VARCHAR(3),
	@pCustCName			AS NVARCHAR(30),
	@pCustIDNo			AS VARCHAR(30),
	@pIsTranfer			AS CHAR(1)
)
AS

--DECLARE

--@pAgentCodeIn		AS NVARCHAR(14) = '4000029818',
--@pTranAgentList		AS XML = CONVERT(xml,N'<DataSet/>'),
--@pCashOut			AS NUMERIC(18,4) = 1355000,
--@pCashOutHKD			AS NUMERIC(18,4) = 1355000,
--@pCurrCode			AS VARCHAR(3) = 'HKD',
--@pCustCName			AS NVARCHAR(30) = 'JackyTest',
--@pCustIDNo			AS VARCHAR(30) =  'Test12345678',
--@pIsTranfer			AS CHAR(1) = 'N'

BEGIN
	/*
	OP#39795 [Cage] 取存款新條件
	1. 2019-10-01號至2020-07-01號沒有轉碼超過10萬HK的戶口為不達標戶口

	2. 7月10 日後存款不受限 mAgentBalDtl 
		wSCC_Bal_after - case when wSCC_Bal_before < 0 then 0 else wSCC_Bal_before end  -----為實際後存款
	3. 如果提款> 後存為則使用前存款
	4. 前存款限制 (活躍)
		不達標(NOTTOSTANDARD) 戶口
			前存款需要提示
		達標戶口 
			取款提示：本日舊存款取款已超過500萬(包括轉賬)
			轉帳提示：本日舊存款轉賬已超過200萬
	5. 只括免原始股東

	-----------------------------------------------------------------------------------------------------------------------------------------

	OP#39645 [Cage] 存取款提示優化

	1. 括免原始股東(AA1, BB1,BB2 ,BB6,CC31 GG68,MM8,KK222)，股東，二線股東提款交易提示。
	2. 2019-10-01號至2020-07-01號沒有轉過碼的戶口提款時(提示：戶口不達標需要戶主親臨。)(2020-07-02號後有轉碼都需要提示)
	3. 7月11日之後的新開戶，戶口轉帳只可以轉出不能轉入(提示：新開戶，14日內轉帳只可以轉出不能轉入。)
	*4. 在戶口修改>一般設定內加tick box 戶主名更改 有剔時查數易顯示標籤 (標籤名：戶主名更改   [黃色底])
	5. 有更改過戶主標籤的戶口提款時 (提示：需原戶主親臨提款。)
	*6. 提款時加入證件號碼欄位，並加入Checking。
	7. 達標戶口每月非戶主/授權人的取款上限為1500萬 超過需戶主親臨 (提示：本月因非戶主或授權人取款已超過上限，需要戶主或授權人親臨取款。)
	8. 達標戶口，每戶單一個客人每日提款上限為500萬，(提示：客人取款超出上限500萬，需要戶主親臨。)
	9. 每日提款人當日不可多個戶口提款，(以第5點證件號碼判斷) (提示：提款人本日已在XXXXXX戶口取款。)
	10. 達標戶口，每戶每日累計總提款加轉帳總額為1000萬(包括戶主/授權人/客人 累計可提款+轉帳總額1000萬)(提示：本戶取款加轉帳超出上限1000萬。)
	11. 所有JJ線，除開工外都需要戶主/授權人親臨現場提款轉帳。(提示：需要戶主或授權人親臨現場提款轉帳。)
	12. Apps與RollsMary轉帳限額改為每日累計超過500萬才提示。(提示：本戶轉帳超出上限500萬。)
	*13. 除戶主為韓國籍外，其他JJ線不能使用APPS轉帳。

	*/

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;


	--DECLARE @sRtn TABLE
	--(
	--	[wAgentCodeIn] VARCHAR(14),
	--	[wInAmountHKD] DECIMAL(18, 4) NOT NULL,
	--	[wOutAmountHKD] DECIMAL(18, 4) NOT NULL,
	--	[wTranAmountHKD] DECIMAL(18, 4) NOT NULL,
	----	[wDailyLimit] DECIMAL(23, 4) NOT NULL,
	----	[wDailyTranferCnt] INT NOT NULL,
	----	[wDailyCashOutCnt] INT NOT NULL,
	--	[wIsShowAlert] VARCHAR(1) NOT NULL,
	--	[wAlertHeader] NVARCHAR(1000) NOT NULL
	----	[wType] VARCHAR(1) NOT NULL,
	----	[wMDCName] NVARCHAR(30),
	----	[wMDTel] VARCHAR(20),
	----	[wVIPCName] NVARCHAR(30),
	----	[wVIPTel] VARCHAR(20)
	--);
 --   SELECT * FROM @sRtn sr
	--RETURN

	DECLARE @sDocHandle				INT

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pTranAgentList
		
	DECLARE 
	@sAgentCodeIn AS VARCHAR(14) = @pAgentCodeIn
	, @sCustIDNo AS VARCHAR(30) = @pCustIDNo
	, @sIsOwner AS CHAR(1) = 'N'						--戶主,慕老,授權人
	, @sCashOut AS NUMERIC(18,4) = @pCashOut			--正數為CASH OUT 負數為CASH IN
	, @sCashOutHKD AS NUMERIC(18,4) = @pCashOutHKD		--正數為CASH OUT 負數為CASH IN
	, @sCurrCode AS VARCHAR(3) = @pCurrCode				--當前勾取貨幣

	, @sDailyLimit_In AS NUMERIC(18,4) = 10000000		--CashIn 上限 -- OFF
	, @sDailyLimit_Out AS NUMERIC(18,4) = 5000000		--CashOut 上限
	, @sDailyLimit_Tran AS NUMERIC(18,4) = 2000000		--轉帳 上限
	, @sDailyLimit_Out_Tran AS NUMERIC(18,4) = 5000000	--轉帳 + CASHOUT 上限

	, @sMthlyLimit_Out AS NUMERIC(18,4) = 15000000		--CashOut 上限 每月

	, @sDailyLimit_Out_NotOnStandard AS NUMERIC(18,4) = 500000		--CashOut 上限 每日
	, @sMthlyLimit_Out_NotOnStandard AS NUMERIC(18,4) = 1000000		--CashOut 上限 每月

	, @sDailyIn AS NUMERIC(18,4) = 0					--當日CASH IN
	, @sDailyOut AS NUMERIC(18,4) = 0					--當日CASH OUT
	, @sDailyOut_Old AS NUMERIC(18,4) = 0				--當日CASH OUT - 舊數
	, @sMthlyOut_Old AS NUMERIC(18,4) = 0				--當日CASH OUT - 舊數
	, @sDailyTran AS NUMERIC(18,4) = 0					--當日轉帳
	, @sDailyTran_Old AS NUMERIC(18,4) = 0				--當日轉帳 - 舊數
	, @sDailyCashOutCnt AS INT = 0						--當日CASH OUT CNT
	, @sDailyTranferCnt AS INT = 0						--當日CASH IN CNT

	, @sMthIn AS NUMERIC(18,4) = 0						--當月CASH IN
	, @sMthOut AS NUMERIC(18,4) = 0						--當月CASH OUT

	, @sToday AS DATE = GETDATE()						--CutOffDate
	, @sLastMth AS DATE = DATEADD(MONTH,-1,GETDATE())
	, @sLineGrp AS NVARCHAR(20) = ''
	, @sShareGrp AS NVARCHAR(20) = ''
	, @sIsShareGrp AS CHAR(1) = 'N'
	, @sIsOnStandard AS CHAR(1) = 'N'

	/*
		case 1 = 2019-10-01號至2020-07-01號沒有轉過碼的戶口提款時																						OFF		戶主OFF MSG = 戶口不達標需要戶主親臨。
		case 2 = 有更改過戶主標籤的戶口提款時																											OFF		戶主OFF	MSG = 需原戶主親臨提款。
		case 3 = 每日提款人當日不可多個戶口提款																										OFF				MSG = 提款人本日已在XXXXXX戶口取款。
		case 4 = 所有JJ線，除開工外都需要戶主/授權人親臨現場提款轉帳。																					OFF		戶主OFF	MSG = 需要戶主或授權人親臨現場提款轉帳。
		case 5 = 7月11日之後的新開戶，戶口轉帳只可以轉出不能轉入																										MSG = 新開戶，14日內轉帳只可以轉出不能轉入。

		case 6 = 達標戶口，每戶單一個客人每日提款上限為XXX萬																							OFF		戶主OFF	MSG = 客人取款超出上限XXX萬，需要戶主親臨。
		case 7 = 達標戶口，每戶每日轉帳上限為XXX萬																										OFF				MSG = 轉帳超出上限XXX萬。
		case 8 = 達標戶口，每戶每日累計總提款加轉帳總額為XXX萬(包括戶主/授權人/客人)	(戶口上限XXX萬HKD....股東上限XXX萬HKD)								OFF				MSG = 本戶取款加轉帳超出上限XXX萬。
		case 9 = 達標戶口每月非戶主/授權人的取款上限為1500萬 超過需戶主親臨																				OFF		戶主OFF	MSG = 本月因非戶主或授權人取款已超過上限，需要戶主或授權人親臨取款。

		case 10 = 不達標戶口 如果提款>後存款需要提示																													MSG = 不達標戶口取舊存款(XXX萬)
		case 11 = 達標戶口 每日 舊存款 取款上限為500(當中包括200 轉帳)																									MSG = 本日已舊存款取款已超過500萬(轉帳XX萬)
					


	*/
	, @sHitCase AS INT = 0	
	, @sHitCaseMsg AS NVARCHAR(1000) = ''							
	
	RETURN;
	IF (SELECT COUNT(1) FROM dbo.mAgentCompRelate macr WHERE macr.wAgentCodeIn = @sAgentCodeIn) > 0
	BEGIN
		RETURN;
	END;

	IF @sAgentCodeIn IN (
		'1000010180'
		,'1000011769'
		,'1000031510'
		,'1000029881'
		,'9500026037'
		,'1000011770'
		,'1000011771'
	)
	BEGIN
		RETURN;
	END;

	--------------------------------------------------------------------------------
	--存錢OFF

	IF @sCashOutHKD < 0 
	BEGIN
		RETURN;
	END
	
	--------------------------------------------------------------------------------
	--1. 括免原始股東(AA1, BB1,BB2 ,BB6,CC31 GG68,MM8,KK222)，股東，二線股東提款交易提示。
	IF (SELECT COUNT(1)
		FROM dbo.mAgent ma
		WHERE ma.wAgentCodeIn = @sAgentCodeIn
			  AND ma.wAgentCode_Old IN ( 'AA1', 'BB1', 'BB2', 'BB6', 'CC31', 'GG68', 'MM8', 'KK222' )
	) > 0
	BEGIN
		--SET @sIsShareGrp = 'Y'
		--SET @sDailyLimit_Tran = 10000000
		RETURN;
	END
	
	--IF (SELECT COUNT(1)
	--	FROM dbo.mAgentBal mab
	--	WHERE mab.wAgentCodeIn = @sAgentCodeIn
	--	AND mab.wCapitalAmt > 0			  
	--) > 0
	--BEGIN
	--	SET @sIsShareGrp = 'Y'
	--	--SET @sDailyLimit_Tran = 10000000
	--	--RETURN;
	--END

	--------------------------------------------------------------------------------
		
	IF (SELECT wType FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @sAgentCodeIn) = 'AGENT' 
	BEGIN

		--戶主
		IF (SELECT COUNT(1) FROM dbo.mAgent ma 
			LEFT JOIN mAgentAuthAccess aaa
			ON ma.wAgentCodeIn = aaa.wAgentCodeIn
			AND aaa.wAuTypeCode = 'AU_STORE'
			WHERE ma.wUpLvlAgentCodeIn = @sAgentCodeIn 
			AND (
				(ma.wType = 'AUTH' AND ma.wAuthIdentity IN ('BOSS','AUTH') AND aaa.wValue = 'Y') 
				OR (ma.wType = 'AUTH' AND ma.wAuthIdentity IN ('OWNER')) 
				)			
			AND ma.wCName = @pCustCName
			) > 0
		BEGIN
			SET @sIsOwner = 'Y'
		END

		IF (SELECT COUNT(1) FROM dbo.mAgent ma 
			WHERE ma.wAgentCodeIn = @sAgentCodeIn 
			AND ma.wType = 'AGENT'	
			AND ma.wCName = @pCustCName
			) > 0
		BEGIN
			SET @sIsOwner = 'Y'
		END

		--達標 --2019-10-01號至2020-07-01號沒有轉碼超過10萬HK的戶口為不達標戶口
		IF (SELECT COUNT(1) FROM sunerp.dbo.AgentLabelSnapshot als
			WHERE als.AgentCodeIn = @sAgentCodeIn
			AND als.LabelCode = 'NOTTOSTANDARD'
		) = 0 
		BEGIN
			SET @sIsOnStandard = 'Y'
		END
		
		----2019-10-01號至2020-07-01號沒有轉過碼的戶口提款時
		--IF (SELECT COUNT(1) FROM dbo.mAgentBalRollingDay mabrd 
		--	WHERE mabrd.wAgentCodeIn = @sAgentCodeIn
		--	AND mabrd.wDate BETWEEN '2019-10-01' AND '2020-07-01') = 0
		--	AND @sIsOwner = 'N' 
		--BEGIN			
		--	SET @sHitCase = 1;
		--	SET @sHitCaseMsg = N'戶口不達標需要戶主親臨。'
		--END	

		--------------------------------------------------------------------------------

		----有更改過戶主標籤的戶口提款時
		--IF @sHitCase = 0 
		--AND @sIsOwner = 'N' 
		--AND (SELECT COUNT(1) FROM SUNERP.dbo.AgentLabelSnapshot als WHERE als.AgentCodeIn = @sAgentCodeIn AND als.LabelCode = 'AGENTNAMECHANGE') > 0
		--BEGIN
		--	SET @sHitCase = 2;
		--	SET @sHitCaseMsg = N'需原戶主親臨提款。'
		--END

		--------------------------------------------------------------------------------

		----每日提款人當日不可多個戶口提款
		--IF @sHitCase = 0
		--BEGIN
		--	DECLARE @sSameCustAgent VARCHAR(14)			

		--	;WITH cteRollingCentre AS (
		--		SELECT ercd.* FROM dbo.eRollingCentreDtl ercd 
		--		INNER JOIN dbo.eRollingCentre erc
		--		ON erc.wBatchGuid = ercd.wBatchGuid
		--		WHERE ercd.wCurDateTime >= @sToday
		--		AND ercd.wType = 'ECHIP_B'
		--	), cteBPlay AS (
		--		SELECT ect.* FROM dbo.eChipTran ect 
		--		INNER JOIN dbo.eChipTranMapping ectm
		--		ON ect.RowID = ectm.wChipTranRid
		--		WHERE ect.wCurDateTime >= @sToday
		--	), cteGuid AS (
		--		SELECT wGuid FROM cteRollingCentre
		--		UNION ALL 
		--		SELECT wGuid FROM cteBPlay
		--	)

		--	SELECT TOP 1 @sSameCustAgent = etcd.wAgentCodeIn
		--	FROM dbo.eTransferCentreDtl etcd 	
		--	INNER JOIN dbo.mCustomer mc
		--	ON etcd.wCustomerRid = mc.RowID	
		--	LEFT JOIN cteGuid cg
		--	ON etcd.wGuid = cg.wGuid
		--	WHERE etcd.wCurDateTime >= @sToday
		--	AND etcd.wProcessType = 'STC'
		--	AND cg.wGuid IS NULL
		--	AND etcd.wType IN ('CHIP','CAPITAL') 
		--	AND wSubType IN ('B','M','S','C') 
		--	AND etcd.wRelatType = 'CASH'
		--	AND etcd.wAgentCodeIn <> @sAgentCodeIn
		--	AND mc.wIDNo = @sCustIDNo
		--	GROUP BY etcd.wAgentCodeIn


		--	IF ISNULL(@sSameCustAgent,'') <> ''
		--	BEGIN
		--		SET @sHitCase = 3;
		--		SET @sHitCaseMsg = N'提款人本日已在 ' + (SELECT TOP 1 ma.wAgentCode_Display FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @sSameCustAgent) + N' 戶口取款。'
		--	END 

		--END

		--------------------------------------------------------------------------------

		--;WITH cteRollingCentre AS (
		--	SELECT ercd.* FROM dbo.eRollingCentreDtl ercd 
		--	INNER JOIN dbo.eRollingCentre erc
		--	ON erc.wBatchGuid = ercd.wBatchGuid
		--	WHERE ercd.wCurDateTime >= @sToday
		--	AND erc.wAgentCodeIn = @sAgentCodeIn
		--	AND ercd.wType = 'ECHIP_B'
		--), cteBPlay AS (
		--	SELECT ect.* FROM dbo.eChipTran ect 
		--	INNER JOIN dbo.eChipTranMapping ectm
		--	ON ect.RowID = ectm.wChipTranRid
		--	WHERE ect.wAgentCodeIn = @sAgentCodeIn
		--	AND ect.wCurDateTime >= @sToday
		--), cteGuid AS (
		--	SELECT wGuid FROM cteRollingCentre
		--	UNION ALL 
		--	SELECT wGuid FROM cteBPlay
		--)

		--SELECT
		--@sDailyIn = SUM(etcd.wAmountHKD * CASE WHEN cg.wGuid IS NULL AND etcd.wProcessType = 'STC' AND etcd.wType = 'CASH' AND etcd.wRelatType = 'CHIP' AND etcd.wRelatSubType = 'B' THEN 1 ELSE 0 END) ,
		--@sDailyOut = SUM(etcd.wAmountHKD * CASE WHEN cg.wGuid IS NULL AND etcd.wProcessType = 'STC' AND etcd.wType IN ('CHIP','CAPITAL') AND wSubType IN ('B','M','S','C') AND etcd.wRelatType = 'CASH' THEN 1 ELSE 0 END) ,
		--@sDailyCashOutCnt = SUM(CASE WHEN cg.wGuid IS NULL AND etcd.wProcessType = 'STC' AND etcd.wType IN ('CHIP','CAPITAL') AND wSubType IN ('B','M','S','C') AND etcd.wRelatType = 'CASH' THEN 1 ELSE 0 END),
		--@sLineGrp = ma.wLineGrp,
		--@sShareGrp = ma.wShareGrp
		--FROM dbo.mAgent ma
		--LEFT JOIN dbo.eTransferCentreDtl etcd 		
		--ON etcd.wAgentCodeIn = ma.wAgentCodeIn
		--LEFT JOIN cteGuid cg
		--ON etcd.wGuid = cg.wGuid
		--WHERE etcd.wAgentCodeIn = @sAgentCodeIn
		--AND etcd.wCurDateTime >= @sToday
		--AND etcd.wProcessType = 'STC'
		--AND cg.wGuid IS NULL
		--GROUP BY etcd.wAgentCodeIn, ma.wLineGrp, ma.wShareGrp
				
		--SELECT
		--@sDailyTran = SUM(etcd.wAmountHKD),
		--@sDailyTranferCnt = COUNT(1)
		--FROM dbo.mAgent ma
		--LEFT JOIN dbo.eTransferCentreDtl etcd 		
		--ON etcd.wAgentCodeIn = ma.wAgentCodeIn
		--WHERE etcd.wAgentCodeIn = @sAgentCodeIn
		--AND etcd.wCurDateTime >= @sToday
		--AND etcd.wProcessType IN ('STC','SUN')
		--AND etcd.wIsTransfer = 'Y'
		--GROUP BY etcd.wAgentCodeIn	

		----------------------------------------------------------------------------------

		----每日提款人當日不可多個戶口提款
		--IF @sHitCase = 0 
		--AND @sIsOwner = 'N' 
		--AND @sShareGrp = 'JJ' 
		--BEGIN
		--	SET @sHitCase = 4;
		--	SET @sHitCaseMsg = N'需要戶主或授權人親臨現場提款轉帳。'
		--END

		--------------------------------------------------------------------------------

		--7月11日之後的新開戶，戶口轉帳只可以轉出不能轉入
		/*
		IF @sHitCase = 0 AND @pIsTranfer = 'Y' 
		BEGIN
			SELECT
    			wRowNum = ROW_NUMBER() OVER(ORDER BY wAgentCodeIn), 
				*
			INTO
    			#sDataSet_GetAgentDailyCashOut
			FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
			WITH (
				wAgentCodeIn VARCHAR(14)
			)

			IF (SELECT COUNT(1) FROM dbo.mAgent ma 
				INNER JOIN #sDataSet_GetAgentDailyCashOut ds
				ON ma.wAgentCodeIn = ds.wAgentCodeIn
				WHERE ma.wCreateDate > '2020-07-11' 
				AND DATEDIFF(DAY,ma.wCreateDate,@sToday) < 14) > 0
			BEGIN
				SET @sHitCase = 5;
				SET @sHitCaseMsg = N'新開戶，14日內轉帳只可以轉出不能轉入'
			END
		END
		*/
		--------------------------------------------------------------------------------
	
		---- 達標戶口，每戶單一個客人每日提款上限為XXX萬
		--IF @sHitCase = 0 
		--AND @sIsOwner = 'N'
		--AND (ISNULL(@sDailyOut, 0) + @sCashOutHKD) > @sDailyLimit_Out
		--BEGIN
		--	SET @sHitCase = 6;
		--	SET @sHitCaseMsg = N'客人取款超出上限' + CAST(CONVERT(REAL,@sDailyLimit_Out/10000) AS VARCHAR(10)) + N'萬，需要戶主親臨。'
		--END

		--------------------------------------------------------------------------------

		---- 達標戶口，每戶每日轉帳上限為XXX萬
		--IF @sHitCase = 0 
		--AND @pIsTranfer = 'Y'
		--AND (ISNULL(@sDailyTran, 0) + @sCashOutHKD) > @sDailyLimit_Tran
		--BEGIN
		--	SET @sHitCase = 7;
		--	SET @sHitCaseMsg = N'轉帳超出上限' + CAST(CONVERT(REAL,@sDailyLimit_Tran/10000) AS VARCHAR(10)) + N'萬。'
		--END

		--------------------------------------------------------------------------------

		---- 達標戶口，每戶每日累計總提款加轉帳總額為XXX萬(包括戶主/授權人/客人 累計可提款+轉帳總額XXX萬)	
		--IF @sHitCase = 0 
		--AND (ISNULL(@sDailyOut, 0) + ISNULL(@sDailyTran, 0) + @sCashOutHKD) > @sDailyLimit_Out_Tran
		--BEGIN
		--	SET @sHitCase = 8;
		--	SET @sHitCaseMsg = N'本戶取款加轉帳超出上限' + CAST(CONVERT(REAL,@sDailyLimit_Out_Tran/10000) AS VARCHAR(10)) + N'萬'
		--END

		--------------------------------------------------------------------------------

		----達標戶口每月非戶主/授權人的取款上限為1500萬 超過需戶主親臨
		--IF @sHitCase = 0 AND @sIsOwner = 'N'
		--BEGIN
		--	;WITH cteRollingCentre AS (
		--		SELECT ercd.* FROM dbo.eRollingCentreDtl ercd 
		--		INNER JOIN dbo.eRollingCentre erc
		--		ON erc.wBatchGuid = ercd.wBatchGuid
		--		WHERE ercd.wCurDateTime >= @sLastMth
		--		AND erc.wAgentCodeIn = @sAgentCodeIn
		--		AND ercd.wType = 'ECHIP_B'
		--	), cteBPlay AS (
		--		SELECT ect.* FROM dbo.eChipTran ect 
		--		INNER JOIN dbo.eChipTranMapping ectm
		--		ON ect.RowID = ectm.wChipTranRid
		--		WHERE ect.wAgentCodeIn = @sAgentCodeIn
		--		AND ect.wCurDateTime >= @sLastMth
		--	), cteGuid AS (
		--		SELECT wGuid FROM cteRollingCentre
		--		UNION ALL 
		--		SELECT wGuid FROM cteBPlay
		--	)

		--	SELECT
		--	@sMthIn = SUM(etcd.wAmountHKD * CASE WHEN cg.wGuid IS NULL AND etcd.wProcessType = 'STC' AND etcd.wType = 'CASH' AND etcd.wRelatType = 'CHIP' AND etcd.wRelatSubType = 'B' THEN 1 ELSE 0 END) ,
		--	@sMthOut = SUM(etcd.wAmountHKD * CASE WHEN cg.wGuid IS NULL AND etcd.wProcessType = 'STC' AND etcd.wType IN ('CHIP','CAPITAL') AND wSubType IN ('B','M','S','C') AND etcd.wRelatType = 'CASH' THEN 1 ELSE 0 END) 
		--	FROM dbo.mAgent ma
		--	LEFT JOIN dbo.eTransferCentreDtl etcd 		
		--	ON etcd.wAgentCodeIn = ma.wAgentCodeIn
		--	LEFT JOIN cteGuid cg
		--	ON etcd.wGuid = cg.wGuid
		--	WHERE etcd.wAgentCodeIn = @sAgentCodeIn
		--	AND etcd.wCurDateTime >= @sLastMth
		--	AND etcd.wProcessType = 'STC'
		--	AND cg.wGuid IS NULL
		--	GROUP BY etcd.wAgentCodeIn

		--	IF (ISNULL(@sMthOut, 0) + @sCashOutHKD) > @sMthlyLimit_Out
		--	BEGIN
		--		SET @sHitCase = 9;
		--		SET @sHitCaseMsg = N'本月因非戶主或授權人取款已超過上限' + CAST(CONVERT(REAL,@sDailyLimit_Out/10000) AS VARCHAR(10)) + N'萬，需要戶主或授權人親臨取款。'
		--	END

		--END

		--------------------------------------------------------------------------------
		--加入ALL = HKD
		SELECT fgcla.wCurrCode,
				fgcla.wCName,
				fgcla.wEName,
				fgcla.wFxRate,
				fgcla.wFxRateDivide,
				fgcla.wFxRate_Mth,
				fgcla.wFxRateDivide_Mth,
				fgcla.wToCurrCode,
				fgcla.wCurrCodeAvailable 
		INTO #sCurrLst
		FROM dbo.fnGetCurrList_All('','HKD','','') fgcla
		
		--------------------------------------------------------------------------------
		-- 前後存款 -2020-07-10
		DECLARE @sBefore_Amt AS NUMERIC(18,4) = 0, @sAfter_Amt AS NUMERIC(18,4) = 0
		DECLARE @sBefore_Amt_HKD AS NUMERIC(18,4) = 0, @sAfter_Amt_HKD AS NUMERIC(18,4) = 0
		
		--拎前後數
		SELECT mabd.wAgentCodeIn,
               mabd.wCurDateTime,
               mabd.wCurrCode,
               mabd.wSCC_Bal_before,
               mabd.wSCC_Bal_after,
               mabd.wBal 
		INTO #AgentBalDtl
		FROM dbo.mAgentBalDtl mabd 
		WHERE mabd.wAgentCodeIn = @sAgentCodeIn

		SELECT @sBefore_Amt = CASE WHEN mabd.wSCC_Bal_before < 0 THEN 0 ELSE mabd.wSCC_Bal_before END 
		, @sAfter_Amt = CASE WHEN mabd.wSCC_Bal_before < 0  THEN mabd.wSCC_Bal_after + wSCC_Bal_before ELSE mabd.wSCC_Bal_after END
		, @sBefore_Amt_HKD = CASE WHEN mabd.wSCC_Bal_before < 0 THEN 0 ELSE mabd.wSCC_Bal_before END * scl.wFxRate
		, @sAfter_Amt_HKD = CASE WHEN mabd.wSCC_Bal_before < 0  THEN mabd.wSCC_Bal_after + wSCC_Bal_before ELSE mabd.wSCC_Bal_after END * scl.wFxRate
		FROM #AgentBalDtl mabd 
		INNER JOIN #sCurrLst scl
		ON mabd.wCurrCode = scl.wCurrCode
		WHERE mabd.wAgentCodeIn = @sAgentCodeIn AND mabd.wCurrCode = @sCurrCode



		--本月提示：不達標戶，本月已取舊存款超過100萬
		--本日提示：不達標戶，本日已取舊存款超過50萬
		IF @sHitCase = 0  AND (@sCashOut > @sAfter_Amt) AND (@sIsOnStandard = 'N')
		BEGIN 

			--需要搵返當日CASH OUT 左既RECORD 出黎再計算舊存款...等值HKD

			;WITH cteRollingCentre AS (
				SELECT ercd.* FROM dbo.eRollingCentreDtl ercd 
				INNER JOIN dbo.eRollingCentre erc
				ON erc.wBatchGuid = ercd.wBatchGuid
				WHERE ercd.wCurDateTime >= @sToday
				AND erc.wAgentCodeIn = @sAgentCodeIn
				AND ercd.wType = 'ECHIP_B'
			), cteBPlay AS (
				SELECT ect.* FROM dbo.eChipTran ect 
				INNER JOIN dbo.eChipTranMapping ectm
				ON ect.RowID = ectm.wChipTranRid
				WHERE ect.wAgentCodeIn = @sAgentCodeIn
				AND ect.wCurDateTime >= @sToday
			), cteGuid AS (
				SELECT wGuid FROM cteRollingCentre
				UNION ALL 
				SELECT wGuid FROM cteBPlay
			)

			SELECT
			@sDailyIn = SUM(etcd.wAmountHKD * CASE WHEN cg.wGuid IS NULL AND etcd.wProcessType = 'STC' AND etcd.wType = 'CASH' AND etcd.wRelatType = 'CHIP' AND etcd.wRelatSubType = 'B' THEN 1 ELSE 0 END) ,
			@sDailyOut = SUM(etcd.wAmountHKD * CASE WHEN cg.wGuid IS NULL AND etcd.wProcessType = 'STC' AND etcd.wType IN ('CHIP','CAPITAL') AND wSubType IN ('B','M','S','C') AND etcd.wRelatType = 'CASH' THEN 1 ELSE 0 END) ,
			@sDailyOut_Old = SUM(mabdt.wSCC_Real_before * scl.wFxRate * CASE WHEN cg.wGuid IS NULL AND etcd.wProcessType = 'STC' AND etcd.wType IN ('CHIP','CAPITAL') AND wSubType IN ('B','M','S','C') AND etcd.wRelatType = 'CASH' THEN 1 ELSE 0 END) ,
			@sDailyCashOutCnt = SUM(CASE WHEN cg.wGuid IS NULL AND etcd.wProcessType = 'STC' AND etcd.wType IN ('CHIP','CAPITAL') AND wSubType IN ('B','M','S','C') AND etcd.wRelatType = 'CASH' THEN 1 ELSE 0 END),
			@sLineGrp = ma.wLineGrp,
			@sShareGrp = ma.wShareGrp
			FROM dbo.mAgent ma
			LEFT JOIN dbo.eTransferCentreDtl etcd 		
			ON etcd.wAgentCodeIn = ma.wAgentCodeIn
			LEFT JOIN Rollsmary_Archive.dbo.mAgentBalDtlTran mabdt
			ON etcd.wGuid = mabdt.wGuid
			LEFT JOIN cteGuid cg
			ON etcd.wGuid = cg.wGuid
			INNER JOIN #sCurrLst scl
			ON etcd.wFmCurrCode = scl.wCurrCode
			WHERE etcd.wAgentCodeIn = @sAgentCodeIn
			AND etcd.wCurDateTime >= @sToday
			AND etcd.wProcessType = 'STC'
			AND cg.wGuid IS NULL
			GROUP BY etcd.wAgentCodeIn, ma.wLineGrp, ma.wShareGrp

			-- 達標戶口，本日已舊存款取款已超過50萬

			IF @sHitCase = 0 
			AND (ISNULL(@sDailyOut_Old, 0) + (@sCashOutHKD - @sAfter_Amt_HKD)) > @sDailyLimit_Out_NotOnStandard
			BEGIN
				SET @sHitCase = 10;
				SET @sHitCaseMsg = N'不達標戶口，取舊存款' + CAST(CONVERT(REAL,(@sCashOut - @sAfter_Amt)/10000) AS VARCHAR(10)) + N'萬，' + CHAR(10) + N'本日已取舊存款超過' + CAST(CONVERT(REAL,(@sDailyLimit_Out_NotOnStandard)/10000) AS VARCHAR(10)) + N'萬' + @sCurrCode
			END

			IF @sHitCase = 0
			BEGIN
				--Monthly
				;WITH cteRollingCentre AS (
					SELECT ercd.* FROM dbo.eRollingCentreDtl ercd 
					INNER JOIN dbo.eRollingCentre erc
					ON erc.wBatchGuid = ercd.wBatchGuid
					WHERE ercd.wCurDateTime >= DATEADD(DAY,30,@sToday)
					AND erc.wAgentCodeIn = @sAgentCodeIn
					AND ercd.wType = 'ECHIP_B'
				), cteBPlay AS (
					SELECT ect.* FROM dbo.eChipTran ect 
					INNER JOIN dbo.eChipTranMapping ectm
					ON ect.RowID = ectm.wChipTranRid
					WHERE ect.wAgentCodeIn = @sAgentCodeIn
					AND ect.wCurDateTime >= DATEADD(DAY,30,@sToday)
				), cteGuid AS (
					SELECT wGuid FROM cteRollingCentre
					UNION ALL 
					SELECT wGuid FROM cteBPlay
				)

				SELECT
				@sMthlyOut_Old = SUM(mabdt.wSCC_Real_before * scl.wFxRate * CASE WHEN cg.wGuid IS NULL AND etcd.wProcessType = 'STC' AND etcd.wType IN ('CHIP','CAPITAL') AND wSubType IN ('B','M','S','C') AND etcd.wRelatType = 'CASH' THEN 1 ELSE 0 END) 
				FROM dbo.mAgent ma
				LEFT JOIN dbo.eTransferCentreDtl etcd 		
				ON etcd.wAgentCodeIn = ma.wAgentCodeIn
				LEFT JOIN Rollsmary_Archive.dbo.mAgentBalDtlTran mabdt
				ON etcd.wGuid = mabdt.wGuid
				LEFT JOIN cteGuid cg
				ON etcd.wGuid = cg.wGuid
				INNER JOIN #sCurrLst scl
				ON etcd.wFmCurrCode = scl.wCurrCode
				WHERE etcd.wAgentCodeIn = @sAgentCodeIn
				AND etcd.wCurDateTime >= DATEADD(DAY,30,@sToday)
				AND etcd.wProcessType = 'STC'
				AND cg.wGuid IS NULL
				GROUP BY etcd.wAgentCodeIn, ma.wLineGrp, ma.wShareGrp
				
				-- 達標戶口，本月已舊存款取款已超過100萬
				IF @sHitCase = 0 
				AND (ISNULL(@sMthlyOut_Old, 0) + (@sCashOutHKD - @sAfter_Amt_HKD)) > @sMthlyLimit_Out_NotOnStandard
				BEGIN
					SET @sHitCase = 10;
					SET @sHitCaseMsg = N'不達標戶口，取舊存款' + CAST(CONVERT(REAL,(@sCashOut - @sAfter_Amt)/10000) AS VARCHAR(10)) + N'萬，本月已取舊存款超過' + CAST(CONVERT(REAL,(@sMthlyLimit_Out_NotOnStandard)/10000) AS VARCHAR(10)) + N'萬' + @sCurrCode
				END

			END

			
		END 
	
		-- 達標戶口，本月已舊存款取款已超過100萬
		IF @sHitCase = 0 AND @pIsTranfer = 'Y' AND (@sIsOnStandard = 'N')
		BEGIN
			SET @sHitCase = 10;
			SET @sHitCaseMsg = N'不達標戶口不能轉帳'
		END

		--達標戶口先對同貨幣..再對當日提取金額
		IF @sHitCase = 0  AND (@sCashOut > @sAfter_Amt) AND (@sIsOnStandard = 'Y')
		BEGIN 

			--需要搵返當日CASH OUT 左既RECORD 出黎再計算舊存款...等值HKD

			;WITH cteRollingCentre AS (
				SELECT ercd.* FROM dbo.eRollingCentreDtl ercd 
				INNER JOIN dbo.eRollingCentre erc
				ON erc.wBatchGuid = ercd.wBatchGuid
				WHERE ercd.wCurDateTime >= @sToday
				AND erc.wAgentCodeIn = @sAgentCodeIn
				AND ercd.wType = 'ECHIP_B'
			), cteBPlay AS (
				SELECT ect.* FROM dbo.eChipTran ect 
				INNER JOIN dbo.eChipTranMapping ectm
				ON ect.RowID = ectm.wChipTranRid
				WHERE ect.wAgentCodeIn = @sAgentCodeIn
				AND ect.wCurDateTime >= @sToday
			), cteGuid AS (
				SELECT wGuid FROM cteRollingCentre
				UNION ALL 
				SELECT wGuid FROM cteBPlay
			)

			SELECT
			@sDailyIn = SUM(etcd.wAmountHKD * CASE WHEN cg.wGuid IS NULL AND etcd.wProcessType = 'STC' AND etcd.wType = 'CASH' AND etcd.wRelatType = 'CHIP' AND etcd.wRelatSubType = 'B' THEN 1 ELSE 0 END) ,
			@sDailyOut = SUM(etcd.wAmountHKD * CASE WHEN cg.wGuid IS NULL AND etcd.wProcessType = 'STC' AND etcd.wType IN ('CHIP','CAPITAL') AND wSubType IN ('B','M','S','C') AND etcd.wRelatType = 'CASH' THEN 1 ELSE 0 END) ,
			@sDailyOut_Old = SUM(mabdt.wSCC_Real_before * scl.wFxRate * CASE WHEN cg.wGuid IS NULL AND etcd.wProcessType = 'STC' AND etcd.wType IN ('CHIP','CAPITAL') AND wSubType IN ('B','M','S','C') AND etcd.wRelatType = 'CASH' THEN 1 ELSE 0 END) ,
			@sDailyCashOutCnt = SUM(CASE WHEN cg.wGuid IS NULL AND etcd.wProcessType = 'STC' AND etcd.wType IN ('CHIP','CAPITAL') AND wSubType IN ('B','M','S','C') AND etcd.wRelatType = 'CASH' THEN 1 ELSE 0 END),
			@sLineGrp = ma.wLineGrp,
			@sShareGrp = ma.wShareGrp
			FROM dbo.mAgent ma
			LEFT JOIN dbo.eTransferCentreDtl etcd 		
			ON etcd.wAgentCodeIn = ma.wAgentCodeIn
			LEFT JOIN Rollsmary_Archive.dbo.mAgentBalDtlTran mabdt
			ON etcd.wGuid = mabdt.wGuid
			LEFT JOIN cteGuid cg
			ON etcd.wGuid = cg.wGuid
			INNER JOIN #sCurrLst scl
			ON etcd.wFmCurrCode = scl.wCurrCode
			WHERE etcd.wAgentCodeIn = @sAgentCodeIn
			AND etcd.wCurDateTime >= @sToday
			AND etcd.wProcessType = 'STC'
			AND cg.wGuid IS NULL
			GROUP BY etcd.wAgentCodeIn, ma.wLineGrp, ma.wShareGrp
				
			SELECT
			@sDailyTran = SUM(etcd.wAmountHKD),
			@sDailyTran_Old = SUM(mabdt.wSCC_Real_before * scl.wFxRate),
			@sDailyTranferCnt = COUNT(1)
			FROM dbo.mAgent ma
			LEFT JOIN dbo.eTransferCentreDtl etcd 		
			ON etcd.wAgentCodeIn = ma.wAgentCodeIn
			LEFT JOIN Rollsmary_Archive.dbo.mAgentBalDtlTran mabdt
			ON etcd.wGuid = mabdt.wGuid
			INNER JOIN #sCurrLst scl
			ON etcd.wFmCurrCode = scl.wCurrCode
			WHERE etcd.wAgentCodeIn = @sAgentCodeIn
			AND etcd.wCurDateTime >= @sToday
			AND etcd.wProcessType IN ('STC','SUN')
			AND etcd.wIsTransfer = 'Y'
			GROUP BY etcd.wAgentCodeIn	

			--------------------------------------------------------------------------------
	
			-- 達標戶口，本日已舊存款取款已超過500萬
			IF @sHitCase = 0 
			AND @sIsOwner = 'N'
			AND (ISNULL(@sDailyOut_Old, 0) + (@sCashOutHKD - @sAfter_Amt_HKD)) > @sDailyLimit_Out
			BEGIN
				SET @sHitCase = 6;
				SET @sHitCaseMsg = N'本日已舊存款取款已超過' + CAST(CONVERT(REAL,@sDailyLimit_Out/10000) AS VARCHAR(10)) + N'萬'
			END

			--------------------------------------------------------------------------------

			-- 達標戶口，本日已舊存款轉賬已超過200萬
			IF @sHitCase = 0 
			AND @pIsTranfer = 'Y'
			AND (ISNULL(@sDailyTran_Old, 0) + (@sCashOutHKD - @sAfter_Amt_HKD)) > @sDailyLimit_Tran
			BEGIN
				SET @sHitCase = 7;
				SET @sHitCaseMsg = N'本日已舊存款轉賬已超過' + CAST(CONVERT(REAL,@sDailyLimit_Tran/10000) AS VARCHAR(10)) + N'萬。'
			END
			--------------------------------------------------------------------------------

			-- 達標戶口，本日已舊存款取款已超過500萬(包括轉賬XX萬)
			IF @sHitCase = 0 
			AND (ISNULL(@sDailyOut, 0) + ISNULL(@sDailyTran, 0) + (@sCashOutHKD - @sAfter_Amt_HKD)) > @sDailyLimit_Out_Tran
			BEGIN
				SET @sHitCase = 8;
				SET @sHitCaseMsg = N'本日已舊存款取款已超過' + CAST(CONVERT(REAL,@sDailyLimit_Out_Tran/10000) AS VARCHAR(10)) + N'萬 (包括轉賬' + CAST(CONVERT(REAL,@sDailyLimit_Tran/10000) AS VARCHAR(10)) + N'萬)'
			END

			--------------------------------------------------------------------------------

		END

		--------------------------------------------------------------------------------

		SELECT @sAgentCodeIn AS wAgentCodeIn, 
		ISNULL(@sDailyIn, 0) AS wInAmountHKD, 
		ISNULL(@sDailyOut, 0) AS wOutAmountHKD, 
		ISNULL(@sDailyTran, 0) AS wTranAmountHKD, 
		CASE WHEN @sHitCase > 0 THEN 'Y' ELSE 'N' END AS wIsShowAlert,
		@sHitCaseMsg AS wAlertHeader
		FROM dbo.mAgent ma
		WHERE ma.wAgentCodeIn = @sAgentCodeIn




		--;WITH cteUser AS (
		--	SELECT TOP 1 maf.wAgentCodeIn, md.wCode, mu.wCName, mu.wPrivateTel
		--	FROM dbo.mAgentFollow maf 
		--	INNER JOIN dbo.mDepartment md
		--	ON maf.wDeptRid = md.RowID
		--	INNER JOIN dbo.eTeamMembers etm
		--	ON maf.wTeamRid = etm.wTeamRID
		--	INNER JOIN dbo.mUsr mu
		--	ON etm.wUsrRid = mu.RowID
		--	WHERE maf.wStatus = 'A' 
		--	AND maf.wYearMth = ''
		--	AND etm.wStatus = 'A'
		--	AND etm.wYearMth = ''
		--	AND etm.wRole = 'LEADER'
		--	AND maf.wDeptRid = 28
		--	AND maf.wAgentCodeIn = @sAgentCodeIn
		--	ORDER BY etm.wCreateDt DESC
            
		--	UNION ALL
            
		--	SELECT TOP 1 maf.wAgentCodeIn, md.wCode, mu.wCName, mu.wPrivateTel
		--	FROM dbo.mAgentFollow maf 
		--	INNER JOIN dbo.mDepartment md
		--	ON maf.wDeptRid = md.RowID
		--	INNER JOIN dbo.eTeamMembers etm
		--	ON maf.wTeamRid = etm.wTeamRID
		--	INNER JOIN dbo.mUsr mu
		--	ON etm.wUsrRid = mu.RowID
		--	WHERE maf.wStatus = 'A' 
		--	AND maf.wYearMth = ''
		--	AND etm.wStatus = 'A'
		--	AND etm.wYearMth = ''
		--	AND etm.wRole = 'LEADER'
		--	AND maf.wDeptRid = 34
		--	AND maf.wAgentCodeIn = @sAgentCodeIn
		--	ORDER BY etm.wCreateDt desc

		--), cteResult AS (
		--	SELECT @sAgentCodeIn AS wAgentCodeIn, 
		--	ISNULL(@sDailyIn, 0) AS wInAmountHKD, 
		--	ISNULL(@sDailyOut, 0) AS wOutAmountHKD, 
		--	--(@sCashOutHKD + ISNULL(@sDailyOut, 0)) - ISNULL(@sDailyIn, 0) - @sDailyLimit AS wDailyLimit,
		
		--	CASE 
		--		WHEN @sCashOutHKD > 0 
		--		THEN (@sCashOutHKD + ISNULL(@sDailyOut, 0)) - ISNULL(@sDailyIn, 0) - @sDailyLimit_Out
		--		ELSE (@sCashOutHKD * -1 + ISNULL(@sDailyIn, 0)) - ISNULL(@sDailyOut, 0) - @sDailyLimit_In 
		--	END 
		--	AS wDailyLimit,

		--	CASE WHEN wCode = 'DEVELOP' THEN cu.wCName ELSE '' END AS wMDCName,
		--	CASE WHEN wCode = 'DEVELOP' THEN cu.wPrivateTel ELSE '' END AS wMDTel,
		--	CASE WHEN wCode = 'HOUSEKEEPER' THEN cu.wCName ELSE '' END AS wVIPCName,
		--	CASE WHEN wCode = 'HOUSEKEEPER' THEN cu.wPrivateTel ELSE '' END AS wVIPTel 
		--	FROM dbo.mAgent ma
		--	LEFT JOIN cteUser cu
		--	ON ma.wAgentCodeIn = cu.wAgentCodeIn
		--	WHERE ma.wAgentCodeIn = @sAgentCodeIn
		--), cteLvAgent AS (
		--	--CASE 1: 原始股東及其下線 (B.C.G.M.K線)
		--	--CASE 2: 股東下線
		--	--CASE 3: 有MD/VIP 跟進人戶口
		--	--CASE 4: 其他 (無跟進人)
		--	SELECT ma.wAgentCodeIn,mal.wLvlAgentCodeIn,ma2.wIsDirectCreditAcc	
		--	FROM dbo.mAgent ma
		--	INNER JOIN dbo.mAgentLevel mal
		--	ON ma.wAgentCodeIn = mal.wAgentCodeIn
		--	AND mal.wExpireYearMth = ''
		--	INNER JOIN dbo.mAgent ma2
		--	ON mal.wLvlAgentCodeIn = ma2.wAgentCodeIn
		--	WHERE ma.wAgentCodeIn = @sAgentCodeIn
		--	AND ma2.wIsDirectCreditAcc = 'Y'
		--), cteLvAgentCapital AS (
		--	SELECT la.wAgentCodeIn, COUNT(*) AS wCnt
		--	FROM cteLvAgent la
		--	INNER JOIN dbo.mAgentBal mab
		--	ON la.wLvlAgentCodeIn = mab.wAgentCodeIn
		--	WHERE mab.wCapitalAmt > 0
		--	GROUP BY la.wAgentCodeIn
		--)


		--SELECT cr.wAgentCodeIn,
		--	   cr.wInAmountHKD,
		--	   cr.wOutAmountHKD,
		--	   cr.wDailyLimit,
		--	   @sDailyTranferCnt AS wDailyTranferCnt,
		--	   @sDailyCashOutCnt AS wDailyCashOutCnt,

		--	   CASE WHEN @pIsTranfer = 'Y' AND @sDailyTranferCnt > 0 THEN 'Y'
		--	   WHEN @pIsTranfer = 'N' AND @sCashOutHKD > 0 AND @sDailyCashOutCnt > 0 THEN 'Y'
		--	   WHEN @pIsTranfer = 'N' AND cr.wDailyLimit > 0 THEN 'Y'
		--	   WHEN @pIsTranfer = 'Y' AND @sCashOutHKD + @sDailyTran > @sDailyLimit_Tran THEN 'Y'
		--	   ELSE 'N' END AS wIsShowAlert,

		--	   CASE WHEN @pIsTranfer = 'Y' AND @sDailyTranferCnt > 0 THEN N'超過每天轉帳上限次數1次'
		--	   WHEN @pIsTranfer = 'N' AND @sCashOutHKD > 0 AND @sDailyCashOutCnt > 0 THEN N'超過每天提款上限次數1次'
		--	   WHEN @pIsTranfer = 'N' AND cr.wDailyLimit > 0 THEN IIF(@sCashOutHKD > 0, N'超過每天提款上限',N'大於本日免通知金額')
		--	   WHEN @pIsTranfer = 'Y' AND @sCashOutHKD + @sDailyTran > @sDailyLimit_Tran THEN N'超過每天轉帳上限金額500萬HKD'
		--	   ELSE 'N' END AS wAlertHeader,
			   
		--	   CASE 
		--	   WHEN @sLineGrp IN ('B','C','G','M','K') THEN '1' 
		--	   WHEN ct.wCnt > 0 THEN '2'
		--	   WHEN Max(cr.wMDCName) <> '' OR Max(cr.wVIPCName) <> '' THEN '3'
		--	   ELSE '4' END AS wType,
		--	   Max(cr.wMDCName) AS wMDCName, 
		--	   Max(cr.wMDTel) AS wMDTel,
		--	   Max(cr.wVIPCName) AS wVIPCName,
		--	   Max(cr.wVIPTel) AS wVIPTel
		--FROM cteResult cr
		--LEFT JOIN cteLvAgentCapital ct
		--ON cr.wAgentCodeIn = ct.wAgentCodeIn
		--GROUP BY 
		--	cr.wAgentCodeIn,
		--	cr.wInAmountHKD,
		--	cr.wOutAmountHKD,
		--	cr.wDailyLimit,
		--	ct.wCnt
	END
	ELSE
	BEGIN

		RETURN

	END

	if object_id('tempdb..#sDataSet_GetAgentDailyCashOut') is not null
		DROP TABLE #sDataSet_GetAgentDailyCashOut

	if object_id('tempdb..#AgentBalDtl') is not null
		DROP TABLE #AgentBalDtl

	if object_id('tempdb..#sCurrLst') is not null
		DROP TABLE #sCurrLst

	EXEC sp_xml_removedocument @sDocHandle
END


GO
