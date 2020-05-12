SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spa].[ProcessTranLog]
(
/*
版面:	運營管理Dtl
Remark:  用於SaveData		@SaveData   function
*/
	@pTableName		varchar(100),
	@pRowId			bigint,  --Inserted/Updated data
	@pActionType	varchar(10), --I/U/D
	@pDataXmlNew	xml,
	@pDataXmlOrg	xml,
	@pErrCode1		int = 0 OUTPUT,  --避免Log出錯時外面運行不了，所有TranLog的Error 不返回
	@pErrMsg1		nvarchar(200) OUTPUT
)
AS
BEGIN TRY
	SET NOCOUNT ON;
	DECLARE @pErrCode	int = 0,  --避免Log出錯時外面運行不了，所有TranLog的Error 不返回
		    @pErrMsg    nvarchar(200);

	--TranLog Field data
	DECLARE @sCompNo int,
		@sCageCodeIn varchar(14),
		@sAgentCodeIn varchar(14),
		@sRecRid		bigint,
		@sDataCode		varchar(50),
		@sLogDesc		nvarchar(max),
		@sTempLogDesc	nvarchar(max) = '',
		@sOperation		smallint,-- 1=Del,2=Ins, 3=Upd
		@sStatus		varchar(10),
		@sRemark		nvarchar(30),
		@sUpdBy			bigint,
		@sUpdDt			datetime,
		@sAuthBy        bigint,
		@sXmlRecordCount INT,   --xml記錄數
		@sRecordCountStr varchar(10),
		@sIndex		     INT,
		@sNewIdIndex	  INT,  --new xml記錄位置
		@sOrgIdIndex	  INT,  -- org xml記錄位置
		@sRowId			  bigint,--xml取得的id
		@sTmpNewId		  bigint,
		@sTmpOrgId		  bigint,
		@sKey             varchar(50), --沒有RowID的用這個Key
		@sTempNewKey      varchar(50), --沒有RowID的用這個Key
		@sTempOrgKey      varchar(50), --沒有RowID的用這個Key
		@sXMLStr		NVARCHAR(MAX); --For Update Reocrd

	 DECLARE @sType varchar(1),
			@sTranType varchar(2);
	 DECLARE @sNewIndexTable TABLE
	 (
	   wIndex INT,
	   RowID  BIGINT,
	   wKey   VARCHAR(50)  --沒有RowID的Table，寫入此Field
	 );

	 DECLARE @sOrgIndexTable TABLE
	 (
	   wIndex INT,
	   RowID  BIGINT,
	   wKey   VARCHAR(50)  --沒有RowID的Table，寫入此Field
	 );

	SELECT  @sRecordCountStr =  CAST(@pDataXmlNew.query(('count(/*/*[local-name()=''Record''])')) AS varchar(10));
	SET @sXmlRecordCount = CAST(@sRecordCountStr AS INT);
	--Get Index
	SET @sIndex = 0;
	WHILE(@sIndex < @sXmlRecordCount AND @sXmlRecordCount >= 1)
	BEGIN
		SET @sIndex = @sIndex + 1;
		SELECT @sTmpNewId = @pDataXmlNew.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''RowID''])[1]' , 'bigint');
		INSERT INTO @sNewIndexTable(wIndex,RowID,wKey)
			VALUES(@sIndex,@sTmpNewId,NULL);

		IF @pActionType = 'U'
		BEGIN
			SELECT @sTmpOrgId = @pDataXmlOrg.value ('(/*/*[local-name()=''Record''][sql:variable("@sIndex")]/@*[local-name()=''RowID''])[1]' , 'bigint');
			INSERT INTO @sOrgIndexTable(wIndex,RowID,wKey)
				VALUES(@sIndex,@sTmpOrgId,NULL);
		END
	END

	--Record
	SET @sIndex = 0;
	WHILE(@sIndex < @sXmlRecordCount OR @sIndex = 0)
	BEGIN
		SET @sIndex = @sIndex + 1;

		IF @sXmlRecordCount <= 1  --Xml只有一條記錄
		BEGIN
		IF ISNULL(@pRowId,-1) < = 0	  AND @sXmlRecordCount = 1
		BEGIN
			SELECT @sRowId = RowID FROM @sNewIndexTable WHERE wIndex = @sIndex;
		END
		ELSE
		BEGIN
			SET @sRowId = @pRowId;
			--這裡應該是刪除的情況，如果是沒有RowId的Table,這裡先不用處理
		END
		SET @sNewIdIndex = @sIndex;
		SET @sOrgIdIndex = @sIndex;
		END --多條記錄
		ELSE 
		BEGIN
			SET @sNewIdIndex = @sIndex;
			BEGIN
			    SELECT @sRowId = RowID FROM  @sNewIndexTable WHERE wIndex = @sNewIdIndex;
				IF @pActionType = 'U'
				BEGIN
					SELECT @sOrgIdIndex  = wIndex  FROM @sOrgIndexTable WHERE RowID = @sRowId;
				END
			END
		END

		SET @sOperation = CASE WHEN @pActionType = 'D' THEN 1 WHEN @pActionType = 'I' THEN 2 WHEN @pActionType = 'U' THEN 3 ELSE -1 END;

		SET @sTempLogDesc = [dbo].[fnGetLogDesc](@pDataXmlNew, @pDataXmlOrg, @sNewIdIndex, @sOrgIdIndex, @pTableName,@pActionType);

		IF @pTableName = 'eOperateTranDtl'  --Old Code: vwOperateTranDtl &  eOperateTranDtl 要對比舊Code有哪些不同，以及現在RollsMary的區別
		BEGIN
			DECLARE @sOPOPERATEStatus NVARCHAR(50),
					@sPLOPERATEStatus NVARCHAR(50),
					@sSMSOPERATEStatus NVARCHAR(50),
					@sQOPOPERATEStatus NVARCHAR(50),
					@sQPLOPERATEStatus NVARCHAR(50),
					@sQSMSOPERATEStatus NVARCHAR(50);

			SELECT @sUpdBy = wUpdBy,
					@sUpdDt = wUpdDt,
					@sDataCode = 'Operate',
					@sCompNo = wCompNo,
					@sCageCodeIn = wCageCodeIn,
					@sAgentCodeIn =wAgentCodeIn,
					@sRecRid = RowID,
					@sOPOPERATEStatus = wStatusOperate,
					@sPLOPERATEStatus = wStatusPlace,
					@sSMSOPERATEStatus = wStatusSMS,
					@sAuthBy = wAuthBy
				FROM [dbo].[eOperateTranDtl] WHERE RowID = @sRowId;

			SELECT TOP 1 @sQOPOPERATEStatus = wTitle FROM mLookUp WHERE wType = 'OPERATESTATUS' AND wCode = @sOPOPERATEStatus
			IF(@sQOPOPERATEStatus IS NOT NULL)
				SET @sOPOPERATEStatus = @sQOPOPERATEStatus;
			SELECT TOP 1 @sQPLOPERATEStatus = wTitle FROM mLookUp WHERE wType = 'PLACESTATUS' AND wCode = @sPLOPERATEStatus
			IF(@sQPLOPERATEStatus IS NOT NULL)
				SET @sPLOPERATEStatus = @sQPLOPERATEStatus;
			SELECT TOP 1 @sQSMSOPERATEStatus = wTitle FROM mLookUp WHERE wType = 'STATUSSMSOPT' AND wCode = @sSMSOPERATEStatus
			IF(@sQSMSOPERATEStatus IS NOT NULL)
				SET @sSMSOPERATEStatus = @sQSMSOPERATEStatus;


			IF(@pActionType IN('I','U')) BEGIN
				;WITH cteData AS(
					SELECT        otd.RowID, otd.wGameSite, otd.wTableName, otd.wCurDateTime, otd.wCommRate, ot.wCompCommRate,
									otd.wCapitalFxRate, otd.wCapitalFxRateDiv, otd.wCapitalToCompFxRate, otd.wCapitalToCompFxRateDiv, otd.wCustFxRate,
									otd.wCustFxRateDiv, otd.wCustToCompFxRate, otd.wCustToCompFxRateDiv, otd.wFollowStaff, otd.wCapitalTempRemark, otd.wOpenBalanceRemark
					From eOperateTran ot INNER JOIN
							eOperateTranDtl otd on ot.RowID=otd.wOperateTranRID
					WHERE otd.RowID = @sRowId
				)
				SELECT @sLogDesc  =
					CONCAT('<_wGameSite_>' , ': ' , ISNULL(ot.wGameSite,'') , ', ' ,
							'<_wTableName_>' , ': ' , ISNULL(ot.wTableName,'') , ', ' , char(13) , char(10) ,
							'<_txtDate_>' , ': ' , FORMAT(ot.wCurDateTime,'yyyy-MM-dd HH:mm:ss') , ', ' , char(13) , char(10) ,
							'<_wStatusPlace_>'	, ': ' , ISNULL(@sPLOPERATEStatus,'') , ', ' ,	
							'<_wStatusOperate_>'	, ': ' , ISNULL(@sOPOPERATEStatus,'') , ', ' ,	
							'<_wStatusSMS_>'	, ': ' , ISNULL(@sSMSOPERATEStatus,'') , ', ' ,	
							'<_wCommRate_>' , ': ' , FORMAT(ot.wCommRate,'F2') , ', ' ,
							'<_txtOperate_CompCommRate_>' , ': ' , FORMAT(ot.wCompCommRate,'F2') , ', ' , char(13) , char(10) ,
							'<_txtCapital_>' , '-' ,
							'<_wCurrRateProduct_>' , ': ' , FORMAT(ot.wCapitalFxRate,'F2') , ', ' ,
							'<_wCurrRateDivide_>' , ': ' , FORMAT(ot.wCapitalFxRateDiv,'F2') , ', ' ,
							'<_txtOperating_>' , '<_wCurrRateProduct_>' , ': ' , FORMAT(ot.wCapitalToCompFxRate,'') , ', ' ,
							'<_txtOperating_>' , '<_wCurrRateDivide_>' , ': ' , FORMAT(ot.wCapitalToCompFxRateDiv,'') , ', ' , char(13) , char(10) ,
							'<_txtCustCurrency_>' , '-' ,
							'<_wCurrRateProduct_>' , ': ' , FORMAT(ot.wCustFxRate,'F2') , ', ' ,
							'<_wCurrRateDivide_>' , ': ' , FORMAT(ot.wCustFxRateDiv,'F2') , ', ' ,
							'<_txtOperating_>' , '<_wCurrRateProduct_>' , ': ' , FORMAT(ot.wCustToCompFxRate,'F2') , ', ' ,
							'<_txtOperating_>' , '<_wCurrRateDivide_>' , ': ' , FORMAT(ot.wCustToCompFxRateDiv,'F2') , ', ' , char(13) , char(10) ,
							'<_wFollowStaff_>' , ': ' , CASE WHEN (ot.wFollowStaff IS NULL) OR (ot.wFollowStaff = '') THEN '--' ELSE ot.wFollowStaff END , ', ' ,
							'<_wCapitalTempRemark_>' , ': ' , CASE WHEN (ot.wCapitalTempRemark IS NULL) OR (ot.wCapitalTempRemark = '') THEN '--' ELSE ot.wCapitalTempRemark END , ', ' ,
							'<_wOpenBalanceRemark_>' , ': ' , CASE WHEN (ot.wOpenBalanceRemark IS NULL) OR (ot.wOpenBalanceRemark = '') THEN '--' ELSE ot.wOpenBalanceRemark END , char(13) , char(10))
					FROM  cteData AS ot
					WHERE ot.RowID = @sRowId;
			END
		END

		IF ISNULL(@sLogDesc,'') <> ''
		BEGIN			
			SET @sLogDesc = CONCAT(@sLogDesc , @sTempLogDesc);
		END
		/*
		SELECT @sXMLStr = (
			SELECT @sUpdDt AS wCurDateTime, 
					ISNULL(@sCompNo,-1) AS wCompNo,
					ISNULL(@sCageCodeIn,'') AS wCageCodeIn,
					@sAgentCodeIn AS wAgentCodeIn,
					@sRecRid AS wRecRid,
					ISNULL(@sDataCode,@pTableName) AS wDataCode,
					ISNULL(@sLogDesc,CAST( @pDataXmlNew AS NVARCHAR(MAX))) AS wLogDesc,
					@sOperation AS wOperation,
					@sStatus AS wStatus,
					@sRemark AS wRemark,
					@sUpdBy AS wUpdBy,
					@sUpdDt AS wUpdDt
					FOR XML RAW('Record'), ROOT('DataSet'));

		--EXEC [spa].[SetTranLog] @sXMLStr,'I', @sCompNo, 'N',@pErrCode OUTPUT, @pErrMsg OUTPUT;
		*/
		DECLARE @sLogRowID   bigint;
		EXEC spa.GetRowId @sCompNo, 'eTranLog', @sLogRowID OUTPUT
		INSERT INTO [dbo].[eTranLog](
				RowID,
				wCurDateTime,
				wCompNo,
				wCageCodeIn,
				wAgentCodeIn,
	            wRecRid,
				wDataCode,
				wLogDesc,
				wOperation,
				wStatus,
	            wRemark,
				wUpdBy,
				wUpdDt,
				wAuthBy)
		VALUES(@sLogRowID, 
				@sUpdDt, 
				ISNULL(@sCompNo,-1) ,
				ISNULL(@sCageCodeIn,'') ,
				@sAgentCodeIn ,
				@sRecRid ,
				ISNULL(@sDataCode,@pTableName) ,
				ISNULL(@sLogDesc,CAST( @pDataXmlNew AS NVARCHAR(MAX))) ,
				@sOperation ,
				@sStatus ,
				@sRemark ,
				@sUpdBy ,
				@sUpdDt ,
				@sAuthBy);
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
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage,  ',tableName=', ISNULL(@pTableName,'') , CAST(@pDataXmlNew AS NVARCHAR(MAX)));



	    -- Write Log
	    EXEC spa.WriteErrorLog -1, -1, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
END CATCH
GO
