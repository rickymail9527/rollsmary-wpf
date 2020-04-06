SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[GetAutoGenRefNo]
(
/*		
		select * from mSysTable Where wItemCode like N'%REFNOLEN%'
		select * from mSeqNo Where wTableCode like N'%REFNO%' Order by wTableCode
		----
		Declare @sRtn varchar(15); exec dbo.spaGetAutoGenRefNo 10, 'mac01', 'IOU', @sRtn output; select @sRtn;
		Declare @sRtn varchar(15); exec dbo.spaGetAutoGenRefNo -1, 'mac01', 'F_TOURNO', @sRtn output; select @sRtn;
		Declare @sRtn varchar(15); exec dbo.spaGetAutoGenRefNo -1, 'mac01', 'CHIPD', @sRtn output; select @sRtn;
		Declare @sRtn varchar(15); exec dbo.spaGetAutoGenRefNo -1, 'aust01', 'F_TOURNO', @sRtn output; select @sRtn;
		Declare @sRtn varchar(15); exec dbo.spaGetAutoGenRefNo -1, 'mac01', 'Y_TRAN', @sRtn output; select @sRtn;
		Declare @sRtn varchar(15); exec dbo.spaGetAutoGenRefNo -1, 'aust01', 'F_TRAN', @sRtn output; select @sRtn;
		------
		select * from mSeqNo Where wTableCode In ('IOUREFNO','ChipIRefNo','CapitalMRefNo','F_SIOUREFNO','Y_SIOUREFNO','C_SIOUREFNO','IOUREFNO',
													'CapitalHRefNo','F_TOURNO','eOperateTranRefNo','eForeignTranRefNo')		
	*/
	@pCompNo		AS INT,
	@pLocationGrp 	AS varchar(15),
	@pType			AS VARCHAR(20), -- IOU, SIOU, CHIPI, CAPITALM, IOURMB,CAPITALH	
	@rtn			AS VARCHAR(15) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sNoOfRecord INT,
		@sTableName VARCHAR(50),
		@sRefNoLen INT,
		@sLenItemCode VARCHAR(50),
		@sPrefix VARCHAR(5) = '',
		@sSeqNo BIGINT = 0,
		@sSuffix VARCHAR(5) = '',
		@sLocationCode VARCHAR(5)

	SET @sLocationCode = isnull((
				SELECT TOP 1 wLocationCode
				FROM mCompany
				WHERE wLocationGrp = @pLocationGrp
				), '')
	SET @sLocationCode = (CASE WHEN @sLocationCode != '' THEN '-' + @sLocationCode ELSE '' END)

	SELECT @sLenItemCode = CASE @pType 
							WHEN 'IOU' THEN 'AUTOGEN_IOU_REFNOLEN' 
							WHEN 'CHIPI' THEN 'AUTOGEN_CHIPI_REFNOLEN' 
							WHEN 'CHIPI_D' THEN 'AUTOGEN_CHIPI_D_REFNOLEN' 
							WHEN 'CAPITALM' THEN 'AUTOGEN_IOU_REFNOLEN' 
							WHEN 'F_SIOU' THEN 'AUTOGEN_SIOU_REFNOLEN' 
							WHEN 'Y_SIOU' THEN 'AUTOGEN_SIOU_REFNOLEN' 
							WHEN 'C_SIOU' THEN 'AUTOGEN_SIOU_REFNOLEN' 
							WHEN 'IOURMB' THEN 'AUTOGEN_IOURMB_REFNOLEN' 
							WHEN 'CAPITALH' THEN 'AUTOGEN_IOU_REFNOLEN' 
							WHEN 'F_TOURNO' THEN 'AUTOGEN_FTOURNO_REFNOLEN' 
							WHEN 'Y_TRAN' THEN 'AUTOGEN_YTRAN_REFNOLEN' 
							WHEN 'F_TRAN' THEN 'AUTOGEN_FTRAN_REFNOLEN' 
							WHEN 'B_TRAN' THEN 'AUTOGEN_BTRAN_REFNOLEN' 
							WHEN 'FB_TRAN' THEN 'AUTOGEN_FBTRAN_REFNOLEN'
							WHEN 'CASH_REFUND' THEN 'AUTOGEN_CASH_REFUND_REFNOLEN' END ,
		@sTableName = CASE @pType 
							WHEN 'IOU' THEN 'IOUREFNO' 
							WHEN 'CHIPI' THEN 'ChipIRefNo' 
							WHEN 'CHIPI_D' THEN 'eChipTranRefNo' 
							WHEN 'CAPITALM' THEN 'CapitalMRefNo' 
							WHEN 'F_SIOU' THEN 'F_SIOUREFNO' 
							WHEN 'Y_SIOU' THEN 'Y_SIOUREFNO' 
							WHEN 'C_SIOU' THEN 'C_SIOUREFNO' 
							WHEN 'IOURMB' THEN 'IOUREFNO' 
							WHEN 'CAPITALH' THEN 'CapitalHRefNo' 
							WHEN 'F_TOURNO' THEN 'F_TOURNO' 
							WHEN 'Y_TRAN' THEN 'eOperateTranRefNo' 
							WHEN 'F_TRAN' THEN 'eForeignTranRefNo' 
							WHEN 'B_TRAN' THEN 'eBPlayTranRefNo'
							WHEN 'FB_TRAN' THEN 'eFBPlayTranRefNo' 
							WHEN 'CASH_REFUND' THEN 'eCashTransferRefund' END,
		@sSuffix = CASE @pType 
							WHEN 'IOU' THEN '' 
							WHEN 'CHIPI' THEN '' 
							WHEN 'CHIPI_D' THEN '' 
							WHEN 'CAPITALM' THEN '' 
							WHEN 'F_SIOU' THEN '' 
							WHEN 'Y_SIOU' THEN '' 
							WHEN 'C_SIOU' THEN '' 
							WHEN 'IOURMB' THEN 'R' 
							WHEN 'CAPITALH' THEN '' 
							WHEN 'F_TOURNO' THEN '' 
							WHEN 'Y_TRAN' THEN '' 
							WHEN 'F_TRAN' THEN '' 
							WHEN 'B_TRAN' THEN ''
							WHEN 'FB_TRAN' THEN '' 
							WHEN 'CASH_REFUND' THEN '' END


	-- Get RefNo Length
	SELECT @sRefNoLen = CAST(wValue AS INT)
	FROM mSysTable
	WHERE wItemCode = @sLenItemCode

	IF (@sRefNoLen IS NULL)
	BEGIN
		SET @sRefNoLen = 5;
	END

	-- Create Record if not found
	BEGIN TRAN

	SET @sNoOfRecord = 1

	IF (
			SELECT COUNT(*)
			FROM mSeqNo
			WHERE wCompNo = @pCompNo
				AND wTableCode = @sTableName
			) = 0
	BEGIN
		-- Use for create new record only, if already created, use mSeqNo - wPrefix
		SET @sPrefix = CASE @pType 
									WHEN 'IOU' THEN '' 
									WHEN 'CHIPI' THEN '' 
									WHEN 'CHIPI_D' THEN 'D' 
									WHEN 'CAPITALM' THEN 'MI' 
									WHEN 'F_SIOU' THEN 'FS' 
									WHEN 'Y_SIOU' THEN 'YS' 
									WHEN 'C_SIOU' THEN 'CS' 
									WHEN 'IOURMB' THEN '' 
									WHEN 'CAPITALH' THEN 'HI' 
									WHEN 'F_TOURNO' THEN 'FR' 
									WHEN 'Y_TRAN' THEN 'YTA' 
									WHEN 'F_TRAN' THEN 'FTA' 
									WHEN 'B_TRAN' THEN 'BTA'
									WHEN 'FB_TRAN' THEN 'FBP' 
									WHEN 'CASH_REFUND' THEN 'TI-R-'
									END

		-------------------------------------------------------------------------
		INSERT INTO mSeqNo (
			wCompNo,
			wTableCode,
			wSeqNo,
			wPrefix
			)
		SELECT @pCompNo,
			@sTableName,
			(CAST(@pCompNo AS BIGINT) * 1),
			@sPrefix
	END

	---------------------------------------------------------------------------------------------
	-- Check Refer No Duplicate
	SELECT @sSeqNo = wSeqNo,
		@sPrefix = wPrefix
	FROM mSeqNo
	WHERE wCompNo = @pCompNo
		AND wTableCode = @sTableName;

	IF (
			@pType = 'IOU'
			OR @pType = 'IOURMB'
			)
	BEGIN
		SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode

		WHILE (
				SELECT COUNT(*)
				FROM eIOUTran
				WHERE wRefNo = @rtn
				) != 0
		BEGIN
			SET @sNoOfRecord = @sNoOfRecord + 1;
			SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode
		END
	END
	ELSE IF (
			@pType = 'CAPITALM'
			OR @pType = 'CAPITALH'
			)
	BEGIN
		-- For Legacy ChipI Import    	
		SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode

		-- 月息單
		IF (@pType = 'CAPITALM')
		BEGIN
			WHILE (
					SELECT COUNT(*)
					FROM eCapitalTran
					WHERE wType = 'M'
						AND wRefNo = @rtn
					) != 0
			BEGIN
				SET @sNoOfRecord = @sNoOfRecord + 1;
				SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode
			END
		END

		-- 
		IF (@pType = 'CAPITALH')
		BEGIN
			WHILE (
					SELECT COUNT(*)
					FROM eCapitalTran
					WHERE wType = 'H'
						AND wRefNo = @rtn
					) != 0
			BEGIN
				SET @sNoOfRecord = @sNoOfRecord + 1;
				SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode
			END
		END
	END
	ELSE IF (@pType = 'Y_TRAN')
	BEGIN
		SELECT @sSeqNo = wSeqNo
		FROM mSeqNo
		WHERE wCompNo = @pCompNo
			AND wTableCode = @sTableName;

		SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode

		WHILE (
				SELECT COUNT(*)
				FROM eOperateTran
				WHERE wRefNo = @rtn
				) != 0
		BEGIN
			SET @sNoOfRecord = @sNoOfRecord + 1;
			SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode
		END
	END
	ELSE IF (@pType = 'F_TRAN')
	BEGIN
		SELECT @sSeqNo = wSeqNo
		FROM mSeqNo
		WHERE wCompNo = @pCompNo
			AND wTableCode = @sTableName;

		SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode

		WHILE (
				SELECT COUNT(*)
				FROM eForeignTran
				WHERE wRefNo = @rtn
				) != 0
		BEGIN
			SET @sNoOfRecord = @sNoOfRecord + 1;
			SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode
		END
	END
	ELSE IF (@pType = 'B_TRAN')
	BEGIN
		SELECT @sSeqNo = wSeqNo
		FROM mSeqNo
		WHERE wCompNo = @pCompNo
			AND wTableCode = @sTableName;

		SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode

		WHILE (
				SELECT COUNT(*)
				FROM eBPlayTran
				WHERE wRefNo = @rtn
				) != 0
		BEGIN
			SET @sNoOfRecord = @sNoOfRecord + 1;
			SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode
		END
	END
	ELSE IF (@pType = 'FB_TRAN')
	BEGIN
		SELECT @sSeqNo = wSeqNo
		FROM mSeqNo
		WHERE wCompNo = @pCompNo
			AND wTableCode = @sTableName;

		SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode

		WHILE (
				SELECT COUNT(*)
				FROM eBPlayTran
				WHERE wRefNo = @rtn
				) != 0
		BEGIN
			SET @sNoOfRecord = @sNoOfRecord + 1;
			SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode
		END
	END
	ELSE IF (@pType = 'CHIPI_D')
	BEGIN
		SELECT @sSeqNo = wSeqNo
		FROM mSeqNo
		WHERE wCompNo = @pCompNo
			AND wTableCode = @sTableName;

		SET @rtn = @sPrefix + RIGHT(YEAR(GETDATE()), 2) + ISNULL(REPLICATE('0', @sRefNoLen - LEN(Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode

		WHILE (
				SELECT COUNT(*)
				FROM eChipTran
				WHERE wRefNo = @rtn
				) != 0
		BEGIN
			IF (@sSeqNo + @sNoOfRecord > 999999)
			BEGIN
				SET @sSeqNo = @sSeqNo + @sNoOfRecord - 999999
			END

			SET @sNoOfRecord = @sNoOfRecord + 1;
			SET @rtn = @sPrefix + RIGHT(YEAR(GETDATE()), 2) + ISNULL(REPLICATE('0', @sRefNoLen - LEN(Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode
		END
	END
	ELSE IF (@pType = 'CASH_REFUND')
	BEGIN
		SELECT @sSeqNo = wSeqNo
		FROM mSeqNo
		WHERE wCompNo = @pCompNo
			AND wTableCode = @sTableName;

		SET @rtn = @sPrefix + RIGHT(YEAR(GETDATE()), 2) + ISNULL(REPLICATE('0', @sRefNoLen - LEN(Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode

		WHILE (
				SELECT COUNT(*)
				FROM CRM.dbo.eCashTransferRefund ectr
				WHERE wRefNo = @rtn
				) != 0
		BEGIN
			IF (@sSeqNo + @sNoOfRecord > 999999)
			BEGIN
				SET @sSeqNo = @sSeqNo + @sNoOfRecord - 999999
			END

			SET @sNoOfRecord = @sNoOfRecord + 1;
			SET @rtn = @sPrefix + RIGHT(YEAR(GETDATE()), 2) + ISNULL(REPLICATE('0', @sRefNoLen - LEN(Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode
		END
	END

	--select @rtn    
	IF (@pType = 'CHIPI_D')
	BEGIN
		--For eChipTranRefNo IF Seq No > 999999 Then Set To 1 
		--eChipTranRefNo Format = 'D' + Year Last 2 Char + Seq No. D14000001
		SELECT @sSeqNo = wSeqNo
		FROM mSeqNo
		WHERE wCompNo = @pCompNo
			AND wTableCode = @sTableName;

		IF (@sSeqNo + @sNoOfRecord > 999999)
		BEGIN
			SET @sSeqNo = @sSeqNo + @sNoOfRecord - 999999
		END
		ELSE
		BEGIN
			SET @sSeqNo = @sSeqNo + @sNoOfRecord
		END

		UPDATE mSeqNo
		SET wSeqNo = @sSeqNo,
			@rtn = @sPrefix + RIGHT(YEAR(GETDATE()), 2) +  ISNULL(REPLICATE('0', @sRefNoLen - LEN(Convert(VARCHAR(15), @sSeqNo))), '') + Convert(VARCHAR(15),@sSeqNo) + @sSuffix + @sLocationCode
		WHERE wCompNo = @pCompNo
			AND wTableCode = @sTableName;
	END
	ELSE
	BEGIN
		-- the minimum len of number is @sRefNoLen, eg. 000013
		UPDATE mSeqNo
		SET wSeqNo = wSeqNo + @sNoOfRecord,
			@rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(Convert(VARCHAR(15), wSeqNo + @sNoOfRecord))), '') + Convert(VARCHAR(15), wSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode
		WHERE wCompNo = @pCompNo
			AND wTableCode = @sTableName;
	END

	COMMIT;
END

GO
