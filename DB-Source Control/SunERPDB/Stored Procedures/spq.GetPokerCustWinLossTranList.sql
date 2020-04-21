SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPokerCustWinLossTranList]
    (
	  /*
		版面:查數易-->Poker最近輸贏數	
	  */
      @pAgentCodeIn VARCHAR(14) ,
      @pLineGrp AS VARCHAR(2) ,
      @pStartDate AS DATETIME ,
      @pEndDate AS DATETIME ,    
      @pSort AS VARCHAR(200) ,
      @pPageSize INT = 20 ,
      @pPageNum INT = 1 ,
      @pMsg AS NVARCHAR(100) OUTPUT
	)
AS


    BEGIN TRY
        SET NOCOUNT ON;
		--for dbml
		/*
		
		
	DECLARE @rtn TABLE(
			PokerAgentRollRID BIGINT,
			CompNo INT,
			CompanyName NVARCHAR(30),
			CageName NVARCHAR(30), 
			CageCodeIn VARCHAR(14),
			CapitalRemark NVARCHAR(1000),
			LeaveRemark NVARCHAR(200),
			SysRemark NVARCHAR(200),
			StartDT DATETIME2(7),
			EndDT DATETIME2(7),
			CapitalAmt NUMERIC(18,4),
			CurrCode VARCHAR(3),
			WinLossAmt  NUMERIC(18,4),
			wCnt	int
		)

		SELECT * FROM @rtn sr;
		RETURN;
		*/
		
	DECLARE	@sList TABLE
    (
      PokerAgentRollRID BIGINT ,
	  PokerTranAgentRollRID BIGINT,
      CapitalRemark	NVARCHAR(1000)	NULL,
	  LeaveRemark	NVARCHAR(200)	NULL,
	  Amt    NUMERIC(18,4) ,
	  WinLoss   NUMERIC(18,4) 
    )

	;WITH cteCapitalAmt AS (
		SELECT par.RowID AS PokerAgentRollRID,
			   parc.PokerTranAgentRollRID,
			   CAST(FORMAT(parc.Amt/10000 , '0.####') AS VARCHAR(10)) + lui.Title AS AmtDisplay,
			   parc.Amt
		 FROM dbo.PokerAgentRoll par
		 INNER JOIN dbo.PokerAgentRollCapital parc ON PARC.PokerAgentRollRID=par.RowID
		 LEFT JOIN dbo.LookUpItem lui	ON lui.RecCode = parc.AmtType	AND lui.RecType = 'POKER_CAPITAL_TYPE'
		 WHERE parc.RecType='CAPITAL' AND parc.RecStatus='A' AND par.AgentCodeIn=@pAgentCodeIn
	 ),
	  cteCapitalRemark AS(	
		SELECT 
		 DISTINCT	scdl.PokerAgentRollRID,	
					scdl.PokerTranAgentRollRID,
			STUFF(
				(SELECT 	scdl2.AmtDisplay + N' + '
					FROM cteCapitalAmt scdl2
					WHERE 				
						 scdl.PokerAgentRollRID = scdl2.PokerAgentRollRID AND scdl.PokerTranAgentRollRID=scdl2.PokerTranAgentRollRID
				
					FOR XML PATH (''))
					, 1, 0, '')  AS AmtDisplay,
				SUM(scdl.Amt)  AS Amt
		FROM cteCapitalAmt scdl	
		GROUP BY scdl.PokerAgentRollRID,	
					scdl.PokerTranAgentRollRID
		),cteLeaveRemark AS(
			SELECT par.RowID AS PokerAgentRollRID,
					parc.PokerTranAgentRollRID,
				  (	ISNULL(lui2.Title, '') +  CAST(FORMAT(parc.Amt/10000, '0.####') AS VARCHAR(10)) + lui.Title) AS AmtDisplay,
				  parc.Amt AS LeaveAmt
			 FROM dbo.PokerAgentRoll par
			 INNER JOIN dbo.PokerAgentRollCapital parc ON parc.PokerAgentRollRID=par.RowID
			 LEFT JOIN dbo.LookUpItem lui	ON  lui.RecCode = parc.AmtType AND lui.RecType = 'POKER_LEAVE_TYPE'
			 LEFT JOIN dbo.LookUpItem lui2	ON  lui2.RecCode = parc.LeaveAction AND lui2.RecType = 'POKER_LEAVE_ACTION'
			 WHERE parc.RecType='LEAVE' AND parc.RecStatus='A'  AND par.AgentCodeIn=@pAgentCodeIn
		),
		cteLeaveRemarkSummary AS (
		SELECT 
		 	scdl.PokerAgentRollRID,	
			scdl.PokerTranAgentRollRID,	
			STUFF(
				(SELECT 
					scdl2.AmtDisplay + N' + '
					FROM cteLeaveRemark scdl2
					WHERE 				
						 scdl.PokerAgentRollRID = scdl2.PokerAgentRollRID AND scdl.PokerTranAgentRollRID=scdl2.PokerTranAgentRollRID
					FOR XML PATH (''))
					, 1, 0, '')  AS AmtDisplay,
			SUM(scdl.LeaveAmt)  AS LeaveAmt					
			FROM cteLeaveRemark scdl	
			GROUP BY 	scdl.PokerAgentRollRID,	
				    scdl.PokerTranAgentRollRID
		--INNER JOIN @sPitTranRID pitid ON pitid.RowID=scdl.PitTranRID
		)
		INSERT INTO @sList
		(	PokerAgentRollRID,
			PokerTranAgentRollRID,
			CapitalRemark,
			LeaveRemark,
			Amt,
			WinLoss
		)
		SELECT
		CASE WHEN cteCR.PokerAgentRollRID IS NOT NULL THEN cteCR.PokerAgentRollRID ELSE cteLR.PokerAgentRollRID END,
		CASE WHEN cteCR.PokerTranAgentRollRID IS NOT NULL THEN cteCR.PokerTranAgentRollRID ELSE cteLR.PokerTranAgentRollRID END,
		LEFT(cteCR.AmtDisplay, LEN(cteCR.AmtDisplay)-1) AS wCapitalRemark,
		LEFT(cteLR.AmtDisplay, LEN(cteLR.AmtDisplay)-1) AS wLeaveRemark,
		cteCR.Amt,
		ISNULL(cteLR.LeaveAmt,0)-	ISNULL(cteCR.Amt,0) AS WinLoss	
		FROM cteCapitalRemark cteCR
		FULL JOIN cteLeaveRemarkSummary  cteLR ON  cteCR.PokerAgentRollRID=cteLR.PokerAgentRollRID AND cteCR.PokerTranAgentRollRID=cteLR.PokerTranAgentRollRID
		


		;WITH ctePokerTranAgentRoll AS (
		 SELECT ROW_NUMBER() OVER (PARTITION BY PokerAgentRollRID ORDER BY StartDT ) AS RowNum,
						RowID,
						PokerTranRID,
						PokerAgentRollRID,
						AgentCodeIn,
						ptar.SeatID,
						ptar.SeatType,
						ptar.StartDT,
						ptar.EndDT,
					    RecStatus		 
		  FROM  dbo.PokerTranAgentRoll ptar
		),ctePokerTranAgentRollV2 AS (
			 SELECT ROW_NUMBER() OVER (PARTITION BY ptar.PokerAgentRollRID ORDER BY ptar.StartDT DESC) AS RowNum,
							ptar.RowID,
							ptar.PokerTranRID,
							ptar.PokerAgentRollRID,
							ptar.AgentCodeIn,
							ptar.SeatID,
							ptar.SeatType,
							cteptar.StartDT,
							ptar.EndDT,
							ptar. RecStatus		 
			  FROM  dbo.PokerTranAgentRoll ptar
			  LEFT JOIN ctePokerTranAgentRoll cteptar ON cteptar.PokerAgentRollRID = ptar.PokerAgentRollRID AND cteptar.RowNum=1 	
		),
		cteData AS(
		SELECT par.RowID AS PokerAgentRollRID,	
			   ptar.RowID AS PokerTranAgentRollRID,		  	
			   mcomp.wCompNo AS CompNo,
			   mcomp.wCName AS CompanyName,
			   mc.wCName CageName,
			   mc.wCageCodeIn AS CageCodeIn,
			   sl.CapitalRemark,
			   sl.LeaveRemark,			
			   par.SysRemark,
			   ptar.StartDT,
			   ptar.EndDT,
			   sl.Amt AS CapitalAmt,
			--   par.CapitalAmt,
			   par.CurrCode,
			CASE WHEN ptar.RecStatus='T'THEN sl.WinLoss ELSE 0 END AS WinLossAmt
			   --par.WinLossAmt
		FROM dbo.PokerAgentRoll par
		INNER JOIN dbo.PokerTranAgentRoll ptar ON ptar.PokerAgentRollRID=par.RowID AND ptar.RecStatus<>'S'
	--	INNER  JOIN ctePokerTranAgentRollV2 cteptar ON ptar.RowID=cteptar.PokerAgentRollRID AND cteptar.RowNum=1 
		LEFT JOIN @sList sl ON sl.PokerAgentRollRID=par.RowID AND ptar.RowID=sl.PokerTranAgentRollRID
		INNER JOIN RollsMary.dbo.mCage mc ON mc.RowID=par.CageCodeIn
		INNER JOIN RollsMary.dbo.mCompany mcomp ON mcomp.wCompNo=par.CompNo
		WHERE par.AgentCodeIn=@pAgentCodeIn
		),
		 cteCnt AS ( SELECT   COUNT(cd.PokerAgentRollRID) AS wCnt
                       FROM     cteData cd
        )	
			SELECT cd.PokerAgentRollRID,
                   cd.CompNo,
                   cd.CompanyName,
                   cd.CageName,
                   cd.CageCodeIn,
                   cd.CapitalRemark,
                   cd.LeaveRemark,
                   cd.SysRemark,
                   cd.StartDT,
                   cd.EndDT,
                   cd.CapitalAmt,
                   cd.CurrCode,
                   cd.WinLossAmt,
                   cc.wCnt 
			 FROM    cteData cd ,
                     cteCnt cc	
			WHERE cd.StartDT>@pStartDate OR @pStartDate IS NULL
		  ORDER BY  CASE WHEN CHARINDEX('|StartDT_DESC|', @pSort) = 1
                          THEN cd.StartDT
                     END DESC ,
                    CASE WHEN CHARINDEX('|StartDT|', @pSort) = 1
                         THEN cd.StartDT
                    END ,
					CASE WHEN CHARINDEX('|CapitalAmt_DESC|', @pSort) = 1
                          THEN cd.CapitalAmt
                     END DESC ,
                    CASE WHEN CHARINDEX('|CapitalAmt|', @pSort) = 1
                         THEN cd.CapitalAmt
                    END ,
					 CASE WHEN CHARINDEX('|CompanyName_DESC|', @pSort) = 1
                         THEN cd.CompanyName
                    END DESC ,
                    CASE WHEN CHARINDEX('|CompanyName|', @pSort) = 1
                         THEN cd.CompanyName
                    END ,
                   	CASE WHEN CHARINDEX('|EndDT_DESC|', @pSort) = 1
                         THEN cd.EndDT
                    END DESC ,
                    CASE WHEN CHARINDEX('|EndDT|', @pSort) = 1
                         THEN cd.EndDT
                    END ,		
					CASE WHEN CHARINDEX('|WinLossAmt_DESC|', @pSort) = 1
                         THEN cd.WinLossAmt
                    END DESC ,
                    CASE WHEN CHARINDEX('|WinLossAmt|', @pSort) = 1
                         THEN cd.WinLossAmt
                    END ,		
					CASE WHEN CHARINDEX('|CurrCode_DESC|', @pSort) = 1
                         THEN cd.CurrCode
                    END DESC ,
                    CASE WHEN CHARINDEX('|CurrCode|', @pSort) = 1 
						THEN cd.CurrCode
					END ,
					 CASE WHEN CHARINDEX('|StartDT_DESC|', @pSort) > 1
                          THEN cd.StartDT
                     END DESC ,
                    CASE WHEN CHARINDEX('|StartDT|', @pSort) > 1
                         THEN cd.StartDT
                    END ,
					 CASE WHEN CHARINDEX('|CompanyName_DESC|', @pSort) > 1
                         THEN cd.CompanyName
                    END DESC ,
                    CASE WHEN CHARINDEX('|CompanyName|', @pSort) > 1
                         THEN cd.CompanyName
                    END ,		
					CASE WHEN CHARINDEX('|EndDT_DESC|', @pSort) > 1
                         THEN cd.EndDT
                    END DESC ,
                    CASE WHEN CHARINDEX('|EndDT|', @pSort) > 1
                         THEN cd.EndDT
                    END ,
					CASE WHEN CHARINDEX('|WinLossAmt_DESC|', @pSort) > 1
                         THEN cd.WinLossAmt
                    END DESC ,
                    CASE WHEN CHARINDEX('|WinLossAmt|', @pSort) > 1
                         THEN cd.WinLossAmt
                    END ,
					  CASE WHEN CHARINDEX('|CurrCode_DESC|', @pSort) > 1
                         THEN cd.CurrCode
                    END DESC ,
					  CASE WHEN CHARINDEX('|CurrCode|', @pSort) > 1 
						THEN cd.CurrCode
					END ,	
					CASE WHEN CHARINDEX('|CapitalAmt_DESC|', @pSort) > 1
                          THEN cd.CapitalAmt
                     END DESC ,
                    CASE WHEN CHARINDEX('|CapitalAmt|', @pSort) > 1
                         THEN cd.CapitalAmt
                    END 	
						
			--cd.wStartTime DESC
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS					
	FETCH NEXT @pPageSize ROWS ONLY
        OPTION  ( RECOMPILE )

		


        SET @pMsg = ''

	IF OBJECT_ID('tempdb..#sCustWinLossTran')  IS NOT NULL
		DROP TABLE  #sCustWinLossTran

	IF OBJECT_ID('tempdb..#sTempPitTran')  IS NOT NULL
		DROP TABLE  #sTempPitTran

    END TRY

    BEGIN CATCH
        SET @pMsg = 'SYSTEM_ERROR';

	-- Raise an error with the details of the exception
        DECLARE @ErrMsg AS NVARCHAR(4000) ,
            @ErrSeverity AS INT ,
            @dRtnCode AS INT;

        SELECT  @ErrMsg = ERROR_MESSAGE() ,
                @ErrSeverity = ERROR_SEVERITY();

        EXEC [spa].[WriteErrorLog]
		--(
            @pMainCompNo = NULL, @pCompNo = NULL,
            @pLogCode = '[spq].[GetPokerCustWinLossTranList]' -- Name of stored procedure or predined event code
            , @pLogInfo = @ErrMsg -- User define log message
            , @pRtnCode = @dRtnCode OUTPUT, @pErrMsg = @ErrMsg OUTPUT;

	--)
        RAISERROR (
			@ErrMsg,
			@ErrSeverity,
			1
			);
    END CATCH




































GO
