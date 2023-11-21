SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessRollTranDtlUpd]
(
	/*版面:轉碼管理*/
	@pXML		    XML,
	@pMainCompNo	INT,	
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT

	/*
		Remark: #1 - 2017-07-20 - 現時Agent做任何轉碼時都會Gen佣金設定 (新SP: [spa].[SetSettleItemSetGenerate])
				#2 - 2018-06-04 - spa.SetSettleItemSetGenerate 搬入去eQueProcs
	*/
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
		wRollSource			VARCHAR(15)	  NULL,
		wSettleCurrCode		VARCHAR(3)	  NULL
	);

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	INSERT INTO @tbl(RowID, wCageCodeIn, wTranNo, wSeqNo, wShift, wRolling, wDailyBal, wMthBal, wRemark, wUpdBy, wUpdDt, wRollInputCash, wRollInputCapital, wRollInputIOU
		,wRollInputCIOU, wRollInputMIOU, wIOURefNo, wAuthBy, wIsMthInterestRoll, wIsLocalCapital, wCustType, wCurrCode, wChipCode, wPeriodCodeIn, wPlayType, wRecordState, wStatus, wStatus_Place, wRollSource, wSettleCurrCode)
	SELECT RowID, wCageCodeIn, wTranNo, wSeqNo, wShift, wRolling, wDailyBal, wMthBal, wRemark, wUpdBy, wUpdDt, wRollInputCash, wRollInputCapital, wRollInputIOU, wRollInputCIOU, wRollInputMIOU, wIOURefNo
		,wAuthBy, wIsMthInterestRoll, wIsLocalCapital, wCustType, wCurrCode, wChipCode, wPeriodCodeIn, wPlayType, wRecordState, wStatus, wStatus_Place, wRollSource, wSettleCurrCode
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (RowID bigint, wCageCodeIn varchar(14), wTranNo varchar(14), wSeqNo int, wShift char(1), wRolling decimal(22,4), wDailyBal decimal(22,4), wMthBal decimal(22,4)
		,wRemark nvarchar(100), wUpdBy bigint, wUpdDt datetime2, wRollInputCash decimal(18,4), wRollInputCapital decimal(18,4), wRollInputIOU decimal(18,4), wRollInputCIOU decimal(18,4), wRollInputMIOU DECIMAL(18,4)
		,wIOURefNo NVARCHAR (15), wAuthBy BIGINT, wIsMthInterestRoll char(1), wIsLocalCapital char(1), wCustType char(1), wCurrCode varchar(3), wChipCode VARCHAR (10),wPeriodCodeIn varchar (14)
		,wPlayType varchar(10), wRecordState INT, wStatus varchar(2), wStatus_Place	varchar(2), wRollSource VARCHAR(15), wSettleCurrCode VARCHAR(3)
	)

	SELECT @dXmlTranNo = wTranNo, @dXmlRowId = RowID FROM @tbl;
	SELECT @sShift4TranNo = rts4.wTranNo
		FROM dbo.eRollTran AS rt
			 INNER JOIN	dbo.eRollTran AS rts4 ON rt.wAgentCodeIn = rts4.wAgentCodeIn AND rt.wPeriodCodeIn = rts4.wPeriodCodeIn
		WHERE rt.RowId = @dXmlTranNo AND rts4.wShift = 4;


	declare @sComboCount int;
	select 
		@sComboCount = count(*)
	from @tbl tbl
	inner join dbo.eRollTran  er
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
		@dCageCodeIn VARCHAR(14),
		@dAgentCodeIn varchar(14), 
		@dLineGrp nvarchar(10), 
		@dShareGrp NVARCHAR(10),
		@dRowId bigint,
		@vXML XML,
		@sPlayType VARCHAR(10),
		@sCurrCode VARCHAR(3),
		@sChipCode VARCHAR(10),
		@sYearMth VARCHAR(6),
		@sPeriodCodeIn VARCHAR(14),
		@sUpdBy BIGINT,
		@sUpdDt DATETIME,
		@sFxRate NUMERIC(12,6),
		@dDate DATE,
		@dShowType VARCHAR(3)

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
			@dCageCodeIn = rtd.wCageCodeIn,
			@dAgentCodeIn = rtd.wAgentCodeIn, 
			@dLineGrp = a.wLineGrp,
			@dShareGrp = a.wShareGrp,
			@sChipCode = rt.wChipCode,
			@sCurrCode = rt.wCurrCode,
			@sPlayType = rt.wPlayType, 
			@sYearMth = rtd.wYear + rtd.wMonth,
			@sPeriodCodeIn = rtd.wPeriodCodeIn,
			@dShowType = rt.wShowType,
			@sUpdBy = rtd.wUpdBy,
			@sUpdDt = rtd.wUpdDt,
			@sFxRate = rtd.wFxRate,
			@dRowId = rtd.RowID,
			@dDate = rtd.wDate 
		FROM dbo.eRollTranDtl AS rtd
		LEFT OUTER JOIN dbo.mAgent AS a 
			ON rtd.wAgentCodeIn = a.wAgentCodeIn 
			AND a.wStatus = 'A' 
		INNER JOIN dbo.eRollTran  rt
			ON rt.wTranNo = rtd.wTranNo
		WHERE rtd.RowID = @dXmlRowId;

		/** marco move 2018/12/22 12:44 (** Move to run after commit) */
		/*
		EXEC [util].[spzRecalRollTranDailyAndMonthlyBal]
			@pFRollDateTime		= @dRollDateTime,
			@pCompNo			= @dCompNo,
			@pAgentCodeIn		= @dAgentCodeIn,
			@pRun				= 1
		*/
		IF @pErrCode <> 0 RAISERROR (@pErrMsg, 16, 1);

		--IF  EXISTS(Select 1 FROM  dbo.fnGetCompRollMode() WHERE wCompNo =  @dCompNo AND wCreateSettleSetWhenRoll='1') AND ISNULL(@sPlayType,'') != '' BEGIN
		--	IF NOT EXISTS (SELECT * FROM dbo.eSettleItemSet esis WHERE 
		--															esis.wAgentCodeIn = @dAgentCodeIn 
		--															AND ISNULL(esis.wPlayType,'') = ISNULL(@sPlayType,'') 
		--															AND esis.wChipCode = @sChipCode 																		
		--															AND esis.wCurrCode = @sCurrCode 
		--															AND esis.wCompNo = @dCompNo 
		--															AND esis.wType = 'I' 
		--															AND esis.wEffectYearMth <= @sYearMth 
		--															AND (wExpireYearMth='' or wExpireYearMth>= @sYearMth)
		--	) BEGIN
		--		EXEC spa.SetManilaSettleItemSet @dCompNo,@dAgentCodeIn,@sPeriodCodeIn,@sCurrCode,@sFxRate,@sChipCode,@sPlayType,@sYearMth,@sUpdBy,@sUpdDt
		--	END
		--END

		-- New Generate佣金設定方法(2017-07-20 nick) #1
		DECLARE @sRollTypeCount INT = 0, @sCurrSettleItemSetCount INT = 0, @sCurrLineGrpSettleItemSetCount INT = 0, @sCurrShareGrpSettleItemSetCount INT = 0, @sIsExternalLineGrp CHAR(1), @sIsExternalShareGrp CHAR(1);

		SELECT @sRollTypeCount = COUNT(DISTINCT mrt.wRollTypeCode) FROM dbo.mRollType mrt WHERE mrt.wCompNo = @dCompNo AND mrt.wStatus = 'A'
		SELECT @sIsExternalLineGrp = wIsExternalLineGrp FROM dbo.mCompanyLineGrp mclg WHERE mclg.wCompNo = @dCompNo AND mclg.wLineGrp = @dLineGrp AND mclg.wExpireYearMth = ''
		SELECT @sIsExternalShareGrp = wIsExternalLineGrp FROM dbo.mCompanyLineGrp mclg WHERE mclg.wCompNo = @dCompNo AND mclg.wLineGrp = @dShareGrp AND mclg.wExpireYearMth = ''

		DECLARE @CheckChipCode VARCHAR(10), @sLocationGrp varchar(15);
		SELECT @sLocationGrp = mc.wLocationGrp FROM dbo.mCompany mc WHERE mc.wCompNo = @dCompNo
		IF (@dShowType = 'BX') BEGIN
			SELECT @CheckChipCode = wChipCode FROM dbo.mRollCombo mrc WHERE mrc.wLocationGrp = @sLocationGrp AND mrc.wPlayType = @sPlayType AND mrc.wCurrCode = @sCurrCode AND mrc.wShowType = ''
		END

		IF (ISNULL(@sIsExternalLineGrp,'N') = 'N' AND ISNULL(@sIsExternalShareGrp,'N') = 'N')
		BEGIN
			SELECT @sCurrSettleItemSetCount = COUNT(*) FROM dbo.eSettleItemSet esis 
			WHERE 
				esis.wAgentCodeIn = @dAgentCodeIn 
				AND ISNULL(esis.wPlayType,'') = ISNULL(@sPlayType,'') 
				AND esis.wChipCode = @CheckChipCode
				AND esis.wCurrCode = @sCurrCode
				AND esis.wCompNo = @dCompNo
				AND esis.wCageCodeIn = @dCageCodeIn
				AND esis.wType = 'I' 
				AND esis.wEffectYearMth <= @sYearMth 
				AND (wExpireYearMth='' or wExpireYearMth>= @sYearMth)
		END
		ELSE
		BEGIN
			SELECT @sCurrLineGrpSettleItemSetCount = COUNT(*) FROM dbo.eSettleItemSet esis 
			WHERE 
				ISNULL(esis.wPlayType,'') = ISNULL(@sPlayType,'') 
				AND esis.wChipCode = @CheckChipCode
				AND esis.wCurrCode = @sCurrCode
				AND esis.wCompNo = @dCompNo
				AND esis.wCageCodeIn = @dCageCodeIn
				AND esis.wType = 'OD' 
				AND esis.wEffectYearMth <= @sYearMth 
				AND (wExpireYearMth='' or wExpireYearMth>= @sYearMth)
				AND esis.wLineGrp = @dLineGrp

			SELECT @sCurrShareGrpSettleItemSetCount = COUNT(*) FROM dbo.eSettleItemSet esis 
			WHERE 
				ISNULL(esis.wPlayType,'') = ISNULL(@sPlayType,'') 
				AND esis.wChipCode = @CheckChipCode
				AND esis.wCurrCode = @sCurrCode
				AND esis.wCompNo = @dCompNo
				AND esis.wCageCodeIn = @dCageCodeIn
				AND esis.wType = 'OD' 
				AND esis.wEffectYearMth <= @sYearMth 
				AND (wExpireYearMth='' or wExpireYearMth>= @sYearMth)
				AND esis.wLineGrp = @dShareGrp
		END

		IF ((ISNULL(@sIsExternalLineGrp,'N') = 'N' AND ISNULL(@sIsExternalShareGrp,'N') = 'N' AND @sRollTypeCount != @sCurrSettleItemSetCount) OR
			(@sRollTypeCount != @sCurrLineGrpSettleItemSetCount OR @sRollTypeCount != @sCurrShareGrpSettleItemSetCount))
		BEGIN

			declare @sSetSettleItemSetGenerateErrCode			INT = 0 ,
				@sSetSettleItemSetGenerateErrMsg			NVARCHAR(200) 

			EXEC spa.SetSettleItemSetGenerate 
				@pCompNo = @dCompNo,
				@pCageCodeIn = @dCageCodeIn,
				@pAgentCodeIn = @dAgentCodeIn,
				@pYearMth = @sYearMth,
				@pCurrCode = @sCurrCode,
				@pFxRate = @sFxRate,
				@pChipCode = @sChipCode,
				@pPlayType = @sPlayType,
				@pShowType = @dShowType,				
				@pUpdBy	= @sUpdBy,
				@pUpdDt = @sUpdDt,
				--@pAppRID = 0,
				@pErrCode = @sSetSettleItemSetGenerateErrCode OUTPUT,
				@pErrMsg = @sSetSettleItemSetGenerateErrMsg OUTPUT

			-- #2 Nick 2018-06-04, spa.SetSettleItemSetGenerate 搬入去eQueProcs
			DECLARE @sXML XML;
			SELECT @sXML=
				(SELECT 
						@dCompNo as pCompNo,
						@dCageCodeIn AS pCageCodeIn,
						@dAgentCodeIn AS pAgentCodeIn,
						@sYearMth AS pYearMth,
						@sCurrCode AS pCurrCode,
						@sFxRate AS pFxRate,
						@sChipCode AS pChipCode,
						@sPlayType AS pPlayType,
						@dShowType AS pShowType,
						@sUpdBy AS pUpdBy,
						@sUpdDt AS pUpdDt
				FOR XML RAW('Record'), ROOT('DataSet'))

			EXEC [spa].[SetQueProcs] 'SETSETTLEITEMSET', @sXML,@pErrCode OUTPUT, @pErrMsg OUTPUT
			IF @pErrCode <> 0 RAISERROR (@pErrMsg, 16, 1);
		END		

		-- Recal Day staging table
		--EXEC util.RecalAgentBalRollingDay @pAgentCodeIn = @dAgentCodeIn, -- varchar(14)
		--    @pFmDate = @dDate, -- date
		--    @pToDate = '', -- date
		--    @pCompNo = 0, -- int
		--    @pCageCodeIn = '', -- varchar(14)
		--    @pPreview = 'N', -- varchar(1)
		--    @pUpdate = 'Y' -- varchar(1)

	   EXEC spa.SetQueProcsRecalRollDay
		  @pAgentCodeIn = @dAgentCodeIn, -- varchar(14)
		  @pFmDate = @dDate,			-- date
		  @pToDate = NULL,			-- date
		  @pCompNo = 0,			-- int
		  @pCageCodeIn = ''; -- varchar(14)

		SELECT RowID = RowID FROM @sReturnRowID;
		COMMIT TRAN

		/** marco move 2018/12/22 12:44 (** Move to run after commit) */
		-----------------------------
		EXEC [util].[spzRecalRollTranDailyAndMonthlyBal]
			@pFRollDateTime		= @dRollDateTime,
			@pCompNo			= @dCompNo,
			@pAgentCodeIn		= @dAgentCodeIn,
			@pRun				= 1

		IF @pErrCode <> 0 RAISERROR (@pErrMsg, 16, 1);
		-----------------------------

		-----------------------------
		-- set sqlDependency Notice
		Declare @sRollTranRID_Notice bigint
		SET @sRollTranRID_Notice = ISNULL((SELECT TOP 1 RowID FROM @tbl), 0)
		EXEC [spa].[SetSqlDependencyNotice] 'eRollTran', @sRollTranRID_Notice, NULL;
		-----------------------------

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

GO
