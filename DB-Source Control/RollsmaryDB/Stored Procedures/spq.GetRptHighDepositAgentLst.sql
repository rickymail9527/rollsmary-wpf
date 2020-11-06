SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[GetRptHighDepositAgentLst]
  (
	/*版面:大額名單報表 
	  2019-11-05,OP#35030,大額label 優化,統一用[dbo].[fnHighDepositAgent]()
	  2019-11-07,OP#35030，取大額Agent改為sp方式

	  EXEC spq.GetRptHighDepositAgentLst ''
	*/
      @pAgentCodeIn VARCHAR(14) = ''
    )
AS
BEGIN
    SET NOCOUNT ON;
	DECLARE @sNow DATETIME2 = dbo.fnUTC8Now();

	/* --For DBML
	DECLARE @sDS_RtnList TABLE (
	  wAgentCodeIn	    VARCHAR(14),
	  wAgentCode		NVARCHAR(20),
	  wAgentCode_Display NVARCHAR(30),
      wAgentCName	    NVARCHAR(50),
	  wHighLevel        VARCHAR(10),    --大額層級：  BIG 大額，  HIGH 高額， GIANT 巨額 
	  wStoreCashChipHKD NUMERIC(18,6),  --存卡
	  wMthInterestAmtHKD NUMERIC(18,6), --月息
	  wHoldChipAmtHKD NUMERIC(18,6),    --凍結存款
	  wHighDepositAmtHKD NUMERIC(18,6)  --存卡 + 月息 - 凍結存款
	)
	SELECT * FROM @sDS_RtnList; RETURN;--*/

	DECLARE @sAgentHighDeposit TABLE (
		wAgentCodeIn	VARCHAR(14),
		wStoreCashChip  NUMERIC(18,6),
		wMthInterestAmt NUMERIC(18,6),
		wHoldChipAmt    NUMERIC(18,6),
		wHighDepositLvl VARCHAR(10)    
    )

	INSERT INTO  @sAgentHighDeposit(wAgentCodeIn,wStoreCashChip,wMthInterestAmt,wHoldChipAmt,wHighDepositLvl)
    EXEC [spq].[GetHighDepositAgentLst] @pAgentCodeIn

	SELECT    ma.wAgentCodeIn,
			  ma.wAgentCode,
			  ma.wAgentCode_Display,
			  ma.wCName AS wAgentCName,
			  wHighLevel  = ISNULL(hd.wHighDepositLvl,''),
			  hd.wStoreCashChip AS wStoreCashChipHKD,
			  hd.wMthInterestAmt AS wMthInterestAmtHKD,
			  hd.wHoldChipAmt AS wHoldChipAmtHKD,
			  wHighDepositAmtHKD = (hd.wStoreCashChip + hd.wMthInterestAmt - hd.wHoldChipAmt)
	FROM dbo.mAgent ma 
	INNER JOIN @sAgentHighDeposit hd ON ma.wAgentCodeIn = hd.wAgentCodeIn
	WHERE  ma.wStatus IN ('A','I') 
	   AND ma.wType = 'AGENT'
	   AND (ISNULL(@pAgentCodeIn,'') = '' OR ma.wAgentCodeIn = ISNULL(@pAgentCodeIn,''))
END
GO
