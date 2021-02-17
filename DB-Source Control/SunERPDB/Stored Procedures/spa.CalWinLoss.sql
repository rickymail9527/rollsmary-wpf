SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spa].[CalWinLoss]
	@pPitTranRID	BIGINT,
	@pTableAmt		NUMERIC(18,4),
	@pIsRecal		CHAR(1) = 'N',
	@pCapitalAmt	NUMERIC(18,4),
	@pLeaveAmt		NUMERIC(18,4),
	@pPitDate		DATE = NULL,
	@pIsTotal		CHAR(1) = 'N'
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	/*
	DECLARE @sResult TABLE (
		WinLoss			NUMERIC(18,4)
	)
	--*/

	IF @pIsTotal = '' BEGIN
		SET @pIsTotal = 'N'
	END

    DECLARE @sCapitalSum NUMERIC(18, 4) = 0,
			@sTableAmtSum NUMERIC(18, 4) = 0,
			@sLeaveSum NUMERIC(18, 4) = 0 ;
  

	IF @pPitDate IS NOT NULL AND @pIsTotal = 'N'
	BEGIN
		SELECT TOP 1 @sTableAmtSum = ptr.TableAmt 
		FROM dbo.PitTranRoll ptr
		WHERE 
			ptr.PitTranRID = @pPitTranRID
			AND ptr.PitDate < @pPitDate
		ORDER BY 
			ptr.PitDate DESC, ptr.IsShiftSum DESC, ptr.CrtTimestamp DESC
	END
		
	SELECT @sCapitalSum = ISNULL(SUM(Amt), 0) 
	FROM dbo.PitTranCapital
	WHERE   
		RecType = 'CAPITAL' 
		AND IsAddCapital = 'Y' 
		AND PitTranRID = @pPitTranRID 
		AND (PitDate = @pPitDate OR @pIsTotal = 'Y')
		AND RecStatus = 'A'
	
	SET @sCapitalSum = ISNULL(@sCapitalSum, 0) + ISNULL(@sTableAmtSum, 0)
	--SELECT @sCapitalSum

	-- @IsRecal = Y, winloss = 離場 - 本金
	-- @IsRecal = N, winloss = @pTableAmt-本金
	IF @pIsRecal = 'Y'
	BEGIN
		
		IF (@pCapitalAmt <> 0)
		BEGIN
			SET @sCapitalSum = @sTableAmtSum + @pCapitalAmt
		END


		IF (@pLeaveAmt <> 0)
		BEGIN			
			SET @sLeaveSum = ISNULL(@pLeaveAmt, 0);
		END
		ELSE
		BEGIN
			SELECT @sLeaveSum = ISNULL(SUM(Amt), 0)
			FROM dbo.PitTranCapital
			WHERE RecType = 'LEAVE'
				  AND PitTranRID = @pPitTranRID  AND RecStatus = 'A';
		END;

		SELECT ISNULL(@sLeaveSum, 0) - ISNULL(@sCapitalSum, 0) AS WinLoss;
	END;
	ELSE
	BEGIN
		SELECT @pTableAmt - ISNULL(@sCapitalSum, 0) AS WinLoss;
	END;

END;









GO
