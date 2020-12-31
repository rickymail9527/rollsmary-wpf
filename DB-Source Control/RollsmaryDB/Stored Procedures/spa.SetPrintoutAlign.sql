SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPrintoutAlign]
	-- exec [spq].[GetPrintoutAlignLst] -1,'SUNCITY',-1, '', 'vwIOUtran'
	@pPrintoutAlignXML	AS XML,	
	@pMainCompNo		INT,
	@pErrCode			INT = 0 OUTPUT,	
	@pErrMsg			AS NVARCHAR(200) OUTPUT
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sDocHandle		 INT;
	DECLARE @sBeginTranCount INT = 0;

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pPrintoutAlignXML;
	DECLARE  @tbl TABLE(        
		RowID				bigint		NULL,
		wCompGroupID		varchar(30) NULL,
		wCompNo				int			NULL,
		wCageCodeIn			VARCHAR(14) NULL,
		wLineGrp			varchar(10) NULL,
		wTableName			varchar(50) NULL,
		wFieldName			varchar(50)	NULL,
		wLeft				int         NULL,
		wTop				int			NULL,
		wIsHeader			char(1)		NULL,
		wWidth				int			NULL,
		wHeight				int			NULL,
		wFontSize			int			NULL,
		wConverter			varchar(50)	NULL,
		wConverterParam		varchar(50)	NULL,
		wStringFormat		varchar(20)	NULL
	);
	DECLARE
		@sRowID				bigint,
		@sCompGroupID		varchar(30),
		@sCompNo			int,
		@sCageCodeIn		VARCHAR(14),
		@sLineGrp			varchar(10),
		@sTableName			varchar(50),
		@sFieldName			varchar(50),
		@sLeft				int,
		@sTop				int,
		@sIsHeader			char(1),
		@sWidth				int,
		@sHeight			int,
		@sFontSize			int,
		@sConverter			varchar(50),
		@sConverterParam	varchar(50),
		@sStringFormat		varchar(20);
	BEGIN TRY

		SET @pErrMsg = 'OK';
		SET @sBeginTranCount = @@trancount;
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
		INSERT INTO @tbl(RowID, wCompGroupID, wCompNo, wCageCodeIn, wLineGrp, wTableName, wFieldName, wLeft, wTop, wIsHeader, wWidth, wHeight, wFontSize, wConverter, wConverterParam, wStringFormat)
			    (SELECT	 RowID, wCompGroupID, wCompNo, wCageCodeIn, wLineGrp, wTableName, wFieldName, wLeft, wTop, wIsHeader, wWidth, wHeight, wFontSize, wConverter, wConverterParam, wStringFormat
				FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
				WITH (RowID bigint,wCompGroupID varchar(30),wCompNo INT, wCageCodeIn VARCHAR(14),wLineGrp varchar(10), wTableName varchar(50), wFieldName varchar(50),wLeft int, wTop int, wIsHeader char(1)
				,wWidth int,wHeight	int,wFontSize int,wConverter varchar(50),wConverterParam varchar(50),wStringFormat varchar(20))
		);
		DECLARE cur CURSOR
		FOR SELECT RowID, wCompGroupID, wCompNo, wCageCodeIn, wLineGrp, wTableName, wFieldName, wLeft, wTop, wIsHeader, wWidth, wHeight, wFontSize, wConverter, wConverterParam, wStringFormat FROM @tbl
			OPEN cur
				FETCH NEXT FROM cur INTO @sRowID, @sCompGroupID, @sCompNo, @sCageCodeIn, @sLineGrp, @sTableName, @sFieldName, @sLeft, @sTop, @sIsHeader, @sWidth, @sHeight, @sFontSize, @sConverter, @sConverterParam, @sStringFormat
				WHILE @@FETCH_STATUS = 0
				BEGIN
					IF @sRowID > 0 -- UPDATE
					BEGIN
						UPDATE [dbo].[mPrintoutAlign] SET wCompGroupID = @sCompGroupID, wCompNo = @sCompNo, wCageCodeIn = @sCageCodeIn, wLineGrp = @sLineGrp
							, wTableName = @sTableName, wFieldName = @sFieldName, wLeft = @sLeft
							, wTop = @sTop, wIsHeader = @sIsHeader, wWidth = @sWidth
							, wHeight = @sHeight, wFontSize = @sFontSize, wConverter = @sConverter
							, wConverterParam = @sConverterParam, wStringFormat = @sStringFormat
						WHERE RowID = @sRowID
					END
					ELSE IF @sRowID = -1 -- ADD NEW
					BEGIN
						INSERT INTO [dbo].[mPrintoutAlign](wCompGroupID, wCompNo, wCageCodeIn, wLineGrp, wTableName, wFieldName, wLeft, wTop, wIsHeader, wWidth, wHeight, wFontSize, wConverter, wConverterParam, wStringFormat)
							VALUES(@sCompGroupID, @sCompNo, @sCageCodeIn, @sLineGrp, @sTableName, @sFieldName, @sLeft, @sTop, @sIsHeader, @sWidth, @sHeight, @sFontSize, @sConverter, @sConverterParam, @sStringFormat)
						-- 判断是否存在默认的坐标，如果不存在，则插入一条默认的坐标
						IF NOT EXISTS (SELECT * FROM [dbo].[mPrintoutAlign] WHERE wTableName = @sTableName AND wCompNo = -1 AND wCageCodeIn = '' AND wFieldName = @sFieldName) BEGIN
							INSERT INTO [dbo].[mPrintoutAlign](wCompGroupID, wCompNo, wCageCodeIn, wLineGrp, wTableName, wFieldName, wLeft, wTop, wIsHeader, wWidth, wHeight, wFontSize, wConverter, wConverterParam, wStringFormat)
							VALUES(@sCompGroupID, -1, '', @sLineGrp, @sTableName, @sFieldName, @sLeft, @sTop, @sIsHeader, @sWidth, @sHeight, @sFontSize, @sConverter, @sConverterParam, @sStringFormat)
						END
					END
					FETCH NEXT FROM cur INTO @sRowID, @sCompGroupID, @sCompNo, @sCageCodeIn, @sLineGrp, @sTableName, @sFieldName, @sLeft, @sTop, @sIsHeader, @sWidth, @sHeight, @sFontSize, @sConverter, @sConverterParam, @sStringFormat
				END
			CLOSE cur;
		DEALLOCATE cur;
		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	        COMMIT
			SELECT @pErrMsg = 'OK'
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
	        
	    -- Write Log
	  	EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
	EXEC sp_xml_removedocument @sDocHandle
END
GO
