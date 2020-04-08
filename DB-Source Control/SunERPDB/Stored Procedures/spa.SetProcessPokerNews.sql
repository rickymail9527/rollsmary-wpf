SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessPokerNews]
/*
*/
(
    @pPokerNewsInfoXML			XML,
	@pPokerNewsContentInfoXML		XML,
	@pPokerNewsGroupInfoXML	XML,
    @pMainCompNo			INT,
    @pNonceToken			VARCHAR(64), 
    @pErrCode				INT = 0 OUTPUT,
    @pErrMsg				NVARCHAR(200) OUTPUT

)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
        @sThisTableName			VARCHAR(50) = 'PokerNews', -- For RowID
    	@sBeginTranCount		INT = 0,
        @sRecCount				INT = 0,
        @sRuningIndex			INT = 1,
        @sRowID					BIGINT = 0,
        @sPokerNewsDocHandle		INT,
		@sPokerNewsContentDocHandle		INT,
		@sPokerNewsGroupDocHandle		INT,
		@sPokerNewsXMLStr					XML,
		@sPokerNewsContentXMLStr			XML,
		@sPokerNewsGroupXMLStr		XML,
		@sRefRID					bigint,
		@sRefContentRID					bigint,
		@sNow						DATETIME2 = dbo.fnUTC8Now()

	 DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )

		--SELECT RowID from @sReturnRowID
		--RETURN 

	EXEC sp_xml_preparedocument @sPokerNewsDocHandle OUTPUT, @pPokerNewsInfoXML
	IF @pPokerNewsContentInfoXML IS NOT NULL
		EXEC sp_xml_preparedocument @sPokerNewsContentDocHandle OUTPUT, @pPokerNewsContentInfoXML
	IF @pPokerNewsGroupInfoXML IS NOT NULL
		EXEC sp_xml_preparedocument @sPokerNewsGroupDocHandle OUTPUT, @pPokerNewsGroupInfoXML
	-- 
	SELECT
		RowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
		#sDataSetPokerNews
	FROM OPENXML (@sPokerNewsDocHandle, 'DataSet/Record', 1)
	WITH (
        RowID       BIGINT,    
		PokerTranRID BIGINT, 
        EffectDT	DATETIME2(7),
		ExpireDT	DATETIME2(7),
		PrivacyView	VARCHAR(10),
        PrivacyViewData NVARCHAR(4000),
        NewsDT	    DATETIME2(7),
        IsPinTop    CHAR(1),
        RecStatus   CHAR(1),
        UpdBy		BIGINT,
        UpdDT		DATETIME2(7),
        CrtBy		BIGINT,
        CrtTimestamp DATETIME2,
		RecordState VARCHAR(1)
	)

	IF @pPokerNewsContentInfoXML IS NOT NULL
		SELECT
			RowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
			*
		INTO
			#sDataSetPokerNewsContent
		FROM OPENXML (@sPokerNewsContentDocHandle, 'DataSet/Record', 1)
	WITH (
        RowID        BIGINT,    
		PokerNewsRID BIGINT, 
        Lang	     VARCHAR(10),
		Title	     NVARCHAR(100),
		Subtitle    NVARCHAR(200),
		Details		 NVARCHAR(MAX),
        IsDefault	 CHAR(1),
        RecStatus	 CHAR(1),
        UpdBy		 BIGINT,
        UpdDT        DATETIME2(7),       
        CrtBy		 BIGINT,
        CrtTimestamp DATETIME2(7),
		RecordState VARCHAR(1)
		)

	IF @pPokerNewsGroupInfoXML IS NOT NULL
		SELECT
			RowNum = ROW_NUMBER() OVER(ORDER BY PokerNewsRID), 
			*
		INTO
			#sDataSetPokerNewsGroup
		FROM OPENXML (@sPokerNewsGroupDocHandle, 'DataSet/Record', 1)
		WITH (
		    RowID              BIGINT,
            PokerNewsRID       BIGINT,    
	     	[Group]            VARCHAR(20), 
		    RecordState        VARCHAR(1)
		)


	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END


		SELECT @sPokerNewsXMLStr = (
			SELECT  RowID  AS RowID,    
		            PokerTranRID AS PokerTranRID, 
                    EffectDT AS EffectDT,
		            ExpireDT AS ExpireDT,
		            PrivacyView AS PrivacyView,
                    PrivacyViewData AS PrivacyViewData,
                    NewsDT AS NewsDT,
                    IsPinTop AS IsPinTop,
                    RecStatus AS RecStatus,
                    UpdBy AS UpdBy,
                    UpdDT AS UpdDT,
                    CrtBy AS CrtBy,
                    CrtTimestamp AS CrtTimestamp,
		            RecordState AS RecordState
			FROM #sDataSetPokerNews s
			FOR XML RAW('Record'),
				ROOT('DataSet')
			)
				
		EXEC [spa].[SetPokerNews] @sPokerNewsXMLStr, @pMainCompNo,0, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT, @sRefRID OUTPUT

		--SELECT @sXMLStr,@sRefRID,@pActionType, @pMainCompNo, @pNonceToken, @pErrCode,@pErrMsg

		UPDATE #sDataSetPokerNews SET RowID = @sRefRID
		
		IF @pPokerNewsContentInfoXML IS NOT NULL
		BEGIN
			SELECT @sPokerNewsContentXMLStr = (
				SELECT  RowID AS RowID,    
		                @sRefRID AS PokerNewsRID, 
                        Lang AS Lang,
	                   	Title AS Title,
		                Subtitle AS Subtitle,
		                Details AS Details,
                        IsDefault AS IsDefault,
                        RecStatus AS RecStatus,
                        UpdBy AS UpdBy,
                        UpdDT AS UpdDT,       
                        CrtBy AS CrtBy,
                        CrtTimestamp AS CrtTimestamp,
		                RecordState AS RecordState 
				FROM #sDataSetPokerNewsContent s
				FOR XML RAW('Record'),
					ROOT('DataSet')
				)
				
			EXEC [spa].[SetPokerNewsContent] @sPokerNewsContentXMLStr, @pMainCompNo,0, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT,@sRefContentRID OUTPUT
		END
		--SELECT @sAgentMDInfoXMLStr,@pActionType, @pMainCompNo, @pNonceToken, @pErrCode,@pErrMsg

		IF @pPokerNewsGroupInfoXML IS NOT NULL
		BEGIN
			SELECT @sPokerNewsGroupXMLStr  = (
				SELECT RowID,
				       @sRefRID AS PokerNewsRID,    
		               [Group] AS [RecGroup], 
		               RecordState AS RecordState
				FROM #sDataSetPokerNewsGroup s
				FOR XML RAW('Record'),
					ROOT('DataSet')
				)
				
			EXEC [spa].[SetPokerNewsGroup] @sPokerNewsGroupXMLStr, @pMainCompNo,0, @pNonceToken, @pErrCode OUTPUT, @pErrMsg OUTPUT
		END

			IF @pPokerNewsContentInfoXML IS NOT NULL
		BEGIN
           SELECT @sRefContentRID
		END 

		IF @pPokerNewsContentInfoXML IS NULL
		BEGIN
		   SELECT @sRefRID
		END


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
		
        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
            ROLLBACK;
		END
        
      
    END CATCH

	EXEC sp_xml_removedocument @sPokerNewsDocHandle
	IF @pPokerNewsContentInfoXML IS NOT NULL
		EXEC sp_xml_removedocument @sPokerNewsContentDocHandle
	IF @pPokerNewsGroupInfoXML IS NOT NULL
		EXEC sp_xml_removedocument @sPokerNewsGroupDocHandle
END
GO
