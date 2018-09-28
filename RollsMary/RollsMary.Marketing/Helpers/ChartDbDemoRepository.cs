using RollsMary.Marketing.MarketingService;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Marketing.Data {
    /// <summary>
    /// 用于市場系統->數據Demo
    /// </summary>
    public class ChartDbDemoRepository {
        private const decimal TenK = 10000;
        public static List<GetMD_AgentDataAnalysisResult> GetMD_AgentDataAnalysis() {
            List<GetMD_AgentDataAnalysisResult> _lst = new List<GetMD_AgentDataAnalysisResult>();
            //業績

            //業績 --> 地區分佈
            #region "業績 --> 地區分佈"
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "Area",
                wGroupName = "澳門",
                wGroupCode = "MACAU",
                wGroupPercent = (decimal)0.27,
                wGroupAgentCnt = 80,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 21600 * TenK,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "Area",
                wGroupName = "海外團",
                wGroupCode = "FOREIGN",
                wGroupPercent = (decimal)0.06,
                wGroupAgentCnt = 10,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 4800 * TenK,
                wGroupOtherAmtHKD = 0,
                wOrder = 2
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "Area",
                wGroupName = "越南",
                wGroupCode = "VIETNAM",
                wGroupPercent = (decimal)0.05,
                wGroupAgentCnt = 12,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 4000 * TenK,
                wGroupOtherAmtHKD = 0,
                wOrder = 3
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "Area",
                wGroupName = "澳洲",
                wGroupCode = "AUSTRALIA",
                wGroupPercent = (decimal)0.23,
                wGroupAgentCnt = 24,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 1840 * TenK,
                wGroupOtherAmtHKD = 0,
                wOrder = 4
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "Area",
                wGroupName = "韓國",
                wGroupCode = "Korea",
                wGroupPercent = (decimal)0.16,
                wGroupAgentCnt = 60,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 12800 * TenK,
                wGroupOtherAmtHKD = 0,
                wOrder = 5
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "Area",
                wGroupName = "菲律賓",
                wGroupCode = "Philippines",
                wGroupPercent = (decimal)0.20,
                wGroupAgentCnt = 62,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 18400 * TenK,
                wGroupOtherAmtHKD = 0,
                wOrder = 6
            });
            #endregion "業績 --> 地區分佈"

            //"業績 -->產品分佈"
            #region "業績 -->產品分佈"
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "Product",
                wGroupName = "電投",
                wGroupCode = "Product_Rolling_Tel",
                wGroupAgentCnt = 2,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 600 * TenK,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "Product",
                wGroupName = "營運",
                wGroupCode = "Product_Rolling_Op",
                wGroupAgentCnt = 13,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 4000 * TenK,
                wGroupOtherAmtHKD = 0,
                wOrder = 2
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "Product",
                wGroupName = "人民幣",
                wGroupCode = "Product_Rolling_CNY",
                wGroupAgentCnt = 8,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 60000 * TenK,
                wGroupOtherAmtHKD = 0,
                wOrder = 3
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "Product",
                wGroupName = "B數",
                wGroupCode = "Product_Rolling_B",
                wGroupAgentCnt = 5,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 1200 * TenK,
                wGroupOtherAmtHKD = 0,
                wOrder = 4
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "Product",
                wGroupName = "A數",
                wGroupCode = "Product_Rolling_A",
                wGroupAgentCnt = 12,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 3200 * TenK,
                wGroupOtherAmtHKD = 0,
                wOrder = 5
            });
            #endregion "業績 -->產品分佈"

            //"業績 -->現金及借貸業績比例"
            #region "業績 -->現金及借貸業績比例"
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "RollingCashAndMarker",
                wGroupName = "現金",
                wGroupCode = "RollingCashAndMarker_Cash",
                wGroupPercent = (decimal)0.40,
                wGroupAgentCnt = 16,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "RollingCashAndMarker",
                wGroupCode = "RollingCashAndMarker_Marker",
                wGroupName = "借貸",
                wGroupPercent = (decimal)0.60,
                wGroupAgentCnt = 23,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });
            #endregion "業績 -->現金及借貸業績比例"

            //"業績 -->海外團出團次數"
            #region "業績 -->海外團出團次數"
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "ForeignTourCnt",
                wGroupCode = "ForeignTourCnt_01",
                wGroupName = "1",
                wGroupPercent = 0,
                wGroupAgentCnt = 2,
                wGroupOtherCnt = 23,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "ForeignTourCnt",
                wGroupCode = "ForeignTourCnt_02",
                wGroupName = "2",
                wGroupPercent = 0,
                wGroupAgentCnt = 2,
                wGroupOtherCnt = 5,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 2
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "ForeignTourCnt",
                wGroupCode = "ForeignTourCnt_03",
                wGroupName = "3",
                wGroupPercent = 0,
                wGroupAgentCnt = 1,
                wGroupOtherCnt = 2,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 3
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "ForeignTourCnt",
                wGroupCode = "ForeignTourCnt_04",
                wGroupName = "4",
                wGroupPercent = 0,
                wGroupAgentCnt = 2,
                wGroupOtherCnt = 4,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 4
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "ForeignTourCnt",
                wGroupCode = "ForeignTourCnt_05",
                wGroupName = "5",
                wGroupPercent = 0,
                wGroupAgentCnt = 2,
                wGroupOtherCnt = 3,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 5
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "ForeignTourCnt",
                wGroupCode = "ForeignTourCnt_06",
                wGroupName = "6",
                wGroupPercent = 0,
                wGroupAgentCnt = 2,
                wGroupOtherCnt = 6,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 6
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "ForeignTourCnt",
                wGroupCode = "ForeignTourCnt_07",
                wGroupName = "7",
                wGroupPercent = 0,
                wGroupAgentCnt = 3,
                wGroupOtherCnt = 7,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 7
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "ForeignTourCnt",
                wGroupCode = "ForeignTourCnt_08",
                wGroupName = "8",
                wGroupPercent = 0,
                wGroupAgentCnt = 2,
                wGroupOtherCnt = 5,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 8
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "ForeignTourCnt",
                wGroupCode = "ForeignTourCnt_09",
                wGroupName = "9",
                wGroupPercent = 0,
                wGroupAgentCnt = 2,
                wGroupOtherCnt = 4,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 9
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "ForeignTourCnt",
                wGroupCode = "ForeignTourCnt_10",
                wGroupName = "10",
                wGroupPercent = 0,
                wGroupAgentCnt = 2,
                wGroupOtherCnt = 3,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 10
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "ForeignTourCnt",
                wGroupCode = "ForeignTourCnt_11",
                wGroupName = "11",
                wGroupPercent = 0,
                wGroupAgentCnt = 2,
                wGroupOtherCnt = 3,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 11
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "ForeignTourCnt",
                wGroupCode = "ForeignTourCnt_12",
                wGroupName = "12",
                wGroupPercent = 0,
                wGroupAgentCnt = 29,
                wGroupOtherCnt = 29,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 12
            });
            #endregion "業績 -->海外團出團次數"

            //2.1 澳門產品分佈 pie   AreaMacauProduct
            #region "2.1 澳門產品分佈 pie "
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "AreaMacauProduct",
                wGroupCode = "AreaMacauProduct_Rolling_A",
                wGroupName = "電投",
                wGroupAgentCnt = 2,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 600 * TenK,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "AreaMacauProduct",
                wGroupCode = "AreaMacauProduct_Rolling_Operate",
                wGroupName = "營運",
                wGroupAgentCnt = 13,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 4000 * TenK,
                wGroupOtherAmtHKD = 0,
                wOrder = 2
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "AreaMacauProduct",
                wGroupCode = "AreaMacauProduct_Rolling_CNY",
                wGroupName = "人民幣",
                wGroupAgentCnt = 8,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 60000 * TenK,
                wGroupOtherAmtHKD = 0,
                wOrder = 3
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "AreaMacauProduct",
                wGroupCode = "AreaMacauProduct_Rolling_B",
                wGroupName = "B數",
                wGroupAgentCnt = 5,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 1200 * TenK,
                wGroupOtherAmtHKD = 0,
                wOrder = 4
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "AreaMacauProduct",
                wGroupCode = "AreaMacauProduct_Rolling_A",
                wGroupName = "A數",
                wGroupAgentCnt = 12,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 3200 * TenK,
                wGroupOtherAmtHKD = 0,
                wOrder = 5
            });

            #endregion "2.1 澳門產品分佈 pie"

            //2.2 馬尼拉產品分佈 pie   AreaManilaProduct
            #region "2.2 馬尼拉產品分佈 pie"
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "AreaManilaProduct",
                wGroupCode = "AreaManilaProduct_Rolling_Tel",
                wGroupName = "電投",
                wGroupAgentCnt = 2,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 600 * TenK,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "AreaManilaProduct",
                wGroupCode = "AreaManilaProduct_Rolling_Operate",
                wGroupName = "營運",
                wGroupAgentCnt = 13,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 4000 * TenK,
                wGroupOtherAmtHKD = 0,
                wOrder = 2
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "AreaManilaProduct",
                wGroupCode = "AreaManilaProduct_Rolling_CNY",
                wGroupName = "人民幣",
                wGroupAgentCnt = 8,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 60000 * TenK,
                wGroupOtherAmtHKD = 0,
                wOrder = 3
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupCode = "AreaManilaProduct_Rolling_B",
                wGroupType = "AreaManilaProduct",
                wGroupName = "B數",
                wGroupAgentCnt = 5,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 1200 * TenK,
                wGroupOtherAmtHKD = 0,
                wOrder = 4
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "AreaManilaProduct",
                wGroupCode = "AreaManilaProduct_Rolling_A",
                wGroupName = "A數",
                wGroupAgentCnt = 12,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 3200 * TenK,
                wGroupOtherAmtHKD = 0,
                wOrder = 5
            });

            #endregion "2.2 馬尼拉產品分佈 pie"
            //2.3 海外廳轉碼分佈 pie   AreaForeign
            #region "2.3 海外廳轉碼分佈 pie"
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "AreaOversea",
                wGroupCode = "AreaOversea_Korea",
                wGroupName = "韓國",
                wGroupAgentCnt = 8,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 14080 * TenK,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "AreaOversea",
                wGroupCode = "AreaOversea_Vietnam",
                wGroupName = "越南",
                wGroupAgentCnt = 6,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 10560 * TenK,
                wGroupOtherAmtHKD = 0,
                wOrder = 2
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "AreaOversea",
                wGroupCode = "AreaOversea_Aust",
                wGroupName = "澳洲",
                wGroupAgentCnt = 6,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 10560 * TenK,
                wGroupOtherAmtHKD = 0,
                wOrder = 3
            });

            #endregion "2.3 海外廳轉碼分佈 pie"
            //2.4 海外廳產品分佈 pie  AreaForeignProduct
            #region "2.4 海外廳產品分佈 pie"
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "AreaOverseaProduct",
                wGroupCode = "AreaOverseaProduct_Rolling_Tel",
                wGroupName = "電投",
                wGroupAgentCnt = 2,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 600 * TenK,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "AreaOverseaProduct",
                wGroupCode = "AreaOverseaProduct_Rolling_Operate",
                wGroupName = "營運",
                wGroupAgentCnt = 13,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 4000 * TenK,
                wGroupOtherAmtHKD = 0,
                wOrder = 2
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "AreaOverseaProduct",
                wGroupCode = "AreaOverseaProduct_Rolling_CNY",
                wGroupName = "人民幣",
                wGroupAgentCnt = 8,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 60000 * TenK,
                wGroupOtherAmtHKD = 0,
                wOrder = 3
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "AreaOverseaProduct",
                wGroupCode = "AreaOverseaProduct_Rolling_B",
                wGroupName = "B數",
                wGroupAgentCnt = 5,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 1200 * TenK,
                wGroupOtherAmtHKD = 0,
                wOrder = 4
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "AreaOverseaProduct",
                wGroupCode = "AreaOverseaProduct_Rolling_A",
                wGroupName = "A數",
                wGroupAgentCnt = 12,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 3200 * TenK,
                wGroupOtherAmtHKD = 0,
                wOrder = 5
            });

            #endregion "2.4 海外廳產品分佈 pie"

            //3.入場
            #region 3.1本月入場
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "PlaceIn",
                wGroupType = "CurYearMthPlaceIn",
                wGroupName = "未入場",
                wGroupCode = "CurYearMthPlaceIn_NoPlaceIn",
                wGroupPercent = (decimal)0.40,
                wGroupAgentCnt = 35,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "PlaceIn",
                wGroupType = "CurYearMthPlaceIn",
                wGroupCode = "CurYearMthPlaceIn_YesPlaceIn",
                wGroupName = "已入場",
                wGroupPercent = (decimal)0.60,
                wGroupAgentCnt = 53,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });
            #endregion

            #region 3.2 批額入場
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "PlaceIn",
                wGroupType = "CreditPlaceIn",
                wGroupCode = "CreditPlaceIn_NoPlaceIn",
                wGroupName = "未入場",
                wGroupPercent = (decimal)0.20,
                wGroupAgentCnt = 5,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "PlaceIn",
                wGroupType = "CreditPlaceIn",
                wGroupCode = "CreditPlaceIn_YesPlaceIn",
                wGroupName = "已入場",
                wGroupPercent = (decimal)0.80,
                wGroupAgentCnt = 33,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });
            #endregion

            #region 3.3 現金及借貸入場
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "PlaceIn",
                wGroupType = "CashAndMarkerPlaceIn",
                wGroupCode = "CashAndMarkerPlaceIn_Cash",
                wGroupName = "現金",
                wGroupPercent = (decimal)0.40,
                wGroupAgentCnt = 16,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "PlaceIn",
                wGroupType = "CashAndMarkerPlaceIn",
                wGroupCode = "CashAndMarkerPlaceIn_Marker",
                wGroupName = "批額",
                wGroupPercent = (decimal)0.60,
                wGroupAgentCnt = 23,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });
            #endregion

            #region 3.4 類別
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "PlaceIn",
                wGroupType = "TripType",
                wGroupCode = "TripType_Walkin",
                wGroupName = "Walkin",
                wGroupPercent = (decimal)0.50,
                wGroupAgentCnt = 16,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "PlaceIn",
                wGroupType = "TripType",
                wGroupCode = "TripType_Booking",
                wGroupName = "預约",
                wGroupPercent = (decimal)0.50,
                wGroupAgentCnt = 16,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });
            #endregion

            #region 3.5 入場禮遇
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "PlaceIn",
                wGroupType = "PlaceInGift",
                wGroupCode = "PlaceInGift_NoGift",
                wGroupName = "未禮遇",
                wGroupPercent = (decimal)0.40,
                wGroupAgentCnt = 16,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "PlaceIn",
                wGroupType = "PlaceInGift",
                wGroupCode = "PlaceInGift_YesGift",
                wGroupName = "已禮遇",
                wGroupPercent = (decimal)0.60,
                wGroupAgentCnt = 23,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });
            #endregion

            #region 3.6 入場記錄
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "PlaceIn",
                wGroupType = "PlaceInRecord",
                wGroupCode = "PlaceInRecord_MoreSixtyOne_LessNinety",
                wGroupName = "61-90天前",
                wGroupPercent = (decimal)0.23,
                wGroupAgentCnt = 20,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "PlaceIn",
                wGroupType = "PlaceInRecord",
                wGroupCode = "PlaceInRecord_Flow",
                wGroupName = "流失",
                wGroupPercent = (decimal)0.60,
                wGroupAgentCnt = 5,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "PlaceIn",
                wGroupType = "PlaceInRecord",
                wGroupCode = "PlaceInRecord_CurMth",
                wGroupName = "本月",
                wGroupPercent = (decimal)0.45,
                wGroupAgentCnt = 39,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "PlaceIn",
                wGroupType = "PlaceInRecord",
                wGroupCode = "PlaceInRecord_MoreThirtyOne_LessSixty",
                wGroupName = "31-60天前",
                wGroupPercent = (decimal)0.20,
                wGroupAgentCnt = 17,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });
            #endregion

            //4.借貸

            #region 4.1借貸->批額戶口
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Marker",
                wGroupType = "Credit",
                wGroupCode = "Credit_NoCredit",
                wGroupName = "無批額",
                wGroupPercent = (decimal)0.35,
                wGroupAgentCnt = 19,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Marker",
                wGroupType = "Credit",
                wGroupCode = "Credit_YesCredit_YesUse",
                wGroupName = "有批額,已使用",
                wGroupPercent = (decimal)0.35,
                wGroupAgentCnt = 19,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Marker",
                wGroupType = "Credit",
                wGroupCode = "Credit_YesCredit_NoUse",
                wGroupName = "有批額,未使用",
                wGroupPercent = (decimal)0.3,
                wGroupAgentCnt = 15,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });
            #endregion

            #region 4.2借貸->過期額
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Marker",
                wGroupType = "Overdue",
                wGroupCode = "Overdue_NoOverdue",
                wGroupName = "未過期",
                wGroupPercent = (decimal)0.1,
                wGroupAgentCnt = 5,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Marker",
                wGroupType = "Overdue",
                wGroupCode = "Overdue_YesOverdue",
                wGroupName = "已過期",
                wGroupPercent = (decimal)0.9,
                wGroupAgentCnt = 48,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });
            #endregion

            #region 4.3借貸-> 最長過期天數
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Marker",
                wGroupType = "DayPass",
                wGroupCode = "DayPass_NoOverdue",
                wGroupName = "無過期",
                wGroupPercent = (decimal)0.7,
                wGroupAgentCnt = 2,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Marker",
                wGroupType = "DayPass",
                wGroupCode = "DayPass_MoreOne_LessThirty",
                wGroupName = "1-30天",
                wGroupPercent = (decimal)0.29,
                wGroupAgentCnt = 12,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Marker",
                wGroupType = "DayPass",
                wGroupCode = "DayPass_MoreThirtyOne_LessSixty",
                wGroupName = "31-60天",
                wGroupPercent = (decimal)0.14,
                wGroupAgentCnt = 5,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Marker",
                wGroupType = "DayPass",
                wGroupCode = "DayPass_MoreSixtyOne_LessHundred",
                wGroupName = "61-100天",
                wGroupPercent = (decimal)0.2,
                wGroupAgentCnt = 8,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Marker",
                wGroupType = "DayPass",
                wGroupCode = "DayPass_MoreHundred",
                wGroupName = "100天+",
                wGroupPercent = (decimal)0.3,
                wGroupAgentCnt = 13,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });


            #endregion

            #region 4.4 借貸-> 本月批額轉碼倍數
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Marker",
                wGroupType = "RollingRatio",
                wGroupCode = "RollingRatio_MoreZero_LessThree",
                wGroupName = "0-3倍",
                wGroupPercent = (decimal)0.27,
                wGroupAgentCnt = 10,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Marker",
                wGroupType = "RollingRatio",
                wGroupCode = "RollingRatio_MoreThree_LessSix",
                wGroupName = "3-6倍",
                wGroupPercent = (decimal)0.23,
                wGroupAgentCnt = 7,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Marker",
                wGroupType = "RollingRatio",
                wGroupCode = "RollingRatio_MoreSix_LessTen",
                wGroupName = "6-10倍",
                wGroupPercent = (decimal)0.16,
                wGroupAgentCnt = 6,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Marker",
                wGroupType = "RollingRatio",
                wGroupCode = "RollingRatio_MoreTen",
                wGroupName = "10倍+",
                wGroupPercent = (decimal)0.34,
                wGroupAgentCnt = 15,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });

            #endregion

            #region 4.5 借貸-> 新增批額戶口 
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Marker",
                wGroupType = "NewCreditAgentCnt",
                wGroupCode = "NewCreditAgentCnt01",
                wGroupName = "1月",
                wGroupPercent = 0,
                wGroupAgentCnt = 4,
                wGroupOtherCnt = 35,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Marker",
                wGroupType = "NewCreditAgentCnt",
                wGroupCode = "NewCreditAgentCnt02",
                wGroupName = "2月",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 35,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 2
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Marker",
                wGroupType = "NewCreditAgentCnt",
                wGroupCode = "NewCreditAgentCnt03",
                wGroupName = "3月",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 35,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 3
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Marker",
                wGroupType = "NewCreditAgentCnt",
                wGroupCode = "NewCreditAgentCnt04",
                wGroupName = "4月",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 35,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 4
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Marker",
                wGroupType = "NewCreditAgentCnt",
                wGroupCode = "NewCreditAgentCnt05",
                wGroupName = "5月",
                wGroupPercent = 0,
                wGroupAgentCnt = 2,
                wGroupOtherCnt = 37,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 5
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Marker",
                wGroupType = "NewCreditAgentCnt",
                wGroupCode = "NewCreditAgentCnt06",
                wGroupName = "6月",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 37,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 6
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Marker",
                wGroupType = "NewCreditAgentCnt",
                wGroupCode = "NewCreditAgentCnt07",
                wGroupName = "7月",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 37,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 7
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Marker",
                wGroupType = "NewCreditAgentCnt",
                wGroupCode = "NewCreditAgentCnt08",
                wGroupName = "8月",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 35,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 8
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Marker",
                wGroupType = "NewCreditAgentCnt",
                wGroupCode = "NewCreditAgentCnt09",
                wGroupName = "9月",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 35,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 9
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Marker",
                wGroupType = "NewCreditAgentCnt",
                wGroupCode = "NewCreditAgentCnt10",
                wGroupName = "10月",
                wGroupPercent = 0,
                wGroupAgentCnt = 2,
                wGroupOtherCnt = 37,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 10
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Marker",
                wGroupType = "NewCreditAgentCnt",
                wGroupCode = "NewCreditAgentCnt11",
                wGroupName = "11月",
                wGroupPercent = 0,
                wGroupAgentCnt = 3,
                wGroupOtherCnt = 40,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 11
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Marker",
                wGroupType = "NewCreditAgentCnt",
                wGroupCode = "NewCreditAgentCnt12",
                wGroupName = "12月",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 40,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 12
            });


            #endregion

            //5.接觸
            #region 5.1 接觸-->本月戶口接觸

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Contact",
                wGroupType = "ContactAgentCnt",
                wGroupCode = "ContactAgentCnt_NoPlaceIn_NoContact",
                wGroupName = "未入場,沒接觸",
                wGroupPercent = (decimal)0.27,
                wGroupAgentCnt = 23,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Contact",
                wGroupType = "ContactAgentCnt",
                wGroupCode = "ContactAgentCnt_YesContact",
                wGroupName = "已接觸",
                wGroupPercent = (decimal)0.34,
                wGroupAgentCnt = 31,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Contact",
                wGroupType = "ContactAgentCnt",
                wGroupCode = "ContactAgentCnt_OverdueThirty_NoContact",
                wGroupName = "過期30天,沒接觸",
                wGroupPercent = (decimal)0.16,
                wGroupAgentCnt = 14,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Contact",
                wGroupType = "ContactAgentCnt",
                wGroupCode = "ContactAgentCnt_YesPlaceIn_NoContact",
                wGroupName = "已入場,沒接觸",
                wGroupPercent = (decimal)0.23,
                wGroupAgentCnt = 20,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });
            #endregion

            #region 5.2 接觸-> 本月接觸類型
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Contact",
                wGroupType = "ContactTypeAgentCnt",
                wGroupCode = "ContactTypeAgentCnt_ENTRY",
                wGroupName = "有效入場接觸",
                wGroupPercent = (decimal)0.27,
                wGroupAgentCnt = 8,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });
            //_lst.Add(new GetMD_AgentDataAnalysisResult() {
            //    wTabType = "Contact",
            //    wGroupType = "ContactTypeAgentCnt",
            //    wGroupCode = "ContactTypeAgentCnt_DIGITAL",
            //    wGroupName = "數碼通訊",
            //    wGroupPercent = (decimal)0.6,
            //    wGroupAgentCnt = 3,
            //    wGroupOtherCnt = 0,
            //    wGroupAmtHKD = 0,
            //    wGroupOtherAmtHKD = 0,
            //    wOrder = 1
            //});

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Contact",
                wGroupType = "ContactTypeAgentCnt",
                wGroupCode = "ContactTypeAgentCnt_DINNER",
                wGroupName = "飯局",
                wGroupPercent = (decimal)0.5,
                wGroupAgentCnt = 2,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });

            //_lst.Add(new GetMD_AgentDataAnalysisResult() {
            //    wTabType = "Contact",
            //    wGroupType = "ContactTypeAgentCnt",
            //    wGroupCode = "ContactTypeAgentCnt_PHONE",
            //    wGroupName = "致電",
            //    wGroupPercent = (decimal)0.23,
            //    wGroupAgentCnt = 7,
            //    wGroupOtherCnt = 0,
            //    wGroupAmtHKD = 0,
            //    wGroupOtherAmtHKD = 0,
            //    wOrder = 1
            //});


            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Contact",
                wGroupType = "ContactTypeAgentCnt",
                wGroupCode = "ContactTypeAgentCnt_ENTERTAIN",
                wGroupName = "應酬",
                wGroupPercent = (decimal)0.16,
                wGroupAgentCnt = 5,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Contact",
                wGroupType = "ContactTypeAgentCnt",
                wGroupCode = "ContactTypeAgentCnt_MEETING",
                wGroupName = "約見",
                wGroupPercent = (decimal)0.23,
                wGroupAgentCnt = 7,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });
            #endregion

            #region 5.3 接觸-> 累計約見/需求/投訴
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Contact",
                wGroupType = "ContactTypeCnt",
                wGroupCode = "ContactTypeCnt_Advice",
                wGroupName = "需求",
                wGroupPercent = 0,
                wGroupAgentCnt = 4,
                wGroupOtherCnt = 16,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Contact",
                wGroupType = "ContactTypeCnt",
                wGroupCode = "ContactTypeCnt_Complaint",
                wGroupName = "投訴",
                wGroupPercent = 0,
                wGroupAgentCnt = 2,
                wGroupOtherCnt = 8,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 2
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Contact",
                wGroupType = "ContactTypeCnt",
                wGroupCode = "ContactTypeCnt_Participant",
                wGroupName = "約見",
                wGroupPercent = 0,
                wGroupAgentCnt = 5,
                wGroupOtherCnt = 25,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 3
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Contact",
                wGroupType = "ContactTypeCnt",
                wGroupCode = "ContactTypeCnt_DinnerParty",
                wGroupName = "飯局",
                wGroupPercent = 0,
                wGroupAgentCnt = 1,
                wGroupOtherCnt = 7,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 4
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Contact",
                wGroupType = "ContactTypeCnt",
                wGroupCode = "ContactTypeCnt_Overdue_Marker",
                wGroupName = "過期M",
                wGroupPercent = 0,
                wGroupAgentCnt = 6,
                wGroupOtherCnt = 29,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 5
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Contact",
                wGroupType = "ContactTypeCnt",
                wGroupCode = "ContactTypeCnt_BreakRecord",
                wGroupName = "突破記錄",
                wGroupPercent = 0,
                wGroupAgentCnt = 2,
                wGroupOtherCnt = 8,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 6
            });

            #endregion

            #region 5.4 接觸--> 需求及投訴個案
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Contact",
                wGroupType = "AgentComplaintCnt",
                wGroupCode = "AgentComplaintCnt_01",
                wGroupName = "1月",
                wGroupPercent = 0,
                wGroupAgentCnt = 4,
                wGroupOtherCnt = 16,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Contact",
                wGroupType = "AgentComplaintCnt",
                wGroupCode = "AgentComplaintCnt_02",
                wGroupName = "2月",
                wGroupPercent = 0,
                wGroupAgentCnt = 3,
                wGroupOtherCnt = 22,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 2
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Contact",
                wGroupType = "AgentComplaintCnt",
                wGroupCode = "AgentComplaintCnt_03",
                wGroupName = "3月",
                wGroupPercent = 0,
                wGroupAgentCnt = 2,
                wGroupOtherCnt = 8,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 3
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Contact",
                wGroupType = "AgentComplaintCnt",
                wGroupCode = "AgentComplaintCnt_04",
                wGroupName = "4月",
                wGroupPercent = 0,
                wGroupAgentCnt = 2,
                wGroupOtherCnt = 18,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 4
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Contact",
                wGroupType = "AgentComplaintCnt",
                wGroupCode = "AgentComplaintCnt_05",
                wGroupName = "5月",
                wGroupPercent = 0,
                wGroupAgentCnt = 3,
                wGroupOtherCnt = 12,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 5
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Contact",
                wGroupType = "AgentComplaintCnt",
                wGroupCode = "AgentComplaintCnt_06",
                wGroupName = "6月",
                wGroupPercent = 0,
                wGroupAgentCnt = 5,
                wGroupOtherCnt = 25,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 6
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Contact",
                wGroupType = "AgentComplaintCnt",
                wGroupCode = "AgentComplaintCnt_07",
                wGroupName = "7月",
                wGroupPercent = 0,
                wGroupAgentCnt = 6,
                wGroupOtherCnt = 29,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 7
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Contact",
                wGroupType = "AgentComplaintCnt",
                wGroupCode = "AgentComplaintCnt_08",
                wGroupName = "8月",
                wGroupPercent = 0,
                wGroupAgentCnt = 5,
                wGroupOtherCnt = 20,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 8
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Contact",
                wGroupType = "AgentComplaintCnt",
                wGroupCode = "AgentComplaintCnt_09",
                wGroupName = "9月",
                wGroupPercent = 0,
                wGroupAgentCnt = 6,
                wGroupOtherCnt = 17,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 9
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Contact",
                wGroupType = "AgentComplaintCnt",
                wGroupCode = "AgentComplaintCnt_10",
                wGroupName = "10月",
                wGroupPercent = 0,
                wGroupAgentCnt = 2,
                wGroupOtherCnt = 13,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 10
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Contact",
                wGroupType = "AgentComplaintCnt",
                wGroupCode = "AgentComplaintCnt_11",
                wGroupName = "11月",
                wGroupPercent = 0,
                wGroupAgentCnt = 2,
                wGroupOtherCnt = 23,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 11
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Contact",
                wGroupType = "AgentComplaintCnt",
                wGroupCode = "AgentComplaintCnt_12",
                wGroupName = "12月",
                wGroupPercent = 0,
                wGroupAgentCnt = 7,
                wGroupOtherCnt = 33,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 12
            });
            #endregion

            #region 戶口結構-->戶口主結構
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "AccountStructure",
                wGroupType = "AccountMainStructure",
                wGroupName = "有效",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "AccountStructure",
                wGroupType = "AccountMainStructure",
                wGroupName = "有批額",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "AccountStructure",
                wGroupType = "AccountMainStructure",
                wGroupName = "特批",
                wGroupPercent = 0,
                wGroupAgentCnt = 7,
                wGroupOtherCnt = 33,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 12
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "AccountStructure",
                wGroupType = "AccountMainStructure",
                wGroupName = "壞賬",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "AccountStructure",
                wGroupType = "AccountMainStructure",
                wGroupName = "不活躍",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "AccountStructure",
                wGroupType = "AccountMainStructure",
                wGroupName = "不活躍-欠M",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "AccountStructure",
                wGroupType = "AccountMainStructure",
                wGroupName = "不活躍-停M",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "AccountStructure",
                wGroupType = "AccountMainStructure_Summary",
                wGroupName = "有效",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "AccountStructure",
                wGroupType = "AccountMainStructure_Summary",
                wGroupName = "壞賬",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "AccountStructure",
                wGroupType = "AccountMainStructure_Summary",
                wGroupName = "不活躍",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "AccountStructure",
                wGroupType = "AllAccount",
                wGroupName = "玩家",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "AccountStructure",
                wGroupType = "AllAccount",
                wGroupName = "代理",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "AccountStructure",
                wGroupType = "AllCountHead",
                wGroupName = "計流量",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "AccountStructure",
                wGroupType = "AllCountHead",
                wGroupName = "不計流量",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "AccountStructure",
                wGroupType = "AllAgent",
                wGroupName = "代理計流量",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "AccountStructure",
                wGroupType = "AllAgent",
                wGroupName = "代理不計流量",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "AccountStructure",
                wGroupType = "AllGamblers",
                wGroupName = "玩家計流量",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "AccountStructure",
                wGroupType = "AllGamblers",
                wGroupName = "玩家不計流量",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "AccountStructure",
                wGroupType = "AllCreditAccount",
                wGroupName = "有批額計流量",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "AccountStructure",
                wGroupType = "AllCreditAccount",
                wGroupName = "有批額不計流量",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "AccountStructure",
                wGroupType = "AgentCredit",
                wGroupName = "有批額計流量",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "AccountStructure",
                wGroupType = "AgentCredit",
                wGroupName = "有批額不計流量",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "AccountStructure",
                wGroupType = "GamblersCredit",
                wGroupName = "有批額計流量",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "AccountStructure",
                wGroupType = "GamblersCredit",
                wGroupName = "有批額計流量",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            #endregion

            //需求及投訴個案 
            //DemandAndComplaint
            #region "需求及投訴個案"
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "DemandAndComplaint",
                wGroupName = "1",
                wGroupPercent = 0,
                wGroupAgentCnt = 2,
                wGroupOtherCnt = 4,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 1
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "DemandAndComplaint",
                wGroupName = "2",
                wGroupPercent = 0,
                wGroupAgentCnt = 2,
                wGroupOtherCnt = 5,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 2
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "DemandAndComplaint",
                wGroupName = "3",
                wGroupPercent = 0,
                wGroupAgentCnt = 1,
                wGroupOtherCnt = 2,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 3
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "DemandAndComplaint",
                wGroupName = "4",
                wGroupPercent = 0,
                wGroupAgentCnt = 2,
                wGroupOtherCnt = 4,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 4
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "DemandAndComplaint",
                wGroupName = "5",
                wGroupPercent = 0,
                wGroupAgentCnt = 2,
                wGroupOtherCnt = 3,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 5
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "DemandAndComplaint",
                wGroupName = "6",
                wGroupPercent = 0,
                wGroupAgentCnt = 2,
                wGroupOtherCnt = 6,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 6
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "DemandAndComplaint",
                wGroupName = "7",
                wGroupPercent = 0,
                wGroupAgentCnt = 3,
                wGroupOtherCnt = 7,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 7
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "DemandAndComplaint",
                wGroupName = "8",
                wGroupPercent = 0,
                wGroupAgentCnt = 2,
                wGroupOtherCnt = 5,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 8
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "DemandAndComplaint",
                wGroupName = "9",
                wGroupPercent = 0,
                wGroupAgentCnt = 2,
                wGroupOtherCnt = 4,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 9
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "DemandAndComplaint",
                wGroupName = "10",
                wGroupPercent = 0,
                wGroupAgentCnt = 2,
                wGroupOtherCnt = 3,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 10
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "DemandAndComplaint",
                wGroupName = "11",
                wGroupPercent = 0,
                wGroupAgentCnt = 2,
                wGroupOtherCnt = 3,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 11
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Achieve",
                wGroupType = "DemandAndComplaint",
                wGroupName = "12",
                wGroupPercent = 0,
                wGroupAgentCnt = 4,
                wGroupOtherCnt = 8,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 12
            });
            #endregion



            //Top 
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Top",
                wGroupType = "UserName",
                wGroupName = "李家華",
                wGroupAgentCnt = 21,
                wGroupAmtHKD = 700 * TenK
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Top",
                wGroupType = "LeaderName",
                wGroupName = "陳大文",
                wGroupAgentCnt = 29,
                wGroupAmtHKD = 710 * TenK
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Top",
                wGroupType = "TotalAchieveTeamRank",
                wGroupName = "排名",
                wGroupAgentCnt = 3,
                wGroupOtherCnt = 20
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Top",
                wGroupType = "TotalAgentCnt",
                wGroupName = "總戶口數",
                wGroupAgentCnt = 33,
                wGroupAmtHKD = 3900 * TenK
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Top",
                wGroupType = "TotalAgentCnt",
                wGroupName = "A數",
                wGroupAgentCnt = 19,
                wGroupAmtHKD = 2300 * TenK
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Top",
                wGroupType = "tmpNewAgentCnt",
                wGroupName = "A數",
                wGroupAgentCnt = 129,
                wGroupAmtHKD = 350 * TenK
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Top",
                wGroupType = "NewRemoveAgentCnt",
                wGroupName = "A數",
                wGroupAgentCnt = 70,
                wGroupAmtHKD = 500 * TenK
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Top",
                wGroupType = "TotalRollingMarker",
                wGroupName = "A數",
                wGroupAgentCnt = 130,
                wGroupAmtHKD = 320.123456346789m * TenK
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Top",
                wGroupType = "TotalRollingCash",
                wGroupName = "A數",
                wGroupAgentCnt = 11,
                wGroupAmtHKD = 1100 * TenK

            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Top",
                wGroupType = "TotalRollingCNY",
                wGroupName = "A數",
                wGroupAgentCnt = 27,
                wGroupAmtHKD = 2700 * TenK
            });
            //_lst.Add(new GetMD_AgentDataAnalysisResult() {
            //    wTabType = "Top",
            //    wGroupType = "AreaManilaProduct",
            //    wGroupName = "A數",
            //    wGroupAgentCnt = 28,
            //    wGroupAmtHKD = 2800 * TenK
            //});
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Top",
                wGroupType = "TotalRollingOperate",
                wGroupName = "A數",
                wGroupAgentCnt = 26,
                wGroupAmtHKD = 2600 * TenK
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Top",
                wGroupType = "TotalOverSeaAgentCnt",
                wGroupName = "A數",
                wGroupAgentCnt = 37,
                wGroupAmtHKD = 3700 * TenK
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Top",
                wGroupType = "TotalForeignAgentCnt",
                wGroupName = "A數",
                wGroupAgentCnt = 42,
                wGroupAmtHKD = 4200 * TenK
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Top",
                wGroupType = "FlowAwayAgentCnt",
                wGroupName = "A數",
                wGroupAgentCnt = 5,
                wGroupAmtHKD = 5 * TenK
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Top",
                wGroupType = "tmpRollingMultiple",
                wGroupName = "A數",
                wGroupAgentCnt = 27,
                wGroupAmtHKD = 250 * TenK
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Top",
                wGroupType = "FirstUseProdAgentCnt",
                wGroupName = "A數",
                wGroupAgentCnt = 12,
                wGroupAmtHKD = 3200 * TenK
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Top",
                wGroupType = "TotalAchieve",
                wGroupName = "A數",
                wGroupAgentCnt = 63,
                wGroupAmtHKD = 630 * TenK
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Top",
                wGroupType = "PlaceInAgentCustCnt",
                wGroupName = "A數",
                wGroupAgentCnt = 20,
                wGroupAmtHKD = 3200 * TenK
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Top",
                wGroupType = "PlaceInAgentCnt",
                wGroupName = "A數",
                wGroupAgentCnt = 8,
                wGroupAmtHKD = 3200 * TenK
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Top",
                wGroupType = "PlaceInRate",
                wGroupName = "A數",
                wGroupAgentCnt = 3,
                wGroupAmtHKD = 3200 * TenK
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Top",
                wGroupType = "tmpCRMContactCnt",
                wGroupName = "A數",
                wGroupAgentCnt = 6,
                wGroupAmtHKD = 200 * TenK
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Top",
                wGroupType = "tmpCRMUnContactAgentCnt",
                wGroupName = "A數",
                wGroupAgentCnt = 12,
                wGroupAmtHKD = 100 * TenK
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Top",
                wGroupType = "tmpCRMUnHanderDemandCnt",
                wGroupName = "A數",
                wGroupAgentCnt = 6,
                wGroupAmtHKD = 5 * TenK
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Top",
                wGroupType = "tmpCRMUnHanderComplaintCnt",
                wGroupName = "A數",
                wGroupAgentCnt = 30,
                wGroupAmtHKD = 1500 * TenK
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Top",
                wGroupType = "tmpTotalAgentMarker",
                wGroupName = "A數",
                wGroupAgentCnt = 22,
                wGroupAmtHKD = 1300 * TenK
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Top",
                wGroupType = "tmpTotalAgentMarkerExpired",
                wGroupName = "A數",
                wGroupAgentCnt = 26,
                wGroupAmtHKD = 300 * TenK
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Top",
                wGroupType = "tmpTotalAgentMarkerRate",
                wGroupName = "A數",
                wGroupAgentCnt = 100,
                wGroupAmtHKD = 50 * TenK
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Top",
                wGroupType = "TotalRolling",
                wGroupCode = "TotalRollingOperate",
                wGroupName = "營運",
                wGroupAgentCnt = 10,
                wGroupAmtHKD = 10 * TenK
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Top",
                wGroupType = "TotalRolling",
                wGroupCode = "TotalRollingCNY",
                wGroupName = "人民幣",
                wGroupAgentCnt = 10,
                wGroupAmtHKD = 10 * TenK
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Top",
                wGroupType = "TotalRolling",
                wGroupCode = "TotalRollingCash",
                wGroupName = "現金",
                wGroupAgentCnt = 10,
                wGroupAmtHKD = 10 * TenK
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Top",
                wGroupType = "TotalRolling",
                wGroupCode = "TotalRollingMarker",
                wGroupName = "借貸",
                wGroupAgentCnt = 10,
                wGroupAmtHKD = 10 * TenK
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Top",
                wGroupType = "TotalRolling",
                wGroupCode = "TotalRollingTelebet",
                wGroupName = "電投",
                wGroupAgentCnt = 10,
                wGroupAmtHKD = 10 * TenK
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "New_Credit",
                wGroupType = "New_Credit",
                wGroupCode = "New_Credit_NoCredit",
                wGroupName = "無批額",
                wGroupAgentCnt = 0,
                wGroupAmtHKD = 0 * TenK
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "New_Credit",
                wGroupType = "New_Credit",
                wGroupCode = "New_Credit_YesCredit",
                wGroupName = "有批額",
                wGroupAgentCnt = 0,
                wGroupAmtHKD = 0 * TenK
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "New_Credit",
                wGroupType = "New_Credit",
                wGroupCode = "New_Credit_NewCreditAgent",
                wGroupName = "本月新增批額戶",
                wGroupAgentCnt = 0,
                wGroupAmtHKD = 0 * TenK
            });



            #region 戶口結構V2-->戶口主結構V2
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "AccountStructure",
                wGroupType = "AccountMainStructureV2_Active",
                wGroupCode = "Active_NoCredit",
                wGroupName = "有效無批-90日活躍",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "AccountStructure",
                wGroupType = "AccountMainStructureV2_Active",
                wGroupName = "有效有批-180日活躍",
                wGroupCode = "Credit_Active",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "AccountStructure",
                wGroupType = "AccountMainStructureV2_Active",
                wGroupName = "有效有批-180日不活躍",
                wGroupCode = "Credit_InActive",
                wGroupPercent = 0,
                wGroupAgentCnt = 7,
                wGroupOtherCnt = 33,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 12
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "AccountStructure",
                wGroupType = "AccountMainStructureV2_Active",
                wGroupName = "特批有批-180日活躍",
                wGroupCode = "Boss_Special_Credit_Active",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "AccountStructure",
                wGroupType = "AccountMainStructureV2_Active",
                wGroupName = "特批有批-180日不活躍",
                wGroupCode = "Boss_Special_Credit_InActive",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "AccountStructure",
                wGroupType = "AccountMainStructureV2_Active",
                wGroupName = "特批無批-90日活躍",
                wGroupCode = "Boss_Special_NoCredit_Active",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "AccountStructure",
                wGroupType = "AccountMainStructureV2_Active",
                wGroupName = "特批無批-90日不活躍",
                wGroupCode = "Boss_Special_NoCredit_InActive",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "AccountStructure",
                wGroupType = "AccountMainStructureV2_Inactive",
                wGroupName = "不活躍-180日流失",
                wGroupCode = "Inactive",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "AccountStructure",
                wGroupType = "AccountMainStructureV2_Inactive",
                wGroupName = "不活躍-90日流失",
                wGroupCode = "Inactive90",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "AccountStructure",
                wGroupType = "AccountMainStructureV2_Inactive",
                wGroupName = "不活躍-欠M",
                wGroupCode = "Inactive_NoReturn",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "AccountStructure",
                wGroupType = "AccountMainStructureV2_Summary",
                wGroupName = "有效",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "AccountStructure",
                wGroupType = "AccountMainStructureV2_Summary",
                wGroupName = "壞賬",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "AccountStructure",
                wGroupType = "AccountMainStructureV2_Summary",
                wGroupName = "不活躍",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "AgentChange",
                wGroupType = "AgentChange",
                wGroupName = "現有戶口",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "AgentChange",
                wGroupType = "AgentChange",
                wGroupName = "新增戶口",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "AgentChange",
                wGroupType = "AgentChange",
                wGroupName = "流失戶口",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Location",
                wGroupType = "LocationSummary",
                wGroupCode = "Macau,",
                wGroupName = "澳門",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Location",
                wGroupType = "LocationSummary",
                wGroupCode = "Philippines,",
                wGroupName = "菲律賓",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Location",
                wGroupType = "LocationSummary",
                wGroupCode = "LocationSummary",
                wGroupName = "韓國",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Location",
                wGroupType = "LocationSummary",
                wGroupCode = "Australia,",
                wGroupName = "澳洲",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Location",
                wGroupType = "LocationSummary",
                wGroupCode = "Vietnam,",
                wGroupName = "越南",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Location",
                wGroupType = "LocationSummary",
                wGroupCode = "Cambodia,",
                wGroupName = "柬甫寨",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Location",
                wGroupType = "LocationSummary",
                wGroupCode = "Foreign,",
                wGroupName = "海外",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Location",
                wGroupType = "LocationMacau",
                wGroupName = "澳門未開工",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Location",
                wGroupType = "LocationMacau",
                wGroupName = "澳門有開工",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Location",
                wGroupType = "LocationPhilippines",
                wGroupName = "菲律賓未開工",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Location",
                wGroupType = "LocationPhilippines",
                wGroupName = "菲律賓有開工",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Location",
                wGroupType = "LocationKorea",
                wGroupName = "韓國未開工",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Location",
                wGroupType = "LocationKorea",
                wGroupName = "韓國有開工",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Location",
                wGroupType = "LocationAustralia",
                wGroupName = "澳洲未開工",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Location",
                wGroupType = "LocationAustralia",
                wGroupName = "澳洲有開工",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Location",
                wGroupType = "LocationVietnam",
                wGroupName = "越南未開工",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Location",
                wGroupType = "LocationVietnam",
                wGroupName = "越南有開工",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Location",
                wGroupType = "LocationSummary",
                wGroupCode = "LocationCambodia,",
                wGroupName = "柬甫寨有開工",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Location",
                wGroupType = "LocationSummary",
                wGroupCode = "LocationCambodia,",
                wGroupName = "柬甫寨未開工",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Location",
                wGroupType = "LocationForeign",
                wGroupName = "海外未開工",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Location",
                wGroupType = "LocationForeign",
                wGroupName = "海外有開工",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            #endregion

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "NoOfDays",
                wGroupType = "NoOfDays",
                wGroupName = "未入場",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "NoOfDays",
                wGroupType = "NoOfDays",
                wGroupName = "1天",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "NoOfDays",
                wGroupType = "NoOfDays",
                wGroupName = "2天",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "NoOfDays",
                wGroupType = "NoOfDays",
                wGroupName = "3天或以上",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Ratio",
                wGroupType = "WorkingStatus",
                wGroupName = "有開工",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupCode = "Active",
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Ratio",
                wGroupType = "WorkingStatus",
                wGroupName = "未開工",
                wGroupCode = "Inactive",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Appointment",
                wGroupType = "Appointment",
                wGroupName = "有效預約次數",
                wGroupCode = "Valid",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wTabType = "Appointment",
                wGroupType = "Appointment",
                wGroupName = "無效預約次數",
                wGroupCode = "InValid",
                wGroupPercent = 0,
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0,
                wGroupAmtHKD = 0,
                wGroupOtherAmtHKD = 0,
                wOrder = 0
            });


            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wGroupType = "IOURtnRatio",
                wGroupCode = "TtlIOU",
                wGroupName = Lang.txtNewCreditM,
                wGroupAmtHKD = 0,
                wGroupAgentCnt = 0,
                wGroupPercent = 0
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wGroupType = "IOURtnRatio",
                wGroupCode = "TtlRTN",
                wGroupName = Lang.txtcurMthRtnM,
                wGroupAmtHKD = 0,
                wGroupAgentCnt = 0,
                wGroupPercent = 0
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wGroupType = "IOURtnRatio",
                wGroupCode = "wTtlRealOutStanding_OD",
                wGroupName = Lang.global_optMarker_M,
                wGroupAmtHKD = 0,
                wGroupAgentCnt = 0,
                wGroupPercent = 0
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wGroupType = "IOURtnRatio",
                wGroupCode = "wTtlRealOutStanding_NOOD",
                wGroupName = Lang.txtNonExpiredMarker,
                wGroupAmtHKD = 0,
                wGroupAgentCnt = 0,
                wGroupPercent = 0
            });


            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wGroupType = "TotalRolling",
                wGroupCode = "TotalRolling",
                wGroupName = "人民幣",
                wGroupAmtHKD = 0,
                wGroupAgentCnt = 0,
                wGroupPercent = 0
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wGroupType = "TotalRolling",
                wGroupCode = "TotalRolling",
                wGroupName = "營運",
                wGroupAmtHKD = 0,
                wGroupAgentCnt = 0,
                wGroupPercent = 0
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wGroupType = "TotalRolling",
                wGroupCode = "TotalRolling",
                wGroupName = "電投",
                wGroupAmtHKD = 0,
                wGroupAgentCnt = 0,
                wGroupPercent = 0
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wGroupType = "TotalRolling",
                wGroupCode = "TotalRolling",
                wGroupName = "電投",
                wGroupAmtHKD = 0,
                wGroupAgentCnt = 0,
                wGroupPercent = 0
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wGroupType = "Dinner",
                wGroupName = "超過6個月轉碼過從沒飯局",
                wGroupAmtHKD = 0,
                wGroupAgentCnt = 0,
                wGroupPercent = 0
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wGroupType = "Dinner",
                wGroupName = "超過2000萬批額從沒飯局",
                wGroupAmtHKD = 0,
                wGroupAgentCnt = 0,
                wGroupPercent = 0
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wGroupType = "Dinner",
                wGroupName = "過2億轉碼連升三個月飯局",
                wGroupAmtHKD = 0,
                wGroupAgentCnt = 0,
                wGroupPercent = 0
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wGroupType = "Dinner",
                wGroupName = "過千萬殺數連升三個月飯局",
                wGroupAmtHKD = 0,
                wGroupAgentCnt = 0,
                wGroupPercent = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wGroupType = "Dinner",
                wGroupName = "當月殺數及轉碼排名股東/代理/玩家飯局",
                wGroupAmtHKD = 0,
                wGroupAgentCnt = 0,
                wGroupPercent = 0
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wGroupType = "Dinner",
                wGroupName = "當月殺數及轉碼排名股東/代理/玩家飯局",
                wGroupAmtHKD = 0,
                wGroupAgentCnt = 0,
                wGroupPercent = 0
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wGroupType = "Dating",
                wGroupName = "有轉碼超過12個月從沒約見",
                wGroupAmtHKD = 0,
                wGroupAgentCnt = 0,
                wGroupPercent = 0
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wGroupType = "Dating",
                wGroupName = "批額500以上12個月內或從沒約見",
                wGroupAmtHKD = 0,
                wGroupAgentCnt = 0,
                wGroupPercent = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wGroupType = "Dating",
                wGroupName = "連續三個月轉碼下跌約見",
                wGroupAmtHKD = 0,
                wGroupAgentCnt = 0,
                wGroupPercent = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wGroupType = "Dating",
                wGroupName = "新批額後三個月從未達5倍約見",
                wGroupAmtHKD = 0,
                wGroupAgentCnt = 0,
                wGroupPercent = 0
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wGroupType = "Dating",
                wGroupName = "批額戶口60天無轉碼約見",
                wGroupAmtHKD = 0,
                wGroupAgentCnt = 0,
                wGroupPercent = 0
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wGroupType = "Dating",
                wGroupName = "當月新增批額及佣金條件反映業績下跌或不轉碼",
                wGroupAmtHKD = 0,
                wGroupAgentCnt = 0,
                wGroupPercent = 0
            });

            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wGroupType = "NewCreditAgentUsage",
                wGroupCode = "NewCreditAgent_NotUsed",
                wGroupName = "新批額-未用",
                wGroupAmtHKD = 0,
                wGroupAgentCnt = 0,
                wGroupPercent = 0
            });
            _lst.Add(new GetMD_AgentDataAnalysisResult() {
                wGroupType = "NewCreditAgentUsage",
                wGroupCode = "NewCreditAgent_Used",
                wGroupName = "新批額-已用",
                wGroupAmtHKD = 0,
                wGroupAgentCnt = 0,
                wGroupPercent = 0
            });





            return _lst;
        }

        public static List<GetMD_AgentRollingAndWinLossRankResult> GetMD_AgentRollingAndWinLossRank() {
            List<GetMD_AgentRollingAndWinLossRankResult> _lst = new List<GetMD_AgentRollingAndWinLossRankResult>();
            _lst.Add(new GetMD_AgentRollingAndWinLossRankResult() {
                wRollingRank = 1,
                wAgentCode_Old = "(AA) 001組 11111  李一一 (玩家)",
                wTotalRollingHKD = 8700 * TenK,
                wTotalWinLossHKD = -6000 * TenK,
                wWinLossRank = 3
            });
            _lst.Add(new GetMD_AgentRollingAndWinLossRankResult() {
                wRollingRank = 2,
                wAgentCode_Old = "(AA) 001組 222222  陳二二 (玩家)",
                wTotalRollingHKD = 8200 * TenK,
                wTotalWinLossHKD = -6300 * TenK,
                wWinLossRank = 2
            });
            _lst.Add(new GetMD_AgentRollingAndWinLossRankResult() {
                wRollingRank = 3,
                wAgentCode_Old = "(AA) 001組 333333  黃小小 (玩家)",
                wTotalRollingHKD = 7900 * TenK,
                wTotalWinLossHKD = -7000 * TenK,
                wWinLossRank = 1
            });
            _lst.Add(new GetMD_AgentRollingAndWinLossRankResult() {
                wRollingRank = 4,
                wCName = "(AA) 001組 11111  李一一 (玩家)",
                wTotalRollingHKD = 7000 * TenK,
                wTotalWinLossHKD = -3000 * TenK,
                wWinLossRank = 4
            });
            _lst.Add(new GetMD_AgentRollingAndWinLossRankResult() {
                wRollingRank = 5,
                wCName = "(AA) 001組 11111  李一一 (玩家)",
                wTotalRollingHKD = 6700 * TenK,
                wTotalWinLossHKD = -2000 * TenK,
                wWinLossRank = 5
            });
            _lst.Add(new GetMD_AgentRollingAndWinLossRankResult() {
                wRollingRank = 6,
                wCName = "(AA) 001組 11111  李一一 (玩家)",
                wTotalRollingHKD = 5700 * TenK,
                wTotalWinLossHKD = -2000 * TenK,
                wWinLossRank = 6
            });
            _lst.Add(new GetMD_AgentRollingAndWinLossRankResult() {
                wRollingRank = 7,
                wCName = "(AA) 001組 11111  李一一 (玩家)",
                wTotalRollingHKD = 4700 * TenK,
                wTotalWinLossHKD = -2000 * TenK,
                wWinLossRank = 10
            });
            _lst.Add(new GetMD_AgentRollingAndWinLossRankResult() {
                wRollingRank = 8,
                wCName = "(AA) 001組 11111  李一一 (玩家)",
                wTotalRollingHKD = 3700 * TenK,
                wTotalWinLossHKD = -2000 * TenK,
                wWinLossRank = 7
            });
            _lst.Add(new GetMD_AgentRollingAndWinLossRankResult() {
                wRollingRank = 9,
                wCName = "(AA) 001組 11111  李一一 (玩家)",
                wTotalRollingHKD = 2700 * TenK,
                wTotalWinLossHKD = 1000 * TenK,
                wWinLossRank = 9
            });
            _lst.Add(new GetMD_AgentRollingAndWinLossRankResult() {
                wRollingRank = 10,
                wCName = "(AA) 001組 11111  李一一 (玩家)",
                wTotalRollingHKD = 2700 * TenK,
                wTotalWinLossHKD = 1900 * TenK,
                wWinLossRank = 8
            });



            return _lst;
        }

        public static List<GetMD_AgentLocationDataAnalysisResult> GetMD_AgentLocationDataAnalysis() {
            List<GetMD_AgentLocationDataAnalysisResult> _lst = new List<GetMD_AgentLocationDataAnalysisResult>();

            #region 地區
            _lst.Add(new GetMD_AgentLocationDataAnalysisResult() {
                wGroupType = "Location",
                wGroupCode = "australia",
                wGroupName = "澳洲",
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0
            });

            _lst.Add(new GetMD_AgentLocationDataAnalysisResult() {
                wGroupType = "Location",
                wGroupCode = "korea",
                wGroupName = "韓國",
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0
            });

            _lst.Add(new GetMD_AgentLocationDataAnalysisResult() {
                wGroupType = "Location",
                wGroupCode = "macau",
                wGroupName = "澳門",
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0
            });

            _lst.Add(new GetMD_AgentLocationDataAnalysisResult() {
                wGroupType = "Location",
                wGroupCode = "manila",
                wGroupName = "馬尼拉",
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0
            });

            _lst.Add(new GetMD_AgentLocationDataAnalysisResult() {
                wGroupType = "Location",
                wGroupCode = "philippines",
                wGroupName = "菲律賓",
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0
            });

            _lst.Add(new GetMD_AgentLocationDataAnalysisResult() {
                wGroupType = "Location",
                wGroupCode = "vietnam",
                wGroupName = "越南",
                wGroupAgentCnt = 0,
                wGroupOtherCnt = 0
            });
            #endregion

            return _lst;
        }


    }
}
