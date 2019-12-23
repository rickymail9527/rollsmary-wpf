SELECT * 
--Update mpa set wFieldName='wAgentCode_Display' 
FROM RollsMary.dbo.[mPrintoutAlign] mpa
where wFieldName = 'wAgentCode' 
and wTableName in ('ChipTran', 'ChipTranReceipt','CapitalTran_Wynn','CapitalTran',
'CapitalTranReceipt','Marker_Aust,','Marker_korea','Marker','Marker_Return','Return_Aust','SpecialMarker',
'OperateMarkerReceipt','ChipTranReceipt')
ORDER BY mpa.wTableName