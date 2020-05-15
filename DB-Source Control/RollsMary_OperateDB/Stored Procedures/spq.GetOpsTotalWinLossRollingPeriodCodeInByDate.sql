SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetOpsTotalWinLossRollingPeriodCodeInByDate](
/*
	版面:  OP#20207 OPSMAN 營運總匯SMS 6/29 取得用了哪些PeriodCodeIn 用于匯率
	Remark:  用于eQueue Call,  用于生成SMS到eApiLog

	DECLARE @pXML XML,@pErrCode INT,@pErrMsg NVARCHAR(200);
     SET @pXML = CONVERT(XML,N'<DataSet>
  <Record wThisDayStartDateTime="2018-07-04 12:11:09.800015" wThisDayEndDateTime="2018-07-05 12:11:09.800015" wThisMonthStartDateTime="2017-10-31 00:00:00.000000" wThisMonthEndDateTime="2018-07-31 00:00:00.000000" wType="ByDate" />
</DataSet>')
     EXEC [spq].[GetOpsTotalWinLossRollingPeriodCodeInByDate] @pXML,@pErrCode OUTPUT,@pErrMsg OUTPUT


*/
	@pXML		    XML,
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	/*
	--dbml return
		DECLARE @sRtn AS TABLE(
	  wPeriodCodeIn VARCHAR(14)
	);
	SELECT * FROM @sRtn;
	RETURN;
	*/
	
	DECLARE
	@sBeginTranCount			INT = 0,
	@sDocHandle					INT,
	@pStartDateTime  DATETIME2(7),
	@pEndDateTime    DATETIME2(7),
	@sThisDayStartDateTime DATETIME2(7),
	@sThisDayEndDateTime DATETIME2(7),
	@sThisMonthStartDateTime DATETIME2(7), --這兩個要在Queue里面從RollsMary-> 取mSettlePeriod取
	@sThisMonthEndDateTime DATETIME2(7),
	@sType VARCHAR(10);  --ByDate / ByShift

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	SELECT
	    *
	INTO
	    #sDataSetOpsDateParam
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		wThisDayStartDateTime DATETIME2(7),
		wThisDayEndDateTime DATETIME2(7),
		wThisMonthStartDateTime DATETIME2(7),
		wThisMonthEndDateTime DATETIME2(7),
		wType VARCHAR(10) --ByDate / ByShift
	);

	SELECT TOP 1 @sThisDayStartDateTime = wThisDayStartDateTime, @sThisDayEndDateTime =  wThisDayEndDateTime,
				@sThisMonthStartDateTime = wThisMonthStartDateTime, @sThisMonthEndDateTime = wThisMonthEndDateTime,
				@sType = wType
			FROM #sDataSetOpsDateParam;

	SET @pStartDateTime = @sThisDayStartDateTime;
	SET @pEndDateTime = @sThisDayEndDateTime;
	--包含月日期,則取月的
	IF @sType = 'ByDate'
	BEGIN	
		IF @sThisMonthStartDateTime IS NOT NULL AND @sThisMonthStartDateTime < @sThisDayStartDateTime
			SET @pStartDateTime = @sThisMonthStartDateTime;

		IF @sThisMonthEndDateTime IS NOT NULL AND @sThisMonthEndDateTime > @sThisDayEndDateTime
			SET @pEndDateTime = @sThisMonthEndDateTime;
	END 
	BEGIN TRY

		SELECT  RowID, wOperateTranRID, wOperateTranDtlRID, wSeqNo, wCurDateTime, wStatusPlace, wStatusOperate, wUpdBy, wUpdDt 
		INTO #StatusHis  
		FROM dbo.eOperateTranDtlStatusHis 
		WHERE  (@pStartDateTime IS NULL OR wCurDateTime >= @pStartDateTime) AND (@pEndDateTime IS NULL OR wCurDateTime <= @pEndDateTime);  

		WITH cteStatusHis AS ( --符合日期條件的記錄
			SELECT  RowID, wOperateTranRID, wOperateTranDtlRID, wSeqNo, wCurDateTime, wStatusPlace, wStatusOperate, wUpdBy, wUpdDt   
			FROM #StatusHis AS sh
	
		),
		cteMaxSeqNoDate AS ( --最后一場最新的信息(Max wSeqNo, Max wCurDateTime )
			SELECT sh.wOperateTranRID,sh.wOperateTranDtlRID,sh.wSeqNo AS  wMaxSeqNo,MAX(sh.wCurDateTime)   AS wMaxCurDateTime
				FROM cteStatusHis AS sh INNER JOIN 
				(SELECT  sh.wOperateTranRID,MAX(sh.wSeqNo) AS wMaxSeqNo
				FROM cteStatusHis AS sh		
				GROUP BY sh.wOperateTranRID) 
				AS m ON sh.wOperateTranRID = m.wOperateTranRID AND sh.wSeqNo = m.wMaxSeqNo
				GROUP BY sh.wOperateTranRID, sh.wOperateTranDtlRID,sh.wSeqNo
		), 
		cteMaxSeqNoStatusHis AS ( --最后一場的狀態記錄
			SELECT sh.*
			FROM cteStatusHis AS sh INNER JOIN 
					cteMaxSeqNoDate AS ms ON sh.wOperateTranDtlRID = ms.wOperateTranDtlRID AND sh.wSeqNo = ms.wMaxSeqNo AND sh.wCurDateTime = ms.wMaxCurDateTime
				WHERE sh.wSeqNo > 1
		),
		cteMaxDate  AS( --每一場最大的日期
		SELECT wOperateTranRID,wOperateTranDtlRID,  wSeqNo, MAX(wCurDateTime) AS wMaxCurDateTime
			FROM cteStatusHis AS sh
				GROUP BY sh.wOperateTranRID, sh.wOperateTranDtlRID, sh.wSeqNo
		),
		cteUniqueStatusHis AS(  --每一場最后的狀態記錄
		SELECT sh.*, mssh.wStatusPlace AS wMaxStatusPlace, mssh.wStatusOperate wMaxStatusOperate
			FROM cteStatusHis AS sh INNER JOIN 
			cteMaxDate AS m ON sh.wOperateTranDtlRID = m.wOperateTranDtlRID AND sh.wSeqNo = m.wSeqNo AND sh.wCurDateTime = m.wMaxCurDateTime LEFT JOIN
			cteMaxSeqNoStatusHis mssh ON sh.wOperateTranRID = mssh.wOperateTranRID 
		), cteResultStatusHis AS (
			SELECT *  
			FROM cteUniqueStatusHis AS ush     -- S1:如果現在最后一場的狀態 1.設定中/2.要求開場/，那本場不需要發,  如果有上一場照樣要發
			WHERE (ush.wStatusOperate IN ('3','5','6','7','8','10','11') OR 
						(ush.wStatusOperate = '4' AND EXISTS(SELECT TOP  1 RowID FROM dbo.eOperateTranDtlCapital AS otdc WHERE otdc.wOperateTranDtlRID = ush.wOperateTranDtlRID))) AND  -- S2:第一場要求取消, 要判斷開工金額,如果沒有開工金額的話,表示沒開過場,不需要發,  第二場后,照樣發上一場的.
				ISNULL(ush.wMaxStatusOperate,'') <> '9' --S3最后一場,如果是已取消,則整張單不需要發			
		)
		SELECT *
		INTO #ResultStatusHis
		FROM cteResultStatusHis AS rsh;
		
		WITH cteResult AS(
			SELECT opt.wPeriodCodeIn
				FROM #ResultStatusHis AS rsh	INNER JOIN
					dbo.eOperateTran AS opt ON rsh.wOperateTranRID = opt.RowID
				GROUP BY opt.wPeriodCodeIn
			)
		SELECT  r.wPeriodCodeIn
			FROM cteResult AS r;

	END TRY
	BEGIN CATCH
		DECLARE 
	        @sErrorNum INT, 
	        @sCatchErrorMessage NVARCHAR(4000), 
	        @xstate INT,
	        @sProcedureName VARCHAR(100),
	        @sRtnCodeLog INT,
	        @sErrMessageLog NVARCHAR(4000)
	        
		SELECT 
	        @sErrorNum = ERROR_NUMBER(), 
	        @sCatchErrorMessage = ERROR_MESSAGE(), 
	        @xstate = XACT_STATE(), 
	        @sProcedureName = OBJECT_NAME(@@PROCID)
			
	    IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 999;
	    END
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END
	        
	    -- Write Log
	  	EXEC spa.WriteErrorLog 10, 10, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
	
	EXEC sp_xml_removedocument @sDocHandle

	IF OBJECT_ID('tempdb..#sDataSetOpsDateParam') IS NOT NULL
		DROP TABLE #sDataSetOpsDateParam;

	IF OBJECT_ID('tempdb..#StatusHis') IS NOT NULL
        DROP TABLE #StatusHis;
	IF OBJECT_ID('tempdb..#ResultStatusHis') IS NOT NULL
        DROP TABLE #ResultStatusHis;
		
END


GO
