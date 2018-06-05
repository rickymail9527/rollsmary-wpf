SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [util].[spzVoidIOU]
(
	/*
		exec [util].[spzVoidIOURtn] 0, '', 'Y', 'Y', 0, ''
	*/
	/***** 未 complete ****/
	@pVoidIOURID	bigint,
	@pVoidIOUType	varchar(5),	-- IOU, SIOU
	@pIsRtnIOU	VARCHAR(1) = 'Y',
	@pPreview	VARCHAR(1) = 'Y',
	@pRtnCode int output,
	@pErrMessage nvarchar(2000) output
)
AS
BEGIN
	SET NOCOUNT ON;
	----------------------------------------------------------------------------------------
	-- Skip all trigger
	declare @sContext_info varbinary(128)
	set @sContext_info = cast('skipTableLog' as varbinary(128))
	set Context_info @sContext_info;
	----------------------------------------------------------------------------------------
	Declare @sIOURid bigint, @sRefNo varchar(15), @sTranType varchar(5)
	SET @pIsRtnIOU = 'Y';	
	---
	IF @pVoidIOUType = 'IOU' BEGIN
		WITH cteAllIOUTran AS (
		  SELECT RowID, wRefNo FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID, wRefNo FROM arch.vwIOUTran AS vit
		)
		Select @sRefNo =wRefNo From cteAllIOUTran Where RowID= @pVoidIOURID;
	END
	ELSE IF @pVoidIOUType = 'SIOU' BEGIN
		WITH cteAllSpecialIOUTran AS (
		  SELECT RowID, wRefNo FROM dbo.eSpecialIOUTran AS esit
		  UNION ALL
		  SELECT RowID, wRefNo FROM arch.vwSpecialIOUTran AS vsit
		)
		Select @sRefNo =wRefNo From cteAllSpecialIOUTran Where RowID= @pVoidIOURID;
	END
	--Select top 1 @pVoidIOURID = z.wIOURID, @pVoidIOUType = wType, @sRefNo =wRefNo From zCorrectIOUPenalty z;

	--- Check
	IF @pVoidIOUType = 'IOU' BEGIN
		IF (Select COUNT(*) 
			 FROM (SELECT RowID, wIsVoid FROM dbo.eIOUTran AS eit UNION ALL SELECT RowID, wIsVoid FROM arch.vwIOUTran AS vit) iou 
			 WHERE RowID = @pVoidIOURID And wIsVoid = 'Y') > 0 
		BEGIN
			set @pRtnCode = 1; set @pErrMessage = 'Transaction already Void';
			raiserror (@pErrMessage, 11, 1)
			goto spReturn;
		END
		IF @pIsRtnIOU = 'N' And (Select COUNT(*) 
							 FROM (SELECT RowID, wRefNo, wTranType FROM dbo.eIOUTran AS eit UNION ALL SELECT RowID, wRefNo, wTranType FROM arch.vwIOUTran AS vit) iou 
							 WHERE wRefNo = @sRefNo And wTranType like '%R%') > 0 
		BEGIN
			set @pRtnCode = 2; set @pErrMessage = 'Marker Return exsists';
			raiserror (@pErrMessage, 11, 1)
			goto spReturn;
		END
	END
	ELSE IF @pVoidIOUType = 'SIOU' BEGIN
		IF (Select COUNT(*) 
			 FROM (SELECT RowID, wIsVoid FROM dbo.eSpecialIOUTran AS esit UNION ALL SELECT RowID, wIsVoid FROM arch.vwSpecialIOUTran AS vsit) siou 
			 WHERE RowID = @pVoidIOURID And wIsVoid = 'Y') > 0 
		BEGIN
			set @pRtnCode = 1; set @pErrMessage = 'Transaction already Void';
			raiserror (@pErrMessage, 11, 1)
			goto spReturn;
		END
		IF @pIsRtnIOU = 'N' And (Select COUNT(*) 
							 FROM (SELECT RowID, wRefNo, wTranType FROM dbo.eSpecialIOUTran AS esit UNION ALL SELECT RowID, wRefNo, wTranType FROM arch.vwSpecialIOUTran AS vsit) siou 
							 WHERE wRefNo = @sRefNo And wTranType like '%R%') > 0 
		BEGIN
			set @pRtnCode = 2; set @pErrMessage = 'Marker Return exsists';
			raiserror (@pErrMessage, 11, 1)
			goto spReturn;
		END
	END

	IF @pPreview = 'N' BEGIN
		IF @pVoidIOUType = 'IOU' BEGIN
			WITH cteAllIOUTran AS (
				SELECT RowID, wIsVoid, wStatus FROM dbo.eIOUTran AS eit
				UNION ALL
				SELECT RowID, wIsVoid, wStatus FROM arch.vwIOUTran AS vit
			)
			Update r Set r.wIsVoid = 'Y', r.wStatus = (CASE WHEN @pIsRtnIOU='N' THEN 'C' ELSE r.wStatus END)
				From cteAllIOUTran r 
				Where r.RowID = @pVoidIOURID
		END
		ELSE IF @pVoidIOUType = 'SIOU' BEGIN
			WITH cteAllSpecialIOUTran AS (
				SELECT RowID, wIsVoid, wStatus FROM dbo.eSpecialIOUTran AS esit
				UNION ALL
				SELECT RowID, wIsVoid, wStatus FROM arch.vwSpecialIOUTran AS vsit
			)
			Update r Set r.wIsVoid = 'Y', r.wStatus = (CASE WHEN @pIsRtnIOU='N' THEN 'C' ELSE r.wStatus END)
				From cteAllSpecialIOUTran r 
				Where r.RowID = @pVoidIOURID
		END
	END

spReturn:

	/*
	eIOUTran _data = this.ObjectContext.eIOUTran.Where(q => q.RowID == row.RowID).FirstOrDefault();
            if (row.wTranType.Last() == 'R') {

                // Update IOU Record - Settle Amount
                string _tranType = row.wTranType.Substring(0, row.wTranType.Length - 1) + "O";
                DateTime? _lastSettleDate = null;
                var _qIOUReturn = ObjectContext.eIOUTran.Where(q => q.wRefNo.Equals(row.wRefNo) && q.wTranType.Equals(row.wTranType));
                if (_qIOUReturn.Any()) {
                    _lastSettleDate = _qIOUReturn.Max(q => q.wDate).Date;
                }
                eIOUTran _dataCs = ObjectContext.eIOUTran.Where(q => q.wRefNo == row.wRefNo && q.wTranType == _tranType).OrderBy(q => q.wCurDateTime).FirstOrDefault();
                _dataCs.wTotSetAmt = _dataCs.wTotSetAmt - (row.wAmount);
                _dataCs.wTotSetAmtHKD = _dataCs.wTotSetAmtHKD - (row.wAmountHKD);
                _dataCs.wLastSettleDate = _lastSettleDate;
                _dataCs.wStatus = (_dataCs.wTotSetAmt == _dataCs.wAmount) ? "C" : "O";
                UpdateEIOUTran(_dataCs);
            }

            //Void Transaction           
            eIOUTran _dataVoid = new eIOUTran();
            Util.CopyClassProperties(_data, _dataVoid);
            _dataVoid.wCurDateTime = DateTime.UtcNow.AddHours(8);
            _dataVoid.wAmount = _data.wAmount * -1;
            _dataVoid.wAmountHKD = _data.wAmountHKD * -1;
            _dataVoid.wPenaltyRtnAmount = _data.wPenaltyRtnAmount * -1;
            _dataVoid.wPenaltyRtnAmountHKD = _data.wPenaltyRtnAmountHKD * -1;
            _dataVoid.wRemark += "[" + Lang.btnCancel + _data.wCurDateTime.ToString("yyyy-MM-dd HH:mm") + (_dataVoid.wTranType.Last() == 'R' ? Lang.btnReturn : Lang.GrpMarker) + "]";
            _dataVoid.wSettleCompNo = _data.wCompNo; // Void 單 必需 是 開單的場
            _dataVoid.wVoidRid = _data.RowID;
            _dataVoid.wUpdDt = DateTime.UtcNow.AddHours(8);
            _dataVoid.wUpdBy = row.wUpdBy;
            List<spqGetCurrentCompShiftPeriodResult> _q = GetCurrentCompShiftPeriod(row.wCompNo, row.wLineGrp);
            if (_q.Count > 0) {
                spqGetCurrentCompShiftPeriodResult _dateShift = _q.FirstOrDefault();
                if (_dateShift.wDate != null) _dataVoid.wDate = _dateShift.wDate.Value.Date;
                _dataVoid.wShift = _dateShift.wShift;
                _dataVoid.wPeriodCodeIn = _dateShift.wPeriodCodeIn;
            }
            InsertEIOUTran(_dataVoid);

            // Create Penalty Rtn Tran if wPenaltyRtnAmount >0
            if (row.wPenaltyRtnAmount > 0) {
                eIOUPenalty _iouPenRec = new eIOUPenalty() {
                    RowID = 0,
                    wTranNo = "",
                    wCompNo = row.wCompNo,
                    wCageCodeIn = row.wCageCodeIn,
                    wDate = row.wDate,
                    wShift = row.wShift,
                    wCurDateTime = DateTime.UtcNow.AddHours(8),
                    wAgentCodeIn = row.wAgentCodeIn,
                    wCurrCode = row.wCurrCode,
                    wFxRate = row.wFxRate,
                    wInAmt = 0,
                    wInAmtHKD = 0,
                    wOutAmt = -1 * row.wPenaltyRtnAmount,
                    wOutAmtHKD = -1 * row.wPenaltyRtnAmountHKD,
                    wTotSettleAmt = 0,
                    wTotSettleAmtHKD = 0,
                    wPeriodCodeIn = row.wPeriodCodeIn,
                    wSettleTranNo = "",
                    wItemType = "",
                    wActionType = "ADJ",
                    wRemark = "VOID",
                    wDisable_Current = 0,
                    wDisable_Permanent = 0,
                    wLastSettleDate = null,
                    wPenaltyRID = row.wPenaltyRtnRid,
                    wStatus = "O",
                    wUpdBy = row.wUpdBy,
                    wUpdDt = row.wUpdDt,
                    wSystem = "Y",
                    // IOU Info
                    wIOURid = 0,
                    wRefNo = row.wRefNo,
                    wCreateDate = null,
                    wAmount = 0,
                    wAmountHKD = 0,
                    wCreditDays = 0,
                    wPenaltyStartDate = null,
                    wBFRemain = 0,
                    wBFRemainHKD = 0,
                    wRtnAmt = 0,
                    wRtnAmtHKD = 0,
                    wRtnDate = null,
                    wPenaltyDays = 0,
                    wPenaltyRate = 0,
                    wCurPenalty = 0,
                    wCurPenaltyHKD = 0,
                    wRemainAmt = 0,
                    wRemainAmtHKD = 0,
                    wYearMth = null,
                    wMType = "IOU",
                    wSettleType = "IOU"
                };

	*/
END

GO
