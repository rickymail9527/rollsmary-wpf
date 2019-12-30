SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [apiSet].[SUNVIP_SetVIPRollTranInTouchRecord] (
    /*
		SUNVIP SetVIPRollTranInTouchRecord
	*/
    @pXML AS  XML,
	@pDtlAgentXML AS XML,
	@pDtlStaffXML AS XML,
	@pMainCompNo	INT,
	@pActionType	CHAR(1), -- I/U/D
    @pErrCode INT		   = 0 OUTPUT,
    @pErrMsg  NVARCHAR(200) = '' OUTPUT
)
AS
BEGIN

/*
	Declare @pXML AS  XML;
	set @pXML = N'<DataSet><Record RowID="0" wLatitude="1234.11111" wLongitude="1234.2222" wPublicIP="202.1.1.1" wRollTranNo="10000000010113" wSeq="0" wCurDateTime="2018-06-27 16:00:54.467334" wRemark="問候左幕老兩句" wStatus="N" wUpdDt="2018-06-27 16:00:54.467334" wUpdBy="1000000234"/></DataSet>';
	
	Declare @pDtlAgentXML AS  XML;
	set @pDtlAgentXML = N'<DataSet><Record RowID="0" wTableRid="0" wTableName="testing" wAuthIdentity="AUTH"/><Record RowID="0" wTableRid="0" wTableName="eVIPRollTranInTouch" wAuthIdentity="BOSS"/></DataSet>';
	
	Declare @pDtlStaffXML AS  XML;
	set @pDtlStaffXML = N'<DataSet><Record RowID="0" wTableRid="0" wTableName="testing" wUsrRID="1000000234"/><Record RowID="0" wTableRid="0" wTableName="eVIPRollTranInTouch" wUsrRID="1000000244"/></DataSet>';

	Declare @pErrCode INT		   = 0;
	Declare @pErrMsg  NVARCHAR(200) = '';

	exec [apiSet].[SUNVIP_SetVIPRollTranInTouchRecord] @pXML,@pDtlAgentXML,@pDtlStaffXML,'I',@pErrCode output,@pErrMsg output

	select @pErrCode,@pErrMsg


	SELECT * FROM dbo.eVIPRollTranInTouch order by rowid Desc
	SELECT * FROM eVIPInTouchAgentIdentity
*/


    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

    DECLARE
	   @sDocHandle	  INT,
	   @sDtlDocHandle			INT,
	   @sBeginTranCount INT   = 0,
	   @sRecCount	  INT	  = 0,
	   @sRuningIndex INT	  = 1,
	   @sRowID	  BIGINT	  = 0,
	   @sMDContactRid BIGINT = 0,
	   @sNow		  DATETIME2 = dbo.fnUTC8Now();

    DECLARE @sRtn TABLE (RowID BIGINT);

    --SELECT RowID FROM @sRtn AS sr; RETURN;

    declare @RowIDTmp TABLE (
	    	RowID		BIGINT
	    );

	declare @RowIDTmp_Ignore TABLE (
	    	RowID		BIGINT
	    );


	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML
	
	--[dbo].[eVIPRollTranInTouch] Data
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #sDataSet
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
			RowID bigint,
			wCompNo INT,
			wLatitude numeric(11, 6),
			wLongitude numeric(11, 6),
			wPublicIP VARCHAR(20),
			wRollTranNo VARCHAR(14),
			wSeq INT,
			wCurDateTime datetime2(7),
			wRemark nvarchar(200),
			wStatus CHAR(1),
			wUpdDt DATETIME2(7),
			wUpdBy BIGINT,
			wRecordDatetime DATETIME2(7),
			wIsAPI CHAR(1)
	)

	EXEC sp_xml_preparedocument @sDtlDocHandle OUTPUT, @pDtlAgentXML

	--[dbo].[GetVIPInTouchAgentIdentity] Data
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #sAgentDataSet
	FROM OPENXML (@sDtlDocHandle, 'DataSet/Record', 1)
	WITH (
		[RowID] bigint
      ,[wTableRid] bigint
      ,[wTableName] VARCHAR(50)
      ,[wAuthIdentity] VARCHAR(10)
	)

	EXEC sp_xml_preparedocument @sDtlDocHandle OUTPUT, @pDtlStaffXML
	--[dbo].[GetVIPServiceStaff] Data
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #sStaffDataSet
	FROM OPENXML (@sDtlDocHandle, 'DataSet/Record', 1)
	WITH (
		[RowID] bigint
      ,[wTableRid] bigint
      ,[wTableName] VARCHAR(50)
      ,[wUsrRID] bigint
	)



	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		IF (@pActionType = 'I' OR @pActionType = 'U') BEGIN
			insert into @RowIDTmp EXEC [spa].[SetVIPRollTranInTouch] 
				@pXML, @pMainCompNo, @pActionType,
				@pErrCode = @pErrCode OUTPUT, -- int
			    @pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)

				UPDATE #sAgentDataSet SET [wTableRid] = (select top 1 RowID from @RowIDTmp)
				SET @pDtlAgentXML = (SELECT * from #sAgentDataSet FOR XML RAW('Record'), ROOT('DataSet'))
				
				INSERT INTO @RowIDTmp_Ignore EXEC [spa].[SetVIPInTouchAgentIdentity]
				@pDtlAgentXML, @pMainCompNo, @pActionType,
				@pErrCode = @pErrCode OUTPUT, -- int
				@pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)

				UPDATE #sStaffDataSet SET [wTableRid] = (select top 1 RowID from @RowIDTmp)
				SET @pDtlStaffXML = (SELECT * from #sStaffDataSet FOR XML RAW('Record'), ROOT('DataSet'))
				
				INSERT INTO @RowIDTmp_Ignore EXEC [spa].[SetVIPServiceStaff]
				@pDtlStaffXML, @pMainCompNo, @pActionType,
				@pErrCode = @pErrCode OUTPUT, -- int
				@pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)

		END
		--ELSE IF (@pActionType = 'U') BEGIN
		--	INSERT INTO @RowIDTmp EXEC [spa].[SetVIPRollTranInTouch] 
		--			@pXML, @pActionType,
		--			@pErrCode = @pErrCode OUTPUT, -- int
		--			@pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)

		--		UPDATE #sAgentDataSet SET [wTableRid] = (select top 1 RowID from @RowIDTmp)
		--		SET @pDtlAgentXML = (SELECT * from #sAgentDataSet FOR XML RAW('Record'), ROOT('DataSet'))

		--		INSERT INTO @RowIDTmp_Ignore EXEC [spa].[SetVIPInTouchAgentIdentity]
		--		@pDtlAgentXML, @pActionType,
		--		@pErrCode = @pErrCode OUTPUT, -- int
		--		@pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)

		--		UPDATE #sStaffDataSet SET [wTableRid] = (select top 1 RowID from @RowIDTmp)
		--		SET @pDtlStaffXML = (SELECT * from #sStaffDataSet FOR XML RAW('Record'), ROOT('DataSet'))

		--		INSERT INTO @RowIDTmp_Ignore EXEC [spa].[SetVIPServiceStaff]
		--		@pDtlStaffXML, @pActionType,
		--		@pErrCode = @pErrCode OUTPUT, -- int
		--		@pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)
		--END

			SELECT
	        	RowID = RowID
	        FROM
	        	@RowIDTmp 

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

    EXEC sp_xml_removedocument @sDocHandle;

	IF OBJECT_ID('tempdb..#sDataSet') IS NOT NULL
			DROP TABLE #sDataSet

	IF OBJECT_ID('tempdb..#sAgentDataSet') IS NOT NULL
		DROP TABLE #sAgentDataSet

	IF OBJECT_ID('tempdb..#sStaffDataSet') IS NOT NULL
		DROP TABLE #sStaffDataSet

END;

GO
