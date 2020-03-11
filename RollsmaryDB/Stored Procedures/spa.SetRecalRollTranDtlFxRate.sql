SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

	/****159- eRollTranDtl ****/
CREATE PROCEDURE [spa].[SetRecalRollTranDtlFxRate]
    (
	  /*
		Update to HKD FxRate and HKDRolling in eRollTranDtl
	  */
      @pCurrCode VARCHAR(3),
      @pYearMth VARCHAR(6) ,
      @pFxRate NUMERIC(12, 6) ,
      @pRtnRowID BIGINT = 0 OUTPUT ,
      @pErrCode INT = 0 OUTPUT ,
      @pErrMsg NVARCHAR(200) OUTPUT
    )
AS
    BEGIN
        SET NOCOUNT ON;
        DECLARE @sThisTableName VARCHAR(50) = 'eRollTranDtl' , -- For RowID
            @sBeginTranCount INT = 0 ,
            @sRecCount INT = 0 ,
            @sRuningIndex INT = 1 ,
            @sRowID BIGINT = 0 ,
            @sDocHandle INT ,
            @dXmlRowId BIGINT ,
            @dAgentLineGrp AS NVARCHAR(10) ,
            @dAgentCodeIn AS VARCHAR(14) ,
            @dYearMth AS VARCHAR(6) ,
            @dCompNo AS INT;
	        
        DECLARE @sReturnRowID TABLE ( RowID BIGINT );
	        
        SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';
	    
        BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
	
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;
	        
	   
	    -- Comment field(s) not allow to update
	    -- For exmaple Here, wCashChip & wNNChip is not allowed to update
            UPDATE  ct
            SET     ct.wFxRate = @pFxRate ,
                    ct.wRollingHKD = ct.wRolling * @pFxRate
            FROM    [dbo].[eRollTranDtl] ct
            WHERE   ct.wYear + ct.wMonth = @pYearMth
                    AND ct.wCurrCode = @pCurrCode
                    AND 
						(SELECT COUNT(*)
							FROM    eSettleTran
							WHERE   wSettleLineGrp = '' AND wStatus != 'X' AND wYearMth = @pYearMth)=0 ;
	    
            IF @sBeginTranCount = 0
                AND @@trancount > 0
                BEGIN
                    COMMIT;
                END;
		
	
        END TRY
        BEGIN CATCH
            DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000);
	        
            SELECT  @sErrorNum = ERROR_NUMBER() ,
                    @sCatchErrorMessage = ERROR_MESSAGE() ,
                    @xstate = XACT_STATE() ,
                    @sProcedureName = OBJECT_NAME(@@PROCID);
			
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
            SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ',
                                  @sCatchErrorMessage);
			
            IF @sBeginTranCount = 0
                AND ( @xstate = 1
                      OR @xstate = -1
                    )
                BEGIN
			-- transaction created within this sp
                    ROLLBACK;
                END;
	        
	    -- Write Log
            EXEC spa.WriteErrorLog '', '', @sProcedureName, @pErrMsg,
                @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
        END CATCH;
	
    END;

GO
