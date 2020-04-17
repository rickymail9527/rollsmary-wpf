SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	--exec [apiSet].[SUN_SetBindingSunAppTel] '1000010856','','',''
	/****Set Binding Sun App Tel****/
CREATE PROCEDURE [apiSet].[SUN_SetBindingSunAppTel]
(
    @pAgentCodeIn		varchar(14),	    	    
    @pXML				XML,
    @pErrCode			INT = 0 OUTPUT,
    @pErrMsg			NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	
	DECLARE @sDocHandle				INT,
			@sBeginTranCount		INT = 0,
			@sUsrSMSTelXml          XML,
			@sNow                   DATETIME2 = dbo.fnUTC8Now()

	SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	--	declare @result table(
	--	wAgentCodeIn		varchar(14)
	--)

	--select * from @result return

	BEGIN TRY

		--  Set_SetUsrSMSTel
		SELECT
			wRowNum = ROW_NUMBER() OVER(ORDER BY tel_code,tel), 
			*
		INTO
			#sDataSet_SunAppTel
		FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			tel_code VARCHAR(5), 
			tel VARCHAR(20)
		)

		SELECT 
		    RowID,
		    wAgentCodeIn,
		    wCustomerRid,
		    wType,
		    wUserLineGrp,
		    wDialCode,
		    wTel,
		    wSMSGrp,
		    wManageLvlAgentCodeIn,
		    wSeq,
		    wCountryCode,
		    (CASE WHEN wRowNum IS NULL THEN 'N' ELSE 'Y'END) AS wSunBinding,
			1000000000 AS wUpdBy,
		    @sNow AS wUpdDt,
		    'A' AS wStatus

		INTO #sTmpUsrSMSTel
		FROM dbo.eUsrSMSTel AS eust
		LEFT JOIN #sDataSet_SunAppTel AS sdssat ON sdssat.tel_code = eust.wDialCode AND sdssat.tel = eust.wTel
		WHERE eust.wSMSGrp = 'TEL_GRP_TEL' AND eust.wAgentCodeIn = @pAgentCodeIn AND eust.wStatus <> 'T'

		SET @sUsrSMSTelXml = 
		(SELECT stust.RowID, stust.wAgentCodeIn, stust.wCustomerRid, stust.wType, stust.wUserLineGrp, stust.wDialCode, stust.wTel, stust.wSMSGrp, stust.wManageLvlAgentCodeIn
		,stust.wSeq, stust.wCountryCode,stust.wSunBinding,stust.wUpdBy,stust.wUpdDt,stust.wStatus, 'U' AS RecordState FROM #sTmpUsrSMSTel AS stust
		FOR XML RAW('Record'), ROOT('DataSet'))
		
		--SELECT @sUsrSMSTelXml

		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
		
		EXEC [spa].[SetUsrSMSTel]
			    @pXML		    = @sUsrSMSTelXml,
			    @pMainCompNo	= 95,
			    @pNonceToken	= null, 
			    @pErrCode		= null,
			    @pErrMsg		= null,
				@pRtnTable		= 'N'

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

		PRINT @sErrorNum
		PRINT @sCatchErrorMessage

        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
            ROLLBACK;
		END
        
        -- Write Log
  		EXEC spa.WriteErrorLog 95, 95, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
    END CATCH
END
GO
