SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

	 CREATE PROCEDURE [spa].[SetSettleInstantCommSetProcess]
	(
		/*
			----------------------------------------------------------
			-- RollsMary 即出佣金V3 - 即出佣金管理 (Update)
			更新佣金，將舊Record Terminate (wStatus O -> T) & Insert 新Record
			--------------------------------------------------------
			Sample:
			DECLARE @xml XML,@pErrCode INT, @pErrMsg nvarchar(200);
			SET @xml = CONVERT(XML,N'<DataSet><Record RowID= "601" wCompNo= "10" wCageCodeIn= "1000000001" wLineGrp= "" wAgentCodeIn= "1000010877" wSettleType= "I" wCurrCode= "CNY" wChipCode= "HKD" wPlayType= "" wCommRate_C= "190" 
			wCommRate_S= "0" wCommRate_I= "0" wCommRate_CI= "0" wCommRate_MI= "190" wDrinkRate_C= "0" wDrinkRate_S= "0" wDrinkRate_I= "0" wDrinkRate_CI= "0" wDrinkRate_MI= "0" 
			wType= "I" wStatus= "O" wHaveMthInstant= "Y" wHavePoint= "Y" wUpdBy= "1000000000" wUpdDt="1900-01-01T00:00:00" /></DataSet>')
			EXEC [spa].[SetSettleInstantCommSetProcess] @xml,0,@pErrCode output,@pErrMsg output

			SELECt @pErrCode, @pErrMsg
		*/
	    @pXML		    XML,
	    @pMainCompNo	INT,
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		SET XACT_ABORT ON;
		SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

		DECLARE
			@sXML					XML,
	    	@sBeginTranCount		INT = 0,
	        @sDocHandle				INT	   

		DECLARE @sDataSet TABLE (
	    	RowID BIGINT, 
			wCompNo INT, 
			wCageCodeIn VARCHAR(14), 
			wLineGrp NVARCHAR(10), 
			wAgentCodeIn VARCHAR(14), 
			wSettleType VARCHAR(5), 
			wCurrCode VARCHAR(3), 
			wChipCode VARCHAR(10), 
			wPlayType VARCHAR(10), 
			wCommRate_C NUMERIC, 
			wCommRate_S NUMERIC, 
			wCommRate_I NUMERIC, 
			wCommRate_CI NUMERIC, 
			wCommRate_MI NUMERIC, 
			wDrinkRate_C NUMERIC, 
			wDrinkRate_S NUMERIC, 
			wDrinkRate_I NUMERIC, 
			wDrinkRate_CI NUMERIC, 
			wDrinkRate_MI NUMERIC, 
			wType VARCHAR(1), 
			wStatus VARCHAR(1), 
			wHaveMthInstant VARCHAR(1), 
			wHavePoint VARCHAR(1), 
			wUpdBy BIGINT, 
			wUpdDt DATETIME2,
			wRecordState VARCHAR(1)
	    )

		DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )

		--SELECT RowID FROM @sReturnRowID

		--RETURN;
	        	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    SELECT
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, wCompNo INT, wCageCodeIn VARCHAR(14), wLineGrp NVARCHAR(10), wAgentCodeIn VARCHAR(14), wSettleType VARCHAR(5), wCurrCode VARCHAR(3), wChipCode VARCHAR(10), 
			wPlayType VARCHAR(10), wCommRate_C NUMERIC, wCommRate_S NUMERIC, wCommRate_I NUMERIC, wCommRate_CI NUMERIC, wCommRate_MI NUMERIC, wDrinkRate_C NUMERIC, wDrinkRate_S NUMERIC, 
			wDrinkRate_I NUMERIC, wDrinkRate_CI NUMERIC, wDrinkRate_MI NUMERIC, wType VARCHAR(1), wStatus VARCHAR(1), wHaveMthInstant VARCHAR(1), wHavePoint VARCHAR(1), wUpdBy BIGINT, 
			wUpdDt DATETIME2, wRecordState VARCHAR(1)
	    )

	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...
	    
	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END	      

			--Terminate Old Rate Record
			;WITH cteDataSet AS
			(
				SELECT --SELECT Old Update Record
					RowID, 
					wCompNo, 
					wCageCodeIn, 
					wLineGrp, 
					wAgentCodeIn, 
					wSettleType, 
					wCurrCode, 
					wChipCode, 
					wPlayType, 
					wCommRate_C, 
					wCommRate_S, 
					wCommRate_I, 
					wCommRate_CI, 
					wCommRate_MI, 
					wDrinkRate_C, 
					wDrinkRate_S, 
					wDrinkRate_I, 
					wDrinkRate_CI,
					wDrinkRate_MI, 
					wType, 
					'T' AS wStatus, 
					wHaveMthInstant,
					wHavePoint,
					wUpdBy, 
					wUpdDt,
					'U' AS wRecordState
				FROM #sDataSet ds
				UNION
				SELECT --SELECT New Update Record
					0 AS RowID,
					wCompNo, 
					wCageCodeIn, 
					wLineGrp, 
					wAgentCodeIn, 
					wSettleType, 
					wCurrCode, 
					wChipCode, 
					wPlayType, 
					wCommRate_C, 
					wCommRate_S, 
					wCommRate_I, 
					wCommRate_CI, 
					wCommRate_MI, 
					wDrinkRate_C, 
					wDrinkRate_S, 
					wDrinkRate_I, 
					wDrinkRate_CI,
					wDrinkRate_MI, 
					wType, 
					'O' AS wStatus, 
					wHaveMthInstant,
					wHavePoint,
					wUpdBy, 
					wUpdDt, 
					'I' AS wRecordState
				FROM #sDataSet ds
				UNION
				SELECT --Update Agent Related Record while wHaveMthInstant OR wHavePoint Changed
					esic.RowID, 
					esic.wCompNo, 
					esic.wCageCodeIn, 
					esic.wLineGrp, 
					esic.wAgentCodeIn, 
					esic.wSettleType, 
					esic.wCurrCode, 
					esic.wChipCode, 
					esic.wPlayType, 
					esic.wCommRate_C, 
					esic.wCommRate_S, 
					esic.wCommRate_I, 
					esic.wCommRate_CI, 
					esic.wCommRate_MI, 
					esic.wDrinkRate_C, 
					esic.wDrinkRate_S, 
					esic.wDrinkRate_I, 
					esic.wDrinkRate_CI,
					esic.wDrinkRate_MI, 
					esic.wType, 
					'T' AS wStatus, 
					ds.wHaveMthInstant,
					ds.wHavePoint,
					ds.wUpdBy, 
					ds.wUpdDt,
					'U' AS wRecordState
				FROM #sDataSet ds
				INNER JOIN eSettleInstantCommSet esic ON 
					esic.wAgentCodeIn = ds.wAgentCodeIn
					AND esic.RowID != ds.RowID
					AND esic.wType = 'I'
					AND esic.wStatus = 'O'
					AND (esic.wHaveMthInstant != ds.wHaveMthInstant OR esic.wHavePoint != ds.wHavePoint)
				UNION
				SELECT --Update Agent Related Record while wHaveMthInstant OR wHavePoint Changed
					0 AS RowID,
					esic.wCompNo, 
					esic.wCageCodeIn, 
					esic.wLineGrp, 
					esic.wAgentCodeIn, 
					esic.wSettleType, 
					esic.wCurrCode, 
					esic.wChipCode, 
					esic.wPlayType, 
					esic.wCommRate_C, 
					esic.wCommRate_S, 
					esic.wCommRate_I, 
					esic.wCommRate_CI, 
					esic.wCommRate_MI, 
					esic.wDrinkRate_C, 
					esic.wDrinkRate_S, 
					esic.wDrinkRate_I, 
					esic.wDrinkRate_CI,
					esic.wDrinkRate_MI, 
					esic.wType, 
					'O' AS wStatus, 
					ds.wHaveMthInstant,
					ds.wHavePoint,
					ds.wUpdBy, 
					ds.wUpdDt,
					'I' AS wRecordState
				FROM #sDataSet ds
				INNER JOIN eSettleInstantCommSet esic ON 
					esic.wAgentCodeIn = ds.wAgentCodeIn
					AND esic.RowID != ds.RowID
					AND esic.wType = 'I'
					AND esic.wStatus = 'O'
					AND (esic.wHaveMthInstant != ds.wHaveMthInstant OR esic.wHavePoint != ds.wHavePoint)
				UNION
				SELECT --Create s Related Record for wHaveMthInstant = 'Y'
					0 AS RowID, 
					ds.wCompNo, 
					ds.wCageCodeIn, 
					ds.wLineGrp, 
					ds.wAgentCodeIn, 
					'MI' AS wSettleType, 
					ds.wCurrCode, 
					ds.wChipCode, 
					ds.wPlayType, 
					ISNULL(dmi.wCommRate_C,0),
					ISNULL(dmi.wCommRate_S,0), 
					ISNULL(dmi.wCommRate_I,0), 
					ISNULL(dmi.wCommRate_CI,0), 
					ISNULL(dmi.wCommRate_MI,0), 
					ISNULL(dmi.wDrinkRate_C,0),
					ISNULL(dmi.wDrinkRate_S,0),
					ISNULL(dmi.wDrinkRate_I,0),
					ISNULL(dmi.wDrinkRate_CI,0),
					ISNULL(dmi.wDrinkRate_MI,0),
					ds.wType, 
					'O' AS wStatus, 
					ds.wHaveMthInstant,
					ds.wHavePoint,
					ds.wUpdBy, 
					ds.wUpdDt,
					'I' AS wRecordState
				FROM #sDataSet ds
				LEFT JOIN eSettleInstantCommSet mi ON
									mi.wAgentCodeIn = ds.wAgentCodeIn
									AND mi.wCompNo = ds.wCompNo
									AND mi.wCageCodeIn = ds.wCageCodeIn
									AND mi.wCurrCode =  ds.wCurrCode
									AND mi.wChipCode = ds.wChipCode
									AND mi.wPlayType = ds.wPlayType
									AND mi.wSettleType = 'MI'
									AND mi.wType = ds.wType
									AND mi.wStatus = 'O'
				LEFT JOIN eSettleInstantCommSet dmi ON
									dmi.wCompNo = ds.wCompNo
									AND mi.wCageCodeIn = ds.wCageCodeIn
									AND mi.wCurrCode =  ds.wCurrCode
									AND mi.wChipCode = ds.wChipCode
									AND mi.wPlayType = ds.wPlayType
									AND mi.wSettleType = 'MI'
									AND MI.wType = 'D'
									AND mi.wStatus = 'O'
				WHERE ISNULL(mi.RowID,0) = 0 AND ds.wHaveMthInstant = 'Y'
				UNION
				SELECT --Create s Related Record for wHaveMthInstant = 'Y'
					0 AS RowID, 
					i.wCompNo, 
					i.wCageCodeIn, 
					i.wLineGrp, 
					i.wAgentCodeIn, 
					'MI' AS wSettleType, 
					i.wCurrCode, 
					i.wChipCode, 
					i.wPlayType, 
					ISNULL(dmi.wCommRate_C,0),
					ISNULL(dmi.wCommRate_S,0), 
					ISNULL(dmi.wCommRate_I,0), 
					ISNULL(dmi.wCommRate_CI,0), 
					ISNULL(dmi.wCommRate_MI,0), 
					ISNULL(dmi.wDrinkRate_C,0),
					ISNULL(dmi.wDrinkRate_S,0),
					ISNULL(dmi.wDrinkRate_I,0),
					ISNULL(dmi.wDrinkRate_CI,0),
					ISNULL(dmi.wDrinkRate_MI,0),
					i.wType, 
					'O' AS wStatus, 
					ds.wHaveMthInstant,
					ds.wHavePoint,
					ds.wUpdBy, 
					ds.wUpdDt,
					'I' AS wRecordState
				FROM #sDataSet ds
				INNER JOIN eSettleInstantCommSet i ON 
					i.wAgentCodeIn = ds.wAgentCodeIn
					AND i.wType = ds.wType
					AND i.wStatus = 'O'
				LEFT JOIN eSettleInstantCommSet mi ON
									mi.wAgentCodeIn = i.wAgentCodeIn
									AND mi.wCompNo = i.wCompNo
									AND mi.wCageCodeIn = i.wCageCodeIn
									AND mi.wCurrCode =  i.wCurrCode
									AND mi.wChipCode = i.wChipCode
									AND mi.wPlayType = i.wPlayType
									AND mi.wSettleType = 'MI'
									AND mi.wType = i.wType
									AND mi.wStatus = 'O'
				LEFT JOIN eSettleInstantCommSet dmi ON
									dmi.wCompNo = i.wCompNo
									AND mi.wCageCodeIn = i.wCageCodeIn
									AND mi.wCurrCode =  i.wCurrCode
									AND mi.wChipCode = i.wChipCode
									AND mi.wPlayType = i.wPlayType
									AND mi.wSettleType = 'MI'
									AND MI.wType = 'D'
									AND mi.wStatus = 'O'
				WHERE ISNULL(mi.RowID,0) = 0 AND ds.wHaveMthInstant = 'Y'
			)
			INSERT INTO @sDataSet
			SELECT DISTINCT
				RowID, 
				wCompNo, 
				wCageCodeIn, 
				wLineGrp, 
				wAgentCodeIn, 
				wSettleType, 
				wCurrCode, 
				wChipCode, 
				wPlayType, 
				wCommRate_C, 
				wCommRate_S, 
				wCommRate_I, 
				wCommRate_CI, 
				wCommRate_MI, 
				wDrinkRate_C, 
				wDrinkRate_S, 
				wDrinkRate_I, 
				wDrinkRate_CI,
				wDrinkRate_MI, 
				wType, 
				wStatus, 
				wHaveMthInstant,
				wHavePoint,
				wUpdBy, 
				wUpdDt,
				wRecordState
			FROM
				cteDataSet

			--SELECT * FROM @sDataSet

			SET @sXML = (
				SELECT
					RowID, 
					wCompNo, 
					wCageCodeIn, 
					wLineGrp, 
					wAgentCodeIn, 
					wSettleType, 
					wCurrCode, 
					wChipCode, 
					wPlayType, 
					wCommRate_C, 
					wCommRate_S, 
					wCommRate_I, 
					wCommRate_CI, 
					wCommRate_MI, 
					wDrinkRate_C, 
					wDrinkRate_S, 
					wDrinkRate_I, 
					wDrinkRate_CI,
					wDrinkRate_MI, 
					wType, 
					wStatus, 
					wHaveMthInstant,
					wHavePoint,
					wUpdBy, 
					wUpdDt,
					wRecordState
				FROM @sDataSet
				FOR XML RAW('Record'), ROOT('DataSet')
			);

			EXEC [spa].[SetSettleInstantCommSet] @sXML, 0,'', @pErrCode OUTPUT, @pErrMsg OUTPUT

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
	END
GO
