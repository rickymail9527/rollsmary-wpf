CREATE PROCEDURE [spa].[SetProcessRollTranDtlUpd]
(
	/*版面:轉碼管理*/
	@pXML		    XML,
	@pMainCompNo	INT,	
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
	    @sDocHandle				INT,
		@sRtnCodeLog			INT,
		@sLogInfo				nvarchar(4000)='',
		@sShift4TranNo			VARCHAR(14),
		@dXmlTranNo				VARCHAR(14),
		@dXmlRowId				bigint,
	    @sErrMessageLog			VARCHAR(4000);

	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)

	SELECT @pErrCode = 0, @pErrMsg = '';

	DECLARE @tbl TABLE(
		RowID				BIGINT        NULL,		
		wCageCodeIn			VARCHAR (14) NULL,
		wTranNo				VARCHAR (14) NULL,
		wSeqNo				INT           NULL,		
		wShift				CHAR (1)  NULL,		
		wRolling			decimal(22,4) NULL,
		wDailyBal			decimal(22,4) NULL,
		wMthBal				decimal(22,4) NULL,
		wRemark				NVARCHAR (100) NULL,		
		wUpdBy				BIGINT        NULL,
		wUpdDt				datetime2     NULL,
		wRollInputCash      decimal(18,4) NULL,
		wRollInputCapital   decimal(18,4) NULL,
		wRollInputIOU       decimal(18,4) NULL,
		wRollInputCIOU      decimal(18,4) NULL,
		wRollInputMIOU       decimal(18,4) NULL,
		wIOURefNo           NVARCHAR (15) NULL,
		wAuthBy				BIGINT        NULL,
		wIsMthInterestRoll	char(1)		  NULL,
		wIsLocalCapital		char(1)		  NULL,
		wCustType			char(1)		  NULL,
		wCurrCode			varchar(3)	  NULL,
		wChipCode			VARCHAR (10)  NULL,
		wPeriodCodeIn		varchar(14)	  NULL,
		wPlayType			varchar(10)	  NULL,
		wRecordState        INT           NULL,
		wStatus				varchar(2)	  NULL,
		wStatus_Place		varchar(2)	  NULL,
		wRollSource			VARCHAR(15)	  NULL
	);

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	INSERT INTO @tbl(RowID, wCageCodeIn, wTranNo, wSeqNo, wShift, wRolling, wDailyBal, wMthBal, wRemark, wUpdBy, wUpdDt, wRollInputCash, wRollInputCapital, wRollInputIOU
		,wRollInputCIOU, wRollInputMIOU, wIOURefNo, wAuthBy, wIsMthInterestRoll, wIsLocalCapital, wCustType, wCurrCode, wChipCode, wPeriodCodeIn, wPlayType, wRecordState, wStatus, wStatus_Place, wRollSource)
	SELECT RowID, wCageCodeIn, wTranNo, wSeqNo, wShift, wRolling, wDailyBal, wMthBal, wRemark, wUpdBy, wUpdDt, wRollInputCash, wRollInputCapital, wRollInputIOU, wRollInputCIOU, wRollInputMIOU, wIOURefNo
		,wAuthBy, wIsMthInterestRoll, wIsLocalCapital, wCustType, wCurrCode, wChipCode, wPeriodCodeIn, wPlayType, wRecordState, wStatus, wStatus_Place, wRollSource
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (RowID bigint, wCageCodeIn varchar(14), wTranNo varchar(14), wSeqNo int, wShift char(1), wRolling decimal(22,4), wDailyBal decimal(22,4), wMthBal decimal(22,4)
		,wRemark nvarchar(100), wUpdBy bigint, wUpdDt datetime2, wRollInputCash decimal(18,4), wRollInputCapital decimal(18,4), wRollInputIOU decimal(18,4), wRollInputCIOU decimal(18,4), wRollInputMIOU DECIMAL(18,4)
		,wIOURefNo NVARCHAR (15), wAuthBy BIGINT, wIsMthInterestRoll char(1), wIsLocalCapital char(1), wCustType char(1), wCurrCode varchar(3), wChipCode VARCHAR (10),wPeriodCodeIn varchar (14)
		,wPlayType varchar(10), wRecordState INT, wStatus varchar(2), wStatus_Place	varchar(2), wRollSource VARCHAR(15)
	)

	SELECT @dXmlTranNo = wTranNo, @dXmlRowId = RowID FROM @tbl;
	SELECT @sShift4TranNo = rts4.wTranNo
		FROM eRollTran AS rt
			 INNER JOIN	eRollTran AS rts4 ON rt.wAgentCodeIn = rts4.wAgentCodeIn AND rt.wPeriodCodeIn = rts4.wPeriodCodeIn
		WHERE rt.RowId = @dXmlTranNo AND rts4.wShift = 4;


	declare @sComboCount int;
	select 
		@sComboCount = count(*)
	from @tbl tbl
	inner join eRollTran er
		on er.wTranNo = tbl.wTranNo
	inner join mCompany mc
		on er.wCompNo = mc.wCompNo
	inner join vwManilaRollCombo vmrc
		on vmrc.wLocationGrp = mc.wLocationGrp
	where 
		er.wTranNo = @dXmlTranNo 
		and vmrc.wPlayType = isnull(tbl.wPlayType, '')
		and vmrc.wChipCode = tbl.wChipCode
		and vmrc.wCurrCode = tbl.wCurrCode
		and vmrc.wShowType = er.wShowType


	BEGIN TRY
		DECLARE 
		@dRollDateTime datetime2, 
		@dCompNo int, 
		@dAgentCodeIn varchar(14), 
		@dLineGrp nvarchar(10), 
		@dRowId bigint,
		@vXML XML,
		@sPlayType VARCHAR(10),
		@sCurrCode VARCHAR(3),
		@sChipCode VARCHAR(10),
		@sYearMth VARCHAR(6),
		@sPeriodCodeIn VARCHAR(14),
		@sUpdBy BIGINT,
		@sUpdDt DATETIME,
		@sFxRate NUMERIC(12,6)

		IF @sShift4TranNo IS NOT NULL 
		BEGIN
			SET @pErrMsg = 'Cannot Modify as rolling has Shift 4 Adjustment';
			RAISERROR (@pErrMsg, 16, 1);
		END		

		SET @sBeginTranCount = @@trancount;
		IF @sBeginTranCount = 0 BEGIN
			BEGIN TRAN
		END

		--- manila compno Rolling checking
		IF isnull(@sComboCount, 0) = 0
		BEGIN			
			set @pErrMsg = N'轉碼組合不存在';
			RAISERROR (@pErrMsg, 16, 1);
		END

		--UPDATE @tbl SET wAuthBy = 1000000337;
		SELECT @pXML = (SELECT * FROM @tbl FOR XML RAW('Record'), ROOT('DataSet'));

		EXEC [spa].[SetRollTranRecordUpdate]
		--(
			@pSessionInfo	= '',    
			@pRowCompNo		= @pMainCompNo,
			@pXML		    = @pXML,
			@pRtnCode		= @pErrCode output,
			@pErrMessage	= @pErrMsg output
		--)

		IF @pErrCode <> 0 
		BEGIN
			EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'UpdateRollTranDtlForUpdate', @pErrMsg, @pErrCode OUTPUT, @pErrCode OUTPUT;
			RAISERROR (@pErrMsg, 16, 1);
		END 

		SELECT 
			@dRollDateTime = rtd.wRollDateTime, 
			@dCompNo = rtd.wCompNo, 
			@dAgentCodeIn = rtd.wAgentCodeIn, 
			@dLineGrp = a.wLineGrp,
			@sChipCode = rt.wChipCode,
			@sCurrCode = rt.wCurrCode,
			@sPlayType = rt.wPlayType, 
			@sYearMth = rtd.wYear + rtd.wMonth,
			@sPeriodCodeIn = rtd.wPeriodCodeIn,
			@sUpdBy = rtd.wUpdBy,
			@sUpdDt = rtd.wUpdDt,
			@sFxRate = rtd.wFxRate,
			@dRowId = rtd.RowID 
		FROM dbo.eRollTranDtl AS rtd
		LEFT OUTER JOIN dbo.mAgent AS a 
			ON rtd.wAgentCodeIn = a.wAgentCodeIn 
			AND a.wStatus = 'A' 
		INNER JOIN dbo.eRollTran rt
			ON rt.wTranNo = rtd.wTranNo
		WHERE rtd.RowID = @dXmlRowId;

		EXEC [util].[spzRecalRollTranDailyAndMonthlyBal]
		--(
			@pFRollDateTime		= @dRollDateTime,
			@pCompNo			= @dCompNo,
			@pAgentCodeIn		= @dAgentCodeIn,
			@pRun				= 1
		--)

		IF @pErrCode <> 0 RAISERROR (@pErrMsg, 16, 1);

		IF  EXISTS(Select 1 FROM  dbo.fnGetCompRollMode() WHERE wCompNo =  @dCompNo AND wCreateSettleSetWhenRoll='1') AND ISNULL(@sPlayType,'') != '' BEGIN
			IF NOT EXISTS (SELECT * FROM dbo.eSettleItemSet esis WHERE 
																	esis.wAgentCodeIn = @dAgentCodeIn 
																	AND ISNULL(esis.wPlayType,'') = ISNULL(@sPlayType,'') 
																	AND esis.wChipCode = @sChipCode 																		
																	AND esis.wCurrCode = @sCurrCode 
																	AND esis.wCompNo = @dCompNo 
																	AND esis.wType = 'I' 
																	AND esis.wEffectYearMth <= @sYearMth 
																	AND (wExpireYearMth='' or wExpireYearMth>= @sYearMth)
			) BEGIN
				EXEC spa.SetManilaSettleItemSet @dCompNo,@dAgentCodeIn,@sPeriodCodeIn,@sCurrCode,@sFxRate,@sChipCode,@sPlayType,@sYearMth,@sUpdBy,@sUpdDt
			END
		END

		SELECT RowID = RowID FROM @sReturnRowID;
		COMMIT TRAN
	END TRY
	BEGIN CATCH
		DECLARE 
	        @sErrorNum INT, 
	        @sCatchErrorMessage NVARCHAR(4000), 
	        @xstate INT,
	        @sProcedureName VARCHAR(100);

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