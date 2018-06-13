SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessSettleItemDrinkSet]
/*
	版面: 股東組食津設定表, 股東組食津設定記錄
*/
(
	@pXML		    XML,
	@pActionType	CHAR(1), -- I/U
	@pMainCompNo	INT,
	@pNonceToken	VARCHAR(64), 
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
	    @sThisTableName			VARCHAR(50) = 'eSettleItemDrinkSet', -- For RowID
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
	    @sRuningIndex			INT = 1,
	    @sRowID					BIGINT = 0,
		@sIsSingleRtn			BIT = 0,
	    @sDocHandle				INT
	        
	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)

	DECLARE @sSettleSetCopyTo NVARCHAR(max)
	--edmx 
	--SELECT @sRowID AS RowID

	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	--  eSettleItemDrinkSet
	SELECT
	    *
	INTO
	    #sDataSetProcess
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID BIGINT,
		wCompNo INT,
		wCurrCode VARCHAR(3),
		wAgentCodeIn VARCHAR(14),
		wShareGrp NVARCHAR(20), 
		wDefaultPoint DECIMAL(18,4),
		wStatus CHAR(1), 
		wIsDivestment CHAR(1),
		wUpdBy BIGINT,
		wCageCodeIn VARCHAR(14)
	)

	CREATE TABLE #sCopyDataSet (
		RowID BIGINT,
		wCompNo INT,
		wCurrCode VARCHAR(3),
		wAgentCodeIn VARCHAR(14),
		wShareGrp NVARCHAR(20), 
		wDefaultPoint DECIMAL(18,4),
		wStatus CHAR(1), 
		wIsDivestment CHAR(1),
		wUpdBy BIGINT,
		wCageCodeIn VARCHAR(14)
	)

	-- Tmp Fix
	UPDATE ds SET ds.wCageCodeIn = mc.wCageCodeIn FROM #sDataSetProcess ds
	INNER JOIN dbo.mCage mc
		ON mc.wCompNo = ds.wCompNo
	WHERE 
		mc.wCageCode = '001'

	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		DECLARE @cuCompNo INT, @cuCurCode VARCHAR(3), @cuAgentCodeIn VARCHAR(14), @cuDefaultPoint DECIMAL(18,4), @cuIsDivestment CHAR(1), @cuUpdBy BIGINT
		DECLARE gp_cursor CURSOR
		FOR
		SELECT wCompNo, wCurrCode, wAgentCodeIn, wDefaultPoint, wIsDivestment, wUpdBy
		FROM #sDataSetProcess

		OPEN gp_cursor;

		FETCH NEXT
		FROM gp_cursor
		INTO @cuCompNo, @cuCurCode, @cuAgentCodeIn, @cuDefaultPoint, @cuIsDivestment, @cuUpdBy

		WHILE @@FETCH_STATUS = 0
		BEGIN
			SELECT TOP 1 @sSettleSetCopyTo = wSettleSetCopyTo
			FROM mCompanyLineGrp mclg
			WHERE mclg.wLineGrp = ''
				AND mclg.wCompNo = @cuCompNo
				AND mclg.wExpireYearMth = ''
							
			IF (@sSettleSetCopyTo != '')
			BEGIN
				--- Add CompNo which need to Copy Agent Setting
				;WITH cteCopyCompLst AS (
					SELECT item AS wCompNo
					FROM dbo.fnSplit((@sSettleSetCopyTo), ',')
				),
				cteCageLst AS (
					SELECT mc.wCompNo, mc.wCageCodeIn FROM dbo.mCage mc
					WHERE mc.wCageCode = '001'
				)
				INSERT INTO #sCopyDataSet
						( RowID ,
						    wCompNo ,
						    wCurrCode ,
						    wAgentCodeIn ,
						    wShareGrp ,
						    wDefaultPoint ,
						    wStatus ,
						    wIsDivestment ,
						    wUpdBy,
							wCageCodeIn
						)
				SELECT 0,
					cccl.wCompNo,
					@cuCurCode,
					@cuAgentCodeIn,
					'',
					@cuDefaultPoint,
					'O',
					@cuIsDivestment,
					@cuUpdBy,
					ccl.wCageCodeIn
				FROM cteCopyCompLst cccl
				INNER JOIN cteCageLst ccl
					ON ccl.wCompNo = cccl.wCompNo

			END
			------
			FETCH NEXT
			FROM gp_cursor
			INTO @cuCompNo, @cuCurCode, @cuAgentCodeIn, @cuDefaultPoint, @cuIsDivestment, @cuUpdBy
		END;
		CLOSE gp_cursor;
		DEALLOCATE gp_cursor;

		INSERT INTO #sDataSetProcess
				( RowID ,
				    wCompNo ,
				    wCurrCode ,
				    wAgentCodeIn ,
				    wShareGrp ,
				    wDefaultPoint ,
				    wStatus ,
				    wIsDivestment ,
				    wUpdBy,
					wCageCodeIn
				)
		SELECT ds.RowID ,
                ds.wCompNo ,
                ds.wCurrCode ,
                ds.wAgentCodeIn ,
                ds.wShareGrp ,
                ds.wDefaultPoint ,
                ds.wStatus ,
                ds.wIsDivestment ,
                ds.wUpdBy,
				ds.wCageCodeIn
		FROM #sCopyDataSet ds

		--IF (@pActionType = 'I')
		--BEGIN

		--Update status to 'C'
		SELECT @pXML = 
		(SELECT esids.RowID ,
                esids.wCompNo ,
                esids.wCurrCode ,
                esids.wAgentCodeIn ,
                esids.wShareGrp ,
                esids.wDefaultPoint ,
                'C' AS wStatus ,
                esids.wIsDivestment ,
                esids.wCrtDt ,
                dsp.wUpdBy ,
                dbo.fnUTC8Now() AS wTerminationDate,
				ISNULL(esids.wCageCodeIn, '') AS wCageCodeIn
		FROM dbo.eSettleItemDrinkSet esids
		INNER JOIN #sDataSetProcess dsp
			ON dsp.wAgentCodeIn = esids.wAgentCodeIn
			AND dsp.wCompNo = esids.wCompNo
			AND dsp.wCurrCode = esids.wCurrCode
		WHERE esids.wStatus = 'O'
		FOR XML RAW('Record'), ROOT('DataSet'));

		IF (@pXML IS NOT NULL)
		BEGIN
			EXEC [spa].[SetSettleItemDrinkSet_Settlement] @pXML,'U',@pMainCompNo,@pNonceToken,@pErrCode OUTPUT,@pErrMsg OUTPUT;
		END

		--Insert new record.
		SELECT @pXML = (SELECT * FROM #sDataSetProcess dsp FOR XML RAW('Record'), ROOT('DataSet'));
				
		EXEC [spa].[SetSettleItemDrinkSet_Settlement] @pXML,'I',@pMainCompNo,@pNonceToken,@pErrCode OUTPUT,@pErrMsg OUTPUT;
		--END
		--ELSE IF (@pActionType = 'U')
--         BEGIN
		--	SELECT @pXML = (SELECT * FROM #sDataSetProcess dsp FOR XML RAW('Record'), ROOT('DataSet'));
				
		--	EXEC [spa].[SetSettleItemDrinkSet_Settlement] @pXML,'U',@pMainCompNo,@pNonceToken,@pErrCode OUTPUT,@pErrMsg OUTPUT;
		--END
	
		-- Return RowID affected
		SELECT
	        RowID = RowID
	    FROM
	        @sReturnRowID
	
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
