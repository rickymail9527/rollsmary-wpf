SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	 CREATE PROCEDURE [spa].[SetEAgentMDCompInfo]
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
	        @sThisTableName			VARCHAR(50) = 'AgentMDCompInfo', -- For RowID
	    	@sBeginTranCount		INT = 0,
	        @sRecCount				INT = 0,
	        @sRuningIndex			INT = 1,
	        @sRowID					BIGINT = 0,
	        @sDocHandle				INT,
		    @sLoopStart				INT = 1
	        
	    DECLARE @sReturnRowID TABLE (
	    	RowID		BIGINT
	    )

		--SELECT RowID from @sReturnRowID
		--RETURN 
		/*
			RowID,
		    wRefRID,
		    wWorkInfo,
		    wPosition,
		    wCompName,
		    wIsListed,
		    wListedNo,
		    wCompNationality,
		    wCompScale,
			wEstablishment,
			wCompType,
			wBusiness,
			wCompAsset,
			wHasAssetCert,
			wNationality,
			wProvinceCode,
			wCityCode,
			wCountyCode,
			wStreetCode,
			wHouse,
			wBuilding,
			wFloor,
			wBlock,
			wPostCode,
			wBusinessType,
			wBusinessCategory,
			wUpdBy,
			wUpdDt,
			wDialCode,
			wTel,
			RecordState

		*/
	        
	    SET @sBeginTranCount = @@trancount;
	    SELECT @pErrCode = 0, @pErrMsg = '';
	    
	    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	    SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	    INTO
	    	#sDataSet_SetEAgentMDCompInfo
	    FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
		WITH (
			RowID bigint,
		    wRefRID bigint,
		    wWorkInfo nvarchar(30),
		    wPosition nvarchar(30),
		    wCompName nvarchar(50),
		    wIsListed char(1),
		    wListedNo varchar(10),
		    wCompNationality varchar(3),
		    wCompScale varchar(30),
			wEstablishment varchar(4),
			wCompType varchar(30),
			wBusiness varchar(30),
			wCompAsset varchar(30),
			wHasAssetCert char(1),
			wNationality varchar(3),
			wProvinceCode varchar(14),
			wCityCode varchar(14),
			wCountyCode varchar(14),
			wStreetCode nvarchar(54),
			wHouse nvarchar(50),
			wBuilding nvarchar(50),
			wFloor nvarchar(15),
			wBlock nvarchar(30),
			wPostCode varchar(30),
			wBusinessType NVARCHAR(10),
			wBusinessCategory NVARCHAR(50),
			wUpdBy BIGINT,
			wUpdDt datetime2(7),
			wDialCode VARCHAR(5),
			wTel VARCHAR(20),
			wCountryCode VARCHAR(14),
			wStatus CHAR(1),
			wRemark NVARCHAR(4000),
			wRegisteredFund numeric(18, 4),
			RecordState VARCHAR(1)
	    )

	    -- better don't put everything within try, for example
	    -- getting mSysTable value
	    -- getting currency, period, mCompany ...
	    
	    BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END

			        
				SET @sLoopStart = 1
				WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sDataSet_SetEAgentMDCompInfo))
				BEGIN

			    IF (SELECT RecordState FROM #sDataSet_SetEAgentMDCompInfo WHERE wRowNum = @sLoopStart) = 'I' BEGIN

		        EXEC SUNERP.spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT		

			    INSERT INTO 
					[SUNERP].[dbo].[AgentMDCompInfo](
						RowID,
						RefRID,
						WorkInfo,
						Position,
						CompName,
						IsListed,
						ListedNo,
						CompNationality,
						CompScale,
						Establishment,
						CompType,
						Business,
						CompAsset,
						HasAssetCert,
						Nationality,
						ProvinceCode,
						CityCode,
						CountyCode,
						StreetAddr,
						HouseAddr,
						BuildingAddr,
						FloorAddr,
						BlockAddr,
						PostCode,
						BusinessType,
						BusinessCategory,
						UpdBy,
			            UpdDt,
			            DialCode,
			            Tel,
						CountryCode,
						RecStatus,
						Remark,
		             	RegisteredFund
						)
				SELECT
	            		@sRowID,
						wRefRID,
						wWorkInfo,
						wPosition,
						wCompName,
						wIsListed,
						wListedNo,
						wCompNationality,
						wCompScale,
						wEstablishment,
						wCompType,
						wBusiness,
						wCompAsset,
						wHasAssetCert,
						wNationality,
						wProvinceCode,
						wCityCode,
						wCountyCode,
						wStreetCode,
						wHouse,
						wBuilding,
						wFloor,
						wBlock,
						wPostCode,
						wBusinessType,
						wBusinessCategory,
						wUpdBy,
			            wUpdDt,
			            wDialCode,
			            wTel,
						wCountryCode,
						wStatus,
						wRemark,
			            wRegisteredFund
				FROM
					#sDataSet_SetEAgentMDCompInfo am
				WHERE 
					wRowNum = @sLoopStart
	        END

			ELSE IF (SELECT RecordState FROM #sDataSet_SetEAgentMDCompInfo where wRowNum = @sLoopStart) = 'U' BEGIN

			UPDATE 
					am
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('mCurrency','','N','N','Y','tmp') to get below string
						RefRID = tmp.wRefRID,
						WorkInfo = tmp.wWorkInfo,
						Position = tmp.wPosition,
						CompName = tmp.wCompName,
						IsListed = tmp.wIsListed,
						ListedNo = tmp.wListedNo,
						CompNationality = tmp.wCompNationality,
						CompScale = tmp.wCompScale,
						Establishment = tmp.wEstablishment,
						CompType = tmp.wCompType,
						Business = tmp.wBusiness,
						CompAsset = tmp.wCompAsset,
						HasAssetCert = tmp.wHasAssetCert,
						Nationality = tmp.wNationality,
						ProvinceCode = tmp.wProvinceCode,
						CityCode = tmp.wCityCode,
						CountyCode = tmp.wCountyCode,
						StreetAddr = tmp.wStreetCode,
						HouseAddr = tmp.wHouse,
						BuildingAddr = tmp.wBuilding,
						FloorAddr = tmp.wFloor,
						BlockAddr = tmp.wBlock,
						PostCode = tmp.wPostCode,
						BusinessType = tmp.wBusinessType,
						BusinessCategory = tmp.wBusinessCategory,
						UpdBy = tmp.wUpdBy,
			            UpdDt = tmp.wUpdDt,
			            DialCode = tmp.wDialCode,
			            Tel = tmp.wTel,
						CountryCode = tmp.wCountryCode,
						Remark = tmp.wRemark,
			            RegisteredFund = tmp.wRegisteredFund
	            FROM
	            	[SUNERP].[dbo].[AgentMDCompInfo] am
	            INNER JOIN
	            	#sDataSet_SetEAgentMDCompInfo tmp ON am.RowID = tmp.RowID AND wRowNum = @sLoopStart

                END
			    ELSE IF (SELECT RecordState FROM #sDataSet_SetEAgentMDCompInfo where wRowNum = @sLoopStart) = 'D' BEGIN

			    UPDATE 
					am
	            SET
	            	RecStatus = 'T'
	            FROM
	            	[SUNERP].[dbo].[AgentMDCompInfo] am
	            INNER JOIN
	            	#sDataSet_SetEAgentMDCompInfo tmp ON am.RowID = tmp.RowID AND wRowNum = @sLoopStart

				END

				Set @sLoopStart = @sLoopStart + 1
	
			END

	        /*IF @pActionType = 'I' BEGIN
				-- Set RowID by Sequence   		        
				UPDATE #sDataSet_SetEAgentMDCompInfo SET RowID = 0;
				SELECT @sRecCount = COUNT(*) FROM #sDataSet_SetEAgentMDCompInfo;
				SET @sRuningIndex = 1 ;
				WHILE @sRuningIndex <= @sRecCount BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT

					UPDATE #sDataSet_SetEAgentMDCompInfo SET RowID = @sRowID WHERE wRowNum = @sRuningIndex
					SET @sRuningIndex = @sRuningIndex + 1;
				END 
				-- MAIN Logic here, example here is inserting dataset to mCurrency
				INSERT INTO 
					[dbo].[eAgentMDCompInfo](
						RowID,
						wRefRID,
						wWorkInfo,
						wPosition,
						wCompName,
						wIsListed,
						wListedNo,
						wCompNationality,
						wCompScale,
						wEstablishment,
						wCompType,
						wBusiness,
						wCompAsset,
						wHasAssetCert,
						wNationality,
						wProvinceCode,
						wCityCode,
						wCountyCode,
						wStreetCode,
						wHouse,
						wBuilding,
						wFloor,
						wBlock,
						wPostCode,
						wBusinessType,
						wBusinessCategory
						)
				SELECT
	            		RowID,
						wRefRID,
						wWorkInfo,
						wPosition,
						wCompName,
						wIsListed,
						wListedNo,
						wCompNationality,
						wCompScale,
						wEstablishment,
						wCompType,
						wBusiness,
						wCompAsset,
						wHasAssetCert,
						wNationality,
						wProvinceCode,
						wCityCode,
						wCountyCode,
						wStreetCode,
						wHouse,
						wBuilding,
						wFloor,
						wBlock,
						wPostCode,
						wBusinessType,
						wBusinessCategory
				FROM
					#sDataSet_SetEAgentMDCompInfo am
	        END
	        ELSE IF @pActionType = 'U' BEGIN
	        	-- Comment field(s) not allow to update
	        	-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				UPDATE 
					am
	            SET
	            	-- Can use dbo.fnGetAllFieldNameInTable('mCurrency','','N','N','Y','tmp') to get below string
						wRefRID = tmp.wRefRID,
						wWorkInfo = tmp.wWorkInfo,
						wPosition = tmp.wPosition,
						wCompName = tmp.wCompName,
						wIsListed = tmp.wIsListed,
						wListedNo = tmp.wListedNo,
						wCompNationality = tmp.wCompNationality,
						wCompScale = tmp.wCompScale,
						wEstablishment = tmp.wEstablishment,
						wCompType = tmp.wCompType,
						wBusiness = tmp.wBusiness,
						wCompAsset = tmp.wCompAsset,
						wHasAssetCert = tmp.wHasAssetCert,
						wNationality = tmp.wNationality,
						wProvinceCode = tmp.wProvinceCode,
						wCityCode = tmp.wCityCode,
						wCountyCode = tmp.wCountyCode,
						wStreetCode = tmp.wStreetCode,
						wHouse = tmp.wHouse,
						wBuilding = tmp.wBuilding,
						wFloor = tmp.wFloor,
						wBlock = tmp.wBlock,
						wPostCode = tmp.wPostCode,
						wBusinessType = tmp.wBusinessType,
						wBusinessCategory = tmp.wBusinessCategory
	            FROM
	            	[dbo].[eAgentMDCompInfo] am
	            INNER JOIN
	            	#sDataSet_SetEAgentMDCompInfo tmp ON am.RowID = tmp.RowID
	        END
	        ELSE IF @pActionType = 'D' BEGIN
	        	--DELETE [dbo].[mDepartment] WHERE RowID IN (SELECT RowID FROM #sDataSet_setDepartment);
	        	-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
	            --SET @pErrCode = 1;
				--RAISERROR ('Deleted operation is not allowed', 16, 1);

				SET @pErrCode = 0;
	        END
	     */
			-- Return RowID affected
			--SELECT
	  --      	RowID = RowID
	  --      FROM
	  --      	#sDataSet_setDepartment
	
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
	
	    EXEC sp_xml_removedocument @sDocHandle;

		IF OBJECT_ID('tempdb..#sDataSet_SetEAgentMDCompInfo') IS NOT NULL 
			DROP TABLE #sDataSet_SetEAgentMDCompInfo
	END
GO
