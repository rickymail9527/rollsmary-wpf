CREATE PROCEDURE [spq].[GetUsrChipCapitalBal]
	(
	  @pUsrCName NVARCHAR(30),
	  @pHaveBal CHAR(1),
      --@pHaveBTM CHAR(1),
      @pUsrId VARCHAR(15),
      @pBTMCardNo VARCHAR(50),
	  @pSort VARCHAR(200),
	  @pPageNum INT,
	  @pPageSize INT
	)
AS
	BEGIN

		SET @pUsrCName = ISNULL(@pUsrCName, '');
        SET @pUsrId = ISNULL(@pUsrId, '');
        SET @pBTMCardNo = ISNULL(@pBTMCardNo, '');
		SET @pPageSize = ISNULL(@pPageSize, 0);
		SET @pPageNum = ISNULL(@pPageNum, 1);

		WITH	cteUsrReq
				  AS (
					   SELECT DISTINCT
						eudwr.wUsrRid
					   FROM
						dbo.eUsrDepositWithdrawRequest AS eudwr
					 ),
				cteTTLChip
				  AS (
					   SELECT
						wUsrRid,
						wTTLChipAmt = SUM(( CASE WHEN ect.wTranType = 'CS' THEN 1
												 ELSE -1
											END ) * ect.wCashChip)
					   FROM
						dbo.eUsrChipTran AS ect
					   WHERE
						ect.wStatus = 'O'
						AND ect.wType = 'B'
					   GROUP BY
						ect.wUsrRid
					 ),
				cteTTLCapital
				  AS (
					   SELECT
						mucm.wUsrRid,
						wTTLCapitalAmt = SUM(ect.wAmount)
					   FROM
						dbo.eCapitalTran AS ect
						INNER JOIN dbo.mUsrCapitalMapping AS mucm
						ON mucm.wCapitalTranRefNo = ect.wRefNo
						INNER JOIN dbo.mUsr AS mu
						ON mu.RowID = mucm.wUsrRid
					   WHERE
						ect.wStatus = 'O'
					   GROUP BY
						mucm.wUsrRid
					 ),
				cteData
				  AS (
					   SELECT
						mu.RowID,
						mu.wUsrId,
						mu.wCName,
						mu.wSex,
						mu.wPrivateTel,
						muc.wBTMCardNo,
						ISNULL(wTTLChipAmt, 0) AS wTTLChipBal,
						ISNULL(wTTLCapitalAmt, 0) AS wTTLCapitalBal
					   FROM
						dbo.mUsr AS mu
						LEFT JOIN dbo.mUsrCard AS muc
						ON muc.wUsrRid = mu.RowID
						   AND muc.wStatus = 'A'
						LEFT JOIN cteTTLChip
						ON cteTTLChip.wUsrRid = mu.RowID
						LEFT JOIN cteTTLCapital
						ON cteTTLCapital.wUsrRid = mu.RowID
						LEFT JOIN cteUsrReq
						ON cteUsrReq.wUsrRid = mu.RowID
					   WHERE
						mu.wStatus = 'ACTIVE'
						AND ( ISNULL(@pUsrCName, '') = ''
							  OR mu.wCName LIKE '%' + @pUsrCName + '%' )
                        AND ( ISNULL(@pUsrId, '') = ''
							  OR mu.wUsrId LIKE '%' + @pUsrId + '%' )
                        AND ( ISNULL(@pBTMCardNo, '') = ''
							  OR muc.wBTMCardNo LIKE '%' + @pBTMCardNo + '%' )
						AND ( @pHaveBal = 'N'
							  OR ( ISNULL(wTTLChipAmt, 0) <> 0
								   OR ISNULL(wTTLCapitalAmt, 0) <> 0 ) )
						AND ( ISNULL(muc.wBTMCardNo, '') <> ''
							  OR cteTTLCapital.wUsrRid IS NOT NULL
							  OR cteUsrReq.wUsrRid IS NOT NULL )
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
				cd.wUsrId
				OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS

	FETCH NEXT @pPageSize ROWS ONLY
		OPTION
				( RECOMPILE );
	END;