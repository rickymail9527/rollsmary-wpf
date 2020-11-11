SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[OPDB_GetValue_GetOperateRollingForCounter]
	/*
	版面:	轉碼-->櫃數表-->月息存/取單總數，轉碼-->營運櫃數表-->轉碼總數
	Remark: 初始化數據時用於讀取RollsMary 的Table: mAgent, mUsr
	*/
	@pCompNo		AS INT,
	@pCageCodeIn	AS VARCHAR(14), --2017-4-28 加上wCageCodeIn
	@pDate			AS DATETIME
AS
BEGIN
	SET NOCOUNT ON;
	SET @pCompNo = ISNULL(@pCompNo,0);

	SELECT otd.RowID, otd.wAgentCodeIn, otd.wIntroducer, otd.wUpdBy
	FROM eOperateTran ot
	INNER JOIN eOperateTranDtl otd on ot.RowID=otd.wOperateTranRID
	WHERE (@pCompNo = 0 OR otd.wCompNo = @pCompNo) AND
		  (@pCageCodeIn = '' OR otd.wCageCodeIn = @pCageCodeIn) AND --2017-4-28 加上wCageCodeIn
				 (@pDate IS NULL OR otd.wDate = @pDate)

END
GO
