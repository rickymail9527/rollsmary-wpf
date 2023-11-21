SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/****1- eLimoOrder ****/
CREATE PROCEDURE [apiSet].[LIMO_SetProcessLimoOrder]
(
	/*
		版面：Sync LIMO的車務信息到RollsMary，用於市場部的客戶追蹤
	*/
	@pXML		    XML,
	@pXMLDtl        XML,
	@pMainCompNo	INT,
	@pTestMode      INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pNonceToken	VARCHAR(64), 
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
	    @sThisTableName			VARCHAR(50) = 'eLimoOrder', -- For RowID
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
	    @sRuningIndex			INT = 1,
	    @sRowID					BIGINT = 0,
	    @sDocHandle				INT,
		@sActionType			CHAR(1),
		@sXMLStr				NVARCHAR(MAX)
	        
	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)

--RETURN 0;

	DECLARE @sChangeLimoOrder TABLE(
		wAgentCodeIn VARCHAR(14),
		wLocationGrp VARCHAR(15),
		wFromType VARCHAR(10),
		wTableName VARCHAR(30),
		wTableRid BIGINT,
		wStartDateTime DATETIME2(7),
		wEndDateTime DATETIME2(7),
		wStatus CHAR(1),
		wCreateDateTime DATETIME2(7),
		wCreateBy BIGINT,
		wUpdBy BIGINT,
		wUpdDt DATETIME2(7),
		RecordState VARCHAR(1)
	)
	        
	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	    
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	--  eLimoOrder
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #sDataSet
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID BIGINT,wOrderID BIGINT,wAgentCodeIn VARCHAR(14),wServiceTime DATETIME2(7),wStartDate DATETIME2(7),wEndDate DATETIME2(7),wPlateNo NVARCHAR(30),
		wDomainCd VARCHAR(10),wPassengerLst NVARCHAR(200), wNumPassengers INT,wStatus VARCHAR(10),wCreateDateTime DATETIME2(7),wUpdDt DATETIME2(7),wUpdBy BIGINT,
		wTripNo INT, wManualTripNo INT, 
		wRecordState VARCHAR(1)
	)
	    
	-- better don't put everything within try, for example
	-- getting mSysTable value
	-- getting currency, period, mCompany ...
	    
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
	
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		UPDATE ds
		SET ds.wRecordState = IIF(lo.RowID IS NULL,'I','U')
		FROM #sDataSet ds
		LEFT JOIN dbo.eLimoOrder lo ON lo.wOrderID = ds.wOrderID

	        
	    IF EXISTS ( SELECT  1
                    FROM    #sDataSet
					WHERE   wRecordState = 'I' )
        BEGIN
			-- Set RowID by Sequence
			UPDATE #sDataSet
			SET RowID = 0
			WHERE wRecordState = 'I';

			SELECT @sRecCount = COUNT(*) FROM #sDataSet
			WHILE @sRuningIndex <= @sRecCount BEGIN
				IF EXISTS ( SELECT 1 FROM #sDataSet WHERE wRecordState = 'I' AND wRowNum = @sRuningIndex)
				BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					UPDATE #sDataSet SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
				END
	            SET @sRuningIndex = @sRuningIndex + 1;
			END    		        
			
			IF EXISTS( SELECT 1
					   FROM [dbo].[eLimoOrder] lo
					   INNER JOIN #sDataSet ds ON ds.wOrderID = lo.wOrderID
					   WHERE ds.wRecordState = 'I'
					 )
			BEGIN	
				RAISERROR ('Exists same record,Please check again', 16, 1);
			END
			ELSE
			BEGIN
				---- MAIN Logic here, example here is inserting dataset to eLimoOrder
				INSERT INTO 
					[dbo].[eLimoOrder](RowID,wOrderID,wAgentCodeIn,wServiceTime,wStartDate,wEndDate,wPlateNo,wDomainCd,wPassengerLst,wNumPassengers,
						wStatus,wCreateDateTime,wUpdDt,wUpdBy,wTripNo,wManualTripNo)
				SELECT
					-- Can use dbo.fnGetAllFieldNameInTable('eLimoOrder','','N','N','N','') to get below string
					RowID,wOrderID,wAgentCodeIn,wServiceTime,wStartDate,wEndDate,wPlateNo,wDomainCd,wPassengerLst,wNumPassengers,
						wStatus,wCreateDateTime,wUpdDt,wUpdBy,wTripNo,wManualTripNo
				FROM
					#sDataSet
				WHERE wRecordState = 'I'

				--LIMO的地區只有澳門，所以wLocationGrp直接設置為mac01, 
				--因為LIMO 的經手人 和LIMO的不一樣，所以wCreateBy和wUpdBy直接傳NULL
				INSERT INTO @sChangeLimoOrder( wAgentCodeIn, wLocationGrp, wFromType, wTableName, wTableRid,
													wStartDateTime, wEndDateTime, wStatus, wCreateDateTime, wCreateBy ,
													 wUpdBy, wUpdDt, RecordState)
				SELECT wAgentCodeIn, 'mac01', 'LIMO', 'eLimoOrder', RowID, wServiceTime, wServiceTime,
					   IIF(wStatus IN ('CANCELLEN','FAILED'),'T','A'), wCreateDateTime, NULL, NULL, wUpdDt, wRecordState
				FROM
					#sDataSet
				WHERE wRecordState = 'I' 
			END
	    END
	    
		IF EXISTS ( SELECT  1
                    FROM    #sDataSet
					WHERE   wRecordState = 'U' )
		BEGIN
	        -- Comment field(s) not allow to update
	        -- For exmaple Here, wCashChip & wNNChip is not allowed to update
			IF EXISTS( SELECT 1
					   FROM [dbo].[eLimoOrder] lo
					   INNER JOIN #sDataSet ds ON ds.wOrderID = lo.wOrderID
					   WHERE ds.wRecordState = 'U'
					 )
			BEGIN
				--LIMO的地區只有澳門，所以wLocationGrp直接設置為mac01, 
				--因為LIMO 的經手人 和LIMO的不一樣，所以wCreateBy和wUpdBy直接傳NULL
				INSERT INTO @sChangeLimoOrder( wAgentCodeIn, wLocationGrp, wFromType, wTableName, wTableRid,
													wStartDateTime, wEndDateTime, wStatus, wCreateDateTime, wCreateBy ,
													 wUpdBy, wUpdDt, RecordState)
				SELECT tmp.wAgentCodeIn, 'mac01', 'LIMO', 'eLimoOrder', lo.RowID, tmp.wServiceTime, tmp.wServiceTime,
					   IIF(tmp.wStatus IN ('CANCELLEN','FAILED'),'T','A'), tmp.wCreateDateTime, NULL, NULL, tmp.wUpdDt, tmp.wRecordState
				FROM
					[dbo].[eLimoOrder] lo 
				INNER JOIN
					#sDataSet tmp ON lo.wOrderID = tmp.wOrderID
				WHERE tmp.wRecordState = 'U' AND
					  tmp.wUpdDt >= lo.wUpdDt --LIMO那邊是用類似eAPILog不斷去call，有可能會call失敗然後Recal的情況，所以要時間最新的才update 

				UPDATE 
					lo
				SET
					-- Can use dbo.fnGetAllFieldNameInTable('eLimoOrder','','N','N','Y','tmp') to get below string
					lo.wOrderID = tmp.wOrderID,lo.wAgentCodeIn = tmp.wAgentCodeIn,lo.wServiceTime = tmp.wServiceTime,lo.wStartDate = tmp.wStartDate,lo.wEndDate = tmp.wEndDate,lo.wPlateNo = tmp.wPlateNo,
					lo.wDomainCd = tmp.wDomainCd,lo.wPassengerLst = tmp.wPassengerLst,lo.wNumPassengers = tmp.wNumPassengers,lo.wStatus = tmp.wStatus,wCreateDateTime = tmp.wCreateDateTime,wUpdDt = tmp.wUpdDt,wUpdBy = tmp.wUpdBy,
					lo.wTripNo = tmp.wTripNo, lo.wManualTripNo = tmp.wManualTripNo
				FROM
					[dbo].[eLimoOrder] lo 
				INNER JOIN
					#sDataSet tmp ON lo.wOrderID = tmp.wOrderID
				WHERE tmp.wRecordState = 'U' AND
					  tmp.wUpdDt >= lo.wUpdDt --LIMO那邊是用類似eAPILog不斷去call，有可能會call失敗然後Recal的情況，所以要時間最新的才update
			END
			ELSE
			BEGIN
				--不存在的單不然update，因為可能Insert的時候不成功，後面的update成功是有問題的
				RAISERROR ('Not exists same record,Please check again', 16, 1);
			END
	    END
	    
		IF EXISTS ( SELECT  1
                    FROM    #sDataSet
					WHERE   wRecordState = 'D' )
		BEGIN
	        --DELETE [dbo].[eLimoOrder] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        -- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	        SET @pErrCode = 1;
			RAISERROR ('Deleted operation is not allowed', 16, 1);
	    END

		EXEC [apiSet].[LIMO_SetLimoOrderDtl]  @pXMLDtl,@pMainCompNo,0,@pNonceToken,@pErrCode OUTPUT,@pErrMsg OUTPUT
	
		SELECT @sXMLStr = (SELECT clo.wAgentCodeIn, clo.wLocationGrp, clo.wFromType, clo.wTableName, clo.wTableRid, 
								  clo.wStartDateTime, clo.wEndDateTime, clo.wStatus, clo.wCreateDateTime, clo.wCreateBy,
								  clo.wUpdBy, clo.wUpdDt, clo.RecordState, 'apiSet.LIMO_SetLimoOrder' AS wCreateSrc,'TRAVEL' AS wExpCategory
						   FROM @sChangeLimoOrder clo
						   FOR XML RAW('Record'),ROOT('DataSet'))

		EXEC [spa].[SetProcessTripActionFlow] @sXMLStr,0,0,'','N','','','',@pErrCode OUTPUT,@pErrMsg OUTPUT
		-- Return RowID affected
		SELECT
	        RowID = RowID
	    FROM
	        #sDataSet

	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        BEGIN
				IF @pTestMode = 1
					ROLLBACK;
				ELSE
					COMMIT;
			END;
	    END
			
	END TRY
	BEGIN CATCH
		DECLARE 
	        @sErrorNum INT, 
	        @sCatchErrorMessage VARCHAR(4000), 
	        @xstate INT,
	        @sProcedureName VARCHAR(100),
	        @sRtnCodeLog INT,
	        @sErrMessageLog VARCHAR(4000)
	        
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
