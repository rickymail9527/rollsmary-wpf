SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [telb].[RecalTelebetAgentWalletBal_ByAgentCodeIn](
/*
	 版面: 重新算TelebetAgentWalletBal
	 EXEC  [telb].[RecalTelebetAgentWalletBal_ByAgentCodeIn] '1000010233',  '',0
	 EXEC  [telb].[RecalTelebetAgentWalletBal_ByAgentCodeIn] '1000010233',  'ASSIGN_POINT',0
	 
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
	  DELETE tawb
			 FROM telb.eTelebetAgentWalletBal AS tawb  LEFT JOIN
				telb.eTelebetAgentWalletTran AS taw ON taw.wAgentCodeIn = tawb.wAgentCodeIn  AND taw.wActionType = tawb.wActionType AND taw.wCompNo = tawb.wCompNo AND taw.wCageCodeIn = tawb.wCageCodeIn AND taw.wCurrCode = tawb.wCurrCode AND taw.wRatio = tawb.wRatio AND taw.wType = tawb.wType
				 AND taw.wStatus = 'C'
			 WHERE  taw.RowID IS NULL AND
				  tawb.wAgentCodeIn = @pAgentCodeIn AND (@pActionType = '' OR tawb.wActionType = @pActionType) ;


	   --Update 
	   ;WITH cteWalletTran AS(
		  SELECT taw.wAgentCodeIn, taw.wActionType,taw.wCompNo,taw.wCageCodeIn,taw.wCurrCode, taw.wRatio, taw.wType,
				    SUM(ISNULL(taw.wAmount,0) * IIF(taw.wTranType = 'CR',-1,1)) AS wTot_Amount, 
				    SUM(ISNULL(taw.wAmount_C,0) * IIF(taw.wTranType = 'CR',-1,1)) AS wTot_Amount_C, 
				    SUM(ISNULL(taw.wAmount_S,0) * IIF(taw.wTranType = 'CR',-1,1)) AS wTot_Amount_S, 
				    SUM(ISNULL(taw.wAmount_I,0) * IIF(taw.wTranType = 'CR',-1,1)) AS wTot_Amount_I, 
				    SUM(ISNULL(taw.wAmount_CI,0) * IIF(taw.wTranType = 'CR',-1,1)) AS wTot_Amount_CI, 
				    SUM(ISNULL(taw.wAmount_MI,0) * IIF(taw.wTranType = 'CR',-1,1)) AS wTot_Amount_MI
			 FROM telb.eTelebetAgentWalletTran AS taw INNER JOIN
				 telb.eTelebetAgentWalletBal AS tawb ON taw.wAgentCodeIn = tawb.wAgentCodeIn  AND taw.wActionType = tawb.wActionType AND taw.wCompNo = tawb.wCompNo AND taw.wCageCodeIn = tawb.wCageCodeIn AND taw.wCurrCode = tawb.wCurrCode AND taw.wRatio = tawb.wRatio AND taw.wType = tawb.wType
			 WHERE taw.wAgentCodeIn = @pAgentCodeIn AND (@pActionType = '' OR taw.wActionType = @pActionType) AND taw.wStatus = 'C'
			 GROUP BY taw.wAgentCodeIn, taw.wActionType,taw.wCompNo,taw.wCageCodeIn,taw.wCurrCode, taw.wRatio, taw.wType
	   )
	   UPDATE tawb
	   SET tawb.wAmount = taw.wTot_Amount,
		  tawb.wAmount_C = taw.wTot_Amount_C,
		  tawb.wAmount_S = taw.wTot_Amount_S,
		  tawb.wAmount_I = taw.wTot_Amount_I,
		  tawb.wAmount_CI = taw.wTot_Amount_CI,
		  tawb.wAmount_MI = taw.wTot_Amount_MI
		  FROM  telb.eTelebetAgentWalletBal AS tawb INNER JOIN
			  cteWalletTran AS taw ON taw.wAgentCodeIn = tawb.wAgentCodeIn  AND taw.wActionType = tawb.wActionType AND taw.wCompNo = tawb.wCompNo AND taw.wCageCodeIn = tawb.wCageCodeIn AND taw.wCurrCode = tawb.wCurrCode AND taw.wRatio = tawb.wRatio AND taw.wType = tawb.wType;
	   

	 --INSERT 
		;WITH cteWalletTran AS(
		  SELECT taw.wAgentCodeIn, taw.wActionType,taw.wCompNo,taw.wCageCodeIn,taw.wCurrCode, taw.wRatio, taw.wType,
				    SUM(ISNULL(taw.wAmount,0) * IIF(taw.wTranType = 'CR',-1,1)) AS wTot_Amount, 
				    SUM(ISNULL(taw.wAmount_C,0) * IIF(taw.wTranType = 'CR',-1,1)) AS wTot_Amount_C, 
				    SUM(ISNULL(taw.wAmount_S,0) * IIF(taw.wTranType = 'CR',-1,1)) AS wTot_Amount_S, 
				    SUM(ISNULL(taw.wAmount_I,0) * IIF(taw.wTranType = 'CR',-1,1)) AS wTot_Amount_I, 
				    SUM(ISNULL(taw.wAmount_CI,0) * IIF(taw.wTranType = 'CR',-1,1)) AS wTot_Amount_CI, 
				    SUM(ISNULL(taw.wAmount_MI,0) * IIF(taw.wTranType = 'CR',-1,1)) AS wTot_Amount_MI
			 FROM telb.eTelebetAgentWalletTran AS taw LEFT JOIN
				 telb.eTelebetAgentWalletBal AS tawb ON taw.wAgentCodeIn = tawb.wAgentCodeIn  AND taw.wActionType = tawb.wActionType AND taw.wCompNo = tawb.wCompNo AND taw.wCageCodeIn = tawb.wCageCodeIn AND taw.wCurrCode = tawb.wCurrCode AND taw.wRatio = tawb.wRatio AND taw.wType = tawb.wType
			 WHERE  tawb.wAgentCodeIn IS NULL AND
				  taw.wAgentCodeIn = @pAgentCodeIn AND (@pActionType = '' OR taw.wActionType = @pActionType) AND taw.wStatus = 'C'
			 GROUP BY taw.wAgentCodeIn, taw.wActionType,taw.wCompNo,taw.wCageCodeIn,taw.wCurrCode, taw.wRatio,taw.wType
	   )
	  INSERT INTO telb.eTelebetAgentWalletBal (wAgentCodeIn, wCompNo, wCageCodeIn, wCurrCode, wRatio, wActionType, wType, wAmount, wAmount_C, wAmount_S, wAmount_I, wAmount_CI, wAmount_MI)
	   SELECT  taw.wAgentCodeIn, taw.wCompNo,taw.wCageCodeIn,taw.wCurrCode, taw.wRatio,taw.wActionType,taw.wType,
			 taw.wTot_Amount,
			 taw.wTot_Amount_C,
			 taw.wTot_Amount_S,
			 taw.wTot_Amount_I,
			 taw.wTot_Amount_CI,
			 taw.wTot_Amount_MI
		  FROM  cteWalletTran AS taw ;
	   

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
		  DECLARE @sErrorNum INT ,
			 @sCatchErrorMessage NVARCHAR(4000) ,
			 @xstate INT ,
			 @sProcedureName VARCHAR(100) ,
			 @sRtnCodeLog INT ,
			 @sErrMessageLog NVARCHAR(4000);
        
		  SET @sErrorNum = ERROR_NUMBER();
		  SET @sCatchErrorMessage = ERROR_MESSAGE();
		  SET @xstate = XACT_STATE();
		  SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
		  IF @sBeginTranCount = 0
			 BEGIN
				IF @xstate != 0
				    ROLLBACK;

			 END;
		  ELSE
			 THROW;             			
                              
	   END CATCH;

END
GO
