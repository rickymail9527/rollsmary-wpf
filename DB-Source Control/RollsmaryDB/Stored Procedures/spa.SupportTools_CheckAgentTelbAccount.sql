SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spa].[SupportTools_CheckAgentTelbAccount]
	@pAgentCodeIn VARCHAR(14),
	@pEffYearMth VARCHAR(6) = '',
	@pPreview CHAR(1) = '',
	@pRtn INT OUTPUT,
	@pErrMessage NVARCHAR(2000) OUTPUT
	AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	Create table #sTmpAgentTelbAcc (
		wAgentCodeIn VARCHAR(14) NOT NULL,
		wTelbCName NVARCHAR(30), 
		wTelbCustomerID	NVARCHAR(30),
		wTelbCustomerNumID	NVARCHAR(30),
	);
	---------------------------------------------------------------------------------------
	DECLARE @sBase INT, @sAgentCodeIn varchar(14),
			@sSettleStartDateTime DATETIME2, @sSettleEndDateTime DATETIME2, @sSettleYear VARCHAR(4), @sSettleMth VARCHAR(2), @sSettleYearMth VARCHAR(6),
			@sRtn INT, @sErrMessage NVARCHAR(2000)

	Set @sBase = 10000;

	IF (@pAgentCodeIn != '') BEGIN
		SELECT @sAgentCodeIn=wAgentCodeIn 
		FROM dbo.mAgent ma WHERE wAgentCodeIn=@pAgentCodeIn AND ma.wStatus IN ('A', 'I')
	END
	
	SELECT @sSettleStartDateTime = msp.wStartDateTime, @sSettleEndDateTime = msp.wEndDateTime,
	@sSettleYear = msp.wYear, @sSettleMth = msp.wMonth  , @sSettleYearMth = msp.wYear + msp.wMonth
	FROM dbo.eCompShift ecs
	INNER JOIN dbo.mSettlePeriod msp 
	ON msp.wCompNo = ecs.wCompNo
	AND ecs.wDate BETWEEN msp.wStartDateTime AND msp.wEndDateTime
	WHERE ecs.wCompNo = 95 AND ecs.wComplete = 0

	SET @pEffYearMth = CASE WHEN ISNULL(@pEffYearMth,'') = '' THEN @sSettleYear + @sSettleMth ELSE @pEffYearMth END

	DECLARE @sYear VARCHAR(4)
	DECLARE @sMonth VARCHAR(2)

	SELECT @sYear = LEFT(@pEffYearMth ,4)
	SELECT @sMonth = RIGHT(@pEffYearMth, 2)

	DECLARE @sUseArch VARCHAR(1)
	SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pEffYearMth, '01'))

	---------------------------------------------------------------------------------------
	---- Checking
	SET @sAgentCodeIn = ISNULL(@sAgentCodeIn, '')
	IF (@sAgentCodeIn = '' OR　(SELECT count(*) FROM mAgent WHERE wAgentCodeIn=@sAgentCodeIn And wType='AGENT' And wStatus IN ('A', 'I')) != 1)  BEGIN		
		SET @pRtn = 1
		SET @pErrMessage = 'Agent Not Found by AgentCodeIn : ' + @sAgentCodeIn
		RAISERROR (@pErrMessage, 11, 1);
		GOTO spExit;
	END

	---------------------------------------------------------------------------------------
	INSERT INTO #sTmpAgentTelbAcc
	SELECT mc2.wAgentCodeIn, mc2.wCustCName, mc2.wTelbCustomerID, mc2.wTelbCustomerNumID
	FROM dbo.mCustomer mc2
	WHERE mc2.wIsTelbet = 'Y' AND mc2.wAgentCodeIn = @sAgentCodeIn

	------------------------------------------------	
	IF(@pPreview = 'Y')

	BEGIN
		BEGIN TRY
			SELECT * FROM #sTmpAgentTelbAcc
		END TRY
		BEGIN CATCH
			IF ISNULL(@pRtn, 0) = 0 BEGIN
				SET @pRtn = 3
			END
			SET @pErrMessage = ERROR_MESSAGE()
			
			SELECT @pRtn, @pErrMessage
		END CATCH
	END


spExit:
	IF OBJECT_ID('tempdb..#sTmpAgentTelbAcc') IS NOT NULL 
	DROP TABLE #sTmpAgentTelbAcc

END

GO
