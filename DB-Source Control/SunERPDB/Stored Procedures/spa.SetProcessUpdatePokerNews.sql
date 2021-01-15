SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessUpdatePokerNews]
(
    @pPokerNewsInfoXML			XML,
	@pPokerNewsContentInfoXML	XML,
	@pPokerNewsGroupInfoXML		XML,
	@pUpdBy						BIGINT, 
    @pMainCompNo				INT,
	@pTestMode					INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken				VARCHAR(64), 
    @pErrCode					INT = 0 OUTPUT,
    @pErrMsg					NVARCHAR(200) OUTPUT
)
AS
	SET NOCOUNT ON;
	DECLARE
        @sThisTableName			VARCHAR(50) = 'PokerNews', -- For RowID
    	@sBeginTranCount		    INT = 0,
        @sRecCount				    INT = 0,
        @sRuningIndex		        INT = 1,
        @sRowID					    BIGINT = 0,
        @sPokerNewsDocHandle		INT,
		@sPokerNewsContentDocHandle	INT,
		@sPokerNewsGroupDocHandle	INT,
		@sPokerNewsXMLStr			XML,
		@sPokerNewsContentXMLStr	XML,
		@sPokerNewsGroupXMLStr		XML,
		@sRefRID					bigint,
		@sRefContentRID				bigint,
		@sNow						DATETIME2 = dbo.fnUTC8Now(),
		@sLoopStart		            INT=1,
	    @sProcessXML				XML,
		@sFileData					VARBINARY(max),
		@sDocRowID					BIGINT,
		@sBase64String				VARCHAR(max);
				

	 DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
	
		CREATE TABLE #tempPokerNews(
			PokerNewsRID BIGINT,
			PokerTranRID  BIGINT,
			RecStatus VARCHAR(1),
			EffectDT DATETIME2(7),
            ExpireDT DATETIME2(7),
			PrivacyView  VARCHAR(10),
			PrivacyViewData NVARCHAR(4000),
			NewsDT DATETIME2(7),
			IsPinTop CHAR(1)					
		)


	IF @pPokerNewsInfoXML IS NOT NULL
    BEGIN
	
        INSERT INTO #tempPokerNews
        (
            PokerNewsRID,
			PokerTranRID,
			RecStatus,
            EffectDT,
            ExpireDT,
            PrivacyView,
            PrivacyViewData,
            NewsDT,
            IsPinTop
        )             
        SELECT T.tmp.value('@PokerNewsRID', 'BIGINT') AS PokerNewsRID,
			   T.tmp.value('@PokerTranRID', 'BIGINT') AS PokerTranRID,
			   T.tmp.value('@RecStatus', 'varchar(1)') AS RecStatus,
               T.tmp.value('@EffectDT', 'datetime2(7)') AS EffectDT,
               T.tmp.value('@ExpireDT', 'datetime2(7)') AS ExpireDT,
               T.tmp.value('@PrivacyView', 'VARCHAR(10)') AS PrivacyView,
               T.tmp.value('@PrivacyViewData', 'NVARCHAR(4000)') AS PrivacyViewData,
               T.tmp.value('@NewsDT', 'datetime2(7)') AS NewsDT,
               T.tmp.value('@IsPinTop', 'char(1)') AS IsPinTop
        FROM @pPokerNewsInfoXML.nodes('/DataSet/Record') AS T(tmp);
    END;
	

		CREATE TABLE #tempPokerNewsContent(
			RowNum				BIGINT IDENTITY(1,1) PRIMARY KEY,
			PokerNewsContentRID BIGINT,
			PokerNewsRID BIGINT,
			Lang	  VARCHAR(10),
            Title     NVARCHAR(200),
			Subtitle  NVARCHAR(200),
			Details	  NVARCHAR(MAX),
			IsDefault CHAR(1),			
			Photo varchar(max)							
		)

	IF @pPokerNewsContentInfoXML IS NOT NULL
    BEGIN
	
        INSERT INTO #tempPokerNewsContent
        (			 
            PokerNewsContentRID,
			PokerNewsRID,
            Lang,
            Title,
            Subtitle,
			Details,
            IsDefault,
            Photo
        )                  
        SELECT T.tmp.value('@PokerNewsContentRID', 'BIGINT') AS PokerNewsContentRID,
			   T.tmp.value('@PokerNewsRID', 'BIGINT') AS PokerNewsRID,
               T.tmp.value('@Lang', 'varchar(10)') AS Lang,
               T.tmp.value('@Title', 'nvarchar(200)') AS Title,
               T.tmp.value('@Subtitle', 'nvarchar(200)') AS Subtitle,
			   T.tmp.value('@Details', 'nvarchar(max)') AS Details,
               T.tmp.value('@IsDefault', 'char(1)') AS IsDefault,
               T.tmp.value('@Photo', 'varchar(max)') AS Photo            
        FROM @pPokerNewsContentInfoXML.nodes('/DataSet/Record') AS T(tmp);
    END;

	
		CREATE TABLE #tempPokerNewsGroup(
			PokerNewsGroupRID BIGINT,
			PokerNewsRID BIGINT,
            RecGroup NVARCHAR(200),
			RecordState VARCHAR(1)				
		)

		
	IF @pPokerNewsGroupInfoXML IS NOT NULL
    BEGIN	
        INSERT INTO #tempPokerNewsGroup
        (
            PokerNewsGroupRID,
            PokerNewsRID,
            RecGroup,
            RecordState
        )                 
        SELECT T.tmp.value('@PokerNewsGroupRID', 'BIGINT') AS PokerNewsGroupRID,
               T.tmp.value('@PokerNewsRID', 'BIGINT') AS PokerNewsRID,
               T.tmp.value('@RecGroup', 'VARCHAR(200)') AS RecGroup,
               T.tmp.value('@RecordState', 'varchar(1)') AS RecordState             
        FROM @pPokerNewsGroupInfoXML.nodes('/DataSet/Record') AS T(tmp);
    END;


	

	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END		
						
				;WITH cteSetPokerNewsXML AS (
					SELECT tmp.PokerNewsRID AS RowID,
                           tmp.PokerTranRID,
                           tmp.EffectDT,
                           tmp.ExpireDT,
                           tmp.PrivacyView,
                           tmp.PrivacyViewData,
                           tmp.NewsDT,
                           tmp.IsPinTop,
						   tmp.RecStatus AS RecStatus,
						   @pUpdBy AS UpdBy,
						   @sNow AS UpdDT,
						   @pUpdBy AS CrtBy,
						   @sNow AS CrtTimestamp,
						   CASE WHEN tmp.PokerNewsRID=0 THEN 'I' ELSE 'U' END AS RecordState
					FROM #tempPokerNews tmp
				)			
				 SELECT @sPokerNewsXMLStr = (
					SELECT  s.RowID,
                            s.PokerTranRID,
                            s.EffectDT  AS EffectDT,
                            s.ExpireDT AS ExpireDT,
                            s.PrivacyView,
                            s.PrivacyViewData,
                            s.NewsDT,
                            s.IsPinTop,
                            s.RecStatus,
                            s.UpdBy,
                            s.UpdDT,
                            s.CrtBy,
                            s.CrtTimestamp,
                            s.RecordState
					FROM cteSetPokerNewsXML s
					FOR XML RAW('Record'),
						ROOT('DataSet')
			)



			

           DECLARE @sSetPokerNewsRID BIGINT;
           EXEC spa.SetPokerNews @pXML = @sPokerNewsXMLStr,                 -- xml
                                 @pMainCompNo = @pMainCompNo,             -- int
                                 @pTestMode = 0,               -- int
                                 @pNonceToken = '',            -- varchar(64)
                                 @pErrCode = @pErrCode OUTPUT, -- int
                                 @pErrMsg = @pErrMsg OUTPUT,   -- nvarchar(200)
                                 @pRowID = @sSetPokerNewsRID OUTPUT      -- bigint
   
		
		;WITH ctePokerNewsGroup AS (
				SELECT	0 AS RowID,
						 @sSetPokerNewsRID  AS PokerNewsRID,
						tmppng.RecGroup,	
						'I' AS RecordState
				FROM #tempPokerNewsGroup tmppng 
				LEFT JOIN dbo.PokerNewsGroup  png ON png.PokerNewsRID=tmppng.PokerNewsRID AND png.RecGroup = tmppng.RecGroup AND png.RecStatus='A' 
				WHERE png.RecGroup IS NULL
				UNION ALL
                 SELECT png.RowID AS RowID,
						png.PokerNewsRID,
						png.RecGroup,	
						'D' AS RecordState
				 FROM dbo.PokerNewsGroup  png 
				 LEFT JOIN #tempPokerNewsGroup tmppng  ON  png.PokerNewsRID=tmppng.PokerNewsRID  AND png.RecGroup = tmppng.RecGroup			
				 WHERE png.RecGroup IS NOT NULL AND tmppng.RecGroup IS NULL AND png.PokerNewsRID=@sSetPokerNewsRID AND png.RecStatus='A'  
			
		)

		SELECT @sPokerNewsGroupXMLStr = (
					SELECT  s.RowID,
                            s.PokerNewsRID,
                            s.RecGroup,
                            s.RecordState
					FROM ctePokerNewsGroup s
					FOR XML RAW('Record'),
						ROOT('DataSet')
				)


	
		EXEC spa.SetPokerNewsGroup @pXML = @sPokerNewsGroupXMLStr,                 -- xml
		                           @pMainCompNo = @pMainCompNo,             -- int
		                           @pTestMode = 0,               -- int
		                           @pNonceToken = '',            -- varchar(64)
		                           @pErrCode = @pErrCode OUTPUT, -- int
		                           @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)	


	   SET @sLoopStart = 1;
        WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #tempPokerNewsContent))
        BEGIN



	;WITH cteSetPokerNewsContentXML AS (
					SELECT tmppnc.PokerNewsContentRID AS RowID,
						   @sSetPokerNewsRID AS PokerNewsRID,
                           tmppnc.Lang,
                           tmppnc.Title,
                           tmppnc.Subtitle,
						   tmppnc.Details,
                           tmppnc.IsDefault,
						   tmppn.RecStatus AS RecStatus,
                           @pUpdBy AS UpdBy,
						   @sNow AS UpdDT,
						   @pUpdBy AS CrtBy,
						   @sNow AS CrtTimestamp,
						   CASE WHEN tmppnc.PokerNewsContentRID=0 THEN 'I' ELSE 'U' END AS RecordState
					FROM #tempPokerNewsContent tmppnc
					LEFT JOIN #tempPokerNews tmppn ON tmppn.PokerNewsRID = tmppnc.PokerNewsRID
					WHERE tmppnc.RowNum=@sLoopStart
	)
	 SELECT @sPokerNewsContentXMLStr = (
					SELECT  s.RowID,
                            s.PokerNewsRID,
                            s.Lang,
                            s.Title,
                            s.Subtitle,
                            s.Details,
                            s.IsDefault,
                            s.RecStatus,
                            s.UpdBy,
                            s.UpdDT,
                            s.CrtBy,
                            s.CrtTimestamp,
                            s.RecordState
					FROM cteSetPokerNewsContentXML s
					FOR XML RAW('Record'),
						ROOT('DataSet')
				)
  
	
	   DECLARE  @sPokerNewsContentRID BIGINT;
	   EXEC spa.SetPokerNewsContent @pXML = @sPokerNewsContentXMLStr,                 -- xml
	                                @pMainCompNo = @pMainCompNo,             -- int
	                                @pTestMode = 0,               -- int
	                                @pNonceToken = '',            -- varchar(64)
	                                @pErrCode = @pErrCode OUTPUT, -- int
	                                @pErrMsg = @pErrMsg OUTPUT,   -- nvarchar(200)
	                                @pRowID = @sPokerNewsContentRID OUTPUT      -- bigint
	 

	IF (SELECT temppnc.Photo FROM #tempPokerNewsContent temppnc WHERE temppnc.RowNum=@sLoopStart)IS NOT NULL  BEGIN    	

			SET @sBase64String=	(SELECT temppnc.Photo FROM #tempPokerNewsContent temppnc WHERE temppnc.RowNum=@sLoopStart)
			SET @sFileData=    ( SELECT CAST(N'' AS xml).value('xs:base64Binary(sql:variable("@sBase64String"))', 'varbinary(max)'))
			 
			IF @sFileData<>(SELECT FileData  FROM SUNERP_Doc.dbo.Document 	WHERE  RefRID=@sPokerNewsContentRID  AND DocType='BANNER' AND Category='POKERNEWS' AND RefTable='PokerNewsContent' AND RecStatus='A') OR
						   (SELECT FileData  FROM SUNERP_Doc.dbo.Document 	WHERE  RefRID=@sPokerNewsContentRID  AND DocType='BANNER' AND Category='POKERNEWS' AND RefTable='PokerNewsContent' AND RecStatus='A')  IS NULL BEGIN

																		
					set @sProcessXML = 
											(
												SELECT RowID = 0,
													   CompNo = @pMainCompNo,
													   CageCodeIn = '',
													   RefTable = 'PokerNewsContent',
													   RefRID = @sPokerNewsContentRID, 
													   FileDataStreamID =NULL,
													   DocName = N'BANNER',
													   DocExt = '.png',
													   DocType = 'BANNER',
													   Category = 'POKERNEWS', 
													   DocDesc = '', 
													   RecStatus = 'A', 
													   @pUpdBy AS UpdBy, 
													   @sNow AS UpdDt, 
													   SysRemark = '', 
													   UUID = '', 
													   SizeType = 'O' 
												FROM #tempPokerNewsContent tmppnc 
												WHERE tmppnc.RowNum=@sLoopStart
												 FOR XML RAW('Record'), ROOT('DataSet')
											);
		   			

								EXEC [spa].[SetDocument] @pXML = @sProcessXML,         -- xml
														 @pActionType = 'I',           -- char(1)
														 @pMainCompNo = @pMainCompNo,  -- int
														 @pFile = @sFileData,                -- varbinary(max)
														 @pFromRollex = 'N',            -- char(1)
														 @pNonceToken = '',            -- varchar(64)
														 @pErrCode = @pErrCode OUTPUT, -- int
														 @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)									 									 
	  			 END 

		END
      

		SET @sLoopStart=@sLoopStart+1
	    END
			


		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
			IF @pTestMode=0 BEGIN        
    			COMMIT
			END ELSE BEGIN
				ROLLBACK 
			END        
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
		
        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
            ROLLBACK;
		END
        
      
    END CATCH

	


GO
