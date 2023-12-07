CREATE PROCEDURE [spq].[GetUsrDepositWithdrawRequest]
	@pUsrCName NVARCHAR(30),
	@pUsrRid BIGINT = NULL,
	@pLocation VARCHAR(50),
	@pLocationGrp VARCHAR(15),
	@pCompNo INT,
	@pCageCodeIn VARCHAR(14),
	@pCurrCode CHAR(3),
	@pFmDate DATETIME2,
	@pToDate DATETIME2,
	@pTranType VARCHAR(2),
	@pIsVoid CHAR(1) = 'N',
	@pStatus CHAR(1) = '',
	@pRefNo NVARCHAR(200),
	@pSelectionMode CHAR(1) = 'N',
	@pSort VARCHAR(200),
	@pPageNum INT,
	@pPageSize INT
AS
	BEGIN
		SET NOCOUNT ON;

		--DECLARE
		--	@dFirstRow AS INT,
		--	@dLastRow AS INT;


		SET @pPageSize = ISNULL(@pPageSize, 0);
		SET @pPageNum = ISNULL(@pPageNum, 1);
		SET @pLocationGrp = ISNULL(@pLocationGrp, '');
		SET @pUsrCName = ISNULL(@pUsrCName, '');
		SET @pCurrCode = ISNULL(@pCurrCode, '');
		SET @pIsVoid = ISNULL(@pIsVoid, '');
		SET @pTranType = ISNULL(@pTranType, '');
		SET @pRefNo = ISNULL(@pRefNo, '');

        --SET @pIsVoid = 'O'

		IF @pPageSize <= 0
			SET @pPageSize = 0;

		--SELECT
		--	@dFirstRow = ( @pPageNum - 1 ) * @pPageSize + 1,
		--	@dLastRow = @pPageNum * @pPageSize;

		WITH	cteComp
				  AS (
					   SELECT
						c.wCompNo,
						wLocation,
						wLocationGrp,
						c.wCName,
						mc.wCageCodeIn,
						mc.wCName AS wCageCName
					   FROM
						mCompany (NOLOCK) c
						INNER JOIN dbo.mCage (NOLOCK) AS mc ON mc.wCompNo = c.wCompNo
					   WHERE
						c.wStatus = 'A'
						AND ( ISNULL(@pLocationGrp, '') = ''
							  OR wLocationGrp = @pLocationGrp )
						AND ( @pCompNo = 0
							  OR c.wCompNo = @pCompNo )
						AND ( wLocation = @pLocation
							  OR ISNULL(@pLocation, '') = '' )
						AND ( ISNULL(@pCageCodeIn, '') = ''
							  OR mc.wCageCodeIn = @pCageCodeIn )
					 ),
				cteData
				  AS (
					   SELECT
						eudwr.RowID,
						eudwr.wTranType,
						eudwr.wUsrRid,
						mu.wCName AS wRequestUsrCName,
						eudwr.wAmount,
						eudwr.wCompNo,
						eudwr.wCageCodeIn,
						c.wCName AS wCompCName,
						c.wCageCName,
						eudwr.wCurrCode,
						eudwr.wFxRate,
						eudwr.wRemark,
						eudwr.wIsVoid,
						eudwr.wCurDateTime,
						eudwr.wUpdBy,
						eudwr.wRefNo,
						eudwr.wOrgDate,
						eudwr.wStatus,
						u.wCName AS wUpdByCName,
						eudwr.wUpdDt,
						eudwr.wCounter
					   FROM
						dbo.eUsrDepositWithdrawRequest AS eudwr
						LEFT OUTER JOIN dbo.mUsr AS u WITH ( NOLOCK ) ON eudwr.wUpdBy = u.RowID
						LEFT OUTER JOIN dbo.mUsr AS mu WITH ( NOLOCK ) ON eudwr.wUsrRid = mu.RowID
						LEFT OUTER JOIN dbo.mCurrency AS cu ON eudwr.wCurrCode = cu.wCurrCode
						INNER JOIN cteComp c ON eudwr.wCompNo = c.wCompNo
												AND c.wCageCodeIn = eudwr.wCageCodeIn
					   WHERE
						( @pCurrCode = ''
						  OR eudwr.wCurrCode = @pCurrCode )
						AND ( ( @pFmDate IS NULL
								AND @pToDate IS NULL )
							  OR eudwr.wCurDateTime BETWEEN @pFmDate AND @pToDate )
						AND ( @pUsrCName = N''
							  OR mu.wCName LIKE '%' + @pUsrCName + '%' )
						AND ( @pIsVoid = ''
							  OR eudwr.wIsVoid = @pIsVoid )
						AND ( @pTranType = ''
							  OR eudwr.wTranType = @pTranType )
						AND ( @pStatus = ''
							  OR eudwr.wStatus = @pStatus )
						AND ( @pRefNo = ''
							  OR eudwr.wRefNo = @pRefNo )
						AND ( @pSelectionMode = 'Y'
							  AND eudwr.wUsrRid = @pUsrRid
							  OR @pSelectionMode = 'N' )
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
			ORDER BY
				cd.wCurDateTime DESC
				OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS

	FETCH NEXT @pPageSize ROWS ONLY
		OPTION
				( RECOMPILE );
	END;