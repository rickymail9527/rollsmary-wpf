SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUN_GetAgentSpecDiffCommission_bak]
(
/*
************************************************
2019-01-04 [apiGet].[SUN_GetAgentSpecDiffCommission_bak]
因為要跟[spq].[GetExtraCommissionByIOUReport], 所以里面的Logic全部用了Report的, 之后要改回來
******************************
OP#21934 
1.17 [一熊API] M特批佣金差額

2018-09-30
 API 根據pYearMth分兩個情況?
1.已經結算, 佣差 = 本月 +  上月的HOLD_COMM (FROM dbo.eSettleTranIOUSpecialComm )
2.未結算, 佣差 = 本月Rolling算出來的佣差(批額, IOU,公U的Rolling) +  上月的HOLD_COMM(已經還款&未過期)


 exec [apiGet].[SUN_GetAgentSpecDiffCommission] '9500028921','201810'


*/
	@pAgentCodeIn VARCHAR(14),
	@pYearMth VARCHAR(6) = ''  --@pYearMth不輸入即返回全部月份的"M特批佣金"
)
AS
BEGIN
	SET NOCOUNT ON;
	--FOR DBML
	/*
	declare @sRtnList as TABLE
	(
		wAgentCodeIn		varchar(14),
		wCurrCode			varchar(3),
		wCurrCode_TT		varchar(50),
		wDiffComm			numeric(18,4)
	);
	SELECT *  FROM @sRtnList;
	return;
	--*/
	CREATE TABLE #sDeffList (
		wAgentCodeIn	varchar(14),
		wRecType		VARCHAR(20),--本月/上月保留 
		wCurrCode		varchar(3),
		wDiffComm		numeric(18,4)
	);

	DECLARE
    	@sAgentCodeIn varchar(14),
		@sIsSettled VARCHAR(1) = 'N',--Y/N   Y: dbo.eSettleTranIOUSpecialComm 取本月;N:則按Rolling算本月, 			
	    @sLastMonDay DATE,--
		@sLastMonYearMth VARCHAR(6);---上月



	DECLARE @sCurrLst AS TABLE
	(
		wCurrCode VARCHAR(3)
	);

	--2018-10-25 未月結的, 改为 从[spq].[GetCommRateV2_Settlement] 取佣金
	CREATE table #sRateList
    (
		wRowId int identity(1,1) primary key,
		wCompNo int,
		wCageCodeIn VARCHAR(14), 
    	wRollTypeCode varchar(10) ,
		wPlayType varchar (10) ,
		wChipCode varchar (10) ,
		wCurrCode varchar (3) ,
		wAgentCodeIn varchar(14) ,
		wLvlAgentCodeIn varchar(14) ,
		wCommRate NUMERIC(18,6) default 0,
		wCommRate_IOUSpecial NUMERIC(18,6) default 0,
		wDrinkRate NUMERIC(18,6) default 0,
		wIsRewards VARCHAR(1),
		wType varchar(1)  default ''  -- B-Bonus, '' -Normal
		UNIQUE Clustered (wAgentCodeIn, wLvlAgentCodeIn, wRowId)
    );

	SET @pYearMth = ISNULL(@pYearMth,'');

	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	DECLARE @sYearMth VARCHAR(6),--用于處理@pYearMth NULL/'' 
			@sShiftStartDateTime DATETIME2(7),--8月31 第1更 開始時間
			@sBase INT = 10000,
	        @sIsDisableCheckStartDate VARCHAR(1), --  dbo.mSysTable 'IS_DISABLE_IOURATEDIFF_CHECK_START_DATE' 為了方便UAT, 加上此設置, Y:取消Check日期 N或沒有值: Check
		    @sCutOffDate DATETIME,--用于計算Marker 單是否過期
			@sYear VARCHAR(4),
			@sMonth NVARCHAR(2);

	
    SET @sAgentCodeIn = @pAgentCodeIn

	INSERT INTO @sCurrLst VALUES ('HKD'), ('CNY'), ('PHP'), ('AUD'), ('KRW')

	-- User Assigned YYYYMM
	--If @pYearMth !=''
	If @pYearMth !='' and @pYearMth!=CONVERT(varchar(6),Getdate(), 112)
	begin
		Set @sCutOffDate= dateadd(day, -1, dateadd(month, 1, convert(datetime, @pYearMth+'01', 112)))
	end
	else
	begin
		-- Get Current Date of Shift
		Set @sCutOffDate = CONVERT(date, Getdate())
	end    

	 --2018-10-09 OP#22408 改成用mSettlePeriod的中央賬房拿數據
    SELECT @sYearMth = msp.wYear + msp.wMonth, @sYear = msp.wYear, @sMonth = msp.wMonth
    FROM dbo.mSettlePeriod msp WITH(NOLOCK)
    WHERE msp.wCompNo = 95 AND @sCutOffDate BETWEEN msp.wStartDateTime AND msp.wEndDateTime;

	/*
	SET @sYearMth = convert(varchar(4),Year(@sCutOffDate)) + right('0' + cast(month(@sCutOffDate) as varchar(2)),2);
	SET @sYear = convert(varchar(4),Year(@sCutOffDate))
	SET @sMonth = right('0' + cast(month(@sCutOffDate) as varchar(2)),2)
	*/

	--取得上月的月份
	SET @sLastMonDay = DATEADD( DAY,-1,@sYearMth + '01');
	SET @sLastMonYearMth = CONVERT(VARCHAR(6),DATEPART(YEAR,@sLastMonDay)) + RIGHT('0'+CONVERT(VARCHAR(2),DATEPART(MONTH,@sLastMonDay)),2);



	--Check是否月結
	IF EXISTS(SELECT 1 FROM dbo.eSettleTran AS s WHERE s.wAgentCodeIn = @pAgentCodeIn AND s.wYearMth = @sYearMth)
	BEGIN
	    SET @sIsSettled = 'Y';
	END
	

	IF @sIsSettled = 'Y'
	BEGIN
		--已經月結,從dbo.eSettleTranIOUSpecialComm  取本月
		--1.已經結算, 佣差 = 本月 +  上月的HOLD_COMM (FROM dbo.eSettleTranIOUSpecialComm )
		
		--取得上月保留HOLD_COMM
		--2018-10-30 跟Report API , 先不要拿上月的
		/*上月的
		;WITH cteLastMonHold AS (
			SELECT 
					'LAST_' +  esti.wRecType AS wRecType,
					esti.wAgentCodeIn,
					 esti.wCurrCode,
					 SUM(esti.wSpecialComm) AS wSpecialComm
				FROM  dbo.eSettleTranIOUSpecialComm esti WITH(NOLOCK) 
				WHERE 	
					esti.wAgentCodeIn = @pAgentCodeIn
				AND 
					esti.wYearMth = @sLastMonYearMth
				AND 
					esti.wRecType = 'HOLD_COMM'
				GROUP BY esti.wAgentCodeIn,esti.wRecType,esti.wCurrCode	
		)
		INSERT INTO #sDeffList ( wAgentCodeIn,
								 wRecType,
								 wCurrCode,
								 wDiffComm)
		SELECT h.wAgentCodeIn,h.wRecType,h.wCurrCode,h.wSpecialComm
			 FROM cteLastMonHold h;
		*/


		;WITH cteEsti AS (
			SELECT 
				'CURRENT'  AS wRecType,
				esti.wAgentCodeIn,
				 esti.wCurrCode,
				 SUM(esti.wSpecialComm) AS wSpecialComm
			FROM  dbo.eSettleTranIOUSpecialComm esti WITH(NOLOCK) 
			WHERE 	
				esti.wAgentCodeIn = @pAgentCodeIn
			AND 
				esti.wYearMth = @sYearMth
			GROUP BY esti.wAgentCodeIn, esti.wCurrCode	
		)
		INSERT INTO #sDeffList ( wAgentCodeIn,
								 wRecType,
								 wCurrCode,
								 wDiffComm)
		SELECT estig.wAgentCodeIn,estig.wRecType,estig.wCurrCode,estig.wSpecialComm
			 FROM cteEsti estig;
	END
	ELSE
	BEGIN
		--2.未結算, 佣差 = 本月Rolling算出來的佣差(批額, IOU,公U的Rolling) +  上月的HOLD_COMM(已經還款&未過期)
		--取得上月保留HOLD_COMM(已經還款&未過期)
		---已還款是指eIOUTran.wStatus = 'C'

		--2018-10-30 跟Report API , 先不要拿上月的
		/*上月的
		;WITH cteLastMonHold AS (
			SELECT 
					'LAST_' +  esti.wRecType AS wRecType,
					esti.wAgentCodeIn,
					 esti.wCurrCode,
					 SUM(esti.wSpecialComm) AS wSpecialComm
				FROM  dbo.eSettleTranIOUSpecialComm esti WITH(NOLOCK) 
				INNER JOIN dbo.eIOUTran iou ON esti.wIOURefNo = iou.wRefNo
				WHERE 	
					esti.wAgentCodeIn = @pAgentCodeIn
				AND 
					esti.wYearMth = @sLastMonYearMth
				AND 
					esti.wRecType = 'HOLD_COMM'
				AND iou.wTranType IN ('SO', 'IO', 'CIO')
				AND iou.wStatus = 'C' --已經還款
				AND  DATEADD(d, iou.wCreditDay-1, CONVERT(date, iou.wCurDateTime)) >= @sCutOffDate --未過期
				GROUP BY esti.wAgentCodeIn,esti.wRecType,esti.wCurrCode	
		)
		INSERT INTO #sDeffList ( wAgentCodeIn,
								 wRecType,
								 wCurrCode,
								 wDiffComm)
		SELECT h.wAgentCodeIn,h.wRecType,h.wCurrCode,h.wSpecialComm
			 FROM cteLastMonHold h;

			 */

		DECLARE @sTable VARCHAR(50),
					@sDateTime VARCHAR(20),
					@sUseArcheRollTran VARCHAR(1);

			SET @sTable = 'eRollTran';
			SET @sDateTime = @sYearMth + '01' ;
			EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
								@pDateTime = @sDateTime,  -- varchar(20)
								@pUseArch =  @sUseArcheRollTran OUTPUT;

		SELECT @sIsDisableCheckStartDate = wValue FROM dbo.mSysTable WHERE wItemCode = 'IS_DISABLE_IOURATEDIFF_CHECK_START_DATE'; --為了方便UAT, 加上此設置, Y:取消Check日期 N或沒有值: Check
		SET @sIsDisableCheckStartDate = ISNULL(@sIsDisableCheckStartDate,'');
		SELECT @sShiftStartDateTime = MIN(cs.wStartDateTime)  FROM dbo.eCompShift AS cs WHERE cs.wDate = '2018-08-31' AND cs.wShift = '1';
	
    --2018-10-04 @sEndDateStr用于Check Agent 是否是股東的時間Filter(dbo.eCreditTran wCurDateTime<=@sEndDateStr), 算M特批佣金差額
	DECLARE @sEndDateStr VARCHAR(8), @sDefaultMainCompNo INT = 95, @sDefaultMainCageCodeIn VARCHAR(14) = '9500000001'

	SELECT @sEndDateStr= Convert(varchar(8), wEndDate, 112) 
		FROM dbo.mSettlePeriod 
		 WHERE wCompNo=@sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCageCodeIn And wYear + wMonth = @sYearMth

	--GET Commission Rate of Rolling
	--2018-10-25 未月結的, 改为 从[spq].[GetCommRateV2_Settlement] 取佣金
	Insert into #sRateList (wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wLvlAgentCodeIn, wCommRate, wCommRate_IOUSpecial, wDrinkRate, wIsRewards)
	EXEC [spq].[GetCommRateV2_Settlement] 0, '', @sYearMth, @pAgentCodeIn, '', '', 'N', 'Y'; --有轉碼(@pGetAll=N),并且wStatus='C'的Commission Rate(	@pShowConfirmed=Y)

	 ;WITH cteAllRollTranDtl AS
		(
			Select RowID, wTranNo, wRolling, wFxRateChip, wFxRate , wYear, wMonth FROM arch.vwRollTranDtl WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
			UNION ALL
			Select RowID, wTranNo, wRolling, wFxRateChip, wFxRate , wYear, wMonth FROM dbo.eRollTranDtl WITH (nolock)
		),
		cteAllRollTran AS
		(
			Select RowID, wAgentCodeIn, wTranNo, wCompNo, wCurrCode,wCageCodeIn, wPlayType from arch.vwRollTran WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wTranNo, wCompNo, wCurrCode,wCageCodeIn, wPlayType from dbo.eRollTran WITH (nolock)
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
			FROM cteAllRollTranDtl erd WITH (nolock)
				INNER JOIN cteAllRollTran er WITH (nolock) ON erd.wTranNo = er.wTranNo
			WHERE    er.wAgentCodeIn = @pAgentCodeIn
					AND erd.wYear = @sYear
					AND erd.wMonth = @sMonth

			),
		cteAllIOUTran AS (
			SELECT wAgentCodeIn, wCompNo,wCageCodeIn,wCurrCode, wRefNo, RowID, wTranType, wCurDateTime,wCreditDay, wRollSource, wStatus, wLastSettleDate FROM dbo.eIOUTran AS eit
			UNION ALL
			SELECT wAgentCodeIn,wCompNo,wCageCodeIn,wCurrCode, wRefNo, RowID, wTranType,wCurDateTime,wCreditDay, wRollSource, wStatus, wLastSettleDate FROM arch.vwIOUTran AS vit
		),	
		cteRollTranDtlIOURatio AS(
			SELECT rtdi.wRollTypeCode,rt.wPlayType,rtdi.wRatio,rtdi.wAmount,rtdi.wIOURefNo,iou.wCurDateTime,
			roll.wCompNo, roll.wCurrCode,roll.wCageCodeIn,iou.wAgentCodeIn,
			    wIsIOUOverdue = CASE WHEN DATEADD(d, iou.wCreditDay-1, CONVERT(date, iou.wCurDateTime)) < @sCutOffDate  THEN 'Y' ELSE 'N' END		  
			FROM dbo.eRollTranDtlIOURatio rtdi  INNER JOIN
				 cteAllRollTranDtl AS rtd ON rtd.RowID = rtdi.wReferRID INNER JOIN
				 cteAllRollTran AS rt ON rtd.wTranNo = rt.wTranNo INNER JOIN
				cteRollingFilterList  roll ON rtdi.wReferRID = roll.RowID  
				INNER JOIN cteAllIOUTran iou ON iou.wRefNo = rtdi.wIOURefNo AND iou.wTranType IN ('SO', 'IO', 'CIO','PO')
		   WHERE iou.wAgentCodeIn = @pAgentCodeIn
		   AND iou.wRollSource IN('CREDIT','CIO','IOU') -- 2018-09-30 1.只看 IOU 單 借貸來源 IN(批額, IOU, 公U) iou.wRollSource IN('CREDIT','CIO','IOU') 2.還有只COMPARE ROLLTYPRCODE IN ('I','CI') wRollTypeCode IN ('I','CI')	 
		   AND rtdi.wRollTypeCode IN ('I','CI')
		   AND (   --2018-10-26 因為要跟Detail API一致, 而且 這是backday 需要用到,所以加上了wStatus Check
				iou.wStatus = 'O'
				OR convert(DATE, iou.wLastSettleDate) > @sCutOffDate
			)
			--INNER JOIN  dbo.eRollTranDtl rtd ON rtdi.wReferRID = rtd.RowID
		),	
		cteAllIOURateDiffGroup AS(  --2018-09-06 IOURateDiff加上Group by , 因為有重復
				SELECT  aird.wCompNo,aird.wCageCodeIn,aird.wAgentCodeIn,aird.wCurrCode,aird.wRollTypeCode,aird.wPlayType,MAX(aird.wCommRate) AS wBasicRate,MAX(aird.wCommRate_IOUSpecial) AS wIOURateDiff
				FROM #sRateList aird --2018-10-25 从[spq].[GetCommRateV2_Settlement] 取佣金
				WHERE aird.wAgentCodeIn = aird.wLvlAgentCodeIn AND aird.wIsRewards = 'N' 
				GROUP BY aird.wCompNo,aird.wCageCodeIn,aird.wAgentCodeIn,aird.wCurrCode,aird.wRollTypeCode,aird.wPlayType				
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
			INNER JOIN cteRollTranDtlIOURatio rtdir
				ON esis.wCompNo = rtdir.wCompNo 
					AND esis.wCageCodeIn = rtdir.wCageCodeIn
					AND esis.wCurrCode = rtdir.wCurrCode
					AND esis.wRollTypeCode = rtdir.wRollTypeCode
					AND esis.wAgentCodeIn = rtdir.wAgentCodeIn
					AND esis.wPlayType = rtdir.wPlayType	
			),
		  cteIOURateDiffAmt AS(
			SELECT wTotIOURateDiffAmount  = SUM(CASE WHEN  ird.wIsIOUOverdue = 'N' AND (@sIsDisableCheckStartDate = 'Y' OR ird.wCurDateTime >= @sShiftStartDateTime) THEN IIF(ird.wIOURateDiff < 0, 0,ird.wIOURateDiff) * ird.wAmount ELSE 0 END),
				   ird.wCurrCode
				FROM cteIOURateDiffList ird
				GROUP BY 	ird.wCurrCode	
		 ) 		 
		  INSERT INTO #sDeffList ( wAgentCodeIn,
		                           wRecType,
		                           wCurrCode,
		                           wDiffComm )
			 SELECT  @pAgentCodeIn,
					 'CURRENT',
                    wCurrCode,
					wTotIOURateDiffAmount
			FROM    cteIOURateDiffAmt;

		-- #sRateList (wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wLvlAgentCodeIn, wCommRate, wCommRate_IOUSpecial, wDrinkRate, wIsRewards)
/*
	;WITH cteAllRollTranDtl AS
		(
			Select RowID, wTranNo, wRolling, wFxRateChip, wFxRate , wYear, wMonth FROM arch.vwRollTranDtl WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
			UNION ALL
			Select RowID, wTranNo, wRolling, wFxRateChip, wFxRate , wYear, wMonth FROM dbo.eRollTranDtl WITH (nolock)
		),
		cteAllRollTran AS
		(
			Select RowID, wAgentCodeIn, wTranNo, wCompNo, wCurrCode,wCageCodeIn, wPlayType from arch.vwRollTran WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wTranNo, wCompNo, wCurrCode,wCageCodeIn, wPlayType from dbo.eRollTran WITH (nolock)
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
			FROM cteAllRollTranDtl erd WITH (nolock)
				INNER JOIN cteAllRollTran er WITH (nolock) ON erd.wTranNo = er.wTranNo
			WHERE    er.wAgentCodeIn = @pAgentCodeIn
					AND erd.wYear = @sYear
					AND erd.wMonth = @sMonth

			),
		cteAllIOUTran AS (
			SELECT wAgentCodeIn, wCompNo,wCageCodeIn,wCurrCode, wRefNo, RowID, wTranType, wCurDateTime,wCreditDay, wRollSource FROM dbo.eIOUTran AS eit
			UNION ALL
			SELECT wAgentCodeIn,wCompNo,wCageCodeIn,wCurrCode, wRefNo, RowID, wTranType,wCurDateTime,wCreditDay, wRollSource FROM arch.vwIOUTran AS vit
		),	
		cteRollTranDtlIOURatio AS(
			SELECT rtdi.wRollTypeCode,rt.wPlayType,rtdi.wRatio,rtdi.wAmount,rtdi.wIOURefNo,iou.wCurDateTime,
			roll.wCompNo, roll.wCurrCode,roll.wCageCodeIn,iou.wAgentCodeIn,
			    wIsIOUOverdue = CASE WHEN DATEADD(d, iou.wCreditDay-1, CONVERT(date, iou.wCurDateTime)) < @sCutOffDate  THEN 'Y' ELSE 'N' END		  
			FROM dbo.eRollTranDtlIOURatio rtdi  INNER JOIN
				 cteAllRollTranDtl AS rtd ON rtd.RowID = rtdi.wReferRID INNER JOIN
				 cteAllRollTran AS rt ON rtd.wTranNo = rt.wTranNo INNER JOIN
				cteRollingFilterList  roll ON rtdi.wReferRID = roll.RowID  
				INNER JOIN cteAllIOUTran iou ON iou.wRefNo = rtdi.wIOURefNo AND iou.wTranType IN ('SO', 'IO', 'CIO')
		   WHERE iou.wAgentCodeIn = @pAgentCodeIn
		   AND iou.wRollSource IN('CREDIT','CIO','IOU') -- 2018-09-30 1.只看 IOU 單 借貸來源 IN(批額, IOU, 公U) iou.wRollSource IN('CREDIT','CIO','IOU') 2.還有只COMPARE ROLLTYPRCODE IN ('I','CI') wRollTypeCode IN ('I','CI')	 
		   AND rtdi.wRollTypeCode IN ('I','CI')
			--INNER JOIN  dbo.eRollTranDtl rtd ON rtdi.wReferRID = rtd.RowID
		),	
		cteHasCapital AS( --2018-10-04 用于Check 股東, 算M特批佣金差額
			 SELECT e.wAgentCodeIn AS wAgentCodeInCapital
			   FROM dbo.eCreditTran e
			   INNER JOIN (
					  SELECT wAgentCodeIn,
							 e.wCurrCode,
							 max(wCurDateTime) AS wInputDateTime
					  FROM dbo.eCreditTran e
					  WHERE convert(VARCHAR(8), wCurDateTime, 112) <= @sEndDateStr
					  GROUP BY wAgentCodeIn,
							 e.wCurrCode
					  ) c
					  ON e.wAgentCodeIn = c.wAgentCodeIn
							 AND e.wCurrCode = c.wCurrCode
							 AND e.wCurDateTime = c.wInputDateTime
			   WHERE (
							 e.wCapitalAmt > 0
							 OR e.wForeignCapitalAmt > 0
							 )
					  AND Convert(VARCHAR(8), e.wCurDateTime, 112) <= @sEndDateStr
			   GROUP BY e.wAgentCodeIn
		),		
		cteSettleItemSet
		AS (
			SELECT 
				esis.wCompNo,
				esis.wCageCodeIn,
				esis.wCurrCode,
				esis.wRollTypeCode,
				--2018-09-13 OP#21076->R#51786 佣金差LOGIC 修改
				esis.wCommRate02+esis.wCommRate10 AS wShareCommRate,
				esis.wCommRate10
			FROM dbo.eSettleItemSet esis
			WHERE esis.wType = 'D'
				AND esis.wExpireYearMth = ''
				AND esis.wLineGrp = ''
				AND esis.wRollTypeCode <> 'C'
			GROUP BY esis.wCompNo, --2018-09-06 IOURateDiff加上Group by , 因為有重復
				esis.wCageCodeIn,
				esis.wCurrCode,
				esis.wRollTypeCode,
				esis.wCommRate02+esis.wCommRate10,  --2018-10-04 股東compare佣差時用這個
				esis.wCommRate10 --2018-10-04 不是股東compare時佣差用這個
			),
			cteAllIOURateDiff AS(
				   SELECT 
					esis.wCompNo,
					esis.wCageCodeIn,
					esis.wCurrCode,
					esis.wRollTypeCode,
					esis.wPlayType,
					esis.wAgentCodeIn,
					--2018-09-13 OP#21076->R#51786 佣金差LOGIC 修改
                    --dbo.fnGetSettleItemSetBasicRate(esis.wAgentCodeIn,esis.wAgentCodeIn02,esis.wAgentCodeIn10,esis.wCommRate02,esis.wCommRate10,csis.wShareCommRate,csis.wCommRate10) AS wBasicRate,
                    --dbo.fnGetSettleItemSetIOURateDiff(esis.wAgentCodeIn,esis.wAgentCodeIn02,esis.wAgentCodeIn10,esis.wCommRate02,esis.wCommRate10,csis.wShareCommRate,csis.wCommRate10) AS wIOURateDiff

					--2018-10-02 如果AGENTCODEIN = AGENTCODEIN03 , 需要當做股東看, 所以對扣時LOGIC 都要看公司DEFAULT 的股東欄  并且要Agent自己的佣金要取wCommRate03
					--2018-10-04 Logic 修改 1.不論任何AGENT, 果個AGENT只要有股本係我地公司,我地就用佢的佣金SETTING 同 公司DEFAULT (股東+代理)佣金設定 黎COMPARE,2.其他CASE 就用佢的佣金SETTING 同 公司DEFAULT (代理)佣金設定 黎COMPARE
				    dbo.fnGetSettleItemSetBasicRateV2(esis.wAgentCodeIn,esis.wAgentCodeIn02,esis.wAgentCodeIn03,esis.wAgentCodeIn10,hcpt.wAgentCodeInCapital,esis.wCommRate02,esis.wCommRate03,esis.wCommRate10,ISNULL(csis.wShareCommRate,0),ISNULL(csis.wCommRate10,0)) AS wBasicRate,
					dbo.fnGetSettleItemSetIOURateDiffV2(esis.wAgentCodeIn,esis.wAgentCodeIn02,esis.wAgentCodeIn03,esis.wAgentCodeIn10,hcpt.wAgentCodeInCapital,esis.wCommRate02,esis.wCommRate03,esis.wCommRate10,ISNULL(csis.wShareCommRate,0),ISNULL(csis.wCommRate10,0)) AS wIOURateDiff
				FROM cteSettleItemSet csis
				INNER JOIN dbo.eSettleItemSet esis
					ON esis.wCompNo = csis.wCompNo
						AND esis.wCageCodeIn = csis.wCageCodeIn
						AND esis.wRollTypeCode = csis.wRollTypeCode
						AND esis.wCurrCode = csis.wCurrCode
				LEFT JOIN  cteHasCapital AS hcpt --2018-10-04 用于Check 股東, 算M特批佣金差額
					 ON esis.wAgentCodeIn = hcpt.wAgentCodeInCapital
				WHERE 
					-- esis.wExpireYearMth = ''
				     --2018-10-04 參照[spq].[GetCommRate_Settlement] 月結數據不一致,所以eSettleItemSet加上 wEffectYearMth Filter
                      esis.wEffectYearMth <= @pYearMth And (esis.wExpireYearMth='' or esis.wExpireYearMth>= @pYearMth)
					AND esis.wRollTypeCode <> 'C'
					AND esis.wType = 'I'
					AND esis.wStatus = 'C'
				),
			cteAllIOURateDiffGroup AS(  --2018-09-06 IOURateDiff加上Group by , 因為有重復
				  SELECT  aird.wCompNo,aird.wCageCodeIn,aird.wAgentCodeIn,aird.wCurrCode,aird.wRollTypeCode,aird.wPlayType,MAX(aird.wBasicRate) AS wBasicRate,MAX(aird.wIOURateDiff) AS wIOURateDiff
					FROM cteAllIOURateDiff aird
					GROUP BY aird.wCompNo,aird.wCageCodeIn,aird.wAgentCodeIn,aird.wCurrCode,aird.wRollTypeCode,aird.wPlayType				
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
			INNER JOIN cteRollTranDtlIOURatio rtdir
				ON esis.wCompNo = rtdir.wCompNo 
					AND esis.wCageCodeIn = rtdir.wCageCodeIn
					AND esis.wCurrCode = rtdir.wCurrCode
					AND esis.wRollTypeCode = rtdir.wRollTypeCode
					AND esis.wAgentCodeIn = rtdir.wAgentCodeIn
					AND esis.wPlayType = rtdir.wPlayType	
			),
		  cteIOURateDiffAmt AS(
			SELECT wTotIOURateDiffAmount  = SUM(CASE WHEN  ird.wIsIOUOverdue = 'N' AND (@sIsDisableCheckStartDate = 'Y' OR ird.wCurDateTime >= @sShiftStartDateTime) THEN IIF(ird.wIOURateDiff < 0, 0,ird.wIOURateDiff) * ird.wAmount ELSE 0 END),
				   ird.wCurrCode
				FROM cteIOURateDiffList ird
				GROUP BY 	ird.wCurrCode	
		 ) 		 
		  INSERT INTO @sDeffList ( wAgentCodeIn,
		                           wRecType,
		                           wCurrCode,
		                           wDiffComm )
			 SELECT  @pAgentCodeIn,
					 'CURRENT',
                    wCurrCode,
					wTotIOURateDiffAmount
			FROM    cteIOURateDiffAmt;
			*/

	END

	
	;WITH cteAllRollTran AS
	(
		Select RowID, wCurrCode, wTranNo from arch.vwRollTran WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		Select RowID, wCurrCode, wTranNo from dbo.eRollTran
	), cteAllRollTranDtl AS
	(
		Select RowID, wTranNo, wYear, wMonth from arch.vwRollTranDtl WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wYear, wMonth from dbo.eRollTranDtl
	),
	cteAvailableCurrency
	AS (
		SELECT DISTINCT ert.wCurrCode
		FROM cteAllRollTran ert
		INNER JOIN cteAllRollTranDtl ertd
			ON ertd.wTranNo = ert.wTranNo
		WHERE (@sYearMth = '' OR ertd.wYear + ertd.wMonth = @sYearMth)
	),cteResult AS (
		SELECT wAgentCodeIn, wCurrCode, SUM(wDiffComm) AS wDiffComm
			FROM #sDeffList AS d
			GROUP BY d.wAgentCodeIn,d.wCurrCode
	)
	SELECT @pAgentCodeIn AS wAgentCodeIn,
			cac.wCurrCode,
			'TT_CURRENCY' AS wCurrCode_TT,
			--ISNULL(cacdd.wTotCommOrg, 0) AS wComm,
			ISNULL(r.wDiffComm, 0) AS wDiffComm
		FROM cteAvailableCurrency cac
		LEFT JOIN cteResult r
			ON cac.wCurrCode = r.wCurrCode;

	IF OBJECT_ID('tempdb..#sRateList') IS NOT NULL
		DROP TABLE #sRateList;

	IF OBJECT_ID('tempdb..#sDeffList') IS NOT NULL
		DROP TABLE #sDeffList;

END
GO
