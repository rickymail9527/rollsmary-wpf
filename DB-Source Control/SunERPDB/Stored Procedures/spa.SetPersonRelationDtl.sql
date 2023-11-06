SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create PROCEDURE [spa].[SetPersonRelationDtl]
	@pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
    @pMainCompNo	INT,
	@pIsReturnRID	CHAR(1) = 'Y',
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN

	-- FOR DBML
	--SELECT CAST(0 AS BIGINT) RowID
	-- created on 13/02/2020
	SET NOCOUNT ON;
	DECLARE @sBeginTranCount	INT = 0,
			@sLoopStart			INT = 1,
			@sRefNo				VARCHAR(15) = '', --  added on 30/01/2020
			@sThisTableName		VARCHAR(50) = 'PersonRelationDtl', --generating RowID
			@sTestMode			INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
			@sRowID				BIGINT = 0,
			@sUpdDt				DATETIME2(7) = dbo.fnUTC8Now(),
			@sNonceToken		VARCHAR(64)


	CREATE TABLE #sDataSet_SetPersonRelationDtl(
			RowNum INT,
			RowID  [bigint] NOT NULL,
			[PersonRelationRID] [bigint] NOT NULL,
			[NickName] [nvarchar] (40) NOT NULL,
			[IVRPwd] [varchar] (64) NOT NULL,
			[NoIVR] [varchar] (1)  NOT NULL,
			[AuComm] [char] (1) NOT NULL,
			[AuStore] [char] (1) NOT NULL,
			[AuIOU] [char] (1)  NOT NULL,
			[AuRoom] [char] (1)  NOT NULL,
			[AuTicket] [char] (1) NOT NULL,
			[AuExp] [char] (1)  NOT NULL,
			[AuStoreBook] [char] (1) NOT NULL,
			[AuOther] [char] (1)  NOT NULL,
			[AuOtherRemark] [nvarchar] (100) NOT NULL,
			RecordState VARCHAR(1)
	)

	CREATE TABLE #baseInputDatatable(
			TestMode INT, 
			NonceToken VARCHAR(64)
	)

	INSERT INTO #baseInputDatatable(
			TestMode, 
			NonceToken
	)
	SELECT 
	TestMode,
	NonceToken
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

		INSERT INTO #sDataSet_SetPersonRelationDtl
		(
		    RowNum,
		    RowID,
		    PersonRelationRID,
		    NickName,
		    IVRPwd,
		    NoIVR,
		    AuComm,
		    AuStore,
		    AuIOU,
		    AuRoom,
		    AuTicket,
		    AuExp,
		    AuStoreBook,
		    AuOther,
		    AuOtherRemark,
		    RecordState
		)		
        SELECT  RowNum = ROW_NUMBER() OVER ( ORDER BY RowID ),
				RowID,
				PersonRelationRID,
				NickName,
				IVRPwd,
				NoIVR,
				AuComm,
				AuStore,
				AuIOU,
				AuRoom,
				AuTicket,
				AuExp,
				AuStoreBook,
				AuOther,
				AuOtherRemark,
				RecordState
        FROM OPENJSON(@pJson) WITH (
			RowID			    BIGINT '$.RowID',
			[PersonRelationRID] [BIGINT] '$.PersonRelationRID',
			[NickName] [nvarchar] (40) '$.NickName',
			[IVRPwd] [varchar] (64) '$.IVRPwd',
			[NoIVR] [varchar] (1)  '$.NoIVR',
			[AuComm] [char] (1) '$.AuComm',
			[AuStore] [char] (1) '$.AuStore',
			[AuIOU] [char] (1)  '$.AuIOU',
			[AuRoom] [char] (1) '$.AuRoom',
			[AuTicket] [char] (1)'$.AuTicket',
			[AuExp] [char] (1) '$.AuExp',
			[AuStoreBook] [char] (1)'$.AuStoreBook',
			[AuOther] [char] (1)  '$.AuOther',
			[AuOtherRemark] [nvarchar] (100) '$.AuOtherRemark',
			RecordState VARCHAR(1) '$.RecordState'
		)

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    BEGIN TRY
	  IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN;
        END;
	  SET @sLoopStart = 1
			WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetPersonRelationDtl))
			BEGIN
				IF (SELECT RecordState FROM #sDataSet_SetPersonRelationDtl WHERE RowNum = @sLoopStart) = 'I' BEGIN
				
					INSERT INTO dbo.PersonRelationDtl
					(
					    PersonRelationRID,
					    NickName,
					    IVRPwd,
					    NoIVR,
					    AuComm,
					    AuStore,
					    AuIOU,
					    AuRoom,
					    AuTicket,
					    AuExp,
					    AuStoreBook,
					    AuOther,
					    AuOtherRemark
					)										
					SELECT			   
                          sdsspr.PersonRelationRID,
                          sdsspr.NickName,
                          sdsspr.IVRPwd,
                          sdsspr.NoIVR,
                          sdsspr.AuComm,
                          sdsspr.AuStore,
                          sdsspr.AuIOU,
                          sdsspr.AuRoom,
                          sdsspr.AuTicket,
                          sdsspr.AuExp,
                          sdsspr.AuStoreBook,
                          sdsspr.AuOther,
                          sdsspr.AuOtherRemark
					FROM
						 #sDataSet_SetPersonRelationDtl AS sdsspr
					WHERE 
						RowNum = @sLoopStart

				--    UPDATE #sDataSet_SetRelation SET RowID = @sRowID WHERE RowNum = @sLoopStart

				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetPersonRelationDtl WHERE RowNum = @sLoopStart) = 'U' BEGIN
											
					UPDATE 
						 pr
					SET                
                        pr.PersonRelationRID=tmp.PersonRelationRID,
                        pr.NickName=tmp.NickName,
                        pr.IVRPwd=tmp.IVRPwd,
                        pr.NoIVR=tmp.NoIVR,
                        pr.AuComm=tmp.AuComm,
                        pr.AuStore=tmp.AuStore,
                        pr.AuIOU=tmp.AuIOU,
                        pr.AuRoom=tmp.AuRoom,
                        pr.AuTicket=tmp.AuTicket,
                        pr.AuExp=tmp.AuExp,
                        pr.AuStoreBook=tmp.AuStoreBook,
                        pr.AuOther=tmp.AuOther,
                        pr.AuOtherRemark=tmp.AuOtherRemark									
					FROM dbo.PersonRelationDtl AS pr
					INNER JOIN #sDataSet_SetPersonRelationDtl AS tmp 
						ON tmp.RowID = r.RowID
					WHERE tmp.RowNum = @sLoopStart 

				END
				ELSE IF (SELECT RecordState FROM #sDataSet_SetPersonRelationDtl where RowNum = @sLoopStart) = 'D' BEGIN
					 SET @pErrCode = 1;
					RAISERROR ('Deleted operation is not allowed', 16, 1);
			
				END


				Set @sLoopStart = @sLoopStart + 1
				
			
			END
			-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			SELECT 
			RowID
			FROM #sDataSet_SetPersonRelationDtl		
		END
		

       IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @sTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END;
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
	
		
	IF OBJECT_ID('tempdb..#baseInputDatatable') IS NOT NULL
        DROP TABLE #baseInputDatatable;

	IF OBJECT_ID('tempdb..#sDataSet_SetPersonRelationDtl') IS NOT NULL
        DROP TABLE #sDataSet_SetPersonRelationDtl;
END
GO
