SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/****** Script for SelectTopNRows command from SSMS  ******/
--AtRptCounterBalSettleV2Report.cs
--exec [spq].[GetCounterChipCompNo] 26
CREATE PROCEDURE [spq].[GetCounterChipCompNo]
/*
  EXEC  [spq].[GetCounterChipCompNo] 10,''
  EXEC  [spq].[GetCounterChipCompNo] 0,'EAB'
  2019-04-01 Fix Check到的三更結算表的碼類問題：跟好E投櫃數表的不一致，(e.g.卡卡灣30， 好E投櫃數表看到的是EB,NEB,TB，而三更結算表只出來一個EB)

*/
	@pCompNo	INT,
	@pShowtype	varchar(3)  --''=正常, B=B數,EAB,TAB=好E投(顯示'E','BE'的數據)   2018-08-13 OP#20985 拆一個櫃數表出來 叫好E投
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
		AND (rc.wShowType = @pShowtype OR (@pShowtype = 'EAB' AND rc.wCounterChipCode IN ('EB','TB','EC','NEB') AND rc.wShowType IN ('BE','E') AND (rc.wCompNoAvailable LIKE '%' + CONVERT(VARCHAR(10),@pCompNo) + '%' OR rc.wCompNoAvailable = '') ))   --2018-08-13 OP#20985 拆一個櫃數表出來 叫好E投
		AND (
			@pShowtype = '' -- A數, 唔洗睇Group Table
			OR 
			(
				 @pShowtype = 'EAB' 
				)
			OR 
			(
				@pShowtype <> '' AND @pShowtype <> 'EAB'  AND
				(gcs.wCounterChipCode IS NULL 
				OR (gcs.wCounterChipCode <> rc.wCounterChipCode AND gcs.wCounterChipCode <> '')
				)
			 )
		)
		AND (@pShowtype  = 'EAB' OR rc.wCounterChipCode NOT IN ('EB','TB','EC','NEB')) --2018-10-24 OP#22829 OKADA三更結算表有誤  加上A數或B數, 不顯示好E投的籌碼
	GROUP BY rc.wCounterChipCode


	IF OBJECT_ID('tempdb..#TmpGroupCompSet') IS NOT NULL 
		DROP TABLE #TmpGroupCompSet

END

GO
