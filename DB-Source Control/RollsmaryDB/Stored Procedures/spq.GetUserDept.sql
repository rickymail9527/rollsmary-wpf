SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetUserDept]
(
	@pUserRID BIGINT,
	@pUsrId VARCHAR(15)
)
AS
	BEGIN
		SET NOCOUNT ON;

		WITH	cteAllUsrChipTran 
				  AS (
					SELECT RowID, wUsrRid, wTranType, wCashChip, wStatus, wType FROM dbo.eUsrChipTran AS euct WITH (nolock)
					UNION ALL
					SELECT RowID, wUsrRid, wTranType, wCashChip, wStatus, wType FROM arch.vwUsrChipTran AS vuct WITH (nolock)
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
					SELECT RowID, wAmount, wStatus, wRefNo FROM dbo.eCapitalTran AS ect WITH (nolock)
					UNION ALL
					SELECT RowID, wAmount, wStatus, wRefNo FROM arch.vwCapitalTran AS vct WITH (nolock) 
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
						AND (mu.RowID = @pUserRID OR ISNULL(@pUserRID, 0) = 0)
						AND (mu.wUsrId = @pUsrId OR ISNULL(@pUsrId, '') = '')
					   GROUP BY
						mucm.wUsrRid
					 ),
		         cteAllTeamMembers AS (
			          SELECT etm.wUsrRID, etm.wTeamRID, etm.wYearMth, etm.wStatus FROM dbo.eTeamMembers AS etm WITH (nolock)
					  WHERE etm.wStatus='A' AND etm.wYearMth = ''
		             ) 
			SELECT
				mu.RowID,
				mu.wUsrId,
				mu.wCName AS wUsrCName,
				mu.wName AS wUsrEName,
                --wDisplayTitle = mu.wCName + ' (' + mu.wUsrId + ')',
				wDisplayTitle = mu.wUsrId,
				--wTTLCapitalAmt = ISNULL(cteTTLCapital.wTTLCapitalAmt, 0),
				--wTTLChipAmt = ISNULL(cteTTLChip.wTTLChipAmt, 0),
				mu.wDept,
				md.wCName AS wDeptDesc
				--, wTeamRID = ISNULL(cteAllTeamMembers.wTeamRID, 0)
			FROM
				dbo.mUsr AS mu
				LEFT JOIN cteTTLCapital
				ON cteTTLCapital.wUsrRid = mu.RowID
				LEFT JOIN cteTTLChip
				ON cteTTLChip.wUsrRid = mu.RowID
				LEFT JOIN cteAllTeamMembers
				ON cteAllTeamMembers.wUsrRid = mu.RowID
				LEFT JOIN dbo.mDepartment md ON md.wCode = mu.wDept AND md.wUserLineGrp = mu.wLineGrp 
			WHERE
				mu.wStatus = 'ACTIVE'
						AND (mu.RowID = @pUserRID OR ISNULL(@pUserRID, 0) = 0)
						AND (mu.wUsrId = @pUsrId OR ISNULL(@pUsrId, '') = '')

		--SELECT
		--	RowID,
		--	mu.wUsrId,
		--	wCName AS wUsrCName,
		--	mu.wName AS wUsrEName
		--FROM
		--	dbo.mUsr AS mu
		--WHERE
		--	mu.wStatus = 'ACTIVE'; 

	END;



GO
