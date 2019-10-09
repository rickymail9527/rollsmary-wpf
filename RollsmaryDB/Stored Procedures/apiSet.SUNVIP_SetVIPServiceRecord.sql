SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [apiSet].[SUNVIP_SetVIPServiceRecord] (
    /*
		SUNVIP SUNVIP_SetVIPServiceRecord
		select * from eVIPService
		select * from eVIPServiceDTL
	*/
    @pXML AS  XML,
	@pXML_DTL AS XML,
	@pDtlAgentXML AS XML,
	@pDtlStaffXML AS XML,
	@pMainCompNo	INT,
	@pActionType	CHAR(1), -- I/U/D
    @pErrCode INT		   = 0 OUTPUT,
    @pErrMsg  NVARCHAR(200) = '' OUTPUT
)
AS
BEGIN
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

	--[dbo].[eVIPService] Data
	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #sDataSet
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
		RowID BIGINT,
			wCompNo INT,
			wLatitude numeric(11, 6),
			wLongitude numeric(11, 6),
			wPublicIP VARCHAR(20),
			wAgentCodeIn VARCHAR(14),
			wInTouchType varchar(20),
			wServiceCategory varchar(20),
			wServiceSubCategory varchar(20),
			wRollTranNo varchar(14),
			wCurDateTime DATETIME2(7),
			wUpdDt DATETIME2(7),
			wUpdBy BIGINT,
			wIsCrossborder CHAR(1),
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
			insert into @RowIDTmp EXEC [spa].[SetVIPService] 
				@pXML, @pXML_DTL, @pMainCompNo, @pActionType,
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
