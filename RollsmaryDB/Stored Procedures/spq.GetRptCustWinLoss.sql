SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*
	上下數報表
*/
CREATE PROCEDURE [spq].[GetRptCustWinLoss]
    (
      -- exec spqGetWinLoss 'macau','mac01', 16, '', '09/01/2012', '09/10/2012', 0, 'V', 'N'
	-- exec spqGetWinLoss 16, '', '09/01/2012', '09/10/2012', 0, '', 'N'
	-- exec spq.GetRptCustWinLoss 'macau','mac01', 16, '', '09/01/2012', '09/10/2012', 0, '', 'Y'
	--ZU
	-- exec spq.GetRptCustWinLoss 'macau','mac01', 21, '', '04/01/2014', '04/29/2014', 0, 'ZU', 'N'
      @pLocation VARCHAR(15),
      @pLocationGrp VARCHAR(15),
      @pCompNo INT,
	  @pCageCodeIn VARCHAR(14),
      @pAgentCode NVARCHAR(20),
      @pFDate DATE,
      @pTDate DATE,
      @pAmt NUMERIC(18, 4),
      @pLineGrp NVARCHAR(10),
      @pIncludeOthLineGrp VARCHAR(1)
    )
AS
    BEGIN
        DECLARE @sLineGrpLst TABLE ( wLineGrp NVARCHAR(10) );
    --------------------------------------------------------------------------------------
        DECLARE @sYearMth VARCHAR(6),
            @sCompNo INT, @sCageCodeIn VARCHAR(14);

        SET @sCompNo = ( CASE WHEN @pCompNo = 0 THEN 10
                              ELSE @pCompNo
                         END );

		SET @sCageCodeIn = ( CASE WHEN @pCageCodeIn = '' THEN '1000000001'
							ELSE @pCageCodeIn
							END );

        SELECT  @sYearMth = wYear + wMonth
        FROM    mSettlePeriod
        WHERE   wCompNo = @sCompNo
				AND wCageCodeIn = @sCageCodeIn
                AND @pTDate BETWEEN wStartDate AND wEndDate;	
	--------------------------------------------------------------------------------------
	--dbml
	/*
	DECLARE @sRtnList TABLE (
			RowID			bigint,
            rCompNo			int,
            rCompName		nvarchar(60),
			rCageCodeIn		varchar(14),
            rCageCName		nvarchar(60),
            rDate			datetime2(7),
            rCustName		nvarchar(60),
            rCapitalRemark	nvarchar(400),
            rLeaveRemark	nvarchar(400),
            rLikeRemark		nvarchar(400),
            rStartTime		datetime2(7),
            rEndTime		datetime2(7),
            rAgentCode		nvarchar(40),
            rAgentCode_Display nvarchar(60),
            rAgentCodeIn	varchar(14),
            rAgentCode_Old	nvarchar(40),
            rName			nvarchar(60),
            rWinLoss		numeric(18, 4),
            rWinLossHKD		numeric(18, 4), 
            rStatus			varchar(1),
            rCustRemark		nvarchar(400),
            wCurrCode		varchar(3),
			wAgentType		nvarchar(100)		
		);

	SELECT * FROM @sRtnList
	RETURN
	*/
	-------------------------------------------------------------------------------------------------
	--
    -- Get Line Group Info
        DECLARE @sInclude SMALLINT;
	---
        IF ( @pLineGrp = ''
             AND @pIncludeOthLineGrp = 'N'
           )
            BEGIN
                SET @sInclude = 0;
                INSERT  INTO @sLineGrpLst
                        SELECT  wLineGrp
                        FROM    dbo.fnSettleExcludeLineGrp('', @sYearMth, '')
                        WHERE   wLineGrp != '';
            END;
        ELSE
            IF ( @pLineGrp = ''
                 AND @pIncludeOthLineGrp = 'Y'
               )
                BEGIN
                    SET @sInclude = 0;
                END;
            ELSE
                BEGIN
                    SET @sInclude = 1;
                    INSERT  INTO @sLineGrpLst
                            SELECT  @pLineGrp;
                END;
	--SELECT * from @sLineGrpLst; return;

	--CREATE TABLE #sAgentTypeRatioLst
	--(
	--	wAgentCodeIn varchar(14),
	--	wAgentCount int,
	--	wGamblersCount int,
	--	wAgentCapital numeric(22,4),
	--	wGamblersCapital numeric(22,4),
	--	wAgentType varchar(15)
	--)

	-- Get Agent/Gambler Ratio
	--INSERT INTO #sAgentTypeRatioLst (wAgentCodeIn, wAgentCount, wGamblersCount, wAgentCapital, wGamblersCapital, wAgentType)
	--	EXEC [spq].[GetAgentTypeRatioV2] '','','',0
	
	--------------------------------------------------------------------------------------
        SET @pAmt = @pAmt * 10000;

		DECLARE @sUseArch VARCHAR(1)
		SELECT @sUseArch = dbo.fnGetUseArch(@pFDate)

		;With cteAllRollTran AS
		(
			Select RowID, wAgentCodeIn, wTranNo, wCompNo, wCageCodeIn, wShowType from arch.vwRollTran WITH (nolock) WHERE @sUseArch = 'Y'
			UNION ALL
			Select RowID, wAgentCodeIn, wTranNo, wCompNo, wCageCodeIn, wShowType from dbo.eRollTran WITH (nolock)
		), cteAllCustWinLossTran AS (
			SELECT RowID, wDate, wCapitalRemark, wLeaveRemark, wLikeRemark, wEndTime, wStartTime, wWinLoss, wFxRate,
			wStatus, wCustRemark, wCurrCode, wPlayType, wRollTranNo, wCompNo, wCageCodeIn, wTableCodeIn, wCustomerRid,
			wAgentType
			FROM dbo.eCustWinLossTran AS ecwlt WITH (nolock)
			UNION ALL
			SELECT RowID, wDate, wCapitalRemark, wLeaveRemark, wLikeRemark, wEndTime, wStartTime, wWinLoss, wFxRate,
			wStatus, wCustRemark, wCurrCode, wPlayType, wRollTranNo, wCompNo, wCageCodeIn, wTableCodeIn, wCustomerRid,
			wAgentType 
			FROM arch.vwCustWinLossTran AS vcwlt WITH (nolock) WHERE @sUseArch = 'Y'
		)
        SELECT  a.RowID,
                r.wCompNo AS rCompNo,
                c.wCName AS rCompName,
				r.wCageCodeIn AS rCageCodeIn,
				c.wCName AS rCageCName,
                a.wDate AS rDate,
                ISNULL(mc.wCustCName, '') AS rCustName,
                wCapitalRemark AS rCapitalRemark,
                wLeaveRemark AS rLeaveRemark,
                a.wLikeRemark AS rLikeRemark,
                wStartTime AS rStartTime,
                ISNULL(wEndTime, GETDATE()) AS rEndTime,
                wAgentCode AS rAgentCode,
                wAgentCode_Display AS rAgentCode_Display,
                r.wAgentCodeIn AS rAgentCodeIn,
                ag.wAgentCode_Old AS rAgentCode_Old,
                ag.wCName AS rName,
                a.wWinLoss / 10000 AS rWinLoss,
                CAST(( a.wWinLoss * a.wFxRate ) / 10000 AS NUMERIC(24, 10)) AS rWinLossHKD,
                CAST(a.wStatus AS VARCHAR(1)) AS rStatus,
                a.wCustRemark AS rCustRemark,
                a.wCurrCode,
				mlu.wTitle as wAgentType,
				a.wPlayType 
        FROM    cteAllCustWinLossTran a
                INNER JOIN cteAllRollTran r WITH (nolock) ON a.wRollTranNo = r.wTranNo
                INNER JOIN mAgent ag ON r.wAgentCodeIn = ag.wAgentCodeIn
                INNER JOIN mCompany c ON a.wCompNo = c.wCompNo
				INNER JOIN mCage cg ON a.wCageCodeIn = cg.wCageCodeIn
                LEFT JOIN mTable t ON a.wTableCodeIn = t.wTableCodeIn
                LEFT JOIN @sLineGrpLst g ON g.wLineGrp IN ( ag.wLineGrp,
                                                            ag.wViewGrp )
                LEFT JOIN mCustomer mc ON a.wCustomerRid = mc.RowID
				--LEFT JOIN #sAgentTypeRatioLst tat on tat.wAgentCodeIn =r.wAgentCodeIn
				LEFT JOIN dbo.mLookUp mlu ON mlu.wType = 'AGENTTYPE' AND mlu.wCode = ag.wAgentType
			--left join mCage ca on ca.wCageCodeIn = r.wCageCodeIn 
        WHERE   ( @pCompNo = 0
                  OR a.wCompNo = @pCompNo
                )
				AND( @pCageCodeIn = ''
                  OR a.wCageCodeIn = @pCageCodeIn
                )
                AND ABS(a.wWinLoss) >= @pAmt
                AND ( @pAgentCode = ''
                      OR ag.wAgentCode = @pAgentCode
                      OR ag.wAgentCode_Old = @pAgentCode
                    )
                AND a.wDate BETWEEN @pFDate AND @pTDate --or (a.wEndTime is not null and a.wEndTime between @pFDate AND @pTDate) )
                AND ( ( @sInclude = 0
                        AND g.wLineGrp IS NULL
                      )
                      OR ( @sInclude = 1
                           AND g.wLineGrp IS NOT NULL
                         )
                    )
                AND ( @pLocation = ''
                      OR c.wLocation = @pLocation
                    )
                AND ( @pLocationGrp = ''
                      OR c.wLocationGrp = @pLocationGrp
                    )
                AND ISNULL(r.wShowType, '') IN ( '', 'BX', 'E' )
        ORDER BY ag.wAgentCode,
                a.wStartTime; 
		
		--IF OBJECT_ID('tempdb..#sAgentTypeRatioLst') IS NOT NULL
		--DROP TABLE #sAgentTypeRatioLst
    END;

GO
