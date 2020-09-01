SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessPersonProfile]
/*
*/
(
    @pBaseJson		NVARCHAR(MAX),
	@pJson			NVARCHAR(MAX),
	@pExtJson      NVARCHAR(MAX),
    @pMainCompNo	INT,
	@pIsReturnRID	CHAR(1) = 'Y',
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT

)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
        @sThisTableName			VARCHAR(50) = 'PersonProfile', -- For RowID
    	@sBeginTranCount		INT = 0,
        @sRecCount				INT = 0,
        @sRuningIndex			INT = 1,
		@sJson				    NVARCHAR(MAX),
		@sExtJson				NVARCHAR(MAX),
		@sNow				    DATETIME2 = dbo.fnUTC8Now(),
		@sTestMode		        INT = 0,	
	    @sNonceToken            VARCHAR(64),
		@sPersonProfileRID      BIGINT; 
	 DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	 )

		--SELECT RowID from @sReturnRowID
		--RETURN 

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);

	DECLARE @vDataSet_SetPersonProfile  TABLE
    (
        RowID			    BIGINT, 
		CName		        NVARCHAR(50), 
		NickName		    NVARCHAR(50), 
		Sex		            CHAR(1), 
	    BirthDate           DATE,
	    Nationality         VARCHAR(3),
	    Education           NVARCHAR(50),
		BloodType		    VARCHAR(5), 
		Marriage	        NVARCHAR(100), 
		Mainhand		    VARCHAR(5), 
		PreferenceContact	NVARCHAR(200), 
		Height				INT, 
		Weight			    INT, 
		ShoeSize			INT, 
		ClotherSize			VARCHAR(30), 
		Measurements		NVARCHAR(200), 
		RecStatus		    CHAR(1), 
		UpdBy		        BIGINT, 
		UpdDT			    DATETIME2(7), 
		CrtBy			    BIGINT,
		CrtTimestamp        DATETIME2(7),
		RecordState         VARCHAR(1)
    );


    DECLARE @vDataSet_PersonProfileExt TABLE
    (
        RowID               BIGINT,
	    PersonProfileRID    BIGINT,
	    ExtType             VARCHAR(30),
		ItemCode            NVARCHAR(200),
    	ExtValue            NVARCHAR(200),
		RecStatus           CHAR(1),
		UpdBy               BIGINT,
		UpdDt               DATETIME2(7),
		CrtBy               BIGINT,
		CrtTimestamp        DATETIME2(7),
		RecordState         VARCHAR(1)
    );


	CREATE TABLE #sPersonProfileRID (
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
		INSERT INTO @vDataSet_SetPersonProfile
		(
			 RowID, 
		     CName, 
			 NickName, 
		     Sex, 
			 BirthDate,
			 Nationality,
			 Education,
			 BloodType, 
			 Marriage, 
			 Mainhand, 
			 PreferenceContact, 
			 Height, 
			 Weight, 
			 ShoeSize, 
			 ClotherSize, 
			 Measurements, 
			 RecStatus, 
			 UpdBy, 
			 UpdDT, 
			 CrtBy,
			 CrtTimestamp,
			 RecordState
		)   
		SELECT RowID, 
		       CName, 
			   NickName, 
		       Sex, 
			   BirthDate,
			   Nationality,
			   Education,
			   BloodType, 
			   Marriage, 
			   Mainhand, 
			   PreferenceContact, 
			   Height, 
			   Weight, 
			   ShoeSize, 
			   ClotherSize, 
			   Measurements, 
			   RecStatus, 
			   UpdBy, 
			   UpdDT, 
			   CrtBy,
			   CrtTimestamp,
			   RecordState
		FROM OPENJSON(@pJSON)
			WITH
			(
			RowID			   BIGINT  '$.RowID',
			NickName           NVARCHAR(50) '$.NickName',
			CName              NVARCHAR(50) '$.CName',
			Sex	               CHAR(1) '$.Sex',
		    BirthDate          DATE '$.BirthDate',
			Nationality        Varchar(3) '$.Nationality',
			Education          Nvarchar(50)  '$.Education',
			BloodType		   VARCHAR(5) '$.BloodType', 
			Marriage           NVARCHAR(100) '$.Marriage',
			Mainhand	       VARCHAR(5) '$.Mainhand',
			Height			   INT '$.Height',
			PreferenceContact  NVARCHAR(200) '$.PreferenceContact',
			Weight			   INT '$.Weight',
			ShoeSize		   INT '$.ShoeSize',
			ClotherSize        VARCHAR(30) '$.ClotherSize',
			Measurements       NVARCHAR(200) '$.Measurements',
			RecStatus	       CHAR(1) '$.RecStatus',
			UpdBy		       BIGINT '$.UpdBy', 
			UpdDT              DATETIME2(7) '$.UpdDT',
			CrtBy			   BIGINT '$.CrtBy',
			CrtTimestamp       DATETIME2(7) '$.CrtTimestamp',
			RecordState		   VARCHAR(1) '$.RecordState'
			);
	END;


	IF @pExtJson <>'' BEGIN
		INSERT INTO @vDataSet_PersonProfileExt
		(
			    RowID,
			    PersonProfileRID,
			    ExtType,
				ItemCode,
			    ExtValue,
			    RecStatus,
			    UpdBy,
			    UpdDt,
			    CrtBy,
			    CrtTimestamp,
			    RecordState
		)   
		SELECT  RowID,
			    PersonProfileRID,
			    ExtType,
				ItemCode,
			    ExtValue,
			    RecStatus,
			    UpdBy,
			    UpdDt,
			    CrtBy,
			    CrtTimestamp,
			    RecordState
		 FROM OPENJSON(@pExtJson)
			WITH
			(
			RowID			    BIGINT  '$.RowID',
			PersonProfileRID    BIGINT '$.PersonProfileRID',
			ExtType             VARCHAR(30) '$.ExtType',
			ItemCode            NVARCHAR(200) '$.ItemCode', 
			ExtValue		    NVARCHAR(200) '$.ExtValue', 
			RecStatus           CHAR(1) '$.RecStatus',
			UpdBy	            BIGINT '$.UpdBy',
			UpdDt			    DATETIME2(7) '$.UpdDt',
			CrtBy               BIGINT '$.CrtBy',
			CrtTimestamp        DATETIME2(7) '$.CrtTimestamp',
			RecordState         VARCHAR(1) '$.RecordState'
			);
	END;
	 
	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		IF EXISTS(SELECT 1 FROM @vDataSet_SetPersonProfile dsspp)
		BEGIN
		     IF(EXISTS(SELECT 1 FROM @vDataSet_SetPersonProfile dsspp WHERE dsspp.RecStatus = 'T' AND dsspp.RecordState = 'U'))
			 BEGIN
		   INSERT INTO @vDataSet_PersonProfileExt
		   (
		       RowID,
			   PersonProfileRID,
			   ExtType,
			   ItemCode,
			   ExtValue,
			   RecStatus,
			   UpdBy,
			   UpdDt,
			   CrtBy,
			   CrtTimestamp,
			   RecordState
		   )
		   SELECT 
		   ppe.RowID,
		   ppe.PersonProfileRID,
		   ppe.ExtType,
		   ppe.ItemCode,
		   ppe.ExtValue,
		   'T',
		   dsspp.UpdBy,
		   dsspp.UpdDT,
		   ppe.CrtBy,
		   ppe.CrtTimestamp,
		   'U'
		   FROM 
		   @vDataSet_SetPersonProfile dsspp
		   INNER JOIN dbo.PersonProfileExt AS ppe ON dsspp.RowID = ppe.PersonProfileRID 
		   WHERE ppe.RecStatus = 'A'
		   End
		    
			SET @sJson = ''
		 SELECT @sJson =
		( SELECT  RowID, 
		          CName, 
			      NickName, 
		          Sex, 
				  BirthDate,
				  Nationality,
				  Education,
			      BloodType, 
			      Marriage, 
			      Mainhand, 
			      PreferenceContact, 
			      Height, 
			      Weight, 
			      ShoeSize, 
			      ClotherSize, 
			      Measurements, 
			      RecStatus, 
			      UpdBy, 
			      UpdDT, 
			      CrtBy,
			      CrtTimestamp,
			      RecordState 
				  FROM @vDataSet_SetPersonProfile 
				  FOR JSON PATH, INCLUDE_NULL_VALUES)
				 
						

                INSERT INTO #sPersonProfileRID ( RowID )
				EXEC spa.SetPersonProfile     @pBaseJson = @pBaseJson,         -- nvarchar(max)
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

		IF EXISTS(SELECT 1 FROM @vDataSet_PersonProfileExt dsppe)
		BEGIN
		     
			 SET  @sPersonProfileRID = (SELECT TOP 1 (RowID)  FROM #sPersonProfileRID)
		     UPDATE @vDataSet_PersonProfileExt SET PersonProfileRID = @sPersonProfileRID

			 SET @sExtJson = ''
		 SELECT @sExtJson =
		( SELECT  RowID,
			      PersonProfileRID,
			      ExtType,
				  ItemCode,
			      ExtValue,
			      RecStatus,
			      UpdBy,
			      UpdDt,
			      CrtBy,
			      CrtTimestamp,
			      RecordState
				  FROM @vDataSet_PersonProfileExt
				  FOR JSON PATH, INCLUDE_NULL_VALUES)

				EXEC spa.SetPersonProfileExt @pBaseJson = @pBaseJson,         -- nvarchar(max)
				                             @pJSON = @sExtJson,                 -- nvarchar(max)
									         @pMainCompNo = @pMainCompNo,             -- int
									         @pIsReturnRID = 'N',           -- char(1)
									         @pErrCode = @pErrCode OUTPUT, -- int
									         @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				IF @pErrCode > 0
				BEGIN
					RAISERROR(@pErrMsg, 16, 1);
				END;

		END
		
    	-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
			
			SELECT TOP 1 (RowID) AS RowID  FROM #sPersonProfileRID 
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


	IF OBJECT_ID('tempdb..#sPersonProfileRID') IS NOT NULL
        DROP TABLE #sPersonProfileRID;


END
GO
