CREATE PROCEDURE [spq].[GetUsrChipTran_RefNo]
	(
	  @pRowID BIGINT = 0,
	  @pRefNo VARCHAR(15),
	  @pTranType CHAR(2)
	)
AS
	BEGIN

		SELECT
			ect.RowID,
			ect.wCompNo,
			ect.wCageCodeIn,
			ect.wDate,
			ect.wCurDateTime,
			ect.wShift,
			ect.wOrgDate,
			ect.wCounter,
			ect.wTranType,
			ect.wUsrRid,
			ect.wAgentCodeIn,
			mu.wCName AS wDepositor,
			ect.wCashChip,
			ect.wType,
			ect.wSysRemark,
			ect.wRemark,
			ect.wStatus,
			ect.wTotSetAmt_Cash,
			ect.wPeriodCodeIn,
			ect.wGuid,
			ect.wUpdBy,
			ect.wUpdDt,
			ect.wGrpTotAmt_Cash,
			ect.wAuthBy,
			ect.wCurrCode,
			ect.wFxRate,
			ect.wLocGrpTotAmt_Cash,
			ect.wLineGrp,
			a.wCName AS wAgentCName,
			a.wAgentCode,
			cu.wCName AS wCurrCName,
            --ISNULL(ect2.RowID, 0) AS wChipTranRid
            wChipTranRid = CAST(0 AS BIGINT),
			ect.wActualAmount
		FROM
			dbo.eUsrChipTran ect
			INNER JOIN mCompany m WITH ( NOLOCK )
			ON m.wCompNo = ect.wCompNo			
			INNER JOIN mAgent AS a
			ON ect.wAgentCodeIn = a.wAgentCodeIn
			INNER JOIN mCurrency AS cu
			ON ect.wCurrCode = cu.wCurrCode
			LEFT JOIN dbo.mUsr AS mu
            ON mu.RowID = ect.wUsrRid
            --LEFT JOIN dbo.eChipTran AS ect2 WITH (NOLOCK)
            --ON ect2.wGuid = ect.wGuid
		WHERE
			( ect.RowID = @pRowID
			  OR @pRowID = 0 )
			AND ( ect.wTranType = @pTranType
				  OR @pTranType = '' );
	END;