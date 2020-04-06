SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--//============================================
--//Demo Remark
--//============================================
	/*
	版面：電投-->E城道碼管理V3
	exec [SUNERP].[spq].GetTelebetPropsChipTranList 
		@pCompNo =0
		,@pCageCodeIn =''
		,@pCurrCode =''
		,@pFmDate ='2017-11-13'
		,@pToDate ='2019-11-15'
		,@pYearMth =''
		,@pChipCode ='-1'
		,@pECityPlayType ='-1'
		,@pSysStatus ='-1'
		,@pResponseStatus ='-1'
		,@pPageNum = 1
		,@pPageSize = 999
		,@pSort	= null		
	*/
CREATE PROCEDURE [spq].[GetTelebetPropsChipTranList]
(
 	 @pCompNo INT
	,@pCageCodeIn VARCHAR(14)
	,@pCurrCode VARCHAR(3)
	,@pFmDate DATETIME2(7)
	,@pToDate DATETIME2(7)
	,@pYearMth VARCHAR(6)
	,@pChipCode VARCHAR(10)
	,@pECityPlayType VARCHAR(10)
	,@pSysStatus VARCHAR(5)
	,@pResponseStatus VARCHAR(5)
	,@pPageNum INT
    ,@pPageSize INT
	,@pSort	VARCHAR(200) ='|CrtTimestamp_DESC|'
)
AS
BEGIN
	--//============================================
	--//Opening
	--//============================================
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	--//============================================
	--//Object Return table (for model first)
	--//============================================	

	--DECLARE @RtnTable AS TABLE (
	--	RowNum BIGINT,
	--	RowID	BIGINT	NOT NULL,
	--	CompNo	INT	NOT NULL,	
	--	CageCName	NVARCHAR(30),
	--	CageCodeIn	VARCHAR(14),
	--	CrtTimestamp	DATETIME2,	
	--	YearMth	VARCHAR(6),
	--	ChipCode	VARCHAR(10),
	--	CurrCode	VARCHAR(3),
	--	ECityPlayType VARCHAR(10),
	--	CashChipAmt	NUMERIC(18,4) NOT NULL,
	--	NNChipAmt	NUMERIC(18,4) NOT NULL,
	--	UpdBy	BIGINT,
	--	UpdByCName	NVARCHAR(30),
	--	UpdDT	DATETIME2,
	--	SysStatus	CHAR(1),
	--	ResponseStatus	CHAR(1),
    --	RecordCount	INT	,
	--  RefRID BIGINT
	--)
	--SELECT * FROM @RtnTable ;
	--RETURN;

	--//============================================
	--//Val
	--//============================================
	SET @pCageCodeIn = dbo.fnChangeTelebetLoginCageCodeInToActual(@pCageCodeIn);
	SET @pSort = CASE WHEN ISNULL(@pSort, '') = '' THEN '|CrtTimestamp_DESC|' ELSE @pSort END;
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);
	IF @pPageSize <= 0
          SET @pPageSize = 0		
	
	--//============================================
	--//Process & Output
	--//============================================	
	;WITH 				
	get_mCompany_wCName AS (
		SELECT TABLE_A.wCName AS wCName
			  ,TABLE_A.wCompNo AS wCompNo
		FROM RollsMary.dbo.mCompany AS TABLE_A
	)
	,get_mUsr_wCName AS (
			SELECT 
				TABLE_A.ROWID AS ROWID
				,TABLE_A.wCName AS wCName
			FROM RollsMary.dbo.mUsr AS TABLE_A			
	)
	,get_TelebetPropsChipTran_DataSet AS ( 
		SELECT 
			TABLE_MAIN.RowID	AS RowID
			,TABLE_MAIN.CompNo AS CompNo
			,TABLE_A.wCName AS CageCName
			,TABLE_MAIN.CageCodeIn AS CageCodeIn
			,TABLE_MAIN.CrtTimestamp AS CrtTimestamp
			,TABLE_MAIN.YearMth AS YearMth
			,TABLE_MAIN.ChipCode AS ChipCode
			,TABLE_MAIN.CurrCode AS CurrCode
			,TABLE_MAIN.ECityPlayType AS ECityPlayType
			,TABLE_MAIN.CashChipAmt AS CashChipAmt
			,TABLE_MAIN.NNChipAmt AS NNChipAmt
			,TABLE_MAIN.UpdBy AS UpdBy
			,TABLE_B.wCName AS UpdByCName
			,TABLE_MAIN.UpdDT AS UpdDT
			,TABLE_MAIN.SysStatus AS SysStatus
			,TABLE_MAIN.ResponseStatus AS ResponseStatus
			,TABLE_MAIN.RefRID AS RefRID
		FROM sunerp.dbo.TelebetPropsChipTran AS TABLE_MAIN	
			LEFT JOIN get_mCompany_wCName AS TABLE_A ON TABLE_A.wCompNo= TABLE_MAIN.CompNo
			LEFT JOIN get_mUsr_wCName AS TABLE_B ON TABLE_B.ROWID = TABLE_MAIN.UpdBy
		WHERE (TABLE_MAIN.CompNo = @pCompNo OR ISNULL(@pCompNo, 0) = 0)
			AND (TABLE_MAIN.CageCodeIn = @pCageCodeIn OR ISNULL(@pCageCodeIn, '') = '')
			AND (TABLE_MAIN.CurrCode = @pCurrCode OR ISNULL(@pCurrCode, '') = '')
			AND ( (@pFmDate IS NULL AND @pToDate IS NULL) OR TABLE_MAIN.CrtTimestamp BETWEEN @pFmDate AND @pToDate)	
			AND (@pYearMth = '' OR TABLE_MAIN.YearMth LIKE '%' + @pYearMth + '%')			
			AND (TABLE_MAIN.ChipCode = @pChipCode OR ISNULL(@pChipCode, '') = '-1')
			AND (TABLE_MAIN.ECityPlayType = @pECityPlayType OR ISNULL(@pECityPlayType, '') = '-1')
			AND (TABLE_MAIN.SysStatus = @pSysStatus OR ISNULL(@pSysStatus, '') = '-1')
			AND (TABLE_MAIN.ResponseStatus = @pResponseStatus OR ISNULL(@pResponseStatus, '') = '-1')
	)
	,get_Cal_TelebetPropsChipTran_RecordCount AS ( 
			SELECT   
				COUNT(TABLE_A.RowID) AS RecordCount
			 FROM get_TelebetPropsChipTran_DataSet AS TABLE_A
    )
	SELECT
		 ROW_NUMBER() OVER (ORDER BY	
							CASE WHEN CHARINDEX('|CrtTimestamp_DESC|',@pSort) = 1 THEN CrtTimestamp END DESC
							,CASE WHEN CHARINDEX('|CrtTimestamp|',@pSort) = 1 THEN CrtTimestamp END 

							,CASE WHEN CHARINDEX('|YearMth_DESC|',@pSort) = 1 THEN YearMth END DESC
							,CASE WHEN CHARINDEX('|YearMth|',@pSort) = 1 THEN YearMth END 

							,CASE WHEN CHARINDEX('|ChipCode_DESC|',@pSort) = 1 THEN ChipCode END DESC
							,CASE WHEN CHARINDEX('|ChipCode|',@pSort) = 1 THEN ChipCode END 

							,CASE WHEN CHARINDEX('|CurrCode_DESC|',@pSort) = 1 THEN CurrCode END DESC
							,CASE WHEN CHARINDEX('|CurrCode|',@pSort) = 1 THEN CurrCode END 

							,CASE WHEN CHARINDEX('|ECityPlayType_DESC|',@pSort) = 1 THEN ECityPlayType END DESC
							,CASE WHEN CHARINDEX('|ECityPlayType|',@pSort) = 1 THEN ECityPlayType END 

							,CASE WHEN CHARINDEX('|CashChipAmt_DESC|',@pSort) = 1 THEN CashChipAmt END DESC
							,CASE WHEN CHARINDEX('|CashChipAmt|',@pSort) = 1 THEN CashChipAmt END 

							,CASE WHEN CHARINDEX('|NNChipAmt_DESC|',@pSort) = 1 THEN NNChipAmt END DESC
							,CASE WHEN CHARINDEX('|NNChipAmt|',@pSort) = 1 THEN NNChipAmt END 

							,CASE WHEN CHARINDEX('|UpdByCName_DESC|',@pSort) = 1 THEN UpdByCName END DESC
							,CASE WHEN CHARINDEX('|UpdByCName|',@pSort) = 1 THEN UpdByCName END 

							,CASE WHEN CHARINDEX('|UpdDT_DESC|',@pSort) = 1 THEN UpdDT END DESC
							,CASE WHEN CHARINDEX('|UpdDT|',@pSort) = 1 THEN UpdDT END 

							,CASE WHEN CHARINDEX('|SysStatus_DESC|',@pSort) = 1 THEN SysStatus END DESC
							,CASE WHEN CHARINDEX('|SysStatus|',@pSort) = 1 THEN SysStatus END 

							,CASE WHEN CHARINDEX('|ResponseStatus_DESC|',@pSort) = 1 THEN ResponseStatus END DESC
							,CASE WHEN CHARINDEX('|ResponseStatus|',@pSort) = 1 THEN ResponseStatus END 
		 ) AS RowNum
		,TABLE_A.*		
		,TABLE_B.RecordCount
	FROM get_TelebetPropsChipTran_DataSet AS TABLE_A
		,get_Cal_TelebetPropsChipTran_RecordCount AS TABLE_B
	ORDER BY RowNum
		OFFSET @pPageSize * (@pPageNum - 1) ROWS
	FETCH NEXT @pPageSize ROWS ONLY    
		OPTION (RECOMPILE);

	--//============================================
	--//
	--//============================================		   
END
GO
