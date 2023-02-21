SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiSet].[OP_SetExt_EOperateTranInsertUpdate](
	/*
		版面:營運管理保存
		Remark:RollsMary_Operate中的mLookUp不用了，用回RollMary的mLookUp

		DECLARE @pGameSiteCode INT,@pErrCode INT = 0,@pErrMsg NVARCHAR(200)
		EXEC [apiSet].[OP_SetExt_EOperateTranInsertUpdate] N'拉斯维加斯',0,'',268,@pGameSiteCode OUTPUT,@pErrCode OUTPUT,@pErrMsg OUTPUT
	*/
	@pOperateSite AS NVARCHAR(50),
	@pOperateSiteTax AS NUMERIC(18, 4),
	@pUserLineGrp AS VARCHAR(5),
	@pGameSite AS VARCHAR(30),
	@pGameSiteCode AS INT OUTPUT,
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
    SET NOCOUNT ON;
	BEGIN TRY
		DECLARE @sBeginTranCount INT = 0,
				@sGameSiteExists INT = 0,
				@sGameSiteActive VARCHAR(1) = 'Y',
				@sGameSiteSeqNo	INT,
				@sGameSiteTaxExists	INT = 0,
				@sCurrentDateTime DATETIME2

		SET @pUserLineGrp = ISNULL(@pUserLineGrp, '');
		SET @sCurrentDateTime = dbo.fnUTC8Now();

		SET @sBeginTranCount = @@trancount;
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		IF ISNULL(@pOperateSite, '') != ''
		BEGIN
		    SELECT @sGameSiteExists = COUNT(*)
				,@sGameSiteActive = MAX(wActive)
			FROM dbo.mLookUp
			WHERE wType = 'OPERATESITE'
				AND wTitle = @pOperateSite
				AND wUserLineGrp = @pUserLineGrp;

			IF ISNULL(@sGameSiteExists, 0) = 0
			BEGIN
			    SELECT 
					@pGameSiteCode = RIGHT('00000'+ CONVERT(VARCHAR(5), MAX(CAST(wCode AS INT))+1), 5), 
					@sGameSiteSeqNo = MAX(wSeqNo) + 1 
                FROM dbo.mLookUp 
				WHERE wType = 'OPERATESITE' AND 
				      wUserLineGrp = @pUserLineGrp

        		INSERT INTO dbo.mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp)
	            VALUES ('OPERATESITE', @pGameSiteCode, @sGameSiteSeqNo, @pOperateSite, N'營運地點', 'Y', 0, @sCurrentDateTime, @pUserLineGrp)
				PRINT CONCAT('New GameSiteCode:', @pGameSiteCode);

			 --   UPDATE #sOperateTranDtl
				--SET wGameSite = @sGameSiteCode;
			END
			ELSE
			BEGIN
			    IF(@sGameSiteActive != 'Y')
				BEGIN
					UPDATE dbo.mLookUp
					SET wActive = 'Y'
					WHERE wType = 'OPERATESITE' AND
						  wTitle = @pOperateSite AND
						  wUserLineGrp = @pUserLineGrp
				END

			    SELECT @pGameSiteCode = wCode
				FROM dbo.mLookUp
				WHERE wType = 'OPERATESITE'
					AND wTitle = @pOperateSite
					AND wUserLineGrp = @pUserLineGrp;

				--UPDATE #sOperateTranDtl
				--SET wGameSite = @sGameSiteCode;
			END
		END
		ELSE
		BEGIN
			SELECT @pOperateSite = wTitle
					,@pGameSiteCode = wCode
				FROM dbo.mLookUp AS lu
				WHERE lu.wType = 'OPERATESITE'
					AND lu.wCode = @pGameSite
					AND lu.wUserLineGrp = @pUserLineGrp;
		END

		SELECT @sGameSiteTAXExists = COUNT(*) FROM mLookUp WHERE wType = 'OPERATESITETAX' AND wCode = @pGameSiteCode AND wUserLineGrp = @pUserLineGrp
        IF @sGameSiteTAXExists = 0 BEGIN
        	INSERT INTO dbo.mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp)
            VALUES ('OPERATESITETAX', @pGameSiteCode, ISNULL(@sGameSiteSeqNo, 1), @pOperateSiteTax, N'營運地點稅率', 'Y', 0, @sCurrentDateTime, @pUserLineGrp)
        END
        ELSE BEGIN
        	UPDATE dbo.mLookUp
			SET wTitle = @pOperateSiteTax
			WHERE wType = 'OPERATESITETAX' AND
				  wCode = @pGameSiteCode AND
				  wUserLineGrp = @pUserLineGrp
        END

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
	    END

	END TRY
	BEGIN CATCH
		DECLARE 
	        @sErrorNum INT, 
	        @sCatchErrorMessage NVARCHAR(4000), 
	        @xstate INT,
	        @sProcedureName VARCHAR(100),
	        @sRtnCodeLog INT,
	        @sErrMessageLog NVARCHAR(4000)
	        
		SELECT 
	        @sErrorNum = ERROR_NUMBER(), 
	        @sCatchErrorMessage = ERROR_MESSAGE(), 
	        @xstate = XACT_STATE(), 
	        @sProcedureName = OBJECT_NAME(@@PROCID)
			
	    IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 999;
	    END
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END
	        
	    -- Write Log
	  	EXEC spa.WriteErrorLog 0, 0, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
END
GO
