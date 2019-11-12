SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqCreditTranReport]
(
    -- exec [dbo].[spqCreditTranReport] @pAgentCodeIn=N'1000048544',@pIncludeAll=N'',@pUcredit=0,@pUcreditShare=0,@pShareCredit=0,@pMthInt=0,@pCompNo=0,@pType=N'A',@pLineGrp=N'',@pCashLoan=0,@pYellowCredit=0,@pForeignCredit=0,@pIncludeDownLine=N'N',@pDirectCreditAcc='',@pSearchType=N'',@pFDate='1911-01-01 00:00:00',@pTDate='2014-09-25 10:00:10'
	--exec spqCreditTranReport N'1000010209',N'Y',0,0,0,0,0,N'A','',0,0,0,'N','','','2012-01-01','2014-08-09'
	--exec spqCreditTranReport N'1000010209',N'Y',0,0,0,0,0,N'A','',0,0,0,'N','','','1911-01-01','2014-08-09'
	--exec spqCreditTranReport N'',N'',0,0,0,0,0,N'A','',0,0,0,'N','','','1911-01-01','2014-08-09'
	@pAgentCodeIn varchar(18),
	@pIncludeAll varchar(1),--Y for 所有記錄,O for 有效
	@pUcredit NUMERIC(18,4),
	@pUcreditShare NUMERIC(18,4),
	@pShareCredit NUMERIC(18,4),
	@pMthInt NUMERIC(18,4),
	@pCompNo int,
	@pType varchar(1), --A for all ,C for 可簽額,U for U可簽額, S for 股本, P for 海外股本, M for 月息 , L for 現金貸款,Y for 營運貸款,F for 海外貸款
	@pLineGrp nvarchar(10),
	@pCashLoan NUMERIC(18,4),
	@pYellowCredit NUMERIC(18,4),
	@pForeignCredit NUMERIC(18,4),
	@pIncludeDownLine VARCHAR(1), --Y = 包所以下線 N= 之顯示自己
	@pDirectCreditAcc VARCHAR(1), --Y = 只顯示公司授信戶口
	@pSearchType	VARCHAR(15), -- '' for All, 'IncreaseAmt' for 加額,'DecreaseAmt' for 減額,'StopM' for 停M,'CancelStopM' for 取消停M
	@pFDate			DATETIME2,
	@pTDate			DATETIME2,
	@pForeignCapital NUMERIC(18,4)
)
AS
BEGIN
	SET NOCOUNT ON

	declare @rate decimal;
	set @rate = 10000;
    
    ;WITH cteAgentBal AS (
    	--SELECT
     --   	wAgentCodeIn, SUM(ab.wMthInterestAmt) AS wMthInterestAmt
     --   FROM
     --   	mAgentBal ab
		
     --   GROUP BY
     --   	wAgentCodeIn
     
     -- Since Agent balance has no currency rate
		SELECT 
			wAgentCodeIn,
			wCurrCode,
			SUM(wAmountHKD * CASE WHEN wTranType = 'CS' THEN 1 ELSE -1 END) AS wMthInterestAmt
		FROM 
        	eCapitalTran
		WHERE 
	        wType = 'M'
        AND
        	(ISNULL(@pAgentCodeIn, '') = '' OR wAgentCodeIn = @pAgentCodeIn)
		GROUP BY
			wAgentCodeIn, wCurrCode
    )

		SELECT 
			   ma.wAgentCode,ma.wAgentCode_Display,ma.wCName,ma.wTel,ma.wIDNo,mc.wCName as CompanyName,ec.wType,ec.wCreditDay ,
			   ec.wCreditAmt,ec.wCreditAmtDiff,ec.wCapitalAmt,ec.wCapitalAmtDiff,ec.wCashLoanAmt,ec.wCashLoanAmtDiff,
		       isnull(ec.wCreditCapitalAmt,0) as wCreditCapitalAmt,ISNULL(ec.wCreditCapitalAmtDiff,0) as wCreditCapitalAmtDiff,
			   isnull(ec.wCreditAmtYellow,0) as wCreditAmtYellow,isnull(ec.wCreditAmtYellowDiff,0) as wCreditAmtYellowDiff,
			   isnull(ec.wCreditAmtForeign,0) as wCreditAmtForeign,isnull(ec.wCreditAmtForeignDiff,0) as wCreditAmtForeignDiff,
			   ec.wRemark,ec.wURemark,ec.wPercent,convert(nvarchar(10),ec.wCreateDate,101) as CreateDate ,(case when ec.wStatus = 'O' then N'有效' else N'終止' end ) as wStatus,
			   ec.wLineGrp,ec.wMasterCasinoCreditAmt,ec.wMasterCasinoCreditAmtDiff,
               CASE WHEN ISNULL(ec.wStatus,'O') = 'O' THEN isnull(ab.wMthInterestAmt, 0) ELSE 0 END AS wMthInterestAmt,
			   ec.wUpdDt,mu.wCName as wUpdateUser, ec.wCurrCode, isnull(ec.wForeignCapitalAmt,0) as wForeignCapitalAmt, isnull(ec.wForeignCapitalAmtDiff,0) as wForeignCapitalAmtDiff
		FROM
        	mAgent as ma
		LEFT join
			vwAgentCredit as ec  on ma.wAgentCodeIn = ec.wAgentCodeIn 
        LEFT join 
        	mCompany as mc on ec.wCompNo = mc.wCompNo 
		LEFT JOIN
        	cteAgentBal ab ON ma.wAgentCodeIn = ab.wAgentCodeIn AND ec.wCurrCode = ab.wCurrCode
		LEFT JOIN 
			mUsr mu on ec.wUpdBy = mu.RowID
		WHERE
        	(ec.wAgentCodeIn IS NOT NULL OR ab.wAgentCodeIn IS NOT NULL)
        AND
		    (@pLineGrp = '' OR ec.wLineGrp = @pLineGrp OR ec.wViewGrp = @pLineGrp)
		--AND
		--	(@pAgentCode = '' OR ma.wAgentCode = @pAgentCode ) 
		AND
			(@pAgentCodeIn = '' OR 
			((@pIncludeDownLine = 'N' AND ec.wAgentCodeIn = @pAgentCodeIn) OR (@pIncludeDownLine = 'Y' AND ec.wAllLevelAgentCodeIn LIKE '%' + @pAgentCodeIn + '%' ))
			)
		AND 
			(@pIncludeAll = 'Y' OR ec.wStatus = 'O') 
	    AND 
			(@pCompNo = 0 OR ec.wCompNo = @pCompNo)
        AND
        	(@pDirectCreditAcc = '' OR ma.wIsDirectCreditAcc = @pDirectCreditAcc)
	    AND (
            	(
                	@pType = 'A' 
                AND 
                	(
                    	ISNULL(ec.wCreditAmt,0) >= (@pUcredit * @rate) OR 
                        ISNULL(ec.wCreditCapitalAmt,0) >= (@pUcreditShare * @rate) OR 
                        ISNULL(ec.wCapitalAmt,0) >= (@pShareCredit * @rate ) OR
						ISNULL(ec.wForeignCapitalAmt,0) >= (@pForeignCapital * @rate ) OR
						ISNULL(ab.wMthInterestAmt,0) >= (@pMthInt * @rate) OR
						ISNULL(ec.wCashLoanAmt,0) >= (@pCashLoan * @rate ) OR
						ISNULL(ec.wCreditAmtYellow,0) >= (@pShareCredit * @rate ) OR
						ISNULL(ec.wCreditAmtForeign,0) >= (@pYellowCredit * @rate ) 
                    )
                )
				OR 
					(@pType = 'C' and (ISNULL(ec.wCreditAmt,0) >= (@pUcredit * @rate)))
				OR 
					(@pType = 'U' and (ISNULL(ec.wCreditCapitalAmt,0) >= (@pUcreditShare * @rate)))
				OR 
					(@pType = 'S' and (ISNULL(ec.wCapitalAmt,0) >= (@pShareCredit * @rate)))
				OR 
					(@pType = 'P' and (ISNULL(ec.wForeignCapitalAmt,0) >= (@pForeignCapital * @rate)))
				OR
					(@pType = 'M' and (ISNULL(ab.wMthInterestAmt,0) >= (@pMthInt * @rate)))
				OR 
					(@pType = 'L' and (ISNULL(ec.wCashLoanAmt,0) >= (@pCashLoan * @rate)))
				OR 
					(@pType = 'Y' and (ISNULL(ec.wCreditAmtYellow,0) >= (@pYellowCredit * @rate)))
				OR 
					(@pType = 'F' and (ISNULL(ec.wCreditAmtForeign,0) >= (@pForeignCredit * @rate)))
			
        	)
		AND
			(
				(@pSearchType='')
			OR
				(@pSearchType = 'StopM' and ec.wURemarkDiff like '%PAUSE%') 
			OR
				(@pSearchType = 'CancelStopM' and ec.wURemarkDiff NOT like '%PAUSE%') 
			OR
				(@pSearchType = 'IncreaseAmt' and
												(	ISNULL(ec.wCreditAmtDiff,0) + ISNULL(ec.wCapitalAmtDiff,0) + 
													ISNULL(ec.wCreditCapitalAmtDiff,0) + ISNULL(ec.wMasterCasinoCreditAmtDiff,0) +
													ISNULL(ec.wCashLoanAmtDiff,0) + ISNULL(ec.wCreditAmtYellowDiff,0) + 
													ISNULL(ec.wCreditAmtForeignDiff,0)
												) > 0 )
			OR
				(@pSearchType = 'DecreaseAmt' and
												(	ISNULL(ec.wCreditAmtDiff,0) + ISNULL(ec.wCapitalAmtDiff,0) + 
													ISNULL(ec.wCreditCapitalAmtDiff,0) + ISNULL(ec.wMasterCasinoCreditAmtDiff,0) +
													ISNULL(ec.wCashLoanAmtDiff,0) + ISNULL(ec.wCreditAmtYellowDiff,0) + 
													ISNULL(ec.wCreditAmtForeignDiff,0)
												) < 0 )
			)
			AND
				(CONVERT(DATE,ec.wUpdDt)>= @pFDate And CONVERT(DATE,ec.wUpdDt)<= @pTDate)
END




GO
