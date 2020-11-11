SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiSet].[Finance_SetAgentTel]
(
/*
    版面: 15.2, BO 新增或修改戶口電話綁定手機

	/*
		DECLARE @pErrCode INT = 0 ,
				@pErrMsg NVARCHAR(200);
		EXEC [apiSet].[Finance_SetAgentTel]
		N'{
					"TestMode": "0",
					"NonceToken": "",
					"LastUpdDT": "2019-06-21 11:33:23.46"
				}',
		N'{
			"AgentCodeIn":30000000010020,
			"Seq":1,
			"CountryCode":"MAC",
			"DialCode":"853",
			"Tel":"11112222",
			"SunBinding":"N"'
			,@pErrCode OUTPUT, @pErrMsg OUTPUT

		SELECT @pErrCode AS pErrCode, @pErrMsg AS ErrMsg 
	*/
*/
	@pBaseJson	NVARCHAR(MAX),--TestMode,NonceToken & LastUpdDT
    @pJson		NVARCHAR(MAX) ,    	  
	@pUpdBy		BIGINT,
    @pErrCode	INT = 0 OUTPUT ,
    @pErrMsg	NVARCHAR(200) OUTPUT
)
AS

BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON;
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

	DECLARE @sBeginTranCount	INT = 0,
	        @sMainCompNo INT = 0,
		    @sNow DATETIME2 = dbo.fnUTC8Now(),
			@sUpdBy BIGINT = 100000001 --Apps交易 经手人

	DECLARE @sTestMode	INT = 0,
	        @sNonceToken VARCHAR(64) = '',			
			@sLastUpdDT datetime2(7) = @sNow  -- For Checking Update is valid

	SET @sBeginTranCount = @@trancount;
	SET @pErrCode = 0;
	SET @pErrMsg = '';
	
	--DBML
	IF 1 = 0 BEGIN
		SELECT @pErrCode AS ErrCode
	END

	CREATE TABLE #sBaseDataSet_UEApps_SetAgentTel(
		TestMode INT, 
		NonceToken VARCHAR(64),			
		LastUpdDT datetime2(7)
	)

	CREATE TABLE #sDataSet_UEApps_SetAgentTel(
		AgentCodeIn VARCHAR(14), 
		Seq INT,
		CountryCode CHAR(3),
		DialCode VARCHAR(5), 
		Tel VARCHAR(20), 
		SunBinding CHAR(1)
	); 

	CREATE TABLE #sUEApps_SetAgentTel_SetUsrSMSTel(
		RowID BIGINT, 
		wAgentCodeIn VARCHAR(14), 
		wCustomerRid VARCHAR(14), 
		wType VARCHAR(10), 
		wUserLineGrp NVARCHAR(10), 
		wDialCode VARCHAR(5), 
		wTel VARCHAR(20), 
		wSMSGrp VARCHAR(50), 
		wSeq INT,
		wManageLvlAgentCodeIn VARCHAR(14), 
		wCountryCode CHAR(3),
		wSunBinding CHAR(1),
		wUpdBy BIGINT,
		wUpdDt DATETIME2(7),
		wStatus CHAR(1),
		RecordState VARCHAR(1)
	)


	INSERT INTO #sBaseDataSet_UEApps_SetAgentTel
	(
	    TestMode,
	    NonceToken,
	    LastUpdDT
	)
	SELECT TestMode, 
		   NonceToken, 
		   LastUpdDT 
	FROM 
		OPENJSON(@pBaseJson) 
	WITH (			 	  
		TestMode INT, 
		NonceToken VARCHAR(64),			
		LastUpdDT datetime2(7)
	);

	IF EXISTS(SELECT 1 FROM #sBaseDataSet_UEApps_SetAgentTel ds)
	BEGIN
		SELECT TOP 1 
			@sTestMode = ISNULL(ds.TestMode, 0),
			@sNonceToken = ISNULL(ds.NonceToken, ''),
			@sLastUpdDT = ISNULL(ds.LastUpdDT, dbo.fnUTC8Now())
		FROM #sBaseDataSet_UEApps_SetAgentTel ds
	END

	INSERT INTO #sDataSet_UEApps_SetAgentTel
	(
	    AgentCodeIn,
	    Seq,
		CountryCode,
	    DialCode,
	    Tel,
	    SunBinding
	)
	SELECT AgentCodeIn,
		   Seq,
		   CountryCode,
		   DialCode,
		   Tel,
		   SunBinding
	FROM OPENJSON(@pJson) 		
	WITH (
		AgentCodeIn VARCHAR(14), 
		Seq INT,
		CountryCode CHAR(3),
		DialCode VARCHAR(5), 
		Tel VARCHAR(20), 
		SunBinding CHAR(1)
	);

	BEGIN TRY
		--sp log
		DECLARE @sSpName VARCHAR(100) = OBJECT_NAME(@@PROCID)
		EXEC spa.WriteJsonSpLog @sSpName, @pBaseJson, @pJson, @pErrCode, @pErrMsg  -- ErrMsg Only Log,不會 OUTPUT	

		--check error
		IF NOT EXISTS(SELECT 1
			          FROM #sDataSet_UEApps_SetAgentTel)
		BEGIN
			SET @pErrCode = 1000;
			SET @pErrMsg = 'ERR_REQUIRED_ATTR_MISSING';
			RAISERROR(@pErrMsg,16,1);
		END

		IF EXISTS(SELECT 1
				  FROM #sDataSet_UEApps_SetAgentTel
				  WHERE ISNULL(AgentCodeIn,'') = '' OR
					    ISNULL(Seq,-1) < 0 OR
						ISNULL(DialCode,'') = '' OR
						ISNULL(Tel,'') = '' OR
						ISNULL(SunBinding,'') = '')
		BEGIN
			SET @pErrCode = 1000;
			SET @pErrMsg = 'ERR_REQUIRED_ATTR_MISSING';
			RAISERROR(@pErrMsg,16,1);
		END

		IF EXISTS(SELECT 1
				  FROM #sDataSet_UEApps_SetAgentTel
				  WHERE SunBinding NOT IN('N','Y'))
		BEGIN
			SET @pErrCode = 8022;
			SET @pErrMsg = 'ERR_PARAM_VALUE';
			RAISERROR(@pErrMsg,16,1);
		END

		IF EXISTS(SELECT 1
				  FROM #sDataSet_UEApps_SetAgentTel ds
				  LEFT JOIN Rollsmary.dbo.mCountry mc ON mc.wCountryCode = ds.CountryCode AND mc.wDialCode = ds.DialCode
				  WHERE mc.wCountryCode IS NULL)
		BEGIN
			SET @pErrCode = 8022;
			SET @pErrMsg = 'ERR_PARAM_VALUE';
			RAISERROR(@pErrMsg,16,1);
		END

		IF EXISTS(SELECT 1
				  FROM #sDataSet_UEApps_SetAgentTel ds
				  LEFT JOIN Rollsmary.dbo.mAgent ma ON ma.wAgentCodeIn = ds.AgentCodeIn
				  WHERE ma.RowID IS NULL)
		BEGIN
			SET @pErrCode = 4004;
			SET @pErrMsg = 'ERR_AGENT_NOT_FOUND';
			RAISERROR(@pErrMsg,16,1);
		END	

		IF (SELECT COUNT(mu.RowID) FROM Rollsmary.dbo.mUsr mu WHERE mu.RowID = @pUpdBy) < 1
		BEGIN
			SET @pErrCode = 1001;
			SET @pErrMsg = 'ERR_INVALID_ACTION_CODE';
			RAISERROR(@pErrMsg,16,1);
		END	

		SET @sUpdBy = @pUpdBy

		IF @sBeginTranCount = 0
		BEGIN
			BEGIN TRAN;
		END;

		BEGIN

			--If SunBinding changing from 'Y' to 'N', then need update SUNERP.dbo.FinanceAppsLoginInfo.IsActive as 'N' for clean record
			UPDATE fali 
			SET 
				IsActive = 'N',
				UpdBy = @sUpdBy,
				UpdDT = @sLastUpdDT
			FROM #sDataSet_UEApps_SetAgentTel ds
			INNER JOIN Rollsmary.dbo.eUsrSMSTel eust ON eust.wSMSGrp = 'TEL_GRP_APP' AND eust.wAgentCodeIn = ds.AgentCodeIn AND eust.wCountryCode = ds.CountryCode AND eust.wDialCode = ds.DialCode AND eust.wTel = ds.Tel AND eust.wStatus <> 'T'
			INNER JOIN SUNERP.dbo.FinanceAppsLoginInfo fali ON ds.AgentCodeIn = fali.AgentCodeIn AND ds.DialCode = fali.DialCode AND ds.Tel = fali.Tel AND IsActive = 'Y'
			WHERE ds.SunBinding = 'N' --if eust record exist means current SunBinding = 'Y'

			-- terminate current login
			UPDATE fart SET 
				RecStatus  = 'T',
				UpdDT = @sNow
			FROM #sDataSet_UEApps_SetAgentTel ds
			INNER JOIN SUNERP.dbo.FinanceAppsRefreshToken fart ON ds.AgentCodeIn = fart.AgentCodeIn AND ds.DialCode = fart.DialCode AND ds.Tel = fart.Tel AND fart.RecStatus = 'A'
			

			--注意：Rollsmary.dbo.eUsrSMSTel的wSunBinding已經是沒用的了,如果一開始wStatus=T的，修改後也是新增一條wStatus=A的，原因是為了Keep Log

			;WITH cteTelList AS(
				SELECT eust.RowID,
					   eust.wAgentCodeIn,
					   eust.wCustomerRid,
					   eust.wType,
					   eust.wUserLineGrp,
					   eust.wDialCode,
					   eust.wTel,
					   eust.wSMSGrp,
					   eust.wSeq,
					   eust.wManageLvlAgentCodeIn,
					   eust.wCountryCode,
					   eust.wSunBinding,
					   @sUpdBy AS wUpdBy,
					   @sNow AS wUpdDt,
					   eust.wStatus,
					   'D' AS RecordState
				FROM #sDataSet_UEApps_SetAgentTel ds
				LEFT JOIN Rollsmary.dbo.eUsrSMSTel eust ON eust.wSMSGrp = 'TEL_GRP_APP' AND eust.wAgentCodeIn = ds.AgentCodeIn AND eust.wCountryCode = ds.CountryCode AND eust.wDialCode = ds.DialCode AND eust.wTel = ds.Tel AND eust.wStatus <> 'T'
				WHERE (
						ds.SunBinding = 'N' OR 
						(ds.SunBinding = 'Y' AND ds.Seq <> eust.wSeq)
					  )

				UNION ALL

				SELECT 0 AS RowID,
					   ds.AgentCodeIn AS wAgentCodeIn,
					   eust.wCustomerRid,
					   ISNULL(eust.wType,ma.wType) AS wType,
					   eust.wUserLineGrp,
					   ds.DialCode AS wDialCode,
					   ds.Tel AS wTel,
					   'TEL_GRP_APP' AS wSMSGrp,
					   ds.Seq AS wSeq,
					   eust.wManageLvlAgentCodeIn,
					   ds.CountryCode AS wCountryCode,
					   eust.wSunBinding,
					   @sUpdBy AS wUpdBy,
					   @sNow AS wUpdDt,
					   'A' AS wStatus,
					   'I' AS RecordState
				FROM #sDataSet_UEApps_SetAgentTel ds
				LEFT JOIN Rollsmary.dbo.eUsrSMSTel eust ON eust.wSMSGrp = 'TEL_GRP_APP' AND eust.wAgentCodeIn = ds.AgentCodeIn AND eust.wCountryCode = ds.CountryCode AND eust.wDialCode = ds.DialCode AND eust.wTel = ds.Tel AND eust.wStatus <> 'T'
				LEFT JOIN Rollsmary.dbo.mAgent ma ON ma.wAgentCodeIn = ds.AgentCodeIn
				WHERE ds.SunBinding = 'Y' AND (ds.Seq <> eust.wSeq OR eust.RowID IS NULL)
			)
			INSERT INTO #sUEApps_SetAgentTel_SetUsrSMSTel
			(
			    RowID,
			    wAgentCodeIn,
			    wCustomerRid,
			    wType,
			    wUserLineGrp,
			    wDialCode,
			    wTel,
			    wSMSGrp,
			    wSeq,
			    wManageLvlAgentCodeIn,
			    wCountryCode,
			    wSunBinding,
			    wUpdBy,
			    wUpdDt,
			    wStatus,
			    RecordState
			)
			SELECT ctl.RowID,
			       ctl.wAgentCodeIn,
			       ctl.wCustomerRid,
			       ctl.wType,
			       ctl.wUserLineGrp,
			       ctl.wDialCode,
			       ctl.wTel,
			       ctl.wSMSGrp,
			       ctl.wSeq,
			       ctl.wManageLvlAgentCodeIn,
			       ctl.wCountryCode,
			       ctl.wSunBinding,
			       ctl.wUpdBy,
			       ctl.wUpdDt,
			       ctl.wStatus,
			       ctl.RecordState
			FROM cteTelList ctl

			DECLARE @sXMLStr XML
			
			SET @sXMLStr = (
				SELECT sust.*
				FROM #sUEApps_SetAgentTel_SetUsrSMSTel sust
				FOR XML RAW('Record'),ROOT('DataSet')
			);

			EXEC Rollsmary.spa.SetUsrSMSTel @pXML = @sXMLStr,                 -- xml
			                                @pMainCompNo = @sMainCompNo,             -- int
			                                @pNonceToken = '',            -- varchar(64)
			                                @pErrCode = @pErrCode OUTPUT, -- int
			                                @pErrMsg = @pErrMsg OUTPUT,   -- nvarchar(200)
			                                @pRtnTable = 'N'               -- char(1)
			
			IF (@pErrCode != 0)
			BEGIN
				RAISERROR (@pErrMsg, 16, 1);     
			END
		END 

	    IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        IF @sTestMode = 1
				ROLLBACK;
			ELSE
				COMMIT;
	    END

    END TRY
	BEGIN CATCH
			DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000);
        
            SET  @sErrorNum = ERROR_NUMBER();
            SET	 @sCatchErrorMessage = ERROR_MESSAGE();
			SET	 @xstate = XACT_STATE();
            SET  @sProcedureName = OBJECT_NAME(@@PROCID);
		
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
            SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);
		
            IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate <> 0
                        ROLLBACK;
		
                    -- Write Log
                    EXEC spa.WriteErrorLog @sMainCompNo, @sMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;;
	 END CATCH

	IF OBJECT_ID('tempdb..#sBaseDataSet_UEApps_SetAgentTel') IS NOT NULL
        DROP TABLE #sBaseDataSet_UEApps_SetAgentTel;
	IF OBJECT_ID('tempdb..#sDataSet_UEApps_SetAgentTel') IS NOT NULL
		DROP TABLE #sDataSet_UEApps_SetAgentTel;
	IF OBJECT_ID('tempdb..#sUEApps_SetAgentTel_SetUsrSMSTel') IS NOT NULL
		DROP TABLE #sUEApps_SetAgentTel_SetUsrSMSTel;
END









GO
