IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='BREAK_TYPE' AND  wCode = 'END' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('BREAK_TYPE', 'END', 2, N'結束', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='BREAK_TYPE' AND  wCode = 'START' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('BREAK_TYPE', 'START', 1, N'開始', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='FLOOR_STATUS' AND  wCode = 'ARRIVED' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('FLOOR_STATUS', 'ARRIVED', 3, N'到達目的地', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='FLOOR_STATUS' AND  wCode = 'ONGOING' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('FLOOR_STATUS', 'ONGOING', 2, N'前往中', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='FLOOR_STATUS' AND  wCode = 'ONSITE' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('FLOOR_STATUS', 'ONSITE', 1, N'駐場', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='LOCATIONTYPE' AND  wCode = 'COMPNO' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('LOCATIONTYPE', 'COMPNO', 1, N'場館', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='LOCATIONTYPE' AND  wCode = 'HOTEL' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('LOCATIONTYPE', 'HOTEL', 3, N'酒店', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='LOCATIONTYPE' AND  wCode = 'OFFICE' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('LOCATIONTYPE', 'OFFICE', 2, N'OFFICE', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='LOCATIONTYPE' AND  wCode = 'OTHER' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('LOCATIONTYPE', 'OTHER', 4, N'其他', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='NON_JOB_TYPE' AND  wCode = 'BRIEFING' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('NON_JOB_TYPE', 'BRIEFING', 1, N'BRIEFING', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='NON_JOB_TYPE' AND  wCode = 'COLDCALL' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('NON_JOB_TYPE', 'COLDCALL', 3, N'Cold Call', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='NON_JOB_TYPE' AND  wCode = 'OTHER' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('NON_JOB_TYPE', 'OTHER', 4, N'其他', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='NON_JOB_TYPE' AND  wCode = 'PREPARE' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('NON_JOB_TYPE', 'PREPARE', 2, N'準備物資', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_Catgy' AND  wCode = '1' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_Catgy', '1', 1, N'接觸聯絡', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_Catgy' AND  wCode = '2' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_Catgy', '2', 1, N'日常服務 I', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_Catgy' AND  wCode = '3' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_Catgy', '3', 1, N'日常服務 II', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_Catgy' AND  wCode = '4' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_Catgy', '4', 1, N'接送', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_Catgy' AND  wCode = '5' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_Catgy', '5', 1, N'應酬&約見', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_Catgy' AND  wCode = '6' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_Catgy', '6', 1, N'訂務', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_Catgy' AND  wCode = '7' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_Catgy', '7', 1, N'經理', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_Status' AND  wCode = 'C' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_Status', 'C', 2, N'COMPLETE', N'已完成','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_Status' AND  wCode = 'D' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_Status', 'D', 3, N'CANCEL', N'已取消','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_Status' AND  wCode = 'P' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_Status', 'P', 1, N'PROCESS', N'處理中','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '101' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '101', 1, N'見客', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '102' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '102', 1, N'不便打擾', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '103' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '103', 1, N'Cold Call', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '201' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '201', 1, N'查詢', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '202' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '202', 1, N'戶口事宜', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '203' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '203', 1, N'微信/電話', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '204' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '204', 1, N'賭廳事宜', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '205' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '205', 1, N'酒店事宜', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '206' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '206', 1, N'遞送/代購/繳費', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '207' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '207', 1, N'翻譯', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '208' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '208', 1, N'協助出碼', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '209' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '209', 1, N'優先出碼', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '301' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '301', 1, N'軟件設置/電子帳號', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '302' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '302', 1, N'陪同購物', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '303' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '303', 1, N'客戶報表', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '304' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '304', 1, N'提示', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '305' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '305', 1, N'兌換', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '306' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '306', 1, N'參觀', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '307' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '307', 1, N'手續辦理', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '308' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '308', 1, N'政府部門/第三方機構', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '309' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '309', 1, N'積分處理', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '401' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '401', 1, N'點對點', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '402' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '402', 1, N'點對點跟車', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '403' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '403', 1, N'口岸接送', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '501' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '501', 1, N'華哥約見', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '502' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '502', 1, N'客人應酬', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '503' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '503', 1, N'華哥應酬', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '504' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '504', 1, N'協助應酬', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '505' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '505', 1, N'應酬後入場', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '601' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '601', 1, N'訂務', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '701' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '701', 1, N'抽樣檢查', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '702' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '702', 1, N'協助客人', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '703' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '703', 1, N'協助員工', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '704' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '704', 1, N'客人資訊', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='TOUCH_STATUS' AND  wCode = 'D' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('TOUCH_STATUS', 'D', 3, N'DONTDISTURB ', N'不便打擾','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='TOUCH_STATUS' AND  wCode = 'L' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('TOUCH_STATUS', 'L', 4, N'LEFT ', N'已離場','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='TOUCH_STATUS' AND  wCode = 'N' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('TOUCH_STATUS', 'N', 1, N'NOT_TOUCHED', N'未接觸','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='TOUCH_STATUS' AND  wCode = 'T' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('TOUCH_STATUS', 'T', 2, N'TOUCHED ', N'已接觸','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='TOUCH_TYPE' AND  wCode = 'ONSITE' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('TOUCH_TYPE', 'ONSITE', 1, N'現場接觸', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='TOUCH_TYPE' AND  wCode = 'PHONE' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('TOUCH_TYPE', 'PHONE', 2, N'電話', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='WORK_TYPE' AND  wCode = '24HR' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('WORK_TYPE', '24HR', 9, N'跟24', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='WORK_TYPE' AND  wCode = 'ATTENDANCE' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('WORK_TYPE', 'ATTENDANCE', 4, N'工作打卡', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='WORK_TYPE' AND  wCode = 'BREAK' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('WORK_TYPE', 'BREAK', 3, N'休息', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='WORK_TYPE' AND  wCode = 'MEET' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('WORK_TYPE', 'MEET', 7, N'應酬/約見', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='WORK_TYPE' AND  wCode = 'MOVE' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('WORK_TYPE', 'MOVE', 5, N'位置轉移', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='WORK_TYPE' AND  wCode = 'NONAGENTJOB' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('WORK_TYPE', 'NONAGENTJOB', 6, N'非戶口工作', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='WORK_TYPE' AND  wCode = 'OFFDUTY' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('WORK_TYPE', 'OFFDUTY', 2, N'下班', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='WORK_TYPE' AND  wCode = 'ONDUTY' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('WORK_TYPE', 'ONDUTY', 1, N'上班', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='WORK_TYPE' AND  wCode = 'ONSITE' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('WORK_TYPE', 'ONSITE', 10, N'駐場', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='WORK_TYPE' AND  wCode = 'OTHER' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('WORK_TYPE', 'OTHER', 8, N'其他', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM crm.dbo.mLookUp Where wType ='LOCATION' AND  wCode = 'MACAU' AND wLangCd = 'zh-tw' ) BEGIN
INSERT INTO crm.dbo.mLookUp VALUES('LOCATION','MACAU','MFM','zh-tw',1,N'澳門半島',N'地方', 'A', 'Y', 'Y', 1, getdate(),1,getdate()) END
IF NOT EXISTS (SELECT * FROM crm.dbo.mLookUp Where wType ='LOCATION' AND  wCode = 'TAIPA' AND wLangCd = 'zh-tw' ) BEGIN
INSERT INTO crm.dbo.mLookUp VALUES('LOCATION','TAIPA','MFM','zh-tw',2,N'氹仔',N'地方', 'A', 'Y', 'Y', 1, getdate(),1,getdate()) END
