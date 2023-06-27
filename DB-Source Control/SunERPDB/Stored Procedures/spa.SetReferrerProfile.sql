SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetReferrerProfile]
	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
	@pActionType	CHAR(1), -- I/U/D
    @pMainCompNo	INT,
	@pIsReturnRID	CHAR(1) = 'Y',
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	/*
		DECLARE @pErrCode INT,
				@pErrMsg NVARCHAR(200);
		EXEC spa.SetReferrerProfile @pBaseJson = N'{"TestMode":0,"NonceToken":""}',
									@pJson = N'[{"RowID":0,"ReferrerName":"Nick", "NickName":"","BirthDate":"1960-05-01","Nationality":"","ProvinceCode":"","CityCode":"","CountyCode":"","Sex":"M","Remark":"","IVRPwd":"","RecStatus":"A","UpdBy":1000000000,"UpdDT":"2020-11-11T10:02:44.8375794"}]',
									@pActionType = 'I',
									@pMainCompNo = 10,
									@pIsReturnRID = 'Y',
									@pErrCode = @pErrCode OUTPUT,
									@pErrMsg = @pErrMsg OUTPUT

		DECLARE @sResult TABLE(
			RowID BIGINT
		)
	*/

	DECLARE 
		@sBeginTranCount		INT				= 0,
		@sThisTableName			VARCHAR(50)		= 'ReferrerProfile', -- For RowID
		@sRowID					BIGINT			= 0,
		@sUpdDt					DATETIME2(7)	= dbo.fnUTC8Now(),
		@sTestMode				INT				= 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
		@sNonceToken			VARCHAR(64),
		@sReferrerNo					VARCHAR(10)		= '';

	DECLARE @BaseJsonDataTable TABLE(
		TestMode	INT, 
		NonceToken	VARCHAR(64)
	);
	
	DECLARE @vDataSet_SetReferrerProfile TABLE(
        RowID			BIGINT, 
		ReferrerName	NVARCHAR(50), 
		NickName		NVARCHAR(50), 
		BirthDate		DATE, 
		Nationality		VARCHAR(3), 
		ProvinceCode	VARCHAR(14), 
		CityCode		VARCHAR(14), 
		CountyCode		VARCHAR(14), 
		Sex				CHAR(1), 
		Remark			NVARCHAR(500), 
		IVRPwd			VARCHAR(64), 
		RecStatus		CHAR(1), 
		UpdBy			BIGINT, 
		UpdDT			DATETIME2(7)
    );

	-- insert baseJson and Json into temp tables 
	INSERT INTO @BaseJsonDataTable
	(
	    TestMode,
	    NonceToken
	)
	SELECT
		TestMode,
		NonceToken
	FROM OPENJSON(@pBaseJson) 
	WITH (			 	  
		TestMode	INT			'$.TestMode', 
		NonceToken	VARCHAR(64) '$.NonceToken'			
	);

	IF EXISTS(SELECT 1 FROM @BaseJsonDataTable b)
	BEGIN
		SELECT TOP 1 
			@sTestMode = ISNULL(b.TestMode, 0),
			@sNonceToken = ISNULL(b.NonceToken, '')
		FROM @BaseJsonDataTable b
	END

	INSERT INTO @vDataSet_SetReferrerProfile
	(
	    RowID,
	    ReferrerName,
	    NickName,
	    BirthDate,
	    Nationality,
	    ProvinceCode,
	    CityCode,
	    CountyCode,
	    Sex,
	    Remark,
	    IVRPwd,
	    RecStatus,
	    UpdBy,
	    UpdDT
	)
	SELECT 
		RowID,
        ReferrerName,
        NickName,
        BirthDate,
        Nationality,
        ProvinceCode,
        CityCode,
        CountyCode,
        Sex,
        Remark,
        IVRPwd,
        RecStatus,
        UpdBy,
        UpdDt
	FROM OPENJSON(@pJson) WITH (
		RowID			BIGINT			'$.RowID', 
		ReferrerName	NVARCHAR(50)	'$.ReferrerName', 
		NickName		NVARCHAR(50)	'$.NickName', 
		BirthDate		DATE			'$.BirthDate', 
		Nationality		VARCHAR(3)		'$.Nationality', 
		ProvinceCode	VARCHAR(14)		'$.ProvinceCode', 
		CityCode		VARCHAR(14)		'$.CityCode', 
		CountyCode		VARCHAR(14)		'$.CountyCode', 
		Sex				CHAR(1)			'$.Sex', 
		Remark			NVARCHAR(500)	'$.Remark', 
		IVRPwd			VARCHAR(64)		'$.IVRPwd', 
		RecStatus		CHAR(1)			'$.RecStatus', 
		UpdBy			BIGINT			'$.UpdBy', 
		UpdDT			DATETIME2(7)	'$.UpdDT'
	)

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
	

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking
        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		-- loop here
		IF @pActionType = 'I'
		BEGIN								
			EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
			EXEC [spa].[GetAutoGenRefNo] 0, '', '', 'REFPROFILE', @sReferrerNo OUTPUT;

			INSERT INTO dbo.ReferrerProfile
			(
			    RowID,
			    ReferrerNo,
			    CrtTimestamp,
			    ReferrerName,
			    NickName,
			    BirthDate,
			    Nationality,
			    ProvinceCode,
			    CityCode,
			    CountyCode,
			    Sex,
			    Remark,
			    IVRPwd,
			    RecStatus,
			    UpdBy,
			    UpdDT
			)
			SELECT 
                @sRowID,
				@sReferrerNo AS ReferrerNo,
				@sUpdDt AS CrtTimestamp,                
                vdssrp.ReferrerName,
                vdssrp.NickName,
                vdssrp.BirthDate,
                vdssrp.Nationality,
                vdssrp.ProvinceCode,
                vdssrp.CityCode,
                vdssrp.CountyCode,
                vdssrp.Sex,
                vdssrp.Remark,
                vdssrp.IVRPwd,
                vdssrp.RecStatus,
                vdssrp.UpdBy,
                @sUpdDt AS UpdDT
			FROM @vDataSet_SetReferrerProfile vdssrp

			UPDATE vdssr SET vdssr.RowID = @sRowID FROM @vDataSet_SetReferrerProfile vdssr
		END
		ELSE IF @pActionType = 'U'
		BEGIN
			UPDATE 
				rp
			SET 
				rp.ReferrerName = tmp.ReferrerName, 
				rp.NickName = tmp.NickName, 
				rp.BirthDate = tmp.BirthDate, 
				rp.Nationality = tmp.Nationality, 
				rp.ProvinceCode = tmp.ProvinceCode, 
				rp.CityCode = tmp.CityCode, 
				rp.CountyCode = tmp.CountyCode, 
				rp.Sex = tmp.Sex, 
				rp.Remark = tmp.Remark, 
				rp.IVRPwd = tmp.IVRPwd, 
				rp.RecStatus = tmp.RecStatus, 
				rp.UpdBy = tmp.UpdBy, 				
				rp.UpdDT = @sUpdDt
			FROM dbo.ReferrerProfile rp
			INNER JOIN @vDataSet_SetReferrerProfile tmp 				
				ON tmp.RowID = rp.RowID
		END
		ELSE IF @pActionType = 'D'
		BEGIN											
			--DELETE eChipTran WHERE RowID IN (SELECT RowID FROM #sDataSet);
			-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
			SET @pErrCode = 1;
			RAISERROR('Deleted operation is not allowed', 16, 1);
		END

		-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT
        		RowID
			FROM @vDataSet_SetReferrerProfile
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
                @sErrMessageLog NVARCHAR(4000),
				@sErrorMessage		NVARCHAR(4000);
        
			SET @sErrorNum = ERROR_NUMBER();
            SET @sCatchErrorMessage = ERROR_MESSAGE();
            SET @xstate = XACT_STATE();
            SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @sErrorMessage = CONCAT(@pErrMsg, @sCatchErrorMessage);
        IF (@pErrMsg = '')
		SET @pErrMsg = CONCAT(@pErrMsg, @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
			-- Write Log
  			EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
			THROW
    END CATCH
END
GO
