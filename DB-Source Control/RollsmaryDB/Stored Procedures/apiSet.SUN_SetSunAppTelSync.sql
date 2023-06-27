SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	--exec [apiSet].[SUN_SetBindingSunAppTel] '1000010856','','',''
	/****Set Binding Sun App Tel****/
CREATE PROCEDURE [apiSet].[SUN_SetSunAppTelSync]
(
    @pAgentCodeIn		varchar(14),	    	    
    @pXML				XML,
	@pTestMode          INT,
	@pNonceToken        VARCHAR(64),
    @pErrCode			INT = 0 OUTPUT,
    @pErrMsg			NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	
	DECLARE @sDocHandle				INT,
			@sBeginTranCount		INT = 0,
			@sUsrSMSTelXml          XML,
			@sNow                   DATETIME2 = dbo.fnUTC8Now(),
			@sType                  VARCHAR(50)

	SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	--	declare @result table(
	--	wAgentCodeIn		varchar(14)
	--)

	--select * from @result return

	CREATE TABLE #sTmpUsrSMSTel(
		   RowID    BIGINT,
		   wAgentCodeIn VARCHAR(14),
		   wCustomerRid BIGINT,
		   wType VARCHAR(50),
		   wUserLineGrp NVARCHAR(1),
		   wDialCode VARCHAR(5),
		   wTel VARCHAR(20),
		   wSMSGrp VARCHAR(50),
		   wManageLvlAgentCodeIn VARCHAR(14),
		   wSeq INT,
		   wCountryCode CHAR(3),
		   wSunBinding CHAR(1),
		   wUpdBy BIGINT,
		   wUpdDt DATETIME2(7),
		   wStatus CHAR(1),
		   wReferrerRid BIGINT,
		   RecordState VARCHAR(1)
	)


	SET @sType = (SELECT ma.wType FROM dbo.mAgent AS ma WHERE ma.wAgentCodeIn = @pAgentCodeIn);


	BEGIN TRY
	    IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN;
        END;

		--  Set_SetUsrSMSTel
		SELECT
			wRowNum = ROW_NUMBER() OVER(ORDER BY tel_code,tel), 
			*
		INTO
			#sDataSet_SunAppTel
		FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			tel_code    VARCHAR(5), 
			tel         VARCHAR(20),
			recordState VARCHAR(1)
		)

		;WITH cteUsrSMSTel AS(
		SELECT 
		    0 AS RowID,
		    @pAgentCodeIn AS wAgentCodeIn,
		    NULL AS wCustomerRid,
		    @sType AS wType,
		    '' AS wUserLineGrp,
		    sdssat.tel_code AS wDialCode,
		    sdssat.tel AS wTel,
		    'TEL_GRP_APP' AS wSMSGrp,
		    NULL AS wManageLvlAgentCodeIn,
		    0 AS wSeq,
		    mc.wCountryCode AS wCountryCode,
		    'N' AS wSunBinding,
			1000000000 AS wUpdBy,
		    @sNow AS wUpdDt,
		    'A' AS wStatus,
			eust.wReferrerRid,
			'I' AS RecordState
		FROM #sDataSet_SunAppTel AS sdssat
		LEFT JOIN dbo.eUsrSMSTel AS eust ON sdssat.tel_code = eust.wDialCode AND sdssat.tel = eust.wTel AND eust.wSMSGrp = 'TEL_GRP_APP'  AND eust.wStatus <> 'T'
		LEFT JOIN dbo.mCountry AS mc ON sdssat.tel_code = mc.wDialCode
		WHERE ISNULL(eust.RowID,0)=0
		AND sdssat.recordState = 'I'
		AND eust.wAgentCodeIn = @pAgentCodeIn
		UNION ALL
		SELECT 
		    eust.RowID,
		    eust.wAgentCodeIn,
		    eust.wCustomerRid,
		    eust.wType,
		    eust.wUserLineGrp,
		    eust.wDialCode,
		    eust.wTel,
		    eust.wSMSGrp,
		    eust.wManageLvlAgentCodeIn,
		    eust.wSeq,
		    eust.wCountryCode,
		    eust.wSunBinding,
			1000000000 AS wUpdBy,
		    @sNow AS wUpdDt,
		    'T' AS wStatus,
			eust.wReferrerRid,
			'D' AS RecordState
		FROM dbo.eUsrSMSTel AS eust
		LEFT JOIN #sDataSet_SunAppTel AS sdssat ON sdssat.tel_code = eust.wDialCode AND sdssat.tel = eust.wTel 
		WHERE eust.wSMSGrp IN('TEL_GRP_APP') AND eust.wStatus <> 'T'
		AND sdssat.recordState = 'D'
		)
		INSERT INTO #sTmpUsrSMSTel
		SELECT 
		cust.RowID,
		cust.wAgentCodeIn,
		cust.wCustomerRid,
		cust.wType,
		cust.wUserLineGrp,
		cust.wDialCode,
		cust.wTel,
		cust.wSMSGrp,
		cust.wManageLvlAgentCodeIn,
		cust.wSeq,
		cust.wCountryCode,
		cust.wSunBinding,
		cust.wUpdBy,
		cust.wUpdDt,
		cust.wStatus,
		cust.wReferrerRid,
		cust.RecordState
		FROM cteUsrSMSTel cust

		SET @sUsrSMSTelXml = 
		(SELECT stust.RowID, stust.wAgentCodeIn, stust.wCustomerRid, stust.wType, stust.wUserLineGrp, stust.wDialCode, stust.wTel, stust.wSMSGrp, stust.wManageLvlAgentCodeIn
		,stust.wSeq, stust.wCountryCode,stust.wSunBinding,stust.wUpdBy,stust.wUpdDt,stust.wStatus, stust.wReferrerRid, stust.RecordState AS RecordState FROM #sTmpUsrSMSTel AS stust
		FOR XML RAW('Record'), ROOT('DataSet'))

		EXEC [spa].[SetUsrSMSTel]
			    @pXML		    = @sUsrSMSTelXml,
			    @pMainCompNo	= 95,
			    @pNonceToken	= null, 
			    @pErrCode		= null,
			    @pErrMsg		= null,
				@pRtnTable		= 'N'

	 IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END;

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

	IF OBJECT_ID('tempdb..#sTmpUsrSMSTel') IS NOT NULL
        DROP TABLE #sTmpUsrSMSTel;

	IF OBJECT_ID('tempdb..#sDataSet_SunAppTel') IS NOT NULL
        DROP TABLE #sDataSet_SunAppTel;
END
GO
