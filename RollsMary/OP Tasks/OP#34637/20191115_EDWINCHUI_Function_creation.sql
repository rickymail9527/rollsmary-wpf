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
  (   'NON_STANDARD_LOSS_NOTICE', -- wFunctionCd - varchar(40)
      'OTHERS', -- wParentCd - varchar(40)
      '', -- wNamespace - varchar(100)
      'VIEW', -- wActionType - varchar(15)
      'A', -- wStatus - char(1)
      '', -- wDllName - varchar(30)
      1,  -- wSort - int
      'N', -- wChkStaffCard - char(1)
      'N', -- wChkActionCode - char(1)
      'N', -- wChkAuthStaffCard - char(1)
      'N', -- wChkAuthActionCode - char(1)
      'N', -- wChkIVR - char(1)
      'N', -- wIsKeepLog - char(1)
      'N', -- wReqAgentLock - char(1)
      N'' -- wDesc - nvarchar(50)
      ),
	 (   'NON_STANDARD_LOSS_NOTICE', -- wFunctionCd - varchar(40)
      'OTHERS', -- wParentCd - varchar(40)
      '', -- wNamespace - varchar(100)
      'UPDATE', -- wActionType - varchar(15)
      'A', -- wStatus - char(1)
      '', -- wDllName - varchar(30)
      2,  -- wSort - int
      'Y', -- wChkStaffCard - char(1)
      'N', -- wChkActionCode - char(1)
      'N', -- wChkAuthStaffCard - char(1)
      'N', -- wChkAuthActionCode - char(1)
      'N', -- wChkIVR - char(1)
      'N', -- wIsKeepLog - char(1)
      'N', -- wReqAgentLock - char(1)
      N'' -- wDesc - nvarchar(50)
      )