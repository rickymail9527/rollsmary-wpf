SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [apiSet].[SUNMD_SetTrip] (
    /*
		SUN MD 1.4 SetTrip

		EXEC [apiSet].[SUNMD_SetTrip]
	*/
    @pXML AS  XML,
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
	   @sRecCount	  INT	  = 0,
	   @sRuningIndex INT	  = 1,
	   @sRowID	  BIGINT	  = 0,
	   @sNow		  DATETIME2 = dbo.fnUTC8Now();

    DECLARE @sRtn TABLE (RowID BIGINT);

    --SELECT RowID FROM @sRtn AS sr; RETURN;

    SELECT @pErrCode = 0, @pErrMsg = '';

    EXEC sp_xml_preparedocument @sDocHandle OUTPUT, @pXML;

    SELECT
	   wRowNum = ROW_NUMBER() OVER (ORDER BY wUpdDt),
	   *
    INTO #sDataSet_SUNMD_SetTrip
    FROM
	   OPENXML(@sDocHandle, 'DataSet/Record', 1)
	   WITH (	  RowID BIGINT,
			  wAgentCodeIn VARCHAR(14),
			  wTripTitle NVARCHAR(30),
			  wLocationGrp VARCHAR(15),
			  wStartDateTime DATETIME2,
			  wEndDateTime DATETIME2,
			  wTripType VARCHAR(10),
			  wRemark NVARCHAR(200),
			  wStatus CHAR(1),
			  wCreateDateTime DATETIME2,
			  wCreateBy BIGINT,
			  --wUsrId VARCHAR(15),
			  wUsrRid BIGINT,
			  wUpdDt DATETIME2
		   );

    SET @pXML = (	SELECT TOP 1
				    sdsst.RowID,
				    sdsst.wAgentCodeIn,
				    sdsst.wTripTitle,
				    wLocationGrp = ISNULL(mc.wLocationGrp, 'mac01'),
				    sdsst.wStartDateTime,
				    sdsst.wEndDateTime,
				    wType = 'BOOKING',
				    sdsst.wTripType,
				    wRemark = ISNULL(sdsst.wRemark, ''),
				    wStatus = 'A',
				    wCreateDateTime = @sNow,
				    wCreateBy = ISNULL(sdsst.wUsrRid, 1000000000),
				    wUpdBy = ISNULL(sdsst.wUsrRid, 1000000000),
				    wUpdDt = @sNow,
				    RecordState = CASE WHEN ISNULL(et.RowID, -1) = -1 THEN 'I' ELSE 'U' END
				FROM #sDataSet_SUNMD_SetTrip AS sdsst
				LEFT JOIN mCompany AS mc ON mc.wLocation = sdsst.wLocationGrp
				LEFT JOIN eTrip AS et ON et.RowID = sdsst.RowID
				--LEFT JOIN mUsr AS mu ON mu.wUsrId = sdsst.wUsrId
				FOR XML RAW('Record'), ROOT('DataSet')
			 );

    --SELECT @pXML;

    --INSERT INTO @sRtn
    EXEC spa.SetProcessTrip @pXML = @pXML, -- xml
        @pMainCompNo = NULL, -- int
        @pTestMode = 0, -- int
        @pNonceToken = '', -- varchar(64)
        @pReturnResultSet = 'Y', -- char(1)
        @pErrCode = @pErrCode OUTPUT, -- int
        @pErrMsg = @pErrMsg OUTPUT -- nvarchar(200)

    --SELECT * FROM @sRtn AS sr;
    

    EXEC sp_xml_removedocument @sDocHandle;

END;
GO
