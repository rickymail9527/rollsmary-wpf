SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [apiSet].[SUNVIP_SetTipsTran] (
    /*
		SUNVIP SUNVIP_SetTipsTran
	*/
    @pXML AS  XML, --TipsTran
	@pDtlXML AS XML, --TipsTranDtl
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
	   @sNow		  DATETIME2 = dbo.fnUTC8Now(),
	   @pVIPRollTranInTouchRowID BIGINT = 0,
	   @TipsTranRowID BIGINT = 0;

    DECLARE @sRtn TABLE (RowID BIGINT);
  --  SELECT RowID FROM @sRtn AS sr; RETURN;

		 declare @RowIDTmp TABLE (
	    	RowID		BIGINT
	    );

		declare @RowIDTmp_Ignore TABLE (
	    	RowID		BIGINT
	    );

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML

	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #sDataSet
	FROM OPENXML (@sDocHandle, 'DataSet/Record', 1)
	WITH (
			RowID bigint,
			wRegion VARCHAR(10),
			wCompNo int,
			wCageCodeIn varchar(14),
			wDate date,
			wShift char(1),
			wCurDateTime datetime2(7),
			wCrtBy BIGINT, 
			wCurrCode_Org varchar(3),
			wAmount_Org numeric(18,4),
			wPayMethod varchar(15),
			wRemark_Org nvarchar(500),
			wRefNo varchar(30),
			wCurrCode varchar(3),
			wAmount numeric(18,4),
			wRemark nvarchar(500),
			wTranDateTime datetime2(7),
			wTranBy BIGINT,
			wUpdBy BIGINT,
			wUpdDt datetime2(7),
			wStatus char(1)   
	)

	EXEC sp_xml_preparedocument @sDtlDocHandle OUTPUT, @pDtlXML


	SELECT
	    wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), 
	    *
	INTO
	    #sDtlDataSet
	FROM OPENXML (@sDtlDocHandle, 'DataSet/Record', 1)
	WITH (
			RowID bigint,
			wTipsTranRowID bigint,
			wType varchar(10),
			wAgentCodeIn varchar(14),
			wUsrRID bigint
	)

	BEGIN TRY
		IF @sBeginTranCount = 0 BEGIN
	        BEGIN TRAN
	    END

		IF (@pActionType = 'I' OR @pActionType = 'U') BEGIN
			 insert into @RowIDTmp EXEC [spa].[SetTipsTran] 
				@pXML, @pActionType,
				@pErrCode = @pErrCode OUTPUT, -- int
			    @pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)

				UPDATE #sDtlDataSet SET wTipsTranRowID = (select top 1 RowID from @RowIDTmp)
				SET @pDtlXML = (SELECT * from #sDtlDataSet FOR XML RAW('Record'), ROOT('DataSet'))

				INSERT INTO @RowIDTmp_Ignore EXEC [spa].[SetTipsTranDtl] 
				@pDtlXML, @pActionType,
				@pErrCode = @pErrCode OUTPUT, -- int
			    @pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)

		END
	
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

	SELECT RowID FROM @RowIDTmp AS sr;  

    EXEC sp_xml_removedocument @sDocHandle;

	IF OBJECT_ID('tempdb..#sDataSet') IS NOT NULL
			DROP TABLE #sDataSet

	IF OBJECT_ID('tempdb..#sDtlDataSet') IS NOT NULL
			DROP TABLE #sDtlDataSet

END;

GO
