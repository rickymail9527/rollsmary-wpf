SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAutoGenRefNo](
	/*		
		Declare @sRtn varchar(15); exec spq.GetAutoGenRefNo -1, '', 'Y_TRAN', @sRtn output; select @sRtn;
	*/
	@pCompNo AS INT,
	--@pLocationGrp VARCHAR(15), 
	@pLocationCode NVARCHAR(5), --这个是根據pLocationGrp從RollsMary的mCompany獲取
	@pType AS VARCHAR(20), -- Y_TRAN	
	@pKeyValueXML XML, --獲取RollsMary的mSysTable
	@rtn AS VARCHAR(15) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sTableName VARCHAR(50),
		@sRefNoLen INT,
		@sLenItemCode VARCHAR(50),
		@sPrefix NVARCHAR(5) = '',
		@sSeqNo BIGINT = 0,
		@sSuffix NVARCHAR(5) = '',
		--@sLocationCode NVARCHAR(5),
		@sRID BIGINT,
		@sDocKeyValueHandle INT

	DECLARE  @dSysTable TABLE(
	    wItemCode VARCHAR(50) NULL,
	    wValue NVARCHAR(3000)
	);

	EXEC sp_xml_preparedocument @sDocKeyValueHandle OUTPUT, @pKeyValueXML;

	INSERT INTO @dSysTable(wItemCode, wValue)
		(SELECT wItemCode, wValue
			FROM OPENXML (@sDocKeyValueHandle, 'DataSet/Record', 1)
			WITH (wItemCode VARCHAR(50), wValue NVARCHAR(3000))
		);

	--SET @sLocationCode = isnull((
	--			SELECT TOP 1 wLocationCode
	--			FROM mCompany
	--			WHERE wLocationGrp = @pLocationGrp
	--			), '')
	SET @pLocationCode = (CASE WHEN @pLocationCode != '' THEN '-' + @pLocationCode ELSE '' END)

	SELECT @sLenItemCode = CASE @pType 
							WHEN 'Y_TRAN' THEN 'AUTOGEN_YTRAN_REFNOLEN' END,
		   @sTableName = CASE @pType 
							WHEN 'Y_TRAN' THEN 'eOperateTranRefNo' END,
		   @sSuffix = CASE @pType 
							WHEN 'Y_TRAN' THEN '' END

	-- Get RefNo Length
	SELECT @sRefNoLen = CAST(wValue AS INT)
	FROM @dSysTable
	WHERE wItemCode = @sLenItemCode

	IF (@sRefNoLen IS NULL)
	BEGIN
		SET @sRefNoLen = 5;
	END

	-- Create Record if not found
	BEGIN TRAN

	---------------------------------------------------------------------------------------------
	-- Check Refer No Duplicate
	SET @sPrefix = CASE @pType WHEN 'Y_TRAN' THEN 'YTA' END

	--Get New row ID
	EXEC spa.GetRowID @pCompNo
		,@sTableName
		,@pReturnRID = @sRID OUTPUT;

	--select @rtn    
	
	SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(Convert(VARCHAR(15), @sRID))), '') + Convert(VARCHAR(15), @sRID) + @sSuffix + @pLocationCode

	COMMIT;
END
GO
