/****
 * 2015-08-07, by zizheng·zhou
 * 增加的这部分数据可以在户口->户口备注管理->编辑/新增 页面可以看的到
 */

DELETE FROM mLookUp WHERE wType = 'REMARK_FOR_FUNC'
GO
INSERT INTO mLookUp(wType, wCode, wSeqNo, wTitle, wActive, wUpdBy, wUpdDt, wCanEdit, wCanSelect)
	VALUES('REMARK_FOR_FUNC', 'IOU', 1, N'貸款', 'Y', 1, GETDATE(), 'N', 'Y')
INSERT INTO mLookUp(wType, wCode, wSeqNo, wTitle, wActive, wUpdBy, wUpdDt, wCanEdit, wCanSelect)
	VALUES('REMARK_FOR_FUNC', 'STORE', 2, N'取存/轉帳', 'Y', 1, GETDATE(), 'N', 'Y')
INSERT INTO mLookUp(wType, wCode, wSeqNo, wTitle, wActive, wUpdBy, wUpdDt, wCanEdit, wCanSelect)
	VALUES('REMARK_FOR_FUNC', 'CREDIT', 3, N'批額', 'Y', 1, GETDATE(), 'N', 'Y')
INSERT INTO mLookUp(wType, wCode, wSeqNo, wTitle, wActive, wUpdBy, wUpdDt, wCanEdit, wCanSelect)
	VALUES('REMARK_FOR_FUNC', 'EXP', 4, N'訂務 / 消費', 'Y', 1, GETDATE(), 'N', 'Y')
INSERT INTO mLookUp(wType, wCode, wSeqNo, wTitle, wActive, wUpdBy, wUpdDt, wCanEdit, wCanSelect)
	VALUES('REMARK_FOR_FUNC', 'ROLL', 5, N'轉碼', 'Y', 1, GETDATE(), 'N', 'Y')
INSERT INTO mLookUp(wType, wCode, wSeqNo, wTitle, wActive, wUpdBy, wUpdDt, wCanEdit, wCanSelect)
	VALUES('REMARK_FOR_FUNC', 'B', 6, N'B數', 'Y', 1, GETDATE(), 'N', 'Y')
INSERT INTO mLookUp(wType, wCode, wSeqNo, wTitle, wActive, wUpdBy, wUpdDt, wCanEdit, wCanSelect)
	VALUES('REMARK_FOR_FUNC', 'OP', 7, N'營運', 'Y', 1, GETDATE(), 'N', 'Y')
INSERT INTO mLookUp(wType, wCode, wSeqNo, wTitle, wActive, wUpdBy, wUpdDt, wCanEdit, wCanSelect)
	VALUES('REMARK_FOR_FUNC', 'TELB', 8, N'電投', 'Y', 1, GETDATE(), 'N', 'Y')
INSERT INTO mLookUp(wType, wCode, wSeqNo, wTitle, wActive, wUpdBy, wUpdDt, wCanEdit, wCanSelect)
	VALUES('REMARK_FOR_FUNC', 'WINLOSS', 9, N'上下數', 'Y', 1, GETDATE(), 'N', 'Y')
INSERT INTO mLookUp(wType, wCode, wSeqNo, wTitle, wActive, wUpdBy, wUpdDt, wCanEdit, wCanSelect)
	VALUES('REMARK_FOR_FUNC', 'COMM', 10, N'佣金', 'Y', 1, GETDATE(), 'N', 'Y')
INSERT INTO mLookUp(wType, wCode, wSeqNo, wTitle, wActive, wUpdBy, wUpdDt, wCanEdit, wCanSelect)
	VALUES('REMARK_FOR_FUNC', 'MI', 11, N'月息', 'Y', 1, GETDATE(), 'N', 'Y')
GO