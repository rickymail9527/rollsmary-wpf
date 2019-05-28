IF (SELECT COUNT(*) FROM dbo.mLookUp WHERE wType = 'AgentLockType' AND wCode = 'TRANSFERCENTRE_UPDATE') = 0
BEGIN
	INSERT INTO dbo.mLookUp
	(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES( N'AgentLockType', N'TRANSFERCENTRE_UPDATE', 21, N'ºî¦X²z°]', NULL, N'Y', 1000000001, dbo.fnUTC8Now(), N'', NULL, N'N', N'Y' )
END
