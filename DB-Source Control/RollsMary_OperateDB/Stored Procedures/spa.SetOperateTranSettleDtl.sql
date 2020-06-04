SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetOperateTranSettleDtl]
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
	   @sThisTableName      VARCHAR(50) = 'eOperateTranSettleDtl',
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
	    #sDataSet
	  FROM OPENXML(@sDocHandle,'DataSet/Record',1)
	  WITH(
	     RowID bigint,wOperateTranSettleRID bigint,wOperateTranRID bigint,wOperateTranDtlRID bigint,
		 wCurDateTime datetime2(7),wSectionNo int,wOperateCompRID bigint,wCommRate numeric(18,4),
		 wRatio numeric(18,4),wMutiplyPercentage numeric(18,4),wRolling numeric(18,4),wWinLoss numeric(18,4),
		 wCapital numeric(18,4),wCapitalTemp numeric(18,4),wCapitalTempSMS numeric(18,4),wCapitalTempSMSStr varchar(100),
		 wCapitalCommission numeric(18,4),wCommissionHKD numeric(18,4),wRealWinLossHKD numeric(18,4),
		 wUpdBy bigint,wUpdDt datetime2(7),wSettleDateTime datetime2(7), wRemark nvarchar(1000),
		 wCommissionDiffHKD numeric(18,4),wRealWinLossDiffHKD numeric(18,4),wExchangeDiffHKD numeric(18,4)
		 )

	BEGIN TRY

	 IF @sBeginTranCount = 0 BEGIN
	     BEGIN TRAN 
	  END

     IF @pActionType = 'I' begin
	    INSERT INTO
		  [dbo].[eOperateTranSettleDtl](wOperateTranSettleRID,wOperateTranRID,wOperateTranDtlRID,wCurDateTime,
		                                wSectionNo,wOperateCompRID,wCommRate,wRatio,wMutiplyPercentage,wRolling,
										wWinLoss,wCapital,wCapitalTemp,wCapitalTempSMS,wCapitalTempSMSStr,
										wCapitalCommission,wCommissionHKD,wRealWinLossHKD,wUpdBy,wUpdDt,wSettleDateTime,wRemark,
										wCommissionDiffHKD,wRealWinLossDiffHKD,wExchangeDiffHKD)
		   SELECT 
		       wOperateTranSettleRID,wOperateTranRID,wOperateTranDtlRID,wCurDateTime,
		        wSectionNo,wOperateCompRID,wCommRate,wRatio,wMutiplyPercentage,wRolling,
				wWinLoss,wCapital,wCapitalTemp,wCapitalTempSMS,wCapitalTempSMSStr,
				wCapitalCommission,wCommissionHKD,wRealWinLossHKD,wUpdBy,wUpdDt,wSettleDateTime,wRemark,
				wCommissionDiffHKD,wRealWinLossDiffHKD,wExchangeDiffHKD
		FROM
		  #sDataSet
	  END
	  ELSE IF @pActionType = 'U' BEGIN

	   UPDATE
	     ct
		SET wOperateTranSettleRID = tmp.wOperateTranSettleRID,
		    wOperateTranRID  = tmp.wOperateTranRID,
			wOperateTranDtlRID = tmp.wOperateTranDtlRID,
			wCurDateTime =tmp.wCurDateTime,
			wSectionNo = tmp.wSectionNo,
			wOperateCompRID = tmp.wOperateCompRID,
			wCommRate = tmp.wCommRate,
			wRatio = tmp.wRatio,
			wMutiplyPercentage = tmp.wMutiplyPercentage,
			wRolling = tmp.wRolling,
			wWinLoss = tmp.wWinLoss,
			wCapital = tmp.wCapital,
			wCapitalTemp = tmp.wCapitalTemp,
			wCapitalTempSMS = tmp.wCapitalTempSMS,
			wCapitalTempSMSStr = tmp.wCapitalTempSMSStr,
			wCapitalCommission = tmp.wCapitalCommission,
			wCommissionHKD = tmp.wCommissionHKD,
			wRealWinLossHKD = tmp.wRealWinLossHKD,
			wUpdBy = tmp.wUpdBy,
			wUpdDt = tmp.wUpdDt,
			wSettleDateTime = tmp.wSettleDateTime,
			wRemark = tmp.wRemark,
			wCommissionDiffHKD = tmp.wCommissionDiffHKD,
			wRealWinLossDiffHKD = tmp.wRealWinLossDiffHKD,
			wExchangeDiffHKD = tmp.wExchangeDiffHKD
		FROM 
		   [dbo].[eOperateTranSettleDtl] ct
		INNER JOIN 
		  #sDataSet tmp ON ct.RowID = tmp.RowID

	END

	ELSE IF @pActionType = 'D'  BEGIN
	 
	  SET @pErrCode = 1;
	  RAISERROR('Delete operation is not allowed',16,1);
	END

	SELECT 
	  RowID = RowID
	FROM 
	 #sDataSet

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
