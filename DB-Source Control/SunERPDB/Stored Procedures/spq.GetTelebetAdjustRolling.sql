SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTelebetAdjustRolling]
(
	@pPageNum			INT,
	@pPageSize			INT,
	@pSort				VARCHAR(200) ='|CrtTimestamp_DESC|'

)
AS
BEGIN
	DECLARE @RecordCount INT = 0

	SET @RecordCount = (SELECT COUNT(RowID) FROM [SUNERP].[dbo].[TelebetAdjustRolling])

	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);
	IF @pPageSize <= 0
          SET @pPageSize = 0	

	SELECT tar.RowID, 
			tar.wRollTranRID, 
			tar.wAdmissionID, 
			tar.wCompNo, 
			tar.wCageCodeIn, 
			tar.wDate, 
			tar.wShift, 
			tar.wYear, 
			tar.wMonth, 
			tar.wRollingAmt, 
			tar.wUpdDt, 
			tar.wStatus, 
			mc.wCName,
			mu.wCName AS wUpdBy,
			@RecordCount AS wRecordCount,
			ert.wChipCode
	FROM [SUNERP].[dbo].[TelebetAdjustRolling] AS tar
	LEFT JOIN [Rollsmary].[dbo].[mCompany] mc ON tar.wCompNo = mc.wCompNo
	LEFT JOIN [Rollsmary].[dbo].[mUsr] mu ON tar.wUpdBy = mu.RowID
	LEFT JOIN [RollsMary].[dbo].[eRollTran] ert ON tar.wRollTranRID = ert.RowID
	ORDER BY tar.RowID DESC
		OFFSET @pPageSize * (@pPageNum - 1) ROWS
	FETCH NEXT @pPageSize ROWS ONLY    
		OPTION (RECOMPILE);


END
GO
