SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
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

		DECLARE @sYear VARCHAR(4)
		DECLARE @sMonth NVARCHAR(2)

		SELECT @sYear = LEFT(@pYearMth, 4)
		SELECT @sMonth = RIGHT(@pYearMth, 2)

		DECLARE @sUseArch VARCHAR(1)
		SELECT @sUseArch = dbo.fnGetUseArch(@pYearMth + '01')

        IF ( @pIncludeDownLine != 'Y' ) BEGIN
		;WITH cteAllRollTranDtl AS
		(
			Select RowID, wTranNo, wRolling, wFxRateChip, wFxRate , wYear, wMonth FROM arch.vwRollTranDtl WITH (nolock) WHERE @sUseArch = 'Y'
			UNION ALL
			Select RowID, wTranNo, wRolling, wFxRateChip, wFxRate , wYear, wMonth FROM dbo.eRollTranDtl WITH (nolock)
		),
		cteAllRollTran AS
		(
			Select RowID, wAgentCodeIn, wTranNo, wCompNo, wCurrCode from arch.vwRollTran WITH (nolock) WHERE @sUseArch = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wTranNo, wCompNo, wCurrCode from dbo.eRollTran WITH (nolock)
		),
		cteRolling AS ( 
			SELECT  ml.wTitle ,
					er.wCurrCode ,
					SUM(erd.wRolling) AS wRolling ,
                    SUM(erd.wRolling * wFxRateChip * erd.wFxRate) AS wRollingHKD
			FROM cteAllRollTranDtl erd WITH (nolock)
				INNER JOIN cteAllRollTran er WITH (nolock) ON erd.wTranNo = er.wTranNo
                INNER JOIN dbo.mCompany mc ON er.wCompNo = mc.wCompNo
                INNER JOIN dbo.mLookUp ml ON mc.wLocation = ml.wCode AND ml.wType = 'COUNTRY'
			WHERE    er.wAgentCodeIn = @pAgentCodeIn
					AND wYear = @sYear
					AND wMonth = @sMonth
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

		;WITH cteAllRollTranDtl AS
		(
			Select RowID, wTranNo, wRolling, wFxRateChip, wFxRate , wYear, wMonth FROM arch.vwRollTranDtl WITH (nolock) WHERE @sUseArch = 'Y'
			UNION ALL
			Select RowID, wTranNo, wRolling, wFxRateChip, wFxRate , wYear, wMonth FROM dbo.eRollTranDtl WITH (nolock)
		),
		cteAllRollTran AS
		(
			Select RowID, wAgentCodeIn, wTranNo, wCompNo, wCurrCode from arch.vwRollTran WITH (nolock) WHERE @sUseArch = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wTranNo, wCompNo, wCurrCode from dbo.eRollTran WITH (nolock)
		),
		cteRolling AS ( 
		SELECT   ml.wTitle ,
                 er.wCurrCode ,
                 SUM(erd.wRolling) AS wRolling ,
                 SUM(erd.wRolling * wFxRateChip * erd.wFxRate) AS wRollingHKD
		FROM cteAllRollTranDtl erd WITH (nolock)
			INNER JOIN cteAllRollTran er WITH (nolock) ON erd.wTranNo = er.wTranNo
            INNER JOIN dbo.mCompany mc ON er.wCompNo = mc.wCompNo
            INNER JOIN dbo.mLookUp ml ON mc.wLocation = ml.wCode
            AND ml.wType = 'COUNTRY'
            INNER JOIN dbo.mAgentLevel mal ON mal.wAgentCodeIn = er.wAgentCodeIn
		WHERE    mal.wLvlAgentCodeIn = @pAgentCodeIn
				AND wYear = @sYear
				AND wMonth = @sMonth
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


GO
