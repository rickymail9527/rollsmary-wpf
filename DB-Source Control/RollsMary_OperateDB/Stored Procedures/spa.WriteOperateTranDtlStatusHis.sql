SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[WriteOperateTranDtlStatusHis]
    (
	/*
	 版面: OperateTranDtlStatusHis

	*/
      @pOperateTranRID BIGINT ,      
	  @pOperateTranDtlRID BIGINT ,
	  @pSeqNo INT , 
	  @pCurDateTime DATETIME2 ,
	  @pStatusPlace VARCHAR(5) ,
	  @pStatusOperate  VARCHAR(5),
	  @pUpdBy		BIGINT,
	  @pUpdDt       DATETIME2,
	  @pEventType   VARCHAR(1)

    )
AS
    BEGIN
		
        SET NOCOUNT ON;
		DECLARE	 @sStatusPlace VARCHAR(5),
				 @sStatusOperate  VARCHAR(5);	
		BEGIN TRY
			SELECT TOP 1 @sStatusPlace = wStatusPlace, @sStatusOperate = wStatusOperate FROM  dbo.eOperateTranDtlStatusHis WHERE wOperateTranDtlRID = @pOperateTranDtlRID ORDER BY wCurDateTime DESC;
			IF (ISNULL(@sStatusPlace,'') <> ISNULL(@pStatusPlace,'')) OR (ISNULL(@sStatusOperate,'') <> ISNULL(@pStatusOperate,''))
			BEGIN	
				INSERT INTO dbo.eOperateTranDtlStatusHis(wOperateTranRID, wOperateTranDtlRID, wSeqNo,wCurDateTime,wStatusPlace, wStatusOperate,wUpdBy,wUpdDt)
				VALUES(@pOperateTranRID, @pOperateTranDtlRID, @pSeqNo, @pCurDateTime, @pStatusPlace, @pStatusOperate, @pUpdBy, @pUpdDt);
			END	

			
	    END TRY
	    BEGIN CATCH
			DECLARE 
	        	@sErrorNum INT, 
	            @sCatchErrorMessage NVARCHAR(4000), 
	            @xstate INT,
	            @sProcedureName VARCHAR(100),
	            @sRtnCodeLog INT,
	            @sErrMessageLog NVARCHAR(4000)
	        
			SELECT 
	        	@sErrorNum = ERROR_NUMBER(), 
	            @sCatchErrorMessage = ERROR_MESSAGE(), 
	            @xstate = XACT_STATE(), 
	            @sProcedureName = OBJECT_NAME(@@PROCID)
			
	    END CATCH
	

	END

GO
