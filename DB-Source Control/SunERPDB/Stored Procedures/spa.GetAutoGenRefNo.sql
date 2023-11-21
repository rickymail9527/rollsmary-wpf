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
	@pLocationGrp	VARCHAR(15),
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
		ACCTYPEIMP  --AgentAccTypeImport 匯入編號,  GEN RefNo， 以AATI行頭
		REFPROFILE	- 推薦人ID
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
							WHEN  'ACCTYPEIMP' THEN 'AUTOGEN_AgentAccTypeImport_REFNOLEN'
							WHEN 'REFPROFILE' THEN 'AUTOGEN_REFERRERPROFILE_REFNOLEN'
							END,
		@sTableName = CASE @pType 
							WHEN 'PTR_A' THEN 'PitTranRequest' 
							WHEN 'PTR_B' THEN 'PitTranRequest' 
							WHEN 'CUST' THEN 'Customer'							
							WHEN 'FO' THEN 'PitTranFoodOrder'
							WHEN 'AHC' THEN 'AgentProfileHoldChipTran'
							WHEN 'ACCOUNT_APP' THEN 'AccountApplication'
							WHEN 'CREDIT_APP' THEN 'CreditApplication'
							WHEN 'PENALTY_APP' THEN 'Penalty_Application'
							WHEN 'SHARE_APP' THEN 'ShareApplication'
							WHEN 'POINT_APP' THEN 'PointApplication'
							WHEN 'SPECIFICCOMM_APP' THEN 'SpecificCommissionApplication'
							WHEN 'RETURNCOMM_APP' THEN 'ReturnedCommissionApplication'
							WHEN 'AGLABEL_APP' THEN 'AgentLabelApplication'
							WHEN 'ROLLING_APP' THEN 'RollingApplication'
							WHEN 'ACCTINFO_APP' THEN 'AccountInfoApplication'
							WHEN 'REBATE_APP' THEN 'RebateApplication'
							WHEN 'NSLN' THEN 'NonStandardLossNotice'
							WHEN 'PROGRAM' THEN 'ProgramCentre' 
							WHEN 'PTRAPI' THEN 'PitTranRequest_API'
							WHEN 'BALCKLIST' THEN 'BlackListImport'	 
							WHEN 'ACCTYPEIMP' THEN 'AgentAccTypeImport'
							WHEN 'REFPROFILE' THEN 'ReferrerProfile'
							WHEN 'CREDITCONTROL_APP' THEN 'CreditControlApplication'
							WHEN 'INSREBATE_APP' THEN 'InstantRebateApplication'
							WHEN 'MTHENDCOMM_APP' THEN 'MthEndCommissionApplication'
							END,
		@sSuffix = CASE @pType 
							WHEN 'PTR_A' THEN ''
							WHEN 'PTR_B' THEN ''
							WHEN 'CUST' THEN '' 							
							WHEN 'FO' THEN ''
							WHEN 'AHC' THEN ''
							WHEN 'ACCOUNT_APP' THEN ''
							WHEN 'CREDIT_APP' THEN ''
							WHEN 'PENALTY_APP' THEN ''
							WHEN 'SHARE_APP' THEN ''
							WHEN 'POINT_APP' THEN ''
							WHEN 'SPECIFICCOMM_APP' THEN ''
							WHEN 'RETURNCOMM_APP' THEN ''
							WHEN 'AGLABEL_APP' THEN ''
							WHEN 'ROLLING_APP' THEN ''
							WHEN 'ACCTINFO_APP' THEN ''
							WHEN 'REBATE_APP' THEN ''
							WHEN 'NSLN' THEN ''
							WHEN 'PROGRAM' THEN '' 
							WHEN 'PTRAPI' THEN ''
							WHEN 'BALCKLIST' THEN ''
							WHEN 'ACCTYPEIMP' THEN ''
							WHEN 'REFPROFILE' THEN ''
							WHEN 'CREDITCONTROL_APP' THEN ''
							WHEN 'INSREBATE_APP' THEN ''
							WHEN 'MTHENDCOMM_APP' THEN ''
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
									WHEN 'ACCOUNT_APP' THEN 'AC-A-'
									WHEN 'CREDIT_APP' THEN 'CR-A-'
									WHEN 'PENALTY_APP' THEN 'PE-A-'
									WHEN 'SHARE_APP' THEN 'SH-A-'
									WHEN 'POINT_APP' THEN 'PO-A-'
									WHEN 'SPECIFICCOMM_APP' THEN 'SC-A-'
									WHEN 'RETURNCOMM_APP' THEN 'RC-A-'
									WHEN 'AGLABEL_APP' THEN 'AL-A-'
									WHEN 'ROLLING_APP' THEN 'RL-A-'
									WHEN 'ACCTINFO_APP' THEN 'AI-A-'
									WHEN 'REBATE_APP' THEN 'RB-A-'
									WHEN 'NSLN' THEN 'NSL' 
									WHEN 'PROGRAM' THEN 'P' 
									WHEN 'PTRAPI' THEN 'A' 
									WHEN 'BALCKLIST' THEN 'BLK' 
									WHEN 'ACCTYPEIMP' THEN 'AATI'
									WHEN 'REFPROFILE' THEN ''
									WHEN 'CREDITCONTROL_APP' THEN 'CC-A-'
									WHEN 'INSREBATE_APP' THEN 'IR-A-'
									WHEN 'MTHENDCOMM_APP' THEN 'MC-A-'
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
			SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode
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
	ELSE IF (@pType IN ('ACCOUNT_APP', 'CREDIT_APP', 'PENALTY_APP', 'SHARE_APP', 'POINT_APP', 'SPECIFICCOMM_APP', 'RETURNCOMM_APP', 'AGLABEL_APP', 'ROLLING_APP', 'ACCTINFO_APP', 'REBATE_APP', 'CREDITCONTROL_APP', 'INSREBATE_APP', 'MTHENDCOMM_APP'))
	BEGIN
	     
		SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode
		WHILE (
				SELECT 
					COUNT(1)
				FROM 
					dbo.AgentApplication aphct
				WHERE 
					aphct.RecType = @pType
				AND
					aphct.RefNo = @rtn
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
			SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode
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
			SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode
		END
	END	
	ELSE IF (@pType = 'ACCTYPEIMP')
	BEGIN
	  	SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode		
		WHILE (
				SELECT COUNT(*)
				FROM dbo.AgentAccTypeImport aati 
				WHERE 
					aati.ImportKey = @rtn
				) != 0
		BEGIN
			IF (@sSeqNo + @sNoOfRecord > 999)
			BEGIN
				SET @sSeqNo = @sSeqNo + @sNoOfRecord - 999
			END

			SET @sNoOfRecord = @sNoOfRecord + 1;
			SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode
		END
	END
	ELSE IF (@pType = 'REFPROFILE')
	BEGIN
	  	SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode		
		WHILE (
				SELECT COUNT(*)
				FROM dbo.ReferrerProfile rp
				WHERE 
					rp.ReferrerNo = @rtn
				) != 0
		BEGIN

			SET @sNoOfRecord = @sNoOfRecord + 1;
			SET @rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord))), '') + CONVERT(VARCHAR(15), @sSeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode
		END
	END

	-- the minimum len of number is @sRefNoLen, eg. 000013
	UPDATE SeqNo
	SET SeqNo = SeqNo + @sNoOfRecord,
		@rtn = @sPrefix + ISNULL(REPLICATE('0', @sRefNoLen - LEN(CONVERT(VARCHAR(15), SeqNo + @sNoOfRecord))), '') + CONVERT(VARCHAR(15), SeqNo + @sNoOfRecord) + @sSuffix + @sLocationCode
	WHERE 
		CompNo = @pCompNo
		AND CageCodeIn = @pCageCodeIn
		AND TableCode = @sTableName
		AND ((@pType != 'PTR_A' AND @pType != 'PTR_B') OR @sTickType = Prefix ) 
	
	
	COMMIT;
END



GO
