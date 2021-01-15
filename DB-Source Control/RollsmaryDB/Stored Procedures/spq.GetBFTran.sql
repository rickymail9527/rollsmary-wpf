SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetBFTran] (
	/*
		版面：消費-->欠前消費管理, 月結-->積分累數管理
		Interface 輸入:
		1. 	只顯示本月='Y'
				- 執行期 (wYearMth_Process) = Interface 限期 (如輸入)
			只顯示本月='N'
				- 執行期 (wYearMth_Process) <= Interface 限期 (如輸入)
		2. 	顯示: 未使用
				- 限期 (wExpirePeriod) >= Interface 限期 (如輸入)
		EXEC [spq].[GetBFTran] 'macau','mac01','HKD',10,'1000000001','DRINK','ADJ','','',NULL,0,'A',N'',NULL,1,20,NULL

		2020-06-14 OP#36183 欠前消息系統優化 查詢wExpGroup
	*/
	@pCompLocation VARCHAR(50),
	@pCompLocationGrp VARCHAR(15),
	@pCurrCode VARCHAR(3),
	@pCompNo INT,
	@pCageCodeIn VARCHAR(14),
	@pItemGrp VARCHAR(15),
	@pActionType VARCHAR(5),
	@pAgentCodeIn VARCHAR(14),
	@pYearMth VARCHAR(6),
	@pYearMth_Process VARCHAR(6),
	@pIsShowCurrentMth BIT,
	@pShowType VARCHAR(2), --A,S,O(所有，已歸還，尚欠費)
	@pLineGrp NVARCHAR(10),
	@pSort VARCHAR(20),
	@pPageNum INT,
	@pPageSize INT,
	@pExpirePeriod VARCHAR(6) = NULL
	)
AS
BEGIN
	SET NOCOUNT ON;
	SET @pSort = ISNULL(@pSort, 'DEFAULT');
	SET @pPageSize = ISNULL(@pPageSize, 0);
	SET @pPageNum = ISNULL(@pPageNum, 1);
	/*
	DECLARE @rst table(
	    wRowNum BIGINT,
		RowID	BIGINT NOT NULL,
		wCompCName  NVARCHAR(30) NOT NULL,
		wCageCName  NVARCHAR(30) NOT NULL,
		wYearMth  VARCHAR(6) NOT NULL,
		wCurDateTime DATETIME2(7) NOT NULL,
		wAgentCode NVARCHAR(20) NOT NULL,
		wAgentCodeIn VARCHAR(14) NOT NULL,
		wAgentCName NVARCHAR(50) NOT NULL,
		wCurrCode VARCHAR(3) NOT NULL,
		wInAmt DECIMAL(18,4),
		wOutstandAmt DECIMAL(18,4),
		wYearMth_Process VARCHAR(6),
		wRemark NVARCHAR(150),
		wUpdCName NVARCHAR(30),
		wOutAmt DECIMAL(18,4) ,
		wBF_IndivdualSet VARCHAR(1),
		wCompNo INT,
		wCompLocationGrp VARCHAR(15),
		wCageCodeIn VARCHAR(14) NOT NULL,
		wItemGrp VARCHAR(15),
		wActionType VARCHAR(5),
		wLineGrp NVARCHAR(10),
		wCompLocation VARCHAR(50),
		wExpirePeriod VARCHAR(6),
		wViewGrp NVARCHAR(10),
		wPointType VARCHAR(20),
		wAgentCode_Display NVARCHAR(30),
		wIsTransfer CHAR(1),
		wExpGroup VARCHAR(10),
		wRecordCount INT 
	
	)
	select * from @rst
	return;
	--*/

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheBFTran VARCHAR(1);

	SET @sTable = 'eBFTran';
	SET @sDateTime = CONCAT(@pYearMth, '01') ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheBFTran OUTPUT; 	
	
	;WITH cteAllBFTran AS (
				    SELECT RowID, wPeriodCodeIn, wCurDateTime, wAgentCodeIn, wCurrCode, wInAmt, wTotSetAmt, wPeriodCodeIn_Process,
					wRemark, wOutAmt, wBFRID, wCageCodeIn, wItemGrp, wActionType, wExpirePeriod, wPointType, wIsTransfer, wCompNo,
					wUpdBy,wExpGroup
					FROM dbo.eBFTran AS ebt WITH (nolock)
				    UNION ALL
				    SELECT RowID, wPeriodCodeIn, wCurDateTime, wAgentCodeIn, wCurrCode, wInAmt, wTotSetAmt, wPeriodCodeIn_Process,
					wRemark, wOutAmt, wBFRID, wCageCodeIn, wItemGrp, wActionType, wExpirePeriod, wPointType, wIsTransfer, wCompNo,
					wUpdBy,wExpGroup 
					FROM arch.vwBFTran AS vbt WITH (nolock) WHERE @sUseArcheBFTran = 'Y'
				),
	cteView
	AS (
		SELECT b.RowID,
			c.wCName AS wCompCName,
			mca.wCName AS wCageCName,
			substring(b.wPeriodCodeIn, 4, 6) AS wYearMth,
			b.wCurDateTime,
			a.wAgentCode AS wAgentCode,
			b.wAgentCodeIn,
			a.wCName AS wAgentCName,
			b.wCurrCode,
			b.wInAmt,
			(b.wInAmt - b.wTotSetAmt) AS wOutstandAmt,
			substring(b.wPeriodCodeIn_Process, 4, 6) AS wYearMth_Process,
			b.wRemark,
			p.wCName AS wUpdCName,
			b.wOutAmt,
			(CASE WHEN b.wBFRID IS NULL THEN NULL ELSE '*' END) AS wBF_IndivdualSet,
			c.wCompNo,
			c.wLocationGrp AS wCompLocationGrp,
			b.wCageCodeIn,
			b.wItemGrp,
			b.wActionType,
			a.wLineGrp,
			c.wLocation AS wCompLocation,
			b.wExpirePeriod,
			a.wViewGrp,
			b.wPointType,
			a.wAgentCode_Display,
			b.wIsTransfer,
			b.wExpGroup
			
		FROM cteAllBFTran b
		LEFT JOIN dbo.mCompany c
			ON c.wCompNo = b.wCompNo
		LEFT JOIN dbo.mCage mca
			ON b.wCageCodeIn = mca.wCageCodeIn
		LEFT JOIN dbo.mUsr p
			ON p.RowID = b.wUpdBy
		LEFT JOIN dbo.mAgent a
			ON a.wAgentCodeIn = b.wAgentCodeIn
				AND upper(a.wType) = 'AGENT'
		),
	tResult
	AS (
		SELECT CASE @pSort WHEN 'DEFAULT' THEN ROW_NUMBER() OVER (
							ORDER BY cteView.wCurDateTime DESC
							) END AS wRowNum,
			cteView.*
		FROM cteView
		WHERE (
				ISNULL(@pCompLocation, '') = ''
				OR cteView.wCompLocation = @pCompLocation
				)
			AND (
				ISNULL(@pCompLocationGrp, '') = ''
				OR cteView.wCompLocationGrp = @pCompLocationGrp
				)
			AND (
				ISNULL(@pCurrCode, '') = ''
				OR cteView.wCurrCode = @pCurrCode
				)
			AND (
				@pCompNo = 0
				OR cteView.wCompNo = @pCompNo
				)
			AND (
				@pCageCodeIn = '0'
				OR @pCageCodeIn = ''
				OR cteView.wCageCodeIn = @pCageCodeIn
				)
			AND (
				ISNULL(@pItemGrp, '') = ''
				OR cteView.wItemGrp = @pItemGrp
				)
			AND cteView.wActionType = @pActionType
			AND (
				ISNULL(@pAgentCodeIn, '') = ''
				OR cteView.wAgentCodeIn = @pAgentCodeIn
				)
			AND (
				ISNULL(@pYearMth, '') = ''
				OR cteView.wYearMth = @pYearMth
				)
			AND (
				ISNULL(@pYearMth_Process, '') = ''
				OR (
					@pIsShowCurrentMth = 1
					AND cteView.wYearMth_Process = @pYearMth_Process
					)
				OR (
					@pIsShowCurrentMth = 0
					AND cteView.wYearMth_Process <= @pYearMth_Process
					)
				)
			AND (
				@pShowType = 'A'
				OR (
					@pShowType = 'S'
					AND cteView.wOutstandAmt = 0
					)
				OR (
					@pShowType = 'O'
					AND cteView.wOutstandAmt <> 0
					)
				)
			AND (
				@pLineGrp = ''
				OR cteView.wLineGrp = @pLineGrp
				OR cteView.wViewGrp = @pLineGrp
				)
			AND (
				ISNULL(@pExpirePeriod, '') = ''
				OR cteView.wExpirePeriod >= @pExpirePeriod
				)
		),
	tCount
	AS (
		SELECT COUNT(*) AS wRecordCount
		FROM tResult
		)
	SELECT tResult.*,
		tCount.wRecordCount
	FROM tResult,
		tCount
	ORDER BY tResult.wRowNum OFFSET(@pPageNum - 1) * @pPageSize ROWS

	FETCH NEXT @pPageSize ROWS ONLY;
END
GO
