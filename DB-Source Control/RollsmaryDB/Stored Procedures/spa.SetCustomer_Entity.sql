SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetCustomer_Entity]
    /*
  Wcf.cs.UpdateCustomer(object data) 
*/
    @pXML		  XML,
    @pMainCompNo INT,
    @pNonceToken VARCHAR(64),
    @pEntityName VARCHAR(50),
    @pErrCode	  INT		 = 0 OUTPUT,
    @pErrMsg	  NVARCHAR(200) OUTPUT,
    @pRowId	  BIGINT		 OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE
	   @pCompNo		  INT,
	   @pCageCodeIn	  VARCHAR(14),
	   @pAgentCodeIn	  VARCHAR(14),
	   @pCustCName		  NVARCHAR(30),
	   @pCustEName		  NVARCHAR(40),
	   @pNickName		  NVARCHAR(40),
	   @pFeatureRemark	  NVARCHAR(200),
	   @pLikeRemark	  NVARCHAR(200),
	   @pAddress		  NVARCHAR(200),
	   @pOccupation	  NVARCHAR(50),
	   @pPost			  NVARCHAR(50),
	   @pSex			  CHAR(1),
	   @pBirthDate		  DATE,
	   @pBirthNationality NVARCHAR(30),
	   @pIDType		  VARCHAR(10),
	   @pIDNationality	  NVARCHAR(30),
	   @pStatus		  CHAR(1),
	   @pType			  VARCHAR(10),
	   @pUpdBy		  BIGINT,
	   @pUpdDt		  DATETIME2(7),
	   @pIDNo			  VARCHAR(30),
	   @pEliteCodeIn	  VARCHAR(14),
	   @pGroup		  VARCHAR(10),
	   @pImportRid		  BIGINT,
	   -- other
	   @pCustName		  NVARCHAR(30),
	   @pBorrower		  NVARCHAR(30),
	   @pDepositor		  NVARCHAR(30),
	   @pCustomerCName	  NVARCHAR(30),
	   @pCustomerRid	  BIGINT,
	   @pCustomer_RID	  BIGINT,
	   @pCustomerRowID	  BIGINT,
	   @pCustRemark	  NVARCHAR(200),
	   @pRollTranNo	  VARCHAR(14);
    DECLARE
	   @sThisTableName	VARCHAR(50) = 'mCustomer', -- For RowID
	   @sBeginTranCount INT		  = 0,
	   @sRecCount		INT		  = 0,
	   @sRuningIndex	INT		  = 1,
	   @sRowID		BIGINT	  = 0,
	   @sCnt			INT,
	   @sIDNo			VARCHAR(30),
	   @sCustCName		NVARCHAR(30),
	   @sCustomerXml	XML,
	   @sDocHandle		INT;

    DECLARE @sReturnRowID TABLE (RowID BIGINT);

    SET @pRowId = -1;

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;
    --  mCustomer
    SELECT
	   wRowNum = ROW_NUMBER() OVER (ORDER BY RowID),
	   *
    INTO #sDataSetCustomerEntity
    FROM
	   OPENXML(@sDocHandle, 'DataSet/Record', 1)
	   WITH (	  RowID BIGINT,
			  wCompNo INT,
			  wCageCodeIn VARCHAR(14),
			  wAgentCodeIn VARCHAR(14),
			  wCustCName NVARCHAR(30),
			  wCustEName NVARCHAR(40),
			  wNickName NVARCHAR(40),
			  wFeatureRemark NVARCHAR(200),
			  wLikeRemark NVARCHAR(200),
			  wAddress NVARCHAR(200),
			  wOccupation NVARCHAR(50),
			  wPost NVARCHAR(50),
			  wSex CHAR(1),
			  wBirthDate DATE,
			  wBirthNationality NVARCHAR(30),
			  wIDType VARCHAR(10),
			  wIDNationality NVARCHAR(30),
			  wStatus CHAR(1),
			  wType VARCHAR(10),
			  wUpdBy BIGINT,
			  wUpdDt DATETIME2(7),
			  wIDNo VARCHAR(30),
			  wEliteCodeIn VARCHAR(14),
			  wGroup VARCHAR(10),
			  wImportRid BIGINT,
			  -- other
			  wCustName NVARCHAR(30),
			  wBorrower NVARCHAR(30),
			  wDepositor NVARCHAR(30),
			  wCustomerCName NVARCHAR(30),
			  wCustomerRid BIGINT,
			  wCustomerRowID BIGINT,
			  wCustRemark NVARCHAR(200),
			  wRollTranNo VARCHAR(14)
		   );

    SELECT
	   @pCompNo = wCompNo,
	   @pCageCodeIn = wCageCodeIn,
	   @pAgentCodeIn = wAgentCodeIn,
	   @pCustCName = wCustCName,
	   @pCustEName = wCustEName,
	   @pNickName = wNickName,
	   @pFeatureRemark = wFeatureRemark,
	   @pLikeRemark = wLikeRemark,
	   @pAddress = wAddress,
	   @pOccupation = wOccupation,
	   @pPost = wPost,
	   @pSex = wSex,
	   @pBirthDate = wBirthDate,
	   @pBirthNationality = wBirthNationality,
	   @pIDType = wIDType,
	   @pIDNationality = wIDNationality,
	   @pStatus = wStatus,
	   @pType = wType,
	   @pUpdBy = wUpdBy,
	   @pUpdDt = wUpdDt,
	   @pIDNo = wIDNo,
	   @pEliteCodeIn = wEliteCodeIn,
	   @pGroup = wGroup,
	   @pImportRid = wImportRid,
	   @pCustName = wCustName,
	   @pBorrower = wBorrower,
	   @pDepositor = wDepositor,
	   @pCustomerCName = wCustomerCName,
	   @pCustomerRid = wCustomerRid,
	   @pCustomerRowID = wCustomerRowID,
	   @pCustRemark = wCustRemark,
	   @pRollTranNo = wRollTranNo
    FROM #sDataSetCustomerEntity;
    EXEC sp_xml_removedocument @sDocHandle;

    BEGIN TRY
	   IF @pEntityName = 'vwIOUTran'
	   BEGIN
		  --1
		  SET @pType = 'IOU';
		  SET @pCustCName = @pBorrower;
		  SET @pCustomerRid = @pCustomerRowID;
	   END;
	   ELSE IF @pEntityName = 'vwSpecialIOUTran'
	   BEGIN
		  --2
		  SET @pType = 'IOU';
		  SET @pCustCName = @pBorrower;
	   END;
	   ELSE IF @pEntityName = 'vwCapitalTran'
	   BEGIN
		  --3
		  SET @pType = 'CAPITAL';
		  SET @pCustCName = @pDepositor;
	   END;
	   ELSE IF @pEntityName = 'vwChipTran'
	   BEGIN
		  --4
		  SET @pType = 'CHIP';
		  SET @pCustCName = @pDepositor;
		  SET @pCustomerRid = @pCustomerRowID;
	   END;
	   ELSE IF @pEntityName = 'vwCustWinLossTranDisplay'
	   BEGIN
		  --5
		  SET @pType = 'CUST';
		  SET @pCustCName = @pCustName;
		  SET @pFeatureRemark = @pCustRemark;
		  SELECT @sCnt = COUNT(*)FROM (SELECT wTranNo FROM [dbo].[eRollTran]) r WHERE wTranNo = @pRollTranNo;
		  IF (@sCnt > 0)
		  BEGIN
			 SELECT @pCompNo = wCompNo, @pCageCodeIn = wCageCodeIn 
			 FROM (SELECT wCompNo, wCageCodeIn, wTranNo FROM [dbo].[eRollTran]) r 
			 WHERE wTranNo = @pRollTranNo;
		  END;
		  ELSE
		  BEGIN
			 SET @pCustomerRid = 0;
		  END;

	   END;
	   ELSE IF @pEntityName = 'vwOperateTranDtl'
	   BEGIN
		  --6
		  SET @pType = 'CUST';
		  SET @pGroup = 'OP';
		  SET @pCustomerRid = @pCustomer_RID;
	   END;
	   ELSE IF @pEntityName = 'vwForeignTranDtl'
	   BEGIN
		  --7
		  SET @pType = 'CUST';
		  SET @pCustomerRid = @pCustomer_RID;
	   END;
	   ELSE IF @pEntityName = 'vwForeignTourDtl'
	   BEGIN
		  --8
		  SET @pType = 'CUST';
	   END;
	   ELSE IF @pEntityName = 'vwBPlayTranDtl'
	   BEGIN
		  --9
		  SET @pType = 'CUST';
		  SET @pCustomerRid = @pCustomer_RID;
	   END;
	   ELSE IF @pEntityName = 'vwRoveTran'
			 OR @pEntityName = 'eRoveTran'
	   BEGIN
		  --10
		  SET @pType = 'CUST';
		  SET @pCustCName = @pCustName;
		  SET @pCageCodeIn = CAST(@pCompNo AS VARCHAR) + '00000001';
		  SET @pGroup = 'ROVE';
		  SET @pCustomerRid = 0; --不爲0的話, 更新客人的時候 頁面不變的話會用到舊的客人id,必須確保會用wCustCName 搜索
	   END;
	   ELSE IF @pEntityName = 'spqGetSettleInstantInfoResult'
	   BEGIN
		  --11
		  SET @pGroup = 'ST';
		  SET @pCageCodeIn = ''; --avoid wCageCodeIn is null which cause error
		  SET @pCustCName = @pCustomerCName;
	   END;
	   --END entity name

	   IF (ISNULL(@pCustCName, '') = '' OR ISNULL(@pAgentCodeIn, '') = '')
	   BEGIN
		  SET @pRowId = NULL;
	   END;
	   ELSE
	   BEGIN
		  SET @pCustCName = LTRIM(RTRIM(@pCustCName));
		  DECLARE @flag BIT = CASE WHEN (@pEntityName = 'spqGetSettleInstantInfoResult' OR ISNULL(@pCustomerRid, 0) = 0) THEN 1 ELSE 0 END;

		  SELECT TOP 1
			 *
		  INTO #sCustomerDataSet
		  FROM [dbo].[mCustomer]
		  WHERE wAgentCodeIn = @pAgentCodeIn
			   AND ((	  @flag = 1
					  AND wCustCName = @pCustCName
				   )
				   OR (	@flag = 0
						AND RowID = @pCustomerRid
				   )
				  )
			   AND wStatus = 'A'
			   AND (	 ISNULL(@pGroup, '') = ''
					 OR wGroup = @pGroup
				  )
		  ORDER BY wUpdDt DESC;

		  IF (SELECT COUNT(*)FROM #sCustomerDataSet) > 0
		  BEGIN
			 SELECT TOP 1 @pRowId = RowID, @sIDNo = wIDNo FROM #sCustomerDataSet;
			 IF @sIDNo <> @pIDNo
			    AND @pGroup <> 'ROVE'
			 BEGIN
				UPDATE #sCustomerDataSet SET wIDNo = @pIDNo, wUpdDt = GETDATE();
				--Update Customer
				SELECT @sCustomerXml = (SELECT * FROM #sCustomerDataSet Row FOR XML RAW('Record'), ROOT('DataSet'));

				EXEC [spa].[SetCustomer]
				    @sCustomerXml,
				    'U',
				    @pMainCompNo,
				    @pNonceToken,
				    'N',
				    @sRowID OUTPUT,
				    @pErrCode OUTPUT,
				    @pErrMsg OUTPUT;
				IF @pErrCode <> 0
				    RAISERROR(@pErrMsg, 16, 1);

			 END;
		  END;
		  ELSE
		  BEGIN
			 -- check if it is same name with Agent, copy the idNo to here
			 IF ISNULL(@pIDNo, '') = ''
			 BEGIN
				IF (@pGroup = 'ROVE')
				BEGIN
				    IF (SELECT COUNT(*)FROM dbo.mAgentRove WHERE wAgentCodeIn = @pAgentCodeIn) > 0
				    BEGIN
					   SELECT @sCustCName = wCLastName + wCFirstName, @sIDNo = wIDNo FROM dbo.mAgentRove WHERE wAgentCodeIn = @pAgentCodeIn;
					   IF @sCustCName = @pCustCName
					   BEGIN
						  SET @pIDNo = @sIDNo;
					   END;
				    END;
				    ELSE
				    BEGIN
					   SET @pRowId = 0;
				    END;
				END;
				ELSE
				BEGIN
				    IF (SELECT COUNT(*)FROM [dbo].[mAgent] WHERE wAgentCodeIn = @pAgentCodeIn) > 0
				    BEGIN
					   SELECT @sCustCName = wCName, @sIDNo = wIDNo FROM [dbo].[mAgent] WHERE wAgentCodeIn = @pAgentCodeIn;
					   IF @sCustCName = @pCustCName
						  SET @pIDNo = @sIDNo;
				    END;
				    ELSE
				    BEGIN
					   SET @pRowId = 0;
				    END;
				END;
			 END;

			 IF ISNULL(@pRowId, 0) <> 0
			 BEGIN
				SELECT
				    @pCageCodeIn AS wCageCodeIn,
				    @pCompNo AS wCompNo,
				    @pAgentCodeIn AS wAgentCodeIn,
				    @pType AS wType,
				    @pCustCName AS wCustCName,
				    @pFeatureRemark AS wFeatureRemark,
				    @pLikeRemark AS wLikeRemark,
				    @pIDNo AS wIDNo,
				    'A' AS wStatus,
				    @pGroup AS wGroup,
				    @pUpdBy AS wUpdBy,
				    @pUpdDt AS wUpdDt
				INTO #sCustomer;

				SELECT @sCustomerXml = (SELECT * FROM #sCustomer Row FOR XML RAW('Record'), ROOT('DataSet'));

				EXEC [spa].[SetCustomer]
				    @sCustomerXml,
				    'I',
				    @pMainCompNo,
				    @pNonceToken,
				    'N',
				    @sRowID OUTPUT,
				    @pErrCode OUTPUT,
				    @pErrMsg OUTPUT;

				IF @pErrCode <> 0
				    RAISERROR(@pErrMsg, 16, 1);

				SET @pRowId = @sRowID;

			 END;
		  END;
	   END;

    END TRY
    BEGIN CATCH
	   DECLARE
		  @sErrorNum		  INT,
		  @sCatchErrorMessage VARCHAR(4000),
		  @xstate			  INT,
		  @sProcedureName	  VARCHAR(100),
		  @sRtnCodeLog		  INT,
		  @sErrMessageLog	  VARCHAR(4000);

	   SELECT
		  @sErrorNum = ERROR_NUMBER(),
		  @sCatchErrorMessage = ERROR_MESSAGE(),
		  @xstate = XACT_STATE(),
		  @sProcedureName = OBJECT_NAME(@@PROCID);

	   IF ISNULL(@pErrCode, 0) = 0
	   BEGIN
		  SET @pErrCode = 999;
	   END;
	   SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage, CONVERT(VARCHAR, ERROR_LINE()));

	   --   IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
	   --	-- transaction created within this sp
	   --       ROLLBACK;
	   --END

	   -- Write Log
	   EXEC spa.WriteErrorLog
		  @pMainCompNo,
		  @pMainCompNo,
		  @sProcedureName,
		  @pErrMsg,
		  @sRtnCodeLog OUTPUT,
		  @sErrMessageLog OUTPUT;
    END CATCH;

--  EXEC sp_xml_removedocument @sDocHandle
END;
GO
