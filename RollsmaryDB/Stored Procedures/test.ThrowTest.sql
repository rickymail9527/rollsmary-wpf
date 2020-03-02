SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
	exec test.ThrowTest
*/
  
  CREATE PROCEDURE [test].[ThrowTest]
  AS
    BEGIN TRY
        DECLARE @sErrorNum INT,
            @sCatchErrorMessage NVARCHAR(4000),
            @xstate int,
            @sProcedureName VARCHAR(100),
            @sRtnCodeLog INT,
            @sErrMessageLog NVARCHAR(4000),
			@sInteger INT;

		--SELECT @sInteger = 'a'
		select 'a', XACT_STATE();		
		SELECT @xstate = XACT_STATE(),
         @sErrorNum = ERROR_NUMBER(),
         @sCatchErrorMessage = ERROR_MESSAGE(),
         @sProcedureName = OBJECT_NAME(@@PROCID);
		SELECT 'a', @xstate, @sErrorNum, @sCatchErrorMessage, @sProcedureName;
		--RaisError('test', 10, 1)		
		THROW 50001, 'test', 2;		
    END TRY
    BEGIN CATCH
		CREATE TABLE #sTest (wState INT)
		select 'b', XACT_STATE()
		SELECT @xstate = XACT_STATE(),
         @sErrorNum = ERROR_NUMBER(),
         @sCatchErrorMessage = ERROR_MESSAGE(),
         @sProcedureName = OBJECT_NAME(@@PROCID);
		 
		 --INSERT INTO #sTest (wState)
		 --SELECT XACT_STATE()

		--SELECT  @xstate, @sErrorNum, @sCatchErrorMessage, @sProcedureName;

        --SET @xstate = XACT_STATE();
        --SET @sErrorNum = ERROR_NUMBER();
        --SET @sCatchErrorMessage = ERROR_MESSAGE();
        --SET @sProcedureName = OBJECT_NAME(@@PROCID);

        SET @xstate = XACT_STATE();
		--SELECT * FROM #sTest
        SELECT 'b', @xstate, @sErrorNum, @sCatchErrorMessage, @sProcedureName;
		--DROP Table #sTest
    END CATCH;
GO
