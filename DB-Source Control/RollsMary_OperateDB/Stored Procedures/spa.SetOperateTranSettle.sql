SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetOperateTranSettle]
(
 /*
	版面：營運管理Dtl->結算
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
	   @sThisTableName      VARCHAR(50) = 'eOperateTranSettle',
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
	    #sOtsSet
	  FROM OPENXML(@sDocHandle,'DataSet/Record',1)
	  WITH(
	     RowID bigint,wOperateTranRID bigint,wCompNo int,wCurDateTime datetime2(7),
		 wDate date,wShift char(1),wOperateCompRID bigint,wOperateCompDtlRID bigint,
		 wAgentCodeIn varchar(14),wShare numeric(18,4),wCommRate numeric(18,4),wRatio numeric(18,4),
		 wCapitalCurrCode varchar(3),wCapitalCommission numeric(18, 4),wCapitalRealWinLoss_Org numeric(18, 4) ,
		 wCapitalRealWinLoss numeric(18, 4),wCustCurrCode varchar(3),wCustCommissio numeric(18, 4) ,
		 wCustRealWinLoss numeric(18, 4),wCommissionHKD numeric(18, 4),wRealWinLossHKD numeric(18, 4),
		 wRealWinLossDiffHKD numeric(18, 4),wCommissionDiffHKD numeric(18, 4),wExchangeDiffHKD numeric(18, 4),
		 wProfitRatio numeric(18, 4),wSettleDateTime datetime2(7),wType varchar(20),wUpdBy bigint,
		 wUpdDt datetime2(7), wSettleCurrCode varchar(3),wSettleCommission numeric(18, 4),wSettleRealWinLoss numeric(18, 4),
		 wSettleRealWinLossDiff numeric(18, 4),wSettleCommissionDiff numeric(18, 4),wSettleExchangeDiff numeric(18, 4)
		 )

	BEGIN TRY

	 IF @sBeginTranCount = 0 BEGIN
	     BEGIN TRAN 
	  END

     IF @pActionType = 'I' begin
	    INSERT INTO
		  [dbo].[eOperateTranSettle](wOperateTranRID,wCompNo,wCurDateTime,wDate,wShift,wOperateCompRID,wOperateCompDtlRID,
		                             wAgentCodeIn,wShare,wCommRate,wRatio,wCapitalCurrCode,wCapitalCommission,wCapitalRealWinLoss_Org,
									 wCapitalRealWinLoss, wCustCurrCode,wCustCommission,wCustRealWinLoss,wCommissionHKD,wRealWinLossHKD,
									 wRealWinLossDiffHKD,wCommissionDiffHKD,wExchangeDiffHKD,wProfitRatio,wSettleDateTime,wType,wUpdBy,
									 wUpdDt,wSettleCurrCode,wSettleCommission,wSettleRealWinLoss,wSettleRealWinLossDiff,wSettleCommissionDiff,
									 wSettleExchangeDiff)
		   SELECT 
		       wOperateTranRID,wCompNo,wCurDateTime,wDate,wShift,wOperateCompRID,wOperateCompDtlRID,
		        wAgentCodeIn,wShare,wCommRate,wRatio,wCapitalCurrCode,wCapitalCommission,wCapitalRealWinLoss_Org,
				wCapitalRealWinLoss, wCustCurrCode,wCustCommissio,wCustRealWinLoss,wCommissionHKD,wRealWinLossHKD,
				 wRealWinLossDiffHKD,wCommissionDiffHKD,wExchangeDiffHKD,wProfitRatio,wSettleDateTime,wType,wUpdBy,
				wUpdDt,wSettleCurrCode,wSettleCommission,wSettleRealWinLoss,wSettleRealWinLossDiff,wSettleCommissionDiff,
				wSettleExchangeDiff
		FROM
		  #sOtsSet
	  END
	  ELSE IF @pActionType = 'U' BEGIN

	   UPDATE
	     ct
		SET wOperateTranRID = tmp.wOperateTranRID,
		    wCompNo  = tmp.wCompNo,
			wCurDateTime = tmp.wCurDateTime,
			wDate =tmp.wDate,
			wShift = tmp.wShift,
			wOperateCompRID = tmp.wOperateCompRID,
			wOperateCompDtlRID = tmp.wOperateCompDtlRID,
			wAgentCodeIn = tmp.wAgentCodeIn,
			wShare = tmp.wShare,
			wCommRate = tmp.wCommRate,
			wRatio = tmp.wRatio,
			wCapitalCurrCode = tmp.wCapitalCurrCode,
			wCapitalCommission = tmp.wCapitalCommission,
			wCapitalRealWinLoss_Org = tmp.wCapitalRealWinLoss_Org,
			wCapitalRealWinLoss = tmp.wCapitalRealWinLoss,
			wCustCurrCode = tmp.wCustCurrCode,
			wCustCommissio = tmp.wCustCommissio,
			wCustRealWinLoss = tmp.wCustRealWinLoss,
			wCommissionHKD = tmp.wCommissionHKD,
			wRealWinLossHKD = tmp.wRealWinLossHKD,
			wRealWinLossDiffHKD = tmp.wRealWinLossDiffHKD,
			wCommissionDiffHKD = tmp.wCommissionDiffHKD,
			wExchangeDiffHKD =tmp.wExchangeDiffHKD,
			wProfitRatio = tmp.wProfitRatio,
			wSettleDateTime = tmp.wSettleDateTime,
			wType = tmp.wType,
			wUpdBy = tmp.wUpdBy,
			wUpdDt = tmp.wUpdDt,
			wSettleCurrCode = tmp.wSettleCurrCode,
			wSettleCommission = tmp.wSettleCommission,
			wSettleRealWinLoss = tmp.wSettleRealWinLoss,
			wSettleRealWinLossDiff = tmp.wSettleRealWinLossDiff,
			wSettleCommissionDiff = tmp.wSettleCommissionDiff,
			wSettleExchangeDiff =tmp.wSettleExchangeDiff

		FROM 
		   [dbo].[eOperateTranSettle] ct
		INNER JOIN 
		  #sOtsSet tmp ON ct.RowID = tmp.RowID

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

END







		     
		  

GO
