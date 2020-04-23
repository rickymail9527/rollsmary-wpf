SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetForeignTour_V2]
(	
	@pXML		    XML,
	@pActionType	CHAR(1), -- I/U/D
	@pMainCompNo	INT,
	@pNonceToken	VARCHAR(64), 
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
	    @sThisTableName			VARCHAR(50) = 'mForeignTour', -- For RowID
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
	    @sRuningIndex			INT = 1,
	    @sRowID					BIGINT = 0,
	    @sDocHandle				INT
	        
	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	)
	        
	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	    
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	--  mForeignTour
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #sDataSet
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID bigint,wCompNo int,wCageCodeIn varchar(14),wDate date,wForeignTourNo varchar(20),
	                wTourType varchar(10),wGameSite varchar(30),wStartDate date,wAgentCodeIn varchar(14),wRemark nvarchar(1000),
	                wUpdBy bigint,wUpdDt datetime2(7),wStatus char(1),wTerminatedDateTime datetime2(7)
	)
	    
	-- better don't put everything within try, for example
	-- getting mSysTable value
	-- getting currency, period, mCompany ...
	    
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
	
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END
	        
	    IF @pActionType = 'I' BEGIN
			-- Set RowID by Sequence
			--Get ForeignTourNo
			DECLARE @sForeignTourNo VARCHAR(20),
					@sCompNo		INT,
					@sLocationGrp	VARCHAR(15) = '',
					@sType			VARCHAR(8) = 'F_TOURNO'
			SELECT TOP 1 @sForeignTourNo = wForeignTourNo,
							@sCompNo = wCompNo
			FROM #sDataSet
			SELECT TOP 1 @sLocationGrp = wLocationGrp 
			FROM [dbo].[mCompany] 
			WHERE wCompNo = @sCompNo

			UPDATE #sDataSet SET RowID = 0;
			SELECT @sRecCount = COUNT(*) FROM #sDataSet
			WHILE @sRuningIndex <= @sRecCount BEGIN
				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

				EXEC dbo.spaGetAutoGenRefNo -1,@sLocationGrp,@sType,@sForeignTourNo OUTPUT 
				print @sForeignTourNo
				SET @sForeignTourNo = CONCAT(@sForeignTourNo,'#')	
				IF (SELECT COUNT(RowID) FROM [dbo].[mForeignTour] WHERE wForeignTourNo = @sForeignTourNo) > 0
				BEGIN
				SET @pErrCode = 1;
				RAISERROR ('Tour No Exists', 16, 1)
				END
				UPDATE #sDataSet SET RowID = @sRowID,wForeignTourNo = @sForeignTourNo WHERE wRowNum = @sRuningIndex
		
	            SET @sRuningIndex = @sRuningIndex + 1;
			END    		        
				
			-- MAIN Logic here, example here is inserting dataset to mForeignTour
			INSERT INTO 
				[dbo].[mForeignTour](RowID,wCompNo,wCageCodeIn,wDate,wForeignTourNo,
	                wTourType,wGameSite,wStartDate,wAgentCodeIn,wRemark,
	                wUpdBy,wUpdDt,wStatus,wTerminatedDateTime)
			SELECT
	            -- Can use dbo.fnGetAllFieldNameInTable('mForeignTour','','N','N','N','') to get below string
				RowID,wCompNo,wCageCodeIn,wDate,wForeignTourNo,
	                wTourType,wGameSite,wStartDate,wAgentCodeIn,wRemark,
	                wUpdBy,wUpdDt,wStatus,wTerminatedDateTime
			FROM
				#sDataSet
	    END
	    ELSE IF @pActionType = 'U' BEGIN
	        -- Comment field(s) not allow to update
	        -- For exmaple Here, wCashChip & wNNChip is not allowed to update
			UPDATE 
				t
	        SET
	            -- Can use dbo.fnGetAllFieldNameInTable('mForeignTour','','N','N','Y','tmp') to get below string
				wCompNo = tmp.wCompNo,wCageCodeIn = tmp.wCageCodeIn,wDate = tmp.wDate,wForeignTourNo = tmp.wForeignTourNo,wTourType = tmp.wTourType,
	            wGameSite = tmp.wGameSite,wStartDate = tmp.wStartDate,wAgentCodeIn = tmp.wAgentCodeIn,wRemark = tmp.wRemark,wUpdBy = tmp.wUpdBy,
	            wUpdDt = tmp.wUpdDt,wStatus = tmp.wStatus,wTerminatedDateTime = tmp.wTerminatedDateTime
	        FROM
	            [dbo].[mForeignTour] t 
	        INNER JOIN
	            #sDataSet tmp ON t.RowID = tmp.RowID
	    END
	    ELSE IF @pActionType = 'D' BEGIN
	        --DELETE [dbo].[mForeignTour] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        -- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	        SET @pErrCode = 1;
			RAISERROR ('Deleted operation is not allowed', 16, 1);
	    END
	
		-- Return RowID affected
		SELECT
	        RowID = RowID
	    FROM
	        #sDataSet
	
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
	        
	    -- Write Log
	  	EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
	
	EXEC sp_xml_removedocument @sDocHandle
END
GO
