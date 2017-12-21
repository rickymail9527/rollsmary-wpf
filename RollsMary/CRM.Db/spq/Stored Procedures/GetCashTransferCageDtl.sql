CREATE PROCEDURE [spq].[GetCashTransferCageDtl] 
    (
      @pRowID BIGINT
    )
AS
    BEGIN
        SET NOCOUNT ON;

        SELECT  ctf.RowID ,
                ctf.wAmount ,
                ctf.wCageCodeIn ,
                ctf.wCashTranID ,
                ctf.wCurrCd ,
                ctf.wCurrRate ,
                ctf.wCrtDt ,
                ctf.wCrtBy ,
                ctf.wUpdDt ,
                ctf.wUpdBy
        FROM    dbo.eCashTransferCageDtl ctf
        WHERE   ctf.RowID = @pRowID;
    END;