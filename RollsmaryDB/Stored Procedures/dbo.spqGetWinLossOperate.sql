SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
----------------------------------------------------------------------------------------
CREATE PROCEDURE [dbo].[spqGetWinLossOperate]
(
	@pType			AS		NVARCHAR(10),  -- COMP=Company, CUST=Customer, SHARE=ShareHolder(*IS NOT USED*)
	@pCompNo		AS		BIGINT,
	@pAgentCodeIn varchar(14),
	@pFDate			AS		DATETIME,
	@pTDate			AS		DATETIME

)
AS
BEGIN
	SET NOCOUNT ON

    Create table #sAfterRtnList
    (
		wOperateTranRID			bigint,
		wRefNo 					varchar(20),
		wCurDateTime			datetime,
		wAgentCodeIn 			varchar(14),
		wAgentCode_Display		nvarchar(30),
		wCompRID				BIGINT,
		wCompCName				nvarchar(30),
		wCustCName				nvarchar(30),
		wCapitalCurrCode 		varchar(3),
        wCapitalCurrCName		nvarchar(20),
        wShare					numeric(18, 4) default 0,
        wCapital				numeric(18, 4) default 0,
        wRolling				numeric(18, 4) default 0,
        wWinLoss				numeric(18, 4) default 0,
		wRealWinLossHKD			numeric(18, 4) default 0
        --wRealCompWinLossHKD		numeric(18, 4) default 0,
        --wRealCustWinLossHKD		numeric(18, 4) default 0
		--wRemark					nvarchar(500)
    );

	IF (@pType='CUST')
	BEGIN
	INSERT INTO #sAfterRtnList
			SELECT
					ts.wOperateTranRID, t.wRefNo, t.wCurDateTime, a.wAgentCodeIn, a.wAgentCode_Display, '','',  mc.wCustCName, 
					ts.wCapitalCurrCode, cu.wCName AS wCapitalCurrCName, tc.wRatio,
					t.wCapitalHKD, t.wRollingHKD, t.wWinLossHKD,
					wRealWinLossHKD
				FROM eOperateTranSettle ts
					INNER JOIN eOperateTran t ON ts.wOperateTranRID = t.RowID
					INNER JOIN mCurrency cu ON cu.wCurrCode = ts.wCapitalCurrCode
					INNER JOIN mAgent a ON ts.wAgentCodeIn = a.wAgentCodeIn
					INNER JOIN eOperateTranComp tc ON t.RowID = tc.wOperateTranRID AND t.wCompNo = tc.wOperateCompRID
					LEFT JOIN mCustomer mc on t.wCustomerRid=mc.RowID
				WHERE 
					ts.wType=@pType
					AND (@pAgentCodeIn = '' OR @pAgentCodeIn = a.wAgentCodeIn)
					AND (@pCompNo = 0 OR @pCompNo = t.wCompNo)
					AND t.wCurDateTime BETWEEN @pFDate AND @pTDate
				ORDER BY t.wCurDateTime, a.wAgentCodeIn
	END
	ELSE -- COMP
	BEGIN
		INSERT INTO #sAfterRtnList
			SELECT
					ts.wOperateTranRID, t.wRefNo, t.wCurDateTime, '', '',--a.wAgentCodeIn, a.wAgentCode_Display,  
					ts.wOperateCompRID, comp.wCName, mc.wCustCName,
					ts.wCapitalCurrCode, cu.wCName AS wCapitalCurrCName, ocd.wShare,
					t.wCapitalHKD, t.wRollingHKD, t.wWinLossHKD,
					wRealWinLossHKD
				FROM eOperateTranSettle ts
					INNER JOIN eOperateTran t ON ts.wOperateTranRID = t.RowID
					INNER JOIN mCurrency cu ON cu.wCurrCode = ts.wCapitalCurrCode
					--INNER JOIN mAgent a ON ts.wAgentCodeIn = a.wAgentCodeIn
					INNER JOIN mOperateComp comp ON ts.wOperateCompRID = comp.RowID
					INNER JOIN mOperateCompDtl ocd ON t.wIntroducer = ocd.wAgentCodeIn
					LEFT JOIN mCustomer mc on t.wCustomerRid=mc.RowID
				WHERE 
					--(ts.wAgentCodeIn IS NOT NULL AND ts.wOperateCompRID IS NULL AND ts.wOperateCompDtlRID IS NULL)
					ts.wType=@pType
					--AND (@pAgentCodeIn = '' OR @pAgentCodeIn = a.wAgentCodeIn)
					AND (@pCompNo = 0 OR @pCompNo = t.wCompNo)
					AND t.wCurDateTime BETWEEN @pFDate AND @pTDate
				ORDER BY t.wCurDateTime--, a.wAgentCodeIn 
	END

	SELECT * from #sAfterRtnList

/* FOR edmx */
--Declare @sAfterRtnList Table
--	(
--		wOperateTranRID			bigint,
--		wCurDateTime			datetime,
--		wAgentCodeIn varchar(14),
--		wAgentCode_Display		nvarchar(30),
--		wCompRID				nvarchar(20),
--		wCompCName				nvarchar(30),
--		wCustCName				nvarchar(30),
--		wCapitalCurrCode varchar(3),
--        wCapitalCurrCName		nvarchar(20),
--        wShare					numeric(18, 4) default 0,
--        wCapital				numeric(18, 4) default 0,
--        wRolling				numeric(18, 4) default 0,
--        wWinLoss				numeric(18, 4) default 0,
--		wRealWinLossHKD			numeric(18, 4) default 0
--);
-- SELECT * from @sAfterRtnList;

	IF OBJECT_ID('tempdb..#sAfterRtnList') IS NOT NULL
		DROP TABLE #sAfterRtnList

END




GO
