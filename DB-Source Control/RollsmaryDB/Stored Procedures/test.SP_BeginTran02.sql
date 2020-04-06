SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[SP_BeginTran02]	
    @pRtnCode				int =-1 output,
	@pErrMessage			nvarchar(2000) output
AS 
SET XACT_ABORT ON
SET NOCOUNT ON
SET TRANSACTION ISOLATION LEVEL Repeatable Read 
DECLARE @sBeginTranCount BIGINT
SET @sBeginTranCount=@@trancount	

BEGIN TRY
	CREATE TABLE #sTestTable (
    	wNumber int
    )

	set @pErrMessage = '(SP_BeginTran02 Start)'  
	SELECT 'SP_BeginTran02', @pErrMessage

	INSERT INTO #sTestTable
	        ( wNumber )
	VALUES  ( 'abc'  -- wNumber - int
	          )

	set @pErrMessage = '(SP_BeginTran02 Start-A)'  

	SELECT 'SP_BeginTran02', @pErrMessage

    if @sBeginTranCount = 0
        begin transaction
--        else
--            save transaction tranRolling;
	--WAITFOR DELAY '00:00:25'
		
	if (@sBeginTranCount = 0)
	    commit   

    RETURN 0
        
end try
begin CATCH
	SELECT 'SP_BeginTran02_error', @pErrMessage
	declare @error int, @message nvarchar(4000), @xstate int;
	select @error = ERROR_NUMBER(), @message = ERROR_MESSAGE(), @xstate = XACT_STATE();
        
		SET @message = @message +' '+ @pErrMessage;
		set @pErrMessage = @message;
	SELECT @sBeginTranCount
	SELECT 'SP_BeginTran02_error02', @pErrMessage
		IF @sBeginTranCount = 0 BEGIN
        	IF @xstate = 1 OR @xstate = -1 BEGIN
            	-- CREATED Tran but cannot commit			
				SELECT 1	
            	ROLLBACK;
            END
            ELSE BEGIN
            	-- NO tran at all
				SELECT 2
            	RAISERROR (@message, 11, 1);
            END
        END
        ELSE BEGIN
        	-- Using outer layer tran
--        	IF @@TRANCOUNT > @sBeginTranCount BEGIN
--        		ROLLBACK TRANSACTION tranRolling;
--          END
			SELECT 3
           	RAISERROR (@message, 11, 1);
        END
    
 --   declare 
 --   	@vLogInfo 			nvarchar(max),
 --   	@vApiRtnCode		INT,
 --       @vApiLogRtnErrMsg	NVARCHAR(MAX)
        
 --   SET @vLogInfo = CAST(@pVwRollTranDtlXML AS NVARCHAR(MAX));
 --   SET @vLogInfo = CONCAT(@vLogInfo, CHAR(10), CHAR(13), CAST(@sRollTranXML AS NVARCHAR(MAX)))
 --   SET @vLogInfo = CONCAT(@vLogInfo, CHAR(10), CHAR(13), CAST(@sRollTranDtlXML AS NVARCHAR(MAX)))
 --   SET @vLogInfo = CONCAT(@vLogInfo, CHAR(10), CHAR(13), '@sNewTran: ', @sNewTran);
    
 --   set @pRtnCode = ISNULL(@pRtnCode, -1);
	--exec spa.WriteErrorLog @pRowCompNo, @wCompNo, @vProc, @vLogInfo, @vApiRtnCode output, @vApiLogRtnErrMsg output

    RETURN -1

END CATCH
/*ENDREGION*/
GO
