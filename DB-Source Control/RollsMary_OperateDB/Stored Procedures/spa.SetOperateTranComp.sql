SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetOperateTranComp]
(
 /*
	版面：營運管理Dtl 
	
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
	   @sThisTableName      VARCHAR(50) = 'eOperateTranComp',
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
	    #sOtcSet
	  FROM OPENXML(@sDocHandle,'DataSet/Record',1)
	  WITH(RowID bigint,wOperateTranRID bigint,wOperateCompRID bigint,wRatio numeric(18,4),
	      wUpdBy bigint,wUpdDt datetime2(7),wCommRate numeric(18,4),wFromApp bit,
	      wAgentCodeInBid varchar(14),wLock char(1),wOperateTranDtlRID bigint,wSectionNo int
		 )

	BEGIN TRY

	 IF @sBeginTranCount = 0 BEGIN
	     BEGIN TRAN 
	  END
     IF @pActionType = 'I' begin
	 		   SELECT wOperateTranRID,wOperateCompRID,wRatio,wUpdBy,wUpdDt,wCommRate,
		            wFromApp,wAgentCodeInBid,wLock,wOperateTranDtlRID,wSectionNo
		       
		       
		FROM
		  #sOtcSet
	    INSERT INTO dbo.eOperateTranComp(wOperateTranRID,wOperateCompRID,wRatio,wUpdBy,wUpdDt,wCommRate,
		            wFromApp,wAgentCodeInBid,wLock,wOperateTranDtlRID,wSectionNo)
		  
		   SELECT wOperateTranRID,wOperateCompRID,wRatio,wUpdBy,wUpdDt,wCommRate,
		            wFromApp,wAgentCodeInBid,wLock,wOperateTranDtlRID,wSectionNo
		       
		       
		FROM
		  #sOtcSet
	  END
	  ELSE IF @pActionType = 'U' BEGIN

	   UPDATE
	     ct
		SET wOperateTranRID = tmp.wOperateTranRID,
		    wOperateCompRID  = tmp.wOperateCompRID,
			wRatio = tmp.wRatio,
			wUpdBy =tmp.wUpdBy,
			wUpdDt = tmp.wUpdDt,
			wCommRate = tmp.wCommRate,
			wFromApp = tmp.wFromApp,
			wAgentCodeInBid = tmp.wAgentCodeInBid,
			wLock = tmp.wLock,
			wOperateTranDtlRID = tmp.wOperateTranDtlRID,
			wSectionNo = tmp.wSectionNo
			
		FROM 
		   dbo.eOperateTranComp ct
		INNER JOIN 
		  #sOtcSet tmp ON ct.RowID = tmp.RowID

	END

	ELSE IF @pActionType = 'D'  BEGIN
	 
	  SET @pErrCode = 1;
	  RAISERROR('Delete operation is not allowed',16,1);
	END

	SELECT 
	  RowID = RowID
	FROM 
	 #sOtcSet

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
