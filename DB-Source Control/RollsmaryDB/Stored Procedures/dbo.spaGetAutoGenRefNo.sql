SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spaGetAutoGenRefNo] (
	/*		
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
	@pCompNo AS INT,
	@pLocationGrp varchar(15),
	@pType AS VARCHAR(20), -- IOU, SIOU, CHIPI, CAPITALM, IOURMB,CAPITALH	
	@rtn AS VARCHAR(15) OUTPUT
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sNoOfRecord INT,
		@sTableName VARCHAR(50),
		@sRefNoLen INT,
		@sLenItemCode VARCHAR(50),
		@sPrefix NVARCHAR(5) = '',
		@sSeqNo BIGINT = 0,
		@sSuffix NVARCHAR(5) = '',
		@sLocationCode NVARCHAR(5),
		@sYear VARCHAR(4) = '',
		@sMth VARCHAR(2) = '',
		@sDay VARCHAR(2) = ''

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
							WHEN 'CAPITALF' THEN 'AUTOGEN_IOU_REFNOLEN' 
							WHEN 'F_TOURNO' THEN 'AUTOGEN_FTOURNO_REFNOLEN' 
							WHEN 'Y_TRAN' THEN 'AUTOGEN_YTRAN_REFNOLEN' 
							WHEN 'F_TRAN' THEN 'AUTOGEN_FTRAN_REFNOLEN' 
							WHEN 'B_TRAN' THEN 'AUTOGEN_BTRAN_REFNOLEN' 
							WHEN 'A_TRAN' THEN 'AUTOGEN_ATRAN_REFNOLEN' 
							WHEN 'FB_TRAN' THEN 'AUTOGEN_FBTRAN_REFNOLEN'
							WHEN 'ROVE' THEN 'AUTOGEN_ROVE_REFNOLEN' 
							WHEN 'OA' THEN 'AUTOGEN_OA_REFNOLEN'
							WHEN 'POKER' THEN 'AUTOGEN_POKER_REFNOLEN'
							WHEN 'P_TRAN' THEN 'AUTOGEN_PTRAN_REFNOLEN' END,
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
							WHEN 'CAPITALF' THEN 'CapitalFRefNo'
							WHEN 'F_TOURNO' THEN 'F_TOURNO' 
							WHEN 'Y_TRAN' THEN 'eOperateTranRefNo' 
							WHEN 'F_TRAN' THEN 'eForeignTranRefNo' 
							WHEN 'B_TRAN' THEN 'eBPlayTranRefNo'
							WHEN 'A_TRAN' THEN 'eAPlayTranRefNo' 
							WHEN 'FB_TRAN' THEN 'eFBPlayTranRefNo'
							WHEN 'ROVE' THEN 'ROVEREFNO'
							WHEN 'OA' THEN 'OAREFNO' 
							WHEN 'POKER' THEN 'POKERREFNO'
							WHEN 'P_TRAN' THEN 'ePPlayTranRefNo' END,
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
							WHEN 'CAPITALF' THEN '' 
							WHEN 'F_TOURNO' THEN '' 
							WHEN 'Y_TRAN' THEN '' 
							WHEN 'F_TRAN' THEN '' 
							WHEN 'B_TRAN' THEN ''
							WHEN 'A_TRAN' THEN ''
							WHEN 'FB_TRAN' THEN ''
							WHEN 'ROVE' THEN ''
							WHEN 'OA' THEN ''
							WHEN 'POKER' THEN ''
							WHEN 'P_TRAN' THEN '' END,
		@sYear = CASE @pType
					WHEN 'A_TRAN' THEN Convert(VARCHAR(4), FORMAT(GetDate(), 'yyyy'))
					WHEN 'P_TRAN' THEN Convert(VARCHAR(4), FORMAT(GetDate(), 'yyyy'))
					ELSE '' END,
		@sMth = CASE @pType
					WHEN 'A_TRAN' THEN Convert(VARCHAR(4), FORMAT(GetDate(), 'MM'))
					WHEN 'P_TRAN' THEN Convert(VARCHAR(4), FORMAT(GetDate(), 'MM'))
					ELSE '' END,
		@sDay = CASE @pType
					WHEN 'A_TRAN' THEN Convert(VARCHAR(4), FORMAT(GetDate(), 'dd'))
					WHEN 'P_TRAN' THEN Convert(VARCHAR(4), FORMAT(GetDate(), 'dd'))
					ELSE '' end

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
									WHEN 'CAPITALF' THEN 'FI'
									WHEN 'F_TOURNO' THEN 'FR' 
									WHEN 'Y_TRAN' THEN 'YTA' 
									WHEN 'F_TRAN' THEN 'FTA' 
									WHEN 'B_TRAN' THEN 'BTA'
									WHEN 'A_TRAN' THEN ''
									WHEN 'FB_TRAN' THEN 'FBP'
									WHEN 'ROVE' THEN ''
									WHEN 'OA' THEN 'OA'
									WHEN 'POKER' THEN 'PTA'
									WHEN 'P_TRAN' THEN 'PATA' END

		-------------------------------------------------------------------------

		INSERT INTO mSeqNo (
			wCompNo,
			wTableCode,
			wSeqNo,
			wPrefix,
			wYear,
			wMth,
			wDay
			)
		SELECT @pCompNo,
			@sTableName,
			(CAST(@pCompNo AS BIGINT) * 1),
			@sPrefix,
			@sYear,
			@sMth,
			@sDay
	END

	---------------------------------------------------------------------------------------------
	-- Check Refer No Duplicate
	DECLARE @sYear_tmp VARCHAR(4), @sMth_tmp VARCHAR(2), @sDay_tmp VARCHAR(2)

	SELECT @sSeqNo = wSeqNo,
		@sPrefix = wPrefix,
		@sYear_tmp = wYear,
		@sMth_tmp = wMth,
		@sDay_tmp = wDay
	FROM [dbo].[mSeqNo] with (index(PI_mSeqNo01), xlock) 
	WHERE wCompNo = @pCompNo
		AND wTableCode = @sTableName;

	--A Tran need reset seqno every Day
	IF(@pType IN ('A_TRAN', 'P_TRAN') AND 
	(@sYear_tmp != @sYear OR @sMth_tmp != @sMth OR @sDay_tmp != @sDay))
	BEGIN
		SET @sSeqNo = 0
	END
	---------------------------------------------------------------------------------------------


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
	ELSE IF (@pType = 'CAPITALF')
	BEGIN

		SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord) 
		
		IF (@pType = 'CAPITALF')
		BEGIN
			WHILE (
					SELECT COUNT(*)
					FROM eCapitalTran
					WHERE wType = 'F'
						AND wRefNo = @rtn
					) != 0
			BEGIN
				SET @sNoOfRecord = @sNoOfRecord + 1;
				SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord) 
			END
		END

	END
	ELSE IF (@pType = 'Y_TRAN')
	BEGIN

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
	----Add on 26-6-2018 by Derrick
	ELSE IF (@pType = 'A_TRAN')
	BEGIN
		SET @sRefNoLen = 4

		--SET @sPrefix = ''
		SET @rtn = 'ATA' + @sPrefix + RIGHT(@sYear,2) + @sMth + @sDay + ISNULL(REPLICATE('0', @sRefNoLen - LEN(Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord)
		
		WHILE (
				SELECT COUNT(*)
				FROM eRollingCentre
				WHERE wRefNo = @rtn
				) != 0
		BEGIN
			SET @sNoOfRecord = @sNoOfRecord + 1;
			SET @rtn = 'ATA' + @sPrefix + RIGHT(@sYear,2) + @sMth + @sDay + ISNULL(REPLICATE('0', @sRefNoLen - LEN(Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord)
		END
	END
	ELSE IF (@pType = 'P_TRAN')
	BEGIN

		SET @sRefNoLen = 4

		--SET @sPrefix = ''
		SET @rtn = @sPrefix + RIGHT(@sYear,2) + @sMth + @sDay + ISNULL(REPLICATE('0', @sRefNoLen - LEN(Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord)
		
		WHILE (
				SELECT COUNT(*)
				FROM eRollingCentre
				WHERE wRefNo = @rtn
				) != 0
		BEGIN
			SET @sNoOfRecord = @sNoOfRecord + 1;
			SET @rtn = @sPrefix + RIGHT(@sYear,2) + @sMth + @sDay + ISNULL(REPLICATE('0', @sRefNoLen - LEN(Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord)
		END
	END
	---------------------------------------
	ELSE IF (@pType = 'FB_TRAN')
	BEGIN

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
	ELSE IF (@pType = 'ROVE')
	BEGIN
		SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode
		PRINT @rtn;
		WHILE (
				SELECT COUNT(*)
				FROM dbo.eRoveTran AS ert
				WHERE ert.wReportNo = @rtn AND ert.wCompNo = @pCompNo
				) != 0
		BEGIN
			SET @sNoOfRecord = @sNoOfRecord + 1;
			SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode
		END
	END
	ELSE IF (@pType = 'OA')
	BEGIN
	     
		SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode

		WHILE (
				SELECT COUNT(*)
				FROM dbo.eIOUTranOA oa
				WHERE oa.wOARefNo = @rtn
				) != 0
	     BEGIN
			 SET @sNoOfRecord = @sNoOfRecord + 1;
			 SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode
		END
	END
	ELSE IF (@pType = 'POKER')
	BEGIN
		SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode
		PRINT @rtn;
		WHILE (
				SELECT COUNT(*)
				FROM SUNERP.dbo.PokerTran AS ert
				WHERE ert.RefNo = @rtn AND ert.CompNo = @pCompNo
				) != 0
		BEGIN
			SET @sNoOfRecord = @sNoOfRecord + 1;
			SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode
		END
	END

	--select @rtn    
	IF (@pType = 'CHIPI_D')
	BEGIN
		--For eChipTranRefNo IF Seq No > 999999 Then Set To 1 
		--eChipTranRefNo Format = 'D' + Year Last 2 Char + Seq No. D14000001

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
	ELSE IF (@pType = 'A_TRAN')
	BEGIN

		SET @sRefNoLen = 4

		UPDATE mSeqNo
		SET wSeqNo = @sSeqNo + @sNoOfRecord,
			wYear = @sYear,
			wMth = @sMth,
			wDay = @sDay,
			@rtn = 'ATA' + @sPrefix + RIGHT(@sYear,2) + @sMth + @sDay + ISNULL(REPLICATE('0', @sRefNoLen - LEN(Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord)
		WHERE wCompNo = @pCompNo
			AND wTableCode = @sTableName;
	END
	ELSE IF (@pType = 'P_TRAN')
	BEGIN

		SET @sRefNoLen = 4

		UPDATE mSeqNo
		SET wSeqNo = @sSeqNo + @sNoOfRecord,
			wYear = @sYear,
			wMth = @sMth,
			wDay = @sDay,
			@rtn = @sPrefix + RIGHT(@sYear,2) + @sMth + @sDay + ISNULL(REPLICATE('0', @sRefNoLen - LEN(Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + Convert(VARCHAR(15), @sSeqNo + @sNoOfRecord)
		WHERE wCompNo = @pCompNo
			AND wTableCode = @sTableName;
	END
	ELSE IF (@pType = 'CAPITALF')
	BEGIN
		UPDATE mSeqNo
		SET wSeqNo = wSeqNo + @sNoOfRecord,
			@rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(Convert(VARCHAR(15), wSeqNo + @sNoOfRecord))), '') + Convert(VARCHAR(15), wSeqNo + @sNoOfRecord)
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
