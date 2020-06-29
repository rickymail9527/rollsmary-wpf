SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetSettleItemDrinkSet]
(
	--2020-06-23 OP#29498 佣金設定優化 (跟貨幣), eSettleItemSet改爲eSettleItemSetV2,  去掉wChipCode，wPlayType這兩個Field
	@pXml			xml,

	@pUpdBy			bigint,
	@pMainCompNo	INT,
	@pNonceToken	VARCHAR(64), 
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE	@sBeginTranCount AS	INT = 0,
		@sThisTableName		 AS VARCHAR(50) = 'eSettleItemSetV2', -- For RowID	    
	    @sRowID				 AS	BIGINT = 0,
		@sDocHandle			 AS	INT,
	    @dCurDt				 AS datetime = GETDATE(),
		@dNewYearMth		 AS varchar(6),
	    @dPrevYearMth		 AS varchar(6),
		@dExpireYearMth		 AS varchar(6) = '',
		@dCntTmp			 AS int = 0,
		@dAddNew			 AS int = 0;  -- 0 Add new, >0 为 update.

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXml

	DECLARE @dTmp AS TABLE(
		RowID		    bigint,
		wPeriodCodeIn	varchar(14),
		wType			varchar(5),
		wDrinkPeriod	int,
		wDrinkStatus	char(1)
	);

	INSERT INTO @dTmp (RowID, wPeriodCodeIn, wType, wDrinkPeriod, wDrinkStatus)
	SELECT RowID, wPeriodCodeIn, wType, wDrinkPeriod, wDrinkStatus
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wPeriodCodeIn varchar(14),wType varchar(5),wDrinkPeriod int, wDrinkStatus varchar(1)
	    );
		
	DECLARE @dRowId		    bigint,
			@dPeriodCodeIn	varchar(14),
			@dType			varchar(5),
			@dDrinkPeriod	int,
			@dDrinkStatus	char(1);

	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';

	BEGIN TRY		
		IF @sBeginTranCount = 0 BEGIN
			BEGIN TRAN
		END

		DECLARE d_cur CURSOR FOR
			SELECT RowID, wPeriodCodeIn, wType, wDrinkPeriod, wDrinkStatus FROM @dTmp
		OPEN d_cur;
		FETCH NEXT FROM d_cur INTO @dRowId, @dPeriodCodeIn, @dType, @dDrinkPeriod, @dDrinkStatus
		WHILE @@FETCH_STATUS = 0
		BEGIN
			SELECT @sRowID = 0, @dNewYearMth = NULL, @dPrevYearMth = NULL, @dExpireYearMth = '', @dCntTmp = 0, @dAddNew	= 0;

			SELECT @dNewYearMth = item FROM dbo.fnSplit(@dPeriodCodeIn, '_') WHERE RowId = 2;
			SET @dPrevYearMth = CONVERT(VARCHAR(6), DATEADD(MM, -1, CONVERT(DATETIME, SUBSTRING(@dNewYearMth, 1, 4) + '-' + SUBSTRING(@dNewYearMth, 5, 2) + '-01')), 112);

			SELECT @dAddNew = COUNT(1) FROM dbo.eSettleItemSetV2 WHERE RowID = @dRowId AND wPeriodCodeIn = @dPeriodCodeIn AND wType = @dType;

			IF @dAddNew = 0
			BEGIN
				SELECT @dCntTmp = COUNT(1) FROM dbo.eSettleItemSetV2 WHERE RowID = @dRowId AND wType = @dType;
				IF @dCntTmp > 0
				BEGIN
					SELECT @dExpireYearMth = wExpireYearMth FROM dbo.eSettleItemSetV2 WHERE RowID = @dRowId AND wType = @dType;
					UPDATE dbo.eSettleItemSetV2 SET wExpireYearMth = @dPrevYearMth WHERE RowID = @dRowId AND wType = @dType;
					EXEC spa.GetRowId
					--(
						@pCompNo		= @pMainCompNo,
						@pTableName		= @sThisTableName,
						@pReturnRID		= @sRowID OUTPUT
					--)
					INSERT INTO [dbo].[eSettleItemSetV2](RowID,wItemSetCodeIn,wCompNo,wPeriodCodeIn,wSettleType,wType,wAgentCodeIn,wCompCodeIn,wAgentCodeIn01,
						wAgentCodeIn02,wAgentCodeIn03,wAgentCodeIn04,wAgentCodeIn05,wAgentCodeIn06,wAgentCodeIn07,wAgentCodeIn08,wAgentCodeIn09,wAgentCodeIn10,wIntroducerCodeIn01,
						wIntroducerCodeIn02,wRollTypeCode,wCompCommRate,wCommRate01,wCommRate02,wCommRate03,wCommRate04,wCommRate05,wCommRate06,wCommRate07,
						wCommRate08,wCommRate09,wCommRate10,wIntroCommRate01,wIntroCommRate02,wCompDrinkRate,wDrinkRate01,wDrinkRate02,wDrinkRate03,wDrinkRate04,
						wDrinkRate05,wDrinkRate06,wDrinkRate07,wDrinkRate08,wDrinkRate09,wDrinkRate10,wIntroDrinkRate01,wIntroDrinkRate02,wStatus,wUpdBy,
						wUpdDt,wDrinkToCashRate,wDrinkPeriod,wDrinkStatus,wUpdBy_Drink,wUpdDt_Drink,wEffectYearMth,wExpireYearMth,wDrinkToCashRate_Share,
						wLineGrp,wAgentLevel01,wAgentLevel02,wAgentLevel03,wAgentLevel04,wAgentLevel05,wAgentLevel06,wAgentLevel07,wAgentLevel08,wAgentLevel09,wAgentLevel10,
						wCurrCode,wFxRate,wSettleCurrCode,wRemark, wCageCodeIn, wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01)
					SELECT
						@sRowID,CAST(@sRowID AS varchar(20)),wCompNo,@dPeriodCodeIn,wSettleType,wType,wAgentCodeIn,wCompCodeIn,wAgentCodeIn01,
						wAgentCodeIn02,wAgentCodeIn03,wAgentCodeIn04,wAgentCodeIn05,wAgentCodeIn06,wAgentCodeIn07,wAgentCodeIn08,wAgentCodeIn09,wAgentCodeIn10,wIntroducerCodeIn01,
						wIntroducerCodeIn02,wRollTypeCode,wCompCommRate,wCommRate01,wCommRate02,wCommRate03,wCommRate04,wCommRate05,wCommRate06,wCommRate07,
						wCommRate08,wCommRate09,wCommRate10,wIntroCommRate01,wIntroCommRate02,wCompDrinkRate,wDrinkRate01,wDrinkRate02,wDrinkRate03,wDrinkRate04,
						wDrinkRate05,wDrinkRate06,wDrinkRate07,wDrinkRate08,wDrinkRate09,wDrinkRate10,wIntroDrinkRate01,wIntroDrinkRate02,wStatus,wUpdBy,
						wUpdDt,wDrinkToCashRate,@dDrinkPeriod,(CASE WHEN @dDrinkStatus = 'C' THEN 'C' ELSE 'O' END),@pUpdBy, @dCurDt,@dNewYearMth,@dExpireYearMth,wDrinkToCashRate_Share,
						wLineGrp,wAgentLevel01,wAgentLevel02,wAgentLevel03,wAgentLevel04,wAgentLevel05,wAgentLevel06,wAgentLevel07,wAgentLevel08,wAgentLevel09,wAgentLevel10,
						wCurrCode,wFxRate,wSettleCurrCode,wRemark, wCageCodeIn, wRewardsCodeIn01, wRewardsCommRate01, wRewardsDrinkRate01
					FROM dbo.eSettleItemSetV2 WHERE RowID = @dRowId AND wType = @dType;
				END
			END
			ELSE
				UPDATE dbo.eSettleItemSetV2 SET wDrinkPeriod = @dDrinkPeriod, wDrinkStatus = (CASE WHEN @dDrinkStatus = 'C' THEN 'C' ELSE 'O' END)
						,wUpdBy_Drink = @pUpdBy, wUpdDt_Drink = @dCurDt
					WHERE RowID = @dRowId;

			FETCH NEXT FROM d_cur INTO @dRowId, @dPeriodCodeIn, @dType, @dDrinkPeriod, @dDrinkStatus
			SELECT @sRowID as wRowID;
		END;
		CLOSE d_cur;
		DEALLOCATE d_cur;
		
	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN

	        COMMIT;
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
