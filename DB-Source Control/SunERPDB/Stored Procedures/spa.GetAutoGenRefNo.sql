SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[GetAutoGenRefNo] (
	/*		
		Declare @sRtn varchar(15); exec [spa].[GetAutoGenRefNo] 10, '1000000001', 'mac01', 'PTR_A', @sRtn output; select @sRtn;
		------
		select * from SeqNo Where TableCode In ('PitTranRequest')		
	*/
	@pCompNo		INT,
	@pCageCodeIn	VARCHAR(14),
	@pLocationGrp	varchar(15),
	@pType			VARCHAR(20), -- PTR, FO, AHC
	@rtn			VARCHAR(15) OUTPUT
	)
AS
BEGIN
	SET NOCOUNT ON;

	/*
		PTR_A		- Pitpad 帳房用, GEN TICKETNum 以A行頭
		PTR_B		- Pitpad 帳房用, GEN TICKETNum 以B行頭, 優先
		FO			- Pitpad 點餐用
		CUST		- 新實名客人
		AHC			- 個人化凍結下線存款
		PROGRAM		- ProgramCentre RefNo
		PTRAPI		- Pitpad 預約用, GEN TICKETNum 以A行頭
		BALCKLIST   - 黑名單匯入批號,GEN TICKETNum 以BLK行頭
	*/

	DECLARE @sNoOfRecord INT,
		@sTableName VARCHAR(50),
		@sRefNoLen INT,
		@sLenItemCode VARCHAR(50),
		@sPrefix NVARCHAR(5) = '',
		@sSeqNo BIGINT = 0,
		@sSuffix NVARCHAR(5) = '',
		@sLocationCode NVARCHAR(5),
		@sYear VARCHAR(4) = '',
		@sTickType CHAR(1) 

	SET @sLocationCode = isnull((
				SELECT TOP 1 wLocationCode
				FROM RollsMary.dbo.mCompany
				WHERE wLocationGrp = @pLocationGrp
				), '')
	SET @sLocationCode = (CASE WHEN @sLocationCode != '' THEN '-' + @sLocationCode ELSE '' END)
	SELECT @sTickType = SUBSTRING(@pType, CHARINDEX('_', @pType) + 1, LEN(@pType)) WHERE @pType = 'PTR_A' OR @pType = 'PTR_B'
	SELECT @sLenItemCode = CASE @pType 
							WHEN 'PTR_A' THEN 'AUTOGEN_PITREQUEST_REFNOLEN' 
							WHEN 'PTR_B' THEN 'AUTOGEN_PITREQUEST_REFNOLEN' 
							WHEN 'CUST' THEN 'AUTOGEN_CUST_REFNOLEN' 							
							WHEN 'FO' THEN 'AUTOGEN_FODDORDER_REFNOLEN'
							WHEN 'AHC' THEN 'AUTOGEN_AGENTPROFILEHOLDCHIPTRAN_REFNOLEN' 
							WHEN 'PROGRAM' THEN 'AUTOGEN_PROGRAM_REFNOLEN' 
							WHEN 'PTRAPI' THEN 'AUTOGEN_PITREQUEST_REFNOLEN'
							WHEN 'BALCKLIST' THEN 	'AUTOGEN_BALCKLIST_REFNOLEN' 
							END,
		@sTableName = CASE @pType 
							WHEN 'PTR_A' THEN 'PitTranRequest' 
							WHEN 'PTR_B' THEN 'PitTranRequest' 
							WHEN 'CUST' THEN 'Customer'							
							WHEN 'FO' THEN 'PitTranFoodOrder'
							WHEN 'AHC' THEN 'AgentProfileHoldChipTran'
							WHEN 'CREDIT_APP' THEN 'CreditApplication'
							WHEN 'NSLN' THEN 'NonStandardLossNotice'
							WHEN 'PROGRAM' THEN 'ProgramCentre' 
							WHEN 'PTRAPI' THEN 'PitTranRequest_API'
							WHEN 'BALCKLIST' THEN 'BlackListImport'	 
							END,
		@sSuffix = CASE @pType 
							WHEN 'PTR_A' THEN ''
							WHEN 'PTR_B' THEN ''
							WHEN 'CUST' THEN '' 							
							WHEN 'FO' THEN ''
							WHEN 'AHC' THEN ''
							WHEN 'CREDIT_APP' THEN ''
							WHEN 'NSLN' THEN ''
							WHEN 'PROGRAM' THEN '' 
							WHEN 'PTRAPI' THEN ''
							WHEN 'BALCKLIST' THEN ''
							END,
		@sYear = ''
				--CASE @pType
				--	WHEN 'A_TRAN' THEN Convert(VARCHAR(4), FORMAT(GetDate(), 'yyyy'))
				--	ELSE '' end

	-- Get RefNo Length
	SELECT @sRefNoLen = CAST(ItemValue AS INT)
	FROM SysTable
	WHERE ItemCode = @sLenItemCode

	IF (@sRefNoLen IS NULL)
	BEGIN
		SET @sRefNoLen = 5;
	END

	-- Create Record if not found
	BEGIN TRAN

	SET @sNoOfRecord = 1


	IF (
			SELECT COUNT(*)
			FROM SeqNo
			WHERE 
				CompNo = @pCompNo
				AND CageCodeIn = @pCageCodeIn
				AND TableCode = @sTableName
				AND ((@pType != 'PTR_A' AND @pType != 'PTR_B') OR @sTickType = Prefix ) 
			) = 0
	BEGIN
		-- Use for create new record only, if already created, use mSeqNo - wPrefix
		SET @sPrefix = CASE @pType 
									WHEN 'PTR_A' THEN 'A' 
									WHEN 'PTR_B' THEN 'B' 
									WHEN 'CUST' THEN '' 
									WHEN 'FO' THEN 'M'
									WHEN 'AHC' THEN '#'
									WHEN 'CREDIT_APP' THEN 'CR-A-'
									WHEN 'NSLN' THEN 'NSL' 
									WHEN 'PROGRAM' THEN 'P' 
									WHEN 'PTRAPI' THEN 'A' 
									WHEN 'BALCKLIST' THEN 'BLK' 
									END

		-------------------------------------------------------------------------

		INSERT INTO dbo.SeqNo
		(
		    CompNo,
		    CageCodeIn,
		    TableCode,
		    SeqNo,
		    Prefix,
		    SeqYear
		)
		SELECT 
			@pCompNo,
			@pCageCodeIn,
			@sTableName,
			0,
			@sPrefix,
			@sYear
	END

	---------------------------------------------------------------------------------------------
	-- Check Refer No Duplicate
	DECLARE @sYear_tmp VARCHAR(4)

	SELECT @sSeqNo = SeqNo,
		@sPrefix = Prefix,
		@sYear_tmp = SeqYear
	FROM dbo.SeqNo with (index(SeqNo_idx01), xlock) 
	WHERE 
		CompNo = @pCompNo
		AND CageCodeIn = @pCageCodeIn
		AND TableCode = @sTableName
		AND ((@pType != 'PTR_A' AND @pType != 'PTR_B') OR @sTickType = Prefix ) 


	---------------------------------------------------------------------------------------------


	IF (@pType = 'PTR_A' OR @pType = 'PTR_B')
	BEGIN
		SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode

		WHILE (
				SELECT COUNT(*)
				FROM dbo.PitTranRequest ptr
				WHERE 
					ptr.TicketNumber = @rtn
					AND ptr.CompNo = @pCompNo
					AND ptr.CageCodeIn = @pCageCodeIn
				) != 0
		BEGIN
			IF (@sSeqNo + @sNoOfRecord > 999)
			BEGIN
				SET @sSeqNo = @sSeqNo + @sNoOfRecord - 999
			END

			SET @sNoOfRecord = @sNoOfRecord + 1;
			SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode
		END
	END	
	ELSE IF (@pType = 'CUST')
	BEGIN
	     
		SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode

		WHILE (
				SELECT COUNT(*)
				FROM dbo.Customer c
				WHERE c.CustomerID = @rtn
				) != 0
	     BEGIN
			 SET @sNoOfRecord = @sNoOfRecord + 1;
			 SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode
		END
	END
	ELSE IF (@pType = 'FO')
	BEGIN
	     
		SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode

		WHILE (
				SELECT COUNT(*)
				FROM dbo.PitTranFoodOrder ptfo
				WHERE ptfo.OrderTranNo = @rtn
				) != 0
	     BEGIN
			 SET @sNoOfRecord = @sNoOfRecord + 1;
			 SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode
		END
	END
	ELSE IF (@pType = 'AHC')
	BEGIN
	     
		SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode

		WHILE (
				SELECT COUNT(*)
				FROM dbo.AgentProfileHoldChipTran aphct
				WHERE aphct.RequestRefNo = @rtn
				) != 0
	     BEGIN
			 SET @sNoOfRecord = @sNoOfRecord + 1;
			 SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode
		END
	END
	ELSE IF (@pType = 'CREDIT_APP')
	BEGIN
	     
		SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode
		WHILE (
				SELECT COUNT(1)
				FROM dbo.CreditApplication aphct
				WHERE aphct.RefNo = @rtn
				) != 0
	     BEGIN
			 SET @sNoOfRecord = @sNoOfRecord + 1;
			 SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode
		END
	END	
	ELSE IF (@pType = 'NSLN')
	BEGIN
	     
		SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode
		WHILE (
				SELECT COUNT(1)
				FROM dbo.NonStandardLossNotice aphct
				WHERE aphct.RefNo = @rtn
				) != 0
	     BEGIN
			 SET @sNoOfRecord = @sNoOfRecord + 1;
			 SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode
		END
	END
	ELSE IF (@pType = 'PROGRAM')
	BEGIN
	     
		SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode
		WHILE (
				SELECT COUNT(1)
				FROM dbo.ProgramCentre aphct
				WHERE aphct.RefNo = @rtn
				) != 0
	     BEGIN
			 SET @sNoOfRecord = @sNoOfRecord + 1;
			 SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode
		END
	END		
	ELSE IF (@pType = 'PTRAPI')
	BEGIN
	     		SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode		
		WHILE (
				SELECT COUNT(*)
				FROM dbo.PitTranRequest_Api ptr
				WHERE 
					ptr.TicketNumber = @rtn
					AND ptr.CompNo = @pCompNo
					AND ptr.CageCodeIn = @pCageCodeIn
				) != 0
		BEGIN
			IF (@sSeqNo + @sNoOfRecord > 999)
			BEGIN
				SET @sSeqNo = @sSeqNo + @sNoOfRecord - 999
			END

			SET @sNoOfRecord = @sNoOfRecord + 1;
			SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode
		END
	END	
	ELSE IF (@pType = 'BALCKLIST')
	BEGIN
	     		SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode		
		WHILE (
				SELECT COUNT(*)
				FROM dbo.PitTranRequest_Api ptr
				WHERE 
					ptr.TicketNumber = @rtn
					AND ptr.CompNo = @pCompNo
					AND ptr.CageCodeIn = @pCageCodeIn
				) != 0
		BEGIN
			IF (@sSeqNo + @sNoOfRecord > 999)
			BEGIN
				SET @sSeqNo = @sSeqNo + @sNoOfRecord - 999
			END

			SET @sNoOfRecord = @sNoOfRecord + 1;
			SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode
		END
	END	
	-- the minimum len of number is @sRefNoLen, eg. 000013
	UPDATE SeqNo
	SET SeqNo = SeqNo + @sNoOfRecord,
		@rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(Convert(VARCHAR(15), SeqNo + @sNoOfRecord))), '') + Convert(VARCHAR(15), SeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode
	WHERE 
		CompNo = @pCompNo
		AND CageCodeIn = @pCageCodeIn
		AND TableCode = @sTableName
		AND ((@pType != 'PTR_A' AND @pType != 'PTR_B') OR @sTickType = Prefix ) 
	
	
	COMMIT;
END



GO
