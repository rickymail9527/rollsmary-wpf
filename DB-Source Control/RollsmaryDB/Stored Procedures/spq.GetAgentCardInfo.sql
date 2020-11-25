SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentCardInfo]
    (
      /*
		exec [spq].[GetAgentCardInfo] '1000010180', '', '2013', '02'
	*/@pAgentCodeIn AS VARCHAR(14) ,
      @pCardCodeIn AS VARCHAR(14) ,
      @pYear AS VARCHAR(4) ,
      @pMonth AS VARCHAR(2) ,
      @pSort AS VARCHAR(200) ,
      @pPageNum AS INT ,
      @pPageSize AS INT
	)
AS
    BEGIN
        SET NOCOUNT ON

		/*
		DECLARE @temp TABLE(
			RowID BIGINT,
			wAgentCodeIn VARCHAR(14),
			wMainCardCodeIn VARCHAR(14),
			wCardCodeIn VARCHAR(14),
			wCardNo VARCHAR(14),
			wFullCName VARCHAR(14),
			wCName_First VARCHAR(14),
			wCName_Last VARCHAR(14),
			wFullEName VARCHAR(20),
			wEName_First VARCHAR(20),
			wEName_Last VARCHAR(20),
			wBirthDay DATE,
			wIdNo VARCHAR(14),
			wTelCountryCode VARCHAR(10),
			wTelNo VARCHAR(20),
			wCreditAmt NUMERIC(18,4),
			wShowIOU CHAR(1),
			wShowDeposit CHAR(1),
			wShowDepositCard CHAR(1),
			wShowRoll CHAR(1),
			wShowExp CHAR(1),
			wShowComm CHAR(1),
			wShowDrink CHAR(1),
			wType VARCHAR(14),
			wExpireDate DATE,
			wUpdBy BIGINT,
			wUpdDt DATE,
			wRemark VARCHAR(14),
			wMainCard INT,
			wUpdCName VARCHAR(20),
			wUpdEName VARCHAR(20),
			wCardExpAmt NUMERIC(18,4),
			wCardExpAmt_Int NUMERIC(18,4),
			wCardExpAmt_Ext NUMERIC(18,4),
			wTempCreditAmt NUMERIC(18,4),
			wCardGroup VARCHAR(14),
			wRecordCount INT,
			wStatus CHAR(1),
			wCardIdentity NVARCHAR(20)
		)
		SELECT * FROM @temp
	*/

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
		SELECT * FROM [dbo].[fnGetCurrList_All]('', 'HKD', '', '')

		--default sorting
        IF ISNULL(@pSort, '') = ''
            BEGIN
                SET @pSort = ( SELECT TOP 1
                                        wDefaultSort
                               FROM     mFunctionSort
                               WHERE    wFunctionCd = 'AGENT_SUMMARY' AND wDataType = 'GetAgentCardInfo'
                             )
            END

        SET @pPageSize = ISNULL(@pPageSize, 0);
        SET @pPageNum = ISNULL(@pPageNum, 1);
        IF @pPageSize <= 0
            SET @pPageSize = 0;

     --   DECLARE @sUseArch VARCHAR(1)
	    --SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYear, @pMonth, '01'))

		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchExpTran VARCHAR(1);							

		SET @sTable = 'eExpTran';
		SET @sDateTime = CONCAT(@pYear, @pMonth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchExpTran OUTPUT;	--varchar(1)
    
        ;WITH    cteAllExpTran AS (
		  SELECT wCardCodeIn, wAmount, wExpType, wPeriodCodeIn, wCurCode, wExpGroup, wAgentCodeIn FROM dbo.eExpTran AS eet WITH ( NOLOCK )
		  UNION ALL
		  SELECT wCardCodeIn, wAmount, wExpType, wPeriodCodeIn, wCurCode, wExpGroup, wAgentCodeIn FROM arch.vwExpTran AS vet WITH ( NOLOCK ) WHERE @sUseArchExpTran = 'Y'
		),
		cteThisMonthExp
                  AS ( SELECT   wCardCodeIn ,
                                SUM(wAmount) AS wCardExpAmt ,
                                SUM(( CASE WHEN wExpType = 'I' THEN (wAmount * curr.wFxRate)
                                           ELSE 0
                                      END )) AS wCardExpAmt_Int ,
                                SUM(( CASE WHEN wExpType = 'E' THEN (wAmount * curr.wFxRate)
                                           ELSE 0
                                      END )) AS wCardExpAmt_Ext
                       FROM     cteAllExpTran et
                                INNER JOIN ( SELECT wPeriodCodeIn
                                             FROM   mSettlePeriod (NOLOCK)
                                             WHERE  wYear = @pYear
                                                    AND wMonth = @pMonth
                                           ) AS sp ON et.wPeriodCodeIn = sp.wPeriodCodeIn
								INNER JOIN #tmpCurrRate curr ON curr.wCurrCode = et.wCurCode
                       WHERE    (et.wExpGroup = 'UO' OR et.wExpGroup = 'BNU')
                                AND wAgentCodeIn = @pAgentCodeIn
                       GROUP BY wCardCodeIn
                     ),
                cteData
                  AS (
		--------------------------------------------------------------------------------------------------------------------------------
		-- 30 SunCity 主卡, 31 SunCity 附卡	
                       SELECT   cd.RowID ,
                                cd.wAgentCodeIn ,
                                cd.wMainCardCodeIn ,
                                cd.wCardCodeIn ,
                                (CASE WHEN wCardGroup = 'BNU' THEN cd.wCardCodeIn ELSE cd.wCardNo END) AS wCardNo,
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
                                cd.wStatus,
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
								cd.wCardGroup,
								mlu.wTitle AS wCardIdentity
                       FROM     mAgentCard cd
                                LEFT JOIN mAgent m ON m.wAgentCodeIn = cd.wAgentCodeIn
                                LEFT JOIN mUsr p ON p.RowID = cd.wUpdBy
                                LEFT JOIN eAgentCardCreditTran acct ON acct.wCardCodeIn = cd.wCardCodeIn
                                                              AND acct.wYear = @pYear
                                                              AND acct.wMonth = @pMonth
                                LEFT JOIN cteThisMonthExp ce ON ce.wCardCodeIn = cd.wCardCodeIn
								LEFT JOIN mLookUp mlu ON mlu.wType = 'AUTH_CARDIDENT' AND (CASE WHEN cd.wCardIdentity = '' THEN 'NONAUTH' ELSE cd.wCardIdentity END) = mlu.wCode
                       WHERE    cd.wAgentCodeIn = @pAgentCodeIn
                                AND ( @pCardCodeIn = ''
                                      OR cd.wCardCodeIn = @pCardCodeIn
                                    )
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
					--cd.wType ,
                    --cd.wCardNo
					--First Sort
				    CASE WHEN CHARINDEX('|wType_DESC|', @pSort) = 1
                         THEN cd.wType
                    END DESC ,
                    CASE WHEN CHARINDEX('|wType|', @pSort) = 1
						THEN cd.wType
                    END ,
                    CASE WHEN CHARINDEX('|wCardNo_DESC|', @pSort) = 1
                         THEN cd.wCardNo
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCardNo|', @pSort) = 1
                         THEN cd.wCardNo
                    END ,
                    CASE WHEN CHARINDEX('|wFullCName_DESC|', @pSort) = 1
                         THEN cd.wFullCName
                    END DESC ,
                    CASE WHEN CHARINDEX('|wFullCName|', @pSort) = 1
                         THEN cd.wFullCName
                    END ,
                    CASE WHEN CHARINDEX('|wIdNo_DESC|', @pSort) = 1
                         THEN cd.wIdNo
                    END DESC ,
                    CASE WHEN CHARINDEX('|wIdNo|', @pSort) = 1
						THEN cd.wIdNo
                    END ,
                    CASE WHEN CHARINDEX('|wTelNo_DESC|', @pSort) = 1
                         THEN cd.wTelNo
                    END DESC ,
                    CASE WHEN CHARINDEX('|wTelNo|', @pSort) = 1
						THEN cd.wTelNo
                    END ,
                    CASE WHEN CHARINDEX('|wCreditAmt_DESC|', @pSort) = 1
                         THEN cd.wCreditAmt
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCreditAmt|', @pSort) = 1
                         THEN cd.wCreditAmt
                    END ,
                    CASE WHEN CHARINDEX('|wTempCreditAmt_DESC|', @pSort) = 1
                         THEN cd.wTempCreditAmt
                    END DESC ,
                    CASE WHEN CHARINDEX('|wTempCreditAmt|', @pSort) = 1
                         THEN cd.wTempCreditAmt
                    END,

					--More than One
                    CASE WHEN CHARINDEX('|wType_DESC|', @pSort) > 1
                         THEN cd.wType
                    END DESC ,
                    CASE WHEN CHARINDEX('|wType|', @pSort) > 1
						THEN cd.wType
                    END ,
                    CASE WHEN CHARINDEX('|wCardNo_DESC|', @pSort) > 1
                         THEN cd.wCardNo
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCardNo|', @pSort) > 1
                         THEN cd.wCardNo
                    END ,
                    CASE WHEN CHARINDEX('|wFullCName_DESC|', @pSort) > 1
                         THEN cd.wFullCName
                    END DESC ,
                    CASE WHEN CHARINDEX('|wFullCName|', @pSort) > 1
                         THEN cd.wFullCName
                    END ,
                    CASE WHEN CHARINDEX('|wIdNo_DESC|', @pSort) > 1
                         THEN cd.wIdNo
                    END DESC ,
                    CASE WHEN CHARINDEX('|wIdNo|', @pSort) > 1
						THEN cd.wIdNo
                    END ,
                    CASE WHEN CHARINDEX('|wTelNo_DESC|', @pSort) > 1
                         THEN cd.wTelNo
                    END DESC ,
                    CASE WHEN CHARINDEX('|wTelNo|', @pSort) > 1 
						THEN cd.wTelNo
                    END ,
                    CASE WHEN CHARINDEX('|wCreditAmt_DESC|', @pSort) > 1
                         THEN cd.wCreditAmt
                    END DESC ,
                    CASE WHEN CHARINDEX('|wCreditAmt|', @pSort) > 1
                         THEN cd.wCreditAmt
                    END ,
                    CASE WHEN CHARINDEX('|wTempCreditAmt_DESC|', @pSort) > 1
                         THEN cd.wTempCreditAmt
                    END DESC ,
                    CASE WHEN CHARINDEX('|wTempCreditAmt|', @pSort) > 1
                         THEN cd.wTempCreditAmt
                    END,
					CASE WHEN CHARINDEX('|wCardGroup|', @pSort) > 1
						THEN cd.wCardGroup
                    END
                    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
		FETCH NEXT @pPageSize ROWS ONLY
        OPTION  ( RECOMPILE )
			
    END
GO
