SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetUsrChipTran] (
	 @pXML XML,
	 @pActionType CHAR(1),		-- I/U/D
	 @pGuid VARCHAR(30),
	 @pMainCompNo INT,
	 @pNonceToken VARCHAR(64),
	 @pRtnTable CHAR(1),		-- Y | N
	 @pErrCode INT = 0 OUTPUT,
	 @pErrMsg NVARCHAR(200) OUTPUT

	)
AS
	BEGIN
		SET NOCOUNT ON;
        --SET FMTONLY OFF;

		DECLARE
			@sThisTableName VARCHAR(50) = 'eUsrChipTran', -- For RowID
			@sBeginTranCount INT = 0,
			@sRecCount INT = 0,
			@sRuningIndex INT = 1,
			@sRowID BIGINT = 0,
			@sDocHandle INT,
			@dXmlRowId BIGINT,
			@dAgentLineGrp AS NVARCHAR(10),
			@dAgentCodeIn AS VARCHAR(14),
			@sChipTranNewXML XML,  --TranLog
			@sChipTranOrgXML XML,
			@sTTLCR DECIMAL,
			@sTTLCS DECIMAL,
			@sTTLAmt DECIMAL,
			@sNow DATETIME2 = dbo.fnUTC8Now();

		SET @sBeginTranCount = @@trancount;
		SELECT
			@pErrCode = 0,
			@pErrMsg = '';

		EXEC sys.sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

	    --  eUsrChipTran
		SELECT
			wRowNum = ROW_NUMBER() OVER ( ORDER BY wCurDateTime ),
			*
		INTO
			#sDataSet_SetUsrChipTran
		FROM
			OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, wCompNo INT, wCageCodeIn VARCHAR(14), wDate DATE, wCurDateTime DATETIME2, wShift CHAR(1), wOrgDate DATETIME2, wCounter VARCHAR(2), wTranType VARCHAR(2), 
			wUsrRid BIGINT, wAgentCodeIn VARCHAR(14), wDepositor NVARCHAR(50), wCashChip NUMERIC, wTotalAmount NUMERIC, wActualAmount NUMERIC(18, 4), wType CHAR(1), 
			wSysRemark NVARCHAR(1500), wRemark NVARCHAR(1500), wStatus CHAR(1), wTotSetAmt_Cash NUMERIC, wPeriodCodeIn VARCHAR(14), wGuid VARCHAR(30), wUpdBy BIGINT, wUpdDt DATETIME2, 
			wGrpTotAmt_Cash NUMERIC, wAuthBy BIGINT, wCurrCode VARCHAR(3), wFxRate NUMERIC, wLocGrpTotAmt_Cash NUMERIC, wLineGrp NVARCHAR(10)
	    );

        --SELECT dbo.fnGetAllFieldNameInTable('eUsrChipTran','','Y','N','N','tmp') 

		--IF @sBeginTranCount = 0 BEGIN

	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...

		--SELECT
		--	@sTTLCS = ISNULL(SUM(euct.wCashChip), 0)
		--FROM
		--	dbo.eUsrChipTran AS euct
		--WHERE
		--	euct.wTranType = 'CS'
		--	AND euct.wUsrRid = @pUsrRid
		--	AND euct.wStatus = 'O';
		--SELECT
		--	@sTTLCR = ISNULL(SUM(euct.wCashChip), 0)
		--FROM
		--	dbo.eUsrChipTran AS euct
		--WHERE
		--	euct.wTranType = 'CR'
		--	AND euct.wUsrRid = @pUsrRid
		--	AND euct.wStatus = 'O';
		--SET @sTTLAmt = @sTTLCS - @sTTLCR;
		
		BEGIN TRY

            -- 修正Client 端 Date, Shift, Period 不正確問題
			IF @pActionType = 'I'
				BEGIN 
					UPDATE
						ds
					SET	
						ds.wCurDateTime = DATEADD(MILLISECOND, ISNULL(ds.RowID, 0), dbo.fnUTC8Now()),
						ds.wPeriodCodeIn = sp.wPeriodCodeIn,
						ds.wDate = cs.wDate,
						ds.wShift = cs.wShift
					FROM
						#sDataSet_SetUsrChipTran ds
						INNER JOIN dbo.eCompShift cs ( NOLOCK ) ON ds.wCompNo = cs.wCompNo
																   AND ds.wCageCodeIn = cs.wCageCodeIn
																   AND cs.wComplete = 0
						INNER JOIN dbo.mSettlePeriod sp ( NOLOCK ) ON cs.wDate BETWEEN sp.wStartDate AND sp.wEndDate
																	  AND sp.wCompNo = ds.wCompNo
																	  AND sp.wCageCodeIn = ds.wCageCodeIn
					WHERE
						ds.wDate != cs.wDate
						OR ds.wShift != cs.wShift
						OR ds.wPeriodCodeIn != sp.wPeriodCodeIn;
				END;

			-- Try to make the transaction scope as small as possible to reduce locking
            
			IF @sBeginTranCount = 0
				BEGIN
					BEGIN TRAN;
				END;

			IF @pActionType = 'I'
				BEGIN    			

					--IF (
					--	 SELECT
					--		( @sTTLAmt - ISNULL(SUM(sdssuct.wCashChip), 0) )
					--	 FROM
					--		#sDataSet_SetUsrChipTran AS sdssuct
					--	 WHERE
					--		sdssuct.wTranType = 'CR'
					--		AND sdssuct.wUsrRid = @pUsrRid
					--   ) < 0
					--	BEGIN
					--		SET @pErrCode = '999';
					--		SET @pErrMsg = N'The withdraw amount is excessed the existing balance';
					--		RAISERROR (@pErrMsg, 16, 1);
					--	END;
				--------------------------------------------------------------------------------------------------
				-- Set RowID by Sequence
					UPDATE
						#sDataSet_SetUsrChipTran
					SET	
						RowID = 0;
					SELECT
						@sRecCount = COUNT(*),
						@sRuningIndex = 1
					FROM
						#sDataSet_SetUsrChipTran;

					PRINT @sRecCount;

					WHILE @sRuningIndex <= @sRecCount
						BEGIN
							EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
							--PRINT @sRuningIndex;
							UPDATE
								#sDataSet_SetUsrChipTran
							SET	
								RowID = @sRowID,
								wCashChip = CASE WHEN ISNULL(wCashChip, 0) = 0 THEN wTotalAmount
												 ELSE wCashChip
											END,
								wTotSetAmt_Cash = (
													SELECT
														SUM(( CASE WHEN ect.wTranType = 'CS' THEN 1
																   ELSE -1
															  END ) * ect.wCashChip)
													FROM
														dbo.eUsrChipTran AS ect
													WHERE
														ect.wStatus = 'O'
														AND ect.wType = 'B'
														AND ect.wUsrRid = #sDataSet_SetUsrChipTran.wUsrRid
												  )
							WHERE
								wRowNum = @sRuningIndex;
							--PRINT 'FINISH ' + @sRuningIndex;
							SET @sRuningIndex = @sRuningIndex + 1;
						END;

					--SELECT
					--	*
					--FROM
					--	#sDataSet_SetUsrChipTran AS sdssuct;

					IF @pGuid = ''
						BEGIN
							SET @pGuid = dbo.fnGetGuid(@pMainCompNo, 'EMI');
						END;

                
				-- MAIN Logic here, example here is inserting dataset to eUsrChipTran
					INSERT	INTO dbo.eUsrChipTran
							( RowID,
							  wCompNo,
							  wCageCodeIn,
							  wDate,
							  wCurDateTime,
							  wShift,
							  wOrgDate,
							  wCounter,
							  wTranType,
							  wUsrRid,
							  wAgentCodeIn,
							  wDepositor,
							  wCashChip,
							  wType,
							  wSysRemark,
							  wRemark,
							  wStatus,
							  wTotSetAmt_Cash,
							  wPeriodCodeIn,
							  wGuid,
							  wUpdBy,
							  wUpdDt,
							  wGrpTotAmt_Cash,
							  wAuthBy,
							  wCurrCode,
							  wFxRate,
							  wLocGrpTotAmt_Cash,
							  wLineGrp,
							  wActualAmount 
							  )					
					SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eUsrChipTran','','N','N','N','') to get below string
						suct.RowID,
						suct.wCompNo,
						suct.wCageCodeIn,
						suct.wDate,
						suct.wCurDateTime,
						suct.wShift,
						suct.wOrgDate,
						suct.wCounter,
						suct.wTranType,
						suct.wUsrRid,
						suct.wAgentCodeIn,
						ISNULL(mu.wCName, ''),
						suct.wCashChip,
						ISNULL(suct.wType, 'B'),
						ISNULL(suct.wSysRemark, ''),
						ISNULL(suct.wRemark, ''),
						ISNULL(suct.wStatus, 'O'),
						CASE suct.wTranType
						  WHEN 'CS' THEN ISNULL(suct.wTotSetAmt_Cash, 0) + suct.wCashChip
						  ELSE ISNULL(suct.wTotSetAmt_Cash, 0) - suct.wCashChip
						END,
						suct.wPeriodCodeIn,
						CASE WHEN ISNULL(suct.wGuid, '') = '' THEN @pGuid
							 ELSE suct.wGuid
						END,
						ISNULL(suct.wUpdBy, 0),
						ISNULL(suct.wUpdDt, @sNow),
						CASE suct.wTranType
						  WHEN 'CS' THEN ISNULL(suct.wTotSetAmt_Cash, 0) + suct.wCashChip
						  ELSE ISNULL(suct.wTotSetAmt_Cash, 0) - suct.wCashChip
						END,
						ISNULL(suct.wAuthBy, 0),
						ISNULL(suct.wCurrCode, ''),
						ISNULL(suct.wFxRate, 1),
						CASE suct.wTranType
						  WHEN 'CS' THEN ISNULL(suct.wTotSetAmt_Cash, 0) + suct.wCashChip
						  ELSE ISNULL(suct.wTotSetAmt_Cash, 0) - suct.wCashChip
						END,
						ISNULL(suct.wLineGrp, ''),
						ISNULL(suct.wActualAmount, suct.wCashChip)
					FROM
						#sDataSet_SetUsrChipTran suct
						LEFT JOIN dbo.mUsr AS mu ON mu.RowID = suct.wUsrRid;
				END;
			ELSE
				IF @pActionType = 'U'
					BEGIN
			
				--TranLog orig data
						SELECT
							@sChipTranOrgXML = (
												 SELECT
													c.*
												 FROM
													dbo.eUsrChipTran c
													INNER JOIN #sDataSet_SetUsrChipTran tmp ON c.RowID = tmp.RowID
											   FOR
												 XML RAW('Record'),
													 ROOT('DataSet')
											   );

							
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
						UPDATE
							ct
						SET	-- Can use dbo.fnGetAllFieldNameInTable('eUsrChipTran','','N','N','Y','tmp') to get below string							
							ct.wSysRemark = tmp.wSysRemark,
							ct.wRemark = tmp.wRemark,
							ct.wUpdBy = tmp.wUpdBy,
							ct.wUpdDt = tmp.wUpdDt,
							ct.wAuthBy = tmp.wAuthBy
						FROM
							dbo.eUsrChipTran ct
							INNER JOIN #sDataSet_SetUsrChipTran tmp ON ct.RowID = tmp.RowID;
					END;
				ELSE
					IF @pActionType = 'D'
						BEGIN

							IF (
								 SELECT
									COUNT(*)
								 FROM
									#sDataSet_SetUsrChipTran
								 WHERE
									wType = 'B'
							   ) > 0
								BEGIN					
									UPDATE
										#sDataSet_SetUsrChipTran
									SET	
										wTranType = CASE WHEN wTranType = 'CS' THEN 'CR'
														 ELSE 'CS'
													END;									
								END;
                                				
				-- Set RowID by Sequence
							UPDATE
								#sDataSet_SetUsrChipTran
							SET	
								RowID = 0;
							SELECT
								@sRecCount = COUNT(*),
								@sRuningIndex = 1
							FROM
								#sDataSet_SetUsrChipTran;
							WHILE @sRuningIndex <= @sRecCount
								BEGIN
									EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;

									UPDATE
										#sDataSet_SetUsrChipTran
									SET	
										RowID = @sRowID,
										wCashChip = CASE WHEN ISNULL(wCashChip, 0) = 0 THEN wTotalAmount
														 ELSE wCashChip
													END,
										wTotSetAmt_Cash = (
															SELECT
																SUM(( CASE WHEN ect.wTranType = 'CS' THEN 1
																		   ELSE -1
																	  END ) * ect.wCashChip)
															FROM
																dbo.eUsrChipTran AS ect
															WHERE
																ect.wStatus = 'O'
																AND ect.wType = 'B'
																AND ect.wUsrRid = #sDataSet_SetUsrChipTran.wUsrRid
														  )
									WHERE
										wRowNum = @sRuningIndex;
									SET @sRuningIndex = @sRuningIndex + 1;
								END;    		        

							INSERT	INTO dbo.eUsrChipTran
									( RowID,
									  wCompNo,
									  wCageCodeIn,
									  wDate,
									  wCurDateTime,
									  wShift,
									  wOrgDate,
									  wCounter,
									  wTranType,
									  wUsrRid,
									  wAgentCodeIn,
									  wDepositor,
									  wCashChip,
									  wType,
									  wSysRemark,
									  wRemark,
									  wStatus,
									  wTotSetAmt_Cash,
									  wPeriodCodeIn,
									  wGuid,
									  wUpdBy,
									  wUpdDt,
									  wGrpTotAmt_Cash,
									  wAuthBy,
									  wCurrCode,
									  wFxRate,
									  wLocGrpTotAmt_Cash,
									  wLineGrp,
									  wActualAmount 
									  )
							SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eUsrChipTran','','N','N','N','') to get below string
								suct.RowID,
								suct.wCompNo,
								suct.wCageCodeIn,
								suct.wDate,
								suct.wCurDateTime,
								suct.wShift,
								suct.wOrgDate,
								suct.wCounter,
								suct.wTranType,
								suct.wUsrRid,
								suct.wAgentCodeIn,
								ISNULL(suct.wDepositor, ''),
								suct.wCashChip,
								ISNULL(suct.wType, 'B'),
								ISNULL(suct.wSysRemark, ''),
								ISNULL(suct.wRemark, ''),
								ISNULL(suct.wStatus, 'O'),
								CASE suct.wTranType
								  WHEN 'CS' THEN ISNULL(suct.wTotSetAmt_Cash, 0) + suct.wCashChip
								  ELSE ISNULL(suct.wTotSetAmt_Cash, 0) - suct.wCashChip
								END,
								suct.wPeriodCodeIn,
								CASE WHEN ISNULL(suct.wGuid, '') = '' THEN @pGuid
									 ELSE suct.wGuid
								END,
								ISNULL(suct.wUpdBy, 0),
								ISNULL(suct.wUpdDt, @sNow),
								CASE suct.wTranType
								  WHEN 'CS' THEN ISNULL(suct.wTotSetAmt_Cash, 0) + suct.wCashChip
								  ELSE ISNULL(suct.wTotSetAmt_Cash, 0) - suct.wCashChip
								END,
								ISNULL(suct.wAuthBy, 0),
								ISNULL(suct.wCurrCode, ''),
								ISNULL(suct.wFxRate, 1),
								CASE suct.wTranType
								  WHEN 'CS' THEN ISNULL(suct.wTotSetAmt_Cash, 0) + suct.wCashChip
								  ELSE ISNULL(suct.wTotSetAmt_Cash, 0) - suct.wCashChip
								END,
								ISNULL(suct.wLineGrp, ''),
								ISNULL(suct.wActualAmount, suct.wCashChip)
							FROM
								#sDataSet_SetUsrChipTran suct;      

	   --         SET @pErrCode = 1;
				--RAISERROR ('Deleted operation is not allowed', 16, 1);
						END;



			-------------------------------------------------------------------------------------------------------------

			
			IF @pActionType IN ( 'I', 'U', 'D' )
				BEGIN
				--TranLog
					SELECT
						@sChipTranNewXML = (
											 SELECT
												*
											 FROM
												#sDataSet_SetUsrChipTran
										   FOR
											 XML RAW('Record'),
												 ROOT('DataSet')
										   );
				
					EXEC spa.ProcessTranLog 'eUsrChipTran', NULL, @pActionType, @sChipTranNewXML, @sChipTranOrgXML, @pErrCode OUTPUT, @pErrMsg OUTPUT;

					IF @pErrCode <> 0
						RAISERROR (@pErrMsg, 16, 1);
				END;	
			

			-- Return RowID affected
			IF @pRtnTable = 'Y'
				BEGIN
					SELECT
						sdssuct.wRowNum,
						sdssuct.RowID,
						sdssuct.wCompNo,
						sdssuct.wCageCodeIn,
						sdssuct.wDate,
						sdssuct.wCurDateTime,
						sdssuct.wShift,
						sdssuct.wOrgDate,
						sdssuct.wCounter,
						sdssuct.wTranType,
						sdssuct.wUsrRid,
						sdssuct.wAgentCodeIn,
						sdssuct.wDepositor,
						sdssuct.wCashChip,
						sdssuct.wType,
						sdssuct.wSysRemark,
						sdssuct.wRemark,
						sdssuct.wStatus,
						sdssuct.wTotSetAmt_Cash,
						sdssuct.wPeriodCodeIn,
						sdssuct.wGuid,
						sdssuct.wUpdBy,
						sdssuct.wUpdDt,
						sdssuct.wGrpTotAmt_Cash,
						sdssuct.wAuthBy,
						sdssuct.wCurrCode,
						sdssuct.wFxRate,
						sdssuct.wLocGrpTotAmt_Cash,
						sdssuct.wLineGrp,
						ISNULL(sdssuct.wActualAmount, sdssuct.wCashChip) AS wActualAmount,
						sdssuct.wTotalAmount
					FROM
						#sDataSet_SetUsrChipTran AS sdssuct;
				END;

			--ROLLBACK;
			--	RETURN;
				                             

			IF @sBeginTranCount = 0
				AND @@trancount > 0
				BEGIN
					COMMIT;
				END;

		END TRY
		BEGIN CATCH
			DECLARE
				@sErrorNum INT,
				@sCatchErrorMessage NVARCHAR(4000),
				@xstate INT,
				@sProcedureName VARCHAR(100),
				@sRtnCodeLog INT,
				@sErrMessageLog NVARCHAR(4000);

			SELECT
				@sErrorNum = ERROR_NUMBER(),
				@sCatchErrorMessage = ERROR_MESSAGE(),
				@xstate = XACT_STATE(),
				@sProcedureName = OBJECT_NAME(@@PROCID);

			IF ISNULL(@pErrCode, 0) = 0
				BEGIN
					SET @pErrCode = 999;
				END;
			SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

			IF @sBeginTranCount = 0
				AND ( @xstate = 1
					  OR @xstate = -1 )
				BEGIN
				-- transaction created within this sp
					ROLLBACK;
				END;

	        -- Write Log
			EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END CATCH;

		EXEC sys.sp_xml_removedocument @sDocHandle;

		IF OBJECT_ID('tempdb..#sDataSet_SetUsrChipTran') IS NOT NULL
			DROP TABLE #sDataSet_SetUsrChipTran;
	END;


















GO
