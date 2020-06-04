SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	CREATE PROCEDURE [spa].[SetGiftTranRedemptionCentre]
	(
		/*
			禮品管理
		*/
		
	    @pXML		    XML,
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
		@pRtnTable		CHAR(1) ,		-- Y | N
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'eGiftTranRedemption', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )

		--SELECT * FROM @sReturnRowID srri RETURN

		CREATE TABLE #tmpGiftTran(
			RowID bigint,
			wCurDateTime datetime2(7),
			wAgentCodeIn varchar(14),
			wEventDtlRid bigint,
			wGiftType varchar(10),
			wGotValue numeric(18, 4),
			wUsedValue numeric(18, 4),
			wGiftRid bigint,
			wStatus char(1),
			wUpdDt datetime2(7),
			wLastUpdDt datetime2(7)
		)

		CREATE TABLE #tmpEventGift(
			RowID bigint,
			wCurDateTime datetime2(7),
			wEventDtlRid bigint,
			wGiftRid bigint,
			wValue numeric(18, 4),
			wQuantity int,
			wUsedQuantity int,
			wStatus char(1),
			wIsVoid char(1),
			wUpdBy bigint,
			wUpdDt datetime2(7),
			RecordState VARCHAR(1)
		)

		CREATE TABLE #tmpRedemEventGiftCount(
			wEventDtlRid bigint,
			wGiftRid bigint,
			wQuantity int
		)
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  eGiftTranRedemption
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sTmpDataSet_SetGiftTranRedemption
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID BIGINT, wCurDateTime DATETIME2, wAgentCodeIn VARCHAR(14), wEventDtlRid BIGINT, wGiftRid BIGINT, wValue NUMERIC(18,4), wUpdBy BIGINT, wUpdDt DATETIME2, wIsVoid CHAR(1)
	    )		
	    
		DECLARE @sEventDtlRid bigint
		DECLARE @sAgentCodeIn varchar(14)
		DECLARE @sEventRid bigint
		DECLARE @sGiftExpireDt datetime2(7)
		DECLARE @sUpdBy bigint
		DECLARE @sNow datetime2(7) = dbo.fnUTC8Now()
		DECLARE @sTotalUsedValue numeric(18, 4)

		SELECT TOP 1 @sEventDtlRid = tgtr.wEventDtlRid, @sAgentCodeIn = tgtr.wAgentCodeIn, @sEventRid = eed.wEventRid, @sGiftExpireDt = ee.wGiftExpireDt, @sUpdBy = tgtr.wUpdBy
		FROM #sTmpDataSet_SetGiftTranRedemption tgtr
		INNER JOIN dbo.eEventDtl eed ON tgtr.wEventDtlRid = eed.RowID
		INNER JOIN dbo.eEvent ee ON ee.RowID = eed.wEventRid
		--------Check Expire----------------
		IF @sGiftExpireDt < @sNow BEGIN
			SET @pErrCode = 100;
			SET @pErrMsg = N'禮品換領時間已過期.'
			RETURN
		END

		--------Check agent value balance-----------
		SELECT @sTotalUsedValue = SUM(CASE WHEN tgtr.wIsVoid = 'Y' THEN 0 ELSE ISNULL(tgtr.wValue,0) END) 
		FROM #sTmpDataSet_SetGiftTranRedemption tgtr 

		IF (SELECT SUM(egt.wGotValue)
			FROM dbo.eGiftTran egt
			WHERE 
				egt.wAgentCodeIn = @sAgentCodeIn
			AND 
				egt.wEventDtlRid = @sEventDtlRid) 
			< @sTotalUsedValue
		BEGIN
			SET @pErrCode = 200;
			SET @pErrMsg = N'活動績分不足.'
			RETURN
		END

		--------Check Gift balance-----------------
		INSERT INTO #tmpRedemEventGiftCount
		(
		    wEventDtlRid,wGiftRid,wQuantity
		)
		SELECT egt.wEventDtlRid, egt.wGiftRid, SUM(CASE WHEN egt.wIsVoid = 'Y' THEN -1 ELSE 1 END)
		FROM #sTmpDataSet_SetGiftTranRedemption egt
		WHERE egt.RowID = 0 OR egt.wIsVoid = 'Y'
		GROUP BY egt.wEventDtlRid, egt.wGiftRid

		IF (SELECT SUM(CASE WHEN rec.wQuantity > (eeg.wQuantity - eeg.wUsedQuantity) THEN 1 ELSE 0 END)
		   FROM #tmpRedemEventGiftCount rec
		   INNER JOIN dbo.eEventGift eeg ON eeg.wEventDtlRid = rec.wEventDtlRid AND rec.wGiftRid = eeg.wGiftRid) > 0
		BEGIN
			SET @pErrCode = 300;
			SET @pErrMsg = N'禮品數量不足.'
			RETURN
		END
 
 ---------------------Process-------------------------------------------------------------------------------------------------------------------
	    BEGIN TRY
	
	        BEGIN TRAN
			
			----update GiftTranRedemption void & insert--------------------
			Declare @sGiftTranRedemptionXml XML
			
			SELECT @sGiftTranRedemptionXml = (SELECT *, (CASE WHEN stdssgtr.RowID = 0 THEN 'I' ELSE 'U' END) AS RecordState
								FROM #sTmpDataSet_SetGiftTranRedemption stdssgtr
								WHERE stdssgtr.RowID = 0 OR stdssgtr.wIsVoid = 'Y'
								FOR XML RAW('Record'), ROOT('DataSet')); 

			EXEC spa.SetGiftTranRedemption @sGiftTranRedemptionXml,@pMainCompNo,@pNonceToken,'N',@pErrCode output,@pErrMsg output
			IF @pErrCode > 0 BEGIN
			RAISERROR ('Update Gift Tran Redemption ERROR', 16, 1);
			END

			----update GiftTran agent usedValue---------------
			DECLARE @sGiftTranUpdateXml XML
			INSERT INTO #tmpGiftTran
			(
			    RowID,wCurDateTime,wAgentCodeIn,wEventDtlRid,wGiftType,wGotValue,wUsedValue,wGiftRid,wStatus,wUpdDt,wLastUpdDt
			)
			SELECT 
				egt.RowID, egt.wCurDateTime,egt.wAgentCodeIn,egt.wEventDtlRid,egt.wGiftType,egt.wGotValue,@sTotalUsedValue,egt.wGiftRid,egt.wStatus,@sNow,egt.wLastUpdDt
			FROM dbo.eGiftTran egt
			WHERE egt.wAgentCodeIn = @sAgentCodeIn AND egt.wEventDtlRid = @sEventDtlRid

			SELECT @sGiftTranUpdateXml = (SELECT * 
								FROM #tmpGiftTran
								FOR XML RAW('Record'), ROOT('DataSet'));

			EXEC spa.SetGiftTran @sGiftTranUpdateXml,'U',@pMainCompNo,@pNonceToken,'N',@pErrCode output,@pErrMsg output
			IF @pErrCode > 0 BEGIN
			RAISERROR ('Update Gift Tran ERROR', 16, 1);
			END
			
			----update EventGift UsedQuantity-----------------
			DECLARE @sEventGiftUpdateXml xml

			INSERT INTO #tmpEventGift
			(
			    RowID,
			    wCurDateTime,
			    wEventDtlRid,
			    wGiftRid,
			    wValue,
			    wQuantity,
			    wUsedQuantity,
			    wStatus,
			    wIsVoid,
			    wUpdBy,
			    wUpdDt,
				RecordState
			)
			SELECT eeg.RowID, eeg.wCurDateTime, eeg.wEventDtlRid, eeg.wGiftRid, eeg.wValue, eeg.wQuantity, eeg.wUsedQuantity + tregc.wQuantity, eeg.wStatus, eeg.wIsVoid, @sUpdBy, @sNow, 'U'
			FROM 
				#tmpRedemEventGiftCount tregc
			INNER JOIN 
				dbo.eEventGift eeg ON tregc.wEventDtlRid = eeg.wEventDtlRid AND tregc.wGiftRid = eeg.wGiftRid

			SELECT @sEventGiftUpdateXml = (SELECT * 
								FROM #tmpEventGift
								FOR XML RAW('Record'), ROOT('DataSet'));

			EXEC spa.SetEventGift @sEventGiftUpdateXml,@pMainCompNo,@pNonceToken,'N',@pErrCode output,@pErrMsg output
			IF @pErrCode > 0 BEGIN
			RAISERROR ('Update Gift Tran ERROR', 16, 1);
			END
			---- Return RowID affected
   --         IF @pRtnTable = 'Y'
   --         BEGIN
   --             SELECT  RowID = RowID
   --             FROM    #sDataSet_SetGiftTranRedemption;
   --         END;
				
	        COMMIT
			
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

		IF OBJECT_ID('tempdb..#tmpGiftTran') IS NOT NULL
		DROP TABLE #tmpGiftTran

		IF OBJECT_ID('tempdb..#tmpEventGift') IS NOT NULL
		DROP TABLE #tmpEventGift

		IF OBJECT_ID('tempdb..#tmpRedemEventGiftCount') IS NOT NULL
		DROP TABLE #tmpRedemEventGiftCount
	END
GO
