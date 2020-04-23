SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetHoldChipTranCount]
(
    /*
		版面:用於顯示RollsMary MainPage 最下面的凍結存款提示的數字
		EXEC [spq].[GetHoldChipTranCount] 10,'1000000001'
	*/
    @pCompNo     INT,
    @pCageCodeIn VARCHAR(14)
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT COUNT(aph.RowID) AS RecCount,
           MAX(aph.UpdDT)   AS UpdDT
    FROM dbo.AgentProfileHoldChipTran AS aph WITH (NOLOCK)
    WHERE aph.RecStatus = 'A'
	      AND aph.HoldStatus = 'O' AND ISNULL(aph.FreezeUUID,'') <> '' AND ISNULL(aph.UnFreezeUUID,'') = ''
		         --OR (ExpiryType = 'LONGTERM' OR (aph.ExpiryType = 'ONETIME' AND dbo.fnUTC8Now() > aph.ExpiryDate))
               
          --AND ptc.CompNo = @pCompNo       --公司參數沒確認
          --AND ptc.CageCodeIn = @pCageCodeIn;
END;
GO
