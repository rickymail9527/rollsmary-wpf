USE RollsMary

/*------------------------------------------------------------------------
	mRoleFunction
---------------------------------------------------------------------------*/
INSERT INTO dbo.mFunction
(
    wFunctionCd,
    wParentCd,
    wNamespace,
    wActionType,
    wStatus,
    wDllName,
    wSort,
    wChkStaffCard,
    wChkActionCode,
    wChkAuthStaffCard,
    wChkAuthActionCode,
    wChkIVR,
    wIsKeepLog,
    wReqAgentLock,
    wDesc
)
VALUES
( 'EXCLUDEUSER', 'SYSTEM', 'RollsMary.Master.View.ExcludeUserLstView', 'INSERT', 'A', 'RollsMary.Master.dll', 150, 'Y', 'N', 'N', 'N', 'N', 'Y', 'N', N'轄免名單用戶' ), 
( 'EXCLUDEUSER', 'SYSTEM', 'RollsMary.Master.View.ExcludeUserLstView', 'MENU', 'A', 'RollsMary.Master.dll', 150, 'Y', 'N', 'N', 'N', 'N', 'Y', 'N', N'轄免名單用戶' ), 
( 'EXCLUDEUSER', 'SYSTEM', 'RollsMary.Master.View.ExcludeUserLstView', 'RESET', 'A', 'RollsMary.Master.dll', 150, 'Y', 'N', 'N', 'N', 'N', 'Y', 'N', N'轄免名單用戶' ), 
( 'EXCLUDEUSER', 'SYSTEM', 'RollsMary.Master.View.ExcludeUserLstView', 'SEARCH', 'A', 'RollsMary.Master.dll', 150, 'Y', 'N', 'N', 'N', 'N', 'Y', 'N', N'轄免名單用戶' ), 
( 'EXCLUDEUSER', 'SYSTEM', 'RollsMary.Master.View.ExcludeUserLstView', 'UPDATE', 'A', 'RollsMary.Master.dll', 150, 'Y', 'N', 'N', 'N', 'N', 'Y', 'N', N'轄免名單用戶' )



/*------------------------------------------------------------------------
	mRoleFunction
---------------------------------------------------------------------------*/
INSERT INTO dbo.mRoleFunction
(
    wRoleRid,
    wCompNo,
    wCageCodeIn,
    wRoleCd,
    wFunctionCd,
    wActionType,
    wStatus,
    wCrtBy,
    wCrtDt,
    wUpdBy,
    wUpdDt
)
VALUES
( 1000000001, 10, '1000000001', 'Administrator', 'EXCLUDEUSER', 'EDIT', 'A', NULL, NULL, NULL, NULL ), 
( 1000000001, 10, '1000000001', 'Administrator', 'EXCLUDEUSER', 'INSERT', 'A', NULL, NULL, NULL, NULL ), 
( 1000000001, 10, '1000000001', 'Administrator', 'EXCLUDEUSER', 'MENU', 'A', NULL, NULL, NULL, NULL ), 
( 1000000001, 10, '1000000001', 'Administrator', 'EXCLUDEUSER', 'RESET', 'A', NULL, NULL, NULL, NULL ), 
( 1000000001, 10, '1000000001', 'Administrator', 'EXCLUDEUSER', 'SEARCH', 'A', NULL, NULL, NULL, NULL ), 
( 1000000001, 10, '1000000001', 'Administrator', 'EXCLUDEUSER', 'UPDATE', 'A', NULL, NULL, NULL, NULL )
