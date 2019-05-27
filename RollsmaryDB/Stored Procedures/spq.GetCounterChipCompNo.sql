SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/****** Script for SelectTopNRows command from SSMS  ******/
--AtRptCounterBalSettleV2Report.cs
--exec [spq].[GetCounterChipCompNo] 26
CREATE PROCEDURE [spq].[GetCounterChipCompNo]
	@pCompNo	INT,
	@pShowtype	varchar(3)
AS
BEGIN
	SET NOCOUNT ON;

	/* DBML
	DECLARE @rtn TABLE 
	(		
		wCounterChipCode			VARCHAR(10)
	)
	SELECT * FROM @rtn return
	--*/


	CREATE TABLE #TmpGroupCompSet (
		wCompNo				INT,
		wCounterChipCode	VARCHAR(10)
	)

	DECLARE @sGroupCount INT

	-- OP#17948 華克/仁川/悉尼/墨爾本AB數入同一個櫃數表
	-- 用Setting Table去Check, 之後加係table就可以, Set CompNo, 如果有指定ChipCode就入埋, 空白就全個Comp都去晒A櫃	

	INSERT INTO #TmpGroupCompSet ( wCompNo, wCounterChipCode )	 SELECT  31, ''				-- 墨爾本皇冠
	INSERT INTO #TmpGroupCompSet ( wCompNo, wCounterChipCode )	 SELECT  35, ''				-- 韓國華克
	INSERT INTO #TmpGroupCompSet ( wCompNo, wCounterChipCode )	 SELECT  42, ''				-- 韓國仁川
	INSERT INTO #TmpGroupCompSet ( wCompNo, wCounterChipCode )	 SELECT  52, 'HKDCNYT'		-- 柬埔寨櫃數表電AB數合併，B數櫃不會出電B
	INSERT INTO #TmpGroupCompSet ( wCompNo, wCounterChipCode )	 SELECT  53, ''				-- 悉尼星城

	SELECT 
		rc.wCounterChipCode
	FROM dbo.mRollCombo rc
	INNER JOIN dbo.mCompany mc
		ON rc.wLocationGrp = mc.wLocationGrp
	LEFT JOIN #TmpGroupCompSet gcs
		ON gcs.wCompNo = mc.wCompNo

	WHERE 
		(mc.wCompNo = @pCompNo OR @pCompNo = 0) 
		AND (rc.wShowType = @pShowtype)
		AND (
			@pShowtype = '' -- A數, 唔洗睇Group Table
			OR 
			(
				@pShowtype <> '' AND 
				(gcs.wCounterChipCode IS NULL 
				OR (gcs.wCounterChipCode <> rc.wCounterChipCode AND gcs.wCounterChipCode <> ''))
				)
			)
	GROUP BY rc.wCounterChipCode


	IF OBJECT_ID('tempdb..#TmpGroupCompSet') IS NOT NULL 
		DROP TABLE #TmpGroupCompSet

END

GO
