CREATE PROCEDURE [spq].[GetCreditControlAgentRolling]
    (
      --EXEC spq.GetCreditControlAgentRolling '1000010180','201410','Y'
      @pAgentCodeIn VARCHAR(14) ,
      @pYearMth VARCHAR(6) ,
      @pIncludeDownLine CHAR(1)
    )
AS
    BEGIN
        SET NOCOUNT ON;

        IF ( @pIncludeDownLine != 'Y' ) BEGIN
		;WITH    cteRolling AS ( 
			SELECT  ml.wTitle ,
					er.wCurrCode ,
					SUM(erd.wRolling) AS wRolling ,
                    SUM(erd.wRolling * wFxRateChip * erd.wFxRate) AS wRollingHKD
			FROM     dbo.eRollTranDtl erd
				INNER JOIN dbo.eRollTran er ON erd.wTranNo = er.wTranNo
                INNER JOIN dbo.mCompany mc ON er.wCompNo = mc.wCompNo
                INNER JOIN dbo.mLookUp ml ON mc.wLocation = ml.wCode AND ml.wType = 'COUNTRY'
			WHERE    er.wAgentCodeIn = @pAgentCodeIn
					AND wYear + wMonth = @pYearMth
			GROUP BY ml.wTitle ,er.wCurrCode
			)
            SELECT  0 AS wOrder ,
					wTitle ,
					wCurrCode ,
                    wRolling
			FROM    cteRolling
            UNION ALL
            SELECT  
					1 AS wOrder ,
					N'轉碼總數' ,
					'HKD' ,
                    SUM(wRollingHKD) AS wRolling
			FROM    cteRolling
			ORDER BY wOrder,wTitle,wCurrCode
		END
        ELSE BEGIN 
		;WITH    cteRolling AS ( 
		SELECT   ml.wTitle ,
                 er.wCurrCode ,
                 SUM(erd.wRolling) AS wRolling ,
                 SUM(erd.wRolling * wFxRateChip * erd.wFxRate) AS wRollingHKD
		FROM     dbo.eRollTranDtl erd
			INNER JOIN dbo.eRollTran er ON erd.wTranNo = er.wTranNo
            INNER JOIN dbo.mCompany mc ON er.wCompNo = mc.wCompNo
            INNER JOIN dbo.mLookUp ml ON mc.wLocation = ml.wCode
            AND ml.wType = 'COUNTRY'
            INNER JOIN dbo.mAgentLevel mal ON mal.wAgentCodeIn = er.wAgentCodeIn
		WHERE    mal.wLvlAgentCodeIn = @pAgentCodeIn
				AND wYear + wMonth = @pYearMth
                AND ( wEffectYearMth <= @pYearMth
                AND ( wExpireYearMth = '' OR wExpireYearMth >= @pYearMth))
			GROUP BY ml.wTitle ,er.wCurrCode
			
		)
		SELECT  0 AS wOrder ,
				wTitle ,
				wCurrCode ,
                wRolling
		FROM    cteRolling

        UNION ALL
        SELECT  1 AS wOrder ,
				N'轉碼總數' ,
				'HKD' ,
                SUM(wRollingHKD) AS wRolling
		FROM    cteRolling
		 ORDER BY wOrder,wTitle,wCurrCode
		END 


    END