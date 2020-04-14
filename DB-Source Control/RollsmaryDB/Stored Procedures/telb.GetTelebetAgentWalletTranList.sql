SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [telb].[GetTelebetAgentWalletTranList]
(
/*

		版面: 電投 - > 好易投錢包管理
		Remark: 
		[telb].[GetTelebetAgentWalletTranList] '','','','','','','',null,null,null,null,null,'',1,100
*/
	@pAgentCodeIn  VARCHAR(14),
	@pTranType		VARCHAR(2),
	@pActionType	VARCHAR(20),
	@pType	VARCHAR(20),
	@pCapitalType	VARCHAR(20),
    @pStatus		VARCHAR(1),
	@pCurrCode	VARCHAR(3),
	@pRatio		NUMERIC(18,4),			--過濾器要加: 1. 時間段; 2.貨幣;3.地區 場館; 4.佔成數 20180518
	@pCompNo	INT,					--過濾器要加: 1. 時間段; 2.貨幣;3.地區 場館; 4.佔成數 20180518
	@pCageCodeIn	VARCHAR(14),		--過濾器要加: 1. 時間段; 2.貨幣;3.地區 場館; 4.佔成數 20180518
	@pBeginDt		DATETIME2,				--過濾器要加: 1. 時間段; 2.貨幣;3.地區 場館; 4.佔成數 20180518
	@pEndDt		DATETIME2,				--過濾器要加: 1. 時間段; 2.貨幣;3.地區 場館; 4.佔成數 20180518
	@pLineGrp VARCHAR(50) ,
	@pPageNum INT = 1,
    @pPageSize INT = 999     
)
AS
    BEGIN
        SET NOCOUNT ON;
		
		SET @pAgentCodeIn = ISNULL(@pAgentCodeIn,'');
		SET @pTranType = ISNULL(@pTranType,'');
		SET @pActionType = ISNULL(@pActionType,'');
		SET @pType = ISNULL(@pType,' ')	;
		SET @pCapitalType = ISNULL(@pCapitalType,' ')	;
		SET @pStatus = ISNULL(@pStatus,' ')	;
		SET @pCurrCode = ISNULL(@pCurrCode,' ')	;

		--過濾器要加: 1. 時間段; 2.貨幣;3.地區 場館; 4.佔成數 20180518
		SET @pRatio = ISNULL(@pRatio,-1);
		SET @pCompNo = ISNULL(@pCompNo,0);
		SET @pCageCodeIn = ISNULL(@pCageCodeIn,'');
	
        IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        
	

        WITH cteData AS ( 
			SELECT  awt.RowID, awt.wCompNo, awt.wCageCodeIn, awt.wDate, awt.wShift, awt.wCurDateTime, awt.wAgentCodeIn,ma.wAgentCode_Display,ma.wAgentCode,ma.wCName AS wAgentCName, awt.wTranType, 
					awt.wActionType, awt.wType, awt.wCapitalType, awt.wCurrCode, awt.wRatio, awt.wAmount, awt.wAmount_C, awt.wAmount_S, awt.wAmount_I, awt.wAmount_CI,
					awt.wAmount_MI, awt.wRemark, awt.wGuid, awt.wChipGuid, awt.wIOUGuid, awt.wUpdBy,mu.wCName AS wUpdByCName, awt.wAuthBy,au.wCName AS wAuthByCName, awt.wUpdDt,awt.wStatus,
					'' AS wChipRefNo,
					'' AS wIOURefNo
					--IIF(ISNULL(ct.wRefNo,'') = '',awt.wChipGuid,ct.wRefNo) AS wChipRefNo,
					--IIF(ISNULL(it.wRefNo,'') = '',awt.wIOUGuid,it.wRefNo) AS wIOURefNo
			FROM telb.eTelebetAgentWalletTran AS awt
					LEFT JOIN dbo.mAgent AS ma ON awt.wAgentCodeIn = ma.wAgentCodeIn
					--LEFT JOIN (SELECT wGuid,wRefNo FROM dbo.eChipTran GROUP BY wGuid,wRefNo) AS ct 
					--			ON ISNULL(awt.wChipGuid,'') = ct.wGuid
					--LEFT JOIN (SELECT wGuid,wRefNo FROM dbo.eIOUTran GROUP BY wGuid,wRefNo) AS it 
					--			ON ISNULL(awt.wIOUGuid,'') = it.wGuid		
					LEFT JOIN dbo.mUsr AS mu ON awt.wUpdBy = mu.RowID 
					LEFT JOIN dbo.mUsr AS au ON awt.wAuthBy = au.RowID
			WHERE (@pAgentCodeIn = '' OR awt.wAgentCodeIn = @pAgentCodeIn)
					AND (@pTranType = '' OR awt.wTranType = @pTranType)
					AND (@pActionType = '' OR awt.wActionType = @pActionType)
					AND (@pType = '' OR awt.wType = @pType)
					AND (@pCapitalType = '' OR awt.wCapitalType = @pCapitalType)
					AND (@pStatus = '' OR awt.wStatus = @pStatus)
					AND (@pCurrCode = '' OR awt.wCurrCode = @pCurrCode)
					AND (@pLineGrp = '' OR ma.wLineGrp = @pLineGrp OR ma.wViewGrp = @pLineGrp)   
					--過濾器要加: 1. 時間段; 2.貨幣;3.地區 場館; 4.佔成數 20180518
					AND (@pRatio = -1 OR awt.wRatio = @pRatio)
					AND (@pCompNo = 0 OR awt.wCompNo = @pCompNo)
					AND (@pCageCodeIn = '' OR awt.wCageCodeIn = @pCageCodeIn)
					AND (@pBeginDt IS NULL OR (awt.wCurDateTime >= @pBeginDt))
					AND (@pEndDt IS NULL OR (awt.wCurDateTime <= @pEndDt))               

		),cteRecordCount AS (
			SELECT COUNT(0) AS wRecordCount FROM cteData
		)
		SELECT awt.*, rd.wRecordCount FROM cteData awt, cteRecordCount AS rd							           
            ORDER BY awt.wUpdDt DESC
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
		FETCH NEXT @pPageSize ROWS ONLY
			OPTION  ( RECOMPILE );
    END;










GO
