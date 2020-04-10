SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetUsrChipCapitalBal]
(
/*
		版面: 員工存款/利息金額結餘
		Remark:
		exec  [spq].[GetUsrChipCapitalBal]  N'','Y','','','','',1,20
*/
	@pUsrCName NVARCHAR(30),
	@pHaveBal CHAR(1),
    --@pHaveBTM CHAR(1),
    @pUsrId VARCHAR(15),
    @pBTMCardNo VARCHAR(50),
	@pLineGrp		NVARCHAR(10),		-- Task #32101 EMI Menu 處理  wLineGrp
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

		WITH	cteAllUsrDepositWithdrawRequest
				  AS (
					SELECT RowID, wUsrRid FROM dbo.eUsrDepositWithdrawRequest AS eudwr WITH (nolock)
					UNION ALL
					SELECT RowID, wUsrRid FROM arch.vwUsrDepositWithdrawRequest AS vudwr WITH (nolock)
				),
				cteAllUsrChipTran AS (
					SELECT RowID, wUsrRid, wTranType, wCashChip, wStatus, wType FROM dbo.eUsrChipTran AS euct WITH (nolock)
					UNION ALL
					SELECT RowID, wUsrRid, wTranType, wCashChip, wStatus, wType FROM arch.vwUsrChipTran AS vuct WITH (nolock)
				),
				cteUsrReq
				  AS (
					   SELECT DISTINCT
						eudwr.wUsrRid
					   FROM
						cteAllUsrDepositWithdrawRequest AS eudwr
					 ),
				cteTTLChip
				  AS (
					   SELECT
						wUsrRid,
						wTTLChipAmt = SUM(( CASE WHEN ect.wTranType = 'CS' THEN 1
												 ELSE -1
											END ) * ect.wCashChip)
					   FROM
						cteAllUsrChipTran AS ect
					   WHERE
						ect.wStatus = 'O'
						AND ect.wType = 'B'
					   GROUP BY
						ect.wUsrRid
					 ),
				cteAllCapitalTran 
				AS (
					SELECT RowID, wAmount, wRefNo, wStatus FROM dbo.eCapitalTran AS ect WITH (nolock)
					UNION ALL
					SELECT RowID, wAmount, wRefNo, wStatus FROM arch.vwCapitalTran AS vct WITH (nolock) 
				),
				cteTTLCapital
				  AS (
					   SELECT
						mucm.wUsrRid,
						wTTLCapitalAmt = SUM(ect.wAmount)
					   FROM
						cteAllCapitalTran AS ect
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
						AND (@pLineGrp = '' OR mu.wLineGrp = @pLineGrp)		-- Task #32101 EMI Menu 處理  wLineGrp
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
END


GO
