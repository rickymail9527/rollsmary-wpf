--2015.07.20 之前的InitSQL Copy to zData/InitSQL2015_07_20
--下面加的Script(mFunction)是在這個Script的基礎上作出的修改  \zData\script_mFunction2015_07_20_v2db.sql

 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('ROLLINGDAILY','OTHERS','RollsMary.Others.View.RollingDailyView', 'SMS','A','RollsMary.Others.dll',
		   '2','N','N','N', 'N','N','N' )
--FOREIGNTOURLST
 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('FOREIGNTOURLST','FOREIGN','RollsMary.Foreign.View.ForeignTourLstView', 'MENU','A','RollsMary.Foreign.dll',
		   '2','N','N','N', 'N','N','N' )

 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('FOREIGNTOURLST','FOREIGN','RollsMary.Foreign.View.ForeignTourLstView', 'INSERT','A','RollsMary.Foreign.dll',
		   '2','N','N','N', 'N','N','N' )

 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('FOREIGNTOURLST','FOREIGN','RollsMary.Foreign.View.ForeignTourLstView', 'SEARCH','A','RollsMary.Foreign.dll',
		   '2','N','N','N', 'N','N','N' )

 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('FOREIGNTOURLST','FOREIGN','RollsMary.Foreign.View.ForeignTourLstView', 'EDIT','A','RollsMary.Foreign.dll',
		   '2','N','N','N', 'N','N','N' )

 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('FOREIGNTOURLST','FOREIGN','RollsMary.Foreign.View.ForeignTourLstView', 'RESET','A','RollsMary.Foreign.dll',
		   '2','N','N','N', 'N','N','N' )

--Settlement

--月結-->贈送積分管理 INSERT SEARCH EDIT
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('BONUSPOINTSLST','SETTLEMENT','RollsMary.Settlement.View.BonusPointsLstView', 'MENU','A','RollsMary.Settlement.dll',
		   '2','N','N','N', 'N','N','N' )

 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('BONUSPOINTSLST','SETTLEMENT','RollsMary.Settlement.View.BonusPointsLstView', 'INSERT','A','RollsMary.Settlement.dll',
		   '2','N','N','N', 'N','N','N' )

 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('BONUSPOINTSLST','SETTLEMENT','RollsMary.Settlement.View.BonusPointsLstView', 'SEARCH','A','RollsMary.Settlement.dll',
		   '2','N','N','N', 'N','N','N' )

 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('BONUSPOINTSLST','SETTLEMENT','RollsMary.Settlement.View.BonusPointsLstView', 'EDIT','A','RollsMary.Settlement.dll',
		   '2','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('BONUSPOINTSDTL','BONUSPOINTSLST','RollsMary.Agent.View.BonusPointsDtlView', 'UPDATE','A','RollsMary.Settlement.dll',
		   '1','Y','N','N','N','N','N' )

--FOREIGNTOUR
 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('FOREIGNTOUR','FOREIGNTOURLST','RollsMary.Foreign.View.ForeignTourView', 'INSERT','A','RollsMary.Foreign.dll',
		   '2','N','N','N', 'N','N','N' )

 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('FOREIGNTOUR','FOREIGNTOURLST','RollsMary.Foreign.View.ForeignTourView', 'EDIT','A','RollsMary.Foreign.dll',
		   '2','N','N','N', 'N','N','N' )

 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('FOREIGNTOUR','FOREIGNTOURLST','RollsMary.Foreign.View.ForeignTourView', 'UPDATE','A','RollsMary.Foreign.dll',
		   '2','N','N','N', 'N','N','N' )
--FOREIGNTOURDTL
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('FOREIGNTOURDTL','FOREIGNTOUR','RollsMary.Foreign.View.ForeignTourView', 'DELETE','A','RollsMary.Foreign.dll',
		   '2','N','N','N', 'N','N','N' )

 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('FOREIGNTOURDTL','FOREIGNTOUR','RollsMary.Foreign.View.ForeignTourView', 'UPDATE','A','RollsMary.Foreign.dll',
		   '2','N','N','N', 'N','N','N' )


	--海外賭場管理
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
        ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
    VALUES('FOREIGNGAMESITELST','FOREIGN','RollsMary.Foreign.View.ForeignGameSiteLstView', 'MENU','A','RollsMary.Foreign.dll',
		'2','N','N','N', 'N','N','N' )

 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('FOREIGNGAMESITELST','FOREIGN','RollsMary.Foreign.View.ForeignGameSiteLstView', 'INSERT','A','RollsMary.Foreign.dll',
		   '2','N','N','N', 'N','N','N' )

 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('FOREIGNGAMESITELST','FOREIGN','RollsMary.Foreign.View.ForeignGameSiteLstView', 'SEARCH','A','RollsMary.Foreign.dll',
		   '2','N','N','N', 'N','N','N' )

 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('FOREIGNGAMESITELST','FOREIGN','RollsMary.Foreign.View.ForeignGameSiteLstView', 'EDIT','A','RollsMary.Foreign.dll',
		   '2','N','N','N', 'N','N','N' )

 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('FOREIGNGAMESITELST','FOREIGN','RollsMary.Foreign.View.ForeignGameSiteLstView', 'RESET','A','RollsMary.Foreign.dll',
		   '2','N','N','N', 'N','N','N' )

--ForeignGameSiteView
 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('FOREIGNGAMESITE','FOREIGNGAMESITELST','RollsMary.Foreign.View.ForeignGameSiteView', 'INSERT','A','RollsMary.Foreign.dll',
		   '2','N','N','N', 'N','N','N' )

 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('FOREIGNGAMESITE','FOREIGNGAMESITELST','RollsMary.Foreign.View.ForeignGameSiteView', 'EDIT','A','RollsMary.Foreign.dll',
		   '2','N','N','N', 'N','N','N' )

 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('FOREIGNGAMESITE','FOREIGNGAMESITELST','RollsMary.Foreign.View.ForeignGameSiteView', 'UPDATE','A','RollsMary.Foreign.dll',
		   '2','N','N','N', 'N','N','N' )

--FOREIGNTOURDTL
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('FOREIGNGAMESITEDTL','FOREIGNGAMESITE','RollsMary.Foreign.View.ForeignGameSiteDtlView', 'DELETE','A','RollsMary.Foreign.dll',
		   '2','N','N','N', 'N','N','N' )

 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('FOREIGNGAMESITEDTL','FOREIGNGAMESITE','RollsMary.Foreign.View.ForeignGameSiteDtlView', 'UPDATE','A','RollsMary.Foreign.dll',
		   '2','N','N','N', 'N','N','N' )
--Profile
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('PROFILE','MAINWINDOW','RollsMary.Foreign.View.ProfileView', 'UPDATE','A','RollsMary.Core.dll',
		   '2','Y','N','N', 'N','N','N' )

-- 月结 赠送积分批额

INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard],
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
	VALUES (N'BONUSPOINTSWORKLST', 'SETTLEMENT', 'RollsMary.Settlement.View.BonusPointsWorkLstView', 'MENU', 'A', 'RollsMary.Settlement.dll', 2, 'N', 'N', 'N', 'N', 'N', 'N');

INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard],
		[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
	VALUES (N'BONUSPOINTSWORKLST', 'SETTLEMENT', 'RollsMary.Settlement.View.BonusPointsWorkLstView', 'EXPORT', 'A', 'RollsMary.Settlement.dll', 2, 'N', 'N', 'N', 'N', 'N', 'N');

INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard],
	[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
	VALUES (N'BONUSPOINTSWORKLST', 'SETTLEMENT', 'RollsMary.Settlement.View.BonusPointsWorkLstView', 'SEARCH', 'A', 'RollsMary.Settlement.dll', 2, 'N', 'N', 'N', 'N', 'N', 'N');

INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard],
	[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
	VALUES (N'BONUSPOINTSWORKLST', 'SETTLEMENT', 'RollsMary.Settlement.View.BonusPointsWorkLstView', 'INSERT', 'A', 'RollsMary.Settlement.dll', 2, 'N', 'N', 'N', 'N', 'N', 'N');

INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard],
	[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
	VALUES (N'BONUSPOINTSWORKLST', 'SETTLEMENT', 'RollsMary.Settlement.View.BonusPointsWorkLstView', 'UPDATE', 'A', 'RollsMary.Settlement.dll', 2, 'Y', 'N', 'N', 'N', 'N', 'N');

INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard],
	[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
	VALUES (N'BONUSPOINTSLOGDTL', 'SETTLEMENT', 'RollsMary.Settlement.View.BonusPointsLogDtlView', 'UPDATE', 'A', 'RollsMary.Settlement.dll', 1, 'Y', 'N', 'N', 'N', 'N', 'N');

INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard],
	[wChkAuthActionCode], [wChkIVR], [wIsKeepLog]) 
	VALUES (N'BONUSPOINTSAPPROVE', 'SETTLEMENT', 'RollsMary.Settlement.View.BonusPointsApproveView', 'UPDATE', 'A', 'RollsMary.Settlement.dll', 1, 'Y', 'N', 'N', 'N', 'N', 'N');

--Others-->TelbApprovalDtl
 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('TELBAPPROVALDTL','OHTERS','RollsMary.Others.View.TelbApprovalDtlView', 'RESET','A','RollsMary.Others.dll',
		   '1','N','N','N','N','N','N' )
 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('TELBAPPROVALDTL','OHTERS','RollsMary.Others.View.TelbApprovalDtlView', 'PRINT','A','RollsMary.Others.dll',
		   '1','N','N','N','N','N','N' )


-- RoleFunctionItem
INSERT INTO  [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName],
		   [wSort] ,[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard] ,[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('ROLEFUNCTIONITEM','ROLEDTL','RollsMary.Master.View.RoleFunctionItemView','UPDATE','A','RollsMary.Master.dll',
		   '1', 'Y','N','N','N','N','N' );


INSERT INTO  [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName],
		   [wSort] ,[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard] ,[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('ROLEACTIONITEM','ROLEDTL','RollsMary.Master.View.RoleActionItemView','UPDATE','A','RollsMary.Master.dll',
		   '1', 'Y','N','N','N','N','N' );

INSERT INTO  [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName],
		   [wSort] ,[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard] ,[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('ROLEDTL','ROLELST','RollsMary.Master.View.RoleDtlView','SEARCH','A','RollsMary.Master.dll',
		   '1', 'N','N','N','N','N','N' );
		   
INSERT INTO  [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName],
		   [wSort] ,[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard] ,[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('ROLEDTL','ROLELST','RollsMary.Master.View.RoleDtlView','RESET','A','RollsMary.Master.dll',
		   '1', 'N','N','N','N','N','N' );

--借貸提示-SMS 經手人，區分EXPORT
  INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], [wChkAuthActionCode], [wChkIVR], [wIsKeepLog], [wReqAgentLock], [wDesc]) 
  VALUES (N'IOUWARNLST', N'CREDITCONTROL_ROOT', N'RollsMary.Others.View.IOUWarnLstView', N'SMS', N'A', N'RollsMary.Others.dll', 3, N'Y', N'N', N'N', N'N', N'N', N'N', N'N', N'借貸提示')
  INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], [wChkAuthActionCode], [wChkIVR], [wIsKeepLog], [wReqAgentLock], [wDesc]) 
  VALUES (N'IOUWARNLST_Y', N'OTHERS', N'RollsMary.Others.View.IOUWarnLstView', N'SMS', N'A', N'RollsMary.Others.dll', 3, N'Y', N'N', N'N', N'N', N'N', N'N', N'N', null)
  INSERT [dbo].[mFunction] ([wFunctionCd], [wParentCd], [wNamespace], [wActionType], [wStatus], [wDllName], [wSort], [wChkStaffCard], [wChkActionCode], [wChkAuthStaffCard], [wChkAuthActionCode], [wChkIVR], [wIsKeepLog], [wReqAgentLock], [wDesc]) 
  VALUES (N'IOUWARNLST_F', N'OTHERS', N'RollsMary.Others.View.IOUWarnLstView', N'SMS', N'A', N'RollsMary.Others.dll', 3, N'Y', N'N', N'N', N'N', N'N', N'N', N'N', null)


--M息現況報表 加入“單一/下線”
  INSERT INTO mParam(wFunctionCd, wParamName, wLabelName, wParamType, wDesc, wSourceType, wSource, wInputValidation, wIsNull, wInternalRemark, wHasAllOption, wSort)
  VALUES('RIOUPENALTYSTARPT','pShowSubLevel={0}', '' ,'LISTBOX','','APP','RollsMary.Report.Helpers.RptOptionLst.ShowSubLevelRadioLst', null, 'N', N'單一/下線','N',1)

--列印--經手人
INSERT INTO  [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName],
		   [wSort] ,[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard] ,[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('PRINTOUTBASE','BASE','RollsMary.Base.View.PrintOutBaseView','PRINT','A','RollsMary.Base.dll',
		   '1', 'Y','N','N','N','N','N' );
--保存坐標--經手人
INSERT INTO  [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName],
		   [wSort] ,[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard] ,[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('PRINTOUTBASE','BASE','RollsMary.Base.View.PrintOutBaseView','UPDATE','A','RollsMary.Base.dll',
		   '1', 'Y','N','N','N','N','N' );