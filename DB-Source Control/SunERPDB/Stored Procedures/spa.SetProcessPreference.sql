SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessPreference]
/*
*/
(
    @pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
	--@pDeptJson       NVARCHAR(MAX),
    @pMainCompNo	INT,
	@pIsReturnRID	CHAR(1) = 'Y',
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT

)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
        @sThisTableName			VARCHAR(50) = 'PreferenceSetting', -- For RowID
    	@sBeginTranCount		INT = 0,
        @sRecCount				INT = 0,
        @sRuningIndex			INT = 1,
        --@sPreferenceSettingRID					BIGINT = 0,
		@sJson				    NVARCHAR(MAX),
		@sDeptJson				    NVARCHAR(MAX),
		@sNow						DATETIME2 = dbo.fnUTC8Now(),
		@sTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
	    @sNonceToken VARCHAR(64); -- added on 28/08/2019

	 DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )

		--SELECT RowID from @sReturnRowID
		--RETURN 

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);

	DECLARE @vDataSet_SetPreferenceSetting  TABLE
    (
        RowID BIGINT, 
	    PreferenceCd VARCHAR(50), 
	    ParentCd  VARCHAR(50), 
	    PreferenceLevel int,
	    Dislike tinyint, 
	    IsTextInput tinyint,
	    AcceptMultiple tinyint,
		IsOthers tinyint,
		CName nvarchar(100),
		EName varchar(100),
		SeqNo int,
		RecStatus char(1),
		CrtTimestamp datetime2(7),
		UpdDT datetime2(7),
		UpdBy bigint,
		CrtBy  BIGINT,
		IsOption CHAR(1),
		RecordState VARCHAR(1)
    );


  --  DECLARE @vDataSet_SetPreferenceDept TABLE
  --  (
  --      RowID BIGINT, 
	 --   PreferenceSettingRID BIGINT, 
	 --   DeptRID  bigint, 
		--DeptCode VARCHAR(20),
	 --   IsView char(1),
	 --   RecStatus char(1),
	 --   UpdBy bigint, 
		--UpdDT datetime2(7),
		--CrtBy bigint,
		--CrtTimestamp DATETIME2(7),
		--RecordState VARCHAR(1)
  --  );


	CREATE TABLE #sPreferenceSettingRID (
		RowID BIGINT
	)
	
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
		TestMode INT '$.TestMode', 
		NonceToken VARCHAR(64) '$.NonceToken'			
	);

	IF EXISTS(SELECT 1 FROM @BaseJsonDataTable b)
	BEGIN
		SELECT TOP 1 
			@sTestMode = ISNULL(b.TestMode, 0),
			@sNonceToken = ISNULL(b.NonceToken, '')
		FROM @BaseJsonDataTable b
	END

	IF @pJSON <>''
	BEGIN
		INSERT INTO @vDataSet_SetPreferenceSetting
		(
			 RowID, 
		     PreferenceCd, 
			 ParentCd, 
			 PreferenceLevel,
			 Dislike, 
			 IsTextInput,
		     AcceptMultiple,
			 IsOthers,
			 CName,
			 EName,
			 SeqNo,
		     RecStatus,
		     CrtTimestamp,
		     UpdDT,
			 UpdBy,
			 CrtBy,
			 IsOption,
		     RecordState
		)   
		SELECT RowID, 
		       PreferenceCd, 
			   ParentCd, 
			   PreferenceLevel,
			   Dislike, 
			   IsTextInput,
		       AcceptMultiple,
			   IsOthers,
			   CName,
			   EName,
			   SeqNo,
		       RecStatus,
		       CrtTimestamp,
		       UpdDT,
			   UpdBy,
			   CrtBy,
			   IsOption,
		       RecordState
		FROM OPENJSON(@pJSON)
			WITH
			(
			RowID			BIGINT '$.RowID',
			PreferenceCd    VARCHAR(50) '$.PreferenceCd',
			ParentCd		VARCHAR(50) '$.ParentCd',
			PreferenceLevel	int '$.PreferenceLevel',
			Dislike		    TINYINT '$.Dislike', 
			IsTextInput     TINYINT '$.IsTextInput',
			AcceptMultiple  TINYINT '$.AcceptMultiple',
			IsOthers        TINYINT '$.IsOthers',
			CName		    NVARCHAR(100) '$.CName',
			EName		    VARCHAR(100) '$.EName',
			SeqNo		    INT '$.SeqNo',
			RecStatus		CHAR(1) '$.RecStatus', 
			CrtTimestamp    DATETIME2(7) '$.CrtTimestamp',
			UpdDT			DATETIME2(7) '$.UpdDT',
			UpdBy			BIGINT '$.UpdBy',
			CrtBy			BIGINT '$.CrtBy',
			IsOption        CHAR(1) '$.IsOption',
			RecordState		VARCHAR(1) '$.RecordState'
			);
	END;


	--IF @pDeptJson <>'' BEGIN
	--	INSERT INTO @vDataSet_SetPreferenceDept
	--	(
	--		RowID, 
	--		PreferenceSettingRID, 
	--		DeptRID, 
	--		DeptCode,
	--	    IsView,
	--		RecStatus,
	--		UpdBy, 
	--		UpdDT,
	--		CrtBy,
	--		CrtTimestamp,
	--		RecordState
	--	)   
	--	SELECT  RowID, 
	--		    PreferenceSettingRID, 
	--		    DeptRID, 
	--			DeptCode,
	--	        IsView,
	--		    RecStatus,
	--		    UpdBy, 
	--		    UpdDT,
	--		    CrtBy,
	--		    CrtTimestamp,
	--		    RecordState
	--	 FROM OPENJSON(@pDeptJson)
	--		WITH
	--		(
	--		RowID			        BIGINT '$.RowID',
	--		PreferenceSettingRID    BIGINT '$.PreferenceSettingRID',
	--		DeptRID		            BIGINT '$.DeptRID',
	--		DeptCode		        VARCHAR(20) '$.DeptCode',
	--		IsView	                CHAR(1) '$.IsView',
	--		RecStatus		        CHAR(1) '$.RecStatus', 
	--		UpdBy                   BIGINT '$.UpdBy',
	--		UpdDT                   DATETIME2(7) '$.UpdDT',
	--		CrtBy                   BIGINT '$.CrtBy',
	--		CrtTimestamp		    DATETIME2(7) '$.CrtTimestamp',
	--		RecordState		        VARCHAR(1) '$.RecordState'
	--		);
	--END;
	-- 
	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		IF EXISTS(SELECT 1 FROM @vDataSet_SetPreferenceSetting p)
		BEGIN
		    IF EXISTS(SELECT 1 FROM @vDataSet_SetPreferenceSetting p
			          INNER JOIN dbo.PreferenceSetting AS ps ON ps.ParentCd = p.ParentCd AND ps.CName = p.CName
					  WHERE p.RecordState = 'I'
					  )
			BEGIN
			SET @pErrCode=999;
		    SET @pErrMsg=N'喜好設定已經存在';
		    RETURN;
		    END


			IF EXISTS(SELECT 1 FROM @vDataSet_SetPreferenceSetting p
			          WHERE (p.ParentCd = '' OR p.CName = '')
					  AND p.RecordState = 'I'
					  )
			BEGIN
			SET @pErrCode=1000;
		    SET @pErrMsg=N'喜好設定路徑不能為空';
		    RETURN;
		    END

		     IF(EXISTS(SELECT 1 FROM @vDataSet_SetPreferenceSetting p WHERE p.RecStatus = 'T' AND p.RecordState = 'U'))
			 BEGIN
		   ;WITH cteDownLvlList AS (
                    SELECT ps.PreferenceLevel AS lvl, ps.RowID AS lvRowID,ps.RowID AS RowLv1,0 AS RowLv2,0 AS RowLv3,0 AS RowLv4 FROM dbo.PreferenceSetting ps
					WHERE ps.PreferenceLevel = 1 AND ps.RecStatus = 'A'
					UNION ALL
					SELECT ps.PreferenceLevel AS lvl, ps.RowID AS lvRowID,ps2.RowID AS RowLv1,ps.RowID AS RowLv2,0 AS RowLv3,0 AS RowLv4 FROM dbo.PreferenceSetting ps
					INNER JOIN dbo.PreferenceSetting ps2 ON ps.ParentCd = ps2.PreferenceCd 
					WHERE ps.PreferenceLevel = 2 AND ps.RecStatus = 'A'
					UNION ALL
					SELECT ps.PreferenceLevel AS lvl, ps.RowID AS lvRowID,ps3.RowID AS RowLv1,ps2.RowID AS RowLv2,ps.RowID AS RowLv3,0 AS RowLv4  FROM dbo.PreferenceSetting ps
					INNER JOIN dbo.PreferenceSetting ps2 ON ps.ParentCd = ps2.PreferenceCd 
					INNER JOIN dbo.PreferenceSetting ps3 ON ps2.ParentCd = ps3.PreferenceCd
					WHERE ps.PreferenceLevel = 3 AND ps.RecStatus = 'A'
					UNION ALL 
					SELECT ps.PreferenceLevel AS lvl, ps.RowID AS lvRowID,ps4.RowID AS RowLv1,ps3.RowID AS RowLv2,ps2.RowID AS RowLv3,ps.RowID AS RowLv4 FROM dbo.PreferenceSetting ps
					INNER JOIN dbo.PreferenceSetting ps2 ON ps.ParentCd = ps2.PreferenceCd 
					INNER JOIN dbo.PreferenceSetting ps3 ON ps2.ParentCd = ps3.PreferenceCd
					INNER JOIN dbo.PreferenceSetting ps4 ON ps3.ParentCd = ps4.PreferenceCd
					WHERE ps.PreferenceLevel = 4 AND ps.RecStatus = 'A'
	       )
		   INSERT INTO @vDataSet_SetPreferenceSetting
		   (
		       RowID,
		       PreferenceCd,
		       ParentCd,
		       PreferenceLevel,
		       Dislike,
		       IsTextInput,
		       AcceptMultiple,
		       IsOthers,
		       CName,
		       EName,
		       SeqNo,
		       RecStatus,
		       CrtTimestamp,
		       UpdDT,
		       UpdBy,
		       CrtBy,
			   IsOption,
		       RecordState
		   )
		   SELECT 
		      ps.RowID,
		      ps.PreferenceCd,
		      ps.ParentCd,
		      ps.PreferenceLevel,
		      ps.Dislike,
		      ps.IsTextInput,
		      ps.AcceptMultiple,
		      ps.IsOthers,
		      ps.CName,
		      ps.EName,
		      ps.SeqNo,
		      'T',
		      ps.CrtTimestamp,
		      dssps.UpdDT,
		      dssps.UpdBy,
		      ps.CrtBy,
			  ps.IsOption,
		       'U'
		   FROM cteDownLvlList cdl
		   INNER JOIN @vDataSet_SetPreferenceSetting dssps ON  ((cdl.RowLv1 = dssps.RowID AND dssps.PreferenceLevel = 1)
	                                                              OR (cdl.RowLv2 = dssps.RowID AND dssps.PreferenceLevel = 2)
	                                                              OR (cdl.RowLv3 = dssps.RowID AND dssps.PreferenceLevel = 3)
	                                                              OR (cdl.RowLv4 = dssps.RowID AND dssps.PreferenceLevel = 4))
		   INNER JOIN dbo.PreferenceSetting ps ON cdl.lvRowID = ps.RowID
	       WHERE cdl.lvRowID NOT IN (SELECT RowID FROM @vDataSet_SetPreferenceSetting WHERE RecStatus = 'T' AND RecordState = 'U') 

		   --INSERT INTO @vDataSet_SetPreferenceDept
		   --(
		   --    RowID,
		   --    PreferenceSettingRID,
		   --    DeptRID,
		   --    DeptCode,
		   --    IsView,
		   --    RecStatus,
		   --    UpdBy,
		   --    UpdDT,
		   --    CrtBy,
		   --    CrtTimestamp,
		   --    RecordState
		   --)
		   --SELECT 
		   --pd.RowID,
		   --pd.PreferenceSettingRID,
		   --pd.DeptRID,
		   --pd.DeptCode,
		   --pd.IsView,
		   --'T',
		   --dssps.UpdBy,
		   --dssps.UpdDT,
		   --pd.CrtBy,
		   --pd.CrtTimestamp,
		   --'U'
		   --FROM 
		   --@vDataSet_SetPreferenceSetting dssps
		   --INNER JOIN dbo.PreferenceDept pd ON dssps.RowID = pd.PreferenceSettingRID 
		   --WHERE pd.RecStatus = 'A'
		   End
		    
			SET @sJson = ''
		 SELECT @sJson =
		( SELECT  RowID, 
		          PreferenceCd, 
			      ParentCd, 
			      PreferenceLevel,
			      Dislike, 
			      IsTextInput,
		          AcceptMultiple,
			      IsOthers,
			      CName,
			      EName,
			      SeqNo,
		          RecStatus,
		          CrtTimestamp,
		          UpdDT,
			      UpdBy,
			      CrtBy,
				  IsOption,
		          RecordState
				  FROM @vDataSet_SetPreferenceSetting 
				  FOR JSON PATH, INCLUDE_NULL_VALUES)
				 
						

                INSERT INTO #sPreferenceSettingRID ( RowID )
				EXEC spa.SetPreferenceSetting @pBaseJson = @pBaseJson,         -- nvarchar(max)
				                              @pJSON = @sJson,                 -- nvarchar(max)
									          @pMainCompNo = @pMainCompNo,             -- int
									          @pIsReturnRID = 'Y',           -- char(1)
									          @pErrCode = @pErrCode OUTPUT, -- int
									          @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				IF @pErrCode > 0
				BEGIN
					RAISERROR(@pErrMsg, 16, 1);
				END;	
		END

		--IF EXISTS(SELECT 1 FROM @vDataSet_SetPreferenceDept pd)
		--BEGIN
		     
		--	 SET  @sPreferenceSettingRID = (SELECT TOP 1 (RowID)  FROM #sPreferenceSettingRID)
		--     UPDATE @vDataSet_SetPreferenceDept SET PreferenceSettingRID = @sPreferenceSettingRID

		--	 SET @sDeptJson = ''
		-- SELECT @sDeptJson =
		--( SELECT  RowID, 
		--	      PreferenceSettingRID, 
		--	      DeptRID, 
		--		  DeptCode,
		--          IsView,
		--	      RecStatus,
		--	      UpdBy, 
		--	      UpdDT,
		--	      CrtBy,
		--	      CrtTimestamp,
		--	      RecordState
		--		  FROM @vDataSet_SetPreferenceDept
		--		  FOR JSON PATH, INCLUDE_NULL_VALUES)

		--		EXEC spa.SetPreferenceDept @pBaseJson = @pBaseJson,         -- nvarchar(max)
		--		                           @pJSON = @sDeptJson,                 -- nvarchar(max)
		--							       @pMainCompNo = @pMainCompNo,             -- int
		--							       @pIsReturnRID = 'N',           -- char(1)
		--							       @pErrCode = @pErrCode OUTPUT, -- int
		--							       @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		--		IF @pErrCode > 0
		--		BEGIN
		--			RAISERROR(@pErrMsg, 16, 1);
		--		END;

		--END
		
    	-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			
			SELECT TOP 1 (RowID) AS RowID  FROM #sPreferenceSettingRID 
			ORDER BY RowID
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
		--SELECT @pErrMsg
		--PRINT @pErrMsg
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH


	IF OBJECT_ID('tempdb..#sPreferenceSettingRID') IS NOT NULL
        DROP TABLE #sPreferenceSettingRID;


END
GO
