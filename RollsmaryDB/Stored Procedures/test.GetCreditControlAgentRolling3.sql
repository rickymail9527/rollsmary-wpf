SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[GetCreditControlAgentRolling3]
    (
      --EXEC spq.GetCreditControlAgentRolling '1000031235','201807','Y'
      @pAgentCodeIn VARCHAR(14) ,
      @pYearMth VARCHAR(6) ,
      @pIncludeDownLine CHAR(1)
    )
AS
BEGIN
    SET NOCOUNT ON;
	--dbml
	/*
	SELECT  wOrder		= CAST(1 AS INT),
		wTitle		= CAST('' AS NVARCHAR(50)),
		wCurrCode = CAST('' AS VARCHAR(3)),
        wRolling			= CAST(0 AS NUMERIC(18, 4)),
		wTotBasicRateAmount  = CAST(0 AS NUMERIC(18, 4)),
		wTotIOURateDiffAmount = CAST(0 AS NUMERIC(18, 4));

	RETURN;
	--*/
	CREATE TABLE #sRateList
	(
		wCompNo INT,
		wCageCodeIn VARCHAR(14), 
    	wRollTypeCode VARCHAR(10) ,
		wPlayType VARCHAR(10) ,
		wChipCode VARCHAR(10) ,
		wCurrCode VARCHAR(3) ,
		wAgentCodeIn VARCHAR(14) ,
		wLvlAgentCodeIn VARCHAR(14) ,
		wCommRate NUMERIC(18,6) DEFAULT 0,
		wDiffRate NUMERIC(18,6) DEFAULT 0,
		wDrinkRate NUMERIC(18,6) DEFAULT 0,
		wIsRewards VARCHAR(1)
	);

	CREATE TABLE #sAgentLevelList(
		wAgentCodeIn VARCHAR(14)
	)

	DECLARE @sYear VARCHAR(4)
	DECLARE @sMonth NVARCHAR(2);

	DECLARE @sTotIOURateDiffAmount NUMERIC(18,4) = 0, --2018-08-29  OP#21412  UI上要加上佣差金額 (1.只有8月31 第1更 之後開的marker 單才需要算.2.如果Marker 單過期了 佣差直接show 0 就可以了)
	@sShiftStartDateTime DATETIME2(7),--8月31 第1更 開始時間
	@sBase INT = 10000,
	@sIsDisableCheckStartDate VARCHAR(1), --  dbo.mSysTable 'IS_DISABLE_IOURATEDIFF_CHECK_START_DATE' 為了方便UAT, 加上此設置, Y:取消Check日期 N或沒有值: Check
	@sCutOffDate DATETIME --用于計算Marker 單是否過期

	SELECT @sYear = LEFT(@pYearMth, 4)
	SELECT @sMonth = RIGHT(@pYearMth, 2)

	--2018-08-29  OP#21412  UI上要加上佣差金額
	SET @sCutOffDate = CONVERT(date, GETDATE());
	SELECT @sIsDisableCheckStartDate = wValue FROM dbo.mSysTable WHERE wItemCode = 'IS_DISABLE_IOURATEDIFF_CHECK_START_DATE'; --為了方便UAT, 加上此設置, Y:取消Check日期 N或沒有值: Check
	SET @sIsDisableCheckStartDate = ISNULL(@sIsDisableCheckStartDate,'');
	SELECT @sShiftStartDateTime = MIN(cs.wStartDateTime)  FROM dbo.eCompShift AS cs WHERE cs.wDate = '2018-08-31' AND cs.wShift = '1';

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pYearMth + '01')
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheRollTran VARCHAR(1),
			@sUseArchSettleTran VARCHAR(1);

	SET @sTable = 'eRollTran';
	SET @sDateTime = @pYearMth + '01' ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheRollTran OUTPUT;

	SET @sTable = 'eSettleTran';
	SET @sDateTime = @pYearMth + '01';
	EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                        @pDateTime = @sDateTime, -- varchar(20)
								@pUseArch = @sUseArchSettleTran OUTPUT;	--varchar(1)

	--2018-10-04 @sEndDateStr用于Check Agent 是否是股東的時間Filter(dbo.eCreditTran wCurDateTime<=@sEndDateStr), 算M特批佣金差額
	DECLARE @sEndDateStr VARCHAR(8), @sDefaultMainCompNo INT = 95, @sDefaultMainCageCodeIn VARCHAR(14) = '9500000001', @sAgentListXML XML;

	SELECT @sEndDateStr= Convert(varchar(8), wEndDate, 112) 
		FROM dbo.mSettlePeriod 
			WHERE wCompNo=@sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCageCodeIn And wYear + wMonth = @pYearMth

	IF (@pIncludeDownLine != 'Y') 
	BEGIN
		INSERT INTO #sAgentLevelList (wAgentCodeIn)
		SELECT mal.wAgentCodeIn
		FROM dbo.mAgentLevel mal WITH(NOLOCK)
		WHERE mal.wLvlAgentCodeIn = @pAgentCodeIn AND
				(wEffectYearMth <= @pYearMth AND (wExpireYearMth = '' OR wExpireYearMth >= @pYearMth))
	END
	ELSE
	BEGIN
		INSERT INTO #sAgentLevelList (wAgentCodeIn)
		VALUES (@pAgentCodeIn)
	END

	--Check是否月結，因為月結一定是全集團的所有戶口都月結，所有只需要判斷一個Agent就可以
    IF EXISTS (SELECT 1
                FROM dbo.eSettleTran AS s WITH(NOLOCK)
                WHERE s.wAgentCodeIn = @pAgentCodeIn AND
                        s.wYearMth = @pYearMth )
    BEGIN

		WITH cteAllRollTranDtl AS
		(
			SELECT RowID, wTranNo, wRolling, wFxRateChip, wFxRate , wYear, wMonth FROM dbo.eRollTranDtl WITH (NOLOCK)
			UNION ALL
			SELECT RowID, wTranNo, wRolling, wFxRateChip, wFxRate , wYear, wMonth FROM arch.vwRollTranDtl WITH (NOLOCK) WHERE @sUseArcheRollTran = 'Y'
		),
		cteAllRollTran AS
		(
			SELECT RowID, wAgentCodeIn, wTranNo, wCompNo, wCurrCode, wCageCodeIn, wPlayType FROM arch.vwRollTran WITH (NOLOCK) WHERE @sUseArcheRollTran = 'Y'
			UNION ALL
			SELECT RowID, wAgentCodeIn, wTranNo, wCompNo, wCurrCode,wCageCodeIn, wPlayType FROM dbo.eRollTran WITH (NOLOCK)
		),
		cteRollingFilterList AS ( 
			SELECT  erd.RowID,
						erd.wTranNo,
						er.wCurrCode ,
						erd.wRolling ,
						erd.wFxRateChip,
						erd.wFxRate,
						er.wCompNo,
						er.wCageCodeIn 
			
			FROM cteAllRollTranDtl erd WITH (NOLOCK)
				INNER JOIN cteAllRollTran er WITH (NOLOCK) ON erd.wTranNo = er.wTranNo
				INNER JOIN #sAgentLevelList sall ON sall.wAgentCodeIn = er.wAgentCodeIn
			WHERE erd.wYear = @sYear AND
					erd.wMonth = @sMonth					
		)
		 SELECT * INTO #sRollingFilterList FROM cteRollingFilterList;
		
		WITH cteRolling AS ( 
			SELECT  ml.wTitle ,
					erd.wCurrCode ,
					SUM(erd.wRolling) AS wRolling ,
					SUM(erd.wRolling * wFxRateChip * erd.wFxRate) AS wRollingHKD
			FROM #sRollingFilterList erd
				INNER JOIN dbo.mCompany mc ON erd.wCompNo = mc.wCompNo
				INNER JOIN dbo.mLookUp ml ON mc.wLocation = ml.wCode AND ml.wType = 'COUNTRY'	
			GROUP BY ml.wTitle ,erd.wCurrCode
		)
		SELECT * INTO #sRolling FROM cteRolling;
		WITH cteAllSettleTran AS (
			SELECT wYearMth, wAgentCodeIn, wSettleTranNo, wStatus, wGuid FROM dbo.eSettleTran AS est WITH (NOLOCK)
			UNION ALL
			SELECT wYearMth, wAgentCodeIn, wSettleTranNo, wStatus, wGuid FROM arch.vwSettleTran AS vst WITH (NOLOCK) WHERE @sUseArchSettleTran = 'Y'
		),cteAllSettleTranDtlSum AS (
			SELECT RowID, wSettleCurrCode, wComm, wAgentCodeIn, wSettleTranNo, wGuid, wTranType FROM dbo.eSettleTranDtlSum AS estds WITH (NOLOCK)
			UNION ALL
			SELECT RowID, wSettleCurrCode, wComm, wAgentCodeIn, wSettleTranNo, wGuid, wTranType FROM arch.vwSettleTranDtlSum AS vstds WITH (NOLOCK) WHERE @sUseArchSettleTran = 'Y'
		),cteComm AS (
			SELECT estds.wSettleCurrCode AS wCurrCode, SUM(ISNULL(estds.wComm, 0)) AS wComm
			FROM cteAllSettleTran est
			INNER JOIN cteAllSettleTranDtlSum estds
				ON estds.wAgentCodeIn = est.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wGuid = est.wGuid
			INNER JOIN #sRollingFilterList sall ON sall.wCurrCode = est.wAgentCodeIn
			WHERE est.wYearMth = @pYearMth
			AND est.wStatus <> 'X'
			AND estds.wTranType = 'H_Paid'
			GROUP BY estds.wSettleCurrCode 
		)
		SELECT * INTO #sComm FROM cteComm;

		WITH cteSettleTranIOUSpecialComm AS(
			SELECT estisc.wCurrCode, SUM(estisc.wSpecialCommRate) AS wTotIOURateDiffAmount
			FROM dbo.eSettleTranIOUSpecialComm estisc WITH (NOLOCK)
			INNER JOIN #sRollingFilterList sall ON sall.wCurrCode = estisc.wAgentCodeIn
			WHERE estisc.wYearMth = @pYearMth
			GROUP BY estisc.wCurrCode
		),cteRolling2 AS(
			SELECT r.wTitle, r.wCurrCode, r.wRolling, r.wRollingHKD,ISNULL(cc.wComm,0) AS wTotBasicRateAmount, ISNULL(cstis.wTotIOURateDiffAmount,0) AS wTotIOURateDiffAmount
			FROM #sRolling AS r 
			LEFT JOIN #sComm cc ON cc.wCurrCode = r.wCurrCode
			LEFT JOIN cteSettleTranIOUSpecialComm cstis ON cstis.wCurrCode = r.wCurrCode
		)

		SELECT  0 AS wOrder ,
			wTitle ,
			wCurrCode ,
			wRolling,
			wTotBasicRateAmount,
			wTotIOURateDiffAmount
		FROM    cteRolling2 

		UNION ALL
		SELECT  1 AS wOrder ,
				N'轉碼總數' ,
				'HKD' ,
				SUM(wRollingHKD) AS wRolling,
				0 AS wTotBasicRateAmount,
				0 AS wTotIOURateDiffAmount
		FROM    #sRolling
		ORDER BY wOrder,wTitle,wCurrCode



    END
	ELSE
    BEGIN
		SELECT @sAgentListXML = (SELECT wAgentCodeIn
									FROM #sAgentLevelList sall
									FOR XML RAW('Record'), ROOT('DataSet'));
		INSERT INTO #sRateList (wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wLvlAgentCodeIn, wCommRate, wDiffRate, wDrinkRate, wIsRewards)
		EXEC [spq].[GetCommRateV2_ByAgentList] @pYearMth, @sAgentListXML;



		WITH cteAllRollTranDtl AS
		(
			SELECT RowID, wTranNo, wRolling, wFxRateChip, wFxRate , wYear, wMonth FROM dbo.eRollTranDtl WITH (NOLOCK)
			UNION	
			SELECT RowID, wTranNo, wRolling, wFxRateChip, wFxRate , wYear, wMonth FROM arch.vwRollTranDtl WITH (NOLOCK) WHERE @sUseArcheRollTran = 'Y'
		),
		cteAllRollTran AS
		(
			SELECT RowID, wAgentCodeIn, wTranNo, wCompNo, wCurrCode,wCageCodeIn, wPlayType FROM dbo.eRollTran WITH (NOLOCK)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wTranNo, wCompNo, wCurrCode, wCageCodeIn, wPlayType FROM arch.vwRollTran WITH (NOLOCK) WHERE @sUseArcheRollTran = 'Y'
		),
		cteRollingFilterList AS ( 
			
			SELECT   erd.RowID,
						erd.wTranNo,
						er.wCurrCode ,
						erd.wRolling ,
						erd.wFxRateChip,
						erd.wFxRate,
						er.wCompNo,
						er.wCageCodeIn
			FROM cteAllRollTranDtl erd WITH (NOLOCK)
				INNER JOIN cteAllRollTran er WITH (NOLOCK) ON erd.wTranNo = er.wTranNo
				INNER JOIN #sAgentLevelList sall ON sall.wAgentCodeIn = er.wAgentCodeIn
			WHERE erd.wYear = @sYear AND
					erd.wMonth = @sMonth
		)
		SELECT * INTO #tRollingFilterList FROM cteRollingFilterList;
		
		With cteRolling AS ( 
			SELECT  ml.wTitle ,
					erd.wCurrCode ,
					SUM(erd.wRolling) AS wRolling ,
					SUM(erd.wRolling * wFxRateChip * erd.wFxRate) AS wRollingHKD
			FROM #tRollingFilterList erd
				INNER JOIN dbo.mCompany mc ON erd.wCompNo = mc.wCompNo
				INNER JOIN dbo.mLookUp ml ON mc.wLocation = ml.wCode AND ml.wType = 'COUNTRY'	
			GROUP BY ml.wTitle ,erd.wCurrCode
		)
		SELECT * INTO #tRolling FROM cteRolling;
		
		WITH cteAllRollTranDtl AS
		(
			SELECT RowID, wTranNo, wRolling, wFxRateChip, wFxRate , wYear, wMonth FROM dbo.eRollTranDtl WITH (NOLOCK)
			UNION	
			SELECT RowID, wTranNo, wRolling, wFxRateChip, wFxRate , wYear, wMonth FROM arch.vwRollTranDtl WITH (NOLOCK) WHERE @sUseArcheRollTran = 'Y'
		),
		cteAllRollTran AS
		(
			SELECT RowID, wAgentCodeIn, wTranNo, wCompNo, wCurrCode,wCageCodeIn, wPlayType FROM dbo.eRollTran WITH (NOLOCK)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wTranNo, wCompNo, wCurrCode, wCageCodeIn, wPlayType FROM arch.vwRollTran WITH (NOLOCK) WHERE @sUseArcheRollTran = 'Y'
		),
		cteAllIOUTran AS (
			SELECT wAgentCodeIn, wCompNo,wCageCodeIn,wCurrCode, wRefNo, RowID, wTranType, wCurDateTime,wCreditDay,wRollSource FROM dbo.eIOUTran AS eit
			UNION ALL
			SELECT wAgentCodeIn,wCompNo,wCageCodeIn,wCurrCode, wRefNo, RowID, wTranType,wCurDateTime,wCreditDay,wRollSource FROM arch.vwIOUTran AS vit
		),	
		cteRollTranDtlIOURatio AS(
			SELECT rtdi.wRollTypeCode,rt.wPlayType, rtdi.wRatio,rtdi.wAmount,rtdi.wIOURefNo,iou.wCurDateTime,
			roll.wCompNo, roll.wCurrCode,roll.wCageCodeIn,iou.wAgentCodeIn,
				wIsIOUOverdue = CASE WHEN DATEADD(d, iou.wCreditDay-1, CONVERT(date, iou.wCurDateTime)) < @sCutOffDate  THEN 'Y' ELSE 'N' END		  
			FROM dbo.eRollTranDtlIOURatio rtdi  INNER JOIN
									cteAllRollTranDtl AS rtd ON rtd.RowID = rtdi.wReferRID INNER JOIN
									cteAllRollTran AS rt ON rtd.wTranNo = rt.wTranNo INNER JOIN
				#tRollingFilterList  roll ON rtdi.wReferRID = roll.RowID  
				INNER JOIN cteAllIOUTran iou ON iou.wRefNo = rtdi.wIOURefNo AND iou.wTranType IN ('SO', 'IO', 'CIO')
			WHERE iou.wAgentCodeIn = @pAgentCodeIn
			AND  
				iou.wRollSource IN('CREDIT','CIO','IOU') -- 2018-09-30 1.只看 IOU 單 借貸來源 IN(批額, IOU, 公U) iou.wRollSource IN('CREDIT','CIO','IOU') 2.還有只COMPARE ROLLTYPRCODE IN ('I','CI') wRollTypeCode IN ('I','CI')	 
			AND 
				rtdi.wRollTypeCode IN ('I','CI')
			--INNER JOIN  dbo.eRollTranDtl rtd ON rtdi.wReferRID = rtd.RowID
		)
		SELECT * INTO #tRollTranDtlIOURatio FROM cteRollTranDtlIOURatio;

		WITH cteAllIOURateDiffGroup AS(  --2018-09-06 IOURateDiff加上Group by , 因為有重復
			SELECT  srl.wCompNo,srl.wCageCodeIn,srl.wAgentCodeIn,srl.wCurrCode,srl.wRollTypeCode,srl.wPlayType,MAX(srl.wCommRate) AS wBasicRate,MAX(srl.wDiffRate) AS wIOURateDiff
			FROM #sRateList srl
			GROUP BY srl.wCompNo,srl.wCageCodeIn,srl.wAgentCodeIn,srl.wCurrCode,srl.wRollTypeCode,srl.wPlayType				
		),
		cteIOURateDiffList AS(
			SELECT 
				esis.wCompNo,
				esis.wCageCodeIn,
				esis.wCurrCode,
				esis.wRollTypeCode,
				esis.wBasicRate,
				esis.wIOURateDiff,
				rtdir.wAmount,
				rtdir.wIOURefNo,
				rtdir.wRatio,
				rtdir.wCurDateTime,
				rtdir.wIsIOUOverdue
			FROM cteAllIOURateDiffGroup esis
			INNER JOIN #tRollTranDtlIOURatio rtdir
				ON esis.wCompNo = rtdir.wCompNo 
					AND esis.wCageCodeIn = rtdir.wCageCodeIn
					AND esis.wCurrCode = rtdir.wCurrCode
					AND esis.wRollTypeCode = rtdir.wRollTypeCode
					AND esis.wAgentCodeIn = rtdir.wAgentCodeIn
					AND esis.wPlayType = rtdir.wPlayType
		),
		cteIOURateDiffAmt AS(
			SELECT wTotBasicRateAmount = SUM(CASE WHEN  ird.wIsIOUOverdue = 'N' AND (@sIsDisableCheckStartDate = 'Y' OR ird.wCurDateTime >= @sShiftStartDateTime) THEN  IIF(ird.wIOURateDiff < 0, ird.wBasicRate - ird.wIOURateDiff,ird.wBasicRate) * ird.wAmount ELSE 0 END),
				wTotIOURateDiffAmount  = SUM(CASE WHEN  ird.wIsIOUOverdue = 'N' AND (@sIsDisableCheckStartDate = 'Y' OR ird.wCurDateTime >= @sShiftStartDateTime) THEN  IIF(ird.wIOURateDiff < 0, 0,ird.wIOURateDiff) * ird.wAmount ELSE 0 END),
				ird.wCurrCode
			FROM cteIOURateDiffList ird
			GROUP BY 	ird.wCurrCode	
		),

		cteRolling2 AS(
			SELECT r.wTitle, r.wCurrCode, r.wRolling, r.wRollingHKD,ISNULL(i.wTotBasicRateAmount,0) AS wTotBasicRateAmount, ISNULL(i.wTotIOURateDiffAmount,0) AS wTotIOURateDiffAmount
			FROM #tRolling AS r LEFT JOIN 
				cteIOURateDiffAmt i ON r.wCurrCode = i.wCurrCode
		)
		SELECT  0 AS wOrder ,
				wTitle ,
				wCurrCode ,
				wRolling,
				wTotBasicRateAmount,
				wTotIOURateDiffAmount
		FROM    cteRolling2 

		UNION ALL
		SELECT  1 AS wOrder ,
				N'轉碼總數' ,
				'HKD' ,
				SUM(wRollingHKD) AS wRolling,
				0 AS wTotBasicRateAmount,
				0 AS wTotIOURateDiffAmount
		FROM    #tRolling
		ORDER BY wOrder,wTitle,wCurrCode
    END

	IF OBJECT_ID('tempdb..#sRateList') IS NOT NULL
        DROP TABLE #sRateList;
	IF OBJECT_ID('tempdb..#sAgentLevelList') IS NOT NULL
        DROP TABLE #sAgentLevelList;
	IF OBJECT_ID('tempdb..#sRollingFilterList') IS NOT NULL
        DROP TABLE #sRollingFilterList;
	IF OBJECT_ID('tempdb..#sComm') IS NOT NULL
        DROP TABLE #sComm;
	IF OBJECT_ID('tempdb..#sRolling') IS NOT NULL
        DROP TABLE #sRolling;
	IF OBJECT_ID('tempdb..#tRollingFilterList') IS NOT NULL
        DROP TABLE #tRollingFilterList;
	IF OBJECT_ID('tempdb..#tRolling') IS NOT NULL
        DROP TABLE #tRolling;
	IF OBJECT_ID('tempdb..#tRollTranDtlIOURatio') IS NOT NULL
        DROP TABLE #tRolling;
END


GO
