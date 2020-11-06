SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[GenLabelSet]

	/*
			DECLARE @pErrCode INT,
					@pErrMsg NVARCHAR(200);
			EXEC spa.GenLabelSet @pJson = N'{
					"LabelCode": "60RETURN",
					"SeqNo":0,
					"BackgroundColor":"#A52A2A",
					"FontColor":"#FFFFFF",
					"SPName":"spq.GetAgentLabel",
					"RecType":"IOU",
					"TableTrigger":"eRolltrandtl (直接授信+當天第一口轉碼), mAgentIOU (所有人)",
					"DayEndRecal":"N"
				}',
			@pLangJson = N'[{
							"LabelCode":"60RETURN",
							"Lang":"zh-TW",
							"LabelTitle":"60天無回款"
						},
						{
							"LabelCode":"60RETURN",
							"Lang":"en-GB",
							"LabelTitle":"60天無回款"
						},
						{
							"LabelCode":"60RETURN",
							"Lang":"zh-CN",
							"LabelTitle":"60天無回款"
						},
						{
							"LabelCode":"60RETURN",
							"Lang":"th-TH",
							"LabelTitle":"60天無回款"
						},
						{
							"LabelCode":"60RETURN",
							"Lang":"ja-JP",
							"LabelTitle":"60天無回款"
						},
						{
							"LabelCode":"60RETURN",
							"Lang":"ko-KR",
							"LabelTitle":"60天無回款"
						}]',
			@pBaseJson = N'{"TestMode":0,"NonceToken":"ABCD"}',                 -- nvarchar(max)
			@pMainCompNo = 80,             -- int
			@pIsReturnRID = 'Y',
			@pErrCode = @pErrCode OUTPUT, -- int
			@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)      
			SELECT * FROM LabelSet
			SELECT * FROM LabelLang
    */
	
	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
	@pLangJson			NVARCHAR(MAX),
    @pMainCompNo	INT,
	@pIsReturnRID	CHAR(1) = 'Y',
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
	
	
AS
BEGIN
	
	SET NOCOUNT ON;
	DECLARE @sBeginTranCount INT = 0,
			@sTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sUpdDt DATETIME2(7) = dbo.fnUTC8Now(),
			@sNonceToken VARCHAR(64),
			@sLabel VARCHAR(30)

	SELECT TestMode, NonceToken , @sUpdDt AS LastUpdDT INTO #baseInputDatatable
		FROM OPENJSON(@pBaseJson) 
		WITH (			 	  
			TestMode INT '$.TestMode', 
			NonceToken VARCHAR(64) '$.NonceToken'			
		);

	IF EXISTS(SELECT 1 FROM #baseInputDatatable b)
		BEGIN
			SELECT TOP 1 
				@sTestMode = ISNULL(b.TestMode, 0),
				@sNonceToken = ISNULL(b.NonceToken, '')
			FROM #baseInputDatatable b
		END
		SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY LabelCode ),
                LabelCode,
				SeqNo,
				BackgroundColor,
				FontColor,
				SPName,
				RecType,
				TableTrigger,
				DayEndRecal
		INTO  #sDataSet_GenLabelSet
		FROM OPENJSON(@pJson) WITH (
			LabelCode VARCHAR(30) '$.LabelCode',
			SeqNo INT '$.SeqNo',
			BackgroundColor VARCHAR(10) '$.BackgroundColor',
			FontColor VARCHAR(10) '$.FontColor',
			SPName VARCHAR(100) '$.SPName',
			RecType VARCHAR(20) '$.RecType',
			TableTrigger NVARCHAR(500) '$.TableTrigger',
			DayEndRecal CHAR(1) '$.DayEndRecal'
		
		)
		SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY LabelCode, Lang ),
				LabelCode,
                Lang,
				LabelTitle
				
        INTO  #sDataSet_LangSet
		FROM OPENJSON(@pLangJson) WITH (
			LabelCode VARCHAR(30) '$.LabelCode',
			Lang VARCHAR(5) '$.Lang',
			LabelTitle NVARCHAR(100) '$.LabelTitle'
		)
		
	BEGIN TRY
	  IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END
			INSERT INTO dbo.LabelSet
			(
			    LabelCode,
			    SeqNo,
			    BackgroundColor,
			    FontColor,
			    SPName,
			    RecType,
			    TableTrigger,
			    DayEndRecal
			)
			SELECT
					LabelCode,
					SeqNo,
					BackgroundColor,
					FontColor,
					SPName,
					RecType,
					TableTrigger,
					DayEndRecal
			FROM
				#sDataSet_GenLabelSet

			INSERT INTO dbo.LabelLang
			(
					LabelCode,
					Lang,
					LabelTitle
			)
			SELECT
					LabelCode,
					Lang,
					LabelTitle

			FROM #sDataSet_LangSet
			
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT LabelCode
			FROM #sDataSet_GenLabelSet
		END
		

       IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @sTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END
	END TRY
    BEGIN CATCH

        DECLARE
            @sErrorNum          INT,
            @sCatchErrorMessage NVARCHAR(4000),
            @xstate             INT,
            @sProcedureName     VARCHAR(100),
            @sRtnCodeLog        INT,
            @sErrMessageLog     NVARCHAR(4000),
			@sErrorMessage		NVARCHAR(4000);

        SET @sErrorNum = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;
       SET @sErrorMessage = CONCAT(@pErrMsg, @sCatchErrorMessage);
            IF (@pErrMsg = '')
			SET @pErrMsg = CONCAT(@pErrMsg, @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0
        BEGIN
            IF @xstate <> 0
                ROLLBACK;
            PRINT @pErrMsg;
            -- Write Log
            EXEC spa.WriteErrorLog  @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName,  @sErrorMessage,  @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;


        END;
        ELSE
            THROW;
    END CATCH;
	IF OBJECT_ID('tempdb..#sDataSet_LangSet') IS NOT NULL 
		DROP TABLE #sDataSet_LangSet
	IF OBJECT_ID('tempdb..#sDataSet_GenLabelSet') IS NOT NULL 
		DROP TABLE #sDataSet_GenLabelSet
	IF OBJECT_ID('tempdb..#baseInputDatatable') IS NOT NULL 
		DROP TABLE #baseInputDatatable
END
GO
