SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCashTransferRefund_RefNo] 
    (
      @pRefNo VARCHAR(30)
    )
AS
    BEGIN
        SET NOCOUNT ON;

        SELECT  ctf.RowID,
                ctf.wRefNo,
                ctf.wRefRID,
                ctf.wInAgentCodeIn,
                ctf.wOutAgentCodeIn,
                ctf.wCurrCode,
                ctf.wAmount,
                ctf.wType,
                ctf.wRemark,
                ctf.wStatus,
                ctf.wCashTransferStatus,
                ctf.wTransferGUID,
                ctf.wCrtBy,
                ctf.wCrtDt,
                ctf.wUpdBy,
                ctf.wUpdDt,
                ma.wAgentCode_Display AS wInAgentCode_Display,
                ma.wCName AS wInCName,
                ma2.wAgentCode_Display AS wOutAgentCode_Display,
                ma2.wCName AS wOutCName,
                mu.wCName AS wCrtByCName,
                mu2.wCName AS wUpdByCName, 
                ect.wRefNo AS wCashTransferRefNo,
                ect.wTranDt AS wDebitDt
        FROM    dbo.eCashTransferRefund ctf
        INNER JOIN dbo.eCashTransfer ect
        ON ctf.wRefRID = ect.RowID
        INNER JOIN RollsMary.dbo.mAgent ma
        ON ctf.wInAgentCodeIn = ma.wAgentCodeIn
        INNER JOIN RollsMary.dbo.mAgent ma2
        ON ctf.wOutAgentCodeIn = ma2.wAgentCodeIn
        LEFT JOIN RollsMary.dbo.mUsr mu
        ON ctf.wCrtBy = mu.RowID
        LEFT JOIN RollsMary.dbo.mUsr mu2
        ON ctf.wUpdBy = mu2.RowID
        WHERE   ctf.wRefNo = @pRefNo;
    END;



GO
