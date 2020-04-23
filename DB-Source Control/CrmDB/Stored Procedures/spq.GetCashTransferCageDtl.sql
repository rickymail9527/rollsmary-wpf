SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCashTransferCageDtl] 
    (
      @pCashTranID BIGINT
    )
AS
    BEGIN
        SET NOCOUNT ON;

        SELECT  ctf.RowID ,
                ctf.wAmount ,
                ctf.wCageCodeIn ,
                ctf.wCashTranID ,
                ctf.wCurrCd  
        FROM    dbo.eCashTransferCageDtl ctf
        WHERE   ctf.wCashTranID = @pCashTranID;
    END;


GO
