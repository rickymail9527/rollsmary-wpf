using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class MDFilterTypeLst {
        private static List<Option> _lst = new List<Option>();

        static MDFilterTypeLst() {

            _lst.Add(new Option() { Key = "", Title = Lang.All }); //所有

            #region 業績
            //地區分佈 - 
            _lst.Add(new Option() { Key = "AREA_AUSTRALIA", Title = Lang.txtMDFilter_Area_Australia }); //地區分佈 - 澳洲
            _lst.Add(new Option() { Key = "AREA_KOREA", Title = Lang.txtMDFilter_Area_Korea });//地區分佈 - 韓國
            _lst.Add(new Option() { Key = "AREA_MACAU", Title = Lang.txtMDFilter_Area_Macau });//地區分佈 - 澳門
            _lst.Add(new Option() { Key = "AREA_PHILIPPINES", Title = Lang.txtMDFilter_Area_Philippines });//地區分佈 - 菲利賓
            _lst.Add(new Option() { Key = "AREA_VIETNAM", Title = Lang.txtMDFilter_Area_Vietnam });//地區分佈 - 越南
            _lst.Add(new Option() { Key = "AREA_FOREIGN", Title = Lang.txtMDFilter_Area_Foreign });//地區分佈 - 海外團

            //產品分佈 - 
            _lst.Add(new Option() { Key = "PRODUCT_ROLLING_A", Title = Lang.txtMDFilter_ProductRoll_A }); //產品分佈 - A數
            _lst.Add(new Option() { Key = "PRODUCT_ROLLING_B", Title = Lang.txtMDFilter_ProductRoll_B });//產品分佈 - B數
            //_lst.Add(new Option() { Key = "PRODUCT_ROLLING_TEL", Title = Lang.txtMDFilter_Product_Rolling_Tel });//產品分佈 - 電投
            _lst.Add(new Option() { Key = "PRODUCT_ROLLING_OP", Title = Lang.txtMDFilter_Product_Rolling_Op });//產品分佈 - 營運
            _lst.Add(new Option() { Key = "PRODUCT_ROLLING_CNY", Title = Lang.txtMDFilter_Product_Rolling_CNY });//產品分佈 - 人民幣

            //現金及借貸業績比例
            _lst.Add(new Option() { Key = "ROLLINGCASHANDMARKER_CASH", Title = Lang.txtMDFilter_RollingCashAndMarker_Cash });//現金及借貸業績比例 - 現金
            _lst.Add(new Option() { Key = "ROLLINGCASHANDMARKER_MARKER", Title = Lang.txtMDFilter_RollingCashAndMarker_Marker });//現金及借貸業績比例 - 借貸

            //外團出團次數
            _lst.Add(new Option() { Key = "FOREIGNTOURCNT_1", Title = Lang.txtMDFilter_ForeignTourCnt_1 });//外團出團次數 - 1月
            _lst.Add(new Option() { Key = "FOREIGNTOURCNT_2", Title = Lang.txtMDFilter_ForeignTourCnt_2 });//外團出團次數 - 2月
            _lst.Add(new Option() { Key = "FOREIGNTOURCNT_3", Title = Lang.txtMDFilter_ForeignTourCnt_3 });//外團出團次數 - 3月
            _lst.Add(new Option() { Key = "FOREIGNTOURCNT_4", Title = Lang.txtMDFilter_ForeignTourCnt_4 });//外團出團次數 - 4月
            _lst.Add(new Option() { Key = "FOREIGNTOURCNT_5", Title = Lang.txtMDFilter_ForeignTourCnt_5 });//外團出團次數 - =5月
            _lst.Add(new Option() { Key = "FOREIGNTOURCNT_6", Title = Lang.txtMDFilter_ForeignTourCnt_6 });//外團出團次數 - 6月
            _lst.Add(new Option() { Key = "FOREIGNTOURCNT_7", Title = Lang.txtMDFilter_ForeignTourCnt_7 });//外團出團次數 - 7月
            _lst.Add(new Option() { Key = "FOREIGNTOURCNT_8", Title = Lang.txtMDFilter_ForeignTourCnt_8 });//外團出團次數 - 8月
            _lst.Add(new Option() { Key = "FOREIGNTOURCNT_9", Title = Lang.txtMDFilter_ForeignTourCnt_9 });//外團出團次數 - 9月
            _lst.Add(new Option() { Key = "FOREIGNTOURCNT_10", Title = Lang.txtMDFilter_ForeignTourCnt_10 });//外團出團次數 - 10月
            _lst.Add(new Option() { Key = "FOREIGNTOURCNT_11", Title = Lang.txtMDFilter_ForeignTourCnt_11 });//外團出團次數 - 11月
            _lst.Add(new Option() { Key = "FOREIGNTOURCNT_12", Title = Lang.txtMDFilter_ForeignTourCnt_12 });//外團出團次數 - 12月


            //澳洲產品分佈 - 
            _lst.Add(new Option() { Key = "AREAMACAUPRODUCT_ROLLING_A", Title = Lang.txtMDFilter_AreaMacauProduct_Rolling_A }); //澳洲產品分佈 - A數
            _lst.Add(new Option() { Key = "AREAMACAUPRODUCT_ROLLING_B", Title = Lang.txtMDFilter_AreaMacauProduct_Rolling_B });//澳洲產品分佈 - B數
            //_lst.Add(new Option() { Key = "AREAMACAUPRODUCT_TEL", Title = Lang.txtMDFilter_AreaMacauProduct_Tel });//澳洲產品分佈 - 電投
            _lst.Add(new Option() { Key = "AREAMACAUPRODUCT_ROLLING_OP", Title = Lang.txtMDFilter_AreaMacauProduct_Rolling_Op });//澳洲產品分佈 - 營運
            _lst.Add(new Option() { Key = "AREAMACAUPRODUCT_ROLLING_CNY", Title = Lang.txtMDFilter_AreaMacauProduct_Rolling_CNY });//澳洲產品分佈 - 人民幣


            //馬尼拉產品分佈 - 
            _lst.Add(new Option() { Key = "AREAMANILAPRODUCT_ROLLING_A", Title = Lang.txtMDFilter_AreaManilaProduct_Rolling_A }); //馬尼拉產品分佈 - A數
            _lst.Add(new Option() { Key = "AREAMANILAPRODUCT_ROLLING_B", Title = Lang.txtMDFilter_AreaManilaProduct_Rolling_B });//馬尼拉產品分佈 - B數
            //_lst.Add(new Option() { Key = "AREAMANILAPRODUCT_TEL", Title = Lang.txtMDFilter_AreaManilaProduct_Tel });//馬尼拉產品分佈 - 電投
            _lst.Add(new Option() { Key = "AREAMANILAPRODUCT_ROLLING_OP", Title = Lang.txtMDFilter_AreaManilaProduct_Rolling_Op });// - 營運馬尼拉產品分佈
            _lst.Add(new Option() { Key = "AREAMANILAPRODUCT_ROLLING_CNY", Title = Lang.txtMDFilter_AreaManilaProduct_Rolling_CNY });//馬尼拉產品分佈 - 人民幣

            //海外廳轉碼分佈
            _lst.Add(new Option() { Key = "AREAOVERSEA_AUST", Title = Lang.txtMDFilter_AreaOversea_Aust }); //海外廳轉碼分佈 - 澳洲
            _lst.Add(new Option() { Key = "AREAOVERSEA_KOREA", Title = Lang.txtMDFilter_AreaOversea_Korea });//海外廳轉碼分佈 - 韓國
            _lst.Add(new Option() { Key = "AREAOVERSEA_VIETNAM", Title = Lang.txtMDFilter_AreaOversea_Vietnam });//海外廳轉碼分佈 - 越南

            //海外聽產品分佈 - 
            _lst.Add(new Option() { Key = "AREAOVERSEAPRODUCT_ROLLING_A", Title = Lang.txtMDFilter_AreaOverseaProduct_Rolling_A }); //海外聽產品分佈 - A數
            _lst.Add(new Option() { Key = "AREAOVERSEAPRODUCT_ROLLING_B", Title = Lang.txtMDFilter_AreaOverseaProduct_Rolling_B });//海外聽產品分佈 - B數
            //_lst.Add(new Option() { Key = "AREAOVERSEAPRODUCT_ROLLING_TEL", Title = Lang.txtMDFilter_AreaOverseaProduct_Rolling_Tel });//海外聽產品分佈 - 電投
            _lst.Add(new Option() { Key = "AREAOVERSEAPRODUCT_ROLLING_OP", Title = Lang.txtMDFilter_AreaOverseaProduct_Rolling_Op });//海外聽產品分佈 - 營運
            _lst.Add(new Option() { Key = "AREAOVERSEAPRODUCT_ROLLING_CNY", Title = Lang.txtMDFilter_AreaOverseaProduct_Rolling_CNY });//海外聽產品分佈 - 人民幣

            #endregion

            #region 入場
            //本月入場
            _lst.Add(new Option() { Key = "CURYEARMTHPLACEIN_NOPLACEIN", Title = Lang.txtMDFilter_CurYearMthPlaceIn_NoPlaceIn });//本月入場 - 未入場
            _lst.Add(new Option() { Key = "CURYEARMTHPLACEIN_YESPLACEIN", Title = Lang.txtMDFilter_CurYearMthPlaceIn_YesPlaceIn });//本月入場 - 已入場

            //批額入場
            _lst.Add(new Option() { Key = "CREDITPLACEIN_NOPLACEIN", Title = Lang.txtMDFilter_CreditPlaceIn_NoPlaceIn });//批額入場 - 未入場
            _lst.Add(new Option() { Key = "CREDITPLACEIN_YESPLACEIN", Title = Lang.txtMDFilter_CreditPlaceIn_YesPlaceIn });//批額入場 - 已入場

            //現金及借貸入場
            _lst.Add(new Option() { Key = "CASHANDMARKERPLACEIN_CASH", Title = Lang.txtMDFilter_CashAndMarkerPlaceIn_Cash });//現金及借貸入場 - 現金
            _lst.Add(new Option() { Key = "CASHANDMARKERPLACEIN_MARKER", Title = Lang.txtMDFilter_CashAndMarkerPlaceIn_Marker });//現金及借貸入場 - 批額

            //類別
            _lst.Add(new Option() { Key = "TRIPTYPE_WALKIN", Title = Lang.txtMDFilter_TripType_Walkin });//類別 - Walkin
            _lst.Add(new Option() { Key = "TRIPTYPE_BOOKING", Title = Lang.txtMDFilter_TripType_Booking });//類別 - 預約

            //入場禮遇
            _lst.Add(new Option() { Key = "PLACEINGIFT_NOGIFT", Title = Lang.txtMDFilter_PlaceInGift_NoGift });//入場禮遇 - 未禮遇
            _lst.Add(new Option() { Key = "PLACEINGIFT_YESGIFT", Title = Lang.txtMDFilter_PlaceInGift_YesGift });//入場禮遇 - 已禮遇

            //入場記錄
            _lst.Add(new Option() { Key = "PLACEINRECORD_FLOW", Title = Lang.txtMDFilter_PlaceInRecord_Flow });//入場記錄 - 流失
            _lst.Add(new Option() { Key = "PLACEINRECORD_MORESIXTYONE_LESSNINETY", Title = Lang.txtMDFilter_PlaceInRecord_MoreSixtyOne_LessNinety });//入場記錄 - 61-90天前
            _lst.Add(new Option() { Key = "PLACEINRECORD_MORETHIRTYONE_LESSSIXTY", Title = Lang.txtMDFilter_PlaceInRecord_MoreThirtyOne_LessSixty });//入場記錄 - 31-60天前
            _lst.Add(new Option() { Key = "PLACEINRECORD_CURMTH", Title = Lang.txtMDFilter_PlaceInRecord_CurMth });//入場記錄 - 本月

            #endregion

            #region 接觸
            //本月戶口接觸
            _lst.Add(new Option() { Key = "CONTACTAGENTCNT_NOPLACEIN_NOCONTACT", Title = Lang.txtMDFilter_ContactAgentCnt_NoPlaceIn_NoContact });//接觸 - 未入場沒接觸
            _lst.Add(new Option() { Key = "CONTACTAGENTCNT_YESCONTACT", Title = Lang.txtMDFilter_ContactAgentCnt_YesContact });//接觸 - 已接觸
            _lst.Add(new Option() { Key = "CONTACTAGENTCNT_OVERDUETHIRTY_NOCONTACT", Title = Lang.txtMDFilter_ContactAgentCnt_OverdueThirty_NoContact });//接觸 - 過期30天
            _lst.Add(new Option() { Key = "CONTACTAGENTCNT_YESPLACEIN_NOCONTACT", Title = Lang.txtMDFilter_ContactAgentCnt_YesPlaceIn_NoContact });//接觸 - 已入場沒接觸

            //本月接觸類型
            _lst.Add(new Option() { Key = "CONTACTTYPEAGENTCNT_PARTICIPANT", Title = Lang.txtMDFilter_ContactTypeAgentCnt_Participant });//接觸 - 約見
            _lst.Add(new Option() { Key = "CONTACTTYPEAGENTCNT_MEETING", Title = Lang.txtMDFilter_ContactTypeAgentCnt_MEETING });//接觸 - 會面
            _lst.Add(new Option() { Key = "CONTACTTYPEAGENTCNT_PHONE", Title = Lang.txtMDFilter_ContactTypeAgentCnt_PHONE });//接觸 - PHONE

            //累計約見/需求/投訴
            _lst.Add(new Option() { Key = "CONTACTTYPECNT_ADVICE", Title = Lang.txtMDFilter_ContactTypeCnt_Advice });//累計約見/需求/投訴 - 需求
            _lst.Add(new Option() { Key = "CONTACTTYPECNT_COMPLAINT", Title = Lang.txtMDFilter_ContactTypeCnt_Complaint });//累計約見/需求/投訴 - 投訴
            _lst.Add(new Option() { Key = "CONTACTTYPECNT_PARTICIPANT", Title = Lang.txtMDFilter_ContactTypeCnt_Participant });//累計約見/需求/投訴 - 約見
            _lst.Add(new Option() { Key = "CONTACTTYPECNT_DINNERPARTY", Title = Lang.txtMDFilter_ContactTypeCnt_DinnerParty });//累計約見/需求/投訴 - 飯局
            _lst.Add(new Option() { Key = "CONTACTTYPECNT_OVERDUE_MARKER", Title = Lang.txtMDFilter_ContactTypeCnt_Overdue_Marker });//累計約見/需求/投訴 - 過期M
            _lst.Add(new Option() { Key = "CONTACTTYPECNT_BREAKRECORD", Title = Lang.txtMDFilter_ContactTypeCnt_BreakRecord });//累計約見/需求/投訴 - 突破記錄

            //需求及投訴個案
            _lst.Add(new Option() { Key = "AGENTCOMPLAINTCNT_1", Title = Lang.txtMDFilter_AgentComplaintCnt_1 });//需求及投訴個案 - 1月
            _lst.Add(new Option() { Key = "AGENTCOMPLAINTCNT_2", Title = Lang.txtMDFilter_AgentComplaintCnt_2 });//需求及投訴個案 - 2月
            _lst.Add(new Option() { Key = "AGENTCOMPLAINTCNT_3", Title = Lang.txtMDFilter_AgentComplaintCnt_3 });//需求及投訴個案 - 3月
            _lst.Add(new Option() { Key = "AGENTCOMPLAINTCNT_4", Title = Lang.txtMDFilter_AgentComplaintCnt_4 });//需求及投訴個案 - 4月
            _lst.Add(new Option() { Key = "AGENTCOMPLAINTCNT_5", Title = Lang.txtMDFilter_AgentComplaintCnt_5 });//需求及投訴個案 - =5月
            _lst.Add(new Option() { Key = "AGENTCOMPLAINTCNT_6", Title = Lang.txtMDFilter_AgentComplaintCnt_6 });//需求及投訴個案 - 6月
            _lst.Add(new Option() { Key = "AGENTCOMPLAINTCNT_7", Title = Lang.txtMDFilter_AgentComplaintCnt_7 });//需求及投訴個案 - 7月
            _lst.Add(new Option() { Key = "AGENTCOMPLAINTCNT_8", Title = Lang.txtMDFilter_AgentComplaintCnt_8 });//需求及投訴個案 - 8月
            _lst.Add(new Option() { Key = "AGENTCOMPLAINTCNT_9", Title = Lang.txtMDFilter_AgentComplaintCnt_9 });//需求及投訴個案 - 9月
            _lst.Add(new Option() { Key = "AGENTCOMPLAINTCNT_10", Title = Lang.txtMDFilter_AgentComplaintCnt_10 });//需求及投訴個案 - 10月
            _lst.Add(new Option() { Key = "AGENTCOMPLAINTCNT_11", Title = Lang.txtMDFilter_AgentComplaintCnt_11 });//需求及投訴個案 - 11月
            _lst.Add(new Option() { Key = "AGENTCOMPLAINTCNT_12", Title = Lang.txtMDFilter_AgentComplaintCnt_12 });//需求及投訴個案 - 12月
            #endregion



            #region 借貸

            //借貸
            _lst.Add(new Option() { Key = "CREDIT_NOCREDIT", Title = Lang.txtMDFilter_Credit_NoCredit }); //借貸 - 無批額
            _lst.Add(new Option() { Key = "CREDIT_YESCREDIT_YESUSE", Title = Lang.txtMDFilter_Credit_YesCredit_YesUse });//借貸 - 有批額已使用
            _lst.Add(new Option() { Key = "CREDIT_YESCREDIT_NOUSE", Title = Lang.txtMDFilter_Credit_YesCredit_NoUse });//借貸 - 有批額未使用

            //過期額
            _lst.Add(new Option() { Key = "OVERDUE_YESOVERDUE", Title = Lang.txtMDFilter_Overdue_YesOverdue });//過期額 - 已過期
            _lst.Add(new Option() { Key = "OVERDUE_NOOVERDUE", Title = Lang.txtMDFilter_Overdue_NoOverdue });//過期額 - 未過期

            //最長過期天數
            _lst.Add(new Option() { Key = "DAYPASS_NOOVERDUE", Title = Lang.txtMDFilter_DayPass_NoOverdue });//最長過期天數 - 無過期
            _lst.Add(new Option() { Key = "DAYPASS_MOREONE_LESSTHIRTY", Title = Lang.txtMDFilter_DayPass_MoreOne_LessThirty });//最長過期天數 - 1-30天
            _lst.Add(new Option() { Key = "DAYPASS_MORETHIRTYONE_LESSSIXTY", Title = Lang.txtMDFilter_DayPass_MoreThirtyOne_LessSixty });//最長過期天數 - 31-60天
            _lst.Add(new Option() { Key = "DAYPASS_MORESIXTYONE_LESSHUNDRED", Title = Lang.txtMDFilter_DayPass_MoreSixtyOne_LessHundred });//最長過期天數 - 61-100天
            _lst.Add(new Option() { Key = "DAYPASS_MOREHUNDRED", Title = Lang.txtMDFilter_DayPass_MoreHundred });//最長過期天數 - 100天+

            //本月轉碼倍數
            _lst.Add(new Option() { Key = "ROLLINGRATIO_MOREZERO_LESSTHREE", Title = Lang.txtMDFilter_RollingRatio_MoreZero_LessThree });//本月轉碼倍數 - 0-3倍
            _lst.Add(new Option() { Key = "ROLLINGRATIO_MORETHREE_LESSSIX", Title = Lang.txtMDFilter_RollingRatio_MoreThree_LessSix });//本月轉碼倍數 - 3-6倍
            _lst.Add(new Option() { Key = "ROLLINGRATIO_MORESIX_LESSTEN", Title = Lang.txtMDFilter_RollingRatio_MoreSix_LessTen });//本月轉碼倍數 - 6-10倍
            _lst.Add(new Option() { Key = "ROLLINGRATIO_MORETEN", Title = Lang.txtMDFilter_RollingRatio_MoreTen });//本月轉碼倍數 - 10倍+

            //新增批額戶口
            _lst.Add(new Option() { Key = "NEWCREDITAGENTCNT_1", Title = Lang.txtMDFilter_NewCreditAgentCnt_1 });//新增批額戶口 - 1月
            _lst.Add(new Option() { Key = "NEWCREDITAGENTCNT_2", Title = Lang.txtMDFilter_NewCreditAgentCnt_2 });//新增批額戶口 - 2月
            _lst.Add(new Option() { Key = "NEWCREDITAGENTCNT_3", Title = Lang.txtMDFilter_NewCreditAgentCnt_3 });//新增批額戶口 - 3月
            _lst.Add(new Option() { Key = "NEWCREDITAGENTCNT_4", Title = Lang.txtMDFilter_NewCreditAgentCnt_4 });//新增批額戶口 - 4月
            _lst.Add(new Option() { Key = "NEWCREDITAGENTCNT_5", Title = Lang.txtMDFilter_NewCreditAgentCnt_5 });//新增批額戶口 - =5月
            _lst.Add(new Option() { Key = "NEWCREDITAGENTCNT_6", Title = Lang.txtMDFilter_NewCreditAgentCnt_6 });//新增批額戶口 - 6月
            _lst.Add(new Option() { Key = "NEWCREDITAGENTCNT_7", Title = Lang.txtMDFilter_NewCreditAgentCnt_7 });//新增批額戶口 - 7月
            _lst.Add(new Option() { Key = "NEWCREDITAGENTCNT_8", Title = Lang.txtMDFilter_NewCreditAgentCnt_8 });//新增批額戶口 - 8月
            _lst.Add(new Option() { Key = "NEWCREDITAGENTCNT_9", Title = Lang.txtMDFilter_NewCreditAgentCnt_9 });//新增批額戶口 - 9月
            _lst.Add(new Option() { Key = "NEWCREDITAGENTCNT_10", Title = Lang.txtMDFilter_NewCreditAgentCnt_10 });//新增批額戶口 - 10月
            _lst.Add(new Option() { Key = "NEWCREDITAGENTCNT_11", Title = Lang.txtMDFilter_NewCreditAgentCnt_11 });//新增批額戶口 - 11月
            _lst.Add(new Option() { Key = "NEWCREDITAGENTCNT_12", Title = Lang.txtMDFilter_NewCreditAgentCnt_12 });//新增批額戶口 - 12月
            #endregion

            #region 戶口結構
            //戶口主結構
            _lst.Add(new Option() { Key = "Account_Main_Structure_Active", Title = Lang.txtMDFilter_Account_Main_Structure_Active }); //戶口主結構 - 有效
            _lst.Add(new Option() { Key = "Account_Main_Structure_Credit", Title = Lang.txtMDFilter_Account_Main_Structure_Credit }); //戶口主結構 - 有批額
            _lst.Add(new Option() { Key = "Account_Main_Structure_Boss_Special", Title = Lang.txtMDFilter_Account_Main_Structure_Boss_Special }); //戶口主結構 - 特批
            _lst.Add(new Option() { Key = "Account_Main_Structure_BlackList", Title = Lang.txtMDFilter_Account_Main_Structure_BlackList }); //戶口主結構 - 壞賬
            _lst.Add(new Option() { Key = "Account_Main_Structure_Inactive", Title = Lang.txtMDFilter_Account_Main_Structure_Inactive }); //戶口主結構 - 不活躍
            _lst.Add(new Option() { Key = "Account_Main_Structure_Inactive_NoReturn", Title = Lang.txtMDFilter_Account_Main_Structure_Inactive_NoReturn }); //戶口主結構 - 不活躍-欠M
            _lst.Add(new Option() { Key = "Account_Main_Structure_Inactive_StopM", Title = Lang.txtMDFilter_Account_Main_Structure_Inactive_StopM }); //戶口主結構 - 不活躍-停M

            //戶口主結構(總結)
            _lst.Add(new Option() { Key = "Account_Main_Structure_Summary_Active", Title = Lang.txtMDFilter_Account_Main_Structure_Summary_Active }); //戶口主結構(總結) - 有效
            _lst.Add(new Option() { Key = "Account_Main_Structure_Summary_BlackList", Title = Lang.txtMDFilter_Account_Main_Structure_Summary_BlackList }); //戶口主結構(總結) - 壞賬
            _lst.Add(new Option() { Key = "Account_Main_Structure_Summary_Inactive", Title = Lang.txtMDFilter_Account_Main_Structure_Summary_Inactive }); //戶口主結構(總結) - 不活躍

            //總客戶
            _lst.Add(new Option() { Key = "All_Account_GAMBLERS", Title = Lang.txtMDFilter_All_Account_GAMBLERS }); //總客戶 - 玩家
            _lst.Add(new Option() { Key = "All_Account_AGENT", Title = Lang.txtMDFilter_All_Account_AGENT }); //總客戶 - 代理

            //總客戶
            _lst.Add(new Option() { Key = "AGENT_All_Count_Head_Count", Title = Lang.txtMDFilter_All_Count_Head_Count_Agent }); //總客戶 - 流量(計流量-戶口數)
            _lst.Add(new Option() { Key = "AGENT_All_Count_Head_NotCount", Title = Lang.txtMDFilter_All_Count_Head_NotCount_Agent }); //總客戶 - 流量(計流量-戶口數)
            _lst.Add(new Option() { Key = "ROLLTRAN_All_Count_Head_Count", Title = Lang.txtMDFilter_All_Count_Head_Count_Rolltran }); //總客戶 - 流量(計流量-業績)
            _lst.Add(new Option() { Key = "ROLLTRAN_All_Count_Head_NotCount", Title = Lang.txtMDFilter_All_Count_Head_NotCount_Rolltran }); //總客戶 - 流量(計流量-業績)

            //代理總客戶
            _lst.Add(new Option() { Key = "AGENT_All_Agent_Count", Title = Lang.txtMDFilter_All_Agent_Count_Agent }); //代理總客戶 - 代理計流量(計流量-戶口數)
            _lst.Add(new Option() { Key = "AGENT_All_Agent_NotCount", Title = Lang.txtMDFilter_All_Agent_NotCount_Agent }); //代理總客戶 - 代理不計流量(計流量-戶口數)
            _lst.Add(new Option() { Key = "ROLLTRAN_All_Agent_Count", Title = Lang.txtMDFilter_All_Agent_Count_Rolltran }); //代理總客戶 - 代理計流量(計流量-業績)
            _lst.Add(new Option() { Key = "ROLLTRAN_All_Agent_NotCount", Title = Lang.txtMDFilter_All_Agent_NotCount_Rolltran }); //代理總客戶 - 代理不計流量(計流量-業績)

            //玩家總客戶
            _lst.Add(new Option() { Key = "AGENT_All_Gamblers_Count", Title = Lang.txtMDFilter_All_Gamblers_Count_Agent }); //玩家總客戶 - 玩家計流量(計流量-戶口數)
            _lst.Add(new Option() { Key = "AGENT_All_Gamblers_NotCount", Title = Lang.txtMDFilter_All_Gamblers_NotCount_Agent }); //玩家總客戶 - 玩家不計流量(計流量-戶口數)
            _lst.Add(new Option() { Key = "ROLLTRAN_All_Gamblers_Count", Title = Lang.txtMDFilter_All_Gamblers_Count_Rolltran }); //玩家總客戶 - 玩家計流量(計流量-業績)
            _lst.Add(new Option() { Key = "ROLLTRAN_All_Gamblers_NotCount", Title = Lang.txtMDFilter_All_Gamblers_NotCount_Rolltran }); //玩家總客戶 - 玩家不計流量(計流量-業績)

            //總批額戶
            _lst.Add(new Option() { Key = "AGENT_All_Credit_Count", Title = Lang.txtMDFilter_All_Credit_Count_Agent }); //總批額戶 - 計流量批額(計流量-戶口數)
            _lst.Add(new Option() { Key = "AGENT_All_Credit_NotCount", Title = Lang.txtMDFilter_All_Credit_NotCount_Agent }); //總批額戶 - 不計流量批額(計流量-戶口數)
            _lst.Add(new Option() { Key = "ROLLTRAN_All_Credit_Count", Title = Lang.txtMDFilter_All_Credit_Count_Rolltran }); //總批額戶 - 計流量批額(計流量-業績)
            _lst.Add(new Option() { Key = "ROLLTRAN_All_Credit_NotCount", Title = Lang.txtMDFilter_All_Credit_NotCount_Rolltran }); //總批額戶 - 不計流量批額(計流量-業績)

            //代理有批額戶
            _lst.Add(new Option() { Key = "AGENT_Agent_Credit_Count", Title = Lang.txtMDFilter_Agent_Credit_Count_Agent }); //代理有批額戶 - 有批額計流量(計流量-戶口數)
            _lst.Add(new Option() { Key = "AGENT_Agent_Credit_NotCount", Title = Lang.txtMDFilter_Agent_Credit_NotCount_Agent }); //代理有批額戶 - 有批額不計流量(計流量-戶口數)
            _lst.Add(new Option() { Key = "ROLLTRAN_Agent_Credit_Count", Title = Lang.txtMDFilter_Agent_Credit_Count_Rolltran }); //代理有批額戶 - 有批額計流量(計流量-業績)
            _lst.Add(new Option() { Key = "ROLLTRAN_Agent_Credit_NotCount", Title = Lang.txtMDFilter_Agent_Credit_NotCount_Rolltran }); //代理有批額戶 - 有批額不計流量(計流量-業績)

            //玩家有批額戶
            _lst.Add(new Option() { Key = "AGENT_Gamblers_Credit_Count", Title = Lang.txtMDFilter_Gamblers_Credit_Count_Agent }); //玩家有批額戶 - 有批額計流量(計流量-戶口數)
            _lst.Add(new Option() { Key = "AGENT_Gamblers_Credit_NotCount", Title = Lang.txtMDFilter_Gamblers_Credit_NotCount_Agent }); //玩家有批額戶 - 有批額不計流量(計流量-戶口數)
            _lst.Add(new Option() { Key = "ROLLTRAN_Gamblers_Credit_Count", Title = Lang.txtMDFilter_Gamblers_Credit_Count_Rolltran }); //玩家有批額戶 - 有批額計流量(計流量-業績)
            _lst.Add(new Option() { Key = "ROLLTRAN_Gamblers_Credit_NotCount", Title = Lang.txtMDFilter_Gamblers_Credit_NotCount_Rolltran }); //玩家有批額戶 - 有批額不計流量(計流量-業績)
            #endregion
        }

        public static List<Option> Options {
            get {
                return _lst;
            }
        }
    }
}