-- mCompanyLineGrp
	select * from mCompanyLineGrp where wLineGrp In ('VYZ')
	/* Other Line
		INSERT INTO dbo.mCompanyLineGrp
				( wCompNo ,
					wLineGrp ,
					wEffectYearMth ,
					wExpireYearMth ,
					wSettleExcludeLineGrp ,
					wSettleSetCopyTo ,
					wInstantComm ,
					wHaveCounter ,
					wCounterExcludeLineGrp ,
					wSwitchSiteTo ,
					wLineGrpCompCName ,
					wPlaceExcludeLineGrp ,
					wLineGrpCompEName ,
					wIsTelbSite
				)
		VALUES  ( 16 , -- wCompNo - int
					N'VYZ' , -- wLineGrp - nvarchar(10)
					'201606' , -- wEffectYearMth - varchar(6)
					'' , -- wExpireYearMth - varchar(6)
					N'' , -- wSettleExcludeLineGrp - nvarchar(40)
					'' , -- wSettleSetCopyTo - varchar(100)
					0 , -- wInstantComm - numeric
					-1 , -- wHaveCounter - smallint
					N'' , -- wCounterExcludeLineGrp - nvarchar(20)
					'-1' , -- wSwitchSiteTo - varchar(40)
					N'MGM太陽城VYZ' , -- wLineGrpCompCName - nvarchar(40)
					N'' , -- wPlaceExcludeLineGrp - nvarchar(20)
					N'MGM Suncity VYZ' , -- wLineGrpCompEName - nvarchar(50)
					'N'  -- wIsTelbSite - char(1)
				)
	*/
-----------------------------------------------------------------------
-- mLookup, mDept	
	Select * from mLookUp Where wType ='DEPT' And wUserLineGrp In ('VYZ')
	/*
		INSERT INTO dbo.mLookUp
				( wType ,
				  wCode ,
				  wSeqNo ,
				  wTitle ,
				  wDescr ,
				  wActive ,
				  wUpdBy ,
				  wUpdDt ,
				  wUserLineGrp ,
				  wParentCode ,
				  wCanEdit ,
				  wCanSelect
				)
		VALUES  ( 'DEPT' , -- wType - varchar(15)
				  'IT' , -- wCode - varchar(30)
				  1 , -- wSeqNo - smallint
				  N'I.T' , -- wTitle - nvarchar(50)
				  N'' , -- wDescr - nvarchar(500)
				  'Y' , -- wActive - char(1)
				  1000000000 , -- wUpdBy - bigint
				  SYSDATETIME() , -- wUpdDt - datetime2
				  N'VYZ' , -- wUserLineGrp - nvarchar(10)
				  null , -- wParentCode - varchar(15)
				  'N' , -- wCanEdit - char(1)
				  'Y'  -- wCanSelect - char(1)
				)
		------
		INSERT INTO dbo.mLookUp
				( wType ,
				  wCode ,
				  wSeqNo ,
				  wTitle ,
				  wDescr ,
				  wActive ,
				  wUpdBy ,
				  wUpdDt ,
				  wUserLineGrp ,
				  wParentCode ,
				  wCanEdit ,
				  wCanSelect
				)
		VALUES  ( 'DEPT' , -- wType - varchar(15)
				  'CAGE' , -- wCode - varchar(30)
				  2 , -- wSeqNo - smallint
				  N'賬房' , -- wTitle - nvarchar(50)
				  N'' , -- wDescr - nvarchar(500)
				  'Y' , -- wActive - char(1)
				  1000000000 , -- wUpdBy - bigint
				  SYSDATETIME() , -- wUpdDt - datetime2
				  N'VYZ' , -- wUserLineGrp - nvarchar(10)
				  null , -- wParentCode - varchar(15)
				  'N' , -- wCanEdit - char(1)
				  'Y'  -- wCanSelect - char(1)
				)	
	*/
	select * from mDepartment Where wUserLineGrp In ('VYZ')	
	/*
		INSERT INTO dbo.mDepartment
		        ( wCode ,
		          wCName ,
		          wEName ,
		          wDescr ,
		          wCreateDate ,
		          wActive ,
		          wUpdBy ,
		          wUpdDt ,
		          wUserLineGrp ,
		          wSeqNo
		        )
		VALUES  ( 'IT', -- wCode - varchar(30)
		          N'I.T部' , -- wCName - nvarchar(50)
		          N'I.T' , -- wEName - nvarchar(100)
		          N'' , -- wDescr - nvarchar(500)
		          SYSDATETIME() , -- wCreateDate - datetime2
		          'A' , -- wActive - char(1)
		          1000000000 , -- wUpdBy - bigint
		          SYSDATETIME() , -- wUpdDt - datetime2
		          N'VYZ' , -- wUserLineGrp - nvarchar(10)
		          1  -- wSeqNo - smallint
		        )
		-----
		INSERT INTO dbo.mDepartment
		        ( wCode ,
		          wCName ,
		          wEName ,
		          wDescr ,
		          wCreateDate ,
		          wActive ,
		          wUpdBy ,
		          wUpdDt ,
		          wUserLineGrp ,
		          wSeqNo
		        )
		VALUES  ( 'CAGE', -- wCode - varchar(30)
		          N'賬房' , -- wCName - nvarchar(50)
		          N'CAGE' , -- wEName - nvarchar(100)
		          N'' , -- wDescr - nvarchar(500)
		          SYSDATETIME() , -- wCreateDate - datetime2
		          'A' , -- wActive - char(1)
		          1000000000 , -- wUpdBy - bigint
		          SYSDATETIME() , -- wUpdDt - datetime2
		          N'VYZ' , -- wUserLineGrp - nvarchar(10)
		          2  -- wSeqNo - smallint
		        )
	*/
-----------------------------------------------------------------------
-- mRole
	Select * from mRole Where wLineGrp In ('VYZ')
	/*
		Declare @sRowID BIGINT, @sRecCount INT, @sRuningIndex INT = 1
		SELECT wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), RowID as wRecRID 
			INTO #sDataSet
			FROM mRole Where wLineGrp ='V' And wRoleCD='AdministratorV'
		SELECT @sRecCount = COUNT(*) FROM #sDataSet
		WHILE @sRuningIndex <= @sRecCount BEGIN
			EXEC spa.GetRowId 10, 'mRole', @sRowID OUTPUT
			----
			INSERT INTO dbo.mRole
				( RowID ,
				  wCompNo ,
				  wCageCodeIn ,
				  wRoleCd ,
				  wTitle ,
				  wLineGrp ,
				  wCrtBy ,
				  wCrtDt ,
				  wUpdBy ,
				  wUpdDt ,
				  wCheckActionMode
				)
			SELECT  @sRowID , -- RowID - bigint
					  16 , -- wCompNo - int
					  '1600000001' , -- wCageCodeIn - varchar(14)
					  'AdminVYZ' , -- wRoleCd - varchar(15)
					  N'Admin VYZ' , -- wTitle - nvarchar(50)
					  N'VYZ' , -- wLineGrp - nvarchar(10)
					  1000000000 , -- wCrtBy - bigint
					  SYSDATETIME() , -- wCrtDt - datetime2
					  1000000000 , -- wUpdBy - bigint
					  SYSDATETIME() , -- wUpdDt - datetime2
					  ''  -- wCheckActionMode - char(1)
			FROM mRole r 
			INNER JOIN #sDataSet d ON d.wRecRID = r.RowID
			WHERE d.wRowNum = @sRuningIndex;
			SET @sRuningIndex = @sRuningIndex + 1;
		END       
		------
		Declare @sRowID BIGINT, @sRecCount INT, @sRuningIndex INT = 1
		SELECT wRowNum = ROW_NUMBER() OVER(ORDER BY RowID), RowID as wRecRID 
			INTO #sDataSet
			FROM mRole Where wLineGrp ='V' And wRoleCD='AdministratorV'
		SELECT @sRecCount = COUNT(*) FROM #sDataSet
		WHILE @sRuningIndex <= @sRecCount BEGIN
			EXEC spa.GetRowId 10, 'mRole', @sRowID OUTPUT
			----
			INSERT INTO dbo.mRole
				( RowID ,
				  wCompNo ,
				  wCageCodeIn ,
				  wRoleCd ,
				  wTitle ,
				  wLineGrp ,
				  wCrtBy ,
				  wCrtDt ,
				  wUpdBy ,
				  wUpdDt ,
				  wCheckActionMode
				)
			SELECT  @sRowID , -- RowID - bigint
					  16 , -- wCompNo - int
					  '1600000001' , -- wCageCodeIn - varchar(14)
					  'CageVYZ' , -- wRoleCd - varchar(15)
					  N'Cage VYZ' , -- wTitle - nvarchar(50)
					  N'VYZ' , -- wLineGrp - nvarchar(10)
					  1000000000 , -- wCrtBy - bigint
					  SYSDATETIME() , -- wCrtDt - datetime2
					  1000000000 , -- wUpdBy - bigint
					  SYSDATETIME() , -- wUpdDt - datetime2
					  ''  -- wCheckActionMode - char(1)
			FROM mRole r 
			INNER JOIN #sDataSet d ON d.wRecRID = r.RowID
			WHERE d.wRowNum = @sRuningIndex;
			SET @sRuningIndex = @sRuningIndex + 1;
		END       
	*/ 
	SELECT rp.* FROM mRoleProg rp INNER JOIN mRole r ON r.RowID = rp.wRoleRid WHERE r.wLineGrp ='VYZ' Order by wRoleCd
	/*
		DECLARE @sRoleRID BIGINT
		SELECT @sRoleRID = RowID from mRole Where wLineGrp In ('VYZ') AND wRoleCD In ('AdminVYZ')
		insert INTO dbo.mRoleProg
				( wRoleRid ,
				  wCompNo ,
				  wCageCodeIn ,
				  wRoleCd ,
				  wProgCd ,
				  wAdd ,
				  wUpd ,
				  wDel ,
				  wExp ,
				  wPnt ,
				  wCrtBy ,
				  wCrtDt ,
				  wUpdBy ,
				  wUpdDt
				)
		SELECT  @sRoleRID , -- wRoleRid - bigint
				  rp.wCompNo , -- wCompNo - int
				  rp.wCageCodeIn , -- wCageCodeIn - varchar(14)
				  'AdminVYZ' , -- wRoleCd - varchar(15)
				  rp.wProgCd , -- wProgCd - varchar(30)
				  rp.wAdd , -- wAdd - varchar(2)
				  rp.wUpd , -- wUpd - varchar(2)
				  rp.wDel , -- wDel - varchar(2)
				  rp.wExp , -- wExp - varchar(2)
				  rp.wPnt , -- wPnt - varchar(2)
				  1000000000 , -- wCrtBy - bigint
				  SYSDATETIME() , -- wCrtDt - datetime
				  1000000000 , -- wUpdBy - bigint
				  SYSDATETIME()  -- wUpdDt - datetime
			FROM mRoleProg rp
			INNER JOIN mRole r ON r.RowID = rp.wRoleRid
			WHERE r.wLineGrp ='V' And r.wRoleCD='AdministratorV'
		------
		DECLARE @sRoleRID BIGINT
		SELECT @sRoleRID = RowID from mRole Where wLineGrp In ('VYZ') AND wRoleCD In ('CageVYZ')
		insert INTO dbo.mRoleProg
				( wRoleRid ,
				  wCompNo ,
				  wCageCodeIn ,
				  wRoleCd ,
				  wProgCd ,
				  wAdd ,
				  wUpd ,
				  wDel ,
				  wExp ,
				  wPnt ,
				  wCrtBy ,
				  wCrtDt ,
				  wUpdBy ,
				  wUpdDt
				)
		SELECT  @sRoleRID , -- wRoleRid - bigint
				  rp.wCompNo , -- wCompNo - int
				  rp.wCageCodeIn , -- wCageCodeIn - varchar(14)
				  'CageVYZ' , -- wRoleCd - varchar(15)
				  rp.wProgCd , -- wProgCd - varchar(30)
				  N'N' , -- wAdd - varchar(2)
				  N'N' , -- wUpd - varchar(2)
				  N'N' , -- wDel - varchar(2)
				  N'N' , -- wExp - varchar(2)
				  N'N' , -- wPnt - varchar(2)
				  1000000000 , -- wCrtBy - bigint
				  SYSDATETIME() , -- wCrtDt - datetime
				  1000000000 , -- wUpdBy - bigint
				  SYSDATETIME()  -- wUpdDt - datetime
			FROM mRoleProg rp
			INNER JOIN mRole r ON r.RowID = rp.wRoleRid
			WHERE r.wLineGrp ='V' And r.wRoleCD='AdministratorV'
	*/
-----------------------------------------------------------------------
-- mUsr
	Select * from mUsr Where wLineGrp In ('VYZ')
	/* 
		Declare @sRowID BIGINT
		EXEC spa.GetRowId 10, 'mUsr', @sRowID OUTPUT
		INSERT INTO dbo.mUsr
				( RowID ,
				  wCompNo ,
				  wCageCodeIn ,
				  wUsrId ,
				  wPass ,
				  wRoleCd ,
				  wTitle ,
				  wCName ,
				  wName ,
				  wEmail ,
				  wLineGrp ,
				  wStatus ,
				  wLstLogin ,
				  wLstFailed ,
				  wFailCnt ,
				  wCrtBy ,
				  wCrtDt ,
				  wUpdBy ,
				  wUpdDt ,
				  wTerminationDate ,
				  wActionCode ,
				  wDept ,
				  wSysLang ,
				  wACExpiryDate ,
				  wPwdExpiryDate ,
				  wStaffSMS ,
				  wDomain ,
				  wUserDefActionCode ,
				  wStaffCardActionCode ,
				  wCardActCodeCrtDt ,
				  wCheckActionMode ,
				  wSMSOption ,
				  wSMSTel ,
				  wPrivateTel ,
				  wAutoCheck
				)
		VALUES  ( @sRowID , -- RowID - bigint
				  16 , -- wCompNo - int
				  '1600000001' , -- wCageCodeIn - varchar(14)
				  'adminvyz' , -- wUsrId - varchar(15)
				  'jr1IR3PSSWebnxjrgDbzd20wO3Q=' , -- wPass - varchar(64)
				  'AdminVYZ' , -- wRoleCd - varchar(15)
				  N'' , -- wTitle - nvarchar(50)
				  N'Admin VYZ' , -- wCName - nvarchar(30)
				  N'' , -- wName - nvarchar(40)
				  N'' , -- wEmail - nvarchar(100)
				  N'VYZ' , -- wLineGrp - nvarchar(10)
				  'ACTIVE' , -- wStatus - varchar(10)
				  null , -- wLstLogin - datetime2
				  null , -- wLstFailed - datetime2
				  0 , -- wFailCnt - smallint
				  1000000000 , -- wCrtBy - bigint
				  SYSDATETIME() , -- wCrtDt - datetime2
				  1000000000 , -- wUpdBy - bigint
				  SYSDATETIME() , -- wUpdDt - datetime2
				  null , -- wTerminationDate - date
				  'sfloBqXBGUUnYfZgAhP/EQ==' , -- wActionCode - varchar(64)
				  'IT' , -- wDept - varchar(15)
				  'zh-TW' , -- wSysLang - varchar(20)
				  GETDATE() , -- wACExpiryDate - date
				  null , -- wPwdExpiryDate - date
				  '' , -- wStaffSMS - varchar(15)
				  '' , -- wDomain - varchar(50)
				  '' , -- wUserDefActionCode - varchar(64)
				  '' , -- wStaffCardActionCode - varchar(64)
				  null , -- wCardActCodeCrtDt - datetime2
				  '' , -- wCheckActionMode - char(1)
				  '' , -- wSMSOption - char(1)
				  '' , -- wSMSTel - varchar(200)
				  '' , -- wPrivateTel - varchar(200)
				  'N'  -- wAutoCheck - char(1)
				)
		---------------------------------
		Declare @sRowID BIGINT
		EXEC spa.GetRowId 10, 'mUsr', @sRowID OUTPUT
		INSERT INTO dbo.mUsr
				( RowID ,
				  wCompNo ,
				  wCageCodeIn ,
				  wUsrId ,
				  wPass ,
				  wRoleCd ,
				  wTitle ,
				  wCName ,
				  wName ,
				  wEmail ,
				  wLineGrp ,
				  wStatus ,
				  wLstLogin ,
				  wLstFailed ,
				  wFailCnt ,
				  wCrtBy ,
				  wCrtDt ,
				  wUpdBy ,
				  wUpdDt ,
				  wTerminationDate ,
				  wActionCode ,
				  wDept ,
				  wSysLang ,
				  wACExpiryDate ,
				  wPwdExpiryDate ,
				  wStaffSMS ,
				  wDomain ,
				  wUserDefActionCode ,
				  wStaffCardActionCode ,
				  wCardActCodeCrtDt ,
				  wCheckActionMode ,
				  wSMSOption ,
				  wSMSTel ,
				  wPrivateTel ,
				  wAutoCheck
				)
		VALUES  ( @sRowID , -- RowID - bigint
				  16 , -- wCompNo - int
				  '1600000001' , -- wCageCodeIn - varchar(14)
				  'cagevyz' , -- wUsrId - varchar(15)
				  'jr1IR3PSSWebnxjrgDbzd20wO3Q=' , -- wPass - varchar(64)
				  'CageVYZ' , -- wRoleCd - varchar(15)
				  N'' , -- wTitle - nvarchar(50)
				  N'Cage VYZ' , -- wCName - nvarchar(30)
				  N'' , -- wName - nvarchar(40)
				  N'' , -- wEmail - nvarchar(100)
				  N'VYZ' , -- wLineGrp - nvarchar(10)
				  'ACTIVE' , -- wStatus - varchar(10)
				  null , -- wLstLogin - datetime2
				  null , -- wLstFailed - datetime2
				  0 , -- wFailCnt - smallint
				  1000000000 , -- wCrtBy - bigint
				  SYSDATETIME() , -- wCrtDt - datetime2
				  1000000000 , -- wUpdBy - bigint
				  SYSDATETIME() , -- wUpdDt - datetime2
				  null , -- wTerminationDate - date
				  'sfloBqXBGUUnYfZgAhP/EQ==' , -- wActionCode - varchar(64)
				  'CAGE' , -- wDept - varchar(15)
				  'zh-TW' , -- wSysLang - varchar(20)
				  GETDATE() , -- wACExpiryDate - date
				  null , -- wPwdExpiryDate - date
				  '' , -- wStaffSMS - varchar(15)
				  '' , -- wDomain - varchar(50)
				  '' , -- wUserDefActionCode - varchar(64)
				  '' , -- wStaffCardActionCode - varchar(64)
				  null , -- wCardActCodeCrtDt - datetime2
				  '' , -- wCheckActionMode - char(1)
				  '' , -- wSMSOption - char(1)
				  '' , -- wSMSTel - varchar(200)
				  '' , -- wPrivateTel - varchar(200)
				  'N'  -- wAutoCheck - char(1)
				)
	*/	
-----------------------------------------------------------------------
-- mAgent
	Select a.wViewGrp, a.wAgentLevel, * from magent a
		Where wAgentCodeIn In 
		(select wAgentCodeIn from magentlevel where wExpireYearMth='' 
			and wLvlAgentCodeIn In (select a.RowID from magent a where wtype ='agent' and wlinegrp='V' and wShareGrp='VYZ' And wAgentLevel=2))
	Order by a.wAgentLevel
	/*
		UPDATE a SET wViewGrp='VYZ' 
		FROM magent a
		Where wAgentCodeIn In 
			(select wAgentCodeIn from magentlevel where wExpireYearMth='' 
				and wLvlAgentCodeIn In (select a.RowID from magent a where wtype ='agent' and wlinegrp='V' and wShareGrp='VYZ' And wAgentLevel=2))
	*/
-----------------------------------------------------------------------
-- mSysTable
	select * from msystable where witemCode='SUPER_ROLE'
	/*
		Update s set wValue=wValue+N'AdminVYZ|' from msystable s where witemCode='SUPER_ROLE'
	*/
