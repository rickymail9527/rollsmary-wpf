SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetUsrDepositWithdrawRequest]
/*
		版面:	員工存/取要求
		Remark: 
		exec [spq].[GetUsrDepositWithdrawRequest] N'',0,'macau','',10,'1000000001','HKD','2017-03-09 11:26:24','2017-05-26 12:03:38.2440973','','N',' ',N'','N','','',1,20
*/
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
	@pLineGrp	NVARCHAR(10),		--20170526 Task #32101 EMI Menu 處理  wLineGrp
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
		SET @pLineGrp = ISNULL(@pLineGrp ,'');

        --SET @pIsVoid = 'O'

		IF @pPageSize <= 0
			SET @pPageSize = 0;

		--SELECT
		--	@dFirstRow = ( @pPageNum - 1 ) * @pPageSize + 1,
		--	@dLastRow = @pPageNum * @pPageSize;

		--DECLARE @sUseArch VARCHAR(1)
  --  	SELECT @sUseArch = dbo.fnGetUseArch(@pFmDate)
        
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchTeamMembers VARCHAR(1),
				@sUseArchUsrDepositWithdrawRequest VARCHAR(1);

		SET @sTable = 'eUsrDepositWithdrawRequest';
		SET @sDateTime = @pFmDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchUsrDepositWithdrawRequest OUTPUT;	--varchar(1)

        ;WITH	cteAllUsrDepositWithdrawRequest
				  AS (
					SELECT RowID, wTranType, wUsrRid, wAmount, wCompNo, wCageCodeIn, wCurrCode, wFxRate, wRemark, wIsVoid,
					wCurDateTime, wUpdBy, wRefNo, wOrgDate, wStatus, wUpdDt, wCounter
					FROM dbo.eUsrDepositWithdrawRequest AS eudwr WITH (nolock)
					UNION ALL
					SELECT RowID, wTranType, wUsrRid, wAmount, wCompNo, wCageCodeIn, wCurrCode, wFxRate, wRemark, wIsVoid,
					wCurDateTime, wUpdBy, wRefNo, wOrgDate, wStatus, wUpdDt, wCounter 
					FROM arch.vwUsrDepositWithdrawRequest AS vudwr WITH (nolock) WHERE @sUseArchUsrDepositWithdrawRequest = 'Y'
					),
				cteComp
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
						cteAllUsrDepositWithdrawRequest AS eudwr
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
						AND ( @pUsrRid = 0
							  OR eudwr.wUsrRid = @pUsrRid )
						AND (@pLineGrp = '' OR mu.wLineGrp = @pLineGrp)		--20170526 Task #32101 EMI Menu 處理  wLineGrp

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
GO
