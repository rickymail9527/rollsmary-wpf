SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****154- eRemittanceTran ****/
CREATE PROCEDURE [spa].[SetRemittanceTran]
	(
	  @pXML XML,
	  @pActionType CHAR(1), -- I/U/D
	  @pMainCompNo INT,
      @pCompNo INT,
	  @pCageCodeIn VARCHAR(14),
	  @pNonceToken VARCHAR(64),
	  @pErrCode INT = 0 OUTPUT,
	  @pErrMsg NVARCHAR(200) OUTPUT
	
	)
AS
	BEGIN
		SET NOCOUNT ON;
		--SET FMTONLY OFF;

		DECLARE	@Result TABLE
			(
			  RowID BIGINT,
			  wRefNo VARCHAR(20),
			  wCompNo INT,
			  wCageCodeIn VARCHAR(14),
			  wCurDateTime DATETIME2(7),
			  wDate DATE,
			  wShift CHAR(1),
			  wAgentCodeIn VARCHAR(14),
			  wTranType CHAR(2),
			  wFromCurrCode VARCHAR(3),
			  wAmount NUMERIC(18, 4),
			  wFromFxRate NUMERIC(18, 6),
			  wFromFxRateDiv NUMERIC(18, 6),
			  wToCurrCode VARCHAR(3),
			  wHandlingRate NUMERIC(18, 4),
			  wHandlingAmt NUMERIC(18, 4),
			  wTrasferredAmt NUMERIC(18, 4),
			  wSysRemark NVARCHAR(500),
			  wPeriodCodeIn VARCHAR(14),
			  wUpdBy BIGINT,
			  wUpdDt DATETIME2(7),
			  wInputDate DATE,
			  wStore VARCHAR(30),
			  wLocation VARCHAR(30),
			  wRemark NVARCHAR(1000),
			  wExchangeStatus CHAR(1),
			  wAuthBy BIGINT,
			  wGuid VARCHAR(30),
			  wMoneyChanger NVARCHAR(100)
			);
			--SELECT * FROM @Result AS r
			--RETURN;
		/*
			版面：其他-> 匯款管理
			
		*/
		DECLARE
			@sThisTableName VARCHAR(50) = 'eRemittanceTran', -- For RowID
			@sBeginTranCount INT = 0,
			@sRecCount INT = 0,
			@sRuningIndex INT = 1,
			@sRowID BIGINT = 0,
			@sNow DATETIME2 = dbo.fnUTC8Now(),
			@sDocHandle INT,
			@sDeptNotXML XML;
	        
		DECLARE	@sReturnRowID TABLE ( RowID BIGINT );
	        
		SET @sBeginTranCount = @@trancount;
		SELECT
			@pErrCode = 0,
			@pErrMsg = '';
	    
		EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
	    
	    --  eRemittanceTran
		SELECT
			wRowNum = ROW_NUMBER() OVER ( ORDER BY wCurDateTime ),
			*
		INTO
			#sDataSet_SetRemittanceTran
		FROM
			OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT,wRefNo VARCHAR(20),wCompNo INT,wCageCodeIn VARCHAR(14),wCurDateTime DATETIME2(7),wDate DATE,
	                    wShift CHAR(1),wAgentCodeIn VARCHAR(14),wTranType CHAR(2),wFromCurrCode VARCHAR(3),wAmount NUMERIC(18, 4),
	                    wFromFxRate NUMERIC(18, 6),wFromFxRateDiv NUMERIC(18, 6),wToCurrCode VARCHAR(3),wHandlingRate NUMERIC(18, 4),wHandlingAmt NUMERIC(18, 4),
	                    wTrasferredAmt NUMERIC(18, 4),wSysRemark NVARCHAR(500),wPeriodCodeIn VARCHAR(14),wUpdBy BIGINT,wUpdDt DATETIME2(7),
	                    wInputDate DATE,wStore VARCHAR(30),wLocation VARCHAR(30), wRemark NVARCHAR(1000), wExchangeStatus CHAR(1) , wAuthBy BIGINT, wGuid VARCHAR(30),
						wMoneyChanger NVARCHAR(100)
	    );
	    
	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...
	    
		BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
			IF @sBeginTranCount = 0
				BEGIN
					BEGIN TRAN;
				END;

			--Checking

			IF (
				 SELECT
					COUNT(*)
				 FROM
					eRemittanceTran ert
					INNER JOIN #sDataSet_SetRemittanceTran tmp
					ON ert.RowID = tmp.RowID
				 WHERE
					ert.wExchangeStatus = 'Y'
			   ) > 0
				BEGIN
					SET @pErrCode = '550';
					SET @pErrMsg = N'交易已完成,不能修改!';
					RAISERROR (@pErrMsg, 16, 1); 
				END;
			-----------------------------------------------------------------------
	        
			IF @pActionType = 'I'
				BEGIN
					
				-- 修正Client 端 Date, Shift, Period 不正確問題
					UPDATE
						ds
					SET	
						wCurDateTime = DATEADD(MILLISECOND, ISNULL(ds.RowID, 0), dbo.fnUTC8Now()),
						wPeriodCodeIn = sp.wPeriodCodeIn,
						wDate = cs.wDate,
						wShift = cs.wShift
					FROM
						#sDataSet_SetRemittanceTran ds
						INNER JOIN eCompShift cs ( NOLOCK )
						ON ds.wCompNo = cs.wCompNo
						   AND cs.wComplete = 0
						INNER JOIN mSettlePeriod sp ( NOLOCK )
						ON cs.wDate BETWEEN sp.wStartDate AND sp.wEndDate
						   AND sp.wCompNo = ds.wCompNo
					WHERE
						ds.wDate != cs.wDate
						OR ds.wShift != cs.wShift
						OR ds.wPeriodCodeIn != sp.wPeriodCodeIn;


				-- Set RowID by Sequence
					UPDATE
						#sDataSet_SetRemittanceTran
					SET	
						RowID = 0;
					SELECT
						@sRecCount = COUNT(*)
					FROM
						#sDataSet_SetRemittanceTran;
					WHILE @sRuningIndex <= @sRecCount
						BEGIN
							EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
					
							UPDATE
								#sDataSet_SetRemittanceTran
							SET	
								RowID = @sRowID
							WHERE
								wRowNum = @sRuningIndex;
							SET @sRuningIndex = @sRuningIndex + 1;
						END;    		        
				
				-- MAIN Logic here, example here is inserting dataset to eRemittanceTran
				--SET IDENTITY_INSERT [dbo].[eRemittanceTran] ON;
					INSERT	INTO [dbo].[eRemittanceTran]
							( wCompNo,
							  wCageCodeIn,
							  wCurDateTime,
							  wDate,
							  wShift,
							  wAgentCodeIn,
							  wTranType,
							  wFromCurrCode,
							  wAmount,
							  wFromFxRate,
							  wFromFxRateDiv,
							  wToCurrCode,
							  wHandlingRate,
							  wHandlingAmt,
							  wTrasferredAmt,
							  wSysRemark,
							  wPeriodCodeIn,
							  wUpdBy,
							  wUpdDt,
							  wInputDate,
							  wStore,
							  wLocation,
							  wRemark,
							  wExchangeStatus,
							  wAuthBy,
							  wGuid,
							  wMoneyChanger )
							SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('eRemittanceTran','','N','N','N','') to get below string
								wCompNo,
								wCageCodeIn,
								wCurDateTime,
								wDate,
								wShift,
								wAgentCodeIn,
								wTranType,
								wFromCurrCode,
								wAmount,
								wFromFxRate,
								wFromFxRateDiv,
								wToCurrCode,
								wHandlingRate,
								wHandlingAmt,
								wTrasferredAmt,
								wSysRemark,
								wPeriodCodeIn,
								wUpdBy,
								wUpdDt,
								wInputDate,
								wStore,
								wLocation,
								wRemark,
								ISNULL(wExchangeStatus, 'N'),
								wAuthBy,
								wGuid,
								wMoneyChanger
							FROM
								#sDataSet_SetRemittanceTran;

					SET @sRowID = SCOPE_IDENTITY();
					UPDATE
						#sDataSet_SetRemittanceTran
					SET	
						RowID = @sRowID;

					UPDATE
						eRemittanceTran
					SET	
						wRefNo = 'T' + RIGHT('000000' + CONVERT(VARCHAR(7), RIGHT(RowID, 7)), 7)
					WHERE
						RowID = @sRowID;

					SET @sDeptNotXML = (
										 SELECT
											RowID = 0,
											wFunctionCd = 'REMITTANCETRAN_EXLST',
											wCompNo = @pCompNo,
                                            wToCompNo = CAST(sdssrt.wCompNo AS VARCHAR(100)),
											wAgentCodeIn = sdssrt.wAgentCodeIn,
											wRefNo = sdssrt.wRefNo,
											wRefRid = sdssrt.RowID,
											wRefTable = 'eRemittanceTran',
											wFmDeptRid = 0,
											wToDeptRid = 0,
											wStatus = 'O',
											wData = N'新增記錄',
											wCurDateTime = @sNow,
											wUpdDt = @sNow,
											wUpdBy = sdssrt.wUpdBy,
											wCreateBy = sdssrt.wUpdBy
										 FROM
											eRemittanceTran AS sdssrt
										 WHERE
											RowID = @sRowID
									   FOR
										 XML RAW('Record'),
											 ROOT('DataSet')
									   );
					
				END;
			ELSE
				IF @pActionType = 'U'
					BEGIN
					
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
						UPDATE
							ert
						SET	-- Can use dbo.fnGetAllFieldNameInTable('eRemittanceTran','','N','N','Y','tmp') to get below string
							wCompNo = tmp.wCompNo,
							wCageCodeIn = tmp.wCageCodeIn,
							wCurDateTime = tmp.wCurDateTime,
							wDate = tmp.wDate,
							wShift = tmp.wShift,
							wAgentCodeIn = tmp.wAgentCodeIn,
							wTranType = tmp.wTranType,
							wFromCurrCode = tmp.wFromCurrCode,
							wAmount = tmp.wAmount,
							wFromFxRate = tmp.wFromFxRate,
							wFromFxRateDiv = tmp.wFromFxRateDiv,
							wToCurrCode = tmp.wToCurrCode,
							wHandlingRate = tmp.wHandlingRate,
							wHandlingAmt = tmp.wHandlingAmt,
							wTrasferredAmt = tmp.wTrasferredAmt,
							wSysRemark = tmp.wSysRemark,
							wPeriodCodeIn = tmp.wPeriodCodeIn,
							wUpdBy = tmp.wUpdBy,
							wUpdDt = tmp.wUpdDt,
							wInputDate = tmp.wInputDate,
							wStore = tmp.wStore,
							wLocation = tmp.wLocation,
							wRemark = tmp.wRemark,
							wExchangeStatus = tmp.wExchangeStatus,
							wAuthBy = tmp.wAuthBy,
							wGuid = tmp.wGuid,
							wMoneyChanger = tmp.wMoneyChanger
						FROM
							[dbo].[eRemittanceTran] ert
							INNER JOIN #sDataSet_SetRemittanceTran tmp
							ON ert.RowID = tmp.RowID
						WHERE
							ert.RowID = tmp.RowID;

						SET @sDeptNotXML = (
											 SELECT
												RowID = 0,
												wFunctionCd = 'REMITTANCETRAN_EXLST',
												wCompNo = @pCompNo,
                                                wToCompNo = CAST(sdssrt.wCompNo AS VARCHAR(100)),
												wAgentCodeIn = sdssrt.wAgentCodeIn,
												wRefNo = sdssrt.wRefNo,
												wRefRid = sdssrt.RowID,
												wRefTable = 'eRemittanceTran',
												wFmDeptRid = 0,
												wToDeptRid = 0,
												wStatus = 'O',
												wData = N'修改記錄',
												wCurDateTime = @sNow,
												wUpdDt = @sNow,
												wUpdBy = sdssrt.wUpdBy,
												wCreateBy = sdssrt.wUpdBy
											 FROM
												#sDataSet_SetRemittanceTran AS sdssrt
										   FOR
											 XML RAW('Record'),
												 ROOT('DataSet')
										   );
					END;
				ELSE
					IF @pActionType = 'D'
						BEGIN

							UPDATE
								ert
							SET	
								ert.wIsVoid = 'Y'
							FROM
								dbo.eRemittanceTran ert
								INNER JOIN #sDataSet_SetRemittanceTran tmp
								ON ert.RowID = tmp.RowID
							WHERE
								ert.RowID = tmp.RowID;

						END;	  
		  
		  -- Return RowID affected
			SELECT
				sdssrt.RowID,
				sdssrt.wRefNo,
				sdssrt.wCompNo,
				sdssrt.wCageCodeIn,
				sdssrt.wCurDateTime,
				sdssrt.wDate,
				sdssrt.wShift,
				sdssrt.wAgentCodeIn,
				sdssrt.wTranType,
				sdssrt.wFromCurrCode,
				sdssrt.wAmount,
				sdssrt.wFromFxRate,
				sdssrt.wFromFxRateDiv,
				sdssrt.wToCurrCode,
				sdssrt.wHandlingRate,
				sdssrt.wHandlingAmt,
				sdssrt.wTrasferredAmt,
				sdssrt.wSysRemark,
				sdssrt.wPeriodCodeIn,
				sdssrt.wUpdBy,
				sdssrt.wUpdDt,
				sdssrt.wInputDate,
				sdssrt.wStore,
				sdssrt.wLocation,
				sdssrt.wRemark,
				sdssrt.wExchangeStatus,
				sdssrt.wAuthBy,
				sdssrt.wGuid,
				sdssrt.wMoneyChanger
			FROM
				#sDataSet_SetRemittanceTran AS sdssrt
				
			--EXEC spa.SetDeptNotification @sDeptNotXML, -- xml
			--	'I', -- char(1)
			--	@pMainCompNo, -- int
			--	'', -- varchar(64)
			--	@pErrCode OUTPUT, -- int
			--	@pErrMsg OUTPUT; -- nvarchar(200)	
				
			--IF (@pErrCode <> 0)
			--BEGIN
			--    RAISERROR(@pErrMsg, 1, 16);
			--END				 
	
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
	
		EXEC sp_xml_removedocument @sDocHandle;
	END;


GO
