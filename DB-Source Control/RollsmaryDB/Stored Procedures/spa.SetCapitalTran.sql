SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****162- eCapitalTran ****/
CREATE PROCEDURE [spa].[SetCapitalTran]
	(
	--2019-10-31,OP#32175,股本有變動時即时更新Agent級別
	--2019-11-28,OP#32175, OP#34846 用於計算尊華會升降級, FEATURE [新會籍] 尊悅條件更新，原本調用spa.DailyAgentAccountTypeUpDownV4計算升降級,現改爲spa.ImmediatelyAgentAccountTypeUpDownV4
	--2019-12-02 OP#32175, OP#34846 更新調用 ImmediatelyAgentAccountTypeUpDownV4 Format  &  Fix 中文 & UpdDataTableRid
	--2019-12-04_11:55:16 調用ImmediatelyAgentAccountTypeUpDownV4 UpdDataAction改爲 CHANGE_CAPITAL
	    @pXML		    XML,
	    @pActionType	CHAR(1), -- I/U/D
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
		@pRtnTable		CHAR(1),		-- Y | N
	    @pRtnRowID		BIGINT = 0 OUTPUT,
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE										

	        @sThisTableName				VARCHAR(50) = 'eCapitalTran', -- For RowID
	    	@sBeginTranCount			INT = 0,
	        @sRecCount					INT = 0,
	        @sRuningIndex				INT = 1,
	        @sRowID						BIGINT = 0,
	        @sDocHandle					INT,
			@sErrorCnt					INT = 0,		--For Checking

			@sCreditTranInsertXml		XML,
			@sCreditTranUpdateXml		XML,

			@dXmlRowId					BIGINT,
			@dAgentLineGrp				nvarchar(10),
			@sAgentCodeIn 				varchar(14),
			@dAgentCodeIn 				varchar(14),
			@sRtnRowID					BIGINT = 0,
			@sNow						DATETIME2(7) ,
			@sShareDate					DATE = NULL,
			@sCapitalTranXmlNew			XML, --TranLog
			@sCapitalTranXmlOrg			XML  --TranLog
			
		DECLARE -- for update wIsDirectCreditAcc
			--@sCapitalAmt				DECIMAL(18, 4), 
			@sIsDirectCreditAcc			CHAR(1) = 'N',
			--@sShareLevel				INT,
			--@sShareGrp					NVARCHAR(10),
			--@sType						VARCHAR(50),
			--@sAgentLevel				INT,
			@sIOUContractNo				VARCHAR(50)
			
		DECLARE @sIOURefNo varchar(15)

	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )

		Create table #sAgentSet
		(
			wAgentCodeIn varchar(14)
		);

	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
		SET @sNow = dbo.fnUTC8Now()

	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	    --  eCapitalTran
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	        *
	    INTO
	    	#sDataSet_SetCapitalTran
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
		RowID bigint,wCompNo int,wCageCodeIn varchar(14),wCounter VARCHAR(2),wDate date,wCurDateTime datetime2(7),
	                    wShift char(1),wOrgDate datetime2(7),wTranType char(2),wAgentCodeIn varchar(14),wDepositor nvarchar(50),
	                    wRefNo varchar(15),wChipCode varchar(10),wAmount numeric(18, 6),wAmount_ToNew numeric(18, 6),wDayIssueInterest smallint,
	                    wType char(1),wSysRemark nvarchar(1500),wRemark nvarchar(1500),wStatus char(1),wLastSettleDate date,wTotSetAmt numeric(18, 6),
	                    wGrpTotAmt numeric(18, 6),wPeriodCodeIn varchar(14),wPrtPage int,wPrtRow int,wLinkRefNo varchar(15),
	                    wGuid varchar(30),wUpdBy bigint,wUpdDt datetime2(7),wIsInternal char(1),wIsInterest char(1),
	                    wInterestYearMth char(6),wAuthBy bigint,wCustomerRid bigint,wRate numeric(7, 4),wIsIncludeCredit char(1),
	                    wVoidRid bigint,wIsVoid char(1),wIOURid bigint,wIOUType varchar(10),wIOURefNo varchar(15),
	                    wFreezeType varchar(10),wOperateRefNo varchar(20),wForeignRefNo varchar(20),wForeignTourNo varchar(20),wCurrCode char(3),
	                    wFxRate numeric(12, 6),wAmountHKD numeric(18, 6),wAmount_ToNewHKD numeric(18, 6),wTotSetAmtHKD numeric(18, 6),wGrpTotAmtHKD numeric(18, 6),
	                    wToken varchar(40),wMType varchar(10),wBPlayRefNo varchar(20),wFBPlayRefNo varchar(20),wTelbSessionID varchar(50), 
						wTelebetRid BIGINT, wTelebetSessionID BIGINT, wCustExternalRollDtlRowID BIGINT, wMIType VARCHAR(20), wEstUnHoldDate DATE
	    )

	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...

	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
            IF @pActionType = 'I' BEGIN
				-- 修正Client 端 Date, Shift, Period 不正確問題
				UPDATE
                	ds
                SET
                	wCurDateTime = DATEADD(millisecond, ISNULL(ds.RowID,0), dbo.fnUTC8Now()),
                	wPeriodCodeIn = sp.wPeriodCodeIn,
                    wDate = cs.wDate,
                    wShift = cs.wShift
       			FROM
                	#sDataSet_SetCapitalTran ds
                INNER JOIN
                	eCompShift cs (NOLOCK) ON ds.wCompNo = cs.wCompNo AND ds.wCageCodeIn = cs.wCageCodeIn AND cs.wComplete = 0
                INNER JOIN
                	mSettlePeriod sp (NOLOCK) ON cs.wDate BETWEEN sp.wStartDate AND sp.wEndDate AND sp.wCompNo = ds.wCompNo AND sp.wCageCodeIn = ds.wCageCodeIn
                WHERE
                	ds.wDate != cs.wDate OR ds.wShift != cs.wShift OR ds.wPeriodCodeIn != sp.wPeriodCodeIn

				-- Checking
				IF (SELECT COUNT(1) FROM #sDataSet_SetCapitalTran WHERE wType = 'F' AND wTranType = 'CS') > 0
				BEGIN
					IF (
					SELECT count(1)
					FROM #sDataSet_SetCapitalTran data
					LEFT JOIN dbo.mAgentIOU mai
						ON data.wIOURefNo = mai.wRefNo
					WHERE wType = 'F'
						AND data.wTranType = 'CS'
						AND data.wAmount > (mai.wOutstanding - mai.wFreezeAmt)) > 0
					BEGIN
						SET @pErrCode = 10002001
						RAISERROR ('The marker outstanding amount smaller than freeze amount ', 16, 1);
					END

				END	

				-- 月息單已被提取
				IF (SELECT COUNT(1) FROM #sDataSet_SetCapitalTran WHERE wType = 'M' AND wTranType = 'CR') > 0
				BEGIN
					IF (
					SELECT count(1)
					FROM #sDataSet_SetCapitalTran data
					INNER JOIN eCapitalTran ct
						ON data.wRefNo = ct.wRefNo
					WHERE ct.wType = 'M'
						AND ct.wTranType = 'CS'
						AND ct.wStatus = 'C') = 1
					BEGIN
						SET @pErrCode = 10002002
						RAISERROR (N'月息單已被提取', 16, 1);
					END 
				END 

				-- 凍結存款單已被提取
				IF (SELECT COUNT(1) FROM #sDataSet_SetCapitalTran WHERE wType = 'H' AND wTranType = 'CR') > 0
				BEGIN
					IF (
					SELECT count(1)
					FROM #sDataSet_SetCapitalTran data
					INNER JOIN eCapitalTran ct
						ON data.wRefNo = ct.wRefNo
					WHERE ct.wType = 'H'
						AND ct.wTranType = 'CS'
						AND ct.wStatus = 'C') = 1
					BEGIN
						SET @pErrCode = 10002003
						RAISERROR (N'凍結存款單已被提取', 16, 1);
					END 

					IF (
					SELECT count(1)
					FROM #sDataSet_SetCapitalTran data
					INNER JOIN eCapitalTran ct
						ON data.wRefNo = ct.wRefNo
					WHERE ct.wType = 'H'
						AND ct.wTranType = 'CS'
						AND data.wCurrCode != ct.wCurrCode) = 1
					BEGIN
						SET @pErrCode = 10002004
						RAISERROR (N'解凍貨幣不正確', 16, 1);
					END 
										
					IF (
					SELECT count(1)
					FROM #sDataSet_SetCapitalTran data
					INNER JOIN eCapitalTran ct
						ON data.wRefNo = ct.wRefNo
					INNER JOIN dbo.mUsr mu 
						ON data.wUpdBy = mu.RowID
					INNER JOIN dbo.mUsr mu2
						ON ct.wUpdBy = mu2.RowID
					WHERE ct.wType = 'H'
						AND ct.wTranType = 'CS'
						AND mu.wDept != mu2.wDept) = 1
					BEGIN
						SET @pErrCode = 10002009
						RAISERROR (N'經手人部門不符', 16, 1);
					END 
				END 

				IF (SELECT COUNT(1) FROM #sDataSet_SetCapitalTran WHERE wType = 'F' AND wTranType = 'CR') > 0
				BEGIN
					IF (
					SELECT count(1)
					FROM #sDataSet_SetCapitalTran data
					INNER JOIN eCapitalTran ct
						ON data.wRefNo = ct.wRefNo
					WHERE ct.wType = 'F'
						AND ct.wTranType = 'CS'
						AND ct.wStatus = 'C') = 1
					BEGIN
						SET @pErrCode = 10002003
						RAISERROR (N'凍結借貸單已被提取', 16, 1);
					END 

					IF (
					SELECT count(1)
					FROM #sDataSet_SetCapitalTran data
					INNER JOIN eCapitalTran ct
						ON data.wRefNo = ct.wRefNo
					WHERE ct.wType = 'F'
						AND ct.wTranType = 'CS'
						AND data.wCurrCode != ct.wCurrCode) = 1
					BEGIN
						SET @pErrCode = 10002004
						RAISERROR (N'解凍貨幣不正確', 16, 1);
					END 

				END 

				-- 股本金額不足
				IF (SELECT COUNT(1) FROM #sDataSet_SetCapitalTran WHERE wType IN ('S','C') AND wTranType = 'CR') > 0
				BEGIN  
				            
					IF (
					SELECT count(1)
					FROM #sDataSet_SetCapitalTran data
					INNER JOIN mAgentBal ab
						ON data.wCompNo = ab.wCompNo
						AND data.wCurrCode = ab.wCurrCode
						AND data.wAgentCodeIn = ab.wAgentCodeIn
					WHERE data.wAmount > CASE WHEN data.wType = 'S' THEN ab.wCapitalAmt ELSE ab.wForeignCapitalAmt END) > 0
					BEGIN
						SET @pErrCode = 10002005
						RAISERROR (N'股本金額不足', 16, 1);
					END  
					                  
				END

				-- 股本存入日期不能少於之前存入日期
				IF (SELECT COUNT(1) FROM #sDataSet_SetCapitalTran WHERE wType IN ('S','C') AND wTranType = 'CS') > 0
				BEGIN  				

					SET @sErrorCnt = 0

					;WITH cteMaxOrgDate AS (
						SELECT ds.wAgentCodeIn, ISNULL(MAX(ct.wOrgDate) , DATEADD(YEAR,-100,GETDATE())) AS wOrgDate
						FROM dbo.eCapitalTran ct 
						INNER JOIN #sDataSet_SetCapitalTran ds 
						ON ct.wAgentCodeIn = ds.wAgentCodeIn
						AND ct.wType = ds.wType
						AND ct.wCurrCode = ds.wCurrCode
						GROUP BY ds.wAgentCodeIn
					)
										 
					SELECT @sErrorCnt = COUNT(1)
					FROM #sDataSet_SetCapitalTran data
					INNER JOIN cteMaxOrgDate od
					ON data.wAgentCodeIn = od.wAgentCodeIn
					AND  data.wOrgDate < od.wOrgDate
						
					IF	@sErrorCnt > 0
					BEGIN
						SET @pErrCode = 10002006
						RAISERROR (N'股本存入日期不能少於之前存入日期', 16, 1);
					END  

				END

				-- 團M - 不是外團戶口
				IF (SELECT COUNT(1) FROM #sDataSet_SetCapitalTran WHERE wType IN ('G')) > 0
				BEGIN  	
					
					SET @sErrorCnt = 0

					SELECT @sErrorCnt = COUNT(1) FROM #sDataSet_SetCapitalTran ds
						INNER JOIN dbo.mAgentExt mae 
						ON ds.wAgentCodeIn = mae.wAgentCodeIn
						AND mae.wIsExtGrp = 'N'

					IF	@sErrorCnt > 0
					BEGIN
						SET @pErrCode = 10002007
						RAISERROR (N'該戶口不是外團 - 不能使用團M', 16, 1);
					END  

				END
				
				-- 團M 額CHECKING - 提款大於團M 額
				IF (SELECT COUNT(1) FROM #sDataSet_SetCapitalTran WHERE wType IN ('G') AND wTranType = 'CR') > 0
				BEGIN  

					SET @sErrorCnt = 0
					
					--Get Currency Rate------------------------------------------------------
					--CREATE TABLE #tmpCurrRate
					--(
					--	wCurrCode VARCHAR(3),
					--	wCName NVARCHAR(30),
					--	wEName VARCHAR(30),
					--	wFxRate DECIMAL(18,6),
					--	wFxRateDivide DECIMAL(18,6),
					--	wFxRate_Mth DECIMAL(18,6),
					--	wFxRateDivide_Mth DECIMAL(18,6),
					--	wToCurrCode VARCHAR(3),
					--	wCurrCodeAvailable CHAR(1)
					--)

					--INSERT INTO #tmpCurrRate        
					--exec [spq].[GetCurrList] '', 'HKD', '', ''
					
					-------------------------------------------------------------------------

					;WITH cte_CurrRate AS (
						SELECT fgcla.wCurrCode,
							   fgcla.wCName,
							   fgcla.wEName,
							   fgcla.wFxRate,
							   fgcla.wFxRateDivide,
							   fgcla.wFxRate_Mth,
							   fgcla.wFxRateDivide_Mth,
							   fgcla.wToCurrCode,
							   fgcla.wCurrCodeAvailable 
						FROM dbo.fnGetCurrList_All('', 'HKD', '', '') AS fgcla
					), cte_AgentCapital AS (
						SELECT ds.wAgentCodeIn , SUM(ds.wAmount * CASE WHEN ds.wTranType = 'CR' THEN -1 ELSE 1 END * cr.wFxRate) AS wAmount
						FROM #sDataSet_SetCapitalTran ds
						INNER JOIN cte_CurrRate cr 
						ON ds.wCurrCode = cr.wCurrCode
						GROUP BY ds.wAgentCodeIn 
					), cte_AgentBal AS (
						SELECT ds.wAgentCodeIn, ISNULL(SUM(mab.wGroupMarkerAmt * cr.wFxRate),0) AS wGroupMarkerAmt
						FROM  cte_AgentCapital ds
						LEFT JOIN dbo.mAgentBal mab 
						ON mab.wAgentCodeIn = ds.wAgentCodeIn
						INNER JOIN cte_CurrRate cr 
						ON mab.wCurrCode = cr.wCurrCode
						GROUP BY ds.wAgentCodeIn
					), cte_AgentCredit AS (
						SELECT ac.wAgentCodeIn, SUM(ISNULL(ect.wExtGrpCreditAmt,0) * cu.wFxRate) AS wExtGrpCreditAmt 
						FROM cte_AgentCapital ac
						LEFT JOIN dbo.eCreditTran ect 
						ON ac.wAgentCodeIn = ect.wAgentCodeIn
						AND ect.wStatus = 'O'
						INNER JOIN cte_CurrRate cu
						ON ect.wCurrCode = cu.wCurrCode						
						GROUP BY ac.wAgentCodeIn
					)

					SELECT @sErrorCnt = COUNT(1) 
					FROM cte_AgentCapital ac 
					LEFT JOIN cte_AgentBal ab
					ON ac.wAgentCodeIn = ab.wAgentCodeIn
					LEFT JOIN cte_AgentCredit acr
					ON ac.wAgentCodeIn = acr.wAgentCodeIn
					WHERE ISNULL(acr.wExtGrpCreditAmt,0) + ac.wAmount + ISNULL(ab.wGroupMarkerAmt,0) < 0 

					IF	@sErrorCnt > 0
					BEGIN
						SET @pErrCode = 10002008
						RAISERROR (N'提取金額已超出團M額', 16, 1);
					END  
				END


            END

	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END

			IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[eCapitalTran] WHERE RowID IN (SELECT RowID FROM #sDataSet_SetCapitalTran);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*

				/*

				--Void 提存單機制 (H,M)

				Void 存單
				多加一張 提單 	
				提存單同時MARK VOID

				Void 提單				
				多加一張 "負數" 提單
				原存單status = 'O'
				兩張提單同時MARK VOID

				*/

				IF (SELECT COUNT(*) FROM #sDataSet_SetCapitalTran WHERE wType IN ('S','C','G')) > 0
				BEGIN					
					UPDATE #sDataSet_SetCapitalTran SET wTranType = CASE WHEN wTranType = 'CS' THEN 'CR' ELSE 'CS' END									
				END              
				ELSE IF (SELECT COUNT(*) FROM #sDataSet_SetCapitalTran WHERE wType IN ('H','M','F')) > 0
				BEGIN
  
  					UPDATE ect SET
					ect.wStatus = 'O',
					ect.wAmount_ToNew = 0,
					ect.wAmount_ToNewHKD = 0,
					ect.wTotSetAmt = 0,
					ect.wTotSetAmtHKD = 0,
					ect.wLastSettleDate = NULL
					FROM dbo.eCapitalTran ect
					INNER JOIN #sDataSet_SetCapitalTran sds ON sds.wRefNo = ect.wRefNo
					WHERE ect.wTranType = 'CS'

  					UPDATE ct SET
					ct.wStatus = 'C' 
					,ct.wIsVoid = 'Y'
					FROM eCapitalTran ct
					INNER JOIN #sDataSet_SetCapitalTran Data 
					ON Data.RowID = ct.RowID 

					UPDATE #sDataSet_SetCapitalTran SET wTranType = 'CR', wAmount = wAmount * CASE WHEN wTranType = 'CR' THEN -1 ELSE 1 END , wStatus = 'C'	

					--program centre dtl
					IF EXISTS (SELECT 1 FROM #sDataSet_SetCapitalTran WHERE wType = 'H')
					BEGIN
						UPDATE pcd SET pcd.RecStatus = 'A'
						FROM sunerp.dbo.ProgramCentreDtl pcd 
						INNER JOIN #sDataSet_SetCapitalTran ds 
						ON pcd.RefNo = ds.wRefNo
						AND pcd.RefTable = 'eCapitalTran'
						AND pcd.RecType = 'HOLD' 
						AND pcd.RecStatus = 'T'
					END

				END   
	   --         SET @pErrCode = 1;
				--RAISERROR ('Deleted operation is not allowed', 16, 1);
	        END

            --update eCreditTran MthInterest
			IF @pActionType = 'I' OR @pActionType = 'D' BEGIN
				IF (SELECT COUNT(1) FROM #sDataSet_SetCapitalTran WHERE wType IN ('M','S','C')) > 0
				BEGIN
					SELECT @sRecCount = COUNT(*), @sRuningIndex = 1 FROM #sDataSet_SetCapitalTran
					WHILE @sRuningIndex <= @sRecCount BEGIN
						-- Update when eCreditTran Exist
						IF (SELECT COUNT(*) 
								FROM eCreditTran ct 
								INNER JOIN #sDataSet_SetCapitalTran ds 
								ON ct.wAgentCodeIn = ds.wAgentCodeIn
								AND ct.wCurrCode = ds.wCurrCode
								AND ct.wStatus = 'O'
								WHERE wRowNum = @sRuningIndex
								) > 0
						BEGIN
					
							SET @sShareDate = (	SELECT ct.wShareDate FROM eCreditTran ct 
												LEFT JOIN #sDataSet_SetCapitalTran ds 
												ON ct.wAgentCodeIn = ds.wAgentCodeIn
												AND ct.wCurrCode = ds.wCurrCode
												AND ct.wStatus = 'O'
												WHERE wRowNum = @sRuningIndex )
							IF (SELECT COUNT(1) FROM #sDataSet_SetCapitalTran WHERE wType IN ('S')) > 0 BEGIN
									IF (SELECT COUNT(1) FROM eCreditTran ct 
											INNER JOIN #sDataSet_SetCapitalTran ds 
											ON ct.wAgentCodeIn = ds.wAgentCodeIn
											AND ct.wCurrCode = ds.wCurrCode
											AND ct.wStatus = 'O' AND ct.wCurrCode = 'HKD' AND ct.wCapitalAmt = 0
											WHERE wRowNum = @sRuningIndex) > 0 BEGIN
										SET @sShareDate = CASE WHEN  DATEPART(DAY,@sNow) <= 2 THEN @sNow ELSE CAST(YEAR(DATEADD(MONTH,1,@sNow)) AS VARCHAR(4)) + '-' + CAST(right('0'+ CAST(MONTH(DATEADD(MONTH,1,@sNow)) AS VARCHAR(2)),2)AS VARCHAR(2)) + '-01' END
									END 
									
									IF (SELECT SUM(ISNULL(ct.wCapitalAmt,0) + ISNULL(ds.wAmount,0) * CASE WHEN ds.wTranType = 'CS' THEN 1 ELSE -1 END)
											FROM eCreditTran ct 
											INNER JOIN #sDataSet_SetCapitalTran ds 
											ON ct.wAgentCodeIn = ds.wAgentCodeIn
											AND ct.wCurrCode = ds.wCurrCode
											AND ct.wStatus = 'O'
											WHERE ct.wCurrCode = 'HKD' AND wRowNum = @sRuningIndex
											--GROUP BY ct.wAgentCodeIn
											) = 0 
										
									BEGIN
										SET @sShareDate = NULL
									END 
								

							END
							
							IF (SELECT COUNT(1) FROM #sDataSet_SetCapitalTran WHERE wType IN ('C')) > 0 BEGIN
									IF (SELECT COUNT(1) FROM eCreditTran ct 
											INNER JOIN #sDataSet_SetCapitalTran ds 
											ON ct.wAgentCodeIn = ds.wAgentCodeIn
											AND ct.wCurrCode = ds.wCurrCode
											AND ct.wStatus = 'O' AND ct.wCurrCode = 'CNY' AND ct.wForeignCapitalAmt = 0
											WHERE wRowNum = @sRuningIndex) > 0 
									BEGIN
										SET @sShareDate = CASE WHEN  DATEPART(DAY,@sNow) <= 2 THEN @sNow ELSE CAST(YEAR(DATEADD(MONTH,1,@sNow)) AS VARCHAR(4)) + '-' + CAST(right('0'+ CAST(MONTH(DATEADD(MONTH,1,@sNow)) AS VARCHAR(2)),2)AS VARCHAR(2)) + '-01' END
									END 
									
									IF (SELECT SUM(ISNULL(ct.wForeignCapitalAmt,0) +  ISNULL(ds.wAmount,0) * CASE WHEN ds.wTranType = 'CS' THEN 1 ELSE -1 END)
											FROM eCreditTran ct 
											INNER JOIN #sDataSet_SetCapitalTran ds 
											ON ct.wAgentCodeIn = ds.wAgentCodeIn
											AND ct.wCurrCode = ds.wCurrCode
											AND ct.wStatus = 'O'
											WHERE ct.wCurrCode = 'CNY' AND wRowNum = @sRuningIndex
											--GROUP BY ct.wAgentCodeIn
											) = 0 
										
									BEGIN
										SET @sShareDate = NULL
									END 

							END
							

							SELECT @sCreditTranInsertXml = (
								SELECT 									
									ct.RowID,ct.wCompNo,ct.wCageCodeIn,	wCurDateTime = ds.wCurDateTime,	--wCurDateTime = @sNow,									
									ct.wAgentCodeIn,ct.wType,ct.wCreditDay,ct.wCreditAmt, 
									wCapitalAmt = ISNULL(ct.wCapitalAmt,0) + CASE WHEN ds.wType = 'S' THEN ISNULL(ds.wAmount,0) * CASE WHEN ds.wTranType = 'CS' THEN 1 ELSE -1 END ELSE 0 END
									,wMthInterestAmt=ISNULL(ct.wMthInterestAmt,0) +  CASE WHEN ds.wType = 'M' THEN ISNULL(ds.wAmount,0) * CASE WHEN ds.wTranType = 'CS' THEN 1 ELSE -1 END ELSE 0 END
									,ct.wPercent,ct.wGuarantorCodeIn,ct.wCreateDate,ct.wRemark,ds.wUpdBy,ds.wUpdDt,ct.wCreditCapitalAmt,'O' AS wStatus,ct.wURemark,ct.wMasterCasinoCreditAmt,ct.wCashLoanAmt
									,ct.wCreditAmtYellow,ct.wCreditAmtForeign,ct.wCreditYellow_Type,ct.wCreditForeign_Type, 0 AS wCreditAmtDiff, 
									wCapitalAmtDiff = (CASE WHEN ds.wType = 'S' THEN ISNULL(ds.wAmount,0) * CASE WHEN ds.wTranType = 'CS' THEN 1 ELSE -1 END ELSE 0 END)
									,wMthInterestAmtDiff = (CASE WHEN ds.wType = 'M' THEN ISNULL(ds.wAmount,0) * CASE WHEN ds.wTranType = 'CS' THEN 1 ELSE -1 END ELSE 0 END)
									,0 AS wCreditCapitalAmtDiff, 0 AS wMasterCasinoCreditAmtDiff,0 AS wCashLoanAmtDiff,0 AS wCreditAmtYellowDiff,0 AS wCreditAmtForeignDiff, '' AS wURemarkDiff
									,0 AS wCreditYellow_TypeDiff,0 AS wCreditForeign_TypeDiff,ct.wIOUContractNo,ct.wAuthBy,ct.wLocationGrp,ct.wCurrCode,ct.wExpiryDateTime, 
									wForeignCapitalAmt = ISNULL(ct.wForeignCapitalAmt,0) + CASE WHEN ds.wType = 'C' THEN ISNULL(ds.wAmount,0) * CASE WHEN ds.wTranType = 'CS' THEN 1 ELSE -1 END ELSE 0 END
									,wForeignCapitalAmtDiff = (CASE WHEN ds.wType = 'C' THEN ISNULL(ds.wAmount,0) * CASE WHEN ds.wTranType = 'CS' THEN 1 ELSE -1 END ELSE 0 END)
									,ct.wFxRate,wShareDate = @sShareDate,wCreditExpiryDate = ct.wCreditExpiryDate, wExtGrpCreditAmt = ct.wExtGrpCreditAmt, wExtGrpCreditAmtDiff = ct.wExtGrpCreditAmtDiff,
									ct.wCreditPresetAmt, ct.wPokerCreditAmt, ct.wPokerCreditAmtDiff
								FROM eCreditTran ct 
								LEFT JOIN #sDataSet_SetCapitalTran ds 
								ON ct.wAgentCodeIn = ds.wAgentCodeIn
								AND ct.wCurrCode = ds.wCurrCode
								AND ct.wStatus = 'O'
								WHERE wRowNum = @sRuningIndex 
								FOR XML RAW('Record'), ROOT('DataSet')
							)


							/*
							SELECT @sCreditTranUpdateXml = (
								SELECT 
									ct.RowID,ct.wCompNo,ct.wCageCodeIn,ct.wCurDateTime,ct.wAgentCodeIn,ct.wType,ct.wCreditDay,ct.wCreditAmt,ct.wCapitalAmt,ct.wMthInterestAmt,ct.wPercent
									,ct.wGuarantorCodeIn,ct.wCreateDate,ct.wRemark,ct.wUpdBy,ct.wUpdDt,ct.wCreditCapitalAmt,'C' AS wStatus,ct.wURemark,ct.wMasterCasinoCreditAmt,ct.wCashLoanAmt
									,ct.wCreditAmtYellow,ct.wCreditAmtForeign,ct.wCreditYellow_Type,ct.wCreditForeign_Type,ct.wCreditAmtDiff,ct.wCapitalAmtDiff,ct.wMthInterestAmtDiff
									,ct.wCreditCapitalAmtDiff,ct.wMasterCasinoCreditAmtDiff,ct.wCashLoanAmtDiff,ct.wCreditAmtYellowDiff,ct.wCreditAmtForeignDiff,ct.wURemarkDiff
									,ct.wCreditYellow_TypeDiff,ct.wCreditForeign_TypeDiff,ct.wIOUContractNo,ct.wAuthBy,ct.wLocationGrp,ct.wCurrCode,ct.wExpiryDateTime,ct.wForeignCapitalAmt
									,ct.wForeignCapitalAmtDiff,ct.wFxRate,ct.wShareDate, ct.wCreditExpiryDate
								FROM eCreditTran ct 
								LEFT JOIN #sDataSet_SetCapitalTran ds 
								ON ct.wAgentCodeIn = ds.wAgentCodeIn
								AND ct.wCurrCode = ds.wCurrCode
								AND ct.wStatus = 'O'
								WHERE wRowNum = @sRuningIndex 
								FOR XML RAW('Record'), ROOT('DataSet')
							)	
									
								

							EXEC [spa].[SetCreditTran] @sCreditTranUpdateXml,'U',@pMainCompNo,@pNonceToken,'N',@sRtnRowID OUTPUT,@pErrCode OUTPUT,@pErrMsg OUTPUT;*/
							EXEC [spa].[SetCreditTran] @sCreditTranInsertXml,'I',@pMainCompNo,@pNonceToken,'N',@sRtnRowID OUTPUT,@pErrCode OUTPUT,@pErrMsg OUTPUT;				

						END
						-- Create when eCreditTran Not Exist
						ELSE
						BEGIN
							--SET @sShareDate = (	SELECT ct.wShareDate FROM eCreditTran ct 
							--					INNER JOIN #sDataSet_SetCapitalTran ds 
							--					ON ct.wAgentCodeIn = ds.wAgentCodeIn
							--					AND ct.wCurrCode = ds.wCurrCode
							--					AND ct.wStatus = 'O'
							--					WHERE wRowNum = @sRuningIndex )
						
							--IF (SELECT COUNT(1) FROM #sDataSet_SetCapitalTran WHERE wType IN ('S')) > 0 BEGIN
								
							--	IF (SELECT COUNT(1) FROM eCreditTran ct 
							--			INNER JOIN #sDataSet_SetCapitalTran ds 
							--			ON ct.wAgentCodeIn = ds.wAgentCodeIn
							--			AND ct.wCurrCode = ds.wCurrCode
							--			AND ct.wStatus = 'O' AND ct.wCurrCode = 'HKD' AND ct.wCapitalAmt = 0
							--			WHERE wRowNum = @sRuningIndex) > 0 
							--	BEGIN
							--		SET @sShareDate = CASE WHEN  DATEPART(DAY,@sNow) <= 2 THEN @sNow ELSE CAST(YEAR(DATEADD(MONTH,1,@sNow)) AS VARCHAR(4)) + '-' + CAST(right('0'+ CAST(MONTH(DATEADD(MONTH,1,@sNow)) AS VARCHAR(2)),2)AS VARCHAR(2)) + '-01' END
							--	END 
							--END
							
							--IF (SELECT COUNT(1) FROM #sDataSet_SetCapitalTran WHERE wType IN ('C')) > 0 BEGIN									
							--	IF (SELECT COUNT(1) FROM eCreditTran ct 
							--			INNER JOIN #sDataSet_SetCapitalTran ds 
							--			ON ct.wAgentCodeIn = ds.wAgentCodeIn
							--			AND ct.wCurrCode = ds.wCurrCode
							--			AND ct.wStatus = 'O' AND ct.wForeignCapitalAmt = 0 AND ct.wCurrCode = 'CNY'
							--			WHERE wRowNum = @sRuningIndex) > 0 
							--	BEGIN
							--		SET @sShareDate = CASE WHEN  DATEPART(DAY,@sNow) <= 2 THEN @sNow ELSE CAST(YEAR(DATEADD(MONTH,1,@sNow)) AS VARCHAR(4)) + '-' + CAST(right('0'+ CAST(MONTH(DATEADD(MONTH,1,@sNow)) AS VARCHAR(2)),2)AS VARCHAR(2)) + '-01' END
										
							--	END 
							--END
							SET @sShareDate = CASE WHEN  DATEPART(DAY,@sNow) <= 2 THEN @sNow ELSE CAST(YEAR(DATEADD(MONTH,1,@sNow)) AS VARCHAR(4)) + '-' + CAST(right('0'+ CAST(MONTH(DATEADD(MONTH,1,@sNow)) AS VARCHAR(2)),2)AS VARCHAR(2)) + '-01' END

							SELECT @sCreditTranInsertXml = (
								SELECT 									
								RowID = -1
								,wCompNo
								,wCageCodeIn
								--,wCurDateTime = @sNow
								,wCurDateTime = ds.wCurDateTime
								,wAgentCodeIn
								,wType = 'LONGTERM'
								,wCreditDay = 15
								,wCreditAmt	= 0
								,wCapitalAmt = ISNULL((SELECT SUM(CASE WHEN wTranType  = 'CS' THEN 1 ELSE -1 END * wAmount) FROM eCapitalTran WHERE wAgentCodeIn = ds.wAgentCodeIn AND wType = 'S' AND wCurrCode = ds.wCurrCode),0)
											   + (CASE WHEN ds.wType = 'S' THEN (ISNULL(ds.wAmount,0) * CASE WHEN ds.wTranType = 'CS' THEN 1 ELSE -1 END) ELSE 0 END)
								,wMthInterestAmt = ISNULL((SELECT SUM(ISNULL(wAmount,0) - ISNULL(wTotSetAmtHKD,0)) FROM eCapitalTran WHERE wAgentCodeIn = ds.wAgentCodeIn AND wStatus = 'O' AND wType = 'M' AND wTranType = 'CS' AND wCurrCode = ds.wCurrCode),0)
												   + (CASE WHEN ds.wType = 'M' THEN (ISNULL(ds.wAmount,0) * CASE WHEN ds.wTranType = 'CS' THEN 1 ELSE -1 END) ELSE 0 END)
								,wPercent = 0
								,wGuarantorCodeIn = (SELECT TOP 1 ISNULL(wUpLvlAgentCodeIn,wAgentCodeIn) FROM mAgent where wAgentCodeIn = ds.wAgentCodeIn)
								,wCreateDate = @sNow
								,wRemark =  ''
								,wUpdBy = ds.wUpdBy
								,wUpdDt = ds.wUpdDt
								,wCreditCapitalAmt = 0
								,wStatus = 'O'
								,wURemark = ''
								,wMasterCasinoCreditAmt = 0
								,wCashLoanAmt = 0
								,wCreditAmtYellow = 0
								,wCreditAmtForeign = 0
								,wCreditYellow_Type = ''
								,wCreditForeign_Type = ''
								,wCreditAmtDiff = 0
								,wCapitalAmtDiff = CASE WHEN ds.wType = 'S' THEN (ISNULL(ds.wAmount,0) * CASE WHEN ds.wTranType = 'CS' THEN 1 ELSE -1 END) ELSE 0 END
								,wMthInterestAmtDiff = CASE WHEN ds.wType = 'M' THEN (ISNULL(ds.wAmount,0) * CASE WHEN ds.wTranType = 'CS' THEN 1 ELSE -1 END) ELSE 0 END
								,wCreditCapitalAmtDiff= 0
								,wMasterCasinoCreditAmtDiff = 0
								,wCashLoanAmtDiff = 0
								,wCreditAmtYellowDiff = 0
								,wCreditAmtForeignDiff = 0
								,wURemarkDiff = ''
								,wCreditYellow_TypeDiff = ''
								,wCreditForeign_TypeDiff = ''
								--,wIOUContractNo
								--,wAuthBy
								,wLocationGrp = 'mac01'
								,wCurrCode = ds.wCurrCode
								--,wExpiryDateTime 
								,wForeignCapitalAmt = ISNULL((SELECT SUM(CASE WHEN wTranType  = 'CS' THEN 1 ELSE -1 END * wAmount) FROM eCapitalTran WHERE wAgentCodeIn = ds.wAgentCodeIn AND wType = 'C' AND wCurrCode = ds.wCurrCode),0) 
													  + (CASE WHEN ds.wType = 'C' THEN (ISNULL(ds.wAmount,0) * CASE WHEN ds.wTranType = 'CS' THEN 1 ELSE -1 END) ELSE 0 END)
								,wForeignCapitalAmtDiff = CASE WHEN ds.wType = 'C' THEN ISNULL(ds.wAmount,0) * CASE WHEN ds.wTranType = 'CS' THEN 1 ELSE -1 END ELSE 0 END
								,wFxRate = ds.wFxRate
								,wShareDate = @sShareDate
								,wCreditPresetAmt = 0
								,wPokerCreditAmt = 0
								,wPokerCreditAmtDiff = 0
								FROM #sDataSet_SetCapitalTran ds 
								WHERE wRowNum = @sRuningIndex 
								FOR XML RAW('Record'), ROOT('DataSet')
							)

							EXEC [spa].[SetCreditTran] @sCreditTranInsertXml,'I',@pMainCompNo,@pNonceToken,'N',@sRtnRowID OUTPUT,@pErrCode OUTPUT,@pErrMsg OUTPUT;	

						END

						SET @sRuningIndex = @sRuningIndex + 1;
					END

				END
			END

			IF @pActionType = 'D' BEGIN

				INSERT INTO 
					[dbo].[eCapitalTran](wCompNo,wCageCodeIn,wCounter,wDate,wCurDateTime,
	                    wShift,wOrgDate,wTranType,wAgentCodeIn,wDepositor,
	                    wRefNo,wChipCode,wAmount,wAmount_ToNew,wDayIssueInterest,
	                    wType,wSysRemark,wRemark,wStatus,wLastSettleDate,wTotSetAmt,
	                    wGrpTotAmt,wPeriodCodeIn,wPrtPage,wPrtRow,wLinkRefNo,
	                    wGuid,wUpdBy,wUpdDt,wIsInternal,wIsInterest,
	                    wInterestYearMth,wAuthBy,wCustomerRid,wRate,wIsIncludeCredit,
	                    wVoidRid,wIsVoid,wIOURid,wIOUType,wIOURefNo,
	                    wFreezeType,wOperateRefNo,wForeignRefNo,wForeignTourNo,wCurrCode,
	                    wFxRate,wAmountHKD,wAmount_ToNewHKD,wTotSetAmtHKD,wGrpTotAmtHKD,
	                    wToken,wMType,wBPlayRefNo,wFBPlayRefNo,wTelbSessionID, 
						wTelebetRid, wTelebetSessionID, wMIType, wEstUnHoldDate)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eCapitalTran','','N','N','N','') to get below string
					wCompNo,wCageCodeIn,wCounter,wDate,wCurDateTime,
	                    wShift,wOrgDate,wTranType,wAgentCodeIn,wDepositor,
	                    wRefNo,wChipCode,wAmount,wAmount_ToNew,wDayIssueInterest,
	                    wType,wSysRemark,wRemark,wStatus,wLastSettleDate,wTotSetAmt,
	                    wGrpTotAmt,wPeriodCodeIn,wPrtPage,wPrtRow,wLinkRefNo,
	                    wGuid,wUpdBy,wUpdDt,wIsInternal,wIsInterest,
	                    wInterestYearMth,wAuthBy,wCustomerRid,wRate,wIsIncludeCredit,
	                    wVoidRid,wIsVoid,wIOURid,wIOUType,wIOURefNo,
	                    wFreezeType,wOperateRefNo,wForeignRefNo,wForeignTourNo,wCurrCode,
	                    wFxRate,wAmountHKD,wAmount_ToNewHKD,wTotSetAmtHKD,wGrpTotAmtHKD,
	                    wToken,wMType,wBPlayRefNo,wFBPlayRefNo,wTelbSessionID,
						wTelebetRid, wTelebetSessionID, wMIType, wEstUnHoldDate
				FROM
					#sDataSet_SetCapitalTran
				UPDATE #sDataSet_SetCapitalTran SET RowID = SCOPE_IDENTITY()

			END

	        IF @pActionType = 'I' BEGIN
				------------------------------------------------------------------------------------------------------

				DECLARE @sRefNo AS varchar(15), @sCompNo AS INT, @sLocationGrp AS varchar(15), @sGenType AS nvarchar(10),@vXML XML;
				SET @sRefNo = ''
				SET @sCompNo = -1
				SET @sLocationGrp = ''
				SET @sGenType = ''

				IF (SELECT COUNT(1) FROM #sDataSet_SetCapitalTran WHERE wTranType = 'CS' AND (wType = 'H' OR wType = 'M' OR wType = 'F')) > 0
				BEGIN
					SELECT @sRecCount = COUNT(*), @sRuningIndex = 1 FROM #sDataSet_SetCapitalTran
					WHILE @sRuningIndex <= @sRecCount BEGIN
					IF (SELECT COUNT(*) FROM #sDataSet_SetCapitalTran WHERE wRowNum = @sRuningIndex AND wTranType = 'CS' AND (wType = 'H' OR wType = 'M' OR wType = 'F')) > 0
						BEGIN
							SELECT @sLocationGrp = mc.wLocationGrp,
							@sGenType = 'CAPITAL' + data.wType,
							@sRefNo = data.wRefNo
							FROM #sDataSet_SetCapitalTran data
							INNER JOIN mCompany mc
							ON data.wCompNo = mc.wCompNo
							WHERE wRowNum = @sRuningIndex
							DECLARE @IsAutoGenCapitalM char(1), @IsAutoGenCapitalH char(1), @IsAutoGenCapitalF char(1)

							IF @sGenType = 'CAPITALH' BEGIN
								SELECT TOP 1 @IsAutoGenCapitalH = mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'IS_AUTOGEN_CAPITALH_REFNO'
							END
							ELSE IF @sGenType = 'CAPITALM' BEGIN
								SELECT TOP 1 @IsAutoGenCapitalM = mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'IS_AUTOGEN_CAPITALM_REFNO'
							END IF @sGenType = 'CAPITALF' BEGIN
								SELECT TOP 1 @IsAutoGenCapitalF = mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'IS_AUTOGEN_CAPITALF_REFNO'
							END

							IF ((@sGenType = 'CAPITALM' AND @IsAutoGenCapitalM = 'Y') 
							OR (@sGenType = 'CAPITALH' AND @IsAutoGenCapitalH = 'Y') 
							OR (@sGenType = 'CAPITALF' AND @IsAutoGenCapitalF = 'Y') 
							OR ISNULL(@sRefNo,'') = '')
							BEGIN

								exec spaGetAutoGenRefNo @sCompNo,@sLocationGrp, @sGenType, @sRefNo output

								UPDATE #sDataSet_SetCapitalTran 
								SET wRefNo = CASE 
									WHEN wMIType = 'PJ_HOLD' THEN @sRefNo + '-PC' 
									WHEN wMIType = 'STORE_HOLD' THEN @sRefNo + '-FZ' 
									ELSE @sRefNo END 
								WHERE wRowNum = @sRuningIndex
							END
						END
						SET @sRuningIndex = @sRuningIndex + 1;
					END
				END

				If(SELECT COUNT(*) FROM #sDataSet_SetCapitalTran WHERE wTranType = 'CR' AND (wType = 'H' OR wType = 'M')) > 0
				BEGIN
					UPDATE sds SET 
					sds.wTotSetAmt = sds.wAmount,
					sds.wTotSetAmtHKD = sds.wAmountHKD
					FROM #sDataSet_SetCapitalTran sds

					UPDATE ect SET
					ect.wStatus = 'C',
					ect.wAmount_ToNew = sds.wAmount_ToNew,
					ect.wAmount_ToNewHKD = sds.wAmount_ToNewHKD,
					ect.wTotSetAmt = (sds.wAmount - sds.wAmount_ToNew),
					ect.wTotSetAmtHKD = (sds.wAmountHKD - sds.wAmount_ToNewHKD),
					ect.wLastSettleDate = dbo.fnUTC8Now()
					FROM dbo.eCapitalTran ect
					INNER JOIN #sDataSet_SetCapitalTran sds ON sds.wRefNo = ect.wRefNo
					WHERE ect.wTranType IN ('CS')
				END

				If(SELECT COUNT(*) FROM #sDataSet_SetCapitalTran WHERE wTranType = 'CR' AND ( wType = 'F')) > 0
				BEGIN
					UPDATE sds SET 
					sds.wTotSetAmt = sds.wAmount,
					sds.wTotSetAmtHKD = sds.wAmountHKD
					FROM #sDataSet_SetCapitalTran sds

					UPDATE ect SET
					ect.wStatus = CASE WHEN ect.wTotSetAmt + sds.wAmount = ect.wAmount THEN  'C' ELSE 'O' END  ,
					ect.wTotSetAmt = ect.wTotSetAmt + sds.wAmount,
					ect.wTotSetAmtHKD = (ect.wTotSetAmt + sds.wAmount) * ect.wFxRate,
					ect.wLastSettleDate = dbo.fnUTC8Now()
					FROM dbo.eCapitalTran ect
					INNER JOIN #sDataSet_SetCapitalTran sds ON sds.wRefNo = ect.wRefNo
					WHERE ect.wTranType IN ('CS')
				END

			
				If(SELECT COUNT(*) FROM #sDataSet_SetCapitalTran WHERE wTranType = 'CR' AND wType = 'F') > 0
				BEGIN
					UPDATE sds SET 
					sds.wOrgDate = sds.wCurDateTime
					FROM #sDataSet_SetCapitalTran sds
				END


				-- MAIN Logic here, example here is inserting dataset to eCapitalTran
				INSERT INTO 
					[dbo].[eCapitalTran](wCompNo,wCageCodeIn,wCounter,wDate,wCurDateTime,
	                    wShift,wOrgDate,wTranType,wAgentCodeIn,wDepositor,
	                    wRefNo,wChipCode,wAmount,wAmount_ToNew,wDayIssueInterest,
	                    wType,wSysRemark,wRemark,wStatus,wLastSettleDate,wTotSetAmt,
	                    wGrpTotAmt,wPeriodCodeIn,wPrtPage,wPrtRow,wLinkRefNo,
	                    wGuid,wUpdBy,wUpdDt,wIsInternal,wIsInterest,
	                    wInterestYearMth,wAuthBy,wCustomerRid,wRate,wIsIncludeCredit,
	                    wVoidRid,wIsVoid,wIOURid,wIOUType,wIOURefNo,
	                    wFreezeType,wOperateRefNo,wForeignRefNo,wForeignTourNo,wCurrCode,
	                    wFxRate,wAmountHKD,wAmount_ToNewHKD,wTotSetAmtHKD,wGrpTotAmtHKD,
	                    wToken,wMType,wBPlayRefNo,wFBPlayRefNo,wTelbSessionID,
						wTelebetRid, wTelebetSessionID, wMIType, wEstUnHoldDate)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eCapitalTran','','N','N','N','') to get below string
					wCompNo,wCageCodeIn,wCounter,wDate,wCurDateTime,
	                    wShift,wOrgDate,wTranType,wAgentCodeIn,wDepositor,
	                    ISNULL(wRefNo,''),wChipCode,wAmount,wAmount_ToNew,wDayIssueInterest,
	                    wType,wSysRemark,wRemark,wStatus,wLastSettleDate,wTotSetAmt,
	                    wGrpTotAmt,wPeriodCodeIn,wPrtPage,wPrtRow,wLinkRefNo,
	                    wGuid,wUpdBy,wUpdDt,wIsInternal,wIsInterest,
	                    wInterestYearMth,wAuthBy,wCustomerRid,wRate,wIsIncludeCredit,
	                    wVoidRid,wIsVoid,wIOURid,wIOUType,wIOURefNo,
	                    wFreezeType,wOperateRefNo,wForeignRefNo,wForeignTourNo,wCurrCode,
	                    wFxRate,wAmountHKD,wAmount_ToNewHKD,wTotSetAmtHKD,wGrpTotAmtHKD,
	                    wToken,wMType,wBPlayRefNo,wFBPlayRefNo,wTelbSessionID,
						wTelebetRid, wTelebetSessionID, ISNULL(wMIType,''), wEstUnHoldDate
				FROM
					#sDataSet_SetCapitalTran
				UPDATE #sDataSet_SetCapitalTran SET RowID = SCOPE_IDENTITY()

				--Update eCustExternalRoll HoldReferNo
				IF (SELECT COUNT(1) FROM #sDataSet_SetCapitalTran sdssct WHERE ISNULL(sdssct.wCustExternalRollDtlRowID, 0) <> 0) > 0
				BEGIN
					UPDATE ecerd
					SET ecerd.wHoldRefNo = sdssct.wRefNo
					FROM dbo.eCustExternalRollDtl ecerd
					INNER JOIN #sDataSet_SetCapitalTran sdssct
						ON ecerd.RowID = sdssct.wCustExternalRollDtlRowID
				END

	        END
	        ELSE IF @pActionType = 'U' BEGIN			
			
				--Get Orig Data for TranLog

				SELECT @sCapitalTranXmlOrg = 
				 (SELECT c.*
					FROM [dbo].[eCapitalTran] c   INNER JOIN
	            		#sDataSet_SetCapitalTran tmp ON c.RowID = tmp.RowID
						FOR XML RAW('Record'), ROOT('DataSet'));
						
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('eCapitalTran','','N','N','Y','tmp') to get below string
						wCompNo = tmp.wCompNo,wCageCodeIn = tmp.wCageCodeIn,wCounter = tmp.wCounter,wDate = tmp.wDate,wCurDateTime = tmp.wCurDateTime,wShift = tmp.wShift,
	                    wOrgDate = tmp.wOrgDate,wTranType = tmp.wTranType,wAgentCodeIn = tmp.wAgentCodeIn,wDepositor = tmp.wDepositor,wRefNo = tmp.wRefNo,
	                    wChipCode = tmp.wChipCode,wAmount = tmp.wAmount,wAmount_ToNew = tmp.wAmount_ToNew,wDayIssueInterest = tmp.wDayIssueInterest,wType = tmp.wType, --wSysRemark=tmp.wSysRemark,
	                    wRemark = tmp.wRemark,wStatus = tmp.wStatus,wLastSettleDate = tmp.wLastSettleDate,wTotSetAmt = tmp.wTotSetAmt,wGrpTotAmt = tmp.wGrpTotAmt,
	                    wPeriodCodeIn = tmp.wPeriodCodeIn,wPrtPage = tmp.wPrtPage,wPrtRow = tmp.wPrtRow,wLinkRefNo = tmp.wLinkRefNo,wGuid = tmp.wGuid,
	                    wUpdBy = tmp.wUpdBy,wUpdDt = tmp.wUpdDt,wIsInternal = tmp.wIsInternal,wIsInterest = tmp.wIsInterest,wInterestYearMth = tmp.wInterestYearMth,
	                    wAuthBy = tmp.wAuthBy,wCustomerRid = tmp.wCustomerRid,wRate = tmp.wRate,wIsIncludeCredit = tmp.wIsIncludeCredit,wVoidRid = tmp.wVoidRid,
	                    wIsVoid = tmp.wIsVoid,wIOURid = tmp.wIOURid,wIOUType = tmp.wIOUType,wIOURefNo = tmp.wIOURefNo,wFreezeType = tmp.wFreezeType,
	                    wOperateRefNo = tmp.wOperateRefNo,wForeignRefNo = tmp.wForeignRefNo,wForeignTourNo = tmp.wForeignTourNo,wCurrCode = tmp.wCurrCode,wFxRate = tmp.wFxRate,
	                    wAmountHKD = tmp.wAmountHKD,wAmount_ToNewHKD = tmp.wAmount_ToNewHKD,wTotSetAmtHKD = tmp.wTotSetAmtHKD,wGrpTotAmtHKD = tmp.wGrpTotAmtHKD,wToken = tmp.wToken,
	                    wMType = tmp.wMType,wBPlayRefNo = tmp.wBPlayRefNo,wFBPlayRefNo = tmp.wFBPlayRefNo,wTelbSessionID = tmp.wTelbSessionID, 
						wTelebetRid = tmp.wTelebetRid, wTelebetSessionID = tmp.wTelebetSessionID, wMIType = tmp.wMIType, wEstUnHoldDate = tmp.wEstUnHoldDate
	            FROM
	            	[dbo].[eCapitalTran] ct 
	            INNER JOIN
	            	#sDataSet_SetCapitalTran tmp ON ct.RowID = tmp.RowID
	        END

			IF @pActionType IN('I','U','D') BEGIN
			    SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetCapitalTran
			    SET @sRuningIndex=1;
				DECLARE @dSyncUrl	AS nvarchar(3000);
			    WHILE @sRuningIndex <= @sRecCount BEGIN
				    SET @dSyncUrl = NULL;
			        SELECT @dAgentCodeIn = wAgentCodeIn,@dXmlRowId=RowID FROM #sDataSet_SetCapitalTran WHERE wRowNum=@sRuningIndex;
					SELECT TOP 1 @dAgentLineGrp = wLineGrp FROM dbo.mAgent WHERE wAgentCodeIn = @dAgentCodeIn;
					IF ISNULL(@dAgentLineGrp, '') = '' 
					BEGIN
	        	        SET @dAgentLineGrp = '';
	                END
					--EXEC spa.SynRecToOthLineGrp
					--(
						/*
						@pCompMainNo	 = @pMainCompNo,
						@pTableName		 = 'eCapitalTran',
						@pRowId			 = @dXmlRowId,
						@pActionType	 = @pActionType, -- I/U/D
						@pAgentLineGrp	 = @dAgentLineGrp,
						@pSyncType		 = 'DEFAULT',  --'DEFAULT', 'PHOTOONLY', 'AGENTONLY'
						@pIsPostNow		 = 0,
						@pErrCode		 = @pErrCode OUTPUT,
						@pErrMsg		 = @pErrMsg OUTPUT
						*/
					--)
					SELECT TOP 1 @dSyncUrl = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_URL_' + @dAgentLineGrp;
					IF @dSyncUrl IS NOT NULL
					BEGIN
						SELECT @vXML=
							(SELECT @pMainCompNo		AS pCompMainNo,
									'eCapitalTran'		AS pTableName,
									@dXmlRowId			AS pRowId,
									@pActionType		AS pActionType,
									@dAgentLineGrp		AS pAgentLineGrp,
									'DEFAULT'			AS pSyncType,
									0					AS pIsPostNow
							FOR XML RAW('Record'), ROOT('DataSet'))

						EXEC [spa].[SetQueProcs] 'SYOTHGRP', @vXML,@pErrCode OUTPUT, @pErrMsg OUTPUT
					END

	                SET @sRuningIndex = @sRuningIndex + 1;
			    END
			    IF @pErrCode <> 0 RAISERROR (@pErrMsg, 16, 1);

				IF (SELECT COUNT(1) FROM #sDataSet_SetCapitalTran WHERE wType IN ('S','C')) > 0
				BEGIN
					--SELECT TOP 1 @sAgentCodeIn = wAgentCodeIn FROM #sDataSet_SetCapitalTran
					---- Get agent share level
					--SELECT @sShareLevel = ma.wShareLevel, 
					--	@sShareGrp = ma.wShareGrp,
					--	@sType = ma.wType,
					--	@sAgentLevel = ma.wAgentLevel,
					--	@sIOUContractNo = ma.wIOUContractNo
					--FROM dbo.mAgent ma
					--WHERE ma.wAgentCodeIn = @sAgentCodeIn

					/*Remark by mark 2016-08-22 OP#3676
					IF (@sShareLevel > 1)
					BEGIN 
						set @sIsDirectCreditAcc = 'N'
					END
					ELSE
					BEGIN
					*/
						-- Get Agent Capital amount.
						--SELECT @sCapitalAmt = SUM(ISNULL(ab.wCapitalAmt, 0) + ISNULL(ab.wForeignCapitalAmt, 0))
						--FROM mAgentBal ab
						--WHERE ab.wAgentCodeIn = @sAgentCodeIn
						--GROUP BY ab.wAgentCodeIn

						--SET @sIsDirectCreditAcc = CASE WHEN (
						--				(
						--					@sShareGrp IN ('AA', 'XX', 'ZZ', 'EO', 'JJ', 'XBD')
						--					AND @sType = 'AGENT'
						--					AND @sAgentLevel = 3
						--					)
						--				OR @sIOUContractNo <> ''
						--				OR @sCapitalAmt > 0
						--				) THEN 'Y' ELSE 'N' END

					SET @sIsDirectCreditAcc = CASE WHEN @sIOUContractNo <> '' THEN 'Y' ELSE 'N' END
					--END

					-- Update wIsDirectCreditAcc
					--UPDATE ma
					--SET wIsDirectCreditAcc = @sIsDirectCreditAcc
					--FROM dbo.mAgent ma
					--WHERE ma.wAgentCodeIn = @sAgentCodeIn

					DECLARE @dAgentDataXml NVARCHAR(MAX) = '';
					-- Update Agent
					SET @dAgentDataXml = (
						SELECT ma.RowID, ma.wCompNo, ma.wCageCodeIn, ma.wAgentCode, ma.wSubCode, ma.wAgentCodeIn, ma.wCName, ma.wEName,
								ma.wNickName, ma.wSex, ma.wBirthDate, ma.wAddress, ma.wTel, ma.wTelSMS, ma.wTelSMS_Roll, ma.wIDType, ma.wIDNo,
								ma.wNationality, ma.wProvince, ma.wLang1, ma.wLang2, ma.wEmail, ma.wRemark, ma.wGroupRemark, ma.wWebPassword,
								ma.wAgentLevel, ma.wUpLvlAgentCodeIn, ma.wIntroducerCodeIn, ma.wIntroducerCodeIn2, ma.wIntroducerRemark,
								ma.wAllLevelAgentCodeIn, ma.wMemberCardNo, ma.wAuComm, ma.wAuStore, ma.wAuIOU, ma.wAuRoom, ma.wAuTicket,
								ma.wAuExp, ma.wAuStoreBook, ma.wAuOther, ma.wAuOtherRemark, ma.wRelateAgentCodeIn, ma.wAccountType,
								ma.wAccountType1, ma.wCreateDate, ma.wTerminateDate, ma.wLineGrp, ma.wStatus, ma.wCurAgentCodeIn,
								ma.wCurAgentCode, ma.wType, ma.wUpdBy, 
								wUpdDt = @sNow, 
								ma.wTelSMS_IOU, ma.wStoreLock, ma.wStoreNegative, ma.wSort1,
								ma.wSort2, ma.wSort3, ma.wShareJoinDate, ma.wIsShareGrp, ma.wShareLevel, ma.wStoreAmt, ma.wStoreNoInt,
								ma.wTelSMS_Exp, ma.wSmsSingleRoom, ma.wTelOther, ma.wIntroducerStaff, ma.wAuthIdentity, ma.wCity, ma.wAuthBy,
								ma.wInternalRemark, ma.wGroupNo, ma.wAgentNo, ma.wAgentCode_Src, ma.wAgentCode_Old, ma.wShareGrp,
								ma.wAgentCode_Display, ma.wInternalUse, ma.wAcctType, ma.wAppliedBy, ma.wTitle, ma.wTitleOther, ma.wLastName,
								ma.wFirstName, ma.wPinyin, ma.wPhoneOthers, ma.wPhoneSameAsSms, ma.wSmsTested, ma.wWeibo, ma.wQQ, ma.wFacebook,
								ma.wOtherSocialMedia, ma.wPostalCode, ma.wStaffReferral, ma.wSpokenLang, ma.wSpokenOther, ma.wWrittenLang,
								ma.wContactMethod, ma.wHasNameCard, ma.wDtCrt, ma.wDtApproved, ma.wCountry, ma.wTempAppId, ma.wPassptExpiry,
								ma.wApprovedby, ma.wCrtby, ma.wCanBeElite, ma.wIsInterestedInGoft, ma.wIsBindingMobileSunApps,
								ma.wIsNameCardProvided, ma.wOverseasVIPExp, ma.wOverseasVIPExpDtl, ma.wAgentType, ma.wLevelType,
								ma.wHoldStoreCashChip, ma.wOperateAppsPwd, ma.wFailCnt, ma.wOperateAppsDeviceID, ma.wTelSMS_OpIntroducer,
								ma.wStoreNegativeAmt, ma.wIVRPwd, ma.wOccupation, ma.wAssetsReport, ma.wOverseasTimes, ma.wOverseasArea,
								ma.wOverseasFrequency, ma.wOtherCageCredit, ma.wOtherCage, ma.wOtherCageType, ma.wPost, ma.wAuShopping,
								ma.wTelSMS_Foreign, ma.wCounty, ma.wIOUContractNo, ma.wCashIOUContractNo, ma.wRelation, ma.wRelativeName,
								ma.wRelativeDepartment, ma.wAgentCreateAmt, ma.wOperateBidPwd, ma.wPercentAgent, ma.wPercentPlayer,
								wIsDirectCreditAcc = @sIsDirectCreditAcc, 
								ma.wNoIVR, ma.wImportRid, ma.wFormNumber, ma.wViewGrp, ma.wWeChat, ma.wIDExpireDate,
								ma.wExpTerminate, ma.wExpAutoTransfer, ma.wSMS_Remark, ma.wWhatsapp, ma.wLine, ma.wExpireDatetime,
								ma.wEliteMember, ma.wOthersIDType, ma.wTelebetCurrCode, ma.wIsSysTelbPw, ma.wTelbCashType,
								ma.wLvl2CreditContractNo, ma.wGroupID
						FROM dbo.mAgent ma
						WHERE ma.wAgentCodeIn = @sAgentCodeIn
					FOR XML RAW('Record'), ROOT('DataSet'));

					IF	(ISNULL(@dAgentDataXml,'')!='')
					BEGIN
						INSERT INTO #sAgentSet 
						EXEC spa.SetAgent @pXML = @dAgentDataXml, -- xml
							@pActionType = 'U', -- char(1)
							@pMainCompNo = @pMainCompNo, -- int
							@pNonceToken = @pNonceToken, -- varchar(64)
							@pErrCode = @pErrCode OUT, -- int
							@pErrMsg = @pErrMsg OUT -- nvarchar(200)

						IF (@pErrCode != 0)
						begin
							RAISERROR (@pErrMsg, 11, 1)
						END
					END	
				END

			END

			--Tran Log
			SELECT @sCapitalTranXmlNew =
				(SELECT c.*
					FROM #sDataSet_SetCapitalTran AS c 						
					FOR XML RAW('Record'), ROOT('DataSet'));

			EXEC [spa].[ProcessTranLog] 'eCapitalTran', NULL, @pActionType, @sCapitalTranXmlNew, @sCapitalTranXmlOrg, @pErrCode OUTPUT, @pErrMsg OUTPUT;

			--2019-10-24,OP#32175,股本有變動時即时更新Agent級別
			--DECLARE @sProcessJson NVARCHAR(MAX);
			--SELECT @sProcessJson = (SELECT wAgentCodeIn FROM #sDataSet_SetCapitalTran GROUP BY wAgentCodeIn FOR JSON PATH)
		 --   EXEC [spa].[DailyAgentAccountTypeUpDownV4] 
		 --   @pAgentCodeIn = @sProcessJson, -- varchar(14)
			--@pDate = NULL, -- date
			--@pIsUpdate = 'Y', -- char(1)
			--@pIsKeepLog = 'Y', -- char(1)
			--@pIsManual = 'N',
			--@pFilterJson = N'{"ReturnAgentLimitParamIn":"N"}'

			--2019-10-31,,OP#32175,股本有變動時即时更新Agent級別
			--2019-11-28,OP#32175, OP#34846 用於計算尊華會升降級, FEATURE [新會籍] 尊悅條件更新，原本調用spa.DailyAgentAccountTypeUpDownV4計算升降級,現改爲spa.ImmediatelyAgentAccountTypeUpDownV4
			DECLARE @vCompNo INT,
					@vAgentCodeIn varchar(14),
					@vUpdBy BIGINT,
					@vSpName VARCHAR(50),
					@vSpParam NVARCHAR(MAX),
					@vDate DATE,
					@vSpJson NVARCHAR(MAX),
					@vRiD  BIGINT;
			SELECT 
				TOP 1
				@vCompNo = wCompNo, 
				@vAgentCodeIn = wAgentCodeIn, 
				@vUpdBy = wUpdBy,
				@vRiD = RowID
			FROM #sDataSet_SetCapitalTran
			SET @vDate = dbo.fnUTC8Now();
			SET @vSpName = 'spa.ImmediatelyAgentAccountTypeUpDownV4'; 
			--2019-12-02 OP#32175, OP#34846 更新調用 ImmediatelyAgentAccountTypeUpDownV4 Format  &  Fix 中文 & UpdDataTableRid
			SELECT @vSpJson = (
				SELECT pDate = @vDate, TestModel = 0, UpdDataSource = 'spa.SetCapitalTran',
						UpdDataAction = 'CHANGE_CAPITAL', UpdDataTableName = 'eCapitalTran', UpdDataTableRid = @vRiD,
						Remark = N'股本變動更新會籍',SysRemark = CONCAT(N'#RF105 股本變動Ref#', @vRiD) ,UpdBy = @vUpdBy,
						ReturnResultSet = 'Y'
						FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
								);
			SET @vSpParam = CONCAT('@pAgentList=''', @vAgentCodeIn,'''', ', @pJson=N''',@vSpJson,  '''');

			--SET @vSpParam = '@pAgentList=''' + @vAgentCodeIn + '''' + 
			--				', @pJson=' +'''{"Data":"'+CONVERT(VARCHAR(10), @vDate)+'",
			--				"TestModel":0,
			--				"UpdDataSource":"spa.SetCapitalTran",
			--				"UpdDataAction": "MANUAL_RECAL",
			--				"UpdDataTableName":"eCapitalTran",
			--				"UpdDataTableRid":'+ CONVERT(VARCHAR(20), @vRowID)+N',
			--				"Remark":"股本變動升級",
			--				"SysRemark":"股本變動升級Ref#'+ CONVERT(VARCHAR(20), @vRowID)+'",
			--				"UpdBy":'+CONVERT(VARCHAR(20), @vUpdBy)+',
			--				"ReturnResultSet":"Y"}'''  
			SELECT @vXML = (
					SELECT @vCompNo AS wCompNo,
						'DEFAULT' AS wProcsType,
						@vSpName AS wSpName,
						@vSpParam AS wSpParam,
						@vUpdBy AS wUpdBy
					FOR XML RAW('Record'),
						ROOT('DataSet')
					)
			EXEC [spa].[SetQueProcs] 'DEFAULT',
				@vXML,
				@pErrCode OUTPUT,
				@pErrMsg OUTPUT
			IF @pErrCode > 0 BEGIN
				RAISERROR (@pErrMsg, 16, 1);
			END	


			-- Return RowID affected
			IF @pRtnTable = 'Y' BEGIN
				SELECT
					@pRtnRowID = RowID
				FROM
	        		#sDataSet_SetCapitalTran

				SELECT
	        		RowID = RowID
				FROM
	        		#sDataSet_SetCapitalTran
			END
			ELSE
			BEGIN
				SELECT
					@pRtnRowID = RowID
				FROM
	        		#sDataSet_SetCapitalTran
			END

	        IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        	COMMIT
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

	        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
				-- transaction created within this sp
	            ROLLBACK;
			END

	        -- Write Log
	  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	    END CATCH

	    EXEC sp_xml_removedocument @sDocHandle

		IF object_id('tempdb..#sDataSet_SetCapitalTran') IS NOT NULL
			DROP TABLE #sDataSet_SetCapitalTran
		IF object_id('tempdb..#tmpCurrRate') IS NOT NULL
			DROP TABLE #tmpCurrRate
		IF object_id('tempdb..#sAgentSet') IS NOT NULL
			DROP TABLE #sAgentSet
			
	END










GO
