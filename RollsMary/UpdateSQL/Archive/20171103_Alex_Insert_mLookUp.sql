IF (SELECT COUNT(*) FROM dbo.mLookUp WHERE wType = 'UserEnquiryType' AND wCode = 'APISUNCRM_GETAGENTCODEIN') = 0
BEGIN
	INSERT INTO dbo.mLookUp
	(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('UserEnquiryType','APISUNCRM_GETAGENTCODEIN','245',N'APISUNCRM 1.1 戶口號碼',N'','Y','0',dbo.fnUTC8Now(),'','','N','Y')
END

IF (SELECT COUNT(*) FROM dbo.mLookUp WHERE wType = 'UserEnquiryType' AND wCode = 'APISUNCRM_GETAGENTPROFILE') = 0
BEGIN
	INSERT INTO dbo.mLookUp
	(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('UserEnquiryType','APISUNCRM_GETAGENTPROFILE','246',N'APISUNCRM 1.2 戶口資料',N'','Y','0',dbo.fnUTC8Now(),'','','N','Y')
END

IF (SELECT COUNT(*) FROM dbo.mLookUp WHERE wType = 'UserEnquiryType' AND wCode = 'APISUNCRM_GETAGENTIMAGE') = 0
BEGIN
	INSERT INTO dbo.mLookUp
	(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('UserEnquiryType','APISUNCRM_GETAGENTIMAGE','247',N'APISUNCRM 1.3 戶口圖片',N'','Y','0',dbo.fnUTC8Now(),'','','N','Y')
END

IF (SELECT COUNT(*) FROM dbo.mLookUp WHERE wType = 'UserEnquiryType' AND wCode = 'APISUNCRM_GETAGENTPERFORMANCE') = 0
BEGIN
	INSERT INTO dbo.mLookUp
	(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('UserEnquiryType','APISUNCRM_GETAGENTPERFORMANCE','248',N'APISUNCRM 1.4 戶口表現',N'','Y','0',dbo.fnUTC8Now(),'','','N','Y')
END

IF (SELECT COUNT(*) FROM dbo.mLookUp WHERE wType = 'UserEnquiryType' AND wCode = 'APISUNCRM_GETAGENTCREDIT') = 0
BEGIN
	INSERT INTO dbo.mLookUp
	(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('UserEnquiryType','APISUNCRM_GETAGENTCREDIT','249',N'APISUNCRM 1.5 戶口批額',N'','Y','0',dbo.fnUTC8Now(),'','','N','Y')
END

IF (SELECT COUNT(*) FROM dbo.mLookUp WHERE wType = 'UserEnquiryType' AND wCode = 'APISUNCRM_GETAGENTCHECKIN') = 0
BEGIN
	INSERT INTO dbo.mLookUp
	(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('UserEnquiryType','APISUNCRM_GETAGENTCHECKIN','250',N'APISUNCRM 1.6 戶口入場紀錄',N'','Y','0',dbo.fnUTC8Now(),'','','N','Y')
END

IF (SELECT COUNT(*) FROM dbo.mLookUp WHERE wType = 'UserEnquiryType' AND wCode = 'APISUNCRM_GETGAMINGPRODUCTS') = 0
BEGIN
	INSERT INTO dbo.mLookUp
	(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('UserEnquiryType','APISUNCRM_GETGAMINGPRODUCTS','251',N'APISUNCRM 1.7 博彩產品',N'','Y','0',dbo.fnUTC8Now(),'','','N','Y')
END

IF (SELECT COUNT(*) FROM dbo.mLookUp WHERE wType = 'UserEnquiryType' AND wCode = 'APISUNCRM_GETAGENTEXPENSES') = 0
BEGIN
	INSERT INTO dbo.mLookUp
	(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('UserEnquiryType','APISUNCRM_GETAGENTEXPENSES','252',N'APISUNCRM 1.8 戶口消費',N'','Y','0',dbo.fnUTC8Now(),'','','N','Y')
END

IF (SELECT COUNT(*) FROM dbo.mLookUp WHERE wType = 'UserEnquiryType' AND wCode = 'APISUNCRM_GETAGENTLASTACTIVITY') = 0
BEGIN
	INSERT INTO dbo.mLookUp
	(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('UserEnquiryType','APISUNCRM_GETAGENTLASTACTIVITY','253',N'APISUNCRM 1.9 最後活動詳細',N'','Y','0',dbo.fnUTC8Now(),'','','N','Y')
END

IF (SELECT COUNT(*) FROM dbo.mLookUp WHERE wType = 'UserEnquiryType' AND wCode = 'APISUNCRM_GETCHECKINACTIVITIES') = 0
BEGIN
	INSERT INTO dbo.mLookUp
	(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('UserEnquiryType','APISUNCRM_GETCHECKINACTIVITIES','254',N'APISUNCRM 1.10 入場動態',N'','Y','0',dbo.fnUTC8Now(),'','','N','Y')
END

IF (SELECT COUNT(*) FROM dbo.mLookUp WHERE wType = 'UserEnquiryType' AND wCode = 'APISUNCRM_GETAGENTFAVVIPHOTEL') = 0
BEGIN
	INSERT INTO dbo.mLookUp
	(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('UserEnquiryType','APISUNCRM_GETAGENTFAVVIPHOTEL','255',N'APISUNCRM 1.11 喜好酒店',N'','Y','0',dbo.fnUTC8Now(),'','','N','Y')
END

IF (SELECT COUNT(*) FROM dbo.mLookUp WHERE wType = 'UserEnquiryType' AND wCode = 'APISUNCRM_GETAGENTSCHEDULE') = 0
BEGIN
	INSERT INTO dbo.mLookUp
	(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('UserEnquiryType','APISUNCRM_GETAGENTSCHEDULE','256',N'APISUNCRM 1.12 行程',N'','Y','0',dbo.fnUTC8Now(),'','','N','Y')
END

IF (SELECT COUNT(*) FROM dbo.mLookUp WHERE wType = 'UserEnquiryType' AND wCode = 'APISUNCRM_GETAGENTTREEVIEW') = 0
BEGIN
	INSERT INTO dbo.mLookUp
	(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('UserEnquiryType','APISUNCRM_GETAGENTTREEVIEW','257',N'APISUNCRM 1.13 戶口樹狀圖',N'','Y','0',dbo.fnUTC8Now(),'','','N','Y')
END

IF (SELECT COUNT(*) FROM dbo.mLookUp WHERE wType = 'UserEnquiryType' AND wCode = 'APISUNCRM_GETAGENTCOMMENT') = 0
BEGIN
	INSERT INTO dbo.mLookUp
	(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('UserEnquiryType','APISUNCRM_GETAGENTCOMMENT','258',N'APISUNCRM 1.14 投訴，意見，戶口跟進事件',N'','Y','0',dbo.fnUTC8Now(),'','','N','Y')
END

IF (SELECT COUNT(*) FROM dbo.mLookUp WHERE wType = 'UserEnquiryType' AND wCode = 'APISUNCRM_GETAGENTMEETUP') = 0
BEGIN
	INSERT INTO dbo.mLookUp
	(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('UserEnquiryType','APISUNCRM_GETAGENTMEETUP','259',N'APISUNCRM 1.15 客戶接觸/禮遇',N'','Y','0',dbo.fnUTC8Now(),'','','N','Y')
END

IF (SELECT COUNT(*) FROM dbo.mLookUp WHERE wType = 'UserEnquiryType' AND wCode = 'APISUNCRM_GETAGENTPREFERENCE') = 0
BEGIN
	INSERT INTO dbo.mLookUp
	(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('UserEnquiryType','APISUNCRM_GETAGENTPREFERENCE','260',N'APISUNCRM 1.16 客人喜好',N'','Y','0',dbo.fnUTC8Now(),'','','N','Y')
END

IF (SELECT COUNT(*) FROM dbo.mLookUp WHERE wType = 'UserEnquiryType' AND wCode = 'APISUNCRM_GETSHOPPINGRECORD') = 0
BEGIN
	INSERT INTO dbo.mLookUp
	(wType,wCode,wSeqNo,wTitle,wDescr,wActive,wUpdBy,wUpdDt,wUserLineGrp,wParentCode,wCanEdit,wCanSelect)
	VALUES('UserEnquiryType','APISUNCRM_GETSHOPPINGRECORD','261',N'APISUNCRM 1.17 客人購物紀錄',N'','Y','0',dbo.fnUTC8Now(),'','','N','Y')
END