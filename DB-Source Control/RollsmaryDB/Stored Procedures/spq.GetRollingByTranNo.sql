SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRollingByTranNo]
	/*
		版面:PitPad Get Rolling
	*/
	@pTranNo VARCHAR(14) = NULL
	
AS
	SET NOCOUNT ON;
	BEGIN

		SELECT ert.wRolling
		FROM dbo.eRollTran ert 
		WHERE ert.wTranNo = @pTranNo
	END

	
GO
