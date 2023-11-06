CREATE PROCEDURE [dbo].[sp2]
    @trip BIT
AS
BEGIN
	BEGIN TRY
    SET NOCOUNT ON;

    --BEGIN TRANSACTION;

	PRINT '----+++sp 2 Insert value 4----'
		Insert into TestTbl (wField1) values (null)

    PRINT @@TRANCOUNT;
	END TRY
	BEGIN CATCH
		--PRINT '----###sp2 exception rollback----'
  --      ROLLBACK TRANSACTION;
		PRINT '----###sp2 RAISERROR----'
         DECLARE @ErrorMessage NVARCHAR(4000);
		DECLARE @ErrorSeverity INT;
		DECLARE @ErrorState INT;

		SELECT 
			@ErrorMessage = ERROR_MESSAGE(),
			@ErrorSeverity = ERROR_SEVERITY(),
			@ErrorState = ERROR_STATE();

   
		 RAISERROR (@ErrorMessage, -- Message text.
               @ErrorSeverity, -- Severity.
               @ErrorState -- State.
               );
		PRINT '----###sp2 RAISERROR END----'
	END CATCH

  --  IF @trip = 1
  --  BEGIN
  --      IF @@TRANCOUNT > 0
		--BEGIN
		--	PRINT '----###sp2 rollback----'
  --          ROLLBACK TRANSACTION;
		--END
  --  END
  --  ELSE
  --  BEGIN   
  --      IF @@TRANCOUNT > 0
		--BEGIN
		--	PRINT '----###sp2 COMMIT----'
  --          COMMIT TRANSACTION;
		--END
  --  END

    --PRINT @@TRANCOUNT;
END