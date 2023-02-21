SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [telb].[SetTelebetAgentWalletTran]
(
	@pXML XML ,      
	@pMainCompNo INT ,
	@pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pNonceToken VARCHAR(64) ,
	@pRtnTable CHAR(1) = 'N',
	@pErrCode INT = 0 OUTPUT ,
	@pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

	----------result set-----------
	--DECLARE @sResultSet TABLE (
	--  RowID  BIGINT
	--)     
	--SELECT * FROM @sResultSet; RETURN
	---------end result set--------

	--上Live,舊版不用，停服先
	SET @pErrCode = 002
	SET @pErrMsg = N'請使用SCMv3,錢包已經停服'
	RETURN;

    DECLARE @sThisTableName VARCHAR(50) = 'eTelebetAgentWalletTran' ,
        @sBeginTranCount	INT = 0 ,
        @sDocHandle			INT,
        @sRecCount			INT = 0,
	    @sCurrIndex			INT = 1,
		@sRowID				BIGINT = 0,
		@sNow				DATETIME2 = dbo.fnUTC8Now(),
		@pOrgXML		    XML,
		@pNewXML            XML;

	CREATE TABLE #sDataSet_SetTelebetAgentWalletTranOrg(
		RowID BIGINT, wCompNo INT, 
		wCageCodeIn VARCHAR(14), 
		wDate DATE, 
		wShift CHAR(1), 
		wCurDateTime DATETIME2, 
		wAgentCodeIn VARCHAR(14), 
		wTranType VARCHAR(2), 
		wActionType VARCHAR(20), 
		wType VARCHAR(20), 
		wCurrCode VARCHAR(3), 
		wRatio NUMERIC,
		wAmount NUMERIC, 
		wAmount_C NUMERIC, 
		wAmount_S NUMERIC, 
		wAmount_I NUMERIC, 
		wAmount_CI NUMERIC, 
		wAmount_MI NUMERIC, 
		wGuid VARCHAR(30), 
		wChipGuid VARCHAR(30), 
		wIOUGuid VARCHAR(30), 
		wUpdBy BIGINT, 
		wUpdDt DATETIME2, 
		wRemark NVARCHAR(1500), 
		wAuthBy BIGINT, 
		wCapitalType VARCHAR(10), 
		wStatus VARCHAR(2)
	)

	CREATE TABLE #sDataSet_ResetTemp(
		wRowNum	INT IDENTITY(1,1),
		wAgentCodeIn VARCHAR(14), 
		wCurrCode VARCHAR(3), 
		wRatio NUMERIC
	)

	CREATE TABLE #sDataSet_SetTelebetAgentWalletTranReset(
		wRowNum	INT IDENTITY(1,1),
		RowID BIGINT, 
		wCompNo INT, 
		wCageCodeIn VARCHAR(14), 
		wDate DATE, 
		wShift CHAR(1), 
		wCurDateTime DATETIME2, 
		wAgentCodeIn VARCHAR(14), 
		wTranType VARCHAR(2), 
		wActionType VARCHAR(20), 
		wType VARCHAR(20), 
		wCurrCode VARCHAR(3), 
		wRatio NUMERIC, 
		wAmount NUMERIC, 
		wAmount_C NUMERIC, 
		wAmount_S NUMERIC, 
		wAmount_I NUMERIC, 
		wAmount_CI NUMERIC, 
		wAmount_MI NUMERIC, 
		wGuid VARCHAR(30), 
		wChipGuid VARCHAR(30), 
		wIOUGuid VARCHAR(30), 
		wUpdBy BIGINT, 
		wUpdDt DATETIME2, 
		wRemark NVARCHAR(1500), 
		wAuthBy BIGINT, 
		wCapitalType VARCHAR(10), 
		wStatus VARCHAR(2), 
		RecordState VARCHAR(1)
	)
        
    SET @sBeginTranCount = @@trancount;
    SELECT  @pErrCode = 0 ,
            @pErrMsg = '';
    
    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
    
    SELECT  wRowNum = ROW_NUMBER() OVER ( ORDER BY wUpdDt ) ,
            *
    INTO    #sDataSet_SetTelebetAgentWalletTran
    FROM    OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
        RowID BIGINT, wCompNo INT, wCageCodeIn VARCHAR(14), wDate DATE, wShift CHAR(1), wCurDateTime DATETIME2, wAgentCodeIn VARCHAR(14), wTranType VARCHAR(2), wActionType VARCHAR(20), wType VARCHAR(20), wCurrCode VARCHAR(3), wRatio NUMERIC, wAmount NUMERIC, wAmount_C NUMERIC, wAmount_S NUMERIC, wAmount_I NUMERIC, wAmount_CI NUMERIC, wAmount_MI NUMERIC, wGuid VARCHAR(30), wChipGuid VARCHAR(30), wIOUGuid VARCHAR(30), wUpdBy BIGINT, wUpdDt DATETIME2, wRemark NVARCHAR(1500), wAuthBy BIGINT, wCapitalType VARCHAR(10), wStatus VARCHAR(2), RecordState VARCHAR(1));        
    BEGIN TRY	                
        IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END;

		INSERT INTO #sDataSet_SetTelebetAgentWalletTranOrg (RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wAgentCodeIn, wTranType, wActionType, wType,
		                                                     wCurrCode, wRatio, wAmount, wAmount_C, wAmount_S, wAmount_I, wAmount_CI, wAmount_MI, wGuid, wChipGuid, wIOUGuid,
		                                                     wUpdBy, wUpdDt, wRemark, wAuthBy, wCapitalType, wStatus)
		SELECT orgt.RowID, orgt.wCompNo, orgt.wCageCodeIn, orgt.wDate, orgt.wShift, orgt.wCurDateTime, orgt.wAgentCodeIn, orgt.wTranType, orgt.wActionType, orgt.wType,
		    orgt.wCurrCode, orgt.wRatio, orgt.wAmount, orgt.wAmount_C, orgt.wAmount_S, orgt.wAmount_I, orgt.wAmount_CI, orgt.wAmount_MI, orgt.wGuid, orgt.wChipGuid, orgt.wIOUGuid,
		    orgt.wUpdBy, orgt.wUpdDt, orgt.wRemark, orgt.wAuthBy, orgt.wCapitalType, orgt.wStatus
		FROM #sDataSet_SetTelebetAgentWalletTran newt
		INNER JOIN telb.eTelebetAgentWalletTran orgt ON orgt.RowID = newt.RowID
		WHERE newt.RecordState IN ('U','D')
        		
        IF EXISTS ( SELECT  1
                    FROM    #sDataSet_SetTelebetAgentWalletTran
					WHERE   RecordState = 'I' )
            BEGIN
				-- Set RowID by Sequence
				UPDATE #sDataSet_SetTelebetAgentWalletTran
				SET RowID = 0 WHERE RecordState = 'I';

				SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetTelebetAgentWalletTran

				WHILE @sCurrIndex <= @sRecCount BEGIN
						IF EXISTS ( SELECT 1 FROM #sDataSet_SetTelebetAgentWalletTran
									WHERE RecordState = 'I' AND wRowNum = @sCurrIndex)
						BEGIN
							EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
							UPDATE #sDataSet_SetTelebetAgentWalletTran
							SET RowID = @sRowID WHERE wRowNum = @sCurrIndex
						END
					SET @sCurrIndex = @sCurrIndex + 1;
				END	

                INSERT  INTO [telb].[eTelebetAgentWalletTran]
                        ( RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wAgentCodeIn, wTranType, wActionType, wType, wCurrCode, wRatio, wAmount, wAmount_C, wAmount_S, wAmount_I, wAmount_CI, wAmount_MI, wGuid, wChipGuid, wIOUGuid, wUpdBy, wUpdDt, wRemark, wAuthBy, wCapitalType, wStatus)
                        SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wAgentCodeIn, wTranType, wActionType, wType, wCurrCode, wRatio, wAmount, wAmount_C, wAmount_S, wAmount_I, wAmount_CI, wAmount_MI, wGuid, wChipGuid, wIOUGuid, wUpdBy, ISNULL(wUpdDt,@sNow), wRemark, wAuthBy, wCapitalType, wStatus FROM #sDataSet_SetTelebetAgentWalletTran
						WHERE   RecordState = 'I';
            END;
			
        IF EXISTS ( SELECT  1
                    FROM    #sDataSet_SetTelebetAgentWalletTran
					WHERE RecordState = 'U' )
            BEGIN
                UPDATE tawt_t SET wCompNo = tmp.wCompNo, wCageCodeIn = tmp.wCageCodeIn, wDate = tmp.wDate, wShift = tmp.wShift, wCurDateTime = tmp.wCurDateTime, wAgentCodeIn = tmp.wAgentCodeIn, wTranType = tmp.wTranType, wActionType = tmp.wActionType, wType = tmp.wType, wCurrCode = tmp.wCurrCode, wRatio = tmp.wRatio, wAmount = tmp.wAmount, wAmount_C = tmp.wAmount_C, wAmount_S = tmp.wAmount_S, wAmount_I = tmp.wAmount_I, wAmount_CI = tmp.wAmount_CI, wAmount_MI = tmp.wAmount_MI, wGuid = tmp.wGuid, wChipGuid = tmp.wChipGuid, wIOUGuid = tmp.wIOUGuid, wUpdBy = tmp.wUpdBy, wUpdDt = @sNow, wRemark = tmp.wRemark, wAuthBy = tmp.wAuthBy, wCapitalType = tmp.wCapitalType, wStatus = tmp.wStatus FROM [telb].[eTelebetAgentWalletTran] tawt_t INNER JOIN #sDataSet_SetTelebetAgentWalletTran tmp ON tawt_t.RowID = tmp.RowID					
                WHERE tmp.RecordState = 'U';
            END;

        IF EXISTS ( SELECT  1
                    FROM #sDataSet_SetTelebetAgentWalletTran
					WHERE RecordState = 'D' )
            BEGIN			
                --;THROW 70002, 'Deleted operation is not allowed', 1;
				UPDATE  tawt_t
                SET     wStatus = 'X' ,
                        wUpdDt = @sNow
                FROM    [telb].[eTelebetAgentWalletTran] tawt_t
                        INNER JOIN #sDataSet_SetTelebetAgentWalletTran tmp ON tawt_t.RowID = tmp.RowID
                WHERE   tmp.RecordState = 'D';
            END;

		SELECT @pOrgXML = (SELECT orgt.RowID, orgt.wCompNo, orgt.wCageCodeIn, orgt.wAgentCodeIn, orgt.wTranType,
								  orgt.wActionType, orgt.wType, orgt.wCurrCode, orgt.wRatio, orgt.wAmount, orgt.wAmount_C, 
								  orgt.wAmount_S, orgt.wAmount_I, orgt.wAmount_CI, orgt.wAmount_MI, orgt.wStatus
						FROM #sDataSet_SetTelebetAgentWalletTran newt
						INNER JOIN #sDataSet_SetTelebetAgentWalletTranOrg orgt ON orgt.RowID = newt.RowID
						WHERE (newt.RecordState = 'U' AND (newt.wStatus = 'C' OR orgt.wStatus = 'C') AND orgt.RowID IS NOT NULL) OR
							  (newt.RecordState = 'D' AND orgt.wStatus = 'C' AND orgt.RowID IS NOT NULL)
						FOR XML RAW('Record'), ROOT('DataSet'));
			
		SELECT @pNewXML = (SELECT newt.RowID, newt.wCompNo, newt.wCageCodeIn, newt.wAgentCodeIn, newt.wTranType,
								  newt.wActionType, newt.wType, newt.wCurrCode, newt.wRatio, newt.wAmount, newt.wAmount_C, 
								  newt.wAmount_S, newt.wAmount_I, newt.wAmount_CI, newt.wAmount_MI, newt.wStatus, newt.RecordState
						FROM #sDataSet_SetTelebetAgentWalletTran newt
						LEFT JOIN #sDataSet_SetTelebetAgentWalletTranOrg orgt ON orgt.RowID = newt.RowID
						WHERE (newt.RecordState = 'I' AND newt.wStatus = 'C') OR
							  (newt.RecordState = 'U' AND (newt.wStatus = 'C' OR orgt.wStatus = 'C') AND orgt.RowID IS NOT NULL) OR
							  (newt.RecordState = 'D' AND orgt.wStatus = 'C' AND orgt.RowID IS NOT NULL)
						FOR XML RAW('Record'), ROOT('DataSet'));           

		--SELECT @pOrgXML AS wOrgXML, @pNewXML AS wNewXML

		EXEC telb.RecalTelebetAgentWalletBal @pOrgXML = @pOrgXML,
		    @pNewXML = @pNewXML,
		    @pMainCompNo = @pMainCompNo,
		    @pTestMode = @pTestMode,
		    @pNonceToken = @pNonceToken,
		    @pErrCode = @pErrCode OUTPUT,
		    @pErrMsg = @pErrMsg OUTPUT

	    --OP#22095 好E投錢包轉碼比例， 即是清空錢包和清空客人錢包點數的時候需要重新計算轉碼比例，做法是加一pair wActionType IN ('RESET_CASH_IN','RESET_WALLET')數據來平 wActionType = 'CASH_IN' AND wType = 'CAPITAL'
		IF ISNULL(@pErrMsg,'') = ''
		BEGIN
			;WITH cteTelebetAgentWalletTran AS(
				SELECT newt.wAgentCodeIn, newt.wCurrCode, newt.wRatio
				FROM #sDataSet_SetTelebetAgentWalletTran newt
				LEFT JOIN #sDataSet_SetTelebetAgentWalletTranOrg orgt ON orgt.RowID = newt.RowID
				WHERE (newt.RecordState = 'I' AND newt.wStatus = 'C') OR --因為暫時不會有一次提取多條記錄，所以暫時用這種寫法
					(newt.RecordState = 'U' AND (newt.wStatus = 'C' OR orgt.wStatus = 'C') AND orgt.RowID IS NOT NULL) OR
					(newt.RecordState = 'D' AND orgt.wStatus = 'C' AND orgt.RowID IS NOT NULL) AND
					newt.wActionType = 'CASH_OUT'--目前暫時只是提點的時候才會導致錢包清空
			),cteTelebetAgentWalletBal AS(--穫取錢包清空的記錄
				SELECT ctawt.wAgentCodeIn, ctawt.wCurrCode, ctawt.wRatio
				FROM cteTelebetAgentWalletTran ctawt
				INNER JOIN telb.eTelebetAgentWalletBal etawb ON etawb.wAgentCodeIn = ctawt.wAgentCodeIn AND etawb.wCurrCode = ctawt.wCurrCode AND etawb.wRatio = ctawt.wRatio
				GROUP BY ctawt.wAgentCodeIn, ctawt.wCurrCode, ctawt.wRatio
				HAVING SUM(etawb.wAmount) = 0 
			),cteGameHisWinLoss AS( --穫取場面輸贏數，參考sp:[telb].[GetTelebetAgentWalletBalByAgentCodeIn]
				SELECT ett.wSessionID, ett.wAgentCodeIn, ett.wRatio, ett.wCurrCode 
				FROM dbo.eTelebetTran ett
				INNER JOIN cteTelebetAgentWalletBal ctawb ON ctawb.wAgentCodeIn = ett.wAgentCodeIn AND ctawb.wCurrCode = ett.wCurrCode AND ctawb.wRatio = ett.wRatio
				WHERE ett.wStatus = 'O' AND
					  ett.wSessionID > 0
				GROUP BY ett.wSessionID, ett.wAgentCodeIn, ett.wRatio, ett.wCurrCode 
			),cteWinLoss AS (
				SELECT eebgh.wSessionID, SUM(eebgh.wWinlossAmt) AS wWinLoss
				FROM cteGameHisWinLoss ghw
				INNER JOIN telb.eEasyBetGameHist eebgh ON eebgh.wSessionID = ghw.wSessionID
				WHERE eebgh.wTranType = 'BH'
				GROUP BY eebgh.wSessionID
			),cteTelebetAmt AS (
				SELECT ett.wSessionID,
				SUM(CASE WHEN ettd.wType = 'FUND_IN' THEN 1 ELSE - 1 END * ettd.wAmount) AS wAmount
				FROM cteGameHisWinLoss ghw
				INNER JOIN dbo.eTelebetTran ett ON ett.wSessionID = ghw.wSessionID
				INNER JOIN dbo.eTelebetTranDtl ettd ON ettd.wTelebetTranRid = ett.RowID
				WHERE wtype IN ('FUND_IN', 'FUND_OUT')
				GROUP BY ett.wSessionID
			),cteTelebetOutAmount AS( --穫取客人錢包點數
				SELECT ghw.wAgentCodeIn, ghw.wCurrCode, ghw.wRatio, SUM(ISNULL(cw.wWinLoss,0) + ISNULL(ct.wAmount,0)) AS wOutAmount
				FROM cteGameHisWinLoss ghw
				LEFT JOIN cteWinLoss cw ON cw.wSessionID = ghw.wSessionID
				LEFT JOIN cteTelebetAmt ct ON ct.wSessionID = ghw.wSessionID
				GROUP BY ghw.wAgentCodeIn, ghw.wCurrCode, ghw.wRatio
			),cteTelebetOnPlace AS ( --還存在在場客人，不清空比例
				SELECT ett.wAgentCodeIn, ett.wRatio, ett.wCurrCode, COUNT(1) AS wOnPlaceCnt
				FROM dbo.eTelebetTran ett
				INNER JOIN cteTelebetAgentWalletBal ctawb ON ctawb.wAgentCodeIn = ett.wAgentCodeIn AND ctawb.wCurrCode = ett.wCurrCode AND ctawb.wRatio = ett.wRatio
				WHERE ett.wSysStage <> '209'
				GROUP BY ett.wAgentCodeIn, ett.wRatio, ett.wCurrCode 
			),cteTelebetAgentWalletEmpty AS( --錢包餘點和客人錢包點數都清空
				SELECT ctawb.wAgentCodeIn, ctawb.wCurrCode, ctawb.wRatio
				FROM cteTelebetAgentWalletBal ctawb
				LEFT JOIN cteTelebetOutAmount ctoa ON ctoa.wAgentCodeIn = ctawb.wAgentCodeIn AND ctoa.wCurrCode = ctawb.wCurrCode AND ctoa.wRatio = ctawb.wRatio
				LEFT JOIN cteTelebetOnPlace ctop ON ctop.wAgentCodeIn = ctawb.wAgentCodeIn AND ctop.wCurrCode = ctawb.wCurrCode AND ctop.wRatio = ctawb.wRatio
				WHERE ISNULL(ctoa.wOutAmount,0) = 0 AND 
					  ISNULL(ctop.wOnPlaceCnt,0) = 0
			)
			INSERT INTO #sDataSet_ResetTemp --已經清空的錢包
			(
			    wAgentCodeIn,
			    wCurrCode,
			    wRatio
			)
			SELECT ctawe.wAgentCodeIn, ctawe.wCurrCode, ctawe.wRatio
			FROM cteTelebetAgentWalletEmpty ctawe


			DECLARE @sAgentCodeInTemp VARCHAR(14), 
					@sCurrCodeTemp VARCHAR(3), 
					@sRatioTemp NUMERIC

			--pair去平數據
			DECLARE @sCapitalTypeTable TABLE(
				wTranType VARCHAR(2),
				wActionType VARCHAR(20),
				wType VARCHAR(20)
			)

			INSERT INTO @sCapitalTypeTable(wTranType,wActionType,wType)
			VALUES('CR', 'RESET_CASH_IN', 'CAPITAL'),
				  ('CS', 'RESET_WALLET','CAPITAL')

			SET @sCurrIndex = 1
			SET @sRecCount = 0
			SELECT @sRecCount = COUNT(*) FROM #sDataSet_ResetTemp

			WHILE @sCurrIndex <= @sRecCount BEGIN
				SELECT @sAgentCodeInTemp = dsrt.wAgentCodeIn,
					   @sCurrCodeTemp = dsrt.wCurrCode,
					   @sRatioTemp = dsrt.wRatio
				FROM #sDataSet_ResetTemp dsrt
				WHERE dsrt.wRowNum = @sCurrIndex
				
				;WITH cteCashInBal AS(
					SELECT etawb.wAgentCodeIn, etawb.wCurrCode, etawb.wRatio,
						   SUM(etawb.wAmount) AS wAmount, SUM(etawb.wAmount_C) AS wAmount_C,
						   SUM(etawb.wAmount_S) AS wAmount_S, SUM(etawb.wAmount_I) AS wAmount_I,
						   SUM(etawb.wAmount_CI) AS wAmount_CI, SUM(etawb.wAmount_MI) AS wAmount_MI
					FROM telb.eTelebetAgentWalletBal etawb
					WHERE etawb.wAgentCodeIn = @sAgentCodeInTemp AND
					  etawb.wCurrCode = @sCurrCodeTemp AND
					  etawb.wRatio = @sRatioTemp AND
					  etawb.wActionType IN ('CASH_IN','RESET_CASH_IN') AND
					  etawb.wType = 'CAPITAL'
					GROUP BY etawb.wAgentCodeIn, etawb.wCurrCode, etawb.wRatio
				),cteAgentWalletTranReset AS(
					SELECT TOP 1 --只取一條是為了不重複
						newt.wCompNo,
						newt.wCageCodeIn,
						newt.wDate,
						newt.wShift,
						newt.wCurDateTime,
						newt.wAgentCodeIn,
						newt.wCurrCode,
						newt.wRatio,
						ISNULL(ccib.wAmount,0) AS wAmount,
						ISNULL(ccib.wAmount_C,0) AS wAmount_C,
						ISNULL(ccib.wAmount_S,0) AS wAmount_S,
						ISNULL(ccib.wAmount_I,0) AS wAmount_I,
						ISNULL(ccib.wAmount_CI,0) AS wAmount_CI,
						ISNULL(ccib.wAmount_MI,0) AS wAmount_MI,
						newt.wUpdBy,
						newt.wUpdDt,
						newt.wAuthBy
					FROM #sDataSet_SetTelebetAgentWalletTran newt
					LEFT JOIN cteCashInBal ccib ON ccib.wAgentCodeIn = newt.wAgentCodeIn AND ccib.wCurrCode = newt.wCurrCode AND ccib.wRatio = newt.wRatio
					WHERE newt.wAgentCodeIn = @sAgentCodeInTemp AND
						  newt.wCurrCode = @sCurrCodeTemp AND
						  newt.wRatio = @sRatioTemp AND
						  newt.wActionType = 'CASH_OUT'
				)	
				INSERT INTO #sDataSet_SetTelebetAgentWalletTranReset
				(
					RowID,
					wCompNo,
					wCageCodeIn,
					wDate,
					wShift,
					wCurDateTime,
					wAgentCodeIn,
					wTranType,
					wActionType,
					wType,
					wCurrCode,
					wRatio,
					wAmount,
					wAmount_C,
					wAmount_S,
					wAmount_I,
					wAmount_CI,
					wAmount_MI,
					wGuid,
					wChipGuid,
					wIOUGuid,
					wUpdBy,
					wUpdDt,
					wRemark,
					wAuthBy,
					wCapitalType,
					wStatus,
					RecordState
				)
				SELECT 0 AS RowID,
					awtr.wCompNo,
					awtr.wCageCodeIn,
					awtr.wDate,
					awtr.wShift,
					awtr.wCurDateTime,
					awtr.wAgentCodeIn,
					ctt.wTranType,
					ctt.wActionType,
					ctt.wType,
					awtr.wCurrCode,
					awtr.wRatio,
					awtr.wAmount,
					awtr.wAmount_C,
					awtr.wAmount_S,
					awtr.wAmount_I,
					awtr.wAmount_CI,
					awtr.wAmount_MI,
					'' AS wGuid,
					'' AS wChipGuid,
					'' AS wIOUGuid,
					awtr.wUpdBy,
					awtr.wUpdDt,
					'' AS wRemark,
					awtr.wAuthBy,
					'' AS wCapitalType,
					'C' AS wStatus,
					'I' AS RecordState
				FROM cteAgentWalletTranReset awtr
				INNER JOIN @sCapitalTypeTable ctt ON 1 = 1


				SET @sCurrIndex = @sCurrIndex + 1;
			END	

			IF EXISTS(SELECT 1 FROM #sDataSet_SetTelebetAgentWalletTranReset ds)
			BEGIN
				SET @sCurrIndex = 1
				SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetTelebetAgentWalletTranReset

				WHILE @sCurrIndex <= @sRecCount 
				BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					UPDATE #sDataSet_SetTelebetAgentWalletTranReset
					SET RowID = @sRowID WHERE wRowNum = @sCurrIndex

					SET @sCurrIndex = @sCurrIndex + 1;
				END	

                INSERT INTO [telb].[eTelebetAgentWalletTran]( RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wAgentCodeIn, wTranType, wActionType, wType, wCurrCode, wRatio, wAmount, wAmount_C, wAmount_S, wAmount_I, wAmount_CI, wAmount_MI, wGuid, wChipGuid, wIOUGuid, wUpdBy, wUpdDt, wRemark, wAuthBy, wCapitalType, wStatus)
                SELECT RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wAgentCodeIn, wTranType, wActionType, wType, wCurrCode, wRatio, wAmount, wAmount_C, wAmount_S, wAmount_I, wAmount_CI, wAmount_MI, wGuid, wChipGuid, wIOUGuid, wUpdBy, ISNULL(wUpdDt,@sNow), wRemark, wAuthBy, wCapitalType, wStatus 
				FROM #sDataSet_SetTelebetAgentWalletTranReset
				WHERE   RecordState = 'I';

				--需要recal eTelebetAgentWalletBal
				SET @pOrgXML = NULL
				SELECT @pNewXML = (SELECT newt.RowID, newt.wCompNo, newt.wCageCodeIn, newt.wAgentCodeIn, newt.wTranType,
								newt.wActionType, newt.wType, newt.wCurrCode, newt.wRatio, newt.wAmount, newt.wAmount_C, 
								newt.wAmount_S, newt.wAmount_I, newt.wAmount_CI, newt.wAmount_MI, newt.wStatus, newt.RecordState
					FROM #sDataSet_SetTelebetAgentWalletTranReset newt
					WHERE RecordState = 'I'
					FOR XML RAW('Record'), ROOT('DataSet'));           

				EXEC telb.RecalTelebetAgentWalletBal @pOrgXML = @pOrgXML,
					@pNewXML = @pNewXML,
					@pMainCompNo = @pMainCompNo,
					@pTestMode = @pTestMode,
					@pNonceToken = @pNonceToken,
					@pErrCode = @pErrCode OUTPUT,
					@pErrMsg = @pErrMsg OUTPUT
			END
		END

        IF @sBeginTranCount = 0
            AND @@trancount > 0
            BEGIN
                IF @pTestMode = 1
					ROLLBACK;
				ELSE
					COMMIT;
            END;

		-- Return RowID List
		IF @pRtnTable = 'Y'
		BEGIN
			SELECT  RowID
			FROM #sDataSet_SetTelebetAgentWalletTran;
		END;
    END TRY
    BEGIN CATCH
        DECLARE @sErrorNum INT ,
            @sCatchErrorMessage NVARCHAR(4000) ,
            @xstate INT ,
            @sProcedureName VARCHAR(100) ,
            @sRtnCodeLog INT ,
            @sErrMessageLog NVARCHAR(4000);
        
        SET @sErrorNum = ERROR_NUMBER();
		SET @pErrCode = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0
            BEGIN
                SET @pErrCode = 70001;
            END;

        SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);

        IF @sBeginTranCount = 0
            BEGIN
                IF @xstate != 0
                    ROLLBACK;

                -- Write Log
				EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName,
					@pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
            END;
        ELSE
            THROW;             			
                              
    END CATCH;

    EXEC sp_xml_removedocument @sDocHandle;

    IF OBJECT_ID('tempdb..#sDataSet_SetTelebetAgentWalletTran') IS NOT NULL
        DROP TABLE #sDataSet_SetTelebetAgentWalletTran;
	IF OBJECT_ID('tempdb..#sDataSet_SetTelebetAgentWalletTranOrg') IS NOT NULL
        DROP TABLE #sDataSet_SetTelebetAgentWalletTranOrg;
	IF OBJECT_ID('tempdb..#sDataSet_ResetTemp') IS NOT NULL
        DROP TABLE #sDataSet_ResetTemp;
	IF OBJECT_ID('tempdb..#sDataSet_SetTelebetAgentWalletTranReset') IS NOT NULL
        DROP TABLE #sDataSet_SetTelebetAgentWalletTranReset;
END;
GO
