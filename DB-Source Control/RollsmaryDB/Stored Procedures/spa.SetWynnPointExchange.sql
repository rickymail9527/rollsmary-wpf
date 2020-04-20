SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetWynnPointExchange] (
	@pAgentCodeIn			VARCHAR(14),
	@pActionType			VARCHAR(30), -- SHARE_TO_NONSHARE, NONSHARE_TO_SHARE
	@pYearMth				VARCHAR(6),
	@pUpdBy					BIGINT,
	@pErrCode				INT = 0 OUTPUT,
	@pErrMsg				NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	-----------------------------------------------------------------------------------------
	DECLARE @sBeginTranCount INT = 0,
		@sYear varchar(4),
		@sMonth varchar(2)

	DECLARE @sWynnCompList AS TABLE (
		wCompNo int
	)

	INSERT INTO @sWynnCompList
	(
	    wCompNo
	)
	SELECT mc.wCompNo 
	FROM dbo.mCompany mc
	WHERE mc.wDrinkGrp = 1
	AND mc.wStatus = 'A'
	-----------------------------------------------------------------------------------------
	SET @sBeginTranCount = @@trancount;
	
	SELECT @pErrCode = 0,
		@pErrMsg = '';

	SET @sYear = left(@pYearMth ,4);
	SET @sMonth = substring(@pYearMth,5,2);		

	BEGIN TRY
	
		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN
		END

		IF (@pActionType = 'SHARE_TO_NONSHARE')
		BEGIN
			UPDATE ebt
			SET ebt.wPointType = 'WYNN_NONSHARE_POINT',
				ebt.wUpdBy = @pUpdBy
			--SELECT * 
			FROM dbo.eBFTran ebt
			INNER JOIN dbo.mSettlePeriod m
				ON m.wPeriodCodeIn = ebt.wPeriodCodeIn
			INNER JOIN dbo.mSettlePeriod m2
				ON m2.wPeriodCodeIn = ebt.wPeriodCodeIn_Process
			INNER JOIN @sWynnCompList swcl
				ON swcl.wCompNo = ebt.wCompNo
			WHERE ebt.wStatus = 'O'
				AND ebt.wItemGrp = 'DRINK'
				AND ebt.wActionType = ''
				AND ebt.wPointType = 'WYNN_POINT'
				AND ebt.wAgentCodeIn = @pAgentCodeIn
				AND (
						m.wYear < @sYear
						OR (
							m.wYear = @sYear
							AND m.wMonth <= @sMonth
							)
						)
					AND (
						m2.wYear < @sYear
						OR (
							m2.wYear = @sYear
							AND m2.wMonth <= @sMonth
							)
						)
				AND ebt.wExpirePeriod >= @pYearMth

		END
		ELSE IF (@pActionType = 'NONSHARE_TO_SHARE')
		BEGIN
			---- Update Account Type snapshot for Mthend process
			--IF (SELECT COUNT(1) FROM SUNERP.dbo.AgentAccTypeSnapshot aats WHERE aats.AgentCodeIn = @pAgentCodeIn AND YearMth = @pYearMth) = 0
			--BEGIN
			--	INSERT INTO  SUNERP.dbo.AgentAccTypeSnapshot
			--	(
			--		AgentCodeIn,
			--		YearMth,
			--		AccountType,
			--		UpdDT
			--	)
			--	VALUES
			--	(   @pAgentCodeIn,           -- AgentCodeIn - varchar(14)
			--		@pYearMth,           -- YearMth - varchar(6)
			--		'G01',           -- AccountType - varchar(5)
			--		SYSDATETIME() -- UpdDT - datetime2(7)
			--		)
			--END
			--ELSE
			--BEGIN
			--	UPDATE aats
			--	SET aats.AccountType = 'G01'
			--	--SELECT * 
			--	FROM SUNERP.dbo.AgentAccTypeSnapshot aats
			--	WHERE aats.AgentCodeIn = @pAgentCodeIn
			--		AND YearMth = @pYearMth
			--END

			UPDATE ebt
			SET ebt.wPointType = 'WYNN_POINT',
				ebt.wUpdBy = @pUpdBy
			--SELECT * 
			FROM dbo.eBFTran ebt
			INNER JOIN dbo.mSettlePeriod m
				ON m.wPeriodCodeIn = ebt.wPeriodCodeIn
			INNER JOIN dbo.mSettlePeriod m2
				ON m2.wPeriodCodeIn = ebt.wPeriodCodeIn_Process
			INNER JOIN @sWynnCompList swcl
				ON swcl.wCompNo = ebt.wCompNo
			WHERE ebt.wStatus = 'O'
				AND ebt.wItemGrp = 'DRINK'
				AND ebt.wActionType = ''
				AND ebt.wPointType = 'WYNN_NONSHARE_POINT'
				AND ebt.wAgentCodeIn = @pAgentCodeIn
				AND (
						m.wYear < @sYear
						OR (
							m.wYear = @sYear
							AND m.wMonth <= @sMonth
							)
						)
					AND (
						m2.wYear < @sYear
						OR (
							m2.wYear = @sYear
							AND m2.wMonth <= @sMonth
							)
						)
				AND ebt.wExpirePeriod >= @pYearMth
		END

		IF @sBeginTranCount = 0
			AND @@trancount > 0
		BEGIN
			COMMIT
		END
	END TRY
	BEGIN CATCH
		DECLARE @sErrorNum INT,
			@sCatchErrorMessage NVARCHAR(4000),
			@xstate INT,
			@sProcedureName VARCHAR(100),
			@sRtnCodeLog INT,
			@sErrMessageLog NVARCHAR(4000)

		SELECT @sErrorNum = ERROR_NUMBER(),
			@sCatchErrorMessage = ERROR_MESSAGE(),
			@xstate = XACT_STATE(),
			@sProcedureName = OBJECT_NAME(@@PROCID)

		IF ISNULL(@pErrCode, 0) = 0
		BEGIN
			SET @pErrCode = 999;
		END

		SET @pErrMsg = CONCAT (
				@pErrMsg,
				CHAR(10),
				'(',
				@sErrorNum,
				') ',
				@sCatchErrorMessage
				);

		IF @sBeginTranCount = 0
			AND (
				@xstate = 1
				OR @xstate = - 1
				)
		BEGIN
			-- transaction created within this sp
			ROLLBACK;
		END

		-- Write Log
		EXEC spa.WriteErrorLog 10,
			10,
			@sProcedureName,
			@pErrMsg,
			@sRtnCodeLog OUTPUT,
			@sErrMessageLog OUTPUT
	END CATCH
END

GO
