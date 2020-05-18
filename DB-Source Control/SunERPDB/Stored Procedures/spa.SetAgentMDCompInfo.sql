SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetAgentMDCompInfo]
(
	@pXML		    XML,
	@pTelXML		XML,
	@pMainCompNo	INT,
	@pUpdBy			BIGINT,
	@pNonceToken	VARCHAR(64), 
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE
	    @sThisTableName			VARCHAR(50) = 'AgentMDCompInfo', -- For RowID
		@sUpdDt					DATETIME2 = dbo.fnUTC8Now(),
		@sTotalCompRecords		INT = 0,
	    @sBeginTranCount		INT = 0,
	    @sRowID					BIGINT = 0,
	    @sDocHandle				INT,
		@sTelDocHandle			INT,
		@sLoopStart				INT = 1,
		@sAgentMDTelXMLStr		XML
	        
	--DECLARE @sReturnRowID TABLE (
	--    RowID		BIGINT
	--)

	--SELECT RowID from @sReturnRowID
	--RETURN 
	/*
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
		RecordState

	*/
	        
	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	    
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	EXEC sp_xml_preparedocument @sTelDocHandle OUTPUT, @pTelXML

	SELECT
	    RowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #sDataSet_SetAgentMDCompInfo
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID bigint,
		RefRID bigint,
		WorkInfo nvarchar(30),
		Position nvarchar(30),
		CompName nvarchar(50),
		IsListed char(1),
		ListedNo varchar(10),
		CompNationality varchar(3),
		CompScale varchar(30),
		Establishment varchar(4),
		CompType varchar(30),
		Business varchar(30),
		CompAsset varchar(30),
		HasAssetCert char(1),
		Nationality varchar(3),
		ProvinceCode varchar(14),
		CityCode varchar(14),
		CountyCode varchar(14),
		StreetAddr nvarchar(54),
		HouseAddr nvarchar(50),
		BuildingAddr nvarchar(50),
		FloorAddr nvarchar(15),
		BlockAddr nvarchar(30),
		PostCode varchar(30),
		BusinessType NVARCHAR(10),
		BusinessCategory NVARCHAR(50),
		UpdBy BIGINT,
		UpdDt datetime2(7),
		DialCode VARCHAR(5),
		Tel VARCHAR(20),
		CountryCode VARCHAR(14),
		RecStatus CHAR(1),
		Remark NVARCHAR(4000),
		RegisteredFund numeric(18, 4),
		RecordState CHAR(1)
	)

	SELECT
	    RowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #sDataSet_SetAgentMDTel
	FROM OPENXML (@sTelDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID bigint,
		RefRID bigint,
		RecType VARCHAR(10),
		DialCode varchar(5),
		Tel nvarchar(20),
		Seq int,
		CountryCode char(3),
		Relation varchar(15),
		RecStatus CHAR(1),
		RecordState CHAR(1)
	)

	-- better don't put everything within try, for example
	-- getting mSysTable value
	-- getting currency, period, mCompany ...
	SELECT @sTotalCompRecords = COUNT(1) FROM #sDataSet_SetAgentMDCompInfo
	BEGIN TRY
		-- Try to make the transaction scope as small as possible to reduce locking
	
	    IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

			        
		SET @sLoopStart = 1
		WHILE (@sLoopStart <= @sTotalCompRecords)
		BEGIN
			DECLARE @sTmpRowID BIGINT, @sRecordState CHAR(1) 
			SELECT 
				@sTmpRowID = RowID, @sRecordState = RecordState 
			FROM 
				#sDataSet_SetAgentMDCompInfo 
			WHERE RowNum = @sLoopStart

			IF @sRecordState = 'I' BEGIN

				EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT		

				INSERT INTO 
					[dbo].[AgentMDCompInfo](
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
						@pUpdBy,
						@sUpdDt,
						DialCode,
						Tel,
						CountryCode,
						RecStatus,
						Remark,
						RegisteredFund
				FROM
					#sDataSet_SetAgentMDCompInfo am
				WHERE 
					RowNum = @sLoopStart
	
				UPDATE
					#sDataSet_SetAgentMDTel
				SET
					RefRID = @sRowID
				WHERE
					RefRID = @sTmpRowID
			END

			ELSE IF @sRecordState = 'U' BEGIN
			UPDATE 
					am
				SET
					-- Can use dbo.fnGetAllFieldNameInTable('mCurrency','','N','N','Y','tmp') to get below string
						RefRID = tmp.RefRID,
						WorkInfo = tmp.WorkInfo,
						Position = tmp.Position,
						CompName = tmp.CompName,
						IsListed = tmp.IsListed,
						ListedNo = tmp.ListedNo,
						CompNationality = tmp.CompNationality,
						CompScale = tmp.CompScale,
						Establishment = tmp.Establishment,
						CompType = tmp.CompType,
						Business = tmp.Business,
						CompAsset = tmp.CompAsset,
						HasAssetCert = tmp.HasAssetCert,
						Nationality = tmp.Nationality,
						ProvinceCode = tmp.ProvinceCode,
						CityCode = tmp.CityCode,
						CountyCode = tmp.CountyCode,
						StreetAddr = tmp.StreetAddr,
						HouseAddr = tmp.HouseAddr,
						BuildingAddr = tmp.BuildingAddr,
						FloorAddr = tmp.FloorAddr,
						BlockAddr = tmp.BlockAddr,
						PostCode = tmp.PostCode,
						BusinessType = tmp.BusinessType,
						BusinessCategory = tmp.BusinessCategory,
						UpdBy = tmp.UpdBy,
						UpdDt = tmp.UpdDt,
						DialCode = tmp.DialCode,
						Tel = tmp.Tel,
						CountryCode = tmp.CountryCode,
						Remark = tmp.Remark,
						RegisteredFund = tmp.RegisteredFund
				FROM
					[dbo].[AgentMDCompInfo] am
				INNER JOIN
					#sDataSet_SetAgentMDCompInfo tmp ON am.RowID = tmp.RowID
				WHERE 
					RowNum = @sLoopStart
			END
			ELSE IF @sRecordState = 'D' BEGIN
				UPDATE 
					am
				SET
					RecStatus = 'T',
					UpdBy = @pUpdBy,
					UpdDt = @sUpdDt
				FROM
					[dbo].[AgentMDCompInfo] am
				INNER JOIN
					#sDataSet_SetAgentMDCompInfo tmp ON am.RowID = tmp.RowID
				WHERE
					RowNum = @sLoopStart

				UPDATE 
					am
				SET
					RecStatus = 'T',
					UpdBy = @pUpdBy,
					UpdDt = @sUpdDt
				FROM
					[dbo].[AgentMDTel] am
				WHERE
					am.RefRID = @sTmpRowID
				END

				Set @sLoopStart = @sLoopStart + 1
	
			END

		UPDATE
			ct
		SET
			ct.RecStatus = 'T',
			UpdBy = @pUpdBy,
			UpdDt = @sUpdDt
		FROM
			[dbo].[AgentMDTel] ct 
		INNER JOIN
	        #sDataSet_SetAgentMDTel tmp ON ct.RowID = tmp.RowID AND ct.RefRID = tmp.RefRID
		WHERE
			tmp.RefRID = @sTmpRowID
		AND
			tmp.RecordState = 'D'


		SELECT @sAgentMDTelXMLStr = (SELECT 
			t.*
		FROM
			#sDataSet_SetAgentMDTel t
		INNER JOIN
			dbo.AgentMDCompInfo c
		ON
			t.RefRID = c.RowID
		WHERE
			RecordState IN ('I', 'U')
		AND
			c.RecStatus = 'A'
		FOR XML RAW('Record'),
					ROOT('DataSet')	
			)

		IF @sAgentMDTelXMLStr IS NOT NULL
			EXEC spa.SetAgentMDTel @pXML = @sAgentMDTelXMLStr,                 -- xml
								   @pMainCompNo = @pMainCompNo,             -- int
								   @pUpdBy = @pUpdBy,                  -- bigint
								   @pNonceToken = @pNonceToken,            -- varchar(64)
								   @pErrCode = @pErrCode OUTPUT, -- int
								   @pErrMsg = @pErrMsg OUTPUT,   -- nvarchar(200)
								   @pRtnTable = 'N'               -- char(1)
	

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
	  	EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
	
	EXEC sp_xml_removedocument @sDocHandle;
	EXEC sp_xml_removedocument @sTelDocHandle;

	IF OBJECT_ID('tempdb..#sDataSet_SetAgentMDCompInfo') IS NOT NULL 
		DROP TABLE #sDataSet_SetAgentMDCompInfo
	IF OBJECT_ID('tempdb..#sDataSet_SetAgentMDTel') IS NOT NULL 
		DROP TABLE #sDataSet_SetAgentMDTel
END
GO
