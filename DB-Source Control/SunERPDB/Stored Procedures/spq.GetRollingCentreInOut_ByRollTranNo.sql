SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRollingCentreInOut_ByRollTranNo]
/*
	Description:
	************
	[場面V3]
	OP# 38982 -> K錢水錢內容 TAB

	Remarks: 
	********
	TIPS - 水錢
	CASH - K錢
	
	Example Execution:
	******************
	e.g.: ATA2007100003
	-- card KA
	exec [spq].[GetRollingCentreInOut_ByRollTranNo]  '10000000011658' , 1
	-- card KB
	exec [spq].[GetRollingCentreInOut_ByRollTranNo]  '10000000011659' , 1 

	ATA2007130001
	-- card D
	exec [spq].[GetRollingCentreInOut_ByRollTranNo]  '10000000011667' , 1
	exec [spq].[GetRollingCentreInOut_ByRollTranNo]  '10000000011667' , 2

	-- card DA
	exec [spq].[GetRollingCentreInOut_ByRollTranNo]  '10000000011668' , 1
	
	-- card DB
	exec [spq].[GetRollingCentreInOut_ByRollTranNo]  '10000000011669' , 1
	exec [spq].[GetRollingCentreInOut_ByRollTranNo]  '10000000011669' , 2



	*/
    @pRollTranNo VARCHAR(14),
	@pRollTranSection INT
AS
BEGIN
    SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE
	(
		RowID				BIGINT,
		InOutTypeDisplay	NVARCHAR(30), -- 類型
		Amount				NUMERIC(18,4), -- 金額
		Remark				NVARCHAR(500), -- 備註
		UpdByCName			NVARCHAR(30), -- 經手人
		UpdDT				DATETIME2(7) -- 更新時間
	)

		SELECT * from @sResult  RETURN;
	*/
	DECLARE 
	@sRollTranNo VARCHAR(14) = @pRollTranNo,
	@sRollTranSection INT = @pRollTranSection,
	@sGuid VARCHAR(30) = NULL,
	@sDateTimeStart DATETIME2(7),
	@sDateTimeEnd DATETIME2(7),
	@sIsLastSection CHAR(1) = 'N'


	SELECT 
	@sDateTimeStart = ertds.wCurDateTime
	FROM RollsMary.dbo.eRollTranDtlSection AS ertds
	WHERE
    ertds.wTranNo = @sRollTranNo
	AND
    ertds.wSection = @sRollTranSection

	IF (SELECT MAX(ertds.wSection) FROM RollsMary.dbo.eRollTranDtlSection AS ertds WHERE ertds.wTranNo = @sRollTranNo) = @sRollTranSection 
		AND (SELECT COUNT(1) FROM RollsMary.dbo.eRollTran ert 
		WHERE  ert.wTranNo = @sRollTranNo
		AND ert.wOutDateTime IS NOT NULL) > 0 
	BEGIN
		
		SET @sIsLastSection = 'Y'

		SELECT 
		@sDateTimeEnd = ert.wOutDateTime
		FROM RollsMary.dbo.eRollTran ert
		WHERE
		ert.wTranNo = @sRollTranNo

		-- 拎最後離場個 提取現金 -> K錢
		SELECT 
		@sGuid = ercd.wGuid
		FROM RollsMary.dbo.eRollingCentreDtl AS ercd 
		WHERE
        ercd.wRefNo = @sRollTranNo
		AND 
		ercd.wType = 'CHECKOUT'
	
	END
	ELSE 
	BEGIN

		SELECT 
		@sDateTimeEnd = ertds.wCurDateTime
		FROM RollsMary.dbo.eRollTranDtlSection AS ertds
		WHERE
        ertds.wTranNo = @sRollTranNo
		AND
        ertds.wSection = @sRollTranSection + 1
	END
	
	SET @sDateTimeEnd = ISNULL(@sDateTimeEnd, dbo.fnUTC8Now() )
	

	SELECT
		rio.RowID,
		CASE WHEN rio.wInOutType = 'TIPS' THEN N'水錢'
			 WHEN rio.wInOutType = 'CASH' THEN N'K錢'
			 ELSE ''
		END AS InOutTypeDisplay,
        rio.wAmount AS Amount,
        rio.wRemark AS Remark,
		ur.wCName AS UpdByCName,
		rio.wUpdDt AS UpdDT
	FROM RollsMary.dbo.eRollingCentreInOut rio
	LEFT JOIN RollsMary.dbo.mUsr ur
		ON rio.wUpdBy = ur.RowID
	WHERE 
		rio.wTranNo = @sRollTranNo
		AND 
		(rio.wCurDateTime BETWEEN @sDateTimeStart AND @sDateTimeEnd
		OR
		(@sIsLastSection = 'Y' AND @sGuid = rio.wGuid ))
		AND 
		rio.wStatus = 'A'
	

END
GO
