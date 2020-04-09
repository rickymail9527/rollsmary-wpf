SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNMD_GetManagementCategory]
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @sCategory TABLE
    (   
	   wSorting INT,
        wSubCategory INT,
        wCategory INT,
        wCategoryName NVARCHAR(50),
        wSubCategoryName NVARCHAR(255),
	   wTypeName NVARCHAR(50),
	   wMDContactCategoryName NVARCHAR(50),
	   wType VARCHAR(50),
	   wMDContactCategory VARCHAR(50)
    );
    INSERT INTO @sCategory
    VALUES
    (1 , 1, 1, N'飯局名單', N'超過六個月轉碼過億從沒 飯局 [總監] ', N'飯局', N'業績優異接觸', 'DINNER', 'EXCELPERFCONTACT'),
    (2 , 2, 1, N'飯局名單', N'超過2000萬批額從沒 飯局 [總監] ', N'飯局', N'業績優異接觸', 'DINNER', 'EXCELPERFCONTACT'),
    (3 , 3, 1, N'飯局名單', N'過2億轉碼連升 3個月 飯局 [總監] ', N'飯局', N'業績優異接觸', 'DINNER', 'EXCELPERFCONTACT'),
    (4 , 4, 1, N'飯局名單', N'過千萬殺數連升 3個月 飯局 [總監] ', N'飯局', N'業績優異接觸', 'DINNER', 'EXCELPERFCONTACT'),
    (5 , 5, 1, N'飯局名單', N'當月殺數及轉碼排名人股東/代理/玩家 飯局 [總監] ', N'飯局', N'業績優異接觸', 'DINNER', 'EXCELPERFCONTACT'),
    (6 , 6, 1, N'飯局名單', N'新批額客戶 飯局', N'飯局', N'業績優異接觸', 'DINNER', 'EXCELPERFCONTACT'),
    (7 , 7, 1, N'飯局名單', N'當月星級/批額客戶生日 飯局', N'飯局', N'業績優異接觸', 'DINNER', 'EXCELPERFCONTACT'),
    (9 , 1, 2, N'沒批額業績優越約見名單', N'沒批額3個月平均轉碼過5000萬以上3個月沒有 約見',N'約見', N'業績優異接觸', 'MEETING', 'EXCELPERFCONTACT'),
    (8 , 2, 2, N'沒批額業績優越約見名單', N'沒批額3個月平均轉碼過1億3個月沒有 約見',N'約見', N'業績優異接觸', 'MEETING', 'EXCELPERFCONTACT'),
    (11, 3, 2, N'沒批額業績優越約見名單', N'沒批額單月轉碼過億以上6個月無沒有 約見 ',N'約見', N'業績優異接觸', 'MEETING', 'EXCELPERFCONTACT'),
    (10, 4, 2, N'沒批額業績優越約見名單', N'沒批額單月轉碼過兩億以上6個月沒有 約見 ',N'約見', N'業績優異接觸', 'MEETING', 'EXCELPERFCONTACT'),
    (14, 1, 3, N'客下約見名單', N'客下HK$300到HK$1000萬 約見 ',N'約見', N'業績優異接觸', 'MEETING', 'EXCELPERFCONTACT'),
    (13, 2, 3, N'客下約見名單', N'客下HK$1000到HK$2000萬 約見 ',N'約見', N'業績優異接觸', 'MEETING', 'EXCELPERFCONTACT'),
    (12, 3, 3, N'客下約見名單', N'客下HK$2000萬以上 約見 ',N'約見', N'業績優異接觸', 'MEETING', 'EXCELPERFCONTACT'),
    (30, 1, 4, N'大額無入場約見名單', N'大額60天無入場',N'應酬', N'不達標約見', 'ENTERTAIN', 'NOTSTANDARDCONTACT'),
    (29, 2, 4, N'大額無入場約見名單', N'大額90天無入場',N'應酬', N'不達標約見', 'ENTERTAIN', 'NOTSTANDARDCONTACT'),
    (28, 3, 4, N'大額無入場約見名單', N'大額180天無入場',N'應酬', N'不達標約見', 'ENTERTAIN', 'NOTSTANDARDCONTACT'),
    (15, 1, 5, N'星級約見名單', N'所有星級戶口每月 約見',N'約見', N'業績優異接觸', 'MEETING', 'EXCELPERFCONTACT'),
    (25, 2, 5, N'星級約見名單', N'星級60天無入場',N'應酬', N'不達標約見', 'ENTERTAIN', 'NOTSTANDARDCONTACT'),
    (24, 3, 5, N'星級約見名單', N'星級90天無入場',N'應酬', N'不達標約見', 'ENTERTAIN', 'NOTSTANDARDCONTACT'),
    (23, 4, 5, N'星級約見名單', N'星級120天無入場',N'應酬', N'不達標約見', 'ENTERTAIN', 'NOTSTANDARDCONTACT'),
    (22, 1, 6, N'轉碼下跌50%約見名單', N'上上月過億戶口上月轉碼下跌50% 約見 ',N'約見', N'不達標約見', 'MEETING', 'NOTSTANDARDCONTACT'),
    (31, 1, 7, N'新批額約見名單', N'上上月新批額-上月無轉碼',N'應酬', N'不達標約見', 'ENTERTAIN', 'NOTSTANDARDCONTACT'),
    (32, 2, 7, N'新批額約見名單', N'上上月新批額-上月轉碼不達5倍',N'應酬', N'不達標約見', 'ENTERTAIN', 'NOTSTANDARDCONTACT'),
    (16, 1, 8, N'批額約見名單', N'所有批額戶口每月 約見',N'約見', N'業績優異接觸', 'MEETING', 'EXCELPERFCONTACT'),
    (27, 2, 8, N'批額約見名單', N'批額戶口30天無轉碼 約見',N'約見', N'不達標約見', 'MEETING', 'NOTSTANDARDCONTACT'),
    (18, 3, 8, N'批額約見名單', N'批額戶口60天無轉碼 約見 [總監] ',N'約見', N'不達標約見', 'MEETING', 'NOTSTANDARDCONTACT'),
    (19, 4, 8, N'批額約見名單', N'批額戶口連續 3個月不達五倍 約見 [總監] ',N'約見', N'不達標約見', 'MEETING', 'NOTSTANDARDCONTACT'),
    (26, 5, 8, N'批額約見名單', N'批額300以上3個月內或從沒 約見',N'約見', N'不達標約見', 'MEETING', 'NOTSTANDARDCONTACT'),
    (17, 6, 8, N'批額約見名單', N'批額500以上12個月內或從沒 約見 [總監] ',N'約見', N'不達標約見', 'MEETING', 'NOTSTANDARDCONTACT'),
    (20, 1, 9, N'連續 3個月轉碼下跌約見名單', N'(批額/星級) 連續 3個月轉碼下跌 約見 [總監] ',N'約見', N'不達標約見', 'MEETING', 'NOTSTANDARDCONTACT'),
    (21, 1, 10, N'12個月內或從沒約見名單', N'(批額/星級) 12個月內或從沒 約見 [總監] ',N'約見', N'不達標約見', 'MEETING', 'NOTSTANDARDCONTACT'),
    (33, 1, 11, N'指定飯局名單', N'指定飯局',N'指定飯局', N'指定飯局', 'APPOINTDINNER', 'APPOINTCONTACT'),
    (98, 1, 12, N'投訴/意見/需求', N'投訴',N'投訴', N'','COMPLAINT',''),
    (99, 2, 12, N'投訴/意見/需求', N'意見/需求',N'意見/需求', N'','REQUEST','');
    
    SELECT
	   CAST(sc.wCategory AS VARCHAR(10)) AS wCategory,
	   sc.wCategoryName,
	   CAST(sc.wSubCategory AS VARCHAR(10)) AS wSubCategory,
	   sc.wSubCategoryName,
	   sc.wTypeName,
	   sc.wMDContactCategoryName,
	   sc.wType,
	   sc.wMDContactCategory,
	   sc.wSorting
    FROM @sCategory AS sc
    ORDER BY sc.wCategory,
		   sc.wSorting;
END;






GO
