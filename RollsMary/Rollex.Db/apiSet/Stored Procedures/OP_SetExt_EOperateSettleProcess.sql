CREATE PROCEDURE [apiSet].[OP_SetExt_EOperateSettleProcess](
	@pCustRealWinLossHKD AS NUMERIC(18,4),
	@pSettleDate AS DATETIME,
	@pOpearateRefNo AS VARCHAR(20),
	@pMarkerDays AS INT,
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;
	BEGIN TRY
		DECLARE @sBeginTranCount INT = 0,
		        @sSpecialIOURID BIGINT,
				@sIOUAdjustAmt NUMERIC(16, 4),
				@sHoldAjustAmt NUMERIC(16, 4)
				--@sMarkerDays INT
		
		SET @sBeginTranCount = @@trancount;
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		SELECT @sSpecialIOURID = RowID FROM eSpecialIOUTran WHERE wOperateRefNo = @pOpearateRefNo And RIGHT(wTranType, 1) = 'O' AND wTranType !='TSO'
		SET @sIOUAdjustAmt = @pCustRealWinLossHKD * -1
		SET @sHoldAjustAmt = (CASE WHEN @pCustRealWinLossHKD > 0 THEN 0 ELSE @pCustRealWinLossHKD * -1 END) 
		--SET @sMarkerDays = isnull((SELECT TOP 1 wTitle FROM mLookup WHERE wType='COMMTYPEDAY' And wCode = @pCommType),0)

        --- Update 營運單
		IF(@sSpecialIOURID IS NOT NULL OR @sSpecialIOURID != 0) BEGIN
		    --2017.1.18 copy from hk
	        --Special handle 2017 check systable 'SPECIAL_CREDITDAY'
			--Special handle Credit Day 收到老闆通知說希望在16/1~3/2期間所簽的marker到期日統一set到28/2 2017

			DECLARE @sSpecialCreditDay int = -100
			IF	(SELECT wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'SPECIAL_CREDITDAY') = 'Y'						
			BEGIN							
				SELECT @sSpecialCreditDay = DATEDIFF(DAY,@pSettleDate,'2017-02-28') + 1
				FROM eSpecialIOUTran ds
				INNER JOIN dbo.mAgent ma 
				ON ds.wAgentCodeIn = ma.wAgentCodeIn
				WHERE ds.RowID = @sSpecialIOURID
				AND @pSettleDate <= '2017-02-03'
				AND @pSettleDate >= '2017-01-16'
				AND ma.wLineGrp NOT IN (SELECT DISTINCT wLineGrp FROM mCompanyLineGrp WHERE wExpireYearMth = '' AND wLineGrp != '' AND wHaveCounter in (1, -2))
			END

			UPDATE
				eSpecialIOUTran
			SET
				wAmountForeign = @sIOUAdjustAmt,
				wFxRate = 1,
				wAmountHKD = Round(@sIOUAdjustAmt * wFxRateHKD, 0),
				wAmount = @sIOUAdjustAmt,
				wRemark = (CASE WHEN isnull(wRemark,'') != '' THEN wRemark + CHAR(13) ELSE isnull(wRemark,'') END) + 
							N'[系統修改, ' + CONVERT(VARCHAR(50), GETDATE(), 21) + N' 結算金額:' + 
							(CASE WHEN @pCustRealWinLossHKD <0 THEN N'客下' ELSE N'客上' END) + ' ' + CAST(abs(CONVERT(NUMERIC(18,4),@pCustRealWinLossHKD/10000)) AS VARCHAR(50)) + N'萬]',
				wCheckOutDateTime = @pSettleDate,
				wCreditDay = (CASE WHEN @sIOUAdjustAmt < 0 THEN 0 WHEN @sSpecialCreditDay > 0 and @sSpecialCreditDay > @pMarkerDays THEN @sSpecialCreditDay ELSE @pMarkerDays END),
				wPenaltyRate = (CASE WHEN @sIOUAdjustAmt < 0 THEN 0 ELSE 1 END),
				wStatus = (CASE WHEN @sIOUAdjustAmt = 0 THEN 'C' ELSE 'O' END),
				wTranType = (CASE WHEN @sIOUAdjustAmt < 0 THEN 'CWO' ELSE (CASE WHEN wTranType In ('CWO') THEN 'IO' ELSE wTranType END) END)
			WHERE
				RowID = @sSpecialIOURID
			AND
				RIGHT(wTranType, 1) = 'O' AND wTranType !='TSO' And wType ='Y' AND wStatus = 'O'
		END

		--- 凍結存單
		DECLARE @sCapitalRID BIGINT
		SELECT @sCapitalRID = RowID FROM eCapitalTran WHERE wOperateRefNo =  @pOpearateRefNo And wTranType like '%S%'
		IF (@sCapitalRID IS NOT NULL Or @sCapitalRID != 0) BEGIN
			UPDATE
				eCapitalTran
			SET
				wAmount = @sHoldAjustAmt,
				--wGrpTotAmt
				wRemark = (CASE WHEN isnull(wRemark,'') != '' THEN wRemark + CHAR(13) ELSE isnull(wRemark,'') END) + 
							N'[系統修改, ' + CONVERT(VARCHAR(50), GETDATE(), 21) + N' 結算金額:' + 
							(CASE WHEN @pCustRealWinLossHKD < 0 THEN N'客下' ELSE N'客上' END) + ' ' + CAST(abs(CONVERT(NUMERIC(18,4),@pCustRealWinLossHKD/10000)) AS VARCHAR(50)) + N'萬]',
				wStatus = (CASE WHEN @sHoldAjustAmt = 0 THEN 'C' ELSE 'O' END)
			WHERE
				RowID = @sCapitalRID AND wStatus = 'O'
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
	  	EXEC spa.WriteErrorLog 0, 0, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
END
