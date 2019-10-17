SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetUsrChipTran]
/*
	版面:		員工存卡管理
	Remark :
	exec [spq].[GetUsrChipTran]0,N'','','macau','',10,'1000000001','HKD','2017-03-09 11:26:24','2017-05-26 12:18:28.8514439','B','','O','N','N','|wCurDateTime_DESC|',1,20

*/
	@pUsrRid BIGINT,
	@pUsrCName NVARCHAR(30),
	@pLineGrp VARCHAR(50),
	@pLocation VARCHAR(50),
	@pLocationGrp VARCHAR(15),
	@pCompNo INT,
	@pCageCodeIn VARCHAR(14),
	@pCurrCode CHAR(3),
	@pFmDate DATETIME2,
	@pToDate DATETIME2,
	@pType CHAR(1),
	@pTranType VARCHAR(2),
	@pStatus CHAR(1),
	@pIsInternal VARCHAR(1) = 'Y', --'Y'/'N', Y指顯示內部卡流水帳， N指不顯示內部卡流水帳
	@pIsIncForeignGrp VARCHAR(1) = 'Y', --'Y'/ 'N', Y指包括外團數，N指不包括外圍數
	@pSort VARCHAR(200),
	@pPageNum INT,
	@pPageSize INT
AS
	BEGIN
		SET NOCOUNT ON;

		--DECLARE
		--	@dFirstRow AS INT,
		--	@dLastRow AS INT;
		DECLARE	@sAgentCodeIn VARCHAR(14);

		SELECT
			@sAgentCodeIn = mst.wValue
		FROM
			dbo.mSysTable AS mst
		WHERE
			mst.wItemCode = 'AGENTFORUSR';

		SET @pPageSize = ISNULL(@pPageSize, 0);
		SET @pPageNum = ISNULL(@pPageNum, 1);
		SET @pLocationGrp = ISNULL(@pLocationGrp, '');
		SET @pLineGrp = ISNULL(@pLineGrp, '');
		SET @pUsrRid = ISNULL(@pUsrRid, 0);
		SET @pUsrCName = ISNULL(@pUsrCName, '');
		SET @pCurrCode = ISNULL(@pCurrCode, '');
		SET @pStatus = ISNULL(@pStatus, '');
		SET @pTranType = ISNULL(@pTranType, '');
		SET @pIsInternal = ISNULL(@pIsInternal, 'Y');
		SET @pIsIncForeignGrp = ISNULL(@pIsIncForeignGrp, 'Y');
		SET @pCageCodeIn = ISNULL(@pCageCodeIn, '');

		--default sorting
		IF ISNULL(@pSort, '') = ''
			BEGIN
				SET @pSort = (
							   SELECT TOP 1
								wDefaultSort
							   FROM
								dbo.mFunctionSort
							   WHERE
								wFunctionCd = 'CHIPTRAN_B_LST'
							 );
			END;

		IF @pPageSize <= 0
			SET @pPageSize = 0;

		--SELECT
		--	@dFirstRow = ( @pPageNum - 1 ) * @pPageSize + 1,
		--	@dLastRow = @pPageNum * @pPageSize;

		--DECLARE @sUseArch VARCHAR(1)
		--SELECT @sUseArch = dbo.fnGetUseArch(@pFmDate)
		
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchUsrChipTran VARCHAR(1);

		SET @sTable = 'eUsrChipTran';
		SET @sDateTime = @pFmDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchUsrChipTran OUTPUT;	--varchar(1)
		
		;WITH	cteAllUsrChipTran 
				AS (
					SELECT RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, wUsrRid, wAgentCodeIn,
					wCashChip, wType, wSysRemark, wRemark, wStatus, wTotSetAmt_Cash, wPeriodCodeIn, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash,
					wAuthBy, wCurrCode, wFxRate, wLocGrpTotAmt_Cash, wLineGrp, wActualAmount, wDepositor
					FROM dbo.eUsrChipTran AS euct WITH (nolock)
					UNION ALL
					SELECT RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, wUsrRid, wAgentCodeIn,
					wCashChip, wType, wSysRemark, wRemark, wStatus, wTotSetAmt_Cash, wPeriodCodeIn, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash,
					wAuthBy, wCurrCode, wFxRate, wLocGrpTotAmt_Cash, wLineGrp, wActualAmount, wDepositor 
					FROM arch.vwUsrChipTran AS vuct WITH (nolock) WHERE @sUseArchUsrChipTran = 'Y'
					),
				cteComp
				  AS (
					   SELECT
						c.wCompNo,
						mc.wCageCodeIn,
						c.wLocation,
						c.wLocationGrp,
						c.wCName,
						mc.wCName AS wCageCName
					   FROM
						dbo.mCompany (NOLOCK) c
						INNER JOIN dbo.mCage AS mc ON mc.wCompNo = c.wCompNo
					   WHERE
						c.wStatus = 'A'
						AND ( ISNULL(@pLocationGrp, '') = ''
							  OR c.wLocationGrp = @pLocationGrp )
						AND ( @pCompNo = 0
							  OR c.wCompNo = @pCompNo )
						AND ( c.wLocation = @pLocation
							  OR ISNULL(@pLocation, '') = '' )
						AND ( @pCageCodeIn = ''
							  OR mc.wCageCodeIn = @pCageCodeIn )
					 ),
				cteForeignGrp
				  AS (
					   SELECT
						clg.wLineGrp,
						clg.wCompNo,
						clg.wCageCodeIn
					   FROM
						dbo.mCompanyLineGrp(NOLOCK) clg
					   WHERE
						clg.wLineGrp <> ''
						AND clg.wHaveCounter = 1
						AND clg.wExpireYearMth = ''
						AND ( @pCompNo = 0
							  OR ( clg.wCompNo = @pCompNo ) )
						AND ( @pCageCodeIn = ''
							  OR clg.wCageCodeIn = @pCageCodeIn )
					 ),
				cteAgent
				  AS (
					   SELECT
						wAgentCodeIn,
						wAgentCode,
						wAgentCode_Old,
						wAgentCode_Src,
						wAgentCode_Display,
						wCName,
						wEName,
						wUpLvlAgentCodeIn,
						wAllLevelAgentCodeIn,
						wLineGrp,
						wViewGrp,
						wTel
					   FROM
						dbo.mAgent(NOLOCK)
					   WHERE
						wAgentCodeIn = @sAgentCodeIn
					 ),
				cteUsrChipTran
				  AS (
					   SELECT
						ct.RowID,
						ct.wCompNo,
						ct.wCageCodeIn,
						ct.wDate,
						ct.wCurDateTime,
						ct.wShift,
						ct.wOrgDate,
						ct.wCounter,
						ct.wTranType,
						ct.wUsrRid,
						ct.wAgentCodeIn,
						ct.wDepositor,
						ct.wCashChip,
						ct.wType,
						ct.wSysRemark,
						ct.wRemark,
						ct.wStatus,
						ct.wTotSetAmt_Cash,
						ct.wPeriodCodeIn,
						ct.wGuid,
						ct.wUpdBy,
						ct.wUpdDt,
						ct.wGrpTotAmt_Cash,
						ct.wAuthBy,
						ct.wCurrCode,
						ct.wFxRate,
						ct.wLocGrpTotAmt_Cash,
						ct.wLineGrp,
						c.wLocation AS wCompLocation,
						c.wLocationGrp AS wCompLocationGrp,
						c.wCName AS wCompCName,
						c.wCageCName,
						ct.wActualAmount
					   FROM
						cteAllUsrChipTran ct WITH ( NOLOCK )
						INNER JOIN cteComp c ON ct.wCompNo = c.wCompNo AND c.wCageCodeIn = ct.wCageCodeIn
						LEFT OUTER JOIN dbo.mUsr AS mu WITH ( NOLOCK ) ON ct.wUsrRid = mu.RowID
					   WHERE
						( @pCurrCode = ''
						  OR ct.wCurrCode = @pCurrCode )
						AND ( ( @pFmDate IS NULL
								AND @pToDate IS NULL )
							  OR ct.wCurDateTime BETWEEN @pFmDate AND @pToDate )
						AND ( @pUsrRid = 0
							  OR ct.wUsrRid = @pUsrRid )
						AND ( @pUsrCName = N''
							  OR mu.wCName LIKE '%' + @pUsrCName + '%' )
						AND ( @pStatus = ''
							  OR ct.wStatus = @pStatus )
						AND ( @pTranType = ''
							  OR ct.wTranType = @pTranType )
						AND ct.wType = @pType
					 ),
				cteData
				  AS (
					   SELECT
						ct.RowID,
						ct.wCompNo,
						ct.wCageCodeIn,
						ct.wDate,
						ct.wCurDateTime,
						ct.wShift,
						ct.wOrgDate,
						ct.wCounter,
						ct.wTranType,
						ct.wUsrRid,
						ct.wAgentCodeIn,
						mu.wCName AS wDepositor,
						ct.wCashChip,
						ct.wCashChip AS wTotalAmount,
						ct.wType,
						ct.wSysRemark,
						ct.wRemark,
						ct.wStatus,
						ct.wTotSetAmt_Cash,
						ct.wPeriodCodeIn,
						ct.wGuid,
						ct.wUpdBy,
						ct.wUpdDt,
						ct.wGrpTotAmt_Cash,
						ct.wAuthBy,
						ct.wCurrCode,
						ct.wFxRate,
						ct.wLocGrpTotAmt_Cash,
						ct.wCompLocation,
						ct.wCompLocationGrp,
						ct.wCompCName,
						a.wAgentCode,
						a.wAgentCode_Old,
						a.wAgentCode_Src,
						a.wCName AS wAgentCName,
						a.wEName AS wAgentEName,
						a.wUpLvlAgentCodeIn,
						a.wAllLevelAgentCodeIn,
						a.wLineGrp,
						a.wViewGrp,
						a.wTel,
						u.wCName AS wUpdByCName,
						a.wAgentCode_Display,
						uu.wCName AS wAuthCName,
						ct.wCageCName,
						ct.wActualAmount
					   FROM
						cteUsrChipTran ct
						INNER JOIN cteAgent a ( NOLOCK ) ON ct.wAgentCodeIn = a.wAgentCodeIn
						LEFT OUTER JOIN cteForeignGrp AS f ON ct.wCompNo = f.wCompNo
															  AND a.wLineGrp = f.wLineGrp
															  AND f.wCageCodeIn = ct.wCageCodeIn
						LEFT OUTER JOIN dbo.mUsr AS u WITH ( NOLOCK ) ON ct.wUpdBy = u.RowID
						LEFT OUTER JOIN dbo.mUsr AS uu WITH ( NOLOCK ) ON ct.wAuthBy = uu.RowID
						LEFT OUTER JOIN dbo.mUsr AS mu WITH ( NOLOCK ) ON ct.wUsrRid = mu.RowID
						LEFT OUTER JOIN dbo.mCurrency AS cu ON ct.wCurrCode = cu.wCurrCode
					   WHERE
						(
							@pLineGrp <>  ''  OR	--20170526 Task #32101 EMI Menu 處理  wLineGrp
							@pIsIncForeignGrp = 'Y'
							OR ( @pIsIncForeignGrp = 'N'
							   AND f.wLineGrp IS NULL ) )
					 ),
				cteCnt
				  AS (
					   SELECT
						COUNT(cd.RowID) AS wRecordCount
					   FROM
						cteData cd
					 )
			SELECT
				*
			FROM
				cteData cd,
				cteCnt cc
			ORDER BY   -- Sort More than one, First Sort = 1, Next Sort > 1
				CASE WHEN CHARINDEX('|wCurDateTime_DESC|', @pSort) = 1 THEN cd.wCurDateTime
				END DESC,
				CASE WHEN CHARINDEX('|wCurDateTime|', @pSort) = 1 THEN cd.wCurDateTime
				END,
				CASE WHEN CHARINDEX('|wAgentCode_DESC|', @pSort) = 1 THEN cd.wAgentCode
				END DESC,
				CASE WHEN CHARINDEX('|wAgentCode|', @pSort) = 1 THEN cd.wAgentCode
				END,
				--CASE WHEN CHARINDEX('|wCashChip_DESC|', @pSort) = 1 THEN cd.wCashChip
				--END DESC,
				--CASE WHEN CHARINDEX('|wCashChip|', @pSort) = 1 THEN cd.wCashChip
				--END,
				CASE WHEN CHARINDEX('|wGrpTotAmt_Cash_DESC|', @pSort) = 1 THEN cd.wGrpTotAmt_Cash
				END DESC,
				CASE WHEN CHARINDEX('|wGrpTotAmt_Cash|', @pSort) = 1 THEN cd.wGrpTotAmt_Cash
				END,
				CASE WHEN CHARINDEX('|wTotalAmount_DESC|', @pSort) = 1 THEN cd.wTotalAmount
				END DESC,
				CASE WHEN CHARINDEX('|wTotalAmount|', @pSort) = 1 THEN cd.wTotalAmount
				END,
				CASE WHEN CHARINDEX('|wDate_DESC|', @pSort) = 1 THEN cd.wDate
				END DESC,
				CASE WHEN CHARINDEX('|wDate|', @pSort) = 1 THEN cd.wDate
				END,
					-- Sort  more than one
				CASE WHEN CHARINDEX('|wCurDateTime_DESC|', @pSort) > 1 THEN cd.wCurDateTime
				END DESC,
				CASE WHEN CHARINDEX('|wCurDateTime|', @pSort) > 1 THEN cd.wCurDateTime
				END,
				CASE WHEN CHARINDEX('|wAgentCode_DESC|', @pSort) > 1 THEN cd.wAgentCode
				END DESC,
				CASE WHEN CHARINDEX('|wAgentCode|', @pSort) > 1 THEN cd.wAgentCode
				END,
				--CASE WHEN CHARINDEX('|wCashChip_DESC|', @pSort) > 1 THEN cd.wCashChip
				--END DESC,
				--CASE WHEN CHARINDEX('|wCashChip|', @pSort) > 1 THEN cd.wCashChip
				--END,
				CASE WHEN CHARINDEX('|wGrpTotAmt_Cash_DESC|', @pSort) > 1 THEN cd.wGrpTotAmt_Cash
				END DESC,
				CASE WHEN CHARINDEX('|wGrpTotAmt_Cash|', @pSort) > 1 THEN cd.wGrpTotAmt_Cash
				END,
				CASE WHEN CHARINDEX('|wTotalAmount_DESC|', @pSort) > 1 THEN cd.wTotalAmount
				END DESC,
				CASE WHEN CHARINDEX('|wTotalAmount|', @pSort) > 1 THEN cd.wTotalAmount
				END,
				CASE WHEN CHARINDEX('|wDate_DESC|', @pSort) > 1 THEN cd.wDate
				END DESC,
				CASE WHEN CHARINDEX('|wDate|', @pSort) > 1 THEN cd.wDate
				END
				OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS

	FETCH NEXT @pPageSize ROWS ONLY
		OPTION
				( RECOMPILE );
	END;
GO
