SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentCardInfo_MDD]
    (
      /*
		exec [spq].[GetAgentCardInfo_MDD] '1000010180', '<DataSet />','1','100'
	*/@pAgentCodeIn AS VARCHAR(14) ,
      @pConditionXML	AS XML,
      @pPageNum AS INT ,
      @pPageSize AS INT
	)
AS
    BEGIN
        SET NOCOUNT ON
		/*
			Declare @result table(
				RowID bigInt,
				wAgentCodeIn varchar(14) ,
				wMainCardCodeIn varchar(14),
				wCardCodeIn varchar(14),
				wCardNo varchar(30),
				wFullCName Nvarchar(30),
				wCName_First Nvarchar(30),
				wCName_Last Nvarchar(30), 
				wFullEName varchar(30),
				wEName_First varchar(30),
				wEName_Last varchar(30),
				wBirthDay Datetime2,
				wIdNo varchar(30),
				wTelCountryCode varchar(30),
				wTelNo varchar(30),
				wCreditAmt decimal(18,4),
				wShowIOU char(1),
				wShowDeposit char(1),
				wShowDepositCard char(1),
				wShowRoll char(1),
				wShowExp char(1),
				wShowComm char(1),
				wShowDrink char(1),
				wType char(1),
				wStatus char(1),
				wExpireDate datetime2,
				wUpdBy bigint,
				wUpdDt datetime2,
				wRemark Nvarchar(500),
				wMainCard int,
				wUpdCName Nvarchar(30),
				wUpdEName varchar(30),
				wCardExpAmt decimal(18,4),
				wCardExpAmt_Int decimal(18,4),
				wCardExpAmt_Ext decimal(18,4),
				wTempCreditAmt decimal(18,4),
				wCardGroup varchar(10),
				wRecordCount int
			
			)
			select * from @result
			return;
		--*/
		/***********************************Search Condition***********************************/
		SELECT * INTO #sCon FROM dbo.fnGetSearchCondition(@pConditionXML) AS fgsc;
			--SELECT * FROM #sCon;
			DECLARE @sTypeLst AS TABLE
			(
				wType VARCHAR(10)
			)

		   DECLARE
			  @cCardNo				VARCHAR(50),
			  @cFullCName			VARCHAR(40),
			  @cTel					VARCHAR(20),
			  @cIdNo				VARCHAR(20),
			  @cCardExpAmt_Int		DECIMAL,
			  @cCardExpAmt_Ext		DECIMAL,
			  @cCreditAmt			DECIMAL,
			  @cTempCreditAmt		DECIMAL,
			  @cRemark				NVARCHAR(100),
			  @cType				VARCHAR(15),
			  @cCardGroup			VARCHAR(400),
			  @cYearMonth			VARCHAR(6)

		   DECLARE
			  @cCardNoCon						VARCHAR(20),
			  @cFullCNameCon					VARCHAR(20),
			  @cTelCon							VARCHAR(20),
			  @cIdNoCon							VARCHAR(20),
			  @cCardExpAmt_IntCon				VARCHAR(20),
			  @cCardExpAmt_ExtCon				VARCHAR(20),
			  @cCreditAmtCon					VARCHAR(20),
			  @cTempCreditAmtCon				VARCHAR(20),
			  @cRemarkCon						VARCHAR(20),
			  @cTypeCon							VARCHAR(20),
			  @cCardGroupCon					VARCHAR(20),
			  @cYearMonthCon					VARCHAR(20)

		SELECT @cCardNo = CAST(sc.wValue AS VARCHAR(50)), @cCardNoCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wCardNo';
		SELECT @cFullCName = CAST(sc.wValue AS VARCHAR(40)), @cFullCNameCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wFullCName';
		SELECT @cTel = CAST(sc.wValue AS VARCHAR(20)), @cTelCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wTelNo';
		SELECT @cIdNo = CAST(sc.wValue AS VARCHAR(20)), @cIdNoCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wIdNo';
		SELECT @cCardExpAmt_Int = CAST(sc.wValue AS DECIMAL), @cCardExpAmt_IntCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wCardExpAmt_Int';
		SELECT @cCardExpAmt_Ext = CAST(sc.wValue AS DECIMAL), @cCardExpAmt_ExtCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wCardExpAmt_Ext';
		SELECT @cCreditAmt = CAST(sc.wValue AS DECIMAL), @cCreditAmtCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wCreditAmt';
		SELECT @cTempCreditAmt = CAST(sc.wValue AS DECIMAL),  @cTempCreditAmtCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wTempCreditAmt';
		SELECT @cRemark = CAST(sc.wValue AS NVARCHAR(100)), @cRemarkCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wRemark';
		SELECT @cType = CAST(sc.wValue AS VARCHAR(15)), @cTypeCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wType';
		SELECT @cCardGroup = CAST(sc.wValue AS VARCHAR(10)), @cCardGroupCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wCardGroup';
		SELECT @cYearMonth = CAST(sc.wValue AS VARCHAR(6)), @cYearMonthCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wYearMth';

		DECLARE
		@sYear	 VARCHAR(4),
	    @sMonth VARCHAR(2);

		SET @sYear = LEFT(@cYearMonth, 4);
		SET @sMonth = SUBSTRING(@cYearMonth, 5, 2);

		INSERT INTO @sTypeLst Select item from dbo.fnSplitN(@cType,',') Order by item
		--Get Currency Rate------------------------------------------------------
		CREATE TABLE #tmpCurrRate
		(
			wCurrCode VARCHAR(3)
			,wCName NVARCHAR(30)
			,wEName VARCHAR(30)
			,wFxRate DECIMAL(18,6)
			,wFxRateDivide DECIMAL(18,6)
			,wFxRate_Mth DECIMAL(18,6)
			,wFxRateDivide_Mth DECIMAL(18,6)
			,wToCurrCode VARCHAR(3)
			,wCurrCodeAvailable CHAR(1)
		)

		INSERT INTO #tmpCurrRate        
		--exec [spq].[GetCurrList] '', 'HKD', '', ''
		SELECT * FROM dbo.fnGetCurrList_All('', 'HKD', '', '')

        SET @pPageSize = ISNULL(@pPageSize, 0);
        SET @pPageNum = ISNULL(@pPageNum, 1);
        IF @pPageSize <= 0
            SET @pPageSize = 0;

		--DECLARE @sUseArch VARCHAR(1)
		--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sYear, @sMonth, '01'))

		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchExpTran VARCHAR(1);							

		SET @sTable = 'eExpTran';
		SET @sDateTime = CONCAT(@sYear, @sMonth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchExpTran OUTPUT;	--varchar(1)
    
    	;WITH cteAllExpTran AS (
		  SELECT eet.wCardCodeIn, eet.wAmount, eet.wExpType, eet.wPeriodCodeIn, eet.wCurCode, eet.wExpGroup, eet.wAgentCodeIn FROM dbo.eExpTran AS eet WITH ( NOLOCK )
		  UNION ALL
		  SELECT vet.wCardCodeIn, vet.wAmount, vet.wExpType, vet.wPeriodCodeIn, vet.wCurCode, vet.wExpGroup, vet.wAgentCodeIn FROM arch.vwExpTran AS vet WITH ( NOLOCK ) WHERE @sUseArchExpTran = 'Y'
		),
		cteThisMonthExp
                  AS ( SELECT   et.wCardCodeIn ,
                                SUM(et.wAmount) AS wCardExpAmt ,
                                SUM(( CASE WHEN et.wExpType = 'I' THEN (et.wAmount * curr.wFxRate)
                                           ELSE 0
                                      END )) AS wCardExpAmt_Int ,
                                SUM(( CASE WHEN et.wExpType = 'E' THEN (et.wAmount * curr.wFxRate)
                                           ELSE 0
                                      END )) AS wCardExpAmt_Ext
                       FROM     cteAllExpTran et 
                                INNER JOIN ( SELECT wPeriodCodeIn
                                             FROM   dbo.mSettlePeriod (NOLOCK)
                                             WHERE  wYear = @sYear
                                                    AND wMonth = @sMonth
                                           ) AS sp ON et.wPeriodCodeIn = sp.wPeriodCodeIn
								INNER JOIN #tmpCurrRate curr ON curr.wCurrCode = et.wCurCode
                       WHERE    (et.wExpGroup = 'UO' OR et.wExpGroup = 'BNU')
                                AND et.wAgentCodeIn = @pAgentCodeIn
                       GROUP BY et.wCardCodeIn
                     ),
			 cteAllACCT AS (
				SELECT RowID, wCreditAmt, wCardCodeIn, wYear, wMonth FROM dbo.eAgentCardCreditTran AS eacct
				-- UNION ALL
				-- SELECT RowID, wCreditAmt, wCardCodeIn, wYear, wMonth FROM arch.vwAgentCardCreditTran AS vacct
			 ),
                cteData
                  AS (
		--------------------------------------------------------------------------------------------------------------------------------
		-- 30 SunCity 主卡, 31 SunCity 附卡	
                       SELECT   cd.RowID ,
                                cd.wAgentCodeIn ,
                                cd.wMainCardCodeIn ,
                                cd.wCardCodeIn ,
                                (CASE WHEN cd.wCardGroup = 'BNU' THEN cd.wCardCodeIn ELSE cd.wCardNo END) AS wCardNo,
                                ( cd.wCName_Last + cd.wCName_First ) AS wFullCName ,
                                cd.wCName_First ,
                                cd.wCName_Last ,
                                ( cd.wEName_First + ' ' + cd.wEName_Last ) AS wFullEName ,
                                cd.wEName_First ,
                                cd.wEName_Last ,
                                cd.wBirthDay ,
                                cd.wIdNo ,
                                cd.wTelCountryCode ,
                                cd.wTelNo ,
                                cd.wCreditAmt ,
                                cd.wShowIOU ,
                                cd.wShowDeposit ,
                                cd.wShowDepositCard ,
                                cd.wShowRoll ,
                                cd.wShowExp ,
                                cd.wShowComm ,
                                cd.wShowDrink ,
                                cd.wType ,
                                cd.wStatus ,
                                cd.wExpireDate ,
                                cd.wUpdBy ,
                                cd.wUpdDt ,
                                cd.wRemark ,
                                ( CASE WHEN cd.wType = '30' THEN 1
                                       ELSE 0
                                  END ) AS wMainCard ,
                                p.wCName AS wUpdCName ,
                                p.wName AS wUpdEName ,
                                ISNULL(ce.wCardExpAmt, 0) AS wCardExpAmt ,
                                ISNULL(ce.wCardExpAmt_Int, 0) AS wCardExpAmt_Int ,
                                ISNULL(ce.wCardExpAmt_Ext, 0) AS wCardExpAmt_Ext ,
                                acct.wCreditAmt AS wTempCreditAmt,
								cd.wCardGroup
                       FROM     dbo.mAgentCard cd
								INNER JOIN @sTypeLst t ON t.wType = cd.wType OR (@cType IS NULL AND cd.wType != '9')  --20180111 R#42342 OP#14909 Feature 會員卡預設不用顯示預付卡
                                LEFT JOIN dbo.mAgent m ON m.wAgentCodeIn = cd.wAgentCodeIn
                                LEFT JOIN dbo.mUsr p ON p.RowID = cd.wUpdBy
                                LEFT JOIN cteAllACCT acct ON acct.wCardCodeIn = cd.wCardCodeIn
                                                              AND acct.wYear = @sYear
                                                              AND acct.wMonth = @sMonth
                                LEFT JOIN cteThisMonthExp ce ON ce.wCardCodeIn = cd.wCardCodeIn
                       WHERE    cd.wAgentCodeIn = @pAgentCodeIn
								AND (@cCardNo IS NULL OR (((CASE WHEN cd.wCardGroup = 'BNU' THEN cd.wCardCodeIn ELSE cd.wCardNo END) = @cCardNo AND @cCardNoCon = 'EQUAL') 
									OR ((CASE WHEN cd.wCardGroup = 'BNU' THEN cd.wCardCodeIn ELSE cd.wCardNo END) LIKE '%' + @cCardNo + '%' AND @cCardNoCon = 'LIKE')))
                                AND (@cFullCName IS NULL OR ((( cd.wCName_Last + cd.wCName_First ) = @cFullCName AND @cFullCNameCon = 'EQUAL') OR (( cd.wCName_Last + cd.wCName_First ) LIKE '%' + @cFullCName + '%' AND @cFullCNameCon = 'LIKE')))
								AND (@cTel IS NULL OR ((cd.wTelNo = @cTel AND @cTelCon = 'EQUAL') OR (cd.wTelNo  LIKE '%' + @cTel + '%' AND @cTelCon = 'LIKE')))
								AND (@cIdNo IS NULL OR ((cd.wIdNo = @cIdNo AND @cIdNoCon = 'EQUAL') OR (cd.wIdNo  LIKE '%' + @cIdNo + '%' AND @cIdNoCon = 'LIKE')))
								AND (@cCardExpAmt_Int IS NULL OR ((ISNULL(ce.wCardExpAmt_Int, 0) = @cCardExpAmt_Int AND @cCardExpAmt_IntCon = 'EQUAL') OR (ISNULL(ce.wCardExpAmt_Int, 0) > @cCardExpAmt_Int AND @cCardExpAmt_IntCon = 'MORETHAN') OR (ISNULL(ce.wCardExpAmt_Int, 0) < @cCardExpAmt_Int AND @cCardExpAmt_IntCon = 'LESSTHAN')))
								AND (@cCardExpAmt_Ext IS NULL OR ((ISNULL(ce.wCardExpAmt_Ext, 0) = @cCardExpAmt_Ext AND @cCardExpAmt_ExtCon = 'EQUAL') OR (ISNULL(ce.wCardExpAmt_Ext, 0) > @cCardExpAmt_Ext AND @cCardExpAmt_ExtCon = 'MORETHAN') OR (ISNULL(ce.wCardExpAmt_Ext, 0) < @cCardExpAmt_Ext AND @cCardExpAmt_ExtCon = 'LESSTHAN')))
								AND (@cCreditAmt IS NULL OR ((cd.wCreditAmt = @cCreditAmt AND @cCreditAmtCon = 'EQUAL') OR (cd.wCreditAmt > @cCreditAmt AND @cCreditAmtCon = 'MORETHAN') OR (cd.wCreditAmt < @cCreditAmt AND @cCreditAmtCon = 'LESSTHAN')))
								AND (@cTempCreditAmt IS NULL OR ((acct.wCreditAmt = @cTempCreditAmt AND @cTempCreditAmtCon = 'EQUAL') OR (acct.wCreditAmt > @cTempCreditAmt AND @cTempCreditAmtCon = 'MORETHAN') OR (acct.wCreditAmt < @cTempCreditAmt AND @cTempCreditAmtCon = 'LESSTHAN')))
								AND (@cCardGroup IS NULL OR ((cd.wCardGroup = @cCardGroup AND @cCardGroupCon = 'EQUAL')))
								 AND (
									cd.wExpireDate > GETDATE()
									OR cd.wExpireDate IS NULL
								   )
                                AND cd.wStatus = 'A'
			--------------------------------------------------------------------------------------------------------------------------------
                     ),
                cteCnt
                  AS ( SELECT   COUNT(cd.RowID) AS wRecordCount
                       FROM     cteData cd
                     )
            SELECT  *
            FROM    cteData cd ,
                    cteCnt cc
            ORDER BY 
					cd.wType
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
		FETCH NEXT @pPageSize ROWS ONLY
        OPTION  ( RECOMPILE )
			
    END
GO
