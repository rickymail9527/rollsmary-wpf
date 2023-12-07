SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--//============================================
--//Demo Remark
--//============================================
	/*
	版面：電投-->E城道碼管理V3
	exec [SUNERP].[spq].GetTelebetPropsChipTranListRequest
		@pCompNo =0
		,@pCageCodeIn =''
	*/
CREATE PROCEDURE [spq].[GetTelebetPropsChipTranListRequest]
(
 	 @pCompNo INT
	,@pCageCodeIn VARCHAR(14)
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
	--	RowID	BIGINT	NOT NULL
	--	,CompNo	INT	NOT NULL
	--	,CageCName	NVARCHAR(30)
	--	,CageCodeIn	VARCHAR(14)
	--	,CrtTimestamp	DATETIME2
	--	,YearMth	VARCHAR(6)
	--	,ChipCode	VARCHAR(10)
	--	,CurrCode	VARCHAR(3)
	--	,ECityPlayType VARCHAR(10)
	--	,CashChipAmt	NUMERIC(18,4) NOT NULL
	--	,NNChipAmt	NUMERIC(18,4) NOT NULL
	--	,UpdBy	BIGINT
	--	,UpdByCName	NVARCHAR(30)
	--	,UpdDT	DATETIME2
	--	,SysStatus	CHAR(1)
	--	,ResponseStatus	CHAR(1)
	--	,RefRID BIGINT
	--	,CanClickRejectButton VARCHAR(1)
	--  ,ReservedBy bigint
	--  ,IsReserved	 varchar(1)
	--)
	--SELECT * FROM @RtnTable ;
	--RETURN;

	--//============================================
	--//Val
	--//============================================
	SET @pCageCodeIn = dbo.fnChangeTelebetLoginCageCodeInToActual(@pCageCodeIn);
	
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
			,(CASE
				WHEN (TABLE_MAIN.UUID_ChipB <> '' OR TABLE_MAIN.UUID_Rolling <> '')  THEN 'N'
				ELSE 'Y'
			END) AS CanClickRejectButton,
			TABLE_MAIN.ReservedBy,
		    IIF(ISNULL(mur.wCName, '') = '', 'N', 'Y') AS IsReserved
		FROM sunerp.dbo.TelebetPropsChipTran AS TABLE_MAIN	
			LEFT JOIN get_mCompany_wCName AS TABLE_A ON TABLE_A.wCompNo= TABLE_MAIN.CompNo
			LEFT JOIN get_mUsr_wCName AS TABLE_B ON TABLE_B.ROWID = TABLE_MAIN.UpdBy	 			
			LEFT JOIN RollsMary.dbo.mUsr mur ON  mur.RowID = TABLE_MAIN.ReservedBy
		WHERE(TABLE_MAIN.SysStatus =  'I')
			AND (TABLE_MAIN.CompNo = @pCompNo)
			AND (TABLE_MAIN.CageCodeIn = @pCageCodeIn)
	)
	SELECT
		TABLE_A.RowID,
        TABLE_A.CompNo,
        TABLE_A.CageCName,
        TABLE_A.CageCodeIn,
        TABLE_A.CrtTimestamp,
        TABLE_A.YearMth,
        TABLE_A.ChipCode,
        TABLE_A.CurrCode,
        TABLE_A.ECityPlayType,
        TABLE_A.CashChipAmt,
        TABLE_A.NNChipAmt,
        TABLE_A.UpdBy,
        TABLE_A.UpdByCName,
        TABLE_A.UpdDT,
        TABLE_A.SysStatus,
        TABLE_A.ResponseStatus,
        TABLE_A.RefRID,
        TABLE_A.CanClickRejectButton,
		TABLE_A.ReservedBy,
        TABLE_A.IsReserved	
	FROM get_TelebetPropsChipTran_DataSet AS TABLE_A
	ORDER BY TABLE_A.CrtTimestamp DESC


	--//============================================
	--//
	--//============================================		   
END
GO
