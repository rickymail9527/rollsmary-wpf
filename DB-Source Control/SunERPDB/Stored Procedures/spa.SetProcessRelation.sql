SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessRelation]
/*
*/
(
    @pBaseJson		    NVARCHAR(MAX),
	@pJson	            NVARCHAR(MAX),
    @pMainCompNo	    INT,
	@pIsReturnRID	    CHAR(1) = 'Y',
    @pErrCode		    INT = 0 OUTPUT,
    @pErrMsg		    NVARCHAR(200) OUTPUT

)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
        @sThisTableName			VARCHAR(50) = 'RelationDtl', -- For RowID
    	@sBeginTranCount		INT = 0,
        @sRecCount				INT = 0,
        @sRuningIndex			INT = 1,
		@sJsonRelationDtl	    NVARCHAR(MAX),
		@sJsonRelation          NVARCHAR(MAX),
	    @sRelationRid           BIGINT = 0,
		@sNow				    DATETIME2 = dbo.fnUTC8Now(),
		@sTestMode		        INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test  -- added on 28/08/2019
	    @sNonceToken            VARCHAR(64); 

	DECLARE @sRelationJson NVARCHAR(max), 
			@sRelationDtlJson NVARCHAR(max),
			@sPersonProfileJson NVARCHAR(max),
			@sBaseJson NVARCHAR(max)
	
	SET @sBaseJson = (SELECT '0' AS TestMode, 
							 '' AS NonceToken
					FOR JSON PATH)

	 DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )

		--SELECT RowID from @sReturnRowID
		--RETURN 

	DECLARE @BaseJsonDataTable TABLE(
		TestMode INT, 
		NonceToken VARCHAR(64)
	);

	CREATE Table #tmpDataSet_SetRelationDtl (
			RowID BIGINT, 
			RelationRid BIGINT, 
			Relation VARCHAR(14),
			RefTable VARCHAR(20), 
			RefRid BIGINT,
			RecStatus CHAR(1),
			UpdBy BIGINT,
			UpdDT DATETIME2(7),
			CrtBy  BIGINT,
			CrtTimestamp DATETIME2(7),
			IsMaster  CHAR(1),
			RecordState VARCHAR(1)
	)

	CREATE Table #sDataSet_Relation(
			RowID BIGINT, 
			PreferenceRefTable VARCHAR(20),
			PreferenceRefRid BIGINT,
			Relation VARCHAR(14),
			RecStatus CHAR(1),
			UpdBy BIGINT,
			UpdDT DATETIME2(7),
			CrtBy BIGINT,
			CrtTimestamp DATETIME2(7),
			RecordState VARCHAR(1),
			PersonProfileRID BIGINT 
	)

	CREATE TABLE #sDataSet_RelationDtl
        (
            RowID BIGINT,
            RelationRid BIGINT,
            RefTable VARCHAR(20),
            RefRid BIGINT,
            RecStatus CHAR(1),
            UpdBy BIGINT,
            UpdDT DATETIME2(7),
            CrtBy BIGINT,
            CrtTimestamp DATETIME2(7),
			RecordState VARCHAR(1)
	);

	CREATE TABLE #sRtnSetRelation (
		RowID BIGINT,
		Relation VARCHAR(14)
	)

    CREATE TABLE #sRtn (
		RowID BIGINT
	)

	CREATE TABLE #sDataSet_PersonProfile
	(
	    RowID BIGINT,
	    CName NVARCHAR(50),
	    NickName NVARCHAR(50),
	    Sex CHAR(1),
	    BloodType VARCHAR(50),
	    Marriage NVARCHAR(100),
	    Mainhand VARCHAR(5),
	    PreferenceContact NVARCHAR(200),
	    Height INT,
	    Weight INT,
	    ShoeSize INT,
	    ClotherSize VARCHAR(30),
	    Measurements NVARCHAR(200),
	    RecStatus CHAR(1),
	    UpdBy BIGINT,
	    UpdDT DATETIME2(7),
	    CrtBy BIGINT,
	    CrtTimestamp DATETIME2(7),
	    BirthDate DATE,
	    Nationality VARCHAR(3),
	    Education NVARCHAR(50),
		RelationRID BIGINT,
		RecordState VARCHAR(1)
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

	IF @pJson <>''
	BEGIN
		INSERT INTO #tmpDataSet_SetRelationDtl
		(
			RowID, 
			RelationRid, 
			Relation,
			RefTable, 
			RefRid,
			RecStatus,
			UpdBy,
			UpdDT,
			CrtBy,
			CrtTimestamp,
			IsMaster,
			RecordState
		)   
		SELECT RowID, 
			   RelationRid, 
			   Relation,
			   RefTable, 
			   RefRid,
		       RecStatus,
			   UpdBy,
		       UpdDT,
			   CrtBy,
			   CrtTimestamp,
			   IsMaster,
		       RecordState
		FROM OPENJSON(@pJson) WITH
			(
			RowID			BIGINT '$.RowID',
			RelationRid     BIGINT '$.RelationRid',
			Relation        VARCHAR(14) '$.Relation',
			RefTable        VARCHAR(20) '$.RefTable',
			RefRid	        BIGINT '$.RefRid',
			RecStatus		CHAR(1) '$.RecStatus', 
			CrtTimestamp    DATETIME2(7) '$.CrtTimestamp',
			UpdDT			DATETIME2(7) '$.UpdDT',
			UpdBy			BIGINT '$.UpdBy',
			CrtBy			BIGINT '$.CrtBy',
			IsMaster        CHAR(1) '$.IsMaster',         
			RecordState		VARCHAR(1) '$.RecordState'
			);

		DECLARE @sMasterRelationRid BIGINT,
			@sPersonProfileRid BIGINT 

		--filter SELF already in RelationDtl
		UPDATE vdssrd
		SET vdssrd.RelationRid = rd.RelationRid
		FROM #tmpDataSet_SetRelationDtl AS vdssrd 
		INNER JOIN dbo.RelationDtl AS rd ON vdssrd.RefTable = rd.RefTable AND vdssrd.RefRid = rd.RefRid
		INNER JOIN dbo.Relation AS r ON vdssrd.Relation = r.Relation AND rd.RelationRid = r.RowID
		WHERE vdssrd.Relation = 'SELF' --AND vdssrd.RecordState = 'I' 

		SELECT TOP 1 @sMasterRelationRid = vdssrd.RelationRid
		FROM #tmpDataSet_SetRelationDtl AS vdssrd
		WHERE vdssrd.IsMaster = 'Y'

		--IF EXISTS(SELECT 1 FROM #sMasterRelation mr WHERE mr.RelationRID <> 0)
		--BEGIN
		--DELETE FROM @vDataSet_SetRelationDtl WHERE RecordState = 'I' AND ISNULL(RelationRid,0)<>0
		--End
	END;

	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		IF (@sMasterRelationRid = 0)  --如果無Relation Header 同時都唔會有person profile, 所以先新增person profile
		BEGIN
			;WITH cteAllAgentCust
			AS (SELECT 'mAgent' AS RefTable,
			       agent.RowID AS RefRid,
				   agent.wUpdBy AS UpdBy
			FROM #tmpDataSet_SetRelationDtl AS vdssrd
			INNER JOIN RollsMary.dbo.mAgent agent ON agent.RowID = vdssrd.RefRid 
				AND agent.wType = 'AUTH'
			    AND agent.wStatus <> 'T' 
			WHERE vdssrd.RefTable = 'mAgent' AND vdssrd.IsMaster = 'Y'
			      --AND agent.wAuthIdentity IN ( 'OWNER', 'BOSS', 'AUTH' )
			UNION
			SELECT 'Customer' AS RefTable,
			       cust.RowID AS RefRid,
				   cust.UpdBy
			FROM #tmpDataSet_SetRelationDtl AS vdssrd
			INNER JOIN dbo.Customer cust ON cust.RowID = vdssrd.RefRid AND cust.RecStatus <> 'T'
			WHERE vdssrd.RefTable = 'Customer' AND vdssrd.IsMaster = 'Y'
			), 
			cteInsertedAgentCust 
			AS (SELECT rd.RefTable,
			           rd.RefRid
				FROM #tmpDataSet_SetRelationDtl AS vdssrd
			    INNER JOIN dbo.RelationDtl rd ON rd.RefTable = vdssrd.RefTable AND rd.RefRid = vdssrd.RefRid
			    INNER JOIN dbo.Relation r
			            ON r.RowID = rd.RelationRid AND r.RecStatus <> 'T' AND r.Relation = 'SELF'
			    WHERE rd.RecStatus <> 'T')
			INSERT INTO #sDataSet_Relation
			(
				RowID, 
				PreferenceRefTable,
				PreferenceRefRid,
				Relation,
				RecStatus,
				UpdBy,
				UpdDT,
				CrtBy,
				CrtTimestamp,
				RecordState,
				PersonProfileRID
			)  
			SELECT 0 AS RowID, 
			   'PersonProfile' AS PreferenceRefTable,
			   vdssrd.RefRid AS PreferenceRefRid,
			   'SELF' AS Relation,
			   'A' AS RecStatus,
			   vdssrd.UpdBy,
			   @sNow AS UpdDT,
			   vdssrd.CrtBy,
			   @sNow AS CrtTimestamp,
			   'I' AS RecordState,
			   0
			FROM #tmpDataSet_SetRelationDtl AS vdssrd
			WHERE vdssrd.RelationRID = 0 AND vdssrd.IsMaster = 'Y'

			INSERT INTO #sDataSet_PersonProfile
			(
			    RowID,
			    CName,
			    NickName,
			    Sex,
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
			    BirthDate,
			    Nationality,
			    Education,
			    RelationRID,
				RecordState
			)
			SELECT 0,
				 CASE
				    WHEN vdssrd.RefTable = 'mAgent' THEN
				        ISNULL(agent.wCName, N'')
				    ELSE
				        cust.CustName
				END,
				CASE
				    WHEN vdssrd.RefTable = 'mAgent' THEN
				        ISNULL(agent.wNickName, N'')
				    ELSE
				        cust.NickName
				END,
				CASE
				    WHEN vdssrd.RefTable = 'mAgent' THEN
				        agent.wSex
				    ELSE
				        cust.Sex
				END,
				'',
				N'',
				'',
				N'',
				0,
				0,
				0,
				'',
				N'',
				'A',
				vdssrd.UpdBy,
				@sNow,
				vdssrd.CrtBy,
				@sNow,
				CASE
				    WHEN vdssrd.RefTable = 'mAgent' THEN
				        ISNULL(agent.wBirthDate, '')
				    ELSE
				        ISNULL(cust.BirthDate, '')
				END,
				CASE
				    WHEN vdssrd.RefTable = 'mAgent' THEN
				        ISNULL(agent.wNationality, '')
				    ELSE
				        ISNULL(cust.Nationality, '')
				END,
				N'',
				0,
				'I'
			FROM #tmpDataSet_SetRelationDtl AS vdssrd
			LEFT JOIN RollsMary.dbo.mAgent agent
			    ON vdssrd.RefTable = 'mAgent'
			       AND vdssrd.RefRid = agent.RowID
			LEFT JOIN dbo.Customer cust
			    ON vdssrd.RefTable = 'Customer'
			       AND vdssrd.RefRid = cust.RowID
			WHERE vdssrd.IsMaster = 'Y'

			INSERT INTO #sDataSet_RelationDtl
			(
			    RowID,
			    RelationRid,
			    RefTable,
			    RefRid,
			    RecStatus,
			    UpdBy,
			    UpdDT,
			    CrtBy,
			    CrtTimestamp,
				RecordState
			)
			SELECT 0 AS RowID,
			       RelationRid = vdssrd.RowID,
			       RefTable = vdssrd.RefTable,
			       RefRid = vdssrd.RefRid,
			       RecStatus = 'A',
			       vdssrd.UpdBy,
			       @sNow,
			       vdssrd.CrtBy,
			       @sNow,
				   'I'
			FROM #tmpDataSet_SetRelationDtl vdssrd

			EXEC spa.GetRowID @pMainCompNo, 'PersonProfile', @sPersonProfileRID OUTPUT;
			EXEC spa.GetRowID @pMainCompNo, 'Relation', @sRelationRID OUTPUT;

			SET @sMasterRelationRid = @sRelationRID

			UPDATE #sDataSet_Relation SET RowID = @sRelationRID, PersonProfileRID = @sPersonProfileRID

			UPDATE #sDataSet_PersonProfile SET RowID = @sPersonProfileRID, RelationRID = @sRelationRID

			UPDATE #sDataSet_RelationDtl SET RelationRid = @sRelationRID
		END
		ELSE BEGIN
			INSERT INTO #sDataSet_RelationDtl
			(
			    RowID,
			    RelationRid,
			    RefTable,
			    RefRid,
			    RecStatus,
			    UpdBy,
			    UpdDT,
			    CrtBy,
			    CrtTimestamp,
				RecordState
			)
			SELECT 0 AS RowID,
			       RelationRid = @sMasterRelationRid,
			       RefTable = vdssrd.RefTable,
			       RefRid = vdssrd.RefRid,
			       RecStatus = 'A',
			       vdssrd.UpdBy,
			       @sNow,
			       vdssrd.CrtBy,
			       @sNow,
				   'I'
			FROM #tmpDataSet_SetRelationDtl vdssrd
			WHERE vdssrd.IsMaster <> 'Y'
		END 

		--Term 非master 的relation Dtl, 如果佢本身有relation
		INSERT INTO #sDataSet_RelationDtl
		(
		    RowID,
		    RelationRid,
		    RefTable,
		    RefRid,
		    RecStatus,
		    UpdBy,
		    UpdDT,
		    CrtBy,
		    CrtTimestamp,
			RecordState
		)
		SELECT rd.RowID,
			rd.RelationRid,
		    rd.RefTable,
		    rd.RefRid,
		    'T',
		    rd.UpdBy,
		    rd.UpdDT,
		    rd.CrtBy,
		    rd.CrtTimestamp,
			'U'
		FROM #tmpDataSet_SetRelationDtl vdssrd
		INNER JOIN dbo.RelationDtl AS rd ON rd.RefTable = vdssrd.RefTable AND rd.RefRid = vdssrd.RefRid AND rd.RecStatus = 'A' AND rd.RelationRid <> @sMasterRelationRid
		INNER JOIN dbo.Relation AS r ON rd.RelationRid = r.RowID AND r.Relation = 'SELF' 
		WHERE vdssrd.IsMaster <> 'Y'

		SET @sPersonProfileJson = (
			SELECT sdspp.RowID AS RowID,
				sdspp.CName AS CName,
				sdspp.NickName AS NickName,
				sdspp.Sex AS Sex,
				sdspp.BloodType AS BloodType,
				sdspp.Marriage AS Marriage,
				sdspp.Mainhand AS Mainhand,
				sdspp.PreferenceContact AS PreferenceContact,
				sdspp.Height AS Height,
				sdspp.Weight AS Weight,
				sdspp.ShoeSize AS ShoeSize,
				sdspp.ClotherSize AS ClotherSize,
				sdspp.Measurements AS Measurements,
				sdspp.RecStatus AS RecStatus,
				sdspp.UpdBy AS UpdBy,
				sdspp.UpdDT AS UpdDT,
				sdspp.CrtBy AS CrtBy,
				sdspp.CrtTimestamp AS CrtTimestamp,
				sdspp.BirthDate AS BirthDate,
				sdspp.Nationality as Nationality,
				sdspp.Education AS Education,
				sdspp.RecordState AS RecordState
			FROM #sDataSet_PersonProfile AS sdspp
			FOR JSON PATH
		)

		EXEC sunerp.spa.SetPersonProfile @pBaseJson = @sBaseJson,             -- nvarchar(max)
		                                 @pJson = @sPersonProfileJson,                 -- nvarchar(max)
		                                 @pMainCompNo = @pMainCompNo,             -- int
		                                 @pIsReturnRID = 'N',           -- char(1)
		                                 @pErrCode = @pErrCode OUTPUT, -- int
		                                 @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

		SET @sRelationJson = (
			SELECT 
				sdsr.RowID AS RowID,
				sdsr.PreferenceRefTable AS PreferenceRefTable,
				sdsr.PreferenceRefRid AS PreferenceRefRid,
				sdsr.Relation AS Relation,
				sdsr.RecStatus AS RecStatus,
				sdsr.UpdBy AS UpdBy,
				sdsr.UpdDT AS UpdDT,
				sdsr.CrtBy AS CrtBy,
				sdsr.CrtTimestamp AS CrtTimestamp,
				sdsr.PersonProfileRID AS PersonProfileRID,
				sdsr.RecordState AS RecordState
			FROM #sDataSet_Relation AS sdsr
			FOR JSON PATH
		)

		EXEC sunerp.spa.SetRelation @pBaseJson = @sBaseJson,             -- nvarchar(max)
		                            @pJson = @sRelationJson,                 -- nvarchar(max)
		                            @pMainCompNo = @pMainCompNo,             -- int
		                            @pIsReturnRID = 'N',           -- char(1)
		                            @pErrCode = @pErrCode OUTPUT, -- int
		                            @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		
		SET @sRelationDtlJson = (
			SELECT 
				0 AS RowID,
				sdsrd.RelationRid AS RelationRid,
				sdsrd.RefTable AS RefTable,
				sdsrd.RefRid AS RefRid,
				sdsrd.RecStatus AS RecStatus,
				sdsrd.UpdBy AS UpdBy,
				sdsrd.UpdDT AS UpdDT,
				sdsrd.CrtBy AS CrtBy,
				sdsrd.CrtTimestamp AS CrtTimestamp,
				sdsrd.RecordState AS RecordState
			FROM #sDataSet_RelationDtl AS sdsrd
			FOR JSON PATH
		)

		--		SELECT * FROM #sDataSet_PersonProfile AS sdspp
		--SELECT * FROM #sDataSet_Relation AS sdsr
		--SELECT * FROM #sDataSet_RelationDtl AS sdsrd
		INSERT INTO #sRtn ( RowID )
		EXEC sunerp.spa.SetRelationDtl @pBaseJson = @sBaseJson,             -- nvarchar(max)
		                               @pJson = @sRelationDtlJson,                 -- nvarchar(max)
		                               @pMainCompNo = @pMainCompNo,             -- int
		                               @pIsReturnRID = 'Y',           -- char(1)
		                               @pErrCode = @pErrCode OUTPUT, -- int
		                               @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

		-- Return RowID affected
		IF (@pIsReturnRID = 'Y') BEGIN
		   
			SELECT TOP 1 (RowID) AS RowID  FROM #sRtn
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


	IF OBJECT_ID('tempdb..#sRelationRID') IS NOT NULL
        DROP TABLE #sRelationRID;

    IF OBJECT_ID('tempdb..#sRtn') IS NOT NULL
        DROP TABLE #sRtn;

	IF OBJECT_ID('tempdb..#sMasterRelation') IS NOT NULL
        DROP TABLE #sMasterRelation;



END
GO
