SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetAgentCheckInList]
(
	/*
		每星期可以找到該星期300萬以上開場的客戶,可以看到該客戶本月開場次數和轉碼量,以及上落數
		Parameter : Date Range, Agent Code
        開場的時間 : 2014/02/10  12:00,  開場金額: 500,   轉碼比例:  ??
        開場的時間 : 2014/02/18  21:18,  開場金額: 100,   轉碼比例:  ??
        開場的時間 : 2014/03/01  11:00,  開場金額: 150,   轉碼比例:  ??
        開場的時間 : 2014/03/04  08:30,  開場金額: 570,   轉碼比例:  ??
        開場的時間 : 2014/03/10  19:25,  開場金額: 90,   轉碼比例:  ??
	*/
	-- exec [dbo].[spqGetAgentCheckInList] 'AA1', '2014-03-01', '2014-03-30'
	@pAgentCode			NVARCHAR(20),
	@pFDate				DATETIME,
	@pTDate				DATETIME
)
AS
BEGIN
	SET NOCOUNT ON;
    
	DECLARE @sRtnLst TABLE
    (
		wTranNo				VARCHAR(14),
		wInDateTime			DATETIME,
		wCapitalAmt			NUMERIC(18,4) DEFAULT 0,
		wRollRatio_C		NUMERIC(18,4) DEFAULT 0,
		wRollRatio_CI		NUMERIC(18,4) DEFAULT 0,
		wRollRatio_I		NUMERIC(18,4) DEFAULT 0,
		wRollRatio_S		NUMERIC(18,4) DEFAULT 0
	);

	Insert into @sRtnLst
	select
		rt.wTranNo, rt.wInDateTime,
		SUM(rtd.wRolling) as wCapitalAmt,
		SUM(CASE WHEN rtdr.wRollTypeCode = 'C' THEN rtdr.wRollRatio ELSE 0 END) as wRollRatio_C,
		SUM(CASE WHEN rtdr.wRollTypeCode = 'CI' THEN rtdr.wRollRatio ELSE 0 END) as wRollRatio_CI,
		SUM(CASE WHEN rtdr.wRollTypeCode = 'I' THEN rtdr.wRollRatio ELSE 0 END) as wRollRatio_I,
		SUM(CASE WHEN rtdr.wRollTypeCode = 'S' THEN rtdr.wRollRatio ELSE 0 END) as wRollRatio_S
	from eRollTranDtl rtd
		LEFT JOIN eRollTran rt on rt.RowID = rtd.wTranNo
		INNER JOIN mAgent a on rt.wAgentCodeIn = a.wAgentCodeIn
		INNER JOIN eRollTranDtlRatio rtdr on rtdr.wReferRID = rtd.RowID
	WHERE a.wAgentCode_Old = @pAgentCode AND ISNULL(rt.wShowType,'') in ('','BX','E')
	group by rt.wTranNo, rt.wInDateTime

	select wTranNo, wInDateTime, wCapitalAmt, wRollRatio_C, wRollRatio_CI, wRollRatio_I, wRollRatio_S from @sRtnLst;
--	select * from @sRtnLst;


END




GO
