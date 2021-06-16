SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [util].[SetPrcoessSMSDisable]
(
	@pAgentCode_Old AS NVARCHAR(MAX),
	@pIncludeAuth AS VARCHAR(1) = 'N',
	@pIncludeDownLine AS VARCHAR(1) = 'N',	--包括下線 : N (自己) / Y (自己+下線)
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS --*/
BEGIN
	SET NOCOUNT ON    
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

--DECLARE
--	@pAgentCode_Old AS NVARCHAR(MAX) = 'AA731, AA735, AA970',		--AgAuth
--	@pIncludeAuth AS VARCHAR(1) = 'Y',
--	@pIncludeDownLine AS VARCHAR(1) = 'Y',	--包括下線 : N (自己) / Y (自己+下線)
--	@pErrCode		INT = 0 ,
--	@pErrMsg		NVARCHAR(200) ;

DECLARE
	@sBeginTranCount		INT = 0,
	@pMainCompNo	INT = 10,
	@sUpdDt					DATETIME2 = dbo.fnUTC8Now()

	SET @pAgentCode_Old = ISNULL(@pAgentCode_Old,'')
	SET @pIncludeAuth = ISNULL(@pIncludeAuth,'N')
	SET @pIncludeDownLine = ISNULL(@pIncludeDownLine, 'N')
    
    DECLARE @sKeyList TABLE (
        RowId INT IDENTITY(1, 1) PRIMARY KEY,
        wAgentCodeIn VARCHAR(14),
        wAgentCode_Old NVARCHAR(20),
		wType VARCHAR(50)
    );

    DECLARE @sDtl TABLE (
        RowId INT IDENTITY(1, 1) PRIMARY KEY,
        wAgentCodeIn VARCHAR(14),
        wAgentCode_Old NVARCHAR(20),
		wType VARCHAR(50),
		wUpLvlAgentCodeIn VARCHAR(14)
    );


	----------------------------------------------------------------------------------------------------------------------------------------
	BEGIN TRY
	-- Try to make the transaction scope as small as possible to reduce locking
		IF @sBeginTranCount = 0 BEGIN
			BEGIN TRAN
		END


		; WITH CteA AS (
			SELECT ma.wAgentCodeIn, ma.wAgentCode_Old, ma.wType
			FROM dbo.mAgent AS ma
			INNER JOIN (SELECT item as wAgentCode_Old FROM dbo.fnSplit(@pAgentCode_Old,',')) as ex on ex.wAgentCode_Old = ma.wAgentCode_Old AND ma.wType = 'AGENT' AND ma.wStatus <> 'T' 
		)			
		INSERT INTO @sKeyList(wAgentCodeIn, wAgentCode_Old, wType)
		SELECT ma.wAgentCodeIn, ma.wAgentCode_Old, ma.wType
		FROM dbo.mAgentLevel AS mal INNER JOIN dbo.mAgent AS ma ON mal.wAgentCodeIn = ma.wAgentCodeIn
		INNER	 JOIN CteA AS a ON a.wAgentCodeIn = mal.wLvlAgentCodeIn
		WHERE (@pIncludeDownLine = 'Y' OR mal.wAgentCodeIn IN (SELECT a2.wAgentCodeIn FROM CteA AS a2))
		AND mal.wExpireYearMth = ''	

		--// AUTH
		INSERT INTO @sDtl (wAgentCodeIn, wAgentCode_Old, wType, wUpLvlAgentCodeIn)
		SELECT ma.wAgentCodeIn, ma.wAgentCode_Old, ma.wType, ma.wUpLvlAgentCodeIn
		FROM dbo.mAgent AS ma 
		WHERE ma.wStatus <> 'T'
        AND ((ma.wType = 'AGENT' AND ma.wAgentCodeIn IN (SELECT skl.wAgentCodeIn FROM @sKeyList AS skl))
            OR (@pIncludeAuth = 'Y' AND ma.wType = 'AUTH' AND ma.wUpLvlAgentCodeIn IN (SELECT skl2.wAgentCodeIn FROM @sKeyList AS skl2)) 
        )


		--------------------------------------------------------------------------------------------------------------------------------
		--// Debug
		--SELECT * FROM @sKeyList AS skl ORDER BY skl.wAgentCode_Old, skl.wType
		--SELECT sd.*, UpLvCode_Old=ma.wAgentCode_Old FROM @sDtl AS sd LEFT JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = sd.wUpLvlAgentCodeIn
		--ORDER BY ma.wAgentCode_Old, sd.wAgentCode_Old, sd.wType


		/*-----------------------------------------------------------------------------------------------------------------------------
			UPDATE : SMS_UO  , APP_UO
		--------------------------------------------------------------------------------------------------------------------------------*/

		--SELECT ct.* 
		UPDATE ct SET 
				ct.wStatus = 'T',
				ct.wUpdBy = 0,
				ct.wUpdDt = @sUpdDt
		FROM dbo.eUsrSMSGroupSet AS ct
		WHERE ct.wOutputType IN ('SMS_UO', 'APP_UO') AND ct.wSMSGrp <> 'SMS_GRP_TELEBET'
		AND ct.wStatus <> 'T'
		AND ct.wAgentCodeIn IN 
			(SELECT sd.wAgentCodeIn FROM @sDtl AS sd)

	
		/*-----------------------------------------------------------------------------------------------------------------------------
			UPDATE : CRMData , ExpData
		--------------------------------------------------------------------------------------------------------------------------------*/
		--// INSERT first, if Agent records do no exist in the table
		; WITH CteA AS (
			SELECT sd.wAgentCodeIn, m.wTemplateType
			FROM @sDtl AS sd
			CROSS APPLY RollsMary.dbo.mSMSLexL1 m
			WHERE m.wLang = 'zh-TW' AND m.wTemplateType LIKE 'SMS_CRM_%'
			--AND sd.wType='AGENT' AND sd.wAgentCode_Old IN ('AA731', 'AA735', 'AA970')		--AgAuth			
			AND NOT EXISTS 
				(SELECT 1 FROM RollsMary.dbo.mSMSLexL1 m2 LEFT JOIN CRM.dbo.mAgentSMSPreference s ON s.wSmsType = m2.wTemplateType 
				WHERE m2.wLang = 'zh-TW' AND m2.wTemplateType LIKE 'SMS_CRM_%' AND s.wAgentCodeIn = sd.wAgentCodeIn AND s.wSmsType=m.wTemplateType
			)
		)
        INSERT  INTO [CRM].[dbo].[mAgentSMSPreference]
        ( wAgentCodeIn ,
            wSmsType ,
            wIsIgnore ,
            wUpdDt ,
            wUpdBy
        )
        SELECT CteA.wAgentCodeIn,
			CteA.wTemplateType,
			'Y',
			@sUpdDt ,
			0
        FROM CteA
		ORDER BY wAgentCodeIn


		--SELECT *
		UPDATE s SET 
			s.wIsIgnore = 'Y',
			s.wUpdBy = 0,
			s.wUpdDt = @sUpdDt
		FROM CRM.dbo.mAgentSMSPreference s 
		WHERE s.wSmsType LIKE 'SMS_CRM_%'
		AND s.wIsIgnore <> 'Y'
		AND s.wAgentCodeIn IN 
			(SELECT sd.wAgentCodeIn FROM @sDtl AS sd)

		--------------------------------------------------------------------------------------------------------------------------------
		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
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

	    IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 999;
	    END

		SET @pErrMsg = CONCAT (@pErrMsg, CHAR(10), '(', @sErrorNum,') ', @sCatchErrorMessage);

		IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
			ROLLBACK;
		END

		-- Write Log
		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
END

GO
