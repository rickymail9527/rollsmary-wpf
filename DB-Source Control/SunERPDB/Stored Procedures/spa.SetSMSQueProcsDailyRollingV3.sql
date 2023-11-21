SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetSMSQueProcsDailyRollingV3]
/*
  版面:Job_每日集團轉碼報表V3
  EXEC [spa].[SetSMSQueProcsDailyRollingV3] '2019-04-25','',0,''

  --2019-10-31 OP#34905,每日轉碼/每日消費/已升級/保持身份 都exclude 外團線
  --2019-11-21 ,只計算已經離場的轉碼
  --2020-02-05 OP#36675,轉碼排除 program下水(wProgramCentreRID 不為空)
  --2020-02-07 OP#36096 [新會籍] 澳洲場館的負轉碼數不計算在會籍
  --2020-02-18 OP#36502,[新會籍] 限制線頭的SMS發送,每日轉碼SMS
  --2020-06-04_12:02:16 OJ組的人，進了太陽城， 即不再是外線(wLineGrp = 'O' AND wShareGrp = 'OJ'), 而O是外線， 所以要特別Handle
*/
	@pDate DATE,
	@pAgentCodeIn varchar(14),
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
 SET NOCOUNT ON;
	DECLARE @vXML XML,
			@sNow DATETIME2(7) = dbo.fnUTC8Now(),
			@sRecCount       INT = 0,
			@sRuningIndex    INT = 1,
			@sBeginTranCount INT = 0;

	BEGIN TRY
		CREATE TABLE #sAgentLst (
			wAgentCodeIn VARCHAR(14)
			UNIQUE CLUSTERED (wAgentCodeIn)
		)

		CREATE TABLE #sAgentSMSLst (
			wRowNum           BIGINT IDENTITY(1, 1) PRIMARY KEY,
			wAgentCodeIn VARCHAR(14)
			UNIQUE CLUSTERED (wAgentCodeIn)
		)

		--2019-10-31 OP#34905,每日轉碼/每日消費/已升級/保持身份 都exclude 外團線
		DECLARE @sOtherLineGrp TABLE(
			wLineGrp NVARCHAR(10)
		)

		INSERT INTO @sOtherLineGrp
		(
			wLineGrp
		)
		SELECT wLineGrp
		FROM RollsMary.dbo.fnAgentAccountTypeUpDownV4OtherLine()

		IF @pDate IS NULL BEGIN
		   SET @pDate = DATEADD(DAY,-1,GETDATE())
		END

		--方便到時check是否有run到job
		INSERT INTO SUNERP_Log.dbo.SpLog
		(
			NounceToken,
			SpName,
			SpParam,
			TestMode
		)
		VALUES
		(
			'',            -- NounceToken - varchar(50)
			OBJECT_NAME(@@PROCID),            -- SpName - varchar(100)
			CONCAT('@pDate=', @pDate,',','@pAgentCodeIn=',@pAgentCodeIn),           -- SpParam - nvarchar(max)
			0              -- TestMode - int
		)

		--澳洲場館 eRollTranDtl.wSetType = 'KEY' 的負Rolling不計
		CREATE TABLE #sAustCompList_Cal(
			wCompNo INT,
			wCageCodeIn VARCHAR(14)
		);
		-- OP#36096 澳洲兩個場館( "墨爾本皇冠" 和 "悉尼星億" ) eRollTranDtl.wSetType = 'KEY' 的負Rolling不計
	   INSERT INTO #sAustCompList_Cal(wCompNo, wCageCodeIn)
	   SELECT mc.wCompNo,mc.wCageCodeIn		
			FROM Rollsmary.dbo.mCage AS mc INNER JOIN		
			Rollsmary.dbo.mCompany AS c ON c.wCompNo = mc.wCompNo
			WHERE (c.wLocationGrp = 'aust01') AND c.wStatus = 'A' AND c.wNotForRolling = 0 AND mc.wStatus = 'A';

		IF (ISNULL(@pAgentCodeIn, '') = '') BEGIN
			-- Get Agent List without 外線
			--INSERT INTO #sAgentLst ( wAgentCodeIn )
			--SELECT 
			--	ma.wAgentCodeIn 	
			--FROM RollsMary.dbo.mAgent ma
			--LEFT JOIN RollsMary.dbo.mCompanyLineGrp mclg 
			--	ON mclg.wLineGrp = ma.wLineGrp 
			--	AND mclg.wExpireYearMth = ''
			--WHERE 
			--	mclg.RowID IS NULL
			--	AND ma.wType = 'AGENT'
			--	AND ma.wAgentLevel >= 3
			--	AND ma.wStatus = 'A'

			--2019-10-31 OP#34905,每日轉碼/每日消費/已升級/保持身份 都exclude 外團線
			INSERT INTO #sAgentLst (wAgentCodeIn)
			SELECT ma.wAgentCodeIn
			FROM RollsMary.dbo.mAgent ma
			LEFT JOIN @sOtherLineGrp solg ON (solg.wLineGrp = ma.wLineGrp OR solg.wLineGrp = ma.wShareGrp) AND ma.wShareGrp NOT IN('OJ')
			WHERE ma.wType = 'AGENT' AND
				  ma.wAgentLevel >= 3 AND
				  ma.wStatus = 'A' AND
				  solg.wLineGrp IS NULL AND
				  ma.wAgentCodeIn NOT IN('5000013343','9500026158') AND --特別Handle，不是人來的，算外線
				  ma.wAccountType <> 'N01' --N01暫時不發先，正常如果有轉碼，就不會是N01
				  AND NOT (PATINDEX('%[^ A-z]%',ma.wAgentCode) = 0 OR ma.wAgentCode LIKE N'%組')  --2020-02-18 OP#36502,[新會籍] 限制線頭的SMS發送

			-- Get Today agent List
			INSERT INTO #sAgentSMSLst ( wAgentCodeIn )
			SELECT DISTINCT rtd.wAgentCodeIn
			FROM RollsMary.dbo.eRollTranDtl rtd
			INNER JOIN RollsMary.dbo.eRollTran rt ON rtd.wTranNo = rt.wTranNo AND rt.wStatus = 'C'   --2019-11-21 ,確保有轉碼的轉碼卡已經離場了
			                                      AND rt.wProgramCentreRID IS NULL -- 2020-02-05 OP#36675,轉碼排除 program下水(wProgramCentreRID 不為空)
			INNER JOIN RollsMary.dbo.mCompany mc
				ON rtd.wCompNo = mc.wCompNo
			INNER JOIN RollsMary.dbo.mCage cg
				ON rtd.wCageCodeIn = cg.wCageCodeIn
			INNER JOIN #sAgentLst ml
				on ml.wAgentCodeIn = rtd.wAgentCodeIn
			LEFT JOIN #sAustCompList_Cal ac ON ac.wCompNo = rtd.wCompNo AND ac.wCageCodeIn = rtd.wCageCodeIn
			WHERE rtd.wDate = @pDate AND (ac.wCompNo IS NULL OR NOT(ac.wCompNo IS NOT NULL AND ISNULL(rtd.wSetType,'') = 'KEY' AND rtd.wRolling < 0)) --eRollTranDtl.wSetType = 'KEY' 的負Rolling不計
		END 
		ELSE
		BEGIN
			INSERT INTO #sAgentSMSLst ( wAgentCodeIn )
			SELECT @pAgentCodeIn
	    END

		SELECT @sRecCount = COUNT(*) FROM #sAgentSMSLst;
   
		WHILE @sRuningIndex <= @sRecCount
        BEGIN
			SELECT @vXML=
			(SELECT RowID = 0,
					CompNo = 95, --因為CompNo為10會卡到Pit的SMS，所以改為95先
					SMSType = 'ROLLINGDAILY_V3',
					ReferRID = 0,
					UUID = '',
					JsonRequest = '{"pSMSType":"ROLLINGDAILY_V3","pAgentCodeIn":"' +asl.wAgentCodeIn+ '","pLocationGrp":"","pDate":"'+ CONVERT(VARCHAR,@pDate,111) +'"}', --(SELECT 'ROLLINGDAILY_V3' AS pSMSType, asl.wAgentCodeIn AS pAgentCodeIn, '' AS pLocationGrp,@pDate AS pDate FOR JSON PATH),
					JsonContent = '',
					RecStatus= 'O',
					CrtDT =@sNow,
					CrtBy = 1000000000,
					UpdBy = 1000000000,
					UpdDt = @sNow,
					Response = '',
					[Priority] = 5,
					ActionDT = @sNow,
					FailCount = 0
					FROM #sAgentSMSLst asl WHERE wRowNum = @sRuningIndex
			FOR XML RAW('Record'), ROOT('DataSet'))

			--SELECT @vXML 
			EXEC [spa].[SetSMSQueProcs] @vXML,'I',10,0,'N','', @pErrCode OUTPUT, @pErrMsg OUTPUT
			IF @pErrCode <> 0 RAISERROR (@pErrMsg, 16, 1);
			SET @sRuningIndex = @sRuningIndex + 1;
	    END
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
			
	 --   IF @sBeginTranCount = 0 BEGIN
		--	IF @xstate <> 0
		--	-- transaction created within this sp
	 --       ROLLBACK;
		--END
	 --   ELSE
  --              THROW;   
	        
	    -- Write Log
	  	EXEC spa.WriteErrorLog 10, 10, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
	END CATCH	

	IF OBJECT_ID('tempdb..#sAgentLst') IS NOT NULL
		DROP TABLE #sAgentLst
    IF OBJECT_ID('tempdb..#sAgentSMSLst') IS NOT NULL
		DROP TABLE #sAgentSMSLst
    IF OBJECT_ID('tempdb..#sAustCompList_Cal') IS NOT NULL
		DROP TABLE #sAustCompList_Cal
END

GO
