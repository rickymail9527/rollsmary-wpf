SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTableBookingList]
/*
	Description:
	************
	查數易APPS連接PitPad帳房排隊功能 -> 賭枱管理 - 新增/修改留枱 list (pop up)

	Remarks: 
	********
	
	Example Execution:
	******************
	exec [spq].[GetTableBookingList] 80, '80000000010066'

	*/
	@pCompNo INT,
    @pTableCodeIn VARCHAR(14) 
AS
BEGIN
    SET NOCOUNT ON;
	

	/*
	DECLARE @sResult TABLE
	(
		RowID				BIGINT,
		wCompNo				INT,
		wTableCodeIn		VARCHAR(14),
		wCurDateTime		DATETIME2(7),
		wAgentCodeIn		VARCHAR(14),
		wAgentCodeDisplay	NVARCHAR(500), -- 戶口 , e.g.: (AA) 001組 9999  -- added on 20/02/2020
		wCustName			NVARCHAR(100),
		wBookDateTime		DATETIME2(7),
		wBookDateTimeTo		DATETIME2(7),
		wInDateTime			DATETIME2(7),
		wRemark				NVARCHAR(200),
		wStatus				CHAR(1),
		wUpdBy				BIGINT,
		wUpdDt				DATETIME2(7)
	)
	*/

	DECLARE
	@sCompNo			INT = @pCompNo,
	@sTableCodeIn		VARCHAR(14) = @pTableCodeIn,
	@sNow				DATETIME2(7) = dbo.fnUTC8Now()


	SELECT TOP 10
	tt.RowID,
	tt.wCompNo,
	tt.wTableCodeIn,
	tt.wCurDateTime,
	tt.wAgentCodeIn,
	CASE WHEN ma.wShareGrp <> '' THEN '(' + ISNULL(ma.wShareGrp, '') + ') ' ELSE '' END +  
	CASE WHEN ma.wAgentCode <> N'' THEN ISNULL(ma.wAgentCode, '') ELSE '' END AS wAgentCodeDisplay,
	tt.wCustName,
	tt.wBookDateTime,
	tt.wBookDateTimeTo,
	tt.wInDateTime,
	ISNULL(tt.wRemark, N'') AS wRemark,
	ISNULL(tt.wStatus, '') AS wStatus,
	tt.wUpdBy,
	tt.wUpdDt

	FROM RollsMary.dbo.eTableTran tt
	INNER JOIN RollsMary.dbo.mTable mt
			ON mt.wTableCodeIn = tt.wTableCodeIn
	LEFT JOIN RollsMary.dbo.mAgent ma
		ON tt.wAgentCodeIn = ma.wAgentCodeIn
	WHERE
    mt.wCompNo = @sCompNo
	AND
    tt.wTableCodeIn = @sTableCodeIn
	ORDER BY tt.wCurDateTime DESC


END
GO
