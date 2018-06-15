CREATE PROCEDURE [dbo].[sp1]
    @trip BIT
AS
BEGIN
	BEGIN TRY
		PRINT '----Start----'
		SET NOCOUNT ON;

		BEGIN TRANSACTION;

		PRINT '----+++Insert value 2----'
		Insert into TestTbl (wField1) values (2)
		PRINT cast(@@TRANCOUNT as varchar(2)) + '(sp1)';

		--BEGIN TRY
			EXEC dbo.sp2 @trip = @trip;
		--END TRY
		--BEGIN CATCH
		--	PRINT ERROR_MESSAGE();
		--END CATCH

		PRINT cast(@@TRANCOUNT as varchar(2)) + '(sp1)';
		PRINT '----###sp1 rollback----'
		ROLLBACK
		IF @@TRANCOUNT > 0
		Begin
			PRINT 'Commit tran'
			COMMIT TRANSACTION;
		end
		PRINT '----+++Insert value 3----'
		Insert into TestTbl (wField1) values (3)
		PRINT cast(@@TRANCOUNT as varchar(2)) + '(sp1)';
		PRINT '----END----'
	END TRY
    BEGIN CATCH		
		PRINT ERROR_MESSAGE();
		IF @@TRANCOUNT > 0
		BEGIN
			PRINT '----###sp1 exception rollback----'
			ROLLBACK
		END
	END CATCH
END