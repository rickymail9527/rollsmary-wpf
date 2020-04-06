SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[RecalTelebetWalletBal_ByAgentCodeIn](
/*
	 版面: 重新算TelebetWalletBal
	 EXEC  [util].[RecalTelebetWalletBal_ByAgentCodeIn] '1000010233',  '',0
	 EXEC  [util].[RecalTelebetWalletBal_ByAgentCodeIn] '1000010233',  'ASSIGN_POINT',0
	 
*/
  @pAgentCodeIn VARCHAR(14),
  @pActionType VARCHAR(20) = '',
  @pTestMode INT = 0 -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

    SET @pActionType = ISNULL(@pActionType,'');

    DECLARE @sBeginTranCount		INT = 0;

    SET @sBeginTranCount = @@trancount;

    BEGIN TRY
	  IF @sBeginTranCount = 0
	   BEGIN
		  BEGIN TRAN;
	   END;

	   --delete
	  DELETE twb
			 FROM dbo.TelebetWalletBal AS twb  LEFT JOIN
				dbo.TelebetWalletTran AS twt ON twt.AgentCodeIn = twb.AgentCodeIn  AND twt.ActionType = twb.ActionType AND twt.CompNo = twb.CompNo AND twt.CageCodeIn = twb.CageCodeIn AND twt.CurrCode = twb.CurrCode AND twt.Ratio = twb.Ratio AND twt.StoreType = twb.StoreType
				 AND twt.SysStatus = 'C'
			 WHERE  twt.RowID IS NULL AND
				  twb.AgentCodeIn = @pAgentCodeIn AND (@pActionType = '' OR twb.ActionType = @pActionType) ;


	   --Update 
	   ;WITH cteWalletTran AS(
		  SELECT twt.AgentCodeIn, twt.ActionType,twt.CompNo,twt.CageCodeIn,twt.CurrCode, twt.Ratio, twt.StoreType,
				    SUM(ISNULL(twt.Amount,0) * IIF(twt.TranType = 'CR',-1,1)) AS Tot_Amount, 
				    SUM(ISNULL(twt.AmountC,0) * IIF(twt.TranType = 'CR',-1,1)) AS Tot_AmountC, 
				    SUM(ISNULL(twt.AmountS,0) * IIF(twt.TranType = 'CR',-1,1)) AS Tot_AmountS, 
				    SUM(ISNULL(twt.AmountI,0) * IIF(twt.TranType = 'CR',-1,1)) AS Tot_AmountI, 
				    SUM(ISNULL(twt.AmountCI,0) * IIF(twt.TranType = 'CR',-1,1)) AS Tot_AmountCI, 
				    SUM(ISNULL(twt.AmountMI,0) * IIF(twt.TranType = 'CR',-1,1)) AS Tot_AmountMI
			 FROM dbo.TelebetWalletTran AS twt INNER JOIN
				 dbo.TelebetWalletBal AS twb ON twt.AgentCodeIn = twb.AgentCodeIn  AND twt.ActionType = twb.ActionType AND twt.CompNo = twb.CompNo AND twt.CageCodeIn = twb.CageCodeIn AND twt.CurrCode = twb.CurrCode AND twt.Ratio = twb.Ratio AND twt.StoreType = twb.StoreType
			 WHERE twt.AgentCodeIn = @pAgentCodeIn AND (@pActionType = '' OR twt.ActionType = @pActionType) AND twt.SysStatus = 'C'
			 GROUP BY twt.AgentCodeIn, twt.ActionType,twt.CompNo,twt.CageCodeIn,twt.CurrCode, twt.Ratio, twt.StoreType
	   )
	   UPDATE twb
	   SET twb.Amount = cwt.Tot_Amount,
		  twb.AmountC = cwt.Tot_AmountC,
		  twb.AmountS = cwt.Tot_AmountS,
		  twb.AmountI = cwt.Tot_AmountI,
		  twb.AmountCI = cwt.Tot_AmountCI,
		  twb.AmountMI = cwt.Tot_AmountMI
		  FROM  dbo.TelebetWalletBal AS twb INNER JOIN
			  cteWalletTran AS cwt ON cwt.AgentCodeIn = twb.AgentCodeIn  AND cwt.ActionType = twb.ActionType AND cwt.CompNo = twb.CompNo AND cwt.CageCodeIn = twb.CageCodeIn AND cwt.CurrCode = twb.CurrCode AND cwt.Ratio = twb.Ratio AND cwt.StoreType = twb.StoreType;
	   

	 --INSERT 
		;WITH cteWalletTran AS(
		  SELECT twt.AgentCodeIn, twt.ActionType,twt.CompNo,twt.CageCodeIn,twt.CurrCode, twt.Ratio, twt.StoreType,
				    SUM(ISNULL(twt.Amount,0) * IIF(twt.TranType = 'CR',-1,1)) AS Tot_Amount, 
				    SUM(ISNULL(twt.AmountC,0) * IIF(twt.TranType = 'CR',-1,1)) AS Tot_AmountC, 
				    SUM(ISNULL(twt.AmountS,0) * IIF(twt.TranType = 'CR',-1,1)) AS Tot_AmountS, 
				    SUM(ISNULL(twt.AmountI,0) * IIF(twt.TranType = 'CR',-1,1)) AS Tot_AmountI, 
				    SUM(ISNULL(twt.AmountCI,0) * IIF(twt.TranType = 'CR',-1,1)) AS Tot_AmountCI, 
				    SUM(ISNULL(twt.AmountMI,0) * IIF(twt.TranType = 'CR',-1,1)) AS Tot_AmountMI
			 FROM dbo.TelebetWalletTran AS twt LEFT JOIN
				 dbo.TelebetWalletBal AS twb ON twt.AgentCodeIn = twb.AgentCodeIn  AND twt.ActionType = twb.ActionType AND twt.CompNo = twb.CompNo AND twt.CageCodeIn = twb.CageCodeIn AND twt.CurrCode = twb.CurrCode AND twt.Ratio = twb.Ratio AND twt.StoreType = twb.StoreType
			 WHERE  twb.AgentCodeIn IS NULL AND
				  twt.AgentCodeIn = @pAgentCodeIn AND (@pActionType = '' OR twt.ActionType = @pActionType) AND twt.SysStatus = 'C'
			 GROUP BY twt.AgentCodeIn, twt.ActionType,twt.CompNo,twt.CageCodeIn,twt.CurrCode, twt.Ratio,twt.StoreType
	   )
	  INSERT INTO dbo.TelebetWalletBal (AgentCodeIn, CompNo, CageCodeIn, CurrCode, Ratio, ActionType, StoreType, Amount, AmountC, AmountS, AmountI, AmountCI, AmountMI)
	   SELECT  cwt.AgentCodeIn, cwt.CompNo,cwt.CageCodeIn,cwt.CurrCode, cwt.Ratio,cwt.ActionType,cwt.StoreType,
			 cwt.Tot_Amount,
			 cwt.Tot_AmountC,
			 cwt.Tot_AmountS,
			 cwt.Tot_AmountI,
			 cwt.Tot_AmountCI,
			 cwt.Tot_AmountMI
		  FROM  cteWalletTran AS cwt ;
	   

	   IF @sBeginTranCount = 0
		  AND @@trancount > 0
		  BEGIN
			 IF @pTestMode = 1
					   ROLLBACK;
				ELSE
					   COMMIT;
	   END;
	END TRY
	BEGIN CATCH
	DECLARE 
        @sErrorNum INT, 
        @sCatchErrorMessage NVARCHAR(4000), 
        @xstate INT,
        @sProcedureName VARCHAR(100),
        @sRtnCodeLog INT,
        @sErrMessageLog NVARCHAR(4000)
        
		SET @sErrorNum = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);

		IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
			ROLLBACK;
		END
	ELSE
			THROW
    END CATCH

END
GO
