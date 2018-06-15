SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spqGetRollTranDtlByAgentCage]
(
	/* 
		exec spqGetRollTranDtlByAgentCage '1000010016', '1000000001', '2013', '02'	-- A
		exec spqGetRollTranDtlByAgentCage '1000010180', '1000000001', '2013', '02'	-- AA1		
	*/
	@pAgentCodeIn varchar(14),
    @pCageCodeIn varchar(14),
    @pYear varchar(4),
    @pMonth varchar(2)
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	-- SHR_MODE ----------------------------------------------------------------
 	Create table #sTmpLevelList (		
		wAgentCodeIn varchar(14)
	);

	Declare @sSHRInterfaceOn VARCHAR(1) = 'N'
	IF dbo.fnSHRInterfaceOn(@pAgentCodeIn)  = 'Y' BEGIN
		SET @sSHRInterfaceOn = 'Y';
		Insert into #sTmpLevelList
			Select wAgentCodeIn	
			From dbo.fnGetLevelListWithFilter(null, @pYear+@pMonth, 'N', 'Y','',@pAgentCodeIn, '0','Y')
	END
	ELSE BEGIN
		Insert into #sTmpLevelList Select @pAgentCodeIn	
	END
    ----------------------------------------------------------------------------
	
	----------------------------------------------------------------------------
	SELECT
		rtd.RowID, rtd.wCompNo, rtd.wCageCodeIn, rtd.wTranNo, rtd.wSeqNo, rtd.wDate, rtd.wShift, rtd.wRollDateTime, rtd.wCashType, rtd.wRolling, rtd.wDailyBal, rtd.wMthBal, 
        rtd.wCageDailyBal, rtd.wCageMthBal,
		rtd.wRemark, rtd.wSetType, rtd.wUpdBy, rtd.wUpdDt, rtd.wPrtPage, rtd.wPrtRow, rtd.wYear, rtd.wMonth,
		rt.wCardCode, rtd.wPeriodCodeIn, rt.wCurrCode,rt.wChipCode, rt.wCounter, --For insert record in silverlight
		(SELECT SUM(wRolling) FROM eRollTranDtl WITH (NOLOCK) WHERE wTranNo=rtd.wTranNo AND wSeqNo<=rtd.wSeqNo)  AS wRollTranRolling,
        --CAST (0 AS NUMERIC(22,4))  AS wRollTranRolling,
		a.wAgentCodeIn, a.wAgentCode, a.wCName,
		c.wCName AS wCageCName,
		rtdrCAS.wRollInput AS wCashAmt, rtdrCAP.wRollInput AS wCapitalAmt, rtdrIOU.wRollInput AS wIOUAmt, rtdrCIO.wRollInput AS wCIOUAmt,
		rtdrCAS.wRollRatio AS wCashRatioAmt, rtdrCAP.wRollRatio AS wCapitalRatioAmt, rtdrIOU.wRollRatio AS wIOURatioAmt, rtdrCIO.wRollRatio AS wCIOURatioAmt,
		rtdrCAS.wRatio AS wCashRatio, rtdrCAP.wRatio AS wCapitalRatio, rtdrIOU.wRatio AS wIOURatio, rtdrCIO.wRatio AS wCIOURatio,
		u.wCName as wUpdCName
	FROM
		eRollTranDtl rtd WITH (NOLOCK)
	LEFT JOIN
		mCage c WITH (NOLOCK) ON rtd.wCageCodeIn = c.wCageCodeIn
	LEFT JOIN	
		eROllTran rt WITH (NOLOCK) ON rtd.wTranNo = rt.wTranNo
	LEFT JOIN
		eRollTranDtlRatio AS rtdrCAS WITH (NOLOCK) ON rtdrCAS.wReferRID = rtd.RowID AND rtdrCAS.wRollTypeCode = 'C'
	LEFT JOIN
		eRollTranDtlRatio AS rtdrCAP WITH (NOLOCK) ON rtdrCAP.wReferRID = rtd.RowID AND rtdrCAP.wRollTypeCode = 'S'
	LEFT JOIN
		eRollTranDtlRatio AS rtdrIOU WITH (NOLOCK) ON rtdrIOU.wReferRID = rtd.RowID AND rtdrIOU.wRollTypeCode = 'I'
	LEFT JOIN
		eRollTranDtlRatio AS rtdrCIO WITH (NOLOCK) ON rtdrCIO.wReferRID = rtd.RowID AND rtdrCIO.wRollTypeCode = 'CI'
	LEFT JOIN
		mAgent a WITH (NOLOCK) ON rt.wAgentCodeIn = a.wAgentCodeIn AND a.wStatus='A'
	LEFT JOIN
		mUsr u WITH (NOLOCK) ON u.RowId = rtd.wUpdBy
    WHERE
		rt.wAgentCodeIn In (Select wAgentCodeIn From #sTmpLevelList)
	AND
		rtd.wCageCodeIn=@pCageCodeIn
	AND
		rtd.wYear=@pYear 
    AND 
    	rtd.wMonth=@pMonth
	AND 
		ISNULL(rt.wShowType,'') in ('','BX','E')

	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList
END



GO
