SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

	 CREATE PROCEDURE [spa].[SetChipTran_Offline]
	(
	    @pXML		    XML,
	    @pActionType	CHAR(1),		-- I/U/D
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
		@pRtnTable		CHAR(1),		-- Y | N
	    @pRtnRowID		BIGINT = 0 OUTPUT,
		@pOfflineRIDMappingXML	XML OUTPUT,
		@pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT

	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eChipTran', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT,

			@dXmlRowId BIGINT,
			@dAgentLineGrp AS nvarchar(10),
			@dAgentCodeIn AS varchar(14),
			@sChipTranNewXML  xml,  --TranLog
			@sChipTranOrgXML  xml,
			@sIsOnline CHAR(1);

	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )

	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';

	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	    --  eChipTran
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY wCurDateTime), 
	        *
	    INTO
	    	#sDataSet_SetChipTran
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wCompNo int,wCageCodeIn varchar(14),wDate date,wCurDateTime datetime2(7),
	                    wShift char(1),wOrgDate datetime2(7),wCounter varchar(2),wTranType varchar(2),wAgentCodeIn varchar(14),
	                    wDepositor nvarchar(50),wRefNo varchar(15),wChipCode varchar(10),wCashChip numeric(18, 4),wNNChip numeric(18, 4),
	                    wCashChip_ToNew numeric(18, 4),wNNChip_ToNew numeric(18, 4),wStoreType varchar(10),wType char(1),wRemark nvarchar(1500),
	                    wStatus char(1),wLastSettleDate date,wTotSetAmt_Cash numeric(18, 4),wTotSetAmt_NN numeric(18, 4),wPeriodCodeIn varchar(14),
	                    wPrtPage int,wPrtRow int,wLinkRefNo varchar(15),wGuid varchar(30),wUpdBy bigint,
	                    wUpdDt datetime2(7),wGrpTotAmt_Cash numeric(18, 4),wIsInternal char(1),wIsInterest char(1),wInterestYearMth varchar(6),
	                    wAuthBy bigint,wIOURefNo varchar(15),wGuidType varchar(15),wCustomerRid bigint,wSettleInstantTranNo varchar(20),
	                    wCurrCode varchar(3),wFxRate numeric(12, 6),wMonthlyRowID bigint,wToken varchar(40),wIsTransfer char(1),wSysRemark nvarchar(1500), wIsOffline CHAR(1)
	    )

		SELECT @sIsOnline = fgos.wIsOnline FROM RollsMary.dbo.fnGetOfflineStatus() fgos;

		--Offline Tran Dtl Row Mapping
		CREATE TABLE #sDataSet_OfflineRIDMapping (
			RowID BIGINT,
			wHeadTranDtlRID BIGINT ,
			wTailTranDtlRID BIGINT ,
			wTableName VARCHAR(50),
			wOfflineRID BIGINT,
			wMappingStr VARCHAR(50),
			wOnlineRID BIGINT,
			wIsDeleted CHAR(1)
		);
		
		-- All Read & Write Chip Tran
		WITH cteAllWriteChipTran AS (
			SELECT RowID,wCompNo,wAgentCodeIn,wAuthBy,wCustomerRid,wCurrCode,wCageCodeIn,wDate,wCurDateTime,
			wShift,wIsInternal,wIsTransfer,wOrgDate,wCounter,wTranType,wRefNo,wChipCode,wCashChip,wNNChip,
			wCashChip_ToNew,wNNChip_ToNew,wStoreType,wType,wRemark,wStatus,wLastSettleDate,wTotSetAmt_Cash,
			wTotSetAmt_NN,wGrpTotAmt_Cash,wLocGrpTotAmt_Cash,wPeriodCodeIn,wPrtPage,wPrtRow,wLinkRefNo,
			wMonthlyRowID,wGuid,wUpdBy,wUpdDt,wInterestYearMth,wIsInterest,wFxRate,wToken, wIOURefNo, wSysRemark,
			wLineGrp
			FROM RollsMary_Offline.dbo.eChipTran AS ect WITH (NOLOCK)
		), cteAllReadChipTran AS (
			SELECT ect.RowID, ect.wCompNo, ect.wAgentCodeIn, ect.wAuthBy, ect.wCustomerRid, ect.wCurrCode, ect.wCageCodeIn, ect.wDate, ect.wCurDateTime, 
			ect.wShift, ect.wIsInternal, ect.wIsTransfer, ect.wOrgDate, ect.wCounter, ect.wTranType, ect.wRefNo, ect.wChipCode, ect.wCashChip, ect.wNNChip, 
			ect.wCashChip_ToNew, ect.wNNChip_ToNew, ect.wStoreType, ect.wType, ect.wRemark, ect.wStatus, ect.wLastSettleDate, ect.wTotSetAmt_Cash, 
			ect.wTotSetAmt_NN, ect.wGrpTotAmt_Cash, ect.wLocGrpTotAmt_Cash, ect.wPeriodCodeIn, ect.wPrtPage, ect.wPrtRow, ect.wLinkRefNo, 
			ect.wMonthlyRowID, ect.wGuid, ect.wUpdBy, ect.wUpdDt, ect.wInterestYearMth, ect.wIsInterest, ect.wFxRate, ect.wToken, ect.wIOURefNo, ect.wSysRemark, 
			ect.wLineGrp
			FROM RollsMary.dbo.eChipTran AS ect WITH (NOLOCK)
			LEFT JOIN cteAllWriteChipTran wct ON wct.RowID = ect.RowID
			WHERE wct.RowID IS NULL
		), cteAllChipTran AS (
			SELECT RowID,wCompNo,wAgentCodeIn,wAuthBy,wCustomerRid,wCurrCode,wCageCodeIn,wDate,wCurDateTime,
			wShift,wIsInternal,wIsTransfer,wOrgDate,wCounter,wTranType,wRefNo,wChipCode,wCashChip,wNNChip,
			wCashChip_ToNew,wNNChip_ToNew,wStoreType,wType,wRemark,wStatus,wLastSettleDate,wTotSetAmt_Cash,
			wTotSetAmt_NN,wGrpTotAmt_Cash,wLocGrpTotAmt_Cash,wPeriodCodeIn,wPrtPage,wPrtRow,wLinkRefNo,
			wMonthlyRowID,wGuid,wUpdBy,wUpdDt,wInterestYearMth,wIsInterest,wFxRate,wToken, wIOURefNo, wSysRemark,
			wLineGrp
			FROM cteAllWriteChipTran
			UNION ALL
			SELECT RowID,wCompNo,wAgentCodeIn,wAuthBy,wCustomerRid,wCurrCode,wCageCodeIn,wDate,wCurDateTime,
			wShift,wIsInternal,wIsTransfer,wOrgDate,wCounter,wTranType,wRefNo,wChipCode,wCashChip,wNNChip,
			wCashChip_ToNew,wNNChip_ToNew,wStoreType,wType,wRemark,wStatus,wLastSettleDate,wTotSetAmt_Cash,
			wTotSetAmt_NN,wGrpTotAmt_Cash,wLocGrpTotAmt_Cash,wPeriodCodeIn,wPrtPage,wPrtRow,wLinkRefNo,
			wMonthlyRowID,wGuid,wUpdBy,wUpdDt,wInterestYearMth,wIsInterest,wFxRate,wToken, wIOURefNo, wSysRemark,
			wLineGrp 
			FROM cteAllReadChipTran
		)
		SELECT * INTO #sAllChipTran FROM cteAllChipTran;

		--IF @sBeginTranCount = 0 BEGIN

	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...

	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
            IF @pActionType = 'I' BEGIN
				-- 修正Client 端 Date, Shift, Period 不正確問題

				WITH cteWriteCompShift AS (
					SELECT ecs.RowID, ecs.wCompNo, ecs.wCageCodeIn, ecs.wDate, ecs.wShift, ecs.wStartDateTime, ecs.wEndDateTime, ecs.wComplete, ecs.wUpdBy, ecs.wUpdDt, ecs.wLineGrp FROM RollsMary_Offline.dbo.eCompShift ecs
				), cteReadCompShift AS (
					SELECT ecs.RowID, ecs.wCompNo, ecs.wCageCodeIn, ecs.wDate, ecs.wShift, ecs.wStartDateTime, ecs.wEndDateTime, ecs.wComplete, ecs.wUpdBy, ecs.wUpdDt, ecs.wLineGrp FROM RollsMary.dbo.eCompShift ecs
					LEFT JOIN cteWriteCompShift wcs ON wcs.wCompNo = ecs.wCompNo
					AND wcs.wCageCodeIn = ecs.wCageCodeIn
					AND wcs.wDate = ecs.wDate
					AND wcs.wShift = ecs.wShift
					WHERE wcs.wCompNo IS NULL
					AND wcs.wCageCodeIn IS NULL
					AND wcs.wDate IS NULL
					AND wcs.wShift IS NULL
				), cteAllCompShift AS (
					SELECT ecs.RowID, ecs.wCompNo, ecs.wCageCodeIn, ecs.wDate, ecs.wShift, ecs.wStartDateTime, ecs.wEndDateTime, ecs.wComplete, ecs.wUpdBy, ecs.wUpdDt, ecs.wLineGrp FROM cteWriteCompShift ecs
					UNION ALL
					SELECT ecs.RowID, ecs.wCompNo, ecs.wCageCodeIn, ecs.wDate, ecs.wShift, ecs.wStartDateTime, ecs.wEndDateTime, ecs.wComplete, ecs.wUpdBy, ecs.wUpdDt, ecs.wLineGrp FROM cteReadCompShift ecs
				), cteAllWriteSettlePeriod AS (
					SELECT msp.RowID, msp.wCompNo, msp.wCageCodeIn, msp.wPeriodCodeIn, msp.wYear, msp.wMonth, msp.wPeriod, msp.wStartDate, msp.wEndDate, msp.wStartDateTime, msp.wEndDateTime, msp.wUpdBy, msp.wUpdDt
					FROM RollsMary_Offline.dbo.mSettlePeriod msp
				), cteAllReadSettlePeriod AS (
					SELECT msp.RowID, msp.wCompNo, msp.wCageCodeIn, msp.wPeriodCodeIn, msp.wYear, msp.wMonth, msp.wPeriod, msp.wStartDate, msp.wEndDate, msp.wStartDateTime, msp.wEndDateTime, msp.wUpdBy, msp.wUpdDt
					FROM RollsMary.dbo.mSettlePeriod msp
					LEFT JOIN cteAllWriteSettlePeriod wsp
					ON wsp.wCompNo = msp.wCompNo
					AND wsp.wCageCodeIn = msp.wCageCodeIn
					AND wsp.wPeriodCodeIn = msp.wPeriodCodeIn
					WHERE wsp.wCompNo IS NULL
					AND wsp.wCageCodeIn IS NULL
					AND wsp.wperiodCodeIn IS NULL
				), cteAllSettlePeriod AS (
					SELECT RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt FROM cteAllWriteSettlePeriod
					UNION ALL
					SELECT RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt FROM cteAllReadSettlePeriod
				)
				UPDATE
                	ds
                SET
                	wCurDateTime = DATEADD(millisecond, ISNULL(ds.RowID,0), dbo.fnUTC8Now()),
                	wPeriodCodeIn = sp.wPeriodCodeIn,
                    wDate = cs.wDate,
                    wShift = cs.wShift
       			FROM
                	#sDataSet_SetChipTran ds
                INNER JOIN
                	cteAllCompShift cs (NOLOCK) ON ds.wCompNo = cs.wCompNo AND ds.wCageCodeIn = cs.wCageCodeIn AND cs.wComplete = 0
                INNER JOIN
                	cteAllSettlePeriod sp (NOLOCK) ON cs.wDate BETWEEN sp.wStartDate AND sp.wEndDate AND sp.wCompNo = ds.wCompNo AND sp.wCageCodeIn = ds.wCageCodeIn
                WHERE
                	ds.wDate != cs.wDate OR ds.wShift != cs.wShift OR ds.wPeriodCodeIn != sp.wPeriodCodeIn

            END

	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END

	        IF @pActionType = 'I' BEGIN

				-- Check Chip B Withdrawal is not performed when offline
				IF ((SELECT COUNT(*) FROM #sDataSet_SetChipTran WHERE wType = 'B' AND wTranType = 'CR') > 0 AND
					@sIsOnline = 'N')
				BEGIN
					SET @pErrCode = 10001010;
					RAISERROR(N'離線時, 提款無法進行', 16, 1);
				END;

				-----------------------------------------------------------------------------------------              

				-- Check wTotSetAmt_Cash = wAmount 
				-- 檢查提款額是否等於存額 (存單)
				IF (SELECT COUNT(*) FROM #sDataSet_SetChipTran WHERE wType = 'I' AND wTranType = 'CR') > 0
				BEGIN
					IF(SELECT COUNT(*)
					FROM #sDataSet_SetChipTran data  
					INNER JOIN #sAllChipTran ct 
					ON ct.wRefNo = data.wRefNo
					AND ct.wTranType != data.wTranType
					AND ct.wType = data.wType
					AND ct.wCashChip = data.wCashChip
					AND ct.wStatus = 'O'
					WHERE data.wType = 'I' AND data.wTranType = 'CR') <1
					BEGIN
						SET @pErrCode = 10001001;
						--RAISERROR ('Settle Amount Not equal', 16, 1);
						RAISERROR (N'提單金額與存單金額有出入', 16, 1);
					END
				END
				-----------------------------------------------------------------------------------------              

				-- Check insert Agent 
				IF (SELECT COUNT(1)
					FROM #sDataSet_SetChipTran ds
					INNER JOIN RollsMary.dbo.mAgent ma
					ON ds.wAgentCodeIn = ma.wAgentCodeIn
					WHERE ma.wStatus = 'T') > 0
				BEGIN
					SET @pErrCode = 10001008;
					RAISERROR (N'戶口已停用,不能交收', 16, 1);
				END

				-----------------------------------------------------------------------------------------              

				-- Check insert Agent 
				IF (SELECT COUNT(1)
					FROM #sDataSet_SetChipTran ds
					INNER JOIN RollsMary.dbo.mAgent ma
					ON ds.wAgentCodeIn = ma.wAgentCodeIn
					WHERE ma.wStatus = 'I') > 0
				BEGIN
					SET @pErrCode = 10001009;
					RAISERROR (N'不活躍戶口,不能交收', 16, 1);
				END

				-----------------------------------------------------------------------------------------              

				-- Check insert StoreType 
				--STORE_C		=	現金		
				--STORE_CC		=	現金碼	
				--STORE_CH		=	本票		
				--WIN_R			=	匯款		
				--WIN_C			=	佣金		
				--WIN			=	贏錢		

				IF (SELECT COUNT(1)
					FROM #sDataSet_SetChipTran 
					WHERE wType = 'B' AND ISNULL(wStoreType,'') NOT in ('STORE_C','STORE_CC','STORE_CH','WIN_R','WIN_C','WIN')) > 0
				BEGIN
					SET @pErrCode = 10001002;
					--RAISERROR ('Store Type invalid to insert', 16, 1);
					RAISERROR (N'存款類型錯誤', 16, 1);
				END

				-----------------------------------------------------------------------------------------
				-- Check insert Comp and Cage 
				IF (SELECT COUNT(1)
					FROM #sDataSet_SetChipTran ds
					LEFT JOIN RollsMary.dbo.mCage mc
					ON ds.wCompNo = mc.wCompNo
					AND ds.wCageCodeIn = mc.wCageCodeIn
					WHERE mc.wCageCode IS NULL) > 0
				BEGIN
					SET @pErrCode = 10001003;
					--RAISERROR ('Store Type invalid to insert', 16, 1);
					RAISERROR (N'公司場館錯誤', 16, 1);
				END

				-----------------------------------------------------------------------------------------              

				-- Check insert company currcode available
				-- 檢查公司可用貨幣
				--IF (SELECT COUNT(1)
				--	FROM #sDataSet_SetChipTran ect
				--	INNER JOIN RollsMary.dbo.mCompany mc
				--		ON mc.wCompNo = ect.wCompNo
				--	WHERE mc.wCurrCodeAvailable NOT LIKE '%' + ect.wCurrCode + '%') > 0
				--BEGIN 
				--	SET @pErrCode = 10001004;
				--	--RAISERROR ('Currency invalid to insert', 16, 1);
				--	RAISERROR (N'該場館不支持該貨幣', 16, 1);
				--END

				-----------------------------------------------------------------------------------------              

				-- Fill back data when chip I
				-- 存單還單補回資料
				IF (SELECT COUNT(*) FROM #sDataSet_SetChipTran WHERE wType = 'I' AND wTranType = 'CR') > 0
				BEGIN

					UPDATE Data SET
					Data.wStatus = 'C'					
					FROM #sDataSet_SetChipTran Data 
					INNER JOIN #sAllChipTran ct
					ON Data.wRefNo = ct.wRefNo 
					AND Data.wType = 'I'
					AND Data.wTranType = 'CR'
					WHERE ct.wTranType IN ('CS')

					UPDATE ct SET
					ct.wStatus = 'C' 
					,ct.wTotSetAmt_Cash = ct.wCashChip					
					FROM eChipTran ct
					INNER JOIN #sDataSet_SetChipTran Data 
					ON Data.wRefNo = ct.wRefNo 
					AND Data.wType = 'I'
					AND Data.wTranType = 'CR'
					WHERE ct.wTranType IN ('CS')
				END  

								
				-- 檢查存卡存入後會否負數
				IF (SELECT COUNT(*) FROM #sDataSet_SetChipTran WHERE wType = 'B') > 0
				BEGIN
  
					DECLARE @sWithDrawal NUMERIC(18,6) = 0
					DECLARE @sTllWithDrawal NUMERIC(18,6) = 0
					                
					SELECT @sWithDrawal = CASE WHEN ds.wStoreType IN ('WIN','WIN_C','WIN_R') THEN ISNULL(ab.wChip_Win,0) ELSE ISNULL(ab.wChip_Store,0) END + (ds.wCashChip * CASE WHEN ds.wTranType = 'CS' THEN 1 ELSE -1 END)
					, @sTllWithDrawal = ISNULL(ab.wStoreCashChip,0) + (ds.wCashChip * CASE WHEN ds.wTranType = 'CS' THEN 1 ELSE -1 END)					
					FROM #sDataSet_SetChipTran ds
					LEFT JOIN RollsMary.dbo.mAgentBal ab 
					ON ds.wAgentCodeIn = ab.wAgentCodeIn
					AND ds.wCompNo = ab.wCompNo
					AND ds.wCageCodeIn = ab.wCageCodeIn
					AND ds.wCounter = ab.wCounter
					AND ds.wCurrCode = ab.wCurrCode
					WHERE ds.wType = 'B' 

					IF (SELECT COUNT(*)
					FROM #sDataSet_SetChipTran ds
					INNER JOIN RollsMary.dbo.mAgent ag
					ON ds.wAgentCodeIn = ag.wAgentCodeIn
					WHERE ds.wType = 'B'
					AND (@sWithDrawal < 0 OR @sTllWithDrawal < 0) AND ag.wStoreNegative = 'N') > 0
					BEGIN
  
					-- Temp Keep Log.............
					--------------------------------------------------------------------------------------------------------------------------
					DECLARE         	
					@sLogRtnCodeLog INT,
					@sLogErrMessageLog NVARCHAR(4000) = '',
					@sTmpErrMsg NVARCHAR(max) = '',
					@sThrowErrMsg NVARCHAR(1000) = ''

					SELECT 
					@sTmpErrMsg =  
					CONCAT(
					'wGuid : ', ds.wGuid,CHAR(10),CHAR(11),CHAR(10),CHAR(11),
					'wRemark : ', ds.wRemark,CHAR(10),CHAR(11),CHAR(10),CHAR(11),
					'wSysRemark : ', ds.wSysRemark,CHAR(10),CHAR(11),CHAR(10),CHAR(11),
					'AgentCodeIn : ', ds.wAgentCodeIn,CHAR(10),CHAR(11),CHAR(10),CHAR(11),
					'wCompNo : ', ds.wCompNo,CHAR(10),CHAR(11),CHAR(10),CHAR(11),
					'wCageCodein : ', ds.wCageCodeIn,CHAR(10),CHAR(11),CHAR(10),CHAR(11),
					'wCounter : ', ds.wCounter,CHAR(10),CHAR(11),CHAR(10),CHAR(11),
					'wTranType : ', ds.wTranType,CHAR(10),CHAR(11),CHAR(10),CHAR(11),
					'wStoreType : ', ds.wStoreType,CHAR(10),CHAR(11),CHAR(10),CHAR(11),
					'wCurrCode : ', ds.wCurrCode,CHAR(10),CHAR(11),CHAR(10),CHAR(11),
					'wCashChip : ', ds.wCashChip,CHAR(10),CHAR(11),CHAR(10),CHAR(11),
					'wStoreCashChip Win : ', ISNULL(ab.wChip_Win,0) ,CHAR(10),CHAR(11),CHAR(10),CHAR(11),
					'wStoreCashChip Store : ', ISNULL(ab.wChip_Store,0) ,CHAR(10),CHAR(11),CHAR(10),CHAR(11),
					'wStoreCashChip Total : ', ISNULL(ab.wStoreCashChip,0) ,CHAR(10),CHAR(11),CHAR(10),CHAR(11),
					'@sWithDrawal : ', @sWithDrawal,CHAR(10),CHAR(11),CHAR(10),CHAR(11),
					'@@sTllWithDrawal : ', @sTllWithDrawal,CHAR(10),CHAR(11),CHAR(10),CHAR(11)
					)
					,@sThrowErrMsg = CONCAT(
					N'場館不能負數 ',CHAR(10)
					, N'戶口: ', ag.wAgentCode_DisPlay,CHAR(10)
					, N'場館: ', mc.wCName,CHAR(10)
					, N'貨幣: ', ds.wCurrCode,CHAR(10)
					, N'提款類型: ', CASE WHEN ds.wStoreType = 'WIN' THEN N'贏錢' ELSE N'存C' END,CHAR(10)
					, N'提款金額: ', FORMAT(ds.wCashChip,'##,##0.##'),CHAR(10),CHAR(10)
					, N'該館當前 贏錢 結存: ', FORMAT(ISNULL(ab.wChip_Win,0),'##,##0.##') ,CHAR(10)   
					, N'該館當前 存C 結存: ', FORMAT(ISNULL(ab.wChip_Store,0),'##,##0.##') ,CHAR(10)
					, N'該館當前總結存: ', FORMAT(ISNULL(ab.wStoreCashChip,0),'##,##0.##') ,CHAR(10)              
					)			
					FROM #sDataSet_SetChipTran ds
					LEFT JOIN RollsMary.dbo.mAgentBal ab 
					ON ds.wAgentCodeIn = ab.wAgentCodeIn
					AND ds.wCompNo = ab.wCompNo
					AND ds.wCageCodeIn = ab.wCageCodeIn
					AND ds.wCounter = ab.wCounter
					AND ds.wCurrCode = ab.wCurrCode
					INNER JOIN RollsMary.dbo.mAgent ag
					ON ds.wAgentCodeIn = ag.wAgentCodeIn
					INNER JOIN RollsMary.dbo.mCage mc
					ON ds.wCageCodeIn = mc.wCageCodeIn
					WHERE ds.wType = 'B' --AND ds.wTranType = 'CR'

			        PRINT @sTmpErrMsg	
					--------------------------------------------------------------------------------------------------------------------------  
                    
						SET @pErrCode = 10001005;
						RAISERROR (@sThrowErrMsg, 16, 1);
					END
					  
				END              


				-----------------------------------------------------------------------------------------

				-- Fill RefNo for Chip I				
				Declare @sRefNo AS VARCHAR(15), @sCompNo AS INT, @sLocationGrp AS VARCHAR(15),@vXML XML, @sIsOffline CHAR(1), @sType VARCHAR(20);
				SET @sRefNo = ''
				SET @sCompNo = -1
				SET @sLocationGrp = ''

				IF (SELECT COUNT(*) FROM #sDataSet_SetChipTran WHERE wType = 'I' AND wTranType = 'CS') > 0
				BEGIN
					SELECT @sRecCount = COUNT(*), @sRuningIndex = 1, @sIsOffline = MAX(wIsOffline) FROM #sDataSet_SetChipTran

					SET @sType = 'CHIPI_DO'

					WHILE @sRuningIndex <= @sRecCount BEGIN

						IF (SELECT COUNT(*) FROM #sDataSet_SetChipTran WHERE wRowNum = @sRuningIndex AND wType = 'I' AND wTranType = 'CS') > 0
						BEGIN

							SELECT @sLocationGrp = mc.wLocationGrp, 
							@sRefNo = data.wRefNo
							FROM #sDataSet_SetChipTran data
							INNER JOIN RollsMary.dbo.mCompany mc
							ON data.wCompNo = mc.wCompNo
							WHERE wRowNum = @sRuningIndex

							IF(ISNULL(@sRefNo,'') <> '') BEGIN
								IF (SELECT COUNT(*) FROM #sAllChipTran WHERE wRefNo = @sRefNo) > 0 BEGIN
									SET @pErrCode = 10001006;
									SET @pErrMsg = 'Duplicate Reference No.';
									RAISERROR (@pErrMsg, 16, 1);
								END
							END

							IF ((SELECT TOP 1 mst.wValue FROM RollsMary.dbo.mSysTable mst WHERE mst.wItemCode = 'IS_AUTOGEN_CHIPI_D_REFNO') = 'Y' OR ISNULL(@sRefNo,'') = '')
							BEGIN
								exec RollsMary.dbo.spaGetAutoGenRefNo @sCompNo,@sLocationGrp,@sType,@sRefNo output

								UPDATE #sDataSet_SetChipTran SET wRefNo = @sRefNo WHERE wRowNum = @sRuningIndex
							END
						END

						SET @sRuningIndex = @sRuningIndex + 1;
					END
				END

				--------------------------------------------------------------------------------------------------
				-- Set RowID by Sequence
				UPDATE #sDataSet_SetChipTran SET RowID = 0;
				SELECT @sRecCount = COUNT(*), @sRuningIndex = 1 FROM #sDataSet_SetChipTran
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId_Offline @pMainCompNo, @sThisTableName, @sRowID OUTPUT

					UPDATE #sDataSet_SetChipTran SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END
                

				--Double Check Type I RefNo
				IF (SELECT COUNT(*) FROM #sDataSet_SetChipTran WHERE wType = 'I' AND wTranType = 'CS') > 0
				BEGIN

					IF(SELECT COUNT(*) 
					FROM #sDataSet_SetChipTran ds
					INNER JOIN #sAllChipTran ct 
					ON ds.wType = 'I'
					AND ds.wTranType = 'CS'
					AND ds.wRefNo = ct.wRefNo)>0 BEGIN

						SET @pErrCode = 10001006;
						SET @pErrMsg = 'Duplicate Reference No.';
						RAISERROR (@pErrMsg, 16, 1);

					END 

				END

                
				-- MAIN Logic here, example here is inserting dataset to eChipTran
				INSERT INTO 
					[dbo].[eChipTran](RowID,wCompNo,wCageCodeIn,wDate,wCurDateTime,
	                    wShift,wOrgDate,wCounter,wTranType,wAgentCodeIn,
	                    wDepositor,wRefNo,wChipCode,wCashChip,wNNChip,
	                    wCashChip_ToNew,wNNChip_ToNew,wStoreType,wType,wRemark,
	                    wStatus,wLastSettleDate,wTotSetAmt_Cash,wTotSetAmt_NN,wPeriodCodeIn,
	                    wPrtPage,wPrtRow,wLinkRefNo,wGuid,wUpdBy,
	                    wUpdDt,wGrpTotAmt_Cash,wIsInternal,wIsInterest,wInterestYearMth,
	                    wAuthBy,wIOURefNo,wGuidType,wCustomerRid,wSettleInstantTranNo,
	                    wCurrCode,wFxRate,wMonthlyRowID,wToken,wIsTransfer,wSysRemark)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eChipTran','','N','N','N','') to get below string
					RowID,wCompNo,wCageCodeIn,wDate,wCurDateTime,
	                    wShift,wOrgDate,wCounter,wTranType,wAgentCodeIn,
	                    wDepositor,wRefNo,wChipCode,wCashChip,wNNChip,
	                    wCashChip_ToNew,wNNChip_ToNew,wStoreType,wType,wRemark,
	                    wStatus,wLastSettleDate,wTotSetAmt_Cash,wTotSetAmt_NN,wPeriodCodeIn,
	                    wPrtPage,wPrtRow,wLinkRefNo,wGuid,wUpdBy,
	                    wUpdDt,wGrpTotAmt_Cash,wIsInternal,wIsInterest,wInterestYearMth,
	                    wAuthBy,wIOURefNo,wGuidType,wCustomerRid,wSettleInstantTranNo,
	                    wCurrCode,wFxRate,wMonthlyRowID,wToken,wIsTransfer,wSysRemark
				FROM
					#sDataSet_SetChipTran

				--/*******************************************Cal Rove*********************************************/
				--DECLARE @sGUID VARCHAR(30);

				--SELECT @sGUID = sdssct.wGuid FROM #sDataSet_SetChipTran AS sdssct;

				--EXEC util.CalRoveTran
				--    @pMainCompNo = @pMainCompNo,
				--    @pGuid = @sGUID, -- varchar(30)
				--    @pType = 'CHIPB'; -- varchar(10)

				--Offline Tran Dtl Row Mapping
				INSERT INTO #sDataSet_OfflineRIDMapping
				        ( RowID,
				          wHeadTranDtlRID ,
						  wTailTranDtlRID ,
				          wTableName,
				          wOfflineRID,
				          wMappingStr,
				          wOnlineRID,
						  wIsDeleted
				        )
				SELECT 0,
					   0,
					   0,
					   'eChipTran',
					   ds.RowID,
					   ds.wGuid,
					   0,
					   'Y'
				FROM #sDataSet_SetChipTran ds;
				
	        END
	        ELSE IF @pActionType = 'U' BEGIN
			
				--TranLog orig data
				SELECT @sChipTranOrgXML = 
						(SELECT c.*  FROM #sAllChipTran c INNER JOIN
	            			#sDataSet_SetChipTran tmp ON c.RowID = tmp.RowID
							FOR XML RAW('Record'), ROOT('DataSet'));

							
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ct
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('eChipTran','','N','N','Y','tmp') to get below string
						wCompNo = tmp.wCompNo,wCageCodeIn = tmp.wCageCodeIn,wDate = tmp.wDate,wCurDateTime = tmp.wCurDateTime,wShift = tmp.wShift,
	                    wOrgDate = tmp.wOrgDate,wCounter = tmp.wCounter,wTranType = tmp.wTranType,wAgentCodeIn = tmp.wAgentCodeIn,wDepositor = tmp.wDepositor,
	                    wRefNo = tmp.wRefNo,wChipCode = tmp.wChipCode,wCashChip = tmp.wCashChip,wNNChip = tmp.wNNChip,wCashChip_ToNew = tmp.wCashChip_ToNew,
	                    wNNChip_ToNew = tmp.wNNChip_ToNew,wStoreType = tmp.wStoreType,wType = tmp.wType,wRemark = tmp.wRemark,wStatus = tmp.wStatus,
	                    wLastSettleDate = tmp.wLastSettleDate,wTotSetAmt_Cash = tmp.wTotSetAmt_Cash,wTotSetAmt_NN = tmp.wTotSetAmt_NN,wPeriodCodeIn = tmp.wPeriodCodeIn,wPrtPage = tmp.wPrtPage,
	                    wPrtRow = tmp.wPrtRow,wLinkRefNo = tmp.wLinkRefNo,wGuid = tmp.wGuid,wUpdBy = tmp.wUpdBy,wUpdDt = tmp.wUpdDt,
	                    wGrpTotAmt_Cash = tmp.wGrpTotAmt_Cash,wIsInternal = tmp.wIsInternal,wIsInterest = tmp.wIsInterest,wInterestYearMth = tmp.wInterestYearMth,wAuthBy = tmp.wAuthBy,
	                    wIOURefNo = tmp.wIOURefNo,wGuidType = tmp.wGuidType,wCustomerRid = tmp.wCustomerRid,wSettleInstantTranNo = tmp.wSettleInstantTranNo,wCurrCode = tmp.wCurrCode,
	                    wFxRate = tmp.wFxRate,wMonthlyRowID = tmp.wMonthlyRowID,wToken = tmp.wToken,wIsTransfer = tmp.wIsTransfer--, wSysRemark = tmp.wSysRemark
	            FROM
	            	[dbo].[eChipTran] ct 
	            INNER JOIN
	            	#sDataSet_SetChipTran tmp ON ct.RowID = tmp.RowID
	        END
			ELSE IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[eChipTran] WHERE RowID IN (SELECT RowID FROM #sDataSet_SetChipTran);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*


				/*
				--Void 提存卡機制

				加入相反記錄 ** Current DateShift

				-----------------------------------------------------

				--Void 提存單機制

				Void 存單
				多加一張 提單 	

				Void 提單				
				多加一張 "負數" 提單
				原存單status = 'O'

				********************************
				呢部份會分開兩次獨立處理
				因為如果用GUID ROLLBACK 兩條記錄都會獨立執行
				-------------------------------------------

				Void 部份提單
				部份提單會自動 提取全部後 加入新存單
				所以
				對新存單執行 Void 存單 程序				
				對原提單執行 Void 提單 程序
				********************************

				*/

				IF (SELECT COUNT(*) FROM #sDataSet_SetChipTran WHERE wType = 'B') > 0
				BEGIN					
					UPDATE #sDataSet_SetChipTran SET wTranType = CASE WHEN wTranType = 'CS' THEN 'CR' ELSE 'CS' END									
				END              
				ELSE IF (SELECT COUNT(*) FROM #sDataSet_SetChipTran WHERE wType = 'I') > 0
				BEGIN

				  	UPDATE ct SET
					ct.wStatus = 'O'
					,ct.wTotSetAmt_Cash = 0	
					FROM dbo.eChipTran ct
					INNER JOIN #sDataSet_SetChipTran sds ON sds.wRefNo = ct.wRefNo
					WHERE ct.wTranType = 'CS' AND ct.wType = 'I'

  					UPDATE ct SET
					ct.wStatus = 'C' 
					FROM eChipTran ct
					INNER JOIN #sDataSet_SetChipTran Data 
					ON Data.RowID = ct.RowID               
					
					UPDATE #sDataSet_SetChipTran SET wTranType = 'CR', wCashChip = wCashChip * CASE WHEN wTranType = 'CR' THEN -1 ELSE 1 END, wStatus = 'C'	

				END        				

				---------------------------------- Check Agent Bal ----------------------------------------------
				DECLARE @sCheckCredit INT = 0;

				WITH cteDayRate AS (
					SELECT wCurr AS wCurrCode
						,wToCurr AS wToCurrCode
						,wFxRate
					FROM RollsMary.dbo.fnGetCurrListByDate('', 'HKD', dbo.fnUTC8Now())
				),cteAgentBalSum AS (
					SELECT ab.wAgentCodeIn
					,ab.wCurrCode
					,SUM(ISNULL(ab.wStoreCashChip,0) - ISNULL(ab.wHoldChipAmt,0)) AS wBalAmount
					FROM RollsMary.dbo.mAgentBal ab
					RIGHT JOIN (
						SELECT wAgentCodeIn
							,wCurrCode
						FROM #sDataSet_SetChipTran
						WHERE wType = 'B'
							AND wTranType = 'CR'
						GROUP BY wAgentCodeIn
							,wCurrCode
					) Dtl ON ab.wAgentCodeIn = Dtl.wAgentCodeIn	--AND ab.wCurrCode = Dtl.wCurrCode
					GROUP BY ab.wAgentCodeIn,ab.wCurrCode
				), cteAgentBalSum_HKD AS (
					SELECT ab.wAgentCodeIn
					, SUM(ab.wBalAmount * dr.wFxRate) AS wBalAmountHKD
					FROM cteAgentBalSum ab 
					INNER JOIN cteDayRate dr
					ON ab.wCurrCode = dr.wCurrCode
					GROUP BY ab.wAgentCodeIn 
				), cteTransferSum_HKD AS (
					SELECT wAgentCodeIn				
						,SUM(wCashChip * dr.wFxRate) AS wAmountHKD
					FROM #sDataSet_SetChipTran tmd
					INNER JOIN cteDayRate dr
					ON tmd.wCurrCode = dr.wCurrCode
					WHERE wType = 'B'
							AND wTranType = 'CR'
					GROUP BY wAgentCodeIn				
				)


				SELECT @sCheckCredit = COUNT(1)
				FROM (
					SELECT ts.wAgentCodeIn
						,ISNULL(cteabs.wBalAmountHKD,0) 
						- ts.wAmountHKD 
						- CASE WHEN ag.wStoreNegative = 'Y' THEN ISNULL(ag.wStoreNegativeAmt, 0) ELSE 0 END AS wTotSetAmt_Cash 
					FROM cteTransferSum_HKD ts
					LEFT JOIN cteAgentBalSum_HKD cteabs
						ON ts.wAgentCodeIn = cteabs.wAgentCodeIn
					INNER JOIN RollsMary.dbo.mAgent ag
						ON ag.wAgentCodeIn = ts.wAgentCodeIn
					) AS checking
				WHERE wTotSetAmt_Cash < 0	

				IF (@sCheckCredit > 0)
				BEGIN

					SELECT @pErrMsg = CONCAT('wCompNo : ',wCompNo,' wAgentCodeIn : ',wAgentCodeIn,' wCurrCode :',wCurrCode,' wAmount',wCashChip)
					FROM #sDataSet_SetChipTran

					SET @pErrCode = 10001007;
					SET @pErrMsg = CONCAT('Not enough Credit - Void',@pErrMsg);
					RAISERROR (@pErrMsg, 16, 1);
				END

				---------------------------------------------------------------------------------------------------------------------

				-- Cal running Balance Amount
				--SELECT @sRecCount = COUNT(*), @sRuningIndex = 1 FROM #sDataSet_SetChipTran
				--WHILE @sRuningIndex <= @sRecCount BEGIN

				--		Set @wTotSetAmt_Cash = 0
				--		Set @wGrpTotSetAmt_Cash = 0

				--		SELECT @wTotSetAmt_Cash = ROUND(
				--		(case when wTranType = 'CS' then 1 else -1 end) * wCashChip 												
				--		+ IsNull((SELECT ab.wStoreCashChip 
				--					FROM mAgentBal Ab
				--					INNER JOIN #sDataSet_SetChipTran data
				--					on ab.wAgentCodeIn = data.wAgentCodeIn
				--					AND ab.wCompNo = data.wCompNo
				--					AND ab.wCurrCode = data.wCurrCode
				--					AND data.wRowNum = @sRuningIndex
				--					AND data.wType = 'B'),0),4)							
				--		FROM #sDataSet_SetChipTran where wRowNum <= @sRuningIndex AND wType = 'B'


				--		SELECT @wGrpTotSetAmt_Cash = ROUND(
				--		(case when wTranType = 'CS' then 1 else -1 end) * wCashChip 												
				--		+ IsNull((SELECT sum(ab.wStoreCashChip) 
				--					FROM mAgentBal Ab
				--					INNER JOIN #sDataSet_SetChipTran data
				--					on ab.wAgentCodeIn = data.wAgentCodeIn
				--					AND ab.wCurrCode = data.wCurrCode
				--					AND data.wRowNum = @sRuningIndex
				--					AND data.wType = 'B'
				--					INNER JOIN mCompany mc 
				--					ON ab.wCompNo = mc.wCompNo
				--					),0),4)						
				--		FROM #sDataSet_SetChipTran where wRowNum <= @sRuningIndex AND wType = 'B'


				--	update #sDataSet_SetChipTran Set wTotSetAmt_Cash = @wTotSetAmt_Cash, wGrpTotAmt_Cash = @wGrpTotSetAmt_Cash where wRowNum = @sRuningIndex
				--	SET @sRuningIndex = @sRuningIndex + 1;
				--END   

				-- Set RowID by Sequence
				UPDATE #sDataSet_SetChipTran SET RowID = 0;
				SELECT @sRecCount = COUNT(*), @sRuningIndex = 1 FROM #sDataSet_SetChipTran
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowID_Offline @pMainCompNo, @sThisTableName, @sRowID OUTPUT

					UPDATE #sDataSet_SetChipTran SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
					SET @sRuningIndex = @sRuningIndex + 1;
				END    		        

				INSERT INTO 
					[dbo].[eChipTran](RowID,wCompNo,wCageCodeIn,wDate,wCurDateTime,
						wShift,wOrgDate,wCounter,wTranType,wAgentCodeIn,
						wDepositor,wRefNo,wChipCode,wCashChip,wNNChip,
						wCashChip_ToNew,wNNChip_ToNew,wStoreType,wType,wRemark,
						wStatus,wLastSettleDate,wTotSetAmt_Cash,wTotSetAmt_NN,wPeriodCodeIn,
						wPrtPage,wPrtRow,wLinkRefNo,wGuid,wUpdBy,
						wUpdDt,wGrpTotAmt_Cash,wIsInternal,wIsInterest,wInterestYearMth,
						wAuthBy,wIOURefNo,wGuidType,wCustomerRid,wSettleInstantTranNo,
						wCurrCode,wFxRate,wMonthlyRowID,wToken,wIsTransfer,wSysRemark)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eChipTran','','N','N','N','') to get below string
					RowID,wCompNo,wCageCodeIn,wDate,wCurDateTime,
						wShift,wOrgDate,wCounter,wTranType,wAgentCodeIn,
						wDepositor,wRefNo,wChipCode,wCashChip,wNNChip,
						wCashChip_ToNew,wNNChip_ToNew,wStoreType,wType,wRemark,
						wStatus,wLastSettleDate,wTotSetAmt_Cash,wTotSetAmt_NN,wPeriodCodeIn,
						wPrtPage,wPrtRow,wLinkRefNo,wGuid,wUpdBy,
						wUpdDt,wGrpTotAmt_Cash,wIsInternal,wIsInterest,wInterestYearMth,
						wAuthBy,wIOURefNo,wGuidType,wCustomerRid,wSettleInstantTranNo,
						wCurrCode,wFxRate,wMonthlyRowID,wToken,wIsTransfer,wSysRemark
				FROM
					#sDataSet_SetChipTran      

	   --         SET @pErrCode = 1;
				--RAISERROR ('Deleted operation is not allowed', 16, 1);
	        END



			-------------------------------------------------------------------------------------------------------------

			
            IF @pActionType IN('I','U','D') BEGIN
				--TranLog
				SELECT @sChipTranNewXML = 
					(SELECT * FROM #sDataSet_SetChipTran
						FOR XML RAW('Record'), ROOT('DataSet'))
				
				EXEC [spa].[ProcessTranLog] 'eChipTran', NULL, @pActionType, @sChipTranNewXML, @sChipTranOrgXML, @pErrCode OUTPUT, @pErrMsg OUTPUT;

				--SetQueProcs				
			    SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetChipTran
			    SET @sRuningIndex=1;
				DECLARE @dSyncUrl	AS nvarchar(3000);

	            WHILE @sRuningIndex <= @sRecCount BEGIN
					SET @dSyncUrl = NULL;
					SELECT @dAgentCodeIn = wAgentCodeIn,@dXmlRowId=RowID FROM #sDataSet_SetChipTran WHERE wRowNum=@sRuningIndex;
					SELECT TOP 1 @dAgentLineGrp = wLineGrp FROM RollsMary.dbo.mAgent WHERE wAgentCodeIn = @dAgentCodeIn;
					SET @dAgentLineGrp  = ISNULL(@dAgentLineGrp, '');

					SELECT TOP 1 @dSyncUrl = wValue FROM RollsMary.dbo.mSysTable WHERE wItemCode = 'SYNC_URL_' + @dAgentLineGrp;

					IF @dSyncUrl IS NOT NULL
					BEGIN
						--EXEC spa.SynRecToOthLineGrp
						--(
							/*
							@pCompMainNo	 = @pMainCompNo,
							@pTableName		 = 'eChipTran',
							@pRowId			 = @dXmlRowId,
							@pActionType	 = @pActionType, -- I/U/D
							@pAgentLineGrp	 = @dAgentLineGrp,
							@pSyncType		 = 'DEFAULT',  --'DEFAULT', 'PHOTOONLY', 'AGENTONLY'
							@pIsPostNow		 = 0,
							@pErrCode		 = @pErrCode OUTPUT,
							@pErrMsg		 = @pErrMsg OUTPUT
							*/
						--)
						SELECT @vXML=
							(SELECT @pMainCompNo		AS pCompMainNo,
									'eChipTran'			AS pTableName,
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
			END	
			

			-- Return RowID affected
			IF @pRtnTable = 'Y' BEGIN
				SELECT
					@pRtnRowID = RowID
				FROM
	        		#sDataSet_SetChipTran

				SELECT
	        		RowID = RowID
				FROM
	        		#sDataSet_SetChipTran
			END
			ELSE
			BEGIN
				SELECT
					@pRtnRowID = RowID
				FROM
	        		#sDataSet_SetChipTran
			END

			-- Start Offline Tran Dtl Row Mapping Output 20180424
			SET @pOfflineRIDMappingXML = (
				SELECT sdsorm.RowID,
						sdsorm.wHeadTranDtlRID,
						sdsorm.wTailTranDtlRID,
						sdsorm.wTableName,
						sdsorm.wOfflineRID,
						sdsorm.wMappingStr,
						sdsorm.wOnlineRID,
						sdsorm.wIsDeleted
				FROM #sDataSet_OfflineRIDMapping sdsorm
				FOR XML RAW('Record'), ROOT('DataSet')
			);
			-- End Offline Tran Dtl Row Mapping Output 20180424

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

		IF object_id('tempdb..#sDataSet_SetChipTran') IS NOT NULL
			DROP TABLE #sDataSet_SetChipTran

		IF OBJECT_ID('tempdb..#sDataSet_OfflineRIDMapping') IS NOT NULL
			DROP TABLE #sDataSet_OfflineRIDMapping

		IF OBJECT_ID('tempdb..#sAllChipTran') IS NOT NULL
			DROP TABLE #sAllChipTran
			
	END






GO
