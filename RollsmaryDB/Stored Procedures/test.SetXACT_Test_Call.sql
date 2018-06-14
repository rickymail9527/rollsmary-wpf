SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- Batch submitted through debugger: SQLQuery53.sql|0|0|C:\Users\lego.ACS\AppData\Local\Temp\~vsD64C.sql

CREATE PROCEDURE [test].[SetXACT_Test_Call]

AS 
BEGIN
	-- exec [test].[SetXACT_Test_Call]
	SET XACT_ABORT ON;
	DECLARE @sBeginTranCount BIGINT
	SET @sBeginTranCount=@@trancount
	
	select @sBeginTranCount
	IF @sBeginTranCount = 0 
		BEGIN TRANSACTION;

	update z set wDtLstUsed=sysdatetime()
			from [dbo].[zToken] z where wRowID=1	
	select @@trancount
	BEGIN TRY 		
		declare @sRtnCode int
		declare @sCompNo int
		DECLARE cuTran CURSOR local static read_only		
			FOR 
				SELECT Top 2 wCompNo FROM mCompany
			OPEN cuTran
			FETCH NEXT FROM cuTran INTO @sCompNo
			WHILE (@@FETCH_STATUS = 0)
			BEGIN
				--begin try
					exec test.SetXACT_Test @sRtnCode
			--	end try
			--	begin catch
			--	end catch
				Select getdate()
				
				FETCH NEXT FROM cuTran INTO  @sCompNo
			END
			CLOSE cuTran
			DEALLOCATE cuTran	
			select @@trancount
			IF @sBeginTranCount = 0 AND @@trancount > 0
			begin
				select 'Level 1 commt'
				COMMIT TRANSACTION;
			end
	END TRY	
	BEGIN CATCH    
		print 'after call SP error'
			SELECT 
				 ERROR_NUMBER() AS ErrorNumber
				,ERROR_SEVERITY() AS ErrorSeverity
				,ERROR_STATE() AS ErrorState
				,ERROR_LINE () AS ErrorLine
				,ERROR_PROCEDURE() AS ErrorProcedure
				,ERROR_MESSAGE() AS ErrorMessage;
		IF @sBeginTranCount = 0 AND @@trancount > 0
				rollback TRANSACTION
		 
	END CATCH
	Select 'Normal'


END
GO
