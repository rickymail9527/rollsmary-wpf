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
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_Catgy' AND  wCode = '01' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_Catgy', '01', 1, N'接觸聯絡', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_Catgy' AND  wCode = '02' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_Catgy', '02', 2, N'日常服務 I', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_Catgy' AND  wCode = '03' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_Catgy', '03', 3, N'日常服務 II', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_Catgy' AND  wCode = '04' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_Catgy', '04', 4, N'接送', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_Catgy' AND  wCode = '05' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_Catgy', '05', 5, N'應酬&約見', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_Catgy' AND  wCode = '06' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_Catgy', '06', 6, N'訂務', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_Catgy' AND  wCode = '07' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_Catgy', '07', 7, N'經理', N'','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_Status' AND  wCode = 'C' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_Status', 'C', 2, N'COMPLETE', N'已完成','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_Status' AND  wCode = 'D' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_Status', 'D', 3, N'CANCEL', N'已取消','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_Status' AND  wCode = 'P' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_Status', 'P', 1, N'PROCESS', N'處理中','Y',0, getdate(), '', '', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '0101' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '0101', 1, N'見客', N'','Y',0, getdate(), '', '01', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '0102' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '0102', 2, N'不便打擾', N'','Y',0, getdate(), '', '01', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '0103' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '0103', 3, N'Cold Call', N'','Y',0, getdate(), '', '01', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '0201' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '0201', 4, N'查詢', N'','Y',0, getdate(), '', '02', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '0202' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '0202', 5, N'戶口事宜', N'','Y',0, getdate(), '', '02', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '0203' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '0203', 6, N'微信/電話', N'','Y',0, getdate(), '', '02', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '0204' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '0204', 7, N'賭廳事宜', N'','Y',0, getdate(), '', '02', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '0205' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '0205', 8, N'酒店事宜', N'','Y',0, getdate(), '', '02', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '0206' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '0206', 9, N'遞送/代購/繳費', N'','Y',0, getdate(), '', '02', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '0207' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '0207', 10, N'翻譯', N'','Y',0, getdate(), '', '02', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '0208' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '0208', 11, N'協助出碼', N'','Y',0, getdate(), '', '02', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '0209' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '0209', 12, N'優先出碼', N'','Y',0, getdate(), '', '02', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '0301' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '0301', 13, N'軟件設置/電子帳號', N'','Y',0, getdate(), '', '03', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '0302' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '0302', 14, N'陪同購物', N'','Y',0, getdate(), '', '03', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '0303' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '0303', 15, N'客戶報表', N'','Y',0, getdate(), '', '03', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '0304' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '0304', 16, N'提示', N'','Y',0, getdate(), '', '03', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '0305' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '0305', 17, N'兌換', N'','Y',0, getdate(), '', '03', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '0306' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '0306', 18, N'參觀', N'','Y',0, getdate(), '', '03', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '0307' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '0307', 19, N'手續辦理', N'','Y',0, getdate(), '', '03', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '0308' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '0308', 20, N'政府部門/第三方機構', N'','Y',0, getdate(), '', '03', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '0309' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '0309', 21, N'積分處理', N'','Y',0, getdate(), '', '03', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '0401' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '0401', 22, N'點對點', N'','Y',0, getdate(), '', '04', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '0402' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '0402', 23, N'點對點跟車', N'','Y',0, getdate(), '', '04', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '0403' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '0403', 24, N'口岸接送', N'','Y',0, getdate(), '', '04', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '0501' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '0501', 25, N'華哥約見', N'','Y',0, getdate(), '', '05', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '0502' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '0502', 26, N'客人應酬', N'','Y',0, getdate(), '', '05', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '0503' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '0503', 27, N'華哥應酬', N'','Y',0, getdate(), '', '05', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '0504' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '0504', 28, N'協助應酬', N'','Y',0, getdate(), '', '05', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '0505' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '0505', 29, N'應酬後入場', N'','Y',0, getdate(), '', '05', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '0601' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '0601', 30, N'訂務', N'','Y',0, getdate(), '', '06', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '0701' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '0701', 31, N'抽樣檢查', N'','Y',0, getdate(), '', '07', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '0702' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '0702', 32, N'協助客人', N'','Y',0, getdate(), '', '07', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '0703' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '0703', 33, N'協助員工', N'','Y',0, getdate(), '', '07', 'N','Y') END
IF NOT EXISTS (SELECT * FROM mLookUp Where wType ='Serv_SubCatgy' AND  wCode = '0704' ) BEGIN
 INSERT INTO mLookUp (wType, wCode, wSeqNo, wTitle, wDescr, wActive, wUpdBy, wUpdDt, wUserLineGrp, wParentCode, wCanEdit, wCanSelect)
VALUES('Serv_SubCatgy', '0704', 34, N'客人資訊', N'','Y',0, getdate(), '', '07', 'N','Y') END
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
