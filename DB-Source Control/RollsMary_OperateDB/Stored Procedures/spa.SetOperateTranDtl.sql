SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetOperateTranDtl]
(
 /*
	版面：營運管理Dtl
	Remark：eOperateTranDtl的相關操作，暫時還沒用到
 */
 	    @pXML		    XML,
	    @pActionType	CHAR(1), -- I/U/D
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE 
	   @sThisTableName      VARCHAR(50) = 'eOperateTranDtl',
	   @sBeginTranCount     INT = 0,
	   @sRecCount           INT = 0,
	   @sRunningIndex       INT = 1,
	   @sRowID              BIGINT = 0,
	   @sDocHandle          INT

	DECLARE @sReturnRowID TABLE(
	  RowID      BIGINT
	  )

	  SET @sBeginTranCount = @@TRANCOUNT;
	  SELECT @pErrCode = 0,@pErrMsg = '';

	  EXEC sp_xml_preparedocument @sDocHandle OUTPUT,@pXML

	  SELECT 
	     wRowNum = ROW_NUMBER() OVER(ORDER BY RowID),
		 *
	  INTO
	    #sOtdSet
	  FROM OPENXML(@sDocHandle,'DataSet/Record',1)
	  WITH(
	     RowID bigint,wOperateTranRID bigint,wSeqNo int,wCompNo int,wCageCodeIn varchar(14),
		 wCurDateTime datetime2(7),wDate date,wShift char(1),wGunterID varchar(30),wPeriodCodeIn varchar(14),
		 wGameSite varchar(30),wGameSiteTax numeric(18,4),wAgentCodeIn varchar(14),wIntroducer varchar(14),
		 wRollTranNo varchar(14),wMutiplyPercentage numeric(18,4),wCommType varchar(5),wCommRate numeric(18,4),wCommDay int,
		 wTableName nvarchar(50),wPlayType varchar(10),wRemark nvarchar(1000),wStatusPlace varchar(5),
		 wStatusOperate varchar(5),wStatusSMS varchar(5),wCapital numeric(18,4),wCapitalTemp numeric(18,4),
		 wCapitalTempSMS numeric(18,4),wCapitalCurrCode varchar(3),wCapitalFxRate numeric(12,6),
		 wCapitalFxRateDiv numeric(12,6),wCustAmount numeric(18,4),wCustCurrCode varchar(3),
		 wCustFxRate numeric(12,6),wCustFxRateDiv numeric(12,6),wAmount numeric(18,4),
		 wCapitalToCompFxRate numeric(12,6),wCapitalToCompFxRateDiv numeric(12,6),
		 wCustToCompFxRate numeric(12,6),wCustToCompFxRateDiv numeric(12,6),wRolling numeric(18,4),
		 wWinLoss numeric(18,4),wSendAgentSMS char(1),wOpenBalance numeric(18,4),wStartBy bigint,
		 wEndBy bigint,wUpdBy bigint,wUpdDt datetime2(7),wOpenBalanceRemark nvarchar(500),
		 wGunterLogin varchar(30),wGunterPassword varchar(30),wExternalAgentCodeName nvarchar(100),
		 wFollowStaff nvarchar(100),wCapitalTempRemark nvarchar(100),wMainDailySeqNo int,
		 wOnTableCapitalAmt numeric(18,4),wCustBetRemark nvarchar(500),wCapitalTempSMSStr varchar(100),
		 wInDateTime datetime2(7),wOutDateTime datetime2(7),wAuthBy bigint,wSettleCurrCode varchar(3),
		 wLastSectionNo int,wLastSectionRolling NUMERIC(18,4),wLastSectionWinLoss NUMERIC(18,4),
		 wLastRolling NUMERIC(18,4), wLastWinLoss NUMERIC(18,4), wTotCapitalTempSMS NUMERIC(18,4),
		 wIntroduceRemark NVARCHAR(1000)
		 )

	BEGIN TRY

	 IF @sBeginTranCount = 0 BEGIN
	     BEGIN TRAN 
	  END

     IF @pActionType = 'I' begin
	    INSERT INTO
		  [dbo].[eOperateTranDtl](wOperateTranRID,wSeqNo,wCompNo,wCageCodeIn,wCurDateTime,wDate,wShift,wGunterID,wPeriodCodeIn,
		                          wGameSite,wGameSiteTax,wAgentCodeIn,wIntroducer,wRollTranNo,wMutiplyPercentage,wCommType,wCommRate,wCommDay,
								  wTableName,wPlayType,wRemark,wStatusPlace,wStatusOperate,wStatusSMS,wCapital,wCapitalTemp,wCapitalTempSMS,
								  wCapitalCurrCode,wCapitalFxRate,wCapitalFxRateDiv,wCustAmount,wCustCurrCode,wCustFxRate,wCustFxRateDiv,wAmount,
								  wCapitalToCompFxRate,wCapitalToCompFxRateDiv,wCustToCompFxRate,wCustToCompFxRateDiv,wRolling,wWinLoss,wSendAgentSMS,
								  wOpenBalance,wStartBy,wEndBy,wUpdBy,wUpdDt,wOpenBalanceRemark,wGunterLogin,wGunterPassword,wExternalAgentCodeName,
								  wFollowStaff,wCapitalTempRemark,wMainDailySeqNo,wOnTableCapitalAmt,wCustBetRemark,wCapitalTempSMSStr,wInDateTime,
								  wOutDateTime,wAuthBy,wSettleCurrCode,wLastSectionNo,wLastSectionRolling,wLastSectionWinLoss,wLastRolling,wLastWinLoss,
								  wTotCapitalTempSMS,wIntroduceRemark)
		   SELECT 
		       wOperateTranRID,wSeqNo,wCompNo,wCageCodeIn,wCurDateTime,wDate,wShift,wGunterID,wPeriodCodeIn,
		       wGameSite,wGameSiteTax,wAgentCodeIn,wIntroducer,wRollTranNo,wMutiplyPercentage,wCommType,wCommRate,wCommDay,
			   wTableName,wPlayType,wRemark,wStatusPlace,wStatusOperate,wStatusSMS,wCapital,wCapitalTemp,wCapitalTempSMS,
			   wCapitalCurrCode,wCapitalFxRate,wCapitalFxRateDiv,wCustAmount,wCustCurrCode,wCustFxRate,wCustFxRateDiv,wAmount,
			   wCapitalToCompFxRate,wCapitalToCompFxRateDiv,wCustToCompFxRate,wCustToCompFxRateDiv,wRolling,wWinLoss,wSendAgentSMS,
			   wOpenBalance,wStartBy,wEndBy,wUpdBy,wUpdDt,wOpenBalanceRemark,wGunterLogin,wGunterPassword,wExternalAgentCodeName,
			   wFollowStaff,wCapitalTempRemark,wMainDailySeqNo,wOnTableCapitalAmt,wCustBetRemark,wCapitalTempSMSStr,wInDateTime,
			   wOutDateTime,wAuthBy,wSettleCurrCode,wLastSectionNo,wLastSectionRolling,wLastSectionWinLoss,wLastRolling,wLastWinLoss,
			   wTotCapitalTempSMS,wIntroduceRemark
		FROM
		  #sOtdSet
	  END
	  ELSE IF @pActionType = 'U' BEGIN

	   UPDATE
	     ct
		SET wOperateTranRID = tmp.wOperateTranRID, wSeqNo = tmp.wSeqNo,wCompNo  = tmp.wCompNo,wCageCodeIn = tmp.wCageCodeIn,
			wCurDateTime = tmp.wCurDateTime,wDate =tmp.wDate,wShift = tmp.wShift,wGunterID = tmp.wGunterID,wPeriodCodeIn = tmp.wPeriodCodeIn,
			wGameSite = tmp.wGameSite,wGameSiteTax = tmp.wGameSiteTax,wAgentCodeIn = tmp.wAgentCodeIn,wIntroducer = tmp.wIntroducer,wRollTranNo = tmp.wRollTranNo,
			wMutiplyPercentage = tmp.wMutiplyPercentage,wCommType = tmp.wCommType,wCommDay = tmp.wCommDay,wCommRate = tmp.wCommRate,wTableName = tmp.wTableName,wPlayType = tmp.wPlayType,
			wRemark = tmp.wRemark,wStatusPlace = tmp.wStatusPlace,wStatusOperate = tmp.wStatusOperate,wStatusSMS = tmp.wStatusSMS,wCapital = tmp.wCapital,
			wCapitalTemp = tmp.wCapitalTemp,wCapitalTempSMS = tmp.wCapitalTempSMS,wCapitalCurrCode = tmp.wCapitalCurrCode,wCapitalFxRate = tmp.wCapitalFxRate,
			wCapitalFxRateDiv = tmp.wCapitalFxRateDiv,wCustAmount = tmp.wCustAmount,wCustCurrCode = tmp.wCustCurrCode,wCustFxRate = tmp.wCustFxRate,
			wCustFxRateDiv = tmp.wCustFxRateDiv,wAmount = tmp.wAmount,wCapitalToCompFxRate = tmp.wCapitalToCompFxRate,wCapitalToCompFxRateDiv = tmp.wCapitalToCompFxRateDiv,
			wCustToCompFxRate = tmp.wCustToCompFxRate,wCustToCompFxRateDiv = tmp.wCustToCompFxRateDiv,wRolling = tmp.wRolling,wWinLoss = tmp.wWinLoss,
			wSendAgentSMS = tmp.wSendAgentSMS,wOpenBalance = tmp.wOpenBalance,wStartBy = tmp.wStartBy,wEndBy = tmp.wEndBy,wUpdBy = tmp.wUpdBy,wUpdDt = tmp.wUpdDt,
			wOpenBalanceRemark = tmp.wOpenBalanceRemark,wGunterLogin = tmp.wGunterLogin,wGunterPassword = tmp.wGunterPassword,wExternalAgentCodeName = tmp.wExternalAgentCodeName,
			wFollowStaff = tmp.wFollowStaff,wCapitalTempRemark = tmp.wCapitalTempRemark,wMainDailySeqNo = tmp.wMainDailySeqNo,wOnTableCapitalAmt = tmp.wOnTableCapitalAmt,
			wCustBetRemark = tmp.wCustBetRemark,wCapitalTempSMSStr = tmp.wCapitalTempSMSStr,wInDateTime = tmp.wInDateTime,wOutDateTime = tmp.wOutDateTime,
			wAuthBy = tmp.wAuthBy,wSettleCurrCode = tmp.wSettleCurrCode,wLastSectionNo = tmp.wLastSectionNo,wLastSectionRolling = tmp.wLastSectionRolling,
			wLastSectionWinLoss =  tmp.wLastSectionWinLoss, wLastRolling = tmp.wLastRolling, wLastWinLoss = tmp.wLastWinLoss, wTotCapitalTempSMS = tmp.wTotCapitalTempSMS,
			wIntroduceRemark = tmp.wIntroduceRemark


		FROM 
		   [dbo].[eOperateTranDtl] ct
		INNER JOIN 
		  #sOtdSet tmp ON ct.RowID = tmp.RowID

	END

	ELSE IF @pActionType = 'D'  BEGIN
	 
	  SET @pErrCode = 1;
	  RAISERROR('Delete operation is not allowed',16,1);
	END

	SELECT 
	  RowID = RowID
	FROM 
	 #sOtsSet

	 IF @sBeginTranCount = 0 AND @@trancount > 0  BEGIN
	    COMMIT
	 END

   END TRY
   BEGIN CATCH 
     DECLARE
	  @sErrorNum INT,
	  @sCatchErrorMessage  NVARCHAR(4000),
	  @xstate    INT,
	  @sProcedureName  VARCHAR(100),
	  @sRtnCodeLog   INT,
	  @sErrMessageLog  NVARCHAR(4000)
	   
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
			
	        ROLLBACK;
		END
	        
	   
	  	EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
	
	EXEC sp_xml_removedocument @sDocHandle
    IF OBJECT_ID('tempdb..#sOtsSet') IS NOT NULL
		DROP TABLE #sOtsSet;
END







		     
		  

GO
