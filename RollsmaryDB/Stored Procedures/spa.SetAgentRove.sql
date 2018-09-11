SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****33- mAgentRove ****/
	 CREATE PROCEDURE [spa].[SetAgentRove]
	(
	    @pXML		    XML,
	    @pActionType	CHAR(1), -- I/U/D
	    @pMainCompNo	INT,
	    @pNonceToken	VARCHAR(64), 
	    @pErrCode		INT = 0 OUTPUT,
	    @pErrMsg		NVARCHAR(200) OUTPUT,
		@pReturnRID		BIGINT OUTPUT
	)
	AS
	BEGIN
		SET NOCOUNT ON;
		DECLARE
	        @sThisTableName			VARCHAR(50) = 'mAgentRove', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )
	    --SELECT * FROM @sReturnRowID RETURN    
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	    
	    --  mAgentRove
	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,wCompNo int,wCageCodeIn varchar(14),wAgentCodeIn varchar(14),wAgentCode nvarchar(20),
	                    wAgentCode_Old nvarchar(20),wAgentCode_Display nvarchar(30),wType varchar(10),wCFirstName nvarchar(10),wCLastName nvarchar(10),
	                    wEFirstName varchar(20),wELastName varchar(20),wSex char(1),wBirthDate date,wBirthPlace varchar(3),
	                    wIDType varchar(10),wIDTypeRemark nvarchar(30),wIDNo varchar(30),wIDExpiryDate date,wAddress nvarchar(200),
	                    wTel varchar(50),wOccupation varchar(10),wOccupationRemark nvarchar(50),wProfessional nvarchar(30),wNationality varchar(3),
	                    wCreateDate date,wStatus char(1),wUpdBy BIGINT,wUpdDt datetime2(7),wIDIssuedCountry varchar(3)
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
				UPDATE #sDataSet SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataSet
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					
					UPDATE #sDataSet SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
	                SET @sRuningIndex = @sRuningIndex + 1;
				END    		        
				
				-- MAIN Logic here, example here is inserting dataset to mAgentRove
				INSERT INTO 
					[dbo].[mAgentRove](RowID,wCompNo,wCageCodeIn,wAgentCodeIn,wAgentCode,
	                    wAgentCode_Old,wAgentCode_Display,wType,wCFirstName,wCLastName,
	                    wEFirstName,wELastName,wSex,wBirthDate,wBirthPlace,
	                    wIDType,wIDTypeRemark,wIDNo,wIDExpiryDate,wAddress,
	                    wTel,wOccupation,wOccupationRemark,wProfessional,wNationality,
	                    wCreateDate,wStatus,wUpdBy,wUpdDt,wIDIssuedCountry)
				SELECT
	            	-- Can use dbo.fnGetAllFieldNameInTable('mAgentRove','','N','N','N','') to get below string
					RowID,wCompNo,wCageCodeIn,wAgentCodeIn,wAgentCode,
	                    wAgentCode_Old,wAgentCode_Display,wType,wCFirstName,wCLastName,
	                    wEFirstName,wELastName,wSex,wBirthDate,wBirthPlace,
	                    wIDType,wIDTypeRemark,wIDNo,wIDExpiryDate,wAddress,
	                    wTel,wOccupation,wOccupationRemark,wProfessional,wNationality,
	                    wCreateDate,wStatus,wUpdBy,wUpdDt,wIDIssuedCountry
				FROM
					#sDataSet
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					ar
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('mAgentRove','','N','N','Y','tmp') to get below string
	wCompNo = tmp.wCompNo,wCageCodeIn = tmp.wCageCodeIn,wAgentCodeIn = tmp.wAgentCodeIn,wAgentCode = tmp.wAgentCode,wAgentCode_Old = tmp.wAgentCode_Old,
	                    wAgentCode_Display = tmp.wAgentCode_Display,wType = tmp.wType,wCFirstName = tmp.wCFirstName,wCLastName = tmp.wCLastName,wEFirstName = tmp.wEFirstName,
	                    wELastName = tmp.wELastName,wSex = tmp.wSex,wBirthDate = tmp.wBirthDate,wBirthPlace = tmp.wBirthPlace,wIDType = tmp.wIDType,
	                    wIDTypeRemark = tmp.wIDTypeRemark,wIDNo = tmp.wIDNo,wIDExpiryDate = tmp.wIDExpiryDate,wAddress = tmp.wAddress,wTel = tmp.wTel,
	                    wOccupation = tmp.wOccupation,wOccupationRemark = tmp.wOccupationRemark,wProfessional = tmp.wProfessional,wNationality = tmp.wNationality,wCreateDate = tmp.wCreateDate,
	                    wStatus = tmp.wStatus,wUpdBy = tmp.wUpdBy,wUpdDt = tmp.wUpdDt,wIDIssuedCountry = tmp.wIDIssuedCountry
	            FROM
	            	[dbo].[mAgentRove] ar 
	            INNER JOIN
	            	#sDataSet tmp ON ar.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	DELETE [dbo].[mAgentRove] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	   --         SET @pErrCode = 1;
				--RAISERROR ('Deleted operation is not allowed', 16, 1);
	        END
	
			-- Return RowID affected
			SELECT TOP 1 @pReturnRID = RowID
				FROM #sDataSet;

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
