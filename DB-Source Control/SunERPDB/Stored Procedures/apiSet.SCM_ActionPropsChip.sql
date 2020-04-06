SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [apiSet].[SCM_ActionPropsChip]
(
	@pZoneCd		VARCHAR(10),
	@pYearMth		VARCHAR(6),
	@pECityPlayType VARCHAR(10),	
	@pCashChipAmt	NUMERIC(18, 4),
	@pNNChipAmt		NUMERIC(18, 4),
	@pRefId			BIGINT,
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	--//============================================
	--//Val
	--//============================================
	SET NOCOUNT ON;

	SET @pErrCode = 0
	SET @pErrMsg = ''

	--DECLARE @vRtn TABLE (RowID BIGINT	--A for Agent , C for customer
	--					)

	DECLARE @tempCount			INTEGER = 0
	DECLARE @temp_GetCompCode	INTEGER = 0
	DECLARE @temp_finalOutputRowID	BIGINT 
	DECLARE @temp_inputJson_Object	NVARCHAR(MAX)
	DECLARE @temp_mainCompNo INT= 0

	CREATE TABLE #tempResult_input
	(	
			RowID BIGINT
			, CompNo INT
			, CageCodeIn VARCHAR(14)
			, CrtTimestamp DATETIME2(7)
			, YearMth VARCHAR(6)
			, ECityPlayType VARCHAR(10)
			, CurrCode VARCHAR(3)
			, ChipCode VARCHAR(10)
			, CashChipAmt NUMERIC(18, 4)
			, NNChipAmt NUMERIC(18, 4)
			, SysStatus CHAR(1)
			, ResponseStatus CHAR(1)
			, RefRID BIGINT
			, UpdBy BIGINT
			, UpdDT DATETIME2(7)
			, RecordState VARCHAR(1)
	)
	--//============================================
	--//For application's api to create model first coding(please uncomment when you need)
	--//Return object
	--//============================================
	--SELECT 
	--	cast(@temp_finalOutputRowID as bigint) AS RowID
	--RETURN
	
	--//============================================
	--//input checking
	--//============================================
	--//[@pZoneCd]
	--//============================================
	SET @tempCount = (SELECT COUNT(1)
					  FROM sunerp.dbo.TelebetCompSet AS tempTable
					  WHERE tempTable.zoneCD = @pZoneCd)

	IF (@tempCount) = 0
		BEGIN
				SET @pErrCode = 4008
				SET @pErrMsg = 'ERR_ZONE_NOT_FOUND'
				Return;
		END
	ELSE IF (@tempCount) >= 2 
		BEGIN
				SET @pErrCode = 4009
				SET @pErrMsg = 'ERR_ZONE_NOT_FOUND'
				Return
		END

	--//============================================
	--//[@pYearMth]
	--//============================================
	IF (LEN(@pYearMth)) <> 6
		BEGIN
				SET @pErrCode = 4010
				SET @pErrMsg = 'ERR_YEARMTH_DATEFORMAT'
				Return
		END

	BEGIN TRY
		IF ISDATE(CONVERT(Datetime, @pYearMth+'28', 112)) <> 1   --dateformat(112) is yyyymmdd(20060228) ,*28 as day
			BEGIN
					SET @pErrCode = 4010
					SET @pErrMsg = 'ERR_YEARMTH_DATEFORMAT'
					Return
			END
	END TRY
	BEGIN CATCH;
			BEGIN
					SET @pErrCode = 4010
					SET @pErrMsg = 'ERR_YEARMTH_DATEFORMAT'
					Return
			END    
	END CATCH

	--//============================================
	--//[@pECityPlayType]
	--//============================================
	IF (LEN(@pECityPlayType)) <> 2
		BEGIN
				SET @pErrCode = 4011
				SET @pErrMsg = 'ERR_ECITYPLAYTYPE_NOT_FOUND'
				Return
		END

	IF (SELECT 
			(CASE
				WHEN UPPER(@pECityPlayType) = 'TB' THEN 1
				WHEN UPPER(@pECityPlayType) = 'EB' THEN 1
				ELSE 0
			END)
		) = 0
		BEGIN
				SET @pErrCode = 4011
				SET @pErrMsg = 'ERR_ECITYPLAYTYPE_NOT_FOUND'
				Return
		END

	--//============================================
	--//[@pCashChipAmt] [@pNNChipAmt]
	--//============================================
	IF (ISNUMERIC(@pCashChipAmt)) = 0 
		BEGIN
			SET @pErrCode = 4012
			SET @pErrMsg = 'ERR_CASHCHIPAMOUNT_FORMAT'
			Return
		END

	IF (ISNUMERIC(@pNNChipAmt)) = 0 
		BEGIN
			SET @pErrCode = 4012
			SET @pErrMsg = 'ERR_NNCHIPAMOUNT_FORMAT'
			Return
		END

	IF (@pCashChipAmt)=0 AND (@pNNChipAmt)=0
		BEGIN
			SET @pErrCode = 4013
			SET @pErrMsg = 'ERR_CASHCHIPAMOUNT_OR_NNCHIPAMOUNT_FORMAT'
			Return
		END

	IF (@pCashChipAmt) < 0
		BEGIN
			IF (@pNNChipAmt) > 0
				BEGIN
					SET @pErrCode = 4013
					SET @pErrMsg = 'ERR_CASHCHIPAMOUNT_OR_NNCHIPAMOUNT_FORMAT'
					Return
				END
		END
	ELSE IF (@pCashChipAmt) > 0
		BEGIN
			IF (@pNNChipAmt) < 0
				BEGIN
					SET @pErrCode = 4013
					SET @pErrMsg = 'ERR_CASHCHIPAMOUNT_OR_NNCHIPAMOUNT_FORMAT'
					Return
				END
		END

	--//============================================
	--//[@pRefId]
	--//============================================
	--N/A

	--//============================================
	--//Process	all input value & json
	--//============================================		
	--//Get Company number[CompNo] by zone code[zoneCD]
	--//CurrCode - Only [wCompNo]-[30]-卡卡灣 is [CNY].Other [wCompNo] use [HKD]
	--//SysStatus - I = 要求,S = 成功,F = 拒絕
	--//ResponseStatus - I = 未CALL OUT,S = CALL OUT 成功,F = CALL OUT 失敗
	--//----------------------------------------------
    INSERT INTO #tempResult_input
			(RowID 
			, CompNo 
			, CageCodeIn 
			, CrtTimestamp 
			, YearMth 
			, ECityPlayType 
			, CurrCode 
			, ChipCode
			, CashChipAmt 
			, NNChipAmt
			, SysStatus
			, ResponseStatus
			, RefRID
			, UpdBy
			, UpdDT 
			, RecordState)
	SELECT 	
			0
			,table_A.CompNo
			,table_A.CageCodeIn 
			,SYSDATETIME()
			,@pYearMth
			,UPPER(@pECityPlayType)
			,(CASE	
				WHEN table_A.CompNo = 30 THEN 'CNY'
				ELSE 'HKD'
				END)
			,(CASE	
				WHEN UPPER(@pECityPlayType) = 'TB' THEN TelebetChipCode
				WHEN UPPER(@pECityPlayType) = 'EB' THEN EasyBetChipCode
				ELSE ''
				END)
			,@pCashChipAmt
			,@pNNChipAmt
			,'I'
			,'I'
			,@pRefId
			,1000000000
			,SYSDATETIME()
			,'I'
	FROM sunerp.dbo.TelebetCompSet AS table_A
	WHERE table_A.zoneCD = @pZoneCd    

	--//============================================
	--//insert amount value to [ePropChipTran] by company number 
	--//============================================
	SET @temp_inputJson_Object = (SELECT *
								  FROM #tempResult_input
								  FOR JSON AUTO)

	SET @temp_mainCompNo  = (SELECT CompNo
						     FROM #tempResult_input)
								  
	EXEC spa.SetTelebetPropsChipTran @pJSON = @temp_inputJson_Object
									, @pActionType = 'I'  
									, @pMainCompNo = @temp_mainCompNo
									, @pNonceToken = '' 
									, @pErrCode = @pErrCode OUTPUT
									, @pErrMsg = @pErrMsg OUTPUT
									, @pReturnRID = @temp_finalOutputRowID  OUTPUT
									
	--//============================================
	--//Output
	--//============================================
	----//Output new insert value [TelebetPropsChipTran] row ID 
	--//============================================
	SELECT 
		cast(@temp_finalOutputRowID as bigint) AS RowID
	RETURN

	--//============================================
	--//
	--//============================================

END
GO
