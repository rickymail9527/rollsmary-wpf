CREATE PROCEDURE [spa].[SetCustomer_Entity]
/*
  Wcf.cs.UpdateCustomer(object data) 
*/
	@pXML		    XML,
	@pMainCompNo	INT,
	@pNonceToken	VARCHAR(64), 
	@pEntityName	VARCHAR(50),
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT,
	@pRowId			BIGINT OUTPUT
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @pCompNo int,
			@pCageCodeIn varchar(14),
			@pAgentCodeIn varchar(14),
			@pCustCName nvarchar(30),
	        @pCustEName nvarchar(40),
			@pNickName nvarchar(40),
			@pFeatureRemark nvarchar(200),
			@pLikeRemark nvarchar(200),
			@pAddress nvarchar(200),
	        @pOccupation nvarchar(50),
			@pPost nvarchar(50),
			@pSex char(1),
			@pBirthDate date,
			@pBirthNationality nvarchar(30),
	        @pIDType varchar(10),
			@pIDNationality nvarchar(30),
			@pStatus char(1),
			@pType varchar(10),
			@pUpdBy bigint,
	        @pUpdDt datetime2(7),
			@pIDNo varchar(30),
			@pEliteCodeIn varchar(14),
			@pGroup varchar(10),
			@pImportRid bigint,
			-- other
			@pCustName nvarchar(30),
			@pBorrower nvarchar(30),
			@pDepositor nvarchar(30),
			@pCustomerCName nvarchar(30),
			@pCustomerRid  bigint,
			@pCustomer_RID bigint,
			@pCustomerRowID bigint,
			@pCustRemark nvarchar(200),
			@pRollTranNo varchar(14);
	DECLARE
	    @sThisTableName			VARCHAR(50) = 'mCustomer', -- For RowID
	    @sBeginTranCount		INT = 0,
	    @sRecCount				INT = 0,
	    @sRuningIndex			INT = 1,
	    @sRowID					BIGINT = 0,
		@sCnt					INT,
		@sIDNo					VARCHAR(30),
		@sCustCName				nvarchar(30),
		@sCustomerXml			XML,
	    @sDocHandle				INT;
	        
	DECLARE @sReturnRowID TABLE (
	    RowID		BIGINT
	);

	SET @pRowId = -1;
	        
	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';
	    
	EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
			--  mCustomer
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #sDataSetCustomerEntity
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID bigint,wCompNo int,wCageCodeIn varchar(14),wAgentCodeIn varchar(14),wCustCName nvarchar(30),
	                wCustEName nvarchar(40),wNickName nvarchar(40),wFeatureRemark nvarchar(200),wLikeRemark nvarchar(200),wAddress nvarchar(200),
	                wOccupation nvarchar(50),wPost nvarchar(50),wSex char(1),wBirthDate date,wBirthNationality nvarchar(30),
	                wIDType varchar(10),wIDNationality nvarchar(30),wStatus char(1),wType varchar(10),wUpdBy bigint,
	                wUpdDt datetime2(7),wIDNo varchar(30),wEliteCodeIn varchar(14),wGroup varchar(10),wImportRid bigint,
					    -- other
					wCustName nvarchar(30), wBorrower nvarchar(30), wDepositor nvarchar(30), wCustomerCName nvarchar(30),
					wCustomerRid  bigint, wCustomerRowID bigint,
					wCustRemark nvarchar(200),wRollTranNo varchar(14)
	);

	SELECT @pCompNo = wCompNo,@pCageCodeIn = wCageCodeIn,@pAgentCodeIn = wAgentCodeIn,@pCustCName = wCustCName,@pCustEName = wCustEName,
	        @pNickName = wNickName,@pFeatureRemark = wFeatureRemark,@pLikeRemark = wLikeRemark,@pAddress = wAddress,@pOccupation = wOccupation,
	        @pPost = wPost,@pSex = wSex,@pBirthDate = wBirthDate,@pBirthNationality = wBirthNationality,@pIDType = wIDType,
	        @pIDNationality = wIDNationality,@pStatus = wStatus,@pType = wType,@pUpdBy = wUpdBy,@pUpdDt = wUpdDt,
	        @pIDNo = wIDNo,@pEliteCodeIn = wEliteCodeIn,@pGroup = wGroup,@pImportRid = wImportRid,
			@pCustName = wCustName, @pBorrower = wBorrower, @pDepositor = wDepositor, @pCustomerCName = wCustomerCName, @pCustomerRid = wCustomerRid,
			@pCustomerRowID  = wCustomerRowID , @pCustRemark = wCustRemark, @pRollTranNo = wRollTranNo
	        FROM #sDataSetCustomerEntity;
	EXEC sp_xml_removedocument @sDocHandle;

	BEGIN TRY
		IF @pEntityName = 'vwIOUTran'
		BEGIN
		--1
			SET @pType = 'IOU';
			SET @pCustCName = @pBorrower;
			SET @pCustomerRid = @pCustomerRowID;
		END
		ELSE IF @pEntityName = 'vwSpecialIOUTran'
		BEGIN
		--2
			SET @pType = 'IOU';
			SET @pCustCName = @pBorrower;
		END
		ELSE IF @pEntityName = 'vwCapitalTran'
		BEGIN
		--3
			SET @pType = 'CAPITAL';
			SET @pCustCName = @pDepositor;
		END
		ELSE IF @pEntityName = 'vwChipTran'
		BEGIN
		--4
			SET @pType = 'CHIP';
			SET @pCustCName = @pDepositor;
			SET @pCustomerRid = @pCustomerRowID;
		END
		ELSE IF @pEntityName = 'vwCustWinLossTranDisplay'
		BEGIN
		--5
			SET @pType = 'CUST';
			SET @pCustCName = @pCustName;
			SET @pFeatureRemark = @pCustRemark;
			SELECT @sCnt = COUNT(*) FROM [dbo].[eRollTran] WHERE wTranNo = @pRollTranNo;
			IF (@sCnt > 0)
			BEGIN
				SELECT @pCompNo = wCompNo, @pCageCodeIn = wCageCodeIn  FROM [dbo].[eRollTran] WHERE wTranNo = @pRollTranNo;
			END
			ELSE
			BEGIN
				SET @pCustomerRid = 0;
			END

		END
		ELSE IF @pEntityName = 'vwOperateTranDtl'
		BEGIN
		--6
			SET @pType = 'CUST';
			SET @pGroup = 'OP';
			SET @pCustomerRid = @pCustomer_RID;
		END
		ELSE IF @pEntityName = 'vwForeignTranDtl'
		BEGIN
		--7
			SET @pType = 'CUST';
			SET @pCustomerRid = @pCustomer_RID;
		END
		ELSE IF @pEntityName = 'vwForeignTourDtl'
		BEGIN
		--8
			SET @pType = 'CUST';
		END
		ELSE IF @pEntityName = 'vwBPlayTranDtl'
		BEGIN
		--9
			SET @pType = 'CUST';
			SET @pCustomerRid = @pCustomer_RID;
		END
		ELSE IF @pEntityName = 'vwRoveTran' OR @pEntityName = 'eRoveTran'
		BEGIN
		--10
			SET @pType = 'CUST';
			SET @pCustCName = @pCustName;
			SET @pCageCodeIn = CAST (@pCompNo AS VARCHAR) + '00000001';
			SET @pGroup = 'ROVE';
			SET @pCustomerRid = 0;--不爲0的話, 更新客人的時候 頁面不變的話會用到舊的客人id,必須確保會用wCustCName 搜索
		END
		ELSE IF @pEntityName = 'spqGetSettleInstantInfoResult'
		BEGIN
		--11
			SET @pGroup = 'ST';
			SET @pCageCodeIn = '';--avoid wCageCodeIn is null which cause error
			SET @pCustCName = @pCustomerCName;
		END
		--END entity name

		IF (ISNULL(@pCustCName,'') = '' OR ISNULL(@pAgentCodeIn,'') = '')
		BEGIN
			SET @pRowId = NULL;
		END
		ELSE
		BEGIN
			SET @pCustCName = LTRIM(RTRIM(@pCustCName));
			DECLARE @flag BIT = CASE WHEN (@pEntityName = 'spqGetSettleInstantInfoResult' OR ISNULL(@pCustomerRid,0) = 0) THEN 1 ELSE 0 END;

			SELECT TOP 1 * 
			INTO 
				#sCustomerDataSet
			FROM [dbo].[mCustomer] 
			WHERE wAgentCodeIn = @pAgentCodeIn AND 
				((@flag = 1 AND wCustCName = @pCustCName) OR (@flag = 0 AND RowID = @pCustomerRid)) AND
				wStatus = 'A' AND (ISNULL(@pGroup,'') = '' OR wGroup = @pGroup)
			ORDER BY wUpdDt DESC;

			IF (SELECT COUNT(*)  FROM #sCustomerDataSet) > 0
			BEGIN
				SELECT TOP 1  @pRowId = RowID, @sIDNo = wIDNo  FROM #sCustomerDataSet;
				IF @sIDNo <> @pIDNo AND @pGroup <> 'ROVE'
				BEGIN
					UPDATE #sCustomerDataSet SET wIDNo = @pIDNo, wUpdDt = GETDATE();
					--Update Customer
					SELECT @sCustomerXml = (SELECT  * 
						FROM  #sCustomerDataSet Row
						FOR XML RAW('Record'), ROOT('DataSet') );
	        
					EXEC [spa].[SetCustomer] @sCustomerXml, 'U',@pMainCompNo,@pNonceToken,'N',@sRowID OUTPUT,@pErrCode OUTPUT,@pErrMsg OUTPUT;
					IF @pErrCode <> 0
						RAISERROR (@pErrMsg, 16, 1);

				END
			END
			ELSE
			BEGIN
				-- check if it is same name with Agent, copy the idNo to here
				IF ISNULL(@pIDNo,'') = ''
				BEGIN
					IF(@pGroup = 'ROVE')
					BEGIN
						IF (SELECT COUNT(*)  FROM dbo.mAgentRove WHERE wAgentCodeIn = @pAgentCodeIn) > 0
						BEGIN
							SELECT @sCustCName = wCLastName + wCFirstName, @sIDNo = wIDNo FROM dbo.mAgentRove WHERE wAgentCodeIn = @pAgentCodeIn;
							IF @sCustCName = @pCustCName
							BEGIN
								SET @pIDNo =  @sIDNo;
							END
						END
						ELSE
						BEGIN
							SET @pRowId = 0;
						END
					END
					ELSE
					BEGIN
						IF (SELECT COUNT(*) FROM [dbo].[mAgent]  WHERE wAgentCodeIn = @pAgentCodeIn) > 0
						BEGIN
							SELECT @sCustCName = wCName, @sIDNo = wIDNo FROM [dbo].[mAgent]  WHERE wAgentCodeIn = @pAgentCodeIn;
							IF @sCustCName = @pCustCName
								SET @pIDNo = @sIDNo;
						END
						ELSE
						BEGIN
							SET @pRowId = 0;
						END
					END
				END

				IF ISNULL(@pRowId, 0) <> 0
				BEGIN
					SELECT  @pCageCodeIn AS  wCageCodeIn, @pCompNo  AS wCompNo,
							@pAgentCodeIn AS wAgentCodeIn, @pType AS wType,
							@pCustCName	AS wCustCName, @pFeatureRemark AS wFeatureRemark,
							@pLikeRemark AS wLikeRemark, @pIDNo AS wIDNo,
							'A' AS wStatus, @pGroup AS wGroup,
							@pUpdBy AS wUpdBy, @pUpdDt AS wUpdDt
					INTO 
						#sCustomer;

					SELECT @sCustomerXml = (SELECT  * 
						FROM  #sCustomer Row
						FOR XML RAW('Record'), ROOT('DataSet') );

					EXEC [spa].[SetCustomer] @sCustomerXml, 'I',@pMainCompNo,@pNonceToken,'N', @sRowID OUTPUT,@pErrCode OUTPUT,@pErrMsg OUTPUT;

					IF @pErrCode <> 0
						RAISERROR (@pErrMsg, 16, 1);

					SET @pRowId = @sRowID;

				END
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
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage, CONVERT(varchar,ERROR_LINE()));
			
	 --   IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
		--	-- transaction created within this sp
	 --       ROLLBACK;
		--END
	        
	    -- Write Log
	  	EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
	
	--  EXEC sp_xml_removedocument @sDocHandle
END