SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[Supreme_SetProcessAgentBindTel]
(						  
	@pBaseJson		NVARCHAR(MAX),
	@pAuthAgentCodeIn VARCHAR(14),
	@pDialCode VARCHAR(14),
	@pTel VARCHAR(14),
	@pAgentTelUpdateJson NVARCHAR(MAX),
	@pUpdBy BIGINT,
	@pResultJson	NVARCHAR(MAX) OUTPUT,
    @pErrCode		INT = 0 OUTPUT ,
    @pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON
    SET XACT_ABORT ON
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED

	SET @pAuthAgentCodeIn = ISNULL(@pAuthAgentCodeIn, '')
	SET @pDialCode= ISNULL(@pDialCode, '')
	SET @pTel = ISNULL(@pTel, '')

	DECLARE
        @sBeginTranCount int = 0,
        @sNow            datetime2 = [dbo].[fnUTC8Now](),
		@sJson			 nvarchar(max),
		@sUpdBy BIGINT,

        @sRowID BIGINT,
		@sIsReturnResult char(1),
        @sTestMode	     int = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
        @sNonceToken     varchar(64),
		@sAuthByLst      nvarchar(max),
		@sAuthByGUID     uniqueidentifier,
		@sCheckCode varchar (200)

    SET @sBeginTranCount = @@TRANCOUNT
    SELECT @pErrCode = 0 , @pErrMsg = ''


	CREATE TABLE #BaseJsonDataTable
	(
		TestMode       INT,
		NonceToken     VARCHAR(64),
		LastUpdDT      DATETIME2(7),
		IsReturnResult CHAR(1)
		--,AuthByLst      NVARCHAR(MAX)
		, AuthByGUID	   UNIQUEIDENTIFIER
	)

	CREATE TABLE #sResultTable_AgAddTel(
        RowID bigint	    
	)

	INSERT INTO #BaseJsonDataTable
	(
	    TestMode,
	    NonceToken,
	    LastUpdDT,
	    IsReturnResult,
	    AuthByGUID
	)
	SELECT 
		TestMode,
        NonceToken,
        LastUpdDT,
	    IsReturnResult,
	    AuthByGUID
	FROM 
		OPENJSON(@pBaseJson) 
	WITH (			 	  
        TestMode INT '$.TestMode',
        NonceToken VARCHAR(64) '$.NonceToken',
        LastUpdDT DATETIME2(7) '$.LastUpdDT',
        IsReturnResult CHAR(1) '$.IsReturnResult', 
		AuthByGUID UNIQUEIDENTIFIER '$.AuthByGUID'
	);

    BEGIN TRY
        IF @sBeginTranCount = 0 BEGIN
            BEGIN TRAN
        END

        IF EXISTS(SELECT 1 FROM #BaseJsonDataTable b) BEGIN
            SELECT TOP 1 @sIsReturnResult = ISNULL(b.IsReturnResult, 'N'), @sTestMode = ISNULL(b.TestMode, 0), @sNonceToken = ISNULL(b.NonceToken, ''), @sAuthByGUID = AuthByGUID FROM #BaseJsonDataTable b
        END


		SET @sRowID = 0

		/*------------------------------------------------------------------------------------------------------------------------------------------------
			Check if the Tel was already applied
		---------------------------------------------------------------------------------------------------------------------------------------------------*/		
		INSERT INTO #sResultTable_AgAddTel
		( RowID )
		SELECT  aga.RowID
		FROM dbo.AgentApplication AS aga
		INNER JOIN dbo.AccountInfoApplication as aia ON aia.RowID = aga.AppRID
		WHERE RecType = 'ACCTINFO_APP' 
			AND RecStatus IN ('W', 'P', 'A', 'F') 
			AND aga.AgentCodeIn = @pAuthAgentCodeIn


		/*------------------------------------------------------------------------------------------------------------------------------------------------
			If not applied before, then add Application
		---------------------------------------------------------------------------------------------------------------------------------------------------*/
		IF NOT EXISTS (SELECT 1 FROM #sResultTable_AgAddTel) BEGIN

			DECLARE
				@sAppliedReason NVARCHAR(50) 
				
				SET @sAppliedReason = CONCAT(N'APP電話：', '+', @pDialCode, '-', @pTel)
				--_appliedReason += "APP電話：" + _updTelLst + Environment.NewLine;


			--DECLARE @pErrCode INT,
			--        @pErrMsg NVARCHAR(200);
			EXEC spa.SetProcessAccountInfoApplication @pMainCompNo = 95,             -- int
			                                          @pMainCageCodeIn = '9500000001',        -- varchar(14)
			                                          @pAgentCodeIn = @pAuthAgentCodeIn,           -- varchar(14)
			                                          @pAlteredAgentCodeIn = @pAuthAgentCodeIn,    -- varchar(14)
			                                          @pAgentDataJson = N'',        -- nvarchar(max)
			                                          @pAgentExtDataJson = N'',     -- nvarchar(max)
			                                          @pAgentAuthAccessJson = N'',  -- nvarchar(max)
			                                          @pAllAlteredStr = N'',        -- nvarchar(max)
			                                          @pAllAlteredManageStr = N'',  -- nvarchar(max)
			                                          @pAppliedReason = @sAppliedReason,
			                                          @pDataChangedFieldJson = N'', -- nvarchar(max)
			                                          @pAgentTelUpdateJson = @pAgentTelUpdateJson,
			                                          @pUpdBy = @pUpdBy,                  -- bigint
			                                          @pAuthBy = 0,                 -- bigint
			                                          @pErrCode = @pErrCode OUTPUT, -- int
			                                          @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				/* Ref : C#
                _dc.SetProcessAccountInfoApplication(95, "9500000001", AlterAgentCodeIn, AlterAgentCodeIn, "", "", "", "", "", 
				_appliedReason, "", _agentTelList, _updBy, 0, ref _errCode, ref _errMsg);
				*/
			
		END

		------------------------------------------------------------------------------------------------------------------------------------------------

		SET @pResultJson = (SELECT RowID FROM #sResultTable_AgAddTel FOR JSON PATH)
        IF @sIsReturnResult = 'Y' BEGIN
            SELECT RowID FROM #sResultTable_AgAddTel
        END

        IF @sBeginTranCount = 0 AND @@TRANCOUNT > 0 BEGIN
            IF @sTestMode = 1 BEGIN
                ROLLBACK
            END
            ELSE BEGIN
                COMMIT
            END
        END

    END TRY
    BEGIN CATCH
        DECLARE
            @sErrorNum int,
            @sCatchErrorMessage nvarchar(4000),
            @xstate int,
            @sProcedureName varchar(100),
            @sRtnCodeLog int,
            @sErrMessageLog nvarchar(4000)

        SET @sErrorNum = ERROR_NUMBER()
        SET @sCatchErrorMessage = ERROR_MESSAGE()
        SET @xstate = XACT_STATE()
        SET @sProcedureName = OBJECT_NAME(@@PROCID)

        IF ISNULL(@pErrCode, 0) = 0 BEGIN
            SET @pErrCode = @sErrorNum
        END

        IF @pErrMsg = '' BEGIN
            SET @pErrMsg = @sCatchErrorMessage
        END

        IF @sBeginTranCount = 0 BEGIN
            IF @xstate <> 0 BEGIN
                ROLLBACK
            END

			--ErrorMsg Handling
			SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage)
			IF (@pErrCode > 50000 AND @sErrorNum <> 50000)SET @pErrCode = @sErrorNum
			EXEC [GM].util.SetErrMsg
					@pErrCode = @pErrCode,			-- int
					@pErrMsg = @pErrMsg OUTPUT		-- nvarchar(400)

            -- Write Log
            EXEC spa.WriteErrorLog  0, 0, 'DB', 'ERROR', @sProcedureName,  @pErrMsg,  @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
        END
        ELSE
            THROW

    END CATCH

    DROP TABLE IF EXISTS #sResultTable_AgAddTel
    DROP TABLE IF EXISTS #BaseJsonDataTable    
END
GO
