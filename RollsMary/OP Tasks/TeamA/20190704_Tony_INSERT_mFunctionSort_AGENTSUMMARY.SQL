
IF (SELECT COUNT(1) FROM RollsMary.dbo.mFunctionSort WHERE wFunctionCd='AGENT_SUMMARY' AND wDataType='GetPokerCustWinLossTranList')=0 BEGIN
INSERT INTO RollsMary.dbo.mFunctionSort
(
    wFunctionCd,
    wDataType,
    wDefaultSort,
    wAvailableSort
)
VALUES
(   'AGENT_SUMMARY', -- wFunctionCd - varchar(40)
    'GetPokerCustWinLossTranList', -- wDataType - varchar(50)
    '|StartDT_DESC|', -- wDefaultSort - varchar(500)
    '|StartDT_DESC|CompanyName_DESC|EndDT_DESC|CapitalAmt_DESC|CurrCode_DESC|WinLossAmt_DESC|'  -- wAvailableSort - varchar(500)
 )
End
