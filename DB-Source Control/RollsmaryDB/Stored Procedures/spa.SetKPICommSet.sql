SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spa].[SetKPICommSet]
	(
	@pXML XML,
	@pMainCompNo INT,
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
/*
	DECLARE @pxml XML, 
		@pErrCode INT, 
		@pErrMsg NVARCHAR(200);

	--SET @pXML = '<DataSet><Record RowID="1" wYear="2020" wMonth="01" wDeptRid="22" wGroupID="AGENT" wCommType="CASH" wLocation="macau" wType="A" wWinLossType="W" wCurrCode="HKD" wCommRate="123.000000" wStatus="Y" wUpdBy="1000000124" wUpdDt="2018-07-16 18:01:47.156160"  /></DataSet>'
	SET @pXML = '
			<DataSet>
			<Record RowID="0" wYear="2020" wMonth="01" wDeptRid="22" wGroupID="AGENT" wCommType="CASH" wLocation="macau" wType="A" wWinLossType="W" wCurrCode="HKD" wCommRate="1.000000" wStatus="A" wUpdBy="1000000124" wUpdDt="2018-07-26T10:01:43.1230000" />
			<Record RowID="0" wYear="2020" wMonth="02" wDeptRid="22" wGroupID="AGENT" wCommType="CASH" wLocation="macau" wType="A" wWinLossType="W" wCurrCode="CNY" wCommRate="1.000000" wStatus="A" wUpdBy="1000000124" wUpdDt="2018-07-26T10:01:43.1230000" />
			</DataSet>'
	
	EXEC [spa].[SetKPICommSet] @pxml,'I',10,@pErrCode,@pErrMsg


*/

	SET NOCOUNT ON;

	DECLARE @sThisTableName VARCHAR(50) = 'eKPICommSet', -- For RowID
		@sBeginTranCount INT = 0,
		@sRecCount INT = 0,
		@sLoopStart INT = 1,
		@sRowID BIGINT = 0,
		@sDocHandle INT,
		@sActionType CHAR(1),
		@sMDDeptRID BIGINT,
		@sNow DATETIME2 = dbo.fnUTC8Now(),
		@sUpdBy BIGINT;
	DECLARE @sReturnRowID TABLE (RowID BIGINT)
	--RETURN SELECT * from @sReturnRowID

	SET @sBeginTranCount = @@trancount;

	SELECT @pErrCode = 0,
		@pErrMsg = '';

	EXEC sp_xml_preparedocument @sDocHandle OUTPUT,
		@pXML

	 SELECT
	    	wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	        *
	INTO #sDataSet_KPICommSet
	FROM OPENXML(@sDocHandle, 'DataSet/Record', 1) WITH (
			RowID BIGINT,
			wYear varchar(4),
			wMonth varchar(2),
			wDeptRid bigint,
      		wGroupID VARCHAR(10),
			wCommType varchar(5),
			wLocation nvarchar(50),
			wType char(1),
			wWinLossType char(1),
			wCurrCode varchar(3),
			wCommRate numeric(18, 6),
			wStatus varchar(1),
			wUpdBy BIGINT,
			wUpdDt datetime2(7),
			wTeamLocation VARCHAR(50),
			wIsBossCustomer VARCHAR(1),
			RecordState VARCHAR(1)
	)

	DECLARE @sReplacedDataSetKeys TABLE (
		wYear varchar(4),
		wMonth varchar(2)
	)
	SELECT TOP 1 @sMDDeptRID = RowID FROM dbo.mDepartment WHERE wDeptCode_CRM = 'MD';
	SELECT TOP 1 @sUpdBy = wUpdBy FROM #sDataSet_KPICommSet WHERE RecordState = 'I'
	INSERT INTO
		@sReplacedDataSetKeys
	SELECT
		DISTINCT 
			wYear,
			wMonth
	FROM
		#sDataSet_KPICommSet WHERE RecordState = 'I'
	 BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
	        IF @sBeginTranCount = 0 BEGIN
	        	BEGIN TRAN
	        END

			UPDATE 
				ekcs
			SET 
				ekcs.wUpdBy = @sUpdBy,
				ekcs.wUpdDt = @sNow,
				ekcs.wStatus = 'T'
			FROM @sReplacedDataSetKeys AS sdskcs
			INNER JOIN dbo.eKPICommSet AS ekcs
				ON  ekcs.wYear = sdskcs.wYear
					AND ekcs.wMonth = sdskcs.wMonth
			WHERE ekcs.wStatus = 'A'

			IF EXISTS
			(
				SELECT 1
				FROM #sDataSet_KPICommSet AS sdskcs
				INNER JOIN dbo.eKPICommSet AS ekcs
					ON ekcs.wCommType = sdskcs.wCommType
					   AND ekcs.wCurrCode = sdskcs.wCurrCode
					   AND ekcs.wDeptRid = sdskcs.wDeptRid
					   AND ekcs.wGroupID = sdskcs.wGroupID
					   AND ekcs.wLocation = sdskcs.wLocation
					   AND ekcs.wType = sdskcs.wType
					   AND ekcs.wYear = sdskcs.wYear
					   AND ekcs.wMonth = sdskcs.wMonth
					   AND ekcs.wWinLossType = sdskcs.wWinLossType
					   AND ekcs.wTeamLocation = sdskcs.wTeamLocation
					   AND ekcs.wIsBossCustomer = sdskcs.wIsBossCustomer
				WHERE ekcs.wStatus = 'A'
					  AND sdskcs.RecordState = 'I'
			)
			BEGIN
				SET @pErrCode = 999;
				RAISERROR(N'資料已存在', 16, 1);
			END;
	        
			SET @sLoopStart = 1
			SET @sRecCount = (SELECT COUNT(*) FROM #sDataSet_KPICommSet);

			WHILE (@sLoopStart <= @sRecCount)
			BEGIN
				SELECT @sActionType  = RecordState FROM #sDataSet_KPICommSet WHERE wRowNum = @sLoopStart;
				 
				IF @sActionType = 'I' 
				BEGIN
					EXEC spa.GetRowId @pMainCompNo, @sThisTableName, @sRowID OUTPUT
					UPDATE #sDataSet_KPICommSet SET RowID = @sRowID, wUpdDt = @sNow, wDeptRid = @sMDDeptRID WHERE wRowNum = @sLoopStart

					INSERT INTO dbo.eKPICommSet
					(
					    RowID,
					    wYear,
					    wMonth,
					    wDeptRid,
					    wGroupID,
					    wCommType,
					    wLocation,
					    wType,
					    wWinLossType,
					    wCurrCode,
					    wCommRate,
					    wStatus,
					    wUpdBy,
					    wUpdDt,
						wTeamLocation,
						wIsBossCustomer
					)
					SELECT 
						   RowID ,
						   wYear ,
						   wMonth ,
						   wDeptRid,
						   wGroupID,
						   wCommType ,
						   wLocation ,
						   wType ,
						   wWinLossType ,
						   wCurrCode ,
						   wCommRate ,
						   wStatus ,
						   wUpdBy ,
						   wUpdDt ,
						   wTeamLocation,
						   wIsBossCustomer
						   FROM #sDataSet_KPICommSet WHERE wRowNum = @sLoopStart

				END
				ELSE IF @sActionType = 'U' BEGIN
	        		-- Comment field(s) not allow to update
	        		-- For exmaple Here, wCashChip & wNNChip is not allowed to update
				
					UPDATE c SET
						c.wYear = tmp.wYear,
						c.wMonth = tmp.wMonth,
						c.wDeptRid = @sMDDeptRID,
						c.wGroupID = tmp.wGroupID,
						c.wCommType = tmp.wCommType,
						c.wLocation = tmp.wLocation,
						c.wType = tmp.wType,
						c.wWinLossType = tmp.wWinLossType,
						c.wCurrCode = tmp.wCurrCode,
						c.wCommRate = tmp.wCommRate,
						c.wStatus = tmp.wStatus,
						c.wUpdBy = tmp.wUpdBy,
						c.wUpdDt = GETDATE(),
						c.wTeamLocation = tmp.wTeamLocation,
						c.wIsBossCustomer = tmp.wIsBossCustomer
					FROM 
					eKPICommSet c INNER JOIN #sDataSet_KPICommSet tmp ON c.RowID = tmp.RowID

				END
				ELSE IF @sActionType = 'D' BEGIN
	        		--DELETE [dbo].[mBank] WHERE RowID IN (SELECT RowID FROM #sDataSet);
	        		-- Delete is not allowed for many transaction tables, if not sure, just follow Rollex.Web.Service.wcf*
					SET @pErrCode = 1;
					RAISERROR ('Deleted operation is not allowed', 16, 1);
				END

				Set @sLoopStart = @sLoopStart + 1

			END
			-- Return RowID affected
			SELECT
	        	RowID = RowID
	        FROM
	        	#sDataSet_KPICommSet
	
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
