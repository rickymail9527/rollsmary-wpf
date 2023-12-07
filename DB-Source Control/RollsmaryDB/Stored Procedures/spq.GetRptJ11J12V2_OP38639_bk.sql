SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptJ11J12V2_OP38639_bk]
(
/*
	版面: 報表->J11及J12博彩佣金報表V2 OP#31884,11及J12博彩佣金報表
	2020-04-23 CREATE SP  
    exec  [spq].[GetRptJ11J12V2] '201907',0,'','Y','N'
	2020-04-30_14:56:22 OP#31884 修改J11 & J12 Logic
	2020-05-06_17:59:28  OP#31884 B數去掉 wType = 'MTHCOMM'的Filter
	2020-08-12_15:13:02  OP#38639 1.列印 凱旋門2 2020年3月報表時有三條新濠鋒的B數顯示在報表內 少了條XX6的凱旋門B數
    2020-08-14_16:00:00  OP#38639 3.A數包括負轉碼
	                              5.B數的收入為負數時，佣金和總數變正數，收入為正數時，佣金和總數變負數
								  6.偷食時 開數戶口出一條0%佔成B數 上線位置出偷食的佔成數
								  7.B數多個佔成時 開數戶口顯示在左邊 其他戶口就顯示右邊(加查詢排序，加wBPlayRefNo字段返回)  
								  8.B數一條紀錄上線佔成的排序按照佔成比例大至小排序
	2021-08-11			 OP#44851, [Report] J11J12報表加入Program數 & 現金客即出 

*/
	@pDatePeroid AS		VARCHAR(6),
	@pCompNo	AS		INT,
	@pLineGrp	AS		NVARCHAR(20),  --20170504  R#30577 加上wLineGrp處理
	@pIncludeInactiveAccount AS	VARCHAR(1),
	@pOnlyGreaterThanMaxComm AS VARCHAR(1) = 'N'  --Y 只顯示佣金比率大於1.25%數據
)
AS
BEGIN
	SET NOCOUNT ON;
	 --for dbml
   /* 
	DECLARE @sResult TABLE(
		wDnAgentCodeIn VARCHAR(14),
        wAgentCodeIn VARCHAR(14),
		wAgentCode NVARCHAR(20),
		wCName NVARCHAR(50),
		wSettleLevel INT NOT Null,
		wTotalRoll DECIMAL(38,4),
		wTotalComm DECIMAL(38,4),
		wTotalDrink DECIMAL(38,4),
		wWinLoss	DECIMAL(18, 4),
		wDataType VARCHAR(1),
		wBPlayRefNo VARCHAR(20),
		wCommRate   DECIMAL(18, 4)
	);
	  SELECT * FROM @sResult;  RETURN;--*/
	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pDatePeroid, '01'))

	--Declare Table &  var
	BEGIN
		CREATE TABLE #sComm (
				wDnAgentCodeIn  VARCHAR(14),
				wAgentCodeIn	VARCHAR(14),
				wAgentCode	NVARCHAR(20),
				wCName		NVARCHAR(50),
				wSettleLevel	INT,
				wTotalRoll	DECIMAL(18, 4),
				wTotalComm	DECIMAL(18, 4),
				wTotalDrink	DECIMAL(18, 4),
				wWinLoss	DECIMAL(18, 4),
				wDataType   VARCHAR(1),
				wBPlayRefNo VARCHAR(20),
				wCommRate   DECIMAL(18, 4)
		);

		CREATE TABLE #sSpecialBPlayRefNo(
				wBPlayRefNo VARCHAR(15)
		 )

		CREATE TABLE #sBPlayComm (
				RowNo INT,
			   [wBPlayTranRID] BIGINT,
				wRefBPlayNo	 VARCHAR(20),
				wDnAgentCodeIn VARCHAR(14),
			   [wAgentCodeIn]	VARCHAR(14),
			   [wAgentCode]	NVARCHAR(20),
			   [wCName]		NVARCHAR(50),
			   [wSettleLevel]	INT,
			   wType  VARCHAR(5),
			   [wTotalRoll]	DECIMAL(18, 4),
			   [wWinLoss]	DECIMAL(18, 4),
			   [wTotalComm]	DECIMAL(18, 4),
			   [wCommRate]  DECIMAL(18, 4),
			   [wTotalDrink]	DECIMAL(18, 4)
			);
		--CREATE TABLE #sCommBPlay (
		--   [wDnAgentCodeIn] VARCHAR(14),
		--   [wAgentCodeIn]	VARCHAR(14),
		--   [wAgentCode]	NVARCHAR(20),
		--   [wCName]		NVARCHAR(50),
		--   [wSettleLevel]	INT,
		--   [wTotalRoll]	DECIMAL(18, 4),
		--   [wTotalComm]	DECIMAL(18, 4),
		--   [wTotalDrink]	DECIMAL(18, 4),
		--   wWinLoss	DECIMAL(18, 4),
		--   wDataType VARCHAR(1)
		--);

		CREATE TABLE #sCheckoutSettle (
				wDnAgentCodeIn  VARCHAR(14),
				wAgentCodeIn	VARCHAR(14),
				wAgentCode	NVARCHAR(20),
				wCName		NVARCHAR(50),
				wSettleLevel	INT,
				wTotalRoll	DECIMAL(18, 4),
				wTotalComm	DECIMAL(18, 4),
				wTotalDrink	DECIMAL(18, 4),
				wWinLoss	DECIMAL(18, 4),
				wDataType   VARCHAR(1),
				wBPlayRefNo VARCHAR(20),
				wCommRate   DECIMAL(18, 4)
		);


		CREATE TABLE #sProgramRolling (
				wDnAgentCodeIn  VARCHAR(14),
				wAgentCodeIn	VARCHAR(14),
				wAgentCode	NVARCHAR(20),
				wCName		NVARCHAR(50),
				wSettleLevel	INT,
				wTotalRoll	DECIMAL(18, 4),
				wTotalComm	DECIMAL(18, 4),
				wTotalDrink	DECIMAL(18, 4),
				wWinLoss	DECIMAL(18, 4),
				wDataType   VARCHAR(1),
				wBPlayRefNo VARCHAR(20),
				wCommRate   DECIMAL(18, 4)
		);




		DECLARE @sTable VARCHAR(50),
					@sDateTime VARCHAR(20),
					@sUseArchSettleTran VARCHAR(1);

		SET @sTable = 'eSettleTran';
		SET @sDateTime = CONCAT(@pDatePeroid, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
							@pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchSettleTran OUTPUT;	--varchar(1)


	END

	 /*
		2020-04-30_14:56:22 OP#31884 下面這些是外線, 
		如果系這一條線， 在這一個場，會有Counter，在這個Counter做的任何數， 都不關太陽城事，
		但如果一個V線的Account去了凱旋門， 他的B數，是要計入太陽城的
	 */
	SELECT wCompNo, wCageCodeIn, wLineGrp, wHaveCounter
		INTO #sOuterCompanyLineGrp
			FROM dbo.mCompanyLineGrp mclg
		WHERE mclg.wLineGrp <> ''
		AND mclg.wExpireYearMth = '';

	   
    --A數Base -->佣金率(#sCommDrinkRate)
	BEGIN

		SELECT
		    esis.wCompNo,
		    esis.wChipCode,
		    CAST(esis.wCommRate10 / 10000 AS DECIMAL(18, 4)) AS wCommRate,
		    CAST(esis.wDrinkRate10 / 10000 AS DECIMAL(18, 4)) AS wDrinkRate,
		    esis.wCurrCode,
		    ISNULL(esis.wPlayType, '') AS wPlayType,
		    esis.wCageCodeIn
		INTO #sCommDrinkRate
		FROM dbo.eSettleItemSet esis
		WHERE esis.wType = 'D'
			AND esis.wExpireYearMth = ''
			AND esis.wLineGrp = ''
			AND esis.wRollTypeCode = 'C';
	END;

	
	--B數Base-->BPlayRefNo #sSpecialBPlayRefNo
	BEGIN
		;With cteAllTelebetTranDtl AS (
					SELECT RowID, wBPlayRefNo, wType FROM dbo.eTelebetTranDtl AS ettd WITH (nolock)
					UNION ALL
					SELECT RowID, wBPlayRefNo, wType FROM arch.vwTelebetTranDtl AS vttd WITH (nolock)
				), cteEasyBetBPlay as 
				(
					Select DISTINCT ttd.wBPlayRefNo
					From cteAllTelebetTranDtl ttd
					Where ttd.wType = 'FUND_IN'
						AND ISNULL(ttd.wBPlayRefNo,'') != ''
				),cteSCMv3BPlay AS(
					SELECT DISTINCT ttpti.RefNo AS wBPlayRefNo
					FROM SUNERP.dbo.TelebetTranPlayTypeInfo ttpti
					WHERE ttpti.PlayType ='BPlay' AND
						  ttpti.RefNo <> ''
				),cteAllSpecialBPlay AS(
					SELECT wBPlayRefNo
					FROM cteEasyBetBPlay
					UNION
					SELECT wBPlayRefNo
					FROM cteSCMv3BPlay
				)

				INSERT INTO #sSpecialBPlayRefNo
				(
					wBPlayRefNo
				)
				SELECT casbp.wBPlayRefNo
				FROM cteAllSpecialBPlay casbp
	END

	-- A數(V & Q線) #sComm where wDataType = 'A' 
	/*
		2020-04-30_14:56:22 OP#31884 
		V & Q線原本是拿 AB數的，現時改爲只拿A數， B數另外取
		改爲只拿A數是用ShowType去判斷 (eRollTran.wShowType,'') in ('','BX','E')
		因爲Check了Live db, V線&OJ線Live都沒有wShowType = BE的， 所以不用加上AdmissionID的判斷
	*/
	BEGIN
		--V線戶口 OP#11253, J11J12報表加顯示V線戶口
		--Q線戶口 OP#17950,  J11J12報表加入OJ線戶口 2018-04-11 
		INSERT INTO #sComm (	  
				wDnAgentCodeIn, wAgentCodeIn, wAgentCode,wCName,
				wSettleLevel, wTotalRoll, wTotalComm, wTotalDrink, wWinLoss, wDataType, wBPlayRefNo, wCommRate
			)
			SELECT
			   tmp.wDnAgentCodeIn,
			   tmp.wAgentCodeIn,
			   tmp.wAgentCode,
			   tmp.wCName,
			   tmp.wSettleLevel,
			   SUM(tmp.wTotalRoll),
			   IIF((SUM(tmp.wTotalComm) + SUM(tmp.wTotalDrink)) / SUM(tmp.wTotalRoll) > (1.25 / 100), (1.25 / 100) * SUM(tmp.wTotalRoll) - SUM(tmp.wTotalDrink), SUM(tmp.wTotalComm)),  --if > 1.25, set comm + drink / roll = 1.25
			   SUM(tmp.wTotalDrink),
			   0 AS wWinLoss,
			   'A' AS wDataType,
			   '' AS wBPlayRefNo,
			    0.0 AS wCommRate  --界面再計算
			FROM(   
				SELECT
					ertd.wAgentCodeIn AS wDnAgentCodeIn,
					ertd.wAgentCodeIn,
					ma.wAgentCode,
					ma.wCName,
					-1 AS wSettleLevel,
					SUM(ertd.wRolling) AS wTotalRoll,
					SUM(ertd.wRolling * ISNULL(ccdr.wCommRate, 0)) AS wTotalComm,
					SUM(ertd.wRolling * ISNULL(ccdr.wDrinkRate, 0)) AS wTotalDrink
				FROM dbo.eRollTranDtl AS ertd
				INNER JOIN dbo.eRollTran AS ert ON ert.wTranNo = ertd.wTranNo
				INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = ertd.wAgentCodeIn
				LEFT JOIN #sCommDrinkRate AS ccdr ON ccdr.wCageCodeIn = ertd.wCageCodeIn
					AND ccdr.wCompNo = ertd.wCompNo
					AND ccdr.wCurrCode = ertd.wCurrCode
					AND ccdr.wChipCode = ert.wChipCode
					AND ccdr.wPlayType = ert.wPlayType
				LEFT JOIN dbo.mCompany AS mc ON mc.wCompNo = ertd.wCompNo
				WHERE ma.wLineGrp = 'V' 
					AND ISNULL(ert.wShowType,'') in ('','BX','E') --2020-04-30_14:56:22 原本的V線只拿A數， B數另外取 
					AND ertd.wYear + ertd.wMonth = @pDatePeroid
					AND (  
						   @pCompNo = 0
						   OR @pCompNo = ertd.wCompNo
					   )
					AND mc.wLocation NOT IN ('australia', 'australia_hkd', 'korea')

				GROUP BY ertd.wAgentCodeIn,
					ma.wAgentCode,
					ma.wCName
				HAVING SUM(ertd.wRolling) <> 0  -- 2020-08-13_16:00:00  OP#38639 3.A數包括負轉碼
				UNION ALL
				SELECT
					ertd.wAgentCodeIn AS wDnAgentCodeIn,
					ertd.wAgentCodeIn,
					ma.wAgentCode,
					ma.wCName,
					-1 AS wSettleLevel,
					SUM(ertd.wRolling) AS wTotalRoll,
					SUM(ertd.wRolling * ISNULL(ccdr.wCommRate, 0)) AS wTotalComm,
					SUM(ertd.wRolling * ISNULL(ccdr.wDrinkRate, 0)) AS wTotalDrink
				FROM dbo.eRollTranDtl AS ertd
				INNER JOIN dbo.eRollTran AS ert ON ert.wTranNo = ertd.wTranNo
				INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = ertd.wAgentCodeIn
				LEFT JOIN #sCommDrinkRate AS ccdr ON ccdr.wCageCodeIn = ertd.wCageCodeIn
					AND ccdr.wCompNo = ertd.wCompNo
					AND ccdr.wCurrCode = 'HKD'
					AND ccdr.wChipCode = 'HKD'
					AND ccdr.wPlayType = ert.wPlayType
				LEFT JOIN dbo.mCompany AS mc ON mc.wCompNo = ertd.wCompNo
				WHERE ma.wLineGrp = 'V'
					AND ISNULL(ert.wShowType,'') in ('','BX','E') --2020-04-30_14:56:22 原本的V線只拿A數， B數要從eBPlayTranSettle另外取 
					AND ertd.wYear + ertd.wMonth = @pDatePeroid
					AND (	  @pCompNo = 0
						  OR @pCompNo = ertd.wCompNo
					   )
					AND mc.wLocation IN ('australia', 'australia_hkd', 'korea')
				GROUP BY ertd.wAgentCodeIn,
					ma.wAgentCode,
					ma.wCName
				HAVING SUM(ertd.wRolling) <> 0 -- 2020-08-13_16:00:00  OP#38639 3.A數包括負轉碼
				UNION ALL --2018-04-11 加QJ線(股東組是OJ)
				SELECT
					ertd.wAgentCodeIn AS wDnAgentCodeIn,
					ertd.wAgentCodeIn,
					ma.wAgentCode,
					ma.wCName,
					-1 AS wSettleLevel,
					SUM(ertd.wRolling) AS wTotalRoll,
					SUM(ertd.wRolling * ISNULL(ccdr.wCommRate, 0)) AS wTotalComm,
					SUM(ertd.wRolling * ISNULL(ccdr.wDrinkRate, 0)) AS wTotalDrink
				FROM dbo.eRollTranDtl AS ertd
				INNER JOIN dbo.eRollTran AS ert ON ert.wTranNo = ertd.wTranNo
				INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = ertd.wAgentCodeIn
				LEFT JOIN #sCommDrinkRate AS ccdr ON ccdr.wCageCodeIn = ertd.wCageCodeIn
					AND ccdr.wCompNo = ertd.wCompNo
					AND ccdr.wCurrCode = ertd.wCurrCode
					AND ccdr.wChipCode = ert.wChipCode
					AND ccdr.wPlayType = ert.wPlayType
				LEFT JOIN dbo.mCompany AS mc ON mc.wCompNo = ertd.wCompNo
				WHERE ma.wShareGrp = 'OJ'
					AND ISNULL(ert.wShowType,'') in ('','BX','E') --2020-04-30_14:56:22 原本的V線只拿A數， B數另外取， 
					AND ertd.wYear + ertd.wMonth = @pDatePeroid
					AND (	  @pCompNo = 0
						  OR @pCompNo = ertd.wCompNo
					   )
					AND mc.wLocation NOT IN ('australia', 'australia_hkd', 'korea')
				GROUP BY ertd.wAgentCodeIn,
					ma.wAgentCode,
					ma.wCName
				HAVING SUM(ertd.wRolling) <> 0  -- 2020-08-13_16:00:00  OP#38639 3.A數包括負轉碼
				UNION ALL
				SELECT
					ertd.wAgentCodeIn AS wDnAgentCodeIn,
					ertd.wAgentCodeIn,
					ma.wAgentCode,
					ma.wCName,
					-1 AS wSettleLevel,
					SUM(ertd.wRolling) AS wTotalRoll,
					SUM(ertd.wRolling * ISNULL(ccdr.wCommRate, 0)) AS wTotalComm,
					SUM(ertd.wRolling * ISNULL(ccdr.wDrinkRate, 0)) AS wTotalDrink
				FROM dbo.eRollTranDtl AS ertd
				INNER JOIN dbo.eRollTran AS ert ON ert.wTranNo = ertd.wTranNo
				INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = ertd.wAgentCodeIn
				LEFT JOIN #sCommDrinkRate AS ccdr ON ccdr.wCageCodeIn = ertd.wCageCodeIn
					AND ccdr.wCompNo = ertd.wCompNo
					AND ccdr.wCurrCode = 'HKD'
					AND ccdr.wChipCode = 'HKD'
					AND ccdr.wPlayType = ert.wPlayType
				LEFT JOIN dbo.mCompany AS mc ON mc.wCompNo = ertd.wCompNo
				WHERE ma.wShareGrp = 'OJ'
					AND ISNULL(ert.wShowType,'') in ('','BX','E') --2020-04-30_14:56:22 原本的V線只拿A數， B數另外取 
					AND ertd.wYear + ertd.wMonth = @pDatePeroid
					AND (	 
							@pCompNo = 0
							OR @pCompNo = ertd.wCompNo
					)
					AND mc.wLocation IN ('australia', 'australia_hkd', 'korea')
				GROUP BY ertd.wAgentCodeIn,
					ma.wAgentCode,
					ma.wCName
				HAVING SUM(ertd.wRolling) <> 0 -- 2020-08-13_16:00:00  OP#38639 3.A數包括負轉碼

			--End2018-04-11 加QJ線
			) AS tmp
			--WHERE ISNULL(@pOnlyGreaterThanMaxComm,'N') = 'N' OR 
			GROUP BY tmp.wDnAgentCodeIn,
				tmp.wAgentCodeIn,
				tmp.wAgentCode,
				tmp.wCName,
				tmp.wSettleLevel 
			HAVING  ISNULL(@pOnlyGreaterThanMaxComm,'N') = 'N' OR (SUM(tmp.wTotalComm) + SUM(tmp.wTotalDrink)) / SUM(tmp.wTotalRoll) > (1.25 / 100);

	END
	   
	  
	BEGIN
		--現金客即出
				INSERT INTO #sCheckoutSettle (	  
				wDnAgentCodeIn, wAgentCodeIn, wAgentCode,wCName,
				wSettleLevel, wTotalRoll, wTotalComm, wTotalDrink, wWinLoss, wDataType, wBPlayRefNo, wCommRate
			)
			SELECT
			   tmp.wDnAgentCodeIn,
			   tmp.wAgentCodeIn,
			   tmp.wAgentCode,
			   tmp.wCName,
			   tmp.wSettleLevel,
			   SUM(tmp.wTotalRoll),
			   IIF((SUM(tmp.wTotalComm) + SUM(tmp.wTotalDrink)) / SUM(tmp.wTotalRoll) > (1.25 / 100), (1.25 / 100) * SUM(tmp.wTotalRoll) - SUM(tmp.wTotalDrink), SUM(tmp.wTotalComm)),  --if > 1.25, set comm + drink / roll = 1.25
			   SUM(tmp.wTotalDrink),
			   0 AS wWinLoss,
			   'A' AS wDataType,
			   '' AS wBPlayRefNo,
			    0.0 AS wCommRate  --界面再計算
			FROM(   
				SELECT
					ertd.wAgentCodeIn AS wDnAgentCodeIn,
					ertd.wAgentCodeIn,
					ma.wAgentCode,
					ma.wCName,
					-1 AS wSettleLevel,
					SUM(ertd.wRolling) AS wTotalRoll,
					SUM(ertd.wRolling * ISNULL(ccdr.wCommRate, 0)) AS wTotalComm,
					SUM(ertd.wRolling * ISNULL(ccdr.wDrinkRate, 0)) AS wTotalDrink
				FROM dbo.eRollTranDtl AS ertd
				INNER JOIN dbo.eRollTran AS ert ON ert.wTranNo = ertd.wTranNo
				INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = ertd.wAgentCodeIn
				LEFT JOIN #sCommDrinkRate AS ccdr ON ccdr.wCageCodeIn = ertd.wCageCodeIn
					AND ccdr.wCompNo = ertd.wCompNo
					AND ccdr.wCurrCode = ertd.wCurrCode
					AND ccdr.wChipCode = ert.wChipCode
					AND ccdr.wPlayType = ert.wPlayType
				LEFT JOIN dbo.mCompany AS mc ON mc.wCompNo = ertd.wCompNo
				WHERE ert.wIsCheckOutSettle ='Y'
					AND ertd.wYear + ertd.wMonth = @pDatePeroid
					AND (  
						   @pCompNo = 0
						   OR @pCompNo = ertd.wCompNo
					   )
					AND mc.wLocation NOT IN ('australia', 'australia_hkd', 'korea')

				GROUP BY ertd.wAgentCodeIn,
					ma.wAgentCode,
					ma.wCName
				HAVING SUM(ertd.wRolling) <> 0  -- 2020-08-13_16:00:00  OP#38639 3.A數包括負轉碼
				UNION ALL
				SELECT
					ertd.wAgentCodeIn AS wDnAgentCodeIn,
					ertd.wAgentCodeIn,
					ma.wAgentCode,
					ma.wCName,
					-1 AS wSettleLevel,
					SUM(ertd.wRolling) AS wTotalRoll,
					SUM(ertd.wRolling * ISNULL(ccdr.wCommRate, 0)) AS wTotalComm,
					SUM(ertd.wRolling * ISNULL(ccdr.wDrinkRate, 0)) AS wTotalDrink
				FROM dbo.eRollTranDtl AS ertd
				INNER JOIN dbo.eRollTran AS ert ON ert.wTranNo = ertd.wTranNo
				INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = ertd.wAgentCodeIn
				LEFT JOIN #sCommDrinkRate AS ccdr ON ccdr.wCageCodeIn = ertd.wCageCodeIn
					AND ccdr.wCompNo = ertd.wCompNo
					AND ccdr.wCurrCode = 'HKD'
					AND ccdr.wChipCode = 'HKD'
					AND ccdr.wPlayType = ert.wPlayType
				LEFT JOIN dbo.mCompany AS mc ON mc.wCompNo = ertd.wCompNo
				WHERE ert.wIsCheckOutSettle ='Y'
					AND ertd.wYear + ertd.wMonth = @pDatePeroid
					AND (	  @pCompNo = 0
						  OR @pCompNo = ertd.wCompNo
					   )
					AND mc.wLocation IN ('australia', 'australia_hkd', 'korea')
				GROUP BY ertd.wAgentCodeIn,
					ma.wAgentCode,
					ma.wCName
				HAVING SUM(ertd.wRolling) <> 0 -- 2020-08-13_16:00:00  OP#38639 3.A數包括負轉碼
			
			--End2018-04-11 加QJ線
			) AS tmp
			--WHERE ISNULL(@pOnlyGreaterThanMaxComm,'N') = 'N' OR 
			GROUP BY tmp.wDnAgentCodeIn,
				tmp.wAgentCodeIn,
				tmp.wAgentCode,
				tmp.wCName,
				tmp.wSettleLevel 
			HAVING  ISNULL(@pOnlyGreaterThanMaxComm,'N') = 'N' OR (SUM(tmp.wTotalComm) + SUM(tmp.wTotalDrink)) / SUM(tmp.wTotalRoll) > (1.25 / 100);

	END

	BEGIN

		--Program Rolling 
				INSERT INTO #sProgramRolling (	  
				wDnAgentCodeIn, wAgentCodeIn, wAgentCode,wCName,
				wSettleLevel, wTotalRoll, wTotalComm, wTotalDrink, wWinLoss, wDataType, wBPlayRefNo, wCommRate
			)
			SELECT
			   tmp.wDnAgentCodeIn,
			   tmp.wAgentCodeIn,
			   tmp.wAgentCode,
			   tmp.wCName,
			   tmp.wSettleLevel,
			   SUM(tmp.wTotalRoll),
			   IIF((SUM(tmp.wTotalComm) + SUM(tmp.wTotalDrink)) / SUM(tmp.wTotalRoll) > (1.25 / 100), (1.25 / 100) * SUM(tmp.wTotalRoll) - SUM(tmp.wTotalDrink), SUM(tmp.wTotalComm)),  --if > 1.25, set comm + drink / roll = 1.25
			   SUM(tmp.wTotalDrink),
			   0 AS wWinLoss,
			   'A' AS wDataType,
			   '' AS wBPlayRefNo,
			    0.0 AS wCommRate  --界面再計算
			FROM(   
				SELECT
					ertd.wAgentCodeIn AS wDnAgentCodeIn,
					ertd.wAgentCodeIn,
					ma.wAgentCode,
					ma.wCName,
					-1 AS wSettleLevel,
					SUM(ertd.wRolling) AS wTotalRoll,
					SUM(ertd.wRolling * ISNULL(ccdr.wCommRate, 0)) AS wTotalComm,
					SUM(ertd.wRolling * ISNULL(ccdr.wDrinkRate, 0)) AS wTotalDrink
				FROM dbo.eRollTranDtl AS ertd
				INNER JOIN dbo.eRollTran AS ert ON ert.wTranNo = ertd.wTranNo
				INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = ertd.wAgentCodeIn
				LEFT JOIN #sCommDrinkRate AS ccdr ON ccdr.wCageCodeIn = ertd.wCageCodeIn
					AND ccdr.wCompNo = ertd.wCompNo
					AND ccdr.wCurrCode = ertd.wCurrCode
					AND ccdr.wChipCode = ert.wChipCode
					AND ccdr.wPlayType = ert.wPlayType
				LEFT JOIN dbo.mCompany AS mc ON mc.wCompNo = ertd.wCompNo
				WHERE ISNULL(ert.wProgramCentreRID,0)<>0
					AND ertd.wYear + ertd.wMonth = @pDatePeroid
					AND (  
						   @pCompNo = 0
						   OR @pCompNo = ertd.wCompNo
					   )
					AND mc.wLocation NOT IN ('australia', 'australia_hkd', 'korea')

				GROUP BY ertd.wAgentCodeIn,
					ma.wAgentCode,
					ma.wCName
				HAVING SUM(ertd.wRolling) <> 0  -- 2020-08-13_16:00:00  OP#38639 3.A數包括負轉碼
				UNION ALL
				SELECT
					ertd.wAgentCodeIn AS wDnAgentCodeIn,
					ertd.wAgentCodeIn,
					ma.wAgentCode,
					ma.wCName,
					-1 AS wSettleLevel,
					SUM(ertd.wRolling) AS wTotalRoll,
					SUM(ertd.wRolling * ISNULL(ccdr.wCommRate, 0)) AS wTotalComm,
					SUM(ertd.wRolling * ISNULL(ccdr.wDrinkRate, 0)) AS wTotalDrink
				FROM dbo.eRollTranDtl AS ertd
				INNER JOIN dbo.eRollTran AS ert ON ert.wTranNo = ertd.wTranNo
				INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = ertd.wAgentCodeIn
				LEFT JOIN #sCommDrinkRate AS ccdr ON ccdr.wCageCodeIn = ertd.wCageCodeIn
					AND ccdr.wCompNo = ertd.wCompNo
					AND ccdr.wCurrCode = 'HKD'
					AND ccdr.wChipCode = 'HKD'
					AND ccdr.wPlayType = ert.wPlayType
				LEFT JOIN dbo.mCompany AS mc ON mc.wCompNo = ertd.wCompNo
				WHERE ISNULL(ert.wProgramCentreRID,0)<>0
					AND ertd.wYear + ertd.wMonth = @pDatePeroid
					AND (	  @pCompNo = 0
						  OR @pCompNo = ertd.wCompNo
					   )
					AND mc.wLocation IN ('australia', 'australia_hkd', 'korea')
				GROUP BY ertd.wAgentCodeIn,
					ma.wAgentCode,
					ma.wCName
				HAVING SUM(ertd.wRolling) <> 0 -- 2020-08-13_16:00:00  OP#38639 3.A數包括負轉碼
				
			--End2018-04-11 加QJ線
			) AS tmp
			--WHERE ISNULL(@pOnlyGreaterThanMaxComm,'N') = 'N' OR 
			GROUP BY tmp.wDnAgentCodeIn,
				tmp.wAgentCodeIn,
				tmp.wAgentCode,
				tmp.wCName,
				tmp.wSettleLevel 
			HAVING  ISNULL(@pOnlyGreaterThanMaxComm,'N') = 'N' OR (SUM(tmp.wTotalComm) + SUM(tmp.wTotalDrink)) / SUM(tmp.wTotalRoll) > (1.25 / 100);

	END

	--B數 & V & Q線的B數  --#sBPlayComm
	/*
	    2020-04-30_14:56:22 OP#31884 
		B數， 從dbo.eBPlayTranSettle取(wRatio爲佔成比例, wDrinkRate爲食津)
	    因爲原本從兩個不同的地方取， 但現時統一一個地方取， 所以不用分開
	*/
	BEGIN
		PRINT('--')
			;With cteAllBPlayTran AS (
			  SELECT RowID, wStartDate, wEndDate, wCurDateTime, wRefNo, wLastSeqNo, wAgentCodeIn, wCompNo, wStatus, wPeriodCodeIn FROM dbo.eBPlayTran AS ebpt --因為
			  UNION ALL
			  SELECT RowID, wStartDate, wEndDate, wCurDateTime, wRefNo, wLastSeqNo, wAgentCodeIn, wCompNo, wStatus, wPeriodCodeIn FROM arch.vwBPlayTran AS vbpt
			 )	
			, cteAllBPlayTranDtl AS (
				 SELECT wExternalAgentCodeName, wCapitalCurrCode,wCapitalFxRate, wCapitalFxRateDiv, wCustFxRate, wCustFxRateDiv, 
				 wTableCheckOutAmt, wCommRate, wExpense, wCashOut , wCapitalType, wGameSite, wCapital, wBPlayTranRID, wSeqNo,
				 wStatusPlace, wStatusBPlay, wRolling, wWinLoss FROM dbo.eBPlayTranDtl AS ebptd
				 UNION ALL
				 SELECT wExternalAgentCodeName, wCapitalCurrCode,wCapitalFxRate, wCapitalFxRateDiv, wCustFxRate, wCustFxRateDiv, 
				 wTableCheckOutAmt, wCommRate, wExpense, wCashOut , wCapitalType, wGameSite, wCapital, wBPlayTranRID, wSeqNo,
				 wStatusPlace, wStatusBPlay, wRolling, wWinLoss FROM arch.vwBPlayTranDtl AS vbptd
			 )	
			, cteBPlay as (
				Select p.RowID as wBPlayTranRID,p.wAgentCodeIn, p.wRefNo AS wRefBPlayNo --,(sp.wYear + sp.wMonth) AS wYearMonth
					From cteAllBPlayTran p
						LEFT JOIN #sSpecialBPlayRefNo sbprn ON sbprn.wBPlayRefNo = p.wRefNo
						--Left Join cteAllBPlayTranDtl pd on pd.wBPlayTranRID= p.RowID And pd.wSeqNo = 1				-- first Tran
						--Left Join cteAllBPlayTranDtl pde on pde.wBPlayTranRID = p.RowID And pde.wSeqNo = p.wLastSeqNo	-- Last Tran
						--LEFT JOIN (Select * from dbo.vwOperateGameSite) l ON pd.wGameSite = CAST(l.wCode AS INT)
						LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = p.wAgentCodeIn
						LEFT JOIN [dbo].[mSettlePeriod] sp ON sp.[wPeriodCodeIn] = p. wPeriodCodeIn
						LEFT JOIN dbo.mCompany c ON p.wCompNo = c.wCompNo
						LEFT JOIN #sOuterCompanyLineGrp slg ON slg.wCageCodeIn = p.wPeriodCodeIn --是否外線公司 ，用于判斷是否是外線 2020-04-30_14:56:22 
						LEFT JOIN (SELECT wLineGrp FROM #sOuterCompanyLineGrp GROUP BY wLineGrp) slgAg ON slgAg.wLineGrp = ma.wLineGrp OR slgAg.wLineGrp = ma.wViewGrp--是否外線Agent ，用于判斷是否是外線 2020-04-30_14:56:22 
					WHERE --(sp.wYear + sp.wMonth) = @pDatePeroid 
					-- AND 
					 (--ma.wLineGrp = 'V' OR ma.wShareGrp = 'OJ' OR   2020-08-12_15:13:02  OP#38639 1.列印 凱旋門2 2020年3月報表時有三條新濠鋒的B數顯示在報表內 少了條XX6的凱旋門B數
					  (p.wCompNo = @pCompNo AND @pCompNo <> 0) OR (@pCompNo = 0 AND c.wLocation = 'macau')) --V & QJ線包括所有公司  
					 /*						
						2020-04-30_14:56:22 下面這些是外線, 
						如果系這一條線， 在這一個場，會有Counter，在這個Counter做的任何數， 都不關太陽城事，
						但如果一個V線的Account去了凱旋門， 他的B數，是要計入太陽城的
						*/
					 AND  (ma.wLineGrp = 'V' OR ma.wShareGrp = 'OJ' OR  --B數 & V & Q線的B數 
							(@pLineGrp = '' AND (slg.wCageCodeIn IS NULL OR slgAg.wLineGrp IS NULL)  OR --太陽城的， 除外線
							(@pLineGrp <> '' AND slg.wCageCodeIn IS NOT NULL AND  slgAg.wLineGrp IS NOT NULL)) --外線的
							)

					   --(@pAgentCodeIn = '' OR @pAgentCodeIn = p.wAgentCodeIn)			
						--And ((@pShowType = 'O' And p.wStatus In ('1', '2', '3') And p.wStartDate BETWEEN @pFDate AND @pTDate ) Or  -- O - 未結算, S
						--	 (@pShowType = 'S' And p.wStatus = '4' And p.wEndDate BETWEEN @pFDate AND @pTDate))
						--AND (@pLineGrp = ''  OR @pLineGrp IN (ma.wLineGrp,ma.wViewGrp)) --2017-05-22 R#30577 加上wLineGrp處理
						And p.wStatus = '4'  -- 已結算
						AND sbprn.wBPlayRefNo IS NULL --不包括好E投B數和E城B數
			),
			--INSERT INTO #BPlayList
			cteTempBPlayList AS(
			SELECT t.wBPlayTranRID,t.wRefBPlayNo, t.wAgentCodeIn,SUM(td.wRolling) AS wRolling, SUM(td.wWinLoss) AS wWinLoss--,wYearMonth
			FROM cteBPlay t
			LEFT JOIN cteAllBPlayTranDtl td on td.wBPlayTranRID  = t.wBPlayTranRID
			Where 
				( --(@pShowType = 'O' And Not ((td.wStatusBPlay  ='4' And td.wStatusPlace ='2') Or td.wStatusBPlay ='9')) Or  -- 未結算
					(td.wStatusBPlay = '11'))  -- 已結算
			GROUP BY  t.wBPlayTranRID,t.wRefBPlayNo, t.wAgentCodeIn--,wYearMonth
			)
		--;WITH
		,
		cteAllBPlayTranSettle AS (
			SELECT wRatio,  wType, wParticipantName, wCommissionDiffHKD, wCapitalCommission, wRealWinLossHKD, wRealWinLossDiffHKD, wExchangeDiffHKD, 
			wCommRate, wCapitalCashOut, wCapitalTips, wDrinkRate, wCustDrink, wSettleCashOut, wSettleCurrCode, wFxRate, wCapitalRealWinLoss, wSettleRealWinLoss, 
			wSettleCommission, wBPlayAgentCodeIn, wSettleInstantTranNo, wRollTranYearMth, wBPlayTranRID, wRefNo FROM dbo.eBPlayTranSettle AS ebpts
			UNION ALL
			SELECT wRatio, wType, wParticipantName, wCommissionDiffHKD, wCapitalCommission, wRealWinLossHKD, wRealWinLossDiffHKD, wExchangeDiffHKD, 
			wCommRate, wCapitalCashOut, wCapitalTips, wDrinkRate, wCustDrink, wSettleCashOut, wSettleCurrCode, wFxRate, wCapitalRealWinLoss, wSettleRealWinLoss, 
			wSettleCommission, wBPlayAgentCodeIn, wSettleInstantTranNo, wRollTranYearMth, wBPlayTranRID, wRefNo FROM arch.vwBPlayTranSettle AS vbpts
		)
		INSERT INTO #sBPlayComm
		SELECT  ROW_NUMBER() OVER(ORDER BY wRefBPlayNo) AS RowNo ,tmp.wBPlayTranRID, tmp.wRefBPlayNo , tmp.wAgentCodeIn AS wDnAgentCodeIn ,tsc.wBPlayAgentCodeIn AS wAgentCodeIn,ISNULL(a2.wAgentCode,tsc.wParticipantName) AS wAgentCode, ISNULL(a2.wCName,tsc.wParticipantName) AS wCName, -1 AS wSettleLevel, 
				tsc.wType, tmp.wRolling AS wTotalRoll, tmp.wWinLoss , 
				tmp.wWinLoss * tsc.wFxRate * tsc.wRatio/100 AS wTotalComm, --2020-04-30_14:56:22 佔成取 eBPlayTranSettle.wRatio
				tsc.wRatio/100  AS wCommRate,--2020-04-30_14:56:22 佔成取 eBPlayTranSettle.wRatio
				0 AS wTotalDrink
		FROM cteTempBPlayList tmp
		Left Join cteAllBPlayTranSettle tsc ON tsc.wBPlayTranRID  = tmp.wBPlayTranRID AND tsc.wType In ('COMP','OVERSEA')
		--2020-05-06_17:59:28  OP#31884 B數去掉 wType = 'MTHCOMM'的Filter
		--LEFT JOIN cteAllBPlayTranSettle tsce ON tsce.wBPlayTranRID = tmp.wBPlayTranRID AND tsce.wType = 'MTHCOMM' and tsce.wBPlayAgentCodeIn = tmp.wAgentCodeIn --原AGENT
		INNER JOIN dbo.mAgent a1 ON a1.wAgentCodeIn = tmp.wAgentCodeIn
		LEFT JOIN dbo.mAgent a2 ON a2.wAgentCodeIn = tsc.wBPlayAgentCodeIn
		WHERE --tsc.wCapitalCommission > 0 AND tsce.wBPlayAgentCodeIn <> tsc.wBPlayAgentCodeIn  
			--tmp.wWinLoss <> 0 AND  OP#38639 1.列印 凱旋門2  少了條XX6的凱旋門B數(即上下數爲0也顯示)
			(tsc.wRatio > 0 OR tsc.wBPlayAgentCodeIn = tmp.wAgentCodeIn)
			AND (tsc.wRollTranYearMth = @pDatePeroid OR ISNULL(@pDatePeroid, '') = '') 
			AND  a1.wAgentCodeIn IS NOT NULL AND (a1.wStatus='A' OR @pIncludeInactiveAccount='Y')
	END

   
	IF @pCompNo!=0 BEGIN  
		;WITH cteAllSettleTranDtl AS (
			SELECT wDnAgentCodeIn, wAgentCodeIn, wSettleLevel, wCurrCode, wC_RollOrg, wMI_RollOrg, wCI_RollOrg, wI_RollOrg, wS_RollOrg,
			wC_Roll, wMI_Roll, wCI_Roll, wI_Roll, wS_Roll, wC_CommOrg, wMI_CommOrg, wI_CommOrg, wS_CommOrg, wC_Comm, wMI_Comm, wCI_CommOrg,
			wCI_Comm, wI_Comm, wS_Comm, wC_DrinkOrg, wMI_DrinkOrg, wCI_DrinkOrg, wI_DrinkOrg, wS_DrinkOrg, wC_Drink, wMI_Drink, wCI_Drink,
			wI_Drink,wS_Drink, wSettleCompNo, wYearMth, wTranType, wSettleLineGrp, wChipCode, wIsRewards
			FROM dbo.eSettleTranDtl AS estd WITH (nolock)
			UNION ALL
			SELECT wDnAgentCodeIn, wAgentCodeIn, wSettleLevel, wCurrCode, wC_RollOrg, wMI_RollOrg, wCI_RollOrg, wI_RollOrg, wS_RollOrg,
			wC_Roll, wMI_Roll, wCI_Roll, wI_Roll, wS_Roll, wC_CommOrg, wMI_CommOrg, wI_CommOrg, wS_CommOrg, wC_Comm, wMI_Comm, wCI_CommOrg,
			wCI_Comm, wI_Comm, wS_Comm, wC_DrinkOrg, wMI_DrinkOrg, wCI_DrinkOrg, wI_DrinkOrg, wS_DrinkOrg, wC_Drink, wMI_Drink, wCI_Drink,
			wI_Drink,wS_Drink, wSettleCompNo, wYearMth, wTranType, wSettleLineGrp, wChipCode, wIsRewards
			FROM arch.vwSettleTranDtl AS vstd WITH (nolock) WHERE @sUseArchSettleTran = 'Y'
		)
		SELECT * FROM (
		 SELECT 
			wDnAgentCodeIn, 
			esd.wAgentCodeIn,
			ma.wAgentCode,
			ma.wCName,
			ISNULL(CASE WHEN 
						wSettleLevel=0 
					THEN 
						-1 
					ELSE 
						wSettleLevel 
					END,0) AS wSettleLevel ,
			-- 澳門區人仔, 港幣當 1:1
			SUM(CASE WHEN ISNULL(c.wLocation, 'macau') = 'macau' AND esd.wCurrCode = 'CNY' THEN 
	    		wC_RollOrg + ISNULL(wMI_RollOrg, 0) + wCI_RollOrg + wI_RollOrg + wS_RollOrg ELSE 
				wC_Roll + ISNULL(wMI_Roll, 0) + wCI_Roll + wI_Roll + wS_Roll
			END) AS wTotalRoll,
			--SUM(CASE WHEN ISNULL(c.wLocation, 'macau') = 'macau' AND esd.wCurrCode = 'CNY' THEN 
		 --   	wC_CommOrg + ISNULL(wMI_CommOrg, 0) + wCI_CommOrg + wI_CommOrg + wS_CommOrg ELSE 
		 --       wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm
		 --   END) AS wTotalComm,
			SUM(CASE WHEN ISNULL(c.wLocation, 'macau') = 'macau' AND esd.wCurrCode = 'CNY' THEN
					(CASE WHEN IIF(wC_RollOrg + ISNULL(wMI_RollOrg, 0) + wCI_RollOrg + wI_RollOrg + wS_RollOrg = 0,0,
					(wC_CommOrg + ISNULL(wMI_CommOrg, 0) + wCI_CommOrg + wI_CommOrg + wS_CommOrg + ROUND(wC_DrinkOrg + ISNULL(wMI_DrinkOrg, 0) + wCI_DrinkOrg + wI_DrinkOrg + wS_DrinkOrg,0)) 
					/ (wC_RollOrg + ISNULL(wMI_RollOrg, 0) + wCI_RollOrg + wI_RollOrg + wS_RollOrg)) > (1.25 / 100)
					THEN ((1.25 / 100) * (wC_RollOrg + ISNULL(wMI_RollOrg, 0) + wCI_RollOrg + wI_RollOrg + wS_RollOrg)) - ROUND(wC_DrinkOrg + ISNULL(wMI_DrinkOrg, 0) + wCI_DrinkOrg + wI_DrinkOrg + wS_DrinkOrg,0)
					ELSE wC_CommOrg + ISNULL(wMI_CommOrg, 0) + wCI_CommOrg + wI_CommOrg + wS_CommOrg END)
				ELSE
					(CASE WHEN IIF(wC_Roll + ISNULL(wMI_Roll, 0) + wCI_Roll + wI_Roll + wS_Roll = 0,0,
					(wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm + wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink) 
					/ (wC_Roll + ISNULL(wMI_Roll, 0) + wCI_Roll + wI_Roll + wS_Roll)) > (1.25 / 100) 
					THEN ((1.25 / 100) * (wC_Roll + ISNULL(wMI_Roll, 0) + wCI_Roll + wI_Roll + wS_Roll)) - (wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink)
					ELSE wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm END)
			END) AS wTotalComm,
			SUM(CASE WHEN ISNULL(c.wLocation, 'macau') = 'macau' AND esd.wCurrCode = 'CNY' THEN 
	    		ROUND(wC_DrinkOrg + ISNULL(wMI_DrinkOrg, 0) + wCI_DrinkOrg + wI_DrinkOrg + wS_DrinkOrg,0) ELSE 
				wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink
			END) AS wTotalDrink
			-- (wC_Roll + wCI_Roll + wI_Roll + wS_Roll) as wTotalRoll
			-- SUM(wC_Comm+wCI_Comm+wI_Comm+wS_Comm) as wTotalComm,
			-- SUM(wC_Drink+wCI_Drink+wI_Drink+wS_Drink) as wTotalDrink 
			 , wWinLoss = 0.0 ,'A' AS wDataType, '' AS wBPlayRefNo,
			 0.0 AS wCommRate  --界面再計算
			FROM 
				cteAllSettleTranDtl AS esd 
			LEFT JOIN 
				mAgent AS ma ON esd.wAgentCodeIn=ma.wAgentCodeIn
			LEFT JOIN
	    		mCompany c ON esd.wSettleCompNo = c.wCompNo
			WHERE  
					wYearMth=@pDatePeroid
				AND 
					wSettleCompNo=@pCompNo 
				AND 
					wTranType='D' 
				AND	 esd.wIsRewards = 'N' --2019-11-05_15:33:59 eSettleTranDtl Filter wIsRewards = 'N'(Fix 轉碼有重複)  
				AND 
					((wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm + 
					 wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink != 0 AND esd.wDnAgentCodeIn <> esd.wAgentCodeIn) OR esd.wDnAgentCodeIn = esd.wAgentCodeIn)
				AND (ISNULL(@pLineGrp,'') = '' OR esd.wSettleLineGrp = @pLineGrp)  --20170504  R#30577 加上wLineGrp處理
				AND 
					esd.wChipCode <> ''
				AND 
					ma.wAgentCodeIn IS NOT NULL and (ma.wStatus='A' OR @pIncludeInactiveAccount='Y')
				AND (ISNULL(@pOnlyGreaterThanMaxComm,'N') = 'N' OR  (CASE WHEN ISNULL(c.wLocation, 'macau') = 'macau' AND esd.wCurrCode = 'CNY' THEN
					(IIF(wC_RollOrg + ISNULL(wMI_RollOrg, 0) + wCI_RollOrg + wI_RollOrg + wS_RollOrg = 0,0,
					(wC_CommOrg + ISNULL(wMI_CommOrg, 0) + wCI_CommOrg + wI_CommOrg + wS_CommOrg + ROUND(wC_DrinkOrg + ISNULL(wMI_DrinkOrg, 0) + wCI_DrinkOrg + wI_DrinkOrg + wS_DrinkOrg,0)) 
					/ (wC_RollOrg + ISNULL(wMI_RollOrg, 0) + wCI_RollOrg + wI_RollOrg + wS_RollOrg)))
				ELSE
					(IIF(wC_Roll + ISNULL(wMI_Roll, 0) + wCI_Roll + wI_Roll + wS_Roll = 0,0,
						(wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm + wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink) 
						/ (wC_Roll + ISNULL(wMI_Roll, 0) + wCI_Roll + wI_Roll + wS_Roll)))
				END) > (1.25 / 100))
			GROUP BY
				wDnAgentCodeIn, 
				esd.wAgentCodeIn,
				ma.wAgentCode,
				ma.wCName,
				wSettleLevel
			HAVING  
			--((SUM(wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm + 
			--	wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink) != 0 AND esd.wDnAgentCodeIn <> esd.wAgentCodeIn) OR esd.wDnAgentCodeIn = esd.wAgentCodeIn)
			SUM(wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm + 
				wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink) != 0
			UNION
			SELECT * FROM #sComm AS sc
			UNION 
			SELECT * FROM #sProgramRolling spr
			UNION
			SELECT * FROM #sCheckoutSettle scos
			UNION 
			SELECT  bc.wDnAgentCodeIn,bc.wAgentCodeIn,bc.wAgentCode,bc.wCName, IIF(bc.wDnAgentCodeIn = bc.wAgentCodeIn, 1, 2) AS wSettleLevel,	
					SUM(bc.wTotalRoll) AS wTotalRoll, wTotalComm = SUM(-bc.wWinLoss * bc.wCommRate / 100),   --2020-08-13_16:00:00  OP#38639 5.B數的收入為負數時，佣金和總數變正數，收入為正數時，佣金和總數變負數
					SUM(bc.wTotalDrink) AS wTotalDrink, SUM(bc.wWinLoss) AS wWinLoss,'B' AS wDataType, bc.wRefBPlayNo AS wBPlayRefNo, bc.wCommRate
			FROM #sBPlayComm bc
			GROUP BY bc.wDnAgentCodeIn,bc.wAgentCodeIn,bc.wAgentCode,bc.wCName, bc.wCommRate,bc.wRefBPlayNo
			--INNER JOIN cteBPlayCommRate bcr ON bc.RowNo = bcr.RowNo
			--LEFT JOIN (SELECT wRefBPlayNo FROM #sBPlayComm GROUP BY wRefBPlayNo HAVING SUM(wCommRate) > 1.25) maxr ON maxr.wRefBPlayNo = bc.wRefBPlayNo
			--WHERE maxr.wRefBPlayNo  IS NOT NULL OR ISNULL(@pOnlyGreaterThanMaxComm,'') = 'N'
			--UNION 
			--SELECT * FROM #sCommBPlay
					) AS rtn
			ORDER BY 
				wDnAgentCodeIn, wDataType,
				wBPlayRefNo, wSettleLevel, IIF(wWinLoss = 0, 0 ,ABS(wTotalComm / wWinLoss)) DESC
	END
	ELSE BEGIN
		;WITH cteAllSettleTranDtl AS (
			SELECT RowID, wDnAgentCodeIn, wAgentCodeIn, wSettleLevel, wC_RollOrg, wMI_RollOrg, wCI_RollOrg, wI_RollOrg, wS_RollOrg,
			wC_Roll, wMI_Roll, wCI_Roll, wI_Roll, wS_Roll, wC_CommOrg, wMI_CommOrg, wI_CommOrg, wS_CommOrg, wC_Comm, wMI_Comm, wCI_CommOrg,
			wCI_Comm, wI_Comm, wS_Comm, wC_DrinkOrg, wMI_DrinkOrg, wCI_DrinkOrg, wI_DrinkOrg, wS_DrinkOrg, wC_Drink, wMI_Drink, wCI_Drink,
			wI_Drink,wS_Drink, wCurrCode, wSettleCompNo, wYearMth, wTranType, wSettleLineGrp, wChipCode, wIsRewards
			FROM dbo.eSettleTranDtl AS estd WITH (nolock)
			UNION ALL
			SELECT RowID, wDnAgentCodeIn, wAgentCodeIn, wSettleLevel, wC_RollOrg, wMI_RollOrg, wCI_RollOrg, wI_RollOrg, wS_RollOrg,
			wC_Roll, wMI_Roll, wCI_Roll, wI_Roll, wS_Roll, wC_CommOrg, wMI_CommOrg, wI_CommOrg, wS_CommOrg, wC_Comm, wMI_Comm, wCI_CommOrg,
			wCI_Comm, wI_Comm, wS_Comm, wC_DrinkOrg, wMI_DrinkOrg, wCI_DrinkOrg, wI_DrinkOrg, wS_DrinkOrg, wC_Drink, wMI_Drink, wCI_Drink,
			wI_Drink,wS_Drink, wCurrCode, wSettleCompNo, wYearMth, wTranType, wSettleLineGrp, wChipCode, wIsRewards
			FROM arch.vwSettleTranDtl AS vstd WITH (nolock) WHERE @sUseArchSettleTran = 'Y'
		), cteTotalSettleTranDtl AS (
			SELECT * 
			FROM cteAllSettleTranDtl
		)  
		SELECT * FROM (
		 SELECT 
			wDnAgentCodeIn, 
			esd.wAgentCodeIn,
			ma.wAgentCode,
			ma.wCName,
			ISNULL(CASE WHEN 
						wSettleLevel=0 
					THEN 
						-1 
					ELSE 
						wSettleLevel 
					END,0) AS wSettleLevel ,
			-- 澳門區人仔, 港幣當 1:1
			SUM(CASE WHEN ISNULL(c.wLocation, 'macau') = 'macau' AND esd.wCurrCode = 'CNY' THEN 
	    		wC_RollOrg + ISNULL(wMI_RollOrg, 0) + wCI_RollOrg + wI_RollOrg + wS_RollOrg ELSE 
				wC_Roll + ISNULL(wMI_Roll, 0) + wCI_Roll + wI_Roll + wS_Roll
			END) AS wTotalRoll,
			--SUM(CASE WHEN ISNULL(c.wLocation, 'macau') = 'macau' AND esd.wCurrCode = 'CNY' THEN 
		 --   	wC_CommOrg + ISNULL(wMI_CommOrg, 0) + wCI_CommOrg + wI_CommOrg + wS_CommOrg ELSE 
		 --       wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm
		 --   END) AS wTotalComm,
			SUM(CASE WHEN ISNULL(c.wLocation, 'macau') = 'macau' AND esd.wCurrCode = 'CNY' THEN
				(CASE WHEN IIF(wC_RollOrg + ISNULL(wMI_RollOrg, 0) + wCI_RollOrg + wI_RollOrg + wS_RollOrg = 0,0,
					(wC_CommOrg + ISNULL(wMI_CommOrg, 0) + wCI_CommOrg + wI_CommOrg + wS_CommOrg + ROUND(wC_DrinkOrg + ISNULL(wMI_DrinkOrg, 0) + wCI_DrinkOrg + wI_DrinkOrg + wS_DrinkOrg,0)) 
					/ (wC_RollOrg + ISNULL(wMI_RollOrg, 0) + wCI_RollOrg + wI_RollOrg + wS_RollOrg)) > (1.25 / 100)
					THEN ((1.25 / 100) * (wC_RollOrg + ISNULL(wMI_RollOrg, 0) + wCI_RollOrg + wI_RollOrg + wS_RollOrg)) - ROUND(wC_DrinkOrg + ISNULL(wMI_DrinkOrg, 0) + wCI_DrinkOrg + wI_DrinkOrg + wS_DrinkOrg,0)
					ELSE wC_CommOrg + ISNULL(wMI_CommOrg, 0) + wCI_CommOrg + wI_CommOrg + wS_CommOrg END)
			ELSE
				(CASE WHEN IIF(wC_Roll + ISNULL(wMI_Roll, 0) + wCI_Roll + wI_Roll + wS_Roll = 0,0,
					(wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm + wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink) 
					/ (wC_Roll + ISNULL(wMI_Roll, 0) + wCI_Roll + wI_Roll + wS_Roll)) > (1.25 / 100) 
					THEN ((1.25 / 100) * (wC_Roll + ISNULL(wMI_Roll, 0) + wCI_Roll + wI_Roll + wS_Roll)) - (wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink)
					ELSE wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm END)
			END) AS wTotalComm,
			SUM(CASE WHEN ISNULL(c.wLocation, 'macau') = 'macau' AND esd.wCurrCode = 'CNY' THEN 
	    		ROUND(wC_DrinkOrg + ISNULL(wMI_DrinkOrg, 0) + wCI_DrinkOrg + wI_DrinkOrg + wS_DrinkOrg,0) ELSE 
				wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink
			END) AS wTotalDrink
			-- (wC_Roll + wCI_Roll + wI_Roll + wS_Roll) as wTotalRoll
			-- SUM(wC_Comm+wCI_Comm+wI_Comm+wS_Comm) as wTotalComm,
			-- SUM(wC_Drink+wCI_Drink+wI_Drink+wS_Drink) as wTotalDrink 
			, wWinLoss = 0.0, 'A' AS wDataType, '' AS wBPlayRefNo,
			 0.0 AS wCommRate  --界面再計算
			FROM 
				cteAllSettleTranDtl AS esd 
			INNER JOIN
	    		mCompany c ON esd.wSettleCompNo = c.wCompNo
			LEFT JOIN 
				mAgent AS ma ON esd.wAgentCodeIn=ma.wAgentCodeIn
			WHERE  
				wYearMth=@pDatePeroid
			AND 
				wTranType='D' 
			AND	 esd.wIsRewards = 'N' --2019-11-05_15:33:59 eSettleTranDtl Filter wIsRewards = 'N'(Fix 轉碼有重複) 
			AND
	    		-- 報表只用於澳門
	    		c.wLocation = 'macau'
			AND (ISNULL(@pLineGrp,'') = '' OR  esd.wSettleLineGrp = @pLineGrp)  --20170504  R#30577 加上wLineGrp處理
			AND
				esd.wChipCode <> ''
			AND 
				ma.wAgentCodeIn IS NOT NULL and (ma.wStatus='A' OR @pIncludeInactiveAccount='Y')
			AND (ISNULL(@pOnlyGreaterThanMaxComm,'N') = 'N' OR  (CASE WHEN ISNULL(c.wLocation, 'macau') = 'macau' AND esd.wCurrCode = 'CNY' THEN
					(IIF(wC_RollOrg + ISNULL(wMI_RollOrg, 0) + wCI_RollOrg + wI_RollOrg + wS_RollOrg = 0,0,
						(wC_CommOrg + ISNULL(wMI_CommOrg, 0) + wCI_CommOrg + wI_CommOrg + wS_CommOrg + ROUND(wC_DrinkOrg + ISNULL(wMI_DrinkOrg, 0) + wCI_DrinkOrg + wI_DrinkOrg + wS_DrinkOrg,0)) 
						/ (wC_RollOrg + ISNULL(wMI_RollOrg, 0) + wCI_RollOrg + wI_RollOrg + wS_RollOrg)))
				ELSE
					(IIF(wC_Roll + ISNULL(wMI_Roll, 0) + wCI_Roll + wI_Roll + wS_Roll = 0,0,
						(wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm + wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink) 
						/ (wC_Roll + ISNULL(wMI_Roll, 0) + wCI_Roll + wI_Roll + wS_Roll)))
				END) > (1.25 / 100))
			GROUP BY
				wDnAgentCodeIn, 
				esd.wAgentCodeIn,
				ma.wAgentCode,
				ma.wCName,
				wSettleLevel 
			HAVING  
			--((SUM(wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm + 
			--	wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink) != 0 AND esd.wDnAgentCodeIn <> esd.wAgentCodeIn) OR esd.wDnAgentCodeIn = esd.wAgentCodeIn)
			SUM(wC_Comm + ISNULL(wMI_Comm, 0) + wCI_Comm + wI_Comm + wS_Comm + 
				wC_Drink + ISNULL(wMI_Drink, 0) + wCI_Drink + wI_Drink + wS_Drink) != 0
			UNION
			SELECT 	sc.wDnAgentCodeIn,
				sc.wAgentCodeIn,
				sc.wAgentCode,
				sc.wCName,
				sc.wSettleLevel,
				sc.wTotalRoll,
				sc.wTotalComm,
				sc.wTotalDrink,
				sc.wWinLoss,
				sc.wDataType,
				sc.wBPlayRefNo,
				sc.wCommRate FROM #sComm sc
			UNION 
			SELECT spr.wDnAgentCodeIn,
				spr.wAgentCodeIn,
				spr.wAgentCode,
				spr.wCName,
				spr.wSettleLevel,
				spr.wTotalRoll,
				spr.wTotalComm,
				spr.wTotalDrink,
				spr.wWinLoss,
				spr.wDataType,
				spr.wBPlayRefNo,
				spr.wCommRate  FROM #sProgramRolling spr
			UNION
			SELECT scos.wDnAgentCodeIn,
				scos.wAgentCodeIn,
				scos.wAgentCode,
				scos.wCName,
				scos.wSettleLevel,
				scos.wTotalRoll,
				scos.wTotalComm,
				scos.wTotalDrink,
				scos.wWinLoss,
				scos.wDataType,
				scos.wBPlayRefNo,
				scos.wCommRate  FROM #sCheckoutSettle scos
			UNION 
			SELECT bc.wDnAgentCodeIn,bc.wAgentCodeIn,bc.wAgentCode,bc.wCName,IIF(bc.wDnAgentCodeIn = bc.wAgentCodeIn, 1, 2) AS wSettleLevel,	
					SUM(bc.wTotalRoll) AS wTotalRoll, wTotalComm = SUM(-bc.wWinLoss * bc.wCommRate / 100),  --2020-08-13_16:00:00  OP#38639 5.B數的收入為負數時，佣金和總數變正數，收入為正數時，佣金和總數變負數
					SUM(bc.wTotalDrink) AS wTotalDrink, SUM(bc.wWinLoss) AS wWinLoss,'B' AS wDataType,bc.wRefBPlayNo AS wBPlayRefNo, bc.wCommRate
			FROM #sBPlayComm bc
			GROUP BY bc.wDnAgentCodeIn,bc.wAgentCodeIn,bc.wAgentCode,bc.wCName, bc.wCommRate,bc.wRefBPlayNo
			--INNER JOIN cteBPlayCommRate bcr ON bc.RowNo = bcr.RowNo
			--LEFT JOIN (SELECT wRefBPlayNo FROM #sBPlayComm GROUP BY wRefBPlayNo HAVING SUM(wCommRate) > 1.25) maxr ON maxr.wRefBPlayNo = bc.wRefBPlayNo
			--WHERE maxr.wRefBPlayNo  IS NOT NULL OR ISNULL(@pOnlyGreaterThanMaxComm,'') = 'N'
			--UNION 
			--SELECT * FROM #sCommBPlay
			) AS rtn
			ORDER BY 
				wDnAgentCodeIn, wDataType,
				wBPlayRefNo,wSettleLevel, IIF(wWinLoss = 0, 0 ,ABS(wTotalComm / wWinLoss)) DESC
	END

END

IF OBJECT_ID('tempdb..#sComm') IS NOT NULL
  DROP TABLE #sComm 
IF OBJECT_ID('tempdb..#sCommDrinkRate') IS NOT NULL
  DROP TABLE #sCommDrinkRate 
IF OBJECT_ID('tempdb..#sSpecialBPlayRefNo') IS NOT NULL
  DROP TABLE #sSpecialBPlayRefNo 
IF OBJECT_ID('tempdb..#sBPlayComm') IS NOT NULL
  DROP TABLE #sBPlayComm
IF OBJECT_ID('tempdb..#sBPayCommDrinkRate') IS NOT NULL
  DROP TABLE #sBPayCommDrinkRate
--IF OBJECT_ID('tempdb..#sCommBPlay') IS NOT NULL
--  DROP TABLE #sCommBPlay
IF OBJECT_ID('tempdb..#sOuterCompanyLineGrp') is not null
  DROP table #sOuterCompanyLineGrp
IF OBJECT_ID('tempdb..#sProgramRolling') is not null
  DROP table #sProgramRolling
IF OBJECT_ID('tempdb..#sCheckoutSettle') is not null
  DROP table #sCheckoutSettle
  
GO
