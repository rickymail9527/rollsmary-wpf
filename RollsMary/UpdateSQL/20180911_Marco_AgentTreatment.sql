-- Master 
------------------------------------------------
/*
	-- Region Master mProfileAgent_RegionSet
	--x 蘭桂坊, MGM33, 銀河卡利, 撲克王, 中央賬房, 馬尼拉財務, 菲律賓中央帳房, 晨麗撲克王, 索菲特

	/****** Object:  Table [dbo].[mProfileAgent_RegionSet]    Script Date: 26/10/2018 12:46:25 ******/
	SET ANSI_NULLS ON
	GO

	SET QUOTED_IDENTIFIER ON
	GO

	CREATE TABLE [dbo].[mProfileAgent_RegionSet](
		[RowID] [BIGINT] IDENTITY(1,1) NOT NULL,
		[wSetType] [VARCHAR](15) NOT NULL,
		[wRegionGrp] [VARCHAR](15) NOT NULL,
		[wGroupName] [NVARCHAR](20) NOT NULL,
		[wLocGrp] [VARCHAR](15) NOT NULL,
		[wCompNo] [INT] NOT NULL,
		[wCageCodeIn] [VARCHAR](14) NOT NULL,
		[wStatus] [CHAR](1) NOT NULL,
		[wUpdDt] [DATETIME2](7) NOT NULL,
		[wUpdBy] [BIGINT] NOT NULL,
	 CONSTRAINT [PK_ProfileAgent_LocSet] PRIMARY KEY CLUSTERED 
	(
		[RowID] ASC
	)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [OLTP_DFG]
	) ON [OLTP_DFG]
	GO

	ALTER TABLE [dbo].[mProfileAgent_RegionSet] ADD  CONSTRAINT [DF_mProfileAgent_LocSet_wStatus]  DEFAULT ('A') FOR [wStatus]
	GO

	----------------------------------
	INSERT INTO dbo.mProfileAgent_LocSet
			(wSetType, wRegionGrp, wGroupName, wLocSeq, wLocGrp, wCompNo, wCageCodeIn, wStatus, wUpdDt, wUpdBy)
		--- 澳門
		SELECT 'MTHEND', 'macau', N'澳門', 1, 'mac001', c.wCompNo, cg.wCageCodeIn, 'A', GETDATE(), 1000000124
		FROM dbo.mCompany c INNER JOIN dbo.mCage cg ON cg.wCompNo=c.wCompNo
		WHERE c.wStatus='A' AND c.wCompNo IN (22, 60, 61, 18, 70) UNION ALL
		SELECT 'MTHEND', 'macau', N'澳門', 2, 'mac002', c.wCompNo, cg.wCageCodeIn, 'A', GETDATE(), 1000000124
		FROM dbo.mCompany c INNER JOIN dbo.mCage cg ON cg.wCompNo=c.wCompNo
		WHERE c.wStatus='A' AND c.wCompNo IN (16, 86, 50, 90, 10, 21, 29, 23, 28, 80, 27) UNION ALL
		SELECT 'MTHEND', 'macau', N'澳門', 3, 'mac003', c.wCompNo, cg.wCageCodeIn, 'A', GETDATE(), 1000000124
		FROM dbo.mCompany c LEFT JOIN dbo.mCage cg ON cg.wCompNo=c.wCompNo
		WHERE c.wStatus='A' AND c.wCompNo IN (40) UNION ALL
		SELECT 'MTHEND', 'macau', N'澳門', 4, 'mac004', c.wCompNo, cg.wCageCodeIn, 'A', GETDATE(), 1000000124
		FROM dbo.mCompany c LEFT JOIN dbo.mCage cg ON cg.wCompNo=c.wCompNo
		WHERE c.wStatus='A' AND c.wCompNo IN (25, 26) UNION ALL
		SELECT 'MTHEND', 'macau', N'澳門', 5, 'mac005', c.wCompNo, cg.wCageCodeIn, 'A', GETDATE(), 1000000124
		FROM dbo.mCompany c LEFT JOIN dbo.mCage cg ON cg.wCompNo=c.wCompNo
		WHERE c.wStatus='A' AND c.wCompNo IN (85) UNION ALL
		--- 馬尼拉
		SELECT 'MTHEND', 'philip', N'菲律賓', 6, 'philip001', c.wCompNo, cg.wCageCodeIn, 'A', GETDATE(), 1000000124
		FROM dbo.mCompany c INNER JOIN dbo.mCage cg ON cg.wCompNo=c.wCompNo
		WHERE c.wStatus='A' AND c.wCompNo IN (36,33,34,43) UNION ALL
		SELECT 'MTHEND', 'philip', N'菲律賓', 7, 'philip002', c.wCompNo, cg.wCageCodeIn, 'A', GETDATE(), 1000000124
		FROM dbo.mCompany c INNER JOIN dbo.mCage cg ON cg.wCompNo=c.wCompNo
		WHERE c.wStatus='A' AND c.wCompNo IN (30) UNION ALL
		--- 海外
		SELECT 'MTHEND', 'foreign', N'海外', 8, 'aust001', c.wCompNo, cg.wCageCodeIn, 'A', GETDATE(), 1000000124
		FROM dbo.mCompany c INNER JOIN dbo.mCage cg ON cg.wCompNo=c.wCompNo
		WHERE c.wStatus='A' AND c.wCompNo IN (31,53) UNION ALL
		SELECT 'MTHEND', 'foreign', N'海外', 9, 'kor001', c.wCompNo, cg.wCageCodeIn, 'A', GETDATE(), 1000000124
		FROM dbo.mCompany c INNER JOIN dbo.mCage cg ON cg.wCompNo=c.wCompNo
		WHERE c.wStatus='A' AND c.wCompNo IN (35,42) UNION ALL
		SELECT 'MTHEND', 'foreign', N'海外', 10, 'viet001', c.wCompNo, cg.wCageCodeIn, 'A', GETDATE(), 1000000124
		FROM dbo.mCompany c INNER JOIN dbo.mCage cg ON cg.wCompNo=c.wCompNo
		WHERE c.wStatus='A' AND c.wCompNo IN (51) UNION ALL
		SELECT 'MTHEND', 'foreign', N'海外', 11, 'camb001', c.wCompNo, cg.wCageCodeIn, 'A', GETDATE(), 1000000124
		FROM dbo.mCompany c INNER JOIN dbo.mCage cg ON cg.wCompNo=c.wCompNo
		WHERE c.wStatus='A' AND c.wCompNo IN (52)
*/

/*
	SELECT * 
	FROM mProfileAgent_RegionSet
	WHERE wSetType='MTHEND' AND wRegionGrp='macau' AND wSetCode='mac001'

	/*
		SELECT * 
		INTO #sCompCurr
		FROM (
			 SELECT wCompNo, 'HKD' AS wCurrCode FROM dbo.mCompany c WHERE c.wStatus='A' AND c.wLocationGrp='mac01' UNION ALL
			 SELECT wCompNo, 'CNY' FROM dbo.mCompany c WHERE c.wStatus='A' AND c.wLocationGrp='mac01' UNION ALL
			 SELECT wCompNo, 'HKD' FROM dbo.mCompany c WHERE c.wStatus='A' AND c.wLocationGrp='philip02' AND c.wCompNo NOT IN (30) UNION ALL
			 SELECT wCompNo, 'CNY' FROM dbo.mCompany c WHERE c.wStatus='A' AND c.wLocationGrp='philip02' UNION ALL
			 SELECT wCompNo, 'PHP' FROM dbo.mCompany c WHERE c.wStatus='A' AND c.wLocationGrp='philip02' AND c.wCompNo NOT IN (30) UNION ALL
			 SELECT wCompNo, 'TWD' FROM dbo.mCompany c WHERE c.wStatus='A' AND c.wLocationGrp='philip02' AND c.wCompNo IN (43) UNION ALL
			 SELECT wCompNo, 'AUD' FROM dbo.mCompany c WHERE c.wStatus='A' AND c.wLocationGrp='aust01' UNION ALL
			 SELECT wCompNo, 'HKD' FROM dbo.mCompany c WHERE c.wStatus='A' AND c.wLocationGrp='aust01' UNION ALL
			 SELECT wCompNo, 'CNY' FROM dbo.mCompany c WHERE c.wStatus='A' AND c.wLocationGrp='aust01' UNION ALL
			 SELECT wCompNo, 'KRW' FROM dbo.mCompany c WHERE c.wStatus='A' AND c.wLocationGrp='kor01' UNION ALL
			 SELECT wCompNo, 'CNY' FROM dbo.mCompany c WHERE c.wStatus='A' AND c.wLocationGrp='kor01' UNION ALL
			 SELECT wCompNo, 'HKD' FROM dbo.mCompany c WHERE c.wStatus='A' AND c.wLocationGrp='viet01' UNION ALL
			 SELECT wCompNo, 'CNY' FROM dbo.mCompany c WHERE c.wStatus='A' AND c.wLocationGrp='viet01' UNION ALL
			 SELECT wCompNo, 'USD' FROM dbo.mCompany c WHERE c.wStatus='A' AND c.wLocationGrp='camb01' UNION ALL
			 SELECT wCompNo, 'HKD' FROM dbo.mCompany c WHERE c.wStatus='A' AND c.wLocationGrp='camb01' UNION ALL
			 SELECT wCompNo, 'CNY' FROM dbo.mCompany c WHERE c.wStatus='A' AND c.wLocationGrp='camb01' 
		) AS a

		IF OBJECT_ID('tempdb..#sCompCurr') IS NOT NULL
		DROP TABLE #sCompCurr
	*/

	--SELECT * FROM mProfileAgent_MthEnd

	INSERT INTO mProfileAgent_MthEnd
			(wRegionGrp, wCompNo, wCageCodeIn, wCurrCode, wGradeType, wTreatmentGrade, wCommBase, wPointBase, wStatus, wCreateDt, wUpdDt, wTerminateDt, wUpdBy)
		-- macau, set 001
		SELECT r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'HKD', 'CASH', 'CLASS_1', 100, 10, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='MACAU' AND r.wSetCode='mac001' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'HKD', 'CASH', 'CLASS_2', 100, 10, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='MACAU' AND r.wSetCode='mac001' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'HKD', 'MARKER', 'CLASS_3', 85, 10, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='MACAU' AND r.wSetCode='mac001' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'CNY', 'CASH', 'CLASS_1', 105, 10, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='MACAU' AND r.wSetCode='mac001' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'CNY', 'CASH', 'CLASS_2', 105, 10, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='MACAU' AND r.wSetCode='mac001' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'CNY', 'MARKER', 'CLASS_3', 85, 10, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='MACAU' AND r.wSetCode='mac001' UNION ALL
		-- macau, set 002
		SELECT r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'HKD', 'CASH', 'CLASS_1', 110, 5, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='MACAU' AND r.wSetCode='mac002' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'HKD', 'CASH', 'CLASS_2', 105, 5, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='MACAU' AND r.wSetCode='mac002' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'HKD', 'MARKER', 'CLASS_3', 90, 5, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='MACAU' AND r.wSetCode='mac002' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'CNY', 'CASH', 'CLASS_1', 115, 5, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='MACAU' AND r.wSetCode='mac002' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'CNY', 'CASH', 'CLASS_2', 110, 5, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='MACAU' AND r.wSetCode='mac002' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'CNY', 'MARKER', 'CLASS_3', 90, 5, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='MACAU' AND r.wSetCode='mac002' UNION ALL
		-- macau, set 003
		SELECT r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'HKD', 'CASH', 'CLASS_1', 115, 5, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='MACAU' AND r.wSetCode='mac003' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'HKD', 'CASH', 'CLASS_2', 115, 5, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='MACAU' AND r.wSetCode='mac003' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'HKD', 'MARKER', 'CLASS_3', 90, 5, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='MACAU' AND r.wSetCode='mac003' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'CNY', 'CASH', 'CLASS_1', 120, 5, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='MACAU' AND r.wSetCode='mac003' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'CNY', 'CASH', 'CLASS_2', 120, 5, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='MACAU' AND r.wSetCode='mac003' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'CNY', 'MARKER', 'CLASS_3', 90, 5, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='MACAU' AND r.wSetCode='mac003' UNION ALL 
		-- macau, set 004
		SELECT r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'HKD', 'CASH', 'CLASS_1', 125, 0, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='MACAU' AND r.wSetCode='mac004' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'HKD', 'CASH', 'CLASS_2', 125, 0, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='MACAU' AND r.wSetCode='mac004' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'HKD', 'MARKER', 'CLASS_3', 105, 0, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='MACAU' AND r.wSetCode='mac004' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'CNY', 'CASH', 'CLASS_1', 130, 0, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='MACAU' AND r.wSetCode='mac004' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'CNY', 'CASH', 'CLASS_2', 130, 0, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='MACAU' AND r.wSetCode='mac004' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'CNY', 'MARKER', 'CLASS_3', 105, 0, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='MACAU' AND r.wSetCode='mac004' UNION ALL 
		-- macau, set 005
		SELECT r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'HKD', 'CASH', 'CLASS_1', 115, 5, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='MACAU' AND r.wSetCode='mac005' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'HKD', 'CASH', 'CLASS_2', 110, 5, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='MACAU' AND r.wSetCode='mac005' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'HKD', 'MARKER', 'CLASS_3', 95, 5, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='MACAU' AND r.wSetCode='mac005' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'CNY', 'CASH', 'CLASS_1', 120, 5, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='MACAU' AND r.wSetCode='mac005' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'CNY', 'CASH', 'CLASS_2', 115, 5, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='MACAU' AND r.wSetCode='mac005' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'CNY', 'MARKER', 'CLASS_3', 95, 5, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='MACAU' AND r.wSetCode='mac005' UNION ALL 
	
		-- philip, set 001
		SELECT r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'PHP', 'CASH', 'CLASS_1', 140, 0, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='PHILIP' AND r.wSetCode='philip001' AND r.wCompNo NOT IN (30) UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'PHP', 'CASH', 'CLASS_2', 135, 0, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='PHILIP' AND r.wSetCode='philip001' AND r.wCompNo NOT IN (30) UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'PHP', 'MARKER', 'CLASS_3', 120, 0, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='PHILIP' AND r.wSetCode='philip001' AND r.wCompNo NOT IN (30) UNION ALL
		SELECT r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'TWD', 'CASH', 'CLASS_1', 150, 10, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='PHILIP' AND r.wSetCode='philip001' AND r.wCompNo IN (43) UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'TWD', 'CASH', 'CLASS_2', 150, 10, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='PHILIP' AND r.wSetCode='philip001' AND r.wCompNo IN (43) UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'TWD', 'MARKER', 'CLASS_3', 130, 10, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='PHILIP' AND r.wSetCode='philip001' AND r.wCompNo IN (43) UNION ALL
		SELECT r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'HKD', 'CASH', 'CLASS_1', 175, 5, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='PHILIP' AND r.wSetCode='philip001' AND r.wCompNo NOT IN (30) UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'HKD', 'CASH', 'CLASS_2', 170, 5, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='PHILIP' AND r.wSetCode='philip001' AND r.wCompNo NOT IN (30) UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'HKD', 'MARKER', 'CLASS_3', 145, 5, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='PHILIP' AND r.wSetCode='philip001' AND r.wCompNo NOT IN (30) UNION ALL
		SELECT r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'CNY', 'CASH', 'CLASS_1', 185, 5, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='PHILIP' AND r.wSetCode='philip001' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'CNY', 'CASH', 'CLASS_2', 180, 5, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='PHILIP' AND r.wSetCode='philip001' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'CNY', 'MARKER', 'CLASS_3', 155, 5, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='PHILIP' AND r.wSetCode='philip001' UNION ALL
		SELECT r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'CNY', 'CASH', 'CLASS_1', 185, 5, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='PHILIP' AND r.wSetCode='philip002' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'CNY', 'CASH', 'CLASS_2', 180, 5, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='PHILIP' AND r.wSetCode='philip002' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'CNY', 'MARKER', 'CLASS_3', 155, 5, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='PHILIP' AND r.wSetCode='philip002' UNION ALL
	
		-- Foreign, aust, set 001
		SELECT r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'AUD', 'CASH', 'CLASS_1', 160, 5, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='FOREIGN' AND r.wSetCode='aust001' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'AUD', 'CASH', 'CLASS_2', 160, 5, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='FOREIGN' AND r.wSetCode='aust001' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'AUD', 'MARKER', 'CLASS_3', 150, 5, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='FOREIGN' AND r.wSetCode='aust001' UNION ALL	
		SELECT r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'HKD', 'CASH', 'CLASS_1', 160, 5, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='FOREIGN' AND r.wSetCode='aust001' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'HKD', 'CASH', 'CLASS_2', 160, 5, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='FOREIGN' AND r.wSetCode='aust001' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'HKD', 'MARKER', 'CLASS_3', 150, 5, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='FOREIGN' AND r.wSetCode='aust001' UNION ALL
		SELECT r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'CNY', 'CASH', 'CLASS_1', 160, 5, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='FOREIGN' AND r.wSetCode='aust001' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'CNY', 'CASH', 'CLASS_2', 160, 5, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='FOREIGN' AND r.wSetCode='aust001' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'CNY', 'MARKER', 'CLASS_3', 150, 5, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='FOREIGN' AND r.wSetCode='aust001' UNION ALL

		-- Foreign, kor, set 002
		SELECT r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'KRW', 'CASH', 'CLASS_1', 160, 0, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='FOREIGN' AND r.wSetCode='kor001' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'KRW', 'CASH', 'CLASS_2', 160, 0, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='FOREIGN' AND r.wSetCode='kor001' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'KRW', 'MARKER', 'CLASS_3', 140, 0, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='FOREIGN' AND r.wSetCode='kor001' UNION ALL	
		SELECT r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'CNY', 'CASH', 'CLASS_1', 160, 0, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='FOREIGN' AND r.wSetCode='kor001' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'CNY', 'CASH', 'CLASS_2', 160, 0, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='FOREIGN' AND r.wSetCode='kor001' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'CNY', 'MARKER', 'CLASS_3', 140, 0, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='FOREIGN' AND r.wSetCode='kor001' UNION ALL	

		-- Foreign, viet, set 003
		SELECT r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'HKD', 'CASH', 'CLASS_1', 160, 0, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='FOREIGN' AND r.wSetCode='viet001' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'HKD', 'CASH', 'CLASS_2', 160, 0, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='FOREIGN' AND r.wSetCode='viet001' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'HKD', 'MARKER', 'CLASS_3', 140, 0, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='FOREIGN' AND r.wSetCode='viet001' UNION ALL	
		SELECT r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'CNY', 'CASH', 'CLASS_1', 160, 0, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='FOREIGN' AND r.wSetCode='viet001' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'CNY', 'CASH', 'CLASS_2', 160, 0, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='FOREIGN' AND r.wSetCode='viet001' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'CNY', 'MARKER', 'CLASS_3', 140, 0, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='FOREIGN' AND r.wSetCode='viet001' UNION ALL	

		-- Foreign, camb, set 004
		SELECT r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'USD', 'CASH', 'CLASS_1', 160, 0, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='FOREIGN' AND r.wSetCode='camb001' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'USD', 'CASH', 'CLASS_2', 160, 0, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='FOREIGN' AND r.wSetCode='camb001' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'USD', 'MARKER', 'CLASS_3', 145, 0, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='FOREIGN' AND r.wSetCode='camb001' UNION ALL	
		SELECT r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'HKD', 'CASH', 'CLASS_1', 160, 0, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='FOREIGN' AND r.wSetCode='camb001' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'HKD', 'CASH', 'CLASS_2', 160, 0, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='FOREIGN' AND r.wSetCode='camb001' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'HKD', 'MARKER', 'CLASS_3', 145, 0, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='FOREIGN' AND r.wSetCode='camb001' UNION ALL	
		SELECT r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'CNY', 'CASH', 'CLASS_1', 170, 0, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='FOREIGN' AND r.wSetCode='camb001' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'CNY', 'CASH', 'CLASS_2', 170, 0, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='FOREIGN' AND r.wSetCode='camb001' UNION ALL
		SELECT  r.wRegionGrp, r.wCompNo, r.wCageCodeIn, 'CNY', 'MARKER', 'CLASS_3', 150, 0, 'A', GETDATE(), GETDATE(), NULL, 1000000124 
		FROM mProfileAgent_RegionSet r
		WHERE r.wRegionGrp='FOREIGN' AND r.wSetCode='camb001'
*/

-- Get Location Info
	SELECT Main.wSetType, Main.wRegionGrp, main.wGroupName, main.wLocGrp,
		   LEFT(Main.RegionSet,Len(Main.RegionSet)-1) As RegionSet
	FROM
		(
			SELECT rs2.wSetType, rs2.wRegionGrp, rs2.wGroupName, rs2.wLocGrp, min(rs2.wLocSeq) as wLocSeq,
				(
					SELECT CONVERT(VARCHAR(10), rs1.wCompNo) + ',' AS [text()], CONVERT(VARCHAR(10), rs1.wCompNo) + ',' AS [text()]
					FROM dbo.mProfileAgent_RegionSet rs1

					WHERE rs1.wSetType=rs2.wSetType AND rs1.wRegionGrp=rs2.wRegionGrp AND rs1.wGroupName=rs2.wGroupName AND rs1.wLocGrp=rs2.wLocGrp
					ORDER BY rs1.wSetType, rs1.wRegionGrp, rs1.wGroupName, rs1.wLocGrp
					FOR XML PATH ('')
				) AS RegionSet
			FROM dbo.mProfileAgent_RegionSet rs2
			GROUP BY rs2.wSetType, rs2.wRegionGrp, rs2.wGroupName, rs2.wLocGrp   
		) [Main]
	ORDER BY main.wLocSeq, Main.wSetType, Main.wRegionGrp, main.wGroupName, main.wLocGrp

--  Get Master List 
;WITH cteProfileGroup AS (
	SELECT pamth.wRegionGrp,pareg.wLocGrp, MIN(wLocSeq) AS wLocSeq, pareg.wCompNo, pareg.wCageCodeIn, cg.wCName AS wCageName, pamth.wCurrCode 
	FROM dbo.mProfileAgent_MthEnd pamth
	LEFT JOIN dbo.mProfileAgent_RegionSet pareg ON pareg.wSetType='MTHEND' AND pareg.wCompNo=pamth.wCompNo AND pareg.wCageCodeIn=pamth.wCageCodeIn
	LEFT JOIN dbo.mCage cg ON cg.wCompNo = pamth.wCompNo AND cg.wCageCodeIn = pamth.wCageCodeIn
	GROUP BY pamth.wRegionGrp,pareg.wLocGrp, pareg.wCompNo, pareg.wCageCodeIn, cg.wCName, pamth.wCurrCode
)
SELECT pg.*, pmc1.wCommBase AS wClass1_CommBase, pmc1.wPointBase AS wClass1_PointBase, pmc2.wCommBase AS wClass2_CommBase, pmc2.wPointBase AS wClass2_PointBase, pmc3.wCommBase AS wClass3_CommBase, pmc3.wPointBase AS wClass3_PointBase
FROM cteProfileGroup pg
LEFT JOIN dbo.mProfileAgent_MthEnd pmc1 ON pmc1.wRegionGrp=pg.wRegionGrp AND pmc1.wCompNo = pg.wCompNo AND pmc1.wCageCodeIn = pg.wCageCodeIn AND pmc1.wCurrCode = pg.wCurrCode AND pmc1.wGradeType='CASH' AND pmc1.wTreatmentGrade='CLASS_1'
LEFT JOIN dbo.mProfileAgent_MthEnd pmc2 ON pmc2.wRegionGrp=pg.wRegionGrp AND pmc2.wCompNo = pg.wCompNo AND pmc2.wCageCodeIn = pg.wCageCodeIn AND pmc2.wCurrCode = pg.wCurrCode AND pmc2.wGradeType='CASH' AND pmc2.wTreatmentGrade='CLASS_2'
LEFT JOIN dbo.mProfileAgent_MthEnd pmc3 ON pmc3.wRegionGrp=pg.wRegionGrp AND pmc3.wCompNo = pg.wCompNo AND pmc3.wCageCodeIn = pg.wCageCodeIn AND pmc3.wCurrCode = pg.wCurrCode AND pmc3.wGradeType='MARKER' AND pmc3.wTreatmentGrade='CLASS_3'
ORDER BY pg.wLocSeq, pg.wRegionGrp, pg.wLocGrp, pg.wCageName, pg.wCurrCode

-- Entry
------------------------------------------------