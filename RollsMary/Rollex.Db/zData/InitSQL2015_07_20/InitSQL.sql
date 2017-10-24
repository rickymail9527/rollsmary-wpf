--1.UserList
INSERT INTO  [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName],
		   [wSort] ,[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard] ,[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('USRLST','SYSTEM','RollsMary.Master.View.UsrLstView','MENU','A','RollsMary.Master.dll',
		   '1', 'N','N','N','N','N','N' );
INSERT INTO  [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName],
		   [wSort] ,[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard] ,[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('USRLST','SYSTEM','RollsMary.Master.View.UsrLstView','EDIT','A','RollsMary.Master.dll',
		   '1', 'N','N','N','N','N','N' );
INSERT INTO  [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName],
		   [wSort] ,[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard] ,[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('USRLST','SYSTEM','RollsMary.Master.View.UsrLstView','REFRESH','A','RollsMary.Master.dll',
		   '1', 'N','N','N','N','N','N' );
INSERT INTO  [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName],
		   [wSort] ,[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard] ,[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('USRLST','SYSTEM','RollsMary.Master.View.UsrLstView','SEARCH','A','RollsMary.Master.dll',
		   '1', 'N','N','N','N','N','N' );
INSERT INTO  [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName],
		   [wSort] ,[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard] ,[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('USRLST','SYSTEM','RollsMary.Master.View.UsrLstView','INSERT','A','RollsMary.Master.dll',
		   '1', 'N','N','N','N','N','N' );
--UsrDtl
INSERT INTO  [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName],
		   [wSort] ,[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard] ,[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('USRDTL','USRLST','RollsMary.Master.View.UsrDtlView','UPDATE','A','RollsMary.Master.dll',
		   '1', 'Y','N','N','N','N','N' );
INSERT INTO  [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName],
		   [wSort] ,[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard] ,[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('USRDTL','USRLST','RollsMary.Master.View.UsrDtlView','UPDATE','A','RollsMary.Master.dll',
		   '1', 'Y','N','N','N','N','N' );


--2.系統 > 存款利息管理
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
    VALUES ('INTERESTRATELST','SYSTEM','RollsMary.Master.View.InterestRateLstView','MENU','A','RollsMary.Master.dll',
		   '6','N','N','N','N','N','N' );

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	 VALUES('INTERESTRATELST','SYSTEM','RollsMary.Master.View.InterestRateLstView','EDIT','A','RollsMary.Master.dll',
			'1','N','N','N','N','N','N');
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	 VALUES('INTERESTRATELST','SYSTEM','RollsMary.Master.View.InterestRateLstView','REFRESH','A','RollsMary.Master.dll',
		'1','N','N','N','N','N','N');
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog]) 
	VALUES('INTERESTRATELST','SYSTEM','RollsMary.Master.View.InterestRateLstView','SEARCH','A','RollsMary.Master.dll',
		'1','N','N','N','N','N','N');
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	 VALUES('INTERESTRATELST','SYSTEM','RollsMary.Master.View.InterestRateLstView','INSERT','A','RollsMary.Master.dll',
		'1','N','N','N','N','N','N');
--InterestRateDtl
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	 VALUES('INTERESTRATEDTL','INTERESTRATELST','RollsMary.Master.View.InterestRateDtlView','UPDATE','A','RollsMary.Master.dll',
		'1','Y','N','N','N','N','N');

--3.消費->卡消費管理 --Root
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('EXPENSE','ROOT','RollsMary.Expense','MENU','A','RollsMary.Expense',
		   '1','N','N','N','N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('EXPTRANCARDLST','EXPENSE','RollsMary.Expense.View.ExpTranCardLstView','MENU','A','RollsMary.Expense.dll',
		   '3','N','N','N','N','N','N' )
		   
		--EDIT,REFRESH,SEARCH,INSERT,EXPORT
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('EXPTRANCARDLST','EXPENSE','RollsMary.Expense.View.ExpTranCardLstView','EDIT','A','RollsMary.Expense.dll',
		   '3','N','N','N','N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('EXPTRANCARDLST','EXPENSE','RollsMary.Expense.View.ExpTranCardLstView','REFRESH','A','RollsMary.Expense.dll',
		   '3','N','N','N','N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('EXPTRANCARDLST','EXPENSE','RollsMary.Expense.View.ExpTranCardLstView','SEARCH','A','RollsMary.Expense.dll',
		   '3','N','N','N','N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('EXPTRANCARDLST','EXPENSE','RollsMary.Expense.View.ExpTranCardLstView','INSERT','A','RollsMary.Expense.dll',
		   '3','N','N','N','N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('EXPTRANCARDLST','EXPENSE','RollsMary.Expense.View.ExpTranCardLstView','EXPORT','A','RollsMary.Expense.dll',
		   '3','N','N','N','N','N','N' )

--ExpTranCardDtl -> UPDATE
 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('EXPTRANCARDDTL','EXPTRANCARDLST','RollsMary.Expense.View.ExpTranCardDtlView','UPDATE','A','RollsMary.Expense.dll',
		   '3','Y','N','N','N','N','N' )
 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('EXPTRANCARDDTL','EXPTRANCARDLST','RollsMary.Expense.View.ExpTranCardDtlView','DELETE','A','RollsMary.Expense.dll',
		   '3','Y','N','N','N','N','N' )

--4.消費->欠前消費管理  (List & Dtl在同一個頁面) Expense->ExpTranOtherLst
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES ('EXPTRANOTHERLST','EXPENSE','RollsMary.Expense.View.ExpTranOtherLstView','MENU','A','RollsMary.Expense.dll',
		   '2','N','N','N','N','N','N' )
	--EDIT,REFRESH,SEARCH,INSERT
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES ('EXPTRANOTHERLST','EXPENSE','RollsMary.Expense.View.ExpTranOtherLstView','EDIT','A','RollsMary.Expense.dll',
		   '2','N','N','N','N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES ('EXPTRANOTHERLST','EXPENSE','RollsMary.Expense.View.ExpTranOtherLstView','REFRESH','A','RollsMary.Expense.dll',
		   '2','N','N','N','N','N','N' )
 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES ('EXPTRANOTHERLST','EXPENSE','RollsMary.Expense.View.ExpTranOtherLstView','SEARCH','A','RollsMary.Expense.dll',
		   '2','N','N','N','N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES ('EXPTRANOTHERLST','EXPENSE','RollsMary.Expense.View.ExpTranOtherLstView','INSERT','A','RollsMary.Expense.dll',
		   '2','N','N','N','N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES ('EXPTRANOTHERLST','EXPENSE','RollsMary.Expense.View.ExpTranOtherLstView','DELETE','A','RollsMary.Expense.dll',
		   '2','N','N','N','N','N','N' )

--5.消費->消費管理(List & Dtl在同一個頁面) Expense->ExpTranLst 
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES ('EXPTRANLST','EXPENSE','RollsMary.Expense.View.ExpTranLstView','MENU','A','RollsMary.Expense.dll',
		   '1','N','N','N','N','N','N' )
	--EDIT,REFRESH,SEARCH,INSERT,EXPORT
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES ('EXPTRANLST','EXPENSE','RollsMary.Expense.View.ExpTranLstView','EDIT','A','RollsMary.Expense.dll',
		   '1','N','N','N','N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES ('EXPTRANLST','EXPENSE','RollsMary.Expense.View.ExpTranLstView','REFRESH','A','RollsMary.Expense.dll',
		   '1','N','N','N','N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES ('EXPTRANLST','EXPENSE','RollsMary.Expense.View.ExpTranLstView','SEARCH','A','RollsMary.Expense.dll',
		   '1','N','N','N','N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES ('EXPTRANLST','EXPENSE','RollsMary.Expense.View.ExpTranLstView','INSERT','A','RollsMary.Expense.dll',
		   '1','N','N','N','N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES ('EXPTRANLST','EXPENSE','RollsMary.Expense.View.ExpTranLstView','EXPORT','A','RollsMary.Expense.dll',
		   '1','N','N','N','N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES ('EXPTRANLST','EXPENSE','RollsMary.Expense.View.ExpTranLstView','DELETE','A','RollsMary.Expense.dll',
		   '1','N','N','N','N','N','N' )

--6.戶口資料 > 客人管理 Agent->CustomerLst
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('CUSTOMERLST','AGENT','RollsMary.Agent.View.CustomerLstView', 'MENU','A','RollsMary.Agent.dll',
		   '3','N','N','N', 'N','N','N' )
	--EDIT,REFRESH,SEARCH
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('CUSTOMERLST','AGENT','RollsMary.Agent.View.CustomerLstView', 'EDIT','A','RollsMary.Agent.dll',
		   '3','N','N','N', 'N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('CUSTOMERLST','AGENT','RollsMary.Agent.View.CustomerLstView', 'RESET','A','RollsMary.Agent.dll',
		   '3','N','N','N', 'N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('CUSTOMERLST','AGENT','RollsMary.Agent.View.CustomerLstView', 'SEARCH','A','RollsMary.Agent.dll',
		   '3','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('CUSTOMERMERGERDTL','CUSTOMERLST','RollsMary.Agent.View.CustomerMergerDtlView', 'SEARCH','A','RollsMary.Agent.dll',
		   '3','N','N','N', 'N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('CUSTOMERMERGERDTL','CUSTOMERLST','RollsMary.Agent.View.CustomerMergerDtlView', 'UPDATE','A','RollsMary.Agent.dll',
		   '3','N','N','N', 'N','N','N' )

--CustomerDtl >UPDATE
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('CUSTOMERDTL','CUSTOMERLST','RollsMary.Agent.View.CustomerDtlView', 'UPDATE','A','RollsMary.Agent.dll',
		   '3','Y','N','N', 'N','N','N' );

--7.戶口資料 > 開戶格仔表 Agent->NewAgentCodeLst
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES ('NEWAGENTCODELST','AGENT','RollsMary.Agent.View.NewAgentCodeLstView','MENU','A','RollsMary.Agent.dll',
		   '2','N','N','N','N','N','N' );
 --SEARCH
 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES ('NEWAGENTCODELST','AGENT','RollsMary.Agent.View.NewAgentCodeLstView','SEARCH','A','RollsMary.Agent.dll',
		   '2','N','N','N','N','N','N' );

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES ('NEWAGENTCODELST','AGENT','RollsMary.Agent.View.NewAgentCodeLstView','RESET','A','RollsMary.Agent.dll',
		   '2','N','N','N','N','N','N' );

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES ('NEWAGENTCODELST','AGENT','RollsMary.Agent.View.NewAgentCodeLstView','EXPORT','A','RollsMary.Agent.dll',
		   '2','N','N','N','N','N','N' );

--8.戶口資料 > 戶口備註管理 Agent->AgentRemarkHisLst

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES ('AGENTREMARKHISLST','AGENT','RollsMary.Agent.View.AgentRemarkHisLstView', 'MENU','A','RollsMary.Agent.dll',
		   '5','N','N','N', 'N','N','N' );
	--EDIT,REFRESH,SEARCH,INSERT
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES ('AGENTREMARKHISLST','AGENT','RollsMary.Agent.View.AgentRemarkHisLstView', 'EDIT','A','RollsMary.Agent.dll',
		   '5','N','N','N', 'N','N','N' );
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES ('AGENTREMARKHISLST','AGENT','RollsMary.Agent.View.AgentRemarkHisLstView', 'REFRESH','A','RollsMary.Agent.dll',
		   '5','N','N','N', 'N','N','N' );
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES ('AGENTREMARKHISLST','AGENT','RollsMary.Agent.View.AgentRemarkHisLstView', 'SEARCH','A','RollsMary.Agent.dll',
		   '5','N','N','N', 'N','N','N' );
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES ('AGENTREMARKHISLST','AGENT','RollsMary.Agent.View.AgentRemarkHisLstView', 'INSERT','A','RollsMary.Agent.dll',
		   '5','N','N','N', 'N','N','N' );
	--AgentRemarkHisDtl > UPDATE
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES ('AGENTREMARKHISDTL','AGENTREMARKHISLST','RollsMary.Agent.View.AgentRemarkHisDtlView', 'UPDATE','A','RollsMary.Agent.dll',
		   '5','Y','N','N', 'N','N','N' );

--9.系統 > 用戶管理 > 權限管理  Master->RoleLst 
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES ('ROLELST','SYSTEM','RollsMary.Master.View.RoleLstView', 'MENU','A','RollsMary.Master.dll',
		   '2','N','N','N','N','N','N' );

	--EDIT,REFRESH,SEARCH,INSERT
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES ('ROLELST','SYSTEM','RollsMary.Master.View.RoleLstView', 'EDIT','A','RollsMary.Master.dll',
		   '2','N','N','N','N','N','N' );
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES ('ROLELST','SYSTEM','RollsMary.Master.View.RoleLstView', 'REFRESH','A','RollsMary.Master.dll',
		   '2','N','N','N','N','N','N' );
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES ('ROLELST','SYSTEM','RollsMary.Master.View.RoleLstView', 'SEARCH','A','RollsMary.Master.dll',
		   '2','N','N','N','N','N','N' );
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES ('ROLELST','SYSTEM','RollsMary.Master.View.RoleLstView', 'INSERT','A','RollsMary.Master.dll',
		   '2','N','N','N','N','N','N' );

--RoleDtl > UPDATE
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES ('ROLEDTL','ROLELST','RollsMary.Master.View.RoleDtlView', 'UPDATE','A','RollsMary.Master.dll',
		   '2','Y','N','N','N','N','N' );
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES ('ROLEDTL','ROLELST','RollsMary.Master.View.RoleDtlView', 'DELETE','A','RollsMary.Master.dll',
		   '2','Y','N','N','N','N','N' );

--CurrencyRateDtl
--CurrencyRateDtl
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES ('CURRENCY_RATE_LST','SYSTEM','RollsMary.Master.View.CurrencyRateLstView', 'EDIT','A','RollsMary.Master.dll',
		   '3','N','N','N','N','N','N' );

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES ('CURRENCY_RATE_LST','SYSTEM','RollsMary.Master.View.CurrencyRateLstView', 'INSERT','A','RollsMary.Master.dll',
		   '3','N','N','N','N','N','N' );

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES ('CURRENCY_RATE_LST','SYSTEM','RollsMary.Master.View.CurrencyRateLstView', 'MENU','A','RollsMary.Master.dll',
		   '3','N','N','N','N','N','N' );

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES ('CURRENCY_RATE_LST','SYSTEM','RollsMary.Master.View.CurrencyRateLstView', 'SEARCH','A','RollsMary.Master.dll',
		   '3','N','N','N','N','N','N' );

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES ('CURRENCY_RATE_DTL','CURRENCY_RATE_LST','RollsMary.Master.View.CurrencyRateDtlView', 'UPDATE','A','RollsMary.Master.dll',
		   '3','Y','N','N','N','N','N' );

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES ('CURRENCY_RATE_DTL','CURRENCY_RATE_LST','RollsMary.Master.View.CurrencyRateDtlView', 'DELETE','A','RollsMary.Master.dll',
		   '3','Y','N','N','N','N','N' );

--10.戶口資料 > 戶口列表	Agent->AgentLst
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('AGENTLST','AGENT','RollsMary.Agent.View.AgentLstView', 'MENU','A','RollsMary.Agent.dll',
		   '1','N','N','N','N','N','N' )
--EDIT,REFRESH,SEARCH,INSERT
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('AGENTLST','AGENT','RollsMary.Agent.View.AgentLstView', 'EDIT','A','RollsMary.Agent.dll',
		   '1','N','N','N','N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('AGENTLST','AGENT','RollsMary.Agent.View.AgentLstView', 'REFRESH','A','RollsMary.Agent.dll',
		   '1','N','N','N','N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('AGENTLST','AGENT','RollsMary.Agent.View.AgentLstView', 'SEARCH','A','RollsMary.Agent.dll',
		   '1','N','N','N','N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('AGENTLST','AGENT','RollsMary.Agent.View.AgentLstView', 'INSERT','A','RollsMary.Agent.dll',
		   '1','N','N','N','N','N','N' )
--11.戶口資料 > 戶口列表 > 戶口管理 Agent->AgentDtl
--UPDATE
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('AGENTDTL','AGENTLST','RollsMary.Agent.View.AgentDtlView', 'UPDATE','A','RollsMary.Agent.dll',
		   '1','N','N','N','N','N','N' )

--AgentRoveTranLstView
 --RESET  SEARCH
 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('AGENTROVETRANLST','AGENT','RollsMary.Agent.View.AgentRoveTranLstView', 'MENU','A','RollsMary.Agent.dll',
		   '1','N','N','N','N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('AGENTROVETRANLST','AGENT','RollsMary.Agent.View.AgentRoveTranLstView', 'INSERT','A','RollsMary.Agent.dll',
		   '1','N','N','N','N','N','N' )
 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('AGENTROVETRANLST','AGENT','RollsMary.Agent.View.AgentRoveTranLstView', 'IMPORT','A','RollsMary.Agent.dll',
		   '1','N','N','N','N','N','N' )
 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('AGENTROVETRANLST','AGENT','RollsMary.Agent.View.AgentRoveTranLstView', 'RESET','A','RollsMary.Agent.dll',
		   '1','N','N','N','N','N','N' )
 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('AGENTROVETRANLST','AGENT','RollsMary.Agent.View.AgentRoveTranLstView', 'SEARCH','A','RollsMary.Agent.dll',
		   '1','N','N','N','N','N','N' )

 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('AGENTROVETRANLST','AGENT','RollsMary.Agent.View.AgentRoveTranLstView', 'EDIT','A','RollsMary.Agent.dll',
		   '1','N','N','N','N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('AGENTROVETRANDTL','AGENT','RollsMary.Agent.View.AgentRoveTranDtlView', 'UPDATE','A','RollsMary.Agent.dll',
		   '1','N','N','N','N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('AGENTROVETRANDTL','AGENT','RollsMary.Agent.View.AgentRoveTranDtlView', 'DELETE','A','RollsMary.Agent.dll',
		   '1','N','N','N','N','N','N' )
 --AgentRoveLstView  
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('AGENTROVELST','AGENT','RollsMary.Agent.View.AgentRoveLstView', 'MENU','A','RollsMary.Agent.dll',
		   '1','N','N','N','N','N','N' )
 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('AGENTROVELST','AGENT','RollsMary.Agent.View.AgentRoveLstView', 'INSERT','A','RollsMary.Agent.dll',
		   '1','N','N','N','N','N','N' )

 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('AGENTROVELST','AGENT','RollsMary.Agent.View.AgentRoveLstView', 'EDIT','A','RollsMary.Agent.dll',
		   '1','N','N','N','N','N','N' )

 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('AGENTROVELST','AGENT','RollsMary.Agent.View.AgentRoveLstView', 'SEARCH','A','RollsMary.Agent.dll',
		   '1','N','N','N','N','N','N' )

--RESET
 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('AGENTROVELST','AGENT','RollsMary.Agent.View.AgentRoveLstView', 'RESET','A','RollsMary.Agent.dll',
		   '1','N','N','N','N','N','N' )

 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('AGENTROVEDTL','AGENT','RollsMary.Agent.View.AgentRoveDtlView', 'UPDATE','A','RollsMary.Agent.dll',
		   '1','N','N','N','N','N','N' )
 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('AGENTROVEDTL','AGENT','RollsMary.Agent.View.AgentRoveDtlView', 'DELETE','A','RollsMary.Agent.dll',
		   '1','N','N','N','N','N','N' )
--ImportRove
 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('IMPORTROVE','AGENT','RollsMary.Agent.View.ImportRoveView', 'IMPORT','A','RollsMary.Agent.dll',
		   '1','N','N','N','N','N','N' )

--Rove Customer
--.戶口資料 > 客人管理（巨額） Agent->RoveCustomerLst
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('ROVECUSTOMERLST','AGENT','RollsMary.Agent.View.CustomerLstView', 'MENU','A','RollsMary.Agent.dll',
		   '3','N','N','N', 'N','N','N' )
	--EDIT,REFRESH,SEARCH,INSERT
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('ROVECUSTOMERLST','AGENT','RollsMary.Agent.View.CustomerLstView', 'EDIT','A','RollsMary.Agent.dll',
		   '3','N','N','N', 'N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('ROVECUSTOMERLST','AGENT','RollsMary.Agent.View.CustomerLstView', 'RESET','A','RollsMary.Agent.dll',
		   '3','N','N','N', 'N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('ROVECUSTOMERLST','AGENT','RollsMary.Agent.View.CustomerLstView', 'SEARCH','A','RollsMary.Agent.dll',
		   '3','N','N','N', 'N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('ROVECUSTOMERLST','AGENT','RollsMary.Agent.View.CustomerLstView', 'INSERT','A','RollsMary.Agent.dll',
		   '3','N','N','N', 'N','N','N' )
--RoveCustomerDtl >UPDATE
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('ROVECUSTOMERDTL','ROVECUSTOMERLST','RollsMary.Agent.View.CustomerDtlView', 'UPDATE','A','RollsMary.Agent.dll',
		   '3','Y','N','N', 'N','N','N' );

--DeviceLst
      --REFRESH,SEARCH,INSERT
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('DEVICELST','SYSTEM','RollsMary.Master.View.DeviceLstView', 'MENU','A','RollsMary.Master.dll',
		   '20','N','N','N', 'N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('DEVICELST','SYSTEM','RollsMary.Master.View.DeviceLstView', 'REFRESH','A','RollsMary.Master.dll',
		   '20','N','N','N', 'N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('DEVICELST','SYSTEM','RollsMary.Master.View.DeviceLstView', 'SEARCH','A','RollsMary.Master.dll',
		   '20','N','N','N', 'N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('DEVICELST','SYSTEM','RollsMary.Master.View.DeviceLstView', 'INSERT','A','RollsMary.Master.dll',
		   '20','N','N','N', 'N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('DEVICELST','SYSTEM','RollsMary.Master.View.DeviceLstView', 'EDIT','A','RollsMary.Master.dll',
		   '20','N','N','N', 'N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('DEVICELST','SYSTEM','RollsMary.Master.View.DeviceLstView', 'DELETE','A','RollsMary.Master.dll',
		   '20','Y','N','N', 'N','N','N' )
--DeviceDtl
	--EDIT
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('DEVICEDTL','DEVICELST','RollsMary.Master.View.DeviceDtlView', 'EDIT','A','RollsMary.Master.dll',
		   '20','N','N','N', 'N','N','N' )

		   INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('DEVICEDTL','DEVICELST','RollsMary.Master.View.DeviceDtlView', 'UPDATE','A','RollsMary.Master.dll',
		   '20','N','N','N', 'N','N','N' )

--COUNTERBAL
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('COUNTERBAL','ROLLING','RollsMary.Rolling.View.CounterBalView', 'MENU','A','RollsMary.Rolling.dll',
		   '20','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('COUNTERBAL','ROLLING','RollsMary.Rolling.View.CounterBalView', 'SEARCH','A','RollsMary.Rolling.dll',
		   '20','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('COUNTERBAL','ROLLING','RollsMary.Rolling.View.CounterBalView', 'UPDATE','A','RollsMary.Rolling.dll',
		   '20','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('COUNTERBAL','ROLLING','RollsMary.Rolling.View.CounterBalView', 'PRINT','A','RollsMary.Rolling.dll',
		   '20','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('COUNTERBAL','ROLLING','RollsMary.Rolling.View.CounterBalView', 'EXPORT','A','RollsMary.Rolling.dll',
		   '20','N','N','N', 'N','N','N' )

 --EDIT
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('COUNTERBAL','ROLLING','RollsMary.Rolling.View.CounterBalView', 'EDIT','A','RollsMary.Rolling.dll',
		   '20','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('REMOTEOPERATIONLST','ROLLING','RollsMary.Rolling.View.RemoteOperationLst', 'INSERT','A','RollsMary.Rolling.dll',
		   '20','N','N','N', 'N','N','N' )

--COUNTERBAL_B
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('COUNTERBAL_B','BPLAY_ROOT','RollsMary.Rolling.View.CounterBalView', 'MENU','A','RollsMary.Rolling.dll',
		   '3','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('COUNTERBAL_B','BPLAY_ROOT','RollsMary.Rolling.View.CounterBalView', 'SEARCH','A','RollsMary.Rolling.dll',
		   '3','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('COUNTERBAL_B','BPLAY_ROOT','RollsMary.Rolling.View.CounterBalView', 'UPDATE','A','RollsMary.Rolling.dll',
		   '3','Y','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('COUNTERBAL_B','BPLAY_ROOT','RollsMary.Rolling.View.CounterBalView', 'PRINT','A','RollsMary.Rolling.dll',
		   '3','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('COUNTERBAL_B','BPLAY_ROOT','RollsMary.Rolling.View.CounterBalView', 'EXPORT','A','RollsMary.Rolling.dll',
		   '3','N','N','N', 'N','N','N' )

 --EDIT
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('COUNTERBAL_B','BPLAY_ROOT','RollsMary.Rolling.View.CounterBalView', 'EDIT','A','RollsMary.Rolling.dll',
		   '3','N','N','N', 'N','N','N' )


--OperationCounterBal
    --SEARCH,UPDATE, PRINT
 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('OPERATIONCOUNTERBAL','ROLLING','RollsMary.Rolling.View.OperationCounterBalView', 'MENU','A','RollsMary.Rolling.dll',
		   '21','N','N','N', 'N','N','N' )
 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('OPERATIONCOUNTERBAL','ROLLING','RollsMary.Rolling.View.OperationCounterBalView', 'SEARCH','A','RollsMary.Rolling.dll',
		   '21','N','N','N', 'N','N','N' )
 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('OPERATIONCOUNTERBAL','ROLLING','RollsMary.Rolling.View.OperationCounterBalView', 'UPDATE','A','RollsMary.Rolling.dll',
		   '21','N','N','N', 'N','N','N' )
 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('OPERATIONCOUNTERBAL','ROLLING','RollsMary.Rolling.View.OperationCounterBalView', 'PRINT','A','RollsMary.Rolling.dll',
		   '21','N','N','N', 'N','N','N' )

-- BUYCHIPDTL   
  --EDIT,UPDATE,DELETE
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('BUYCHIPDTL','COUNTERBAL','RollsMary.Rolling.View.BuyChipDtlView', 'EDIT','A','RollsMary.Rolling.dll',
		   '21','N','N','N', 'N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('BUYCHIPDTL','COUNTERBAL','RollsMary.Rolling.View.BuyChipDtlView', 'UPDATE','A','RollsMary.Rolling.dll',
		   '21','N','N','N', 'N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('BUYCHIPDTL','COUNTERBAL','RollsMary.Rolling.View.BuyChipDtlView', 'DELETE','A','RollsMary.Rolling.dll',
		   '21','N','N','N', 'N','N','N' )

--BUYCHIPCURRMTH
--EXPORT
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('BUYCHIPCURRMTH','COUNTERBAL','RollsMary.Rolling.View.BuyChipDtlView', 'EXPORT','A','RollsMary.Rolling.dll',
		   '21','N','N','N', 'N','N','N' )

--COUNTERBALSETTLE
--PRINT
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('COUNTERBALSETTLE','COUNTERBAL','RollsMary.Rolling.View.CounterBalSettleView', 'PRINT','A','RollsMary.Rolling.dll',
		   '21','N','N','N', 'N','N','N' )

--OTHER Root
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('OTHERS','ROOT','RollsMary.Others','MENU','A','RollsMary.Others',
		   '5','N','N','N','N','N','N' )

--REMITTANCETRANLST REFRESH,SEARCH,INSERT
 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('REMITTANCETRANLST','OTHERS','RollsMary.Others.View.RemittanceTranLstView', 'MENU','A','RollsMary.Others.dll',
		   '7','N','N','N', 'N','N','N' )

		   
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('REMITTANCETRANLST','OTHERS','RollsMary.Others.View.RemittanceTranLstView', 'REFRESH','A','RollsMary.Others.dll',
		   '7','N','N','N', 'N','N','N' )
 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('REMITTANCETRANLST','OTHERS','RollsMary.Others.View.RemittanceTranLstView', 'SEARCH','A','RollsMary.Others.dll',
		   '7','N','N','N', 'N','N','N' )
 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('REMITTANCETRANLST','OTHERS','RollsMary.Others.View.RemittanceTranLstView', 'INSERT','A','RollsMary.Others.dll',
		   '7','N','N','N', 'N','N','N' )
 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('REMITTANCETRANLST','OTHERS','RollsMary.Others.View.RemittanceTranLstView', 'EDIT','A','RollsMary.Others.dll',
		   '7','N','N','N', 'N','N','N' )
 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('REMITTANCETRANLST','OTHERS','RollsMary.Others.View.RemittanceTranLstView', 'EXPORT','A','RollsMary.Others.dll',
		   '7','N','N','N', 'N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('REMITTANCETRANLST','OTHERS','RollsMary.Others.View.RemittanceTranLstView', 'RESET','A','RollsMary.Others.dll',
		   '7','N','N','N', 'N','N','N' )

--RemittanceTranDtl  UPDATE

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('REMITTANCETRANDTL','OTHERS','RollsMary.Others.View.RemittanceTranDtlView', 'UPDATE','A','RollsMary.Others.dll',
		   '7','N','Y','N', 'N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('REMITTANCETRANDTL','OTHERS','RollsMary.Others.View.RemittanceTranDtlView', 'DELETE','A','RollsMary.Others.dll',
		   '7','N','Y','N', 'N','N','N' )

--RollingDaily MENU SEARCH
 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('ROLLINGDAILY','OTHERS','RollsMary.Others.View.RollingDailyView', 'MENU','A','RollsMary.Others.dll',
		   '2','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('ROLLINGDAILY','OTHERS','RollsMary.Others.View.RollingDailyView', 'SEARCH','A','RollsMary.Others.dll',
		   '2','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('ROLLINGDAILY','OTHERS','RollsMary.Others.View.RollingDailyView', 'RESET','A','RollsMary.Others.dll',
		   '2','N','N','N', 'N','N','N' )

 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('ROLLINGDAILY','OTHERS','RollsMary.Others.View.RollingDailyView', 'SMS','A','RollsMary.Others.dll',
		   '2','N','N','N', 'N','N','N' )

 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('CUSTOMERTELBLST','OTHERS','RollsMary.Others.View.CustomerTelbLstView', 'MENU','A','RollsMary.Others.dll',
		   '4','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('CUSTOMERTELBLST','OTHERS','RollsMary.Others.View.CustomerTelbLstView', 'RESET','A','RollsMary.Others.dll',
		   '4','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('CUSTOMERTELBLST','OTHERS','RollsMary.Others.View.CustomerTelbLstView', 'UPDATE','A','RollsMary.Others.dll',
		   '4','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('CUSTOMERTELBLST','OTHERS','RollsMary.Others.View.CustomerTelbLstView', 'EDIT','A','RollsMary.Others.dll',
		   '4','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('CUSTOMERTELBLST','OTHERS','RollsMary.Others.View.CustomerTelbLstView', 'SEARCH','A','RollsMary.Others.dll',
		   '4','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('CUSTOMERTELBLST','OTHERS','RollsMary.Others.View.CustomerTelbLstView', 'INSERT','A','RollsMary.Others.dll',
		   '4','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('CUSTOMERTELBDTL','CUSTOMERTELBLST','RollsMary.Others.View.CustomerTelbDtlView', 'UPDATE','A','RollsMary.Others.dll',
		   '4','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('CUSTOMERTELBDTL','CUSTOMERTELBLST','RollsMary.Others.View.CustomerTelbDtlView', 'EDIT','A','RollsMary.Others.dll',
		   '4','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('TELBONETIME','CUSTOMERTELBLST','RollsMary.Others.View.CustomerTelbDtlView', 'UPDATE','A','RollsMary.Others.dll',
		   '4','Y','N','N', 'N','N','N' )

--Store
	--MthInterWorkLst
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
		,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES('MTHINTERWORKLST','STORE','RollsMary.Store.View.ChipTranDtlView', 'MENU','A','RollsMary.Store.dll',
		'3','Y','Y','Y', 'Y','Y','Y' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES('FINANCIAL_CENTRE','STORE','RollsMary.Store.View.MthInterWorkLstView', 'MENU','A','RollsMary.Store.dll',
	'3','Y','Y','Y', 'Y','Y','Y' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
		,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES('CAPITALTRAN_H_DTL','STORE','RollsMary.Store.View.CapitalTranDtlView', 'MENU','A','RollsMary.Store.dll',
		'3','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
		,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES('CAPITALTRAN_H_DTL','STORE','RollsMary.Store.View.CapitalTranDtlView', 'UPDATEPRINT','A','RollsMary.Store.dll',
		'3','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES('CAPITALTRAN_S_DTL','STORE','RollsMary.Store.View.CapitalTranDtlView', 'MENU','A','RollsMary.Store.dll',
		'3','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
		,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES('CAPITALTRAN_S_DTL','STORE','RollsMary.Store.View.CapitalTranDtlView', 'UPDATEPRINT','A','RollsMary.Store.dll',
		'3','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES('CHIPTRAN_B_LST','STORE','RollsMary.Store.View.FinancialCentreView', 'MENU','A','RollsMary.Store.dll',
		'3','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
		,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES('FINANCIAL_CENTRE','STORE','RollsMary.Store.View.FinancialCentreView', 'UPDATEPRINT','A','RollsMary.Store.dll',
		'3','N','N','N', 'N','N','N' )

--Store
	--CustomerChipTranBLst
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
		,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES('CUSTOMERCHIPTRANBLST','STORE','RollsMary.Store.View.CustomerChipTranBLstView', 'MENU','A','RollsMary.Store.dll',
		'1','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
		,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES('CUSTOMERCHIPTRANBLST','STORE','RollsMary.Store.View.CustomerChipTranBLstView', 'SEARCH','A','RollsMary.Store.dll',
		'1','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
		,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES('CUSTOMERCHIPTRANBLST','STORE','RollsMary.Store.View.CustomerChipTranBLstView', 'RESET','A','RollsMary.Store.dll',
		'1','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
		,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES('CUSTOMERCHIPTRANBLST','STORE','RollsMary.Store.View.CustomerChipTranBLstView', 'EDIT','A','RollsMary.Store.dll',
		'1','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
		,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES('CUSTOMERCHIPTRANBLST','STORE','RollsMary.Store.View.CustomerChipTranBLstView', 'INSERT','A','RollsMary.Store.dll',
		'1','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
		,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES('CUSTOMERCHIPTRANBDTL','CUSTOMERCHIPTRANBLST','RollsMary.Store.View.CustomerChipTranBDtlView', 'EDIT','A','RollsMary.Store.dll',
		'1','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
		,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES('CUSTOMERCHIPTRANBDTL','CUSTOMERCHIPTRANBLST','RollsMary.Store.View.CustomerChipTranBDtlView', 'UPDATE','A','RollsMary.Store.dll',
		'1','N','N','Y', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
		,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES('CHIPTRANWITHDRAW','CUSTOMERCHIPTRANBDTL','RollsMary.Store.View.ChipTranWithdrawView', 'UPDATE','A','RollsMary.Store.dll',
		'1','N','N','Y', 'N','N','N' )

-- 海外股本存款管理
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES('CAPITALTRAN_C_DTL','STORE','RollsMary.Store.View.CapitalTranBDtlView', 'PRINT','A','RollsMary.Store.dll',
	'1','Y','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES('CAPITALTRAN_C_DTL','STORE','RollsMary.Store.View.CapitalTranBDtlView', 'UPDATEPRINT','A','RollsMary.Store.dll',
	'1','Y','N','N', 'N','N','N' )
-- 食货存款管理
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES('CAPITALTRAN_Y_DTL','STORE','RollsMary.Store.View.CapitalTranBDtlView', 'PRINT','A','RollsMary.Store.dll',
	'1','Y','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES('CAPITALTRAN_Y_DTL','STORE','RollsMary.Store.View.CapitalTranBDtlView', 'UPDATEPRINT','A','RollsMary.Store.dll',
	'1','Y','N','N', 'N','N','N' )

-- 月息管理
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
		,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES('CAPITALTRAN_O_DTL','STORE','RollsMary.Store.View.CapitalTranBDtlView', 'UPDATEPRINT','A','RollsMary.Store.dll',
		'1','Y','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
		,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES('CAPITALTRAN_O_DTL','STORE','RollsMary.Store.View.CapitalTranBDtlView', 'PRINT','A','RollsMary.Store.dll',
		'1','Y','N','N', 'N','N','N' )

-- 运营存款管理
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
		,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES('CAPITALTRAN_M_DTL','STORE','RollsMary.Store.View.CapitalTranDtlView', 'UPDATEPRINT','A','RollsMary.Store.dll',
		'1','Y','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
		,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES('CAPITALTRAN_M_DTL','STORE','RollsMary.Store.View.CapitalTranDtlView', 'PRINT','A','RollsMary.Store.dll',
		'1','Y','N','N', 'N','N','N' )

--Maker 
--SpecialMarkerLst
--SpecialMarkerLst_Y MENU RESET SEARCH EXPORT INSERT
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
    ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES('SPECIALMARKERLST_Y','MARKER','RollsMary.Marker.View.SpecialMarkerLstView', 'MENU','A','RollsMary.Marker.dll',
		'4','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
        ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
    VALUES('SPECIALMARKERLST_Y','MARKER','RollsMary.Marker.View.SpecialMarkerLstView', 'RESET','A','RollsMary.Marker.dll',
		'5','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
    ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES('SPECIALMARKERLST_Y','MARKER','RollsMary.Marker.View.SpecialMarkerLstView', 'SEARCH','A','RollsMary.Marker.dll',
		'4','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
    ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES('SPECIALMARKERLST_Y','MARKER','RollsMary.Marker.View.SpecialMarkerLstView', 'EXPORT','A','RollsMary.Marker.dll',
		'4','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
    ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES('SPECIALMARKERLST_Y','MARKER','RollsMary.Marker.View.SpecialMarkerLstView', 'INSERT','A','RollsMary.Marker.dll',
		'4','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
        ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
    VALUES('SPECIALMARKERLST_Y','MARKER','RollsMary.Marker.View.SpecialMarkerLstView', 'EDIT','A','RollsMary.Marker.dll',
		'4','N','N','N', 'N','N','N' )
--SpecialMarkerLst_F RESET REFRESH SEARCH EXPORT INSERT
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
        ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
    VALUES('SPECIALMARKERLST_F','MARKER','RollsMary.Marker.View.SpecialMarkerLstView', 'MENU','A','RollsMary.Marker.dll',
		'5','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
        ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
    VALUES('SPECIALMARKERLST_F','MARKER','RollsMary.Marker.View.SpecialMarkerLstView', 'RESET','A','RollsMary.Marker.dll',
		'5','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
        ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
    VALUES('SPECIALMARKERLST_F','MARKER','RollsMary.Marker.View.SpecialMarkerLstView', 'SEARCH','A','RollsMary.Marker.dll',
		'4','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
        ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
    VALUES('SPECIALMARKERLST_F','MARKER','RollsMary.Marker.View.SpecialMarkerLstView', 'EXPORT','A','RollsMary.Marker.dll',
		'4','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
        ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
    VALUES('SPECIALMARKERLST_F','MARKER','RollsMary.Marker.View.SpecialMarkerLstView', 'INSERT','A','RollsMary.Marker.dll',
		'4','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
        ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
    VALUES('SPECIALMARKERLST_F','MARKER','RollsMary.Marker.View.SpecialMarkerLstView', 'EDIT','A','RollsMary.Marker.dll',
		'4','N','N','N', 'N','N','N' )

--SpecialMarkerDtl UPDATE PRINT,DELETE,UPDATEPRINT

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
        ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
    VALUES('SPECIALMARKERDTL_F','SPECIALMARKERLST_F','RollsMary.Marker.View.SpecialMarkerDtlView', 'UPDATE','A','RollsMary.Marker.dll',
		'4','N','N','N', 'N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
        ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
    VALUES('SPECIALMARKERDTL_F','SPECIALMARKERLST_F','RollsMary.Marker.View.SpecialMarkerDtlView', 'PRINT','A','RollsMary.Marker.dll',
		'4','N','N','N', 'N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
        ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
    VALUES('SPECIALMARKERDTL_F','SPECIALMARKERLST_F','RollsMary.Marker.View.SpecialMarkerDtlView', 'DELETE','A','RollsMary.Marker.dll',
		'4','N','N','N', 'N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
        ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
    VALUES('SPECIALMARKERDTL_F','SPECIALMARKERLST_F','RollsMary.Marker.View.SpecialMarkerDtlView', 'UPDATEPRINT','A','RollsMary.Marker.dll',
		'4','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
        ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
    VALUES('SPECIALMARKERDTL_Y','SPECIALMARKERLST_Y','RollsMary.Marker.View.SpecialMarkerDtlView', 'UPDATE','A','RollsMary.Marker.dll',
		'4','N','N','N', 'N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
        ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
    VALUES('SPECIALMARKERDTL_Y','SPECIALMARKERLST_Y','RollsMary.Marker.View.SpecialMarkerDtlView', 'PRINT','A','RollsMary.Marker.dll',
		'4','N','N','N', 'N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
        ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
    VALUES('SPECIALMARKERDTL_Y','SPECIALMARKERLST_Y','RollsMary.Marker.View.SpecialMarkerDtlView', 'DELETE','A','RollsMary.Marker.dll',
		'4','N','N','N', 'N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
        ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
    VALUES('SPECIALMARKERDTL_Y','SPECIALMARKERLST_Y','RollsMary.Marker.View.SpecialMarkerDtlView', 'UPDATEPRINT','A','RollsMary.Marker.dll',
		'4','N','N','N', 'N','N','N' )
--SpecialMarkerReturn
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
        ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
    VALUES('SPECIALMARKERRETURN_Y','SPECIALMARKERLST_Y','RollsMary.Marker.View.SpecialMarkerReturnView', 'UPDATE','A','RollsMary.Marker.dll',
		'4','N','N','N', 'N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
        ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
    VALUES('SPECIALMARKERRETURN_Y','SPECIALMARKERLST_F','RollsMary.Marker.View.SpecialMarkerReturnView', 'UPDATE','A','RollsMary.Marker.dll',
		'4','N','N','N', 'N','N','N' )

 --Marker
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('MARKERLST','MARKER','RollsMary.Marker.View.MarkerLstView', 'MENU','A','RollsMary.Marker.dll',
		   '1','N','N','N','N','N','N' ) 
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('MARKERLST','MARKER','RollsMary.Marker.View.MarkerLstView', 'SEARCH','A','RollsMary.Marker.dll',
		   '1','N','N','N','N','N','N' ) 
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('MARKERLST','MARKER','RollsMary.Marker.View.MarkerLstView', 'RESET','A','RollsMary.Marker.dll',
		   '1','N','N','N','N','N','N' )         
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('MARKERLST','MARKER','RollsMary.Marker.View.MarkerLstView', 'INSERT','A','RollsMary.Marker.dll',
		   '1','N','N','N','N','N','N' )   
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('MARKERLST','MARKER','RollsMary.Marker.View.MarkerLstView', 'EDIT','A','RollsMary.Marker.dll',
		   '1','N','N','N','N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('MARKERLST','MARKER','RollsMary.Marker.View.MarkerLstView', 'EXPORT','A','RollsMary.Marker.dll',
		   '1','N','N','N','N','N','N' )   
--MarkerDtl,
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('MARKERDTL','MARKER','RollsMary.Marker.View.MarkerDtlView', 'UPDATE','A','RollsMary.Marker.dll',
		   '1','N','N','N','N','N','N' )   
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('MARKERDTL','MARKER','RollsMary.Marker.View.MarkerDtlView', 'PRINT','A','RollsMary.Marker.dll',
		   '1','N','N','N','N','N','N' )  
	 --UPDATEPRINT
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('MARKERDTL','MARKER','RollsMary.Marker.View.MarkerDtlView', 'UPDATEPRINT','A','RollsMary.Marker.dll',
		   '1','N','N','N','N','N','N' )    
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('MARKERDTL','MARKER','RollsMary.Marker.View.MarkerDtlView', 'DELETE','A','RollsMary.Marker.dll',
		   '1','N','N','N','N','N','N' )  
--MARKERLST_C
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('MARKERLST_C','MARKER','RollsMary.Marker.View.MarkerLstView', 'MENU','A','RollsMary.Marker.dll',
		   '6','N','N','N','N','N','N' ) 
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('MARKERLST_C','MARKER','RollsMary.Marker.View.MarkerLstView', 'SEARCH','A','RollsMary.Marker.dll',
		   '6','N','N','N','N','N','N' ) 
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('MARKERLST_C','MARKER','RollsMary.Marker.View.MarkerLstView', 'RESET','A','RollsMary.Marker.dll',
		   '6','N','N','N','N','N','N' )         
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('MARKERLST_C','MARKER','RollsMary.Marker.View.MarkerLstView', 'INSERT','A','RollsMary.Marker.dll',
		   '6','N','N','N','N','N','N' )   
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('MARKERLST_C','MARKER','RollsMary.Marker.View.MarkerLstView', 'EDIT','A','RollsMary.Marker.dll',
		   '6','N','N','N','N','N','N' )   

--MARKERDTL_C
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('MARKERDTL_C','MARKER','RollsMary.Marker.View.MarkerDtlView', 'UPDATE','A','RollsMary.Marker.dll',
		   '6','N','N','N','N','N','N' )   
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('MARKERDTL_C','MARKER','RollsMary.Marker.View.MarkerDtlView', 'PRINT','A','RollsMary.Marker.dll',
		   '6','N','N','N','N','N','N' )  
	 --UPDATEPRINT
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('MARKERDTL_C','MARKER','RollsMary.Marker.View.MarkerDtlView', 'UPDATEPRINT','A','RollsMary.Marker.dll',
		   '6','N','N','N','N','N','N' )
 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('MARKERDTL_C','MARKER','RollsMary.Marker.View.MarkerDtlView', 'DELETE','A','RollsMary.Marker.dll',
		   '6','N','N','N','N','N','N' )
--Marker Return
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('MARKERRETURNDTL','MARKERLST','RollsMary.Marker.View.MarkerReturnDtlView', 'UPDATE','A','RollsMary.Marker.dll',
		   '6','N','N','N','N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('MARKERRETURNDTL_C','MARKERLST_C','RollsMary.Marker.View.MarkerReturnDtlView', 'UPDATE','A','RollsMary.Marker.dll',
		   '6','N','N','N','N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('MARKERRETURNDTL','MARKERLST','RollsMary.Marker.View.MarkerReturnDtlView', 'UPDATEPRINT','A','RollsMary.Marker.dll',
		   '6','Y','N','N','N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('MARKERRETURNDTL_C','MARKERLST_C','RollsMary.Marker.View.MarkerReturnDtlView', 'UPDATEPRINT','A','RollsMary.Marker.dll',
		   '6','Y','N','N','N','N','N' )
--Marker Return

--IOUBONUSLST
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('IOUBONUSLST','MARKER','RollsMary.Marker.View.IOUBonusLstView', 'MENU','A','RollsMary.Marker.dll',
		   '6','N','N','N','N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('IOUBONUSLST','MARKER','RollsMary.Marker.View.IOUBonusLstView', 'EDIT','A','RollsMary.Marker.dll',
		   '6','N','N','N','N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('IOUBONUSLST','MARKER','RollsMary.Marker.View.IOUBonusLstView', 'SEARCH','A','RollsMary.Marker.dll',
		   '6','N','N','N','N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('IOUBONUSLST','MARKER','RollsMary.Marker.View.IOUBonusLstView', 'RESET','A','RollsMary.Marker.dll',
		   '6','N','N','N','N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('IOUBONUSLST','MARKER','RollsMary.Marker.View.IOUBonusLstView', 'UPDATE','A','RollsMary.Marker.dll',
		   '6','Y','N','N','N','N','N' )
		   
--IOUPENALTYSTATUS	  --MENU,EXPORT,RESET 	
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('IOUPENALTYSTATUS','MARKER','RollsMary.Marker.View.IOUPenaltyStatusView', 'MENU','A','RollsMary.Marker.dll',
		   '7','N','N','N','N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('IOUPENALTYSTATUS','MARKER','RollsMary.Marker.View.IOUPenaltyStatusView', 'EXPORT','A','RollsMary.Marker.dll',
		   '7','Y','N','N','N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('IOUPENALTYSTATUS','MARKER','RollsMary.Marker.View.IOUPenaltyStatusView', 'RESET','A','RollsMary.Marker.dll',
		   '7','N','N','N','N','N','N' )       

--Enquiry
 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('ENQUIRY','ROOT','RollsMary.Enquiry', 'MENU','A','RollsMary.Enquiry.dll',
		   '9','N','N','N', 'N','N','N' )		

--TranLogEnquiry
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('TRANLOGENQUIRY','ENQUIRY','RollsMary.Enquiry.View.TranLogEnquiryView', 'MENU','A','RollsMary.Enquiry.dll',
		   '1','N','N','N', 'N','N','N' )		   
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('TRANLOGENQUIRY','ENQUIRY','RollsMary.Enquiry.View.TranLogEnquiryView', 'RESET','A','RollsMary.Enquiry.dll',
		   '1','N','N','N', 'N','N','N' )
 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('TRANLOGENQUIRY','ENQUIRY','RollsMary.Enquiry.View.TranLogEnquiryView', 'SEARCH','A','RollsMary.Enquiry.dll',
		   '1','N','N','N', 'N','N','N' )

--IOU_IOEnquiry
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('IOU_IOENQUIRY','ENQUIRY','RollsMary.Enquiry.View.IOU_IOEnquiryView', 'MENU','A','RollsMary.Enquiry.dll',
		   '1','N','N','N', 'N','N','N' )		   
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('IOU_IOENQUIRY','ENQUIRY','RollsMary.Enquiry.View.IOU_IOEnquiryView', 'RESET','A','RollsMary.Enquiry.dll',
		   '1','N','N','N', 'N','N','N' )
 INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('IOU_IOENQUIRY','ENQUIRY','RollsMary.Enquiry.View.IOU_IOEnquiryView', 'SEARCH','A','RollsMary.Enquiry.dll',
		   '1','N','N','N', 'N','N','N' )


--Settlement
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('SETTLEMENT','ROOT','RollsMary.Settlement', 'MENU','A','RollsMary.Settlement.dll',
		   '7','N','N','N', 'N','N','N' )	
		   	
--SETTLEITEMSETLST REFRESH UPDATE SEARCH EXPORT
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('SETTLEITEMSETLST','SETTLEMENT','RollsMary.Settlement.View.SettleItemLstView', 'MENU','A','RollsMary.Settlement.dll',
		   '1','N','N','N', 'N','N','N' )	

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('SETTLEITEMSETLST','SETTLEMENT','RollsMary.Settlement.View.SettleItemLstView', 'REFRESH','A','RollsMary.Settlement.dll',
		   '1','N','N','N', 'N','N','N' )	

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('SETTLEITEMSETLST','SETTLEMENT','RollsMary.Settlement.View.SettleItemLstView', 'UPDATE','A','RollsMary.Settlement.dll',
		   '1','Y','N','N', 'N','N','N' )	
		      
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('SETTLEITEMSETLST','SETTLEMENT','RollsMary.Settlement.View.SettleItemLstView', 'SEARCH','A','RollsMary.Settlement.dll',
		   '1','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('SETTLEITEMSETLST','SETTLEMENT','RollsMary.Settlement.View.SettleItemLstView', 'EXPORT','A','RollsMary.Settlement.dll',
		   '1','N','N','N', 'N','N','N' )

--SettleItemSetDrinkLst REFRESH SEARCH UPDATE
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('SETTLEITEMSETDRINKLST','SETTLEMENT','RollsMary.Settlement.View.SettleItemSetDrinkLstView', 'MENU','A','RollsMary.Settlement.dll',
		   '4','N','N','N', 'N','N','N' )	
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('SETTLEITEMSETDRINKLST','SETTLEMENT','RollsMary.Settlement.View.SettleItemSetDrinkLstView', 'REFRESH','A','RollsMary.Settlement.dll',
		   '4','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('SETTLEITEMSETDRINKLST','SETTLEMENT','RollsMary.Settlement.View.SettleItemSetDrinkLstView', 'UPDATE','A','RollsMary.Settlement.dll',
		   '1','Y','N','N', 'N','N','N' )	

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('SETTLEITEMSETDRINKLST','SETTLEMENT','RollsMary.Settlement.View.SettleItemSetDrinkLstView', 'SEARCH','A','RollsMary.Settlement.dll',
		   '1','N','N','N', 'N','N','N' )	

--SETTLEITEMSETOTHERLST UPDATE SEARCH EXPORT
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('SETTLEITEMSETOTHERLST','SETTLEMENT','RollsMary.Settlement.View.SettleItemSetOtherLstView', 'MENU','A','RollsMary.Settlement.dll',
		   '1','N','N','N', 'N','N','N' )	

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('SETTLEITEMSETOTHERLST','SETTLEMENT','RollsMary.Settlement.View.SettleItemSetOtherLstView', 'SEARCH','A','RollsMary.Settlement.dll',
		   '1','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('SETTLEITEMSETOTHERLST','SETTLEMENT','RollsMary.Settlement.View.SettleItemSetOtherLstView', 'RESET','A','RollsMary.Settlement.dll',
		   '1','N','N','N', 'N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('SETTLEITEMSETOTHERLST','SETTLEMENT','RollsMary.Settlement.View.SettleItemSetOtherLstView', 'INSERT','A','RollsMary.Settlement.dll',
		   '1','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('SETTLEITEMSETOTHERLST','SETTLEMENT','RollsMary.Settlement.View.SettleItemSetOtherLstView', 'EDIT','A','RollsMary.Settlement.dll',
		   '1','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('SETTLEITEMSETOTHERDTL','SETTLEMENT','RollsMary.Settlement.View.SettleItemSetOtherDtlView', 'UPDATE','A','RollsMary.Settlement.dll',
		   '1','Y','N','N','N','N','N' )
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('SETTLEITEMSETOTHERDTL','SETTLEMENT','RollsMary.Settlement.View.SettleItemSetOtherDtlView', 'DELETE','A','RollsMary.Settlement.dll',
		   '1','N','N','N','N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('DRINKBFLST','SETTLEMENT','RollsMary.Settlement.View.DrinkBFLstView', 'MENU','A','RollsMary.Settlement.dll',
		   '1','N','N','N', 'N','N','N' )	

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('DRINKBFLST','SETTLEMENT','RollsMary.Settlement.View.DrinkBFLstView', 'SEARCH','A','RollsMary.Settlement.dll',
		   '1','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('DRINKBFLST','SETTLEMENT','RollsMary.Settlement.View.DrinkBFLstView', 'EDIT','A','RollsMary.Settlement.dll',
		   '1','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('DRINKBFLST','SETTLEMENT','RollsMary.Settlement.View.DrinkBFLstView', 'RESET','A','RollsMary.Settlement.dll',
		   '1','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('DRINKBFLST','SETTLEMENT','RollsMary.Settlement.View.DrinkBFLstView', 'UPDATE','A','RollsMary.Settlement.dll',
		   '1','Y','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('DRINKBFLST','SETTLEMENT','RollsMary.Settlement.View.DrinkBFLstView', 'INSERT','A','RollsMary.Settlement.dll',
		   '1','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('DRINKBFLST','SETTLEMENT','RollsMary.Settlement.View.DrinkBFLstView', 'DELETE','A','RollsMary.Settlement.dll',
		   '1','Y','N','N', 'N','N','N' )

--IOUPenaltySetLst --MENU,INSERT,SERCH,EDIT
--IOUPenaltySetLst --RESET,MENU,INSERT,SERCH,EDIT
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('IOUPENALTYSETLST','SETTLEMENT','RollsMary.Settlement.View.IOUPenaltySetLstView', 'MENU','A','RollsMary.Settlement.dll',
		   '5','N','N','N', 'N','N','N' )	
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('IOUPENALTYSETLST','SETTLEMENT','RollsMary.Settlement.View.IOUPenaltySetLstView', 'RESET','A','RollsMary.Settlement.dll',
		   '5','N','N','N', 'N','N','N' )	

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('IOUPENALTYSETLST','SETTLEMENT','RollsMary.Settlement.View.IOUPenaltySetLstView', 'SEARCH','A','RollsMary.Settlement.dll',
		   '1','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('IOUPENALTYSETLST','SETTLEMENT','RollsMary.Settlement.View.IOUPenaltySetLstView', 'EDIT','A','RollsMary.Settlement.dll',
		   '1','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('IOUPENALTYSETLST','SETTLEMENT','RollsMary.Settlement.View.IOUPenaltySetLstView', 'INSERT','A','RollsMary.Settlement.dll',
		   '1','N','N','N', 'N','N','N' )

--IOUPenaltySetDtl --UPDATE
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('IOUPENALTYSETDTL','IOUPENALTYSETLST','RollsMary.Settlement.View.IOUPenaltySetDtlView', 'UPDATE','A','RollsMary.Settlement.dll',
		   '1','Y','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('IOUPENALTYSETDTL','IOUPENALTYSETLST','RollsMary.Settlement.View.IOUPenaltySetDtlView', 'DELETE','A','RollsMary.Settlement.dll',
		   '1','Y','N','N', 'N','N','N' )

--IOUPenaltySetUpd --UPDATE
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('IOUPENALTYSETUPD','IOUPENALTYSETLST','RollsMary.Settlement.View.IOUPenaltySetUpdView', 'UPDATE','A','RollsMary.Settlement.dll',
		   '1','Y','N','N', 'N','N','N' )

--RollingMonthlyAdjustLst --MENU,SEARCH,UPDATE
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('ROLLINGMONTHLYADJUSTLST','SETTLEMENT','RollsMary.Settlement.View.RollingMonthlyAdjustLstView', 'MENU','A','RollsMary.Settlement.dll',
		   '1','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('ROLLINGMONTHLYADJUSTLST','SETTLEMENT','RollsMary.Settlement.View.RollingMonthlyAdjustLstView', 'SEARCH','A','RollsMary.Settlement.dll',
		   '1','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('ROLLINGMONTHLYADJUSTLST','SETTLEMENT','RollsMary.Settlement.View.RollingMonthlyAdjustLstView', 'UPDATE','A','RollsMary.Settlement.dll',
		   '1','Y','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('ROLLINGMONTHLYADJUSTLST','SETTLEMENT','RollsMary.Settlement.View.RollingMonthlyAdjustLstView', 'EDIT','A','RollsMary.Settlement.dll',
		   '1','N','N','N', 'N','N','N' )

--MonthEndAdjustRpt --MENU,SEARCH,EXPORT,RESET
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('MONTHENDADJUST','SETTLEMENT','RollsMary.Settlement.View.MonthEndAdjustView', 'MENU','A','RollsMary.Settlement.dll',
		   '1','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('MONTHENDADJUST','SETTLEMENT','RollsMary.Settlement.View.MonthEndAdjustView', 'SEARCH','A','RollsMary.Settlement.dll',
		   '1','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('MONTHENDADJUST','SETTLEMENT','RollsMary.Settlement.View.MonthEndAdjustView', 'EXPORT','A','RollsMary.Settlement.dll',
		   '1','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('MONTHENDADJUST','SETTLEMENT','RollsMary.Settlement.View.MonthEndAdjustView', 'RESET','A','RollsMary.Settlement.dll',
		   '1','N','N','N', 'N','N','N' )
--SalarySettlementLst
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('SALARYSETTLEMENTLST','SETTLEMENT','RollsMary.Settlement.View.SalarySettlementLstView', 'MENU','A','RollsMary.Settlement.dll',
		   '1','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('SALARYSETTLEMENTLST','SETTLEMENT','RollsMary.Settlement.View.SalarySettlementLstView', 'RESET','A','RollsMary.Settlement.dll',
		   '1','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('SALARYSETTLEMENTLST','SETTLEMENT','RollsMary.Settlement.View.SalarySettlementLstView', 'DELETE','A','RollsMary.Settlement.dll',
		   '1','Y','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('SALARYSETTLEMENTLST','SETTLEMENT','RollsMary.Settlement.View.SalarySettlementLstView', 'EXPORT','A','RollsMary.Settlement.dll',
		   '1','Y','N','N', 'N','N','N' )

--SettleTranInstantLst MENU,SEARCH,RESET
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('SETTLETRANINSTANTLST','SETTLEMENT','RollsMary.Settlement.View.SettleTranInstantLstView', 'MENU','A','RollsMary.Settlement.dll',
		   '1','N','Y','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('SETTLETRANINSTANTLST','SETTLEMENT','RollsMary.Settlement.View.SettleTranInstantLstView', 'RESET','A','RollsMary.Settlement.dll',
		   '1','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('SETTLETRANINSTANTLST','SETTLEMENT','RollsMary.Settlement.View.SettleTranInstantLstView', 'SEARCH','A','RollsMary.Settlement.dll',
		   '1','N','Y','N', 'N','N','N' )
-- 查数易->即出佣金
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	 VALUES('SETTLEINSTANT','SETTLEMENT','RollsMary.Settlement.View.SettleInstantView','SEARCH','A','RollsMary.Settlement.dll',
			'1','N','N','N','N','N','N');
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	 VALUES('SETTLEINSTANT','SETTLEMENT','RollsMary.Settlement.View.SettleInstantView','UPDATE','A','RollsMary.Settlement.dll',
			'1','N','N','N','N','N','N');
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	 VALUES('SETTLEINSTANT','SETTLEMENT','RollsMary.Settlement.View.SettleInstantView','PREVIEW','A','RollsMary.Settlement.dll',
			'1','N','N','N','N','N','N');


--SMSEnquiry	--SMS查詢  --RESET SEARCH
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('SMSENQUIRY','ENQUIRY','RollsMary.Enquiry.View.SMSEnquiryView', 'MENU','A','RollsMary.Enquiry.dll',
			'2','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('SMSENQUIRY','ENQUIRY','RollsMary.Enquiry.View.SMSEnquiryView', 'SEARCH','A','RollsMary.Enquiry.dll',
			'2','Y','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('SMSENQUIRY','ENQUIRY','RollsMary.Enquiry.View.SMSEnquiryView', 'RESET','A','RollsMary.Enquiry.dll',
			'2','N','N','N', 'N','N','N' )
--TELBSMSENQUIRY --SMS查詢(電投) --RESET SEARCH
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('TELBSMSENQUIRY','ENQUIRY','RollsMary.Enquiry.View.SMSEnquiryView', 'MENU','A','RollsMary.Enquiry.dll',
			'3','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('TELBSMSENQUIRY','ENQUIRY','RollsMary.Enquiry.View.SMSEnquiryView', 'SEARCH','A','RollsMary.Enquiry.dll',
			'3','Y','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('TELBSMSENQUIRY','ENQUIRY','RollsMary.Enquiry.View.SMSEnquiryView', 'RESET','A','RollsMary.Enquiry.dll',
			'3','N','N','N', 'N','N','N' )

--OPERATESMSENQUIRY --SMS查詢(營運)
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('OPERATESMSENQUIRY','OPERATE','RollsMary.Enquiry.View.SMSEnquiryView', 'MENU','A','RollsMary.Enquiry.dll',
			'7','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('OPERATESMSENQUIRY','OPERATE','RollsMary.Enquiry.View.SMSEnquiryView', 'SEARCH','A','RollsMary.Enquiry.dll',
			'7','Y','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('OPERATESMSENQUIRY','OPERATE','RollsMary.Enquiry.View.SMSEnquiryView', 'RESET','A','RollsMary.Enquiry.dll',
			'7','N','N','N', 'N','N','N' )

--PoteRollingAgenEnquiry --Menu SEARCH
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('POTEROLLINGAGENENQUIRY','ENQUIRY','RollsMary.Enquiry.View.PoteRollingAgenEnquiryView', 'MENU','A','RollsMary.Enquiry.dll',
			'12','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('POTEROLLINGAGENENQUIRY','ENQUIRY','RollsMary.Enquiry.View.PoteRollingAgenEnquiryView', 'SEARCH','A','RollsMary.Enquiry.dll',
			'12','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('POTEROLLINGAGENENQUIRY','ENQUIRY','RollsMary.Enquiry.View.PoteRollingAgenEnquiryView', 'RESET','A','RollsMary.Enquiry.dll',
			'12','N','N','N', 'N','N','N' )

--Foreign --root
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('FOREIGN','ROOT','RollsMary.Foreign','MENU','A','RollsMary.Foreign',
		   '6','N','N','N','N','N','N' )

--FOREIGNSMSENQUIRY SMS查詢(海外)
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('FOREIGNSMSENQUIRY','FOREIGN','RollsMary.Enquiry.View.SMSEnquiryView', 'MENU','A','RollsMary.Enquiry.dll',
			'6','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('FOREIGNSMSENQUIRY','FOREIGN','RollsMary.Enquiry.View.SMSEnquiryView', 'SEARCH','A','RollsMary.Enquiry.dll',
			'6','Y','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('FOREIGNSMSENQUIRY','FOREIGN','RollsMary.Enquiry.View.SMSEnquiryView', 'RESET','A','RollsMary.Enquiry.dll',
			'6','N','N','N', 'N','N','N' )
-- 運營
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
    VALUES ('OPERATECOMPLST','OPERATE','RollsMary.Operate.View.OperateCompLstView','MENU','A','RollsMary.Operate.dll',
		   '6','N','N','N','N','N','N' );

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
    VALUES ('OPERATECOMPLST','OPERATE','RollsMary.Operate.View.OperateCompLstView','SEARCH','A','RollsMary.Operate.dll',
		   '6','N','N','N','N','N','N' );

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
    VALUES ('OPERATECOMPLST','OPERATE','RollsMary.Operate.View.OperateCompLstView','INSERT','A','RollsMary.Operate.dll',
		   '6','N','N','N','N','N','N' );

--OPERATETRANSMSLST
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
    VALUES ('OPERATETRANSMSLST','OPERATE','RollsMary.Operate.View.OperateTranSMSLstView','MENU','A','RollsMary.Operate.dll',
		   '6','N','N','N','N','N','N' );

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
    VALUES ('OPERATETRANSMSLST','OPERATE','RollsMary.Operate.View.OperateTranSMSLstView','SEARCH','A','RollsMary.Operate.dll',
		   '6','N','N','N','N','N','N' );

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
    VALUES ('OPERATETRANSMSLST','OPERATE','RollsMary.Operate.View.OperateTranSMSLstView','RESET','A','RollsMary.Operate.dll',
		   '6','N','N','N','N','N','N' );

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
    VALUES ('OPERATETRANSMSLST','OPERATE','RollsMary.Operate.View.OperateTranSMSLstView','UPDATE','A','RollsMary.Operate.dll',
		   '6','Y','N','N','N','N','N' );

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
    VALUES ('OPERATETRANSMSLST','OPERATE','RollsMary.Operate.View.OperateTranSMSLstView','SMS','A','RollsMary.Operate.dll',
		   '6','N','N','N','N','N','N' );

INSERT INTO [RollsMary].[dbo].[mFunction]
VALUES('OPERATETRANSMSLST','OPERATE','RollsMary.Operate.View.OperateTranSMSLstView','INSERT','A','RollsMary.Operate.dll','6','N','N','N','N','N','N','N',null)
-- 運營結束

INSERT INTO [dbo].[mRoleFunction]([wRoleRid],[wCompNo],[wCageCodeIn] ,[wRoleCd],[wFunctionCd],[wActionType],[wStatus],[wCrtBy],[wCrtDt],[wUpdBy],[wUpdDt])
  SELECT 1000000001,10,'1000000001','Administrator',f.wFunctionCd,f.wActionType,'A',NULL,GETDATE(),null,null FROM mFunction AS f
  LEFT OUTER JOIN(SELECT * FROM mRoleFunction WHERE wCompNo = 10 AND wCageCodeIn = '1000000001' AND wRoleCd = 'Administrator') as r ON f.wFunctionCd = r.wFunctionCd AND f.wActionType = r.wActionType
  WHERE r.wRoleCd IS NULL ;-- AND f.wActionType <> 'MENU';


--BPlay	--root
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('BPLAY_ROOT','ROOT','RollsMary.BPlay','MENU','A','RollsMary.BPlay.DLL',
		   '11','N','N','N','N','N','N' )
--BPLAYSMSENQUIRY --SMS查詢(B數)
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('BPLAYSMSENQUIRY','BPLAY_ROOT','RollsMary.Enquiry.View.SMSEnquiryView', 'MENU','A','RollsMary.Enquiry.dll',
			'5','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('BPLAYSMSENQUIRY','BPLAY_ROOT','RollsMary.Enquiry.View.SMSEnquiryView', 'SEARCH','A','RollsMary.Enquiry.dll',
			'5','Y','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('BPLAYSMSENQUIRY','BPLAY_ROOT','RollsMary.Enquiry.View.SMSEnquiryView', 'RESET','A','RollsMary.Enquiry.dll',
			'5','N','N','N', 'N','N','N' )

INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
	VALUES ('BPLAY_DTL','BPLAY_ROOT','RollsMary.BPlay','PRINT','A','RollsMary.BPlay.DLL',
		   '11','Y','N','N','N','N','N' )

INSERT INTO [dbo].[mRoleFunction]([wRoleRid],[wCompNo],[wCageCodeIn] ,[wRoleCd],[wFunctionCd],[wActionType],[wStatus],[wCrtBy],[wCrtDt],[wUpdBy],[wUpdDt])
  SELECT 1000000001,10,'1000000001','Administrator',f.wFunctionCd,f.wActionType,'A',NULL,GETDATE(),null,null FROM mFunction AS f
  LEFT OUTER JOIN(SELECT * FROM mRoleFunction WHERE wCompNo = 10 AND wCageCodeIn = '1000000001' AND wRoleCd = 'Administrator') as r ON f.wFunctionCd = r.wFunctionCd AND f.wActionType = r.wActionType
  WHERE r.wRoleCd IS NULL ;-- AND f.wActionType <> 'MENU';

--POPUPSMSPREVIEW --update
INSERT INTO [dbo].[mFunction]([wFunctionCd] ,[wParentCd] ,[wNamespace],[wActionType],[wStatus] ,[wDllName]
           ,[wSort],[wChkStaffCard] ,[wChkActionCode] ,[wChkAuthStaffCard],[wChkAuthActionCode] ,[wChkIVR],[wIsKeepLog])
     VALUES('POPUPSMSPREVIEW','BASE','RollsMary.Base.View.PopupSMSPreviewView', 'UPDATE','A','RollsMary.Base.dll',
		   '1','Y','N','N', 'N','N','N' )

--Insert All Role to mRoleFunction

--@File: InitSQL_mRoleFunction.sql


