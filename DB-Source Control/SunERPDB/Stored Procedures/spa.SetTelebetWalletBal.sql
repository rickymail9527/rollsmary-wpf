SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetTelebetWalletBal] (
	@pOrgXML XML , 
	@pNewXML XML ,      
	@pMainCompNo INT ,
	@pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pNonceToken VARCHAR(64) ,
	@pErrCode INT = 0 OUTPUT ,
	@pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    DECLARE @sBeginTranCount		INT = 0

	DECLARE @vDataSet_SetTelebetWalletBal TABLE(
		AgentCodeIn VARCHAR(14),
		CompNo INT,
		CageCodeIn VARCHAR(14),
		CurrCode VARCHAR(3),
		Ratio NUMERIC,
		TranType VARCHAR(2),
		ActionType VARCHAR(20),
		StoreType VARCHAR(20),
		Amount NUMERIC,
		AmountC NUMERIC,
		AmountS NUMERIC,
		AmountI NUMERIC,
		AmountCI NUMERIC,
		AmountMI NUMERIC,
		RecordState VARCHAR(1)
    );

	DECLARE @vDataSet_SetTelebetWalletTranOrg TABLE(
		RowID BIGINT,
		CompNo INT,
		CageCodeIn VARCHAR(14),
		AgentCodeIn VARCHAR(14),
		TranType VARCHAR(2),
		ActionType VARCHAR(20),
		StoreType VARCHAR(20),
		CurrCode VARCHAR(3),
		Ratio NUMERIC(18,4),
		Amount NUMERIC(18,4),
		AmountC NUMERIC(18,4),
		AmountS NUMERIC(18,4),
		AmountI NUMERIC(18,4),
		AmountCI NUMERIC(18,4),
		AmountMI NUMERIC(18,4),
		SysStatus VARCHAR(1)
    );

	DECLARE @vDataSet_SetTelebetWalletTranNew TABLE(
		RowID BIGINT,
		CompNo INT,
		CageCodeIn VARCHAR(14),
		AgentCodeIn VARCHAR(14),
		TranType VARCHAR(2),
		ActionType VARCHAR(20),
		StoreType VARCHAR(20),
		CurrCode VARCHAR(3),
		Ratio NUMERIC(18,4),
		Amount NUMERIC(18,4),
		AmountC NUMERIC(18,4),
		AmountS NUMERIC(18,4),
		AmountI NUMERIC(18,4),
		AmountCI NUMERIC(18,4),
		AmountMI NUMERIC(18,4),
		SysStatus VARCHAR(1),
		RecordState VARCHAR(1)
    );

	DECLARE @vDataSet_CheckAmount TABLE(
		AgentCodeIn VARCHAR(14),
		CurrCode VARCHAR(3),
		Ratio NUMERIC(18,4),
		Amount NUMERIC(18,4)
	)

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';
	
	INSERT INTO @vDataSet_SetTelebetWalletTranOrg
	(
	    RowID,
	    CompNo,
	    CageCodeIn,
	    AgentCodeIn,
		TranType,
	    ActionType,
	    StoreType,
	    CurrCode,
	    Ratio,
	    Amount,
	    AmountC,
	    AmountS,
	    AmountI,
	    AmountCI,
	    AmountMI,
	    SysStatus
	)
	SELECT
		RowID = T.tmp.value('@RowID', 'BIGINT'),
		CompNo = T.tmp.value('@CompNo', 'INT'),
		CageCodeIn = T.tmp.value('@CageCodeIn', 'VARCHAR(14)'),
		AgentCodeIn = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)'),
		TranType = T.tmp.value('@TranType', 'VARCHAR(2)'),
		ActionType = T.tmp.value('@ActionType', 'VARCHAR(20)'),
		StoreType = T.tmp.value('@StoreType', 'VARCHAR(20)'),
		CurrCode = T.tmp.value('@CurrCode', 'VARCHAR(3)'),
		Ratio = T.tmp.value('@Ratio', 'NUMERIC(18,4)'),
		Amount = T.tmp.value('@Amount', 'NUMERIC(18,4)'),
		AmountC = T.tmp.value('@AmountC', 'NUMERIC(18,4)'),
		AmountS = T.tmp.value('@AmountS', 'NUMERIC(18,4)'),
		AmountI = T.tmp.value('@AmountI', 'NUMERIC(18,4)'),
		AmountCI = T.tmp.value('@AmountCI', 'NUMERIC(18,4)'),
		AmountMI = T.tmp.value('@AmountMI', 'NUMERIC(18,4)'),
		SysStatus = T.tmp.value('@SysStatus', 'VARCHAR(1)')
    FROM @pOrgXML.nodes('/DataSet/Record') T (tmp)
	
	INSERT INTO @vDataSet_SetTelebetWalletTranNew
	(
	    RowID,
	    CompNo,
	    CageCodeIn,
	    AgentCodeIn,
		TranType,
	    ActionType,
	    StoreType,
	    CurrCode,
	    Ratio,
	    Amount,
	    AmountC,
	    AmountS,
	    AmountI,
	    AmountCI,
	    AmountMI,
	    SysStatus,
		RecordState
	)
	SELECT
		RowID = T.tmp.value('@RowID', 'BIGINT'),
		CompNo = T.tmp.value('@CompNo', 'INT'),
		CageCodeIn = T.tmp.value('@CageCodeIn', 'VARCHAR(14)'),
		AgentCodeIn = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)'),
		TranType = T.tmp.value('@TranType', 'VARCHAR(2)'),
		ActionType = T.tmp.value('@ActionType', 'VARCHAR(20)'),
		StoreType = T.tmp.value('@StoreType', 'VARCHAR(20)'),
		CurrCode = T.tmp.value('@CurrCode', 'VARCHAR(3)'),
		Ratio = T.tmp.value('@Ratio', 'NUMERIC(18,4)'),
		Amount = T.tmp.value('@Amount', 'NUMERIC(18,4)'),
		AmountC = T.tmp.value('@AmountC', 'NUMERIC(18,4)'),
		AmountS = T.tmp.value('@AmountS', 'NUMERIC(18,4)'),
		AmountI = T.tmp.value('@AmountI', 'NUMERIC(18,4)'),
		AmountCI = T.tmp.value('@AmountCI', 'NUMERIC(18,4)'),
		AmountMI = T.tmp.value('@AmountMI', 'NUMERIC(18,4)'),
		SysStatus = T.tmp.value('@SysStatus', 'VARCHAR(1)'),
		RecordState = T.tmp.value('@RecordState', 'VARCHAR(1)')
    FROM @pNewXML.nodes('/DataSet/Record') T (tmp)
	
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking
		
        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		--去掉一些不需要處理到的記錄
		DELETE newr
		FROM @vDataSet_SetTelebetWalletTranNew newr
		LEFT JOIN @vDataSet_SetTelebetWalletTranOrg oldr ON oldr.RowID = newr.RowID
		WHERE (newr.RecordState = 'I' AND newr.SysStatus <> 'C') AND
			  (newr.RecordState = 'U' AND newr.SysStatus <> 'C' AND oldr.SysStatus <> 'C') AND
			  (newr.RecordState = 'D' AND oldr.SysStatus <> 'C')

		IF EXISTS ( SELECT  1
                    FROM    @vDataSet_SetTelebetWalletTranNew
					WHERE   RecordState = 'I' )
        BEGIN
			INSERT INTO @vDataSet_SetTelebetWalletBal
			(
			    AgentCodeIn, CompNo, CageCodeIn, CurrCode, Ratio,
			    ActionType, StoreType, Amount,
			    AmountC, AmountS, AmountI, AmountCI, AmountMI,
			    RecordState
			)
			SELECT  
				AgentCodeIn, CompNo, CageCodeIn, CurrCode, Ratio, 
				ActionType, StoreType, SUM(ISNULL(Amount,0) * IIF(TranType = 'CR',-1,1)), 
				SUM(ISNULL(AmountC,0) * IIF(TranType = 'CR',-1,1)), SUM(ISNULL(AmountS,0) * IIF(TranType = 'CR',-1,1)),
				SUM(ISNULL(AmountI,0) * IIF(TranType = 'CR',-1,1)), SUM(ISNULL(AmountCI,0) * IIF(TranType = 'CR',-1,1)), 
				SUM(ISNULL(AmountMI,0) * IIF(TranType = 'CR',-1,1)), 
				'I'
			FROM @vDataSet_SetTelebetWalletTranNew
			WHERE RecordState = 'I' AND SysStatus = 'C'
			GROUP BY AgentCodeIn, CompNo, CageCodeIn, CurrCode, Ratio, 
				ActionType, StoreType
        END;

		IF EXISTS ( SELECT  1
                    FROM @vDataSet_SetTelebetWalletTranNew
					WHERE RecordState = 'U' )
        BEGIN
			--group by 條件不變的情況
			INSERT INTO @vDataSet_SetTelebetWalletBal
			(
			    AgentCodeIn, CompNo, CageCodeIn, CurrCode, Ratio,
			    ActionType, StoreType, Amount,
			    AmountC, AmountS, AmountI, AmountCI, AmountMI,
			    RecordState
			)
			SELECT 
				newr.AgentCodeIn, newr.CompNo, newr.CageCodeIn, newr.CurrCode, newr.Ratio,
				newr.ActionType, newr.StoreType, 
				SUM(IIF(newr.SysStatus = 'C',ISNULL(newr.Amount,0),0) * IIF(newr.TranType = 'CR',-1,1) - IIF(orgr.SysStatus = 'C',ISNULL(orgr.Amount,0),0) * IIF(orgr.TranType = 'CR',-1,1)),
				SUM(IIF(newr.SysStatus = 'C',ISNULL(newr.AmountC,0),0) * IIF(newr.TranType = 'CR',-1,1) - IIF(orgr.SysStatus = 'C',ISNULL(orgr.AmountC,0),0) * IIF(orgr.TranType = 'CR',-1,1)), 
				SUM(IIF(newr.SysStatus = 'C',ISNULL(newr.AmountS,0),0) * IIF(newr.TranType = 'CR',-1,1) - IIF(orgr.SysStatus = 'C',ISNULL(orgr.AmountS,0),0) * IIF(orgr.TranType = 'CR',-1,1)), 
				SUM(IIF(newr.SysStatus = 'C',ISNULL(newr.AmountI,0),0) * IIF(newr.TranType = 'CR',-1,1) - IIF(orgr.SysStatus = 'C',ISNULL(orgr.AmountI,0),0) * IIF(orgr.TranType = 'CR',-1,1)), 
				SUM(IIF(newr.SysStatus = 'C',ISNULL(newr.AmountCI,0),0) * IIF(newr.TranType = 'CR',-1,1) - IIF(orgr.SysStatus = 'C',ISNULL(orgr.AmountCI,0),0) * IIF(orgr.TranType = 'CR',-1,1)), 
				SUM(IIF(newr.SysStatus = 'C',ISNULL(newr.AmountMI,0),0) * IIF(newr.TranType = 'CR',-1,1) - IIF(orgr.SysStatus = 'C',ISNULL(orgr.AmountMI,0),0) * IIF(orgr.TranType = 'CR',-1,1)), 
				'U' 
			FROM @vDataSet_SetTelebetWalletTranNew newr
			INNER JOIN @vDataSet_SetTelebetWalletTranOrg orgr ON orgr.RowID = newr.RowID
			WHERE newr.RecordState = 'U' AND
				  ISNULL(newr.CompNo,0) = ISNULL(orgr.CompNo,0) AND
				  ISNULL(newr.CageCodeIn,'') = ISNULL(orgr.CageCodeIn,'') AND
				  ISNULL(newr.AgentCodeIn,'') = ISNULL(orgr.AgentCodeIn,'') AND
				  ISNULL(newr.ActionType,'') = ISNULL(orgr.ActionType,'') AND
				  ISNULL(newr.StoreType,'') = ISNULL(orgr.StoreType,'') AND
				  ISNULL(newr.CurrCode,'') = ISNULL(orgr.CurrCode,'') AND
				  ISNULL(newr.Ratio,0) = ISNULL(orgr.Ratio,0) AND
				  (newr.SysStatus = 'C' OR orgr.SysStatus <> 'C')
			GROUP BY newr.AgentCodeIn, newr.CompNo, newr.CageCodeIn, newr.CurrCode, newr.Ratio, 
				newr.ActionType, newr.StoreType

			--group by 條件變的情況
			INSERT INTO @vDataSet_SetTelebetWalletBal
			(
			    AgentCodeIn, CompNo, CageCodeIn, CurrCode, Ratio,
			    ActionType, StoreType, Amount,
			    AmountC, AmountS, AmountI, AmountCI, AmountMI,
			    RecordState
			)
			SELECT 
				newr.AgentCodeIn, newr.CompNo, newr.CageCodeIn, newr.CurrCode, newr.Ratio,
				newr.ActionType, newr.StoreType, 
				SUM(ISNULL(newr.Amount,0) * IIF(newr.TranType = 'CR',-1,1)),
				SUM(ISNULL(newr.AmountC,0) * IIF(newr.TranType = 'CR',-1,1)), 
				SUM(ISNULL(newr.AmountS,0) * IIF(newr.TranType = 'CR',-1,1)), 
				SUM(ISNULL(newr.AmountI,0) * IIF(newr.TranType = 'CR',-1,1)), 
				SUM(ISNULL(newr.AmountCI,0) * IIF(newr.TranType = 'CR',-1,1)), 
				SUM(ISNULL(newr.AmountMI,0) * IIF(newr.TranType = 'CR',-1,1)), 
				'U' 
			FROM @vDataSet_SetTelebetWalletTranNew newr
			INNER JOIN @vDataSet_SetTelebetWalletTranOrg orgr ON orgr.RowID = newr.RowID
			WHERE newr.RecordState = 'U' AND
				  (ISNULL(newr.CompNo,0) <> ISNULL(orgr.CompNo,0) OR
				   ISNULL(newr.CageCodeIn,'') <> ISNULL(orgr.CageCodeIn,'') OR
				   ISNULL(newr.AgentCodeIn,'') <> ISNULL(orgr.AgentCodeIn,'') OR
				   ISNULL(newr.ActionType,'') <> ISNULL(orgr.ActionType,'') OR
				   ISNULL(newr.StoreType,'') <> ISNULL(orgr.StoreType,'') OR
				   ISNULL(newr.CurrCode,'') <> ISNULL(orgr.CurrCode,'') OR
				   ISNULL(newr.Ratio,0) <> ISNULL(orgr.Ratio,0)) AND
				   newr.SysStatus = 'C'
			GROUP BY newr.AgentCodeIn, newr.CompNo, newr.CageCodeIn, newr.CurrCode, newr.Ratio, 
				newr.ActionType, newr.StoreType

			INSERT INTO @vDataSet_SetTelebetWalletBal 
			(
			    AgentCodeIn, CompNo, CageCodeIn, CurrCode, Ratio,
			    ActionType, StoreType, Amount,
			    AmountC, AmountS, AmountI, AmountCI, AmountMI,
			    RecordState
			)
			SELECT 
				orgr.AgentCodeIn, orgr.CompNo, orgr.CageCodeIn, orgr.CurrCode, orgr.Ratio,
				orgr.ActionType, orgr.StoreType, SUM(ISNULL(orgr.Amount,0)) * (-1),
				SUM(ISNULL(orgr.AmountC,0) * IIF(orgr.TranType = 'CR',-1,1)) * (-1), 
				SUM(ISNULL(orgr.AmountS,0) * IIF(orgr.TranType = 'CR',-1,1)) * (-1), 
				SUM(ISNULL(orgr.AmountI,0) * IIF(orgr.TranType = 'CR',-1,1)) * (-1), 
				SUM(ISNULL(orgr.AmountCI,0) * IIF(orgr.TranType = 'CR',-1,1)) * (-1), 
				SUM(ISNULL(orgr.AmountMI,0) * IIF(orgr.TranType = 'CR',-1,1)) * (-1), 
				'U' 
			FROM @vDataSet_SetTelebetWalletTranNew newr
			INNER JOIN @vDataSet_SetTelebetWalletTranOrg orgr ON orgr.RowID = newr.RowID
			WHERE newr.RecordState = 'U' AND
				  (ISNULL(newr.CompNo,0) <> ISNULL(orgr.CompNo,0) OR
				   ISNULL(newr.CageCodeIn,'') <> ISNULL(orgr.CageCodeIn,'') OR
				   ISNULL(newr.AgentCodeIn,'') <> ISNULL(orgr.AgentCodeIn,'') OR
				   ISNULL(newr.ActionType,'') <> ISNULL(orgr.ActionType,'') OR
				   ISNULL(newr.StoreType,'') <> ISNULL(orgr.StoreType,'') OR
				   ISNULL(newr.CurrCode,'') <> ISNULL(orgr.CurrCode,'') OR
				   ISNULL(newr.Ratio,0) <> ISNULL(orgr.Ratio,0)) AND
				   orgr.SysStatus = 'C'
			GROUP BY 
				orgr.AgentCodeIn, orgr.CompNo, orgr.CageCodeIn, orgr.CurrCode, orgr.Ratio,
				orgr.ActionType, orgr.StoreType

			PRINT('U')
        END;

		IF EXISTS ( SELECT  1
                    FROM @vDataSet_SetTelebetWalletTranNew
					WHERE RecordState = 'D' )
        BEGIN
			INSERT INTO @vDataSet_SetTelebetWalletBal
			(
			    AgentCodeIn, CompNo, CageCodeIn, CurrCode, Ratio,
			    ActionType, StoreType, Amount,
			    AmountC, AmountS, AmountI, AmountCI, AmountMI,
			    RecordState
			)
			SELECT  
				orgr.AgentCodeIn, orgr.CompNo, orgr.CageCodeIn, orgr.CurrCode, orgr.Ratio,
				orgr.ActionType, orgr.StoreType, 
				SUM(ISNULL(orgr.Amount,0) * IIF(orgr.TranType = 'CR',-1,1)) * (-1), 
				SUM(ISNULL(orgr.AmountC,0) * IIF(orgr.TranType = 'CR',-1,1)) * (-1), 
				SUM(ISNULL(orgr.AmountS,0) * IIF(orgr.TranType = 'CR',-1,1)) * (-1),
				SUM(ISNULL(orgr.AmountI,0) * IIF(orgr.TranType = 'CR',-1,1)) * (-1), 
				SUM(ISNULL(orgr.AmountCI,0) * IIF(orgr.TranType = 'CR',-1,1)) * (-1), 
				SUM(ISNULL(orgr.AmountMI,0) * IIF(orgr.TranType = 'CR',-1,1)) * (-1), 
				'D' 
			FROM @vDataSet_SetTelebetWalletTranNew newr
			INNER JOIN @vDataSet_SetTelebetWalletTranOrg orgr ON orgr.RowID = newr.RowID
			WHERE newr.RecordState = 'D' AND orgr.SysStatus = 'C'
			GROUP BY orgr.AgentCodeIn, orgr.CompNo, orgr.CageCodeIn, orgr.CurrCode, orgr.Ratio,
				orgr.ActionType, orgr.StoreType
        END;

		--SUM
		INSERT INTO @vDataSet_SetTelebetWalletBal
			(
			    AgentCodeIn, CompNo, CageCodeIn, CurrCode, Ratio,
			    ActionType, StoreType, Amount,
			    AmountC, AmountS, AmountI, AmountCI, AmountMI,
			    RecordState
			)
		SELECT 
			AgentCodeIn, CompNo, CageCodeIn, CurrCode, Ratio,
			ActionType, StoreType, 
			SUM(ISNULL(Amount,0)), SUM(ISNULL(AmountC,0)), SUM(ISNULL(AmountS,0)), 
			SUM(ISNULL(AmountI,0)), SUM(ISNULL(AmountCI,0)), SUM(ISNULL(AmountMI,0)),
			'S'
		FROM @vDataSet_SetTelebetWalletBal
		GROUP BY AgentCodeIn, CompNo, CageCodeIn, CurrCode, Ratio,
			ActionType, StoreType
					
		--delete temp dtl data
		DELETE FROM @vDataSet_SetTelebetWalletBal WHERE RecordState <> 'S'


		--update data to telb.eTelebetAgentWalletBal  注意：需要先update 再 Insert，不然的話會重複update
		UPDATE orgb
		SET orgb.Amount = orgb.Amount + newb.Amount, orgb.AmountC = orgb.AmountC + newb.AmountC,
			orgb.AmountS = orgb.AmountS + newb.AmountS, orgb.AmountI = orgb.AmountI + newb.AmountI,
			orgb.AmountCI = orgb.AmountCI + newb.AmountCI, orgb.AmountMI = orgb.AmountMI + newb.AmountMI
		FROM @vDataSet_SetTelebetWalletBal newb
		LEFT JOIN dbo.TelebetWalletBal orgb ON orgb.CompNo = newb.CompNo AND 
											   orgb.CageCodeIn = newb.CageCodeIn AND
											   orgb.AgentCodeIn = newb.AgentCodeIn AND
											   orgb.ActionType = newb.ActionType AND
											   orgb.StoreType = newb.StoreType AND
											   orgb.CurrCode = newb.CurrCode AND
											   orgb.Ratio = newb.Ratio
		WHERE orgb.AgentCodeIn IS NOT NULL   

		INSERT INTO dbo.TelebetWalletBal
			(
				AgentCodeIn, CompNo, CageCodeIn, CurrCode, Ratio,
				ActionType, StoreType, Amount,
				AmountC, AmountS, AmountI, AmountCI, AmountMI
			)
		SELECT 
			newb.AgentCodeIn, newb.CompNo, newb.CageCodeIn, newb.CurrCode, newb.Ratio,
			newb.ActionType, newb.StoreType, newb.Amount,
			newb.AmountC, newb.AmountS, newb.AmountI, newb.AmountCI, newb.AmountMI
		FROM @vDataSet_SetTelebetWalletBal newb
		LEFT JOIN dbo.TelebetWalletBal orgb
			ON orgb.CompNo = newb.CompNo
				AND orgb.CageCodeIn = newb.CageCodeIn
				AND orgb.AgentCodeIn = newb.AgentCodeIn
				AND orgb.ActionType = newb.ActionType
				AND orgb.StoreType = newb.StoreType
				AND orgb.CurrCode = newb.CurrCode
				AND orgb.Ratio = newb.Ratio
			WHERE orgb.AgentCodeIn IS NULL

		;WITH cteInsertTelebetWalletBal AS(
			SELECT newb.AgentCodeIn, newb.CurrCode, newb.Ratio
			FROM @vDataSet_SetTelebetWalletBal newb
			GROUP BY newb.AgentCodeIn, newb.CurrCode, newb.Ratio
		),cteTelebetWalletBal AS(
			SELECT itwb.AgentCodeIn, itwb.CurrCode, itwb.Ratio, SUM(twb.Amount) AS Amount
			FROM cteInsertTelebetWalletBal itwb
			INNER JOIN dbo.TelebetWalletBal twb ON twb.AgentCodeIn = itwb.AgentCodeIn AND twb.CurrCode = itwb.CurrCode AND twb.Ratio = itwb.Ratio
			GROUP BY itwb.AgentCodeIn, itwb.CurrCode, itwb.Ratio
		)
		INSERT INTO @vDataSet_CheckAmount
		(
		    AgentCodeIn,
		    CurrCode,
		    Ratio,
		    Amount
		)
		SELECT twb.AgentCodeIn,
			   twb.CurrCode,
			   twb.Ratio,
			   twb.Amount
		FROM cteTelebetWalletBal twb
		WHERE twb.Amount < 0  --錢包金額為負數，不給過

		IF EXISTS(SELECT 1 FROM @vDataSet_CheckAmount)
		BEGIN
			SET @pErrCode = 7002
			SET @pErrMsg = 'ERR_CREDIT_NOT_ENOUGH'
			RAISERROR (@pErrMsg, 16, 1);
		END
		
		
		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
			IF @pTestMode = 1
				ROLLBACK;
			ELSE
				COMMIT;
		END
		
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
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
				THROW
    END CATCH

		   

END



GO
