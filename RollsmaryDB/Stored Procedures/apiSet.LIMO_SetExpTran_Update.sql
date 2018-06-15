SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[LIMO_SetExpTran_Update]
	@pRowID             BIGINT, -- ACS RowID
	@pLIMORefSysId      VARCHAR(40), -- LIMO Record ID
	@pCompNo		INT,
	@pXml XML,
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE
	@sDocHandle				INT,
	@sXml					XML,
	@sNonceToken VARCHAR(64) = '',
	@sUpdBy	VARCHAR(20)

	DECLARE @sReturn TABLE
         (RowID    BIGINT,
          wErrCode INT,
          wErrMsg  NVARCHAR(200)
         );
          --dbml
         --SELECT * FROM @sReturn; RETURN

	SELECT @pErrCode = 0, @pErrMsg = '';
	SELECT @sUpdBy = wValue FROM dbo.mSysTable mst  WHERE mst.wItemCode = 'SYSTEM_USER_RID'
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	SELECT
	    RowID = @pRowID , wReferId = @pLIMORefSysId ,*
	INTO
	    #sDataSetExpTranUpdate
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		wRemark nvarchar(500),
		wVoucherNo NVARCHAR(400)
	)

	SELECT @sXML = 
	(select et.RowID,
		et.wCompNo,
		et.wCageCodeIn,
		et.wTranNo,
		et.wDate,
		et.wCurDateTime,
		et.wShift,
		et.wAgentCodeIn,
		et.wCardCodeIn,
		et.wCustName,
		et.wRequestAgentCodeIn,
		et.wShopName,
		et.wExpTypeCode,
		et.wExpTargetCode,
		et.wExpCode,
		et.wExpSubCode1,
		et.wCurCode,
		et.wRoomNo,
		et.wRoomCfmCode,
		et.wRoomBookDt,
		et.wRoomCheckInDt,
		et.wRoomDeptDt,
		et.wNight,
		et.wUnit,
		et.wPrice,
		et.wRoomExpAmt,
		et.wAmount,
		et.wExpLocation,
		s.wVoucherNo,
		et.wVoucherDt,
		s.wRemark,
		et.wPeriodCodeIn,
		et.wExpType,
		et.wExpGroup,
		et.wDeductType,
		et.wPrtPage,
		et.wPrtRow,
		et.wTotSetAmt,
		@sUpdBy wUpdBy,
		GETDATE() wUpdDt,
		et.wRefRid,
		et.wReferId,
		et.wExpSite,
		et.wReferUpdBy,
		et.wEliteCodeIn,
		et.wSettleInstantTranNo,
		et.wIsAdj,
		et.wForeignTranRefNo,
		et.wFxRateHKD,
		et.wFxRateRMB,
		et.wExpDesc,
		et.wExtUpdBy,
		et.wInvoiceDateTime_CRM,
		et.wAmountActual_CRM,
		et.wCardNo_CRM,
		et.wAuthorizer_CRM,
		et.wExpCategory,
		et.wGuid,
		et.wProductCategory,
		et.wProductDetail,
		et.wBookingRid,
		et.wBookingActionRid,
		et.wIsDepositExposed,
        et.wBookingStatus
	from #sDataSetExpTranUpdate s
	inner join eExpTran et on s.RowID = et.RowID and s.wReferId = et.wReferId and et.wExpGroup = 'LIMO'
	FOR XML RAW('Record'), ROOT('DataSet')
	)

	EXEC [spa].[SetExpTran]
              @sXML,
              'U',
              @pCompNo,
              @sNonceToken,
              @pErrCode OUTPUT,
              @pErrMsg OUTPUT;

	IF OBJECT_ID('tempdb..#sDataSetExpTranUpdate') IS NOT NULL
	DROP TABLE #sDataSetExpTranUpdate
END
GO
