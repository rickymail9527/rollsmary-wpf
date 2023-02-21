SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetFinanceAppsAppointmentCode]

/*
	exec [spq].[GetFinanceAppsAppointmentCode] ''
	exec [spq].[GetFinanceAppsAppointmentCode] 'QR'
*/

	@pAppointmentCode			NVARCHAR(6) = ''

AS
BEGIN
	SET NOCOUNT ON;

	DECLARE	@alphabet				NVARCHAR(26) = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ',
			@number					VARCHAR(10) = '0123456789',
			@alpha					NVARCHAR(26) = 'QWERTYUIOPASDFGHJKLZXCVBNM',
			@repeatedNumCount		INT = 1,
			@sTempID				INT,
			@sAppointmentCode		NVARCHAR(8);

	SET @sTempID = (SELECT CAST(ROUND(RAND(),0) AS BIT));


	IF (@pAppointmentCode = 'QR')
	BEGIN 
		WHILE (@repeatedNumCount >= 1)
		BEGIN
			SET @sAppointmentCode = (
					SELECT  
						CHAR(cast((90 - 65) * RAND() + 65 as integer)) +
						CHAR(cast((90 - 65) * RAND() + 65 as integer)) +
						SUBSTRING(@number, CONVERT(INT, (ROUND((RAND() * (10 - 1)), 0) + 1)), 1) +
						SUBSTRING(@number, CONVERT(INT, (ROUND((RAND() * (10 - 1)), 0) + 1)), 1) +
						SUBSTRING(@number, CONVERT(INT, (ROUND((RAND() * (10 - 1)), 0) + 1)), 1) +
						SUBSTRING(@number, CONVERT(INT, (ROUND((RAND() * (10 - 1)), 0) + 1)), 1) +
						SUBSTRING(@number, CONVERT(INT, (ROUND((RAND() * (10 - 1)), 0) + 1)), 1) +
						SUBSTRING(@number, CONVERT(INT, (ROUND((RAND() * (10 - 1)), 0) + 1)), 1)  

			)

			SET @repeatedNumCount = (SELECT COUNT(falpr.QRCodeID) 
									FROM SUNERP.dbo.FinanceAppsPitRequest falpr 
									WHERE falpr.QRCodeID = @sAppointmentCode)
		
		END
	END
	ELSE
	BEGIN 
		WHILE (@repeatedNumCount >= 1)
		BEGIN
			SET @sAppointmentCode = (
				CASE 
					WHEN @sTempID = 0
					THEN 	
					(
						SELECT  
						SUBSTRING(@alphabet, CONVERT(INT, (ROUND((RAND() * (26 - 1)), 0) + 1)), 1) +
						SUBSTRING(@number, CONVERT(INT, (ROUND((RAND() * (10 - 1)), 0) + 1)), 1)   +
						char(cast((90 - 65) * RAND() + 65 as integer)) +
						cast(cast((10)*rand() as INTEGER) AS NVARCHAR) +
						SUBSTRING(@alphabet, CONVERT(INT, (ROUND((RAND() * (26 - 1)), 0) + 1)), 1) +
						SUBSTRING(@number, CONVERT(INT, (ROUND((RAND() * (10 - 1)), 0) + 1)), 1)  
					)
					ELSE 
					(
						SELECT  
						SUBSTRING(@alpha, CONVERT(INT, (ROUND((RAND() * (26 - 1)), 0) + 1)), 1) +
						SUBSTRING(@number, CONVERT(INT, (ROUND((RAND() * (10 - 1)), 0) + 1)), 1)   +
						char(cast((90 - 65) * RAND() + 65 as integer)) +
						cast(cast((10)*rand() as INTEGER) AS NVARCHAR) +
						SUBSTRING(@alpha, CONVERT(INT, (ROUND((RAND() * (26 - 1)), 0) + 1)), 1) +
						SUBSTRING(@number, CONVERT(INT, (ROUND((RAND() * (10 - 1)), 0) + 1)), 1)
					) 
				end

			)
				
			SET @repeatedNumCount = (
				(SELECT COUNT(falpr.AppointmentCode) 
					FROM SUNERP.dbo.FinanceAppsPitRequest falpr 
					WHERE falpr.AppointmentCode = @sAppointmentCode AND falpr.RecStatus <> 'T') +
				(SELECT COUNT(ptr.AppointmentCode) 
					FROM SUNERP.dbo.PitTranRequest_Api ptr 
					WHERE ptr.AppointmentCode = @sAppointmentCode AND ptr.RecStatus <> 'T')
			)

		END
	END

	SELECT @sAppointmentCode AS AppointmentCode

END
GO
