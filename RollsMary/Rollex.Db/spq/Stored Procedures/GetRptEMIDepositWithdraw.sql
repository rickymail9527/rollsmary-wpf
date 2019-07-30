CREATE PROCEDURE [spq].[GetRptEMIDepositWithdraw]
	(

	/*
		版面:  EMI報表-->員工存取報表
		Remark:
		exec [spq].[GetRptEMIDepositWithdraw] '','',null,null,''
	*/
	  @pUsrId VARCHAR(15) = '',
	  @pCName NVARCHAR(30) = '',
	  @pFmDate DATETIME2 = NULL,
	  @pToDate DATETIME2 = NULL,
	  @pLineGrp	NVARCHAR(20)=''		--20170517 R#30577 加上wLineGrp處理
	)
AS
	BEGIN
		SET NOCOUNT ON;

		WITH	cteChipTran
				  AS (
					   SELECT
						wUsrRid,
						ect.wTranType,
						wType = 'ChipTran',
						ect.wCashChip AS wAmount,
						ect.wDate,
						ect.wRemark,
						ect.wCompNo
					   FROM
						dbo.eUsrChipTran AS ect
					   WHERE
						--ect.wStatus = 'O'
						--AND 
                        ect.wType = 'B'
						AND ( @pFmDate IS NULL
							  OR ect.wDate >= @pFmDate )
						AND ( @pToDate IS NULL
							  OR ect.wDate <= @pToDate )
					 ),
				cteCapitalTran
				  AS (
					   SELECT
						mucm.wUsrRid,
						ect.wTranType,
						wType = 'CapitalTran',
						ect.wAmount,
						ect.wDate,
						ect.wRemark,
						ect.wCompNo
					   FROM
						dbo.eCapitalTran AS ect
						INNER JOIN dbo.mUsrCapitalMapping AS mucm
						ON mucm.wCapitalTranRefNo = ect.wRefNo
					   WHERE
						--ect.wStatus = 'O'
						--AND 
                        ( @pFmDate IS NULL
							  OR ect.wDate >= @pFmDate )
						AND ( @pToDate IS NULL
							  OR ect.wDate <= @pToDate )
					 ),
				cteAllTran
				  AS (
					   SELECT
						cteChipTran.wUsrRid,
						cteChipTran.wTranType,
						cteChipTran.wType,
						cteChipTran.wAmount,
						cteChipTran.wDate,
						cteChipTran.wRemark,
						cteChipTran.wCompNo
					   FROM
						cteChipTran
					   UNION
					   SELECT
						cteCapitalTran.wUsrRid,
						cteCapitalTran.wTranType,
						cteCapitalTran.wType,
						cteCapitalTran.wAmount,
						cteCapitalTran.wDate,
						cteCapitalTran.wRemark,
						cteCapitalTran.wCompNo
					   FROM
						cteCapitalTran
					 )
			SELECT
				mu.RowID,
				mu.wUsrId,
				mu.wCName,
				mu.wName,
				mu.wSex,
				ISNULL(mu.wSMSTel, '') AS wSMSTel,
				ISNULL(muc.wBTMCardNo, '') AS wBTMCardNo,
				cteAllTran.wTranType,
				cteAllTran.wType,
				cteAllTran.wAmount,
				cteAllTran.wDate,
				ISNULL(cteAllTran.wRemark, '') AS wRemark,
				mc.wCName AS wCompCName
			FROM
				dbo.mUsr AS mu
				LEFT JOIN dbo.mUsrCard AS muc
				ON muc.wUsrRid = mu.RowID                
				INNER JOIN cteAllTran
				ON cteAllTran.wUsrRid = mu.RowID
                LEFT JOIN dbo.mCompany AS mc
                ON mc.wCompNo = cteAllTran.wCompNo
			WHERE
				( @pCName = ''
				  OR mu.wCName LIKE '%' + @pCName + '%' )
				AND ( @pUsrId = ''
					  OR @pUsrId LIKE '%' + mu.wUsrId + '%' )
				AND (@pLineGrp='' OR mu.wLineGrp = @pLineGrp)		--20170517 R#30577 加上wLineGrp處理
			ORDER BY
				cteAllTran.wDate;
	END;