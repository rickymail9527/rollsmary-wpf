namespace RollsMary.Share.Models.Chart {

    /// <summary>
    /// 客戶數據分析頁面Top上面的數據
    /// </summary>
    public class MDTopAccountModel {
        /// <summary>
        /// 1.登入系統市場部同事 (如登入者已經是TEAM LEADER, (1) & (2) 姓名會相同)
        /// </summary>
        public string UserName { get; set; }

        /// <summary>
        /// 2.登入系統市場部同事TEAM LEADER
        /// </summary>
        public string LeaderName { get; set; }

        /// <summary>
        /// 3.同TEAM 同事之間的業績排名 (如登入者是TEAM LEADER, 不用顯示排名)
        /// </summary>
        public string TotalAchieveTeamRank { get; set; }

        /// <summary>
        /// 4.登入系統市場部同事下的戶口數量 (如登入者是TEAM LEADER, 包含所有TEAM MEMBER的所有戶口數)
        /// </summary>
        public int TotalAgentCnt { get; set; }

        /// <summary>
        /// 5.新轉到登入同事跟進但同事未進行聯絡 (詳情請參考Layer 2)
        /// </summary>
        public int tmpNewAgentCnt { get; set; }

        /// <summary>
        /// 6.新移除的戶口數量(7天; 詳情請參考Layer 2)
        /// </summary>
        public int NewRemoveAgentCnt { get; set; }

        /// <summary>
        /// 7.所有跟進戶口總M轉碼 (HKD) *指不包"現金"類型轉碼
        /// </summary>
        public decimal TotalRollingMarker { get; set; }

        /// <summary>
        /// 8.所有跟進戶口現金轉碼 (HKD)
        /// </summary>
        public decimal TotalRollingCash { get; set; }

        /// <summary>
        /// 9.所有跟進戶口CNY轉碼 (CNY)
        /// </summary>

        public decimal TotalRollingCNY { get; set; }
        /// <summary>
        /// 10.所有跟進戶口營運轉碼 (HKD)
        /// </summary>
        public decimal TotalRollingOperate { get; set; }

        /// <summary>
        /// 11.所有跟進戶口海外廳轉碼(HKD), 韓國,澳洲,越南加總3個海外廳總轉碼(不包括菲律賓及馬尼拉)
        /// </summary>
        public decimal TotalOverSeaRolling { get; set; }

        /// <summary>
        /// 12.所有跟進戶口出海外團出團次數, 戶口在海外點開工團次(相同週期),(相同地點)(只計一團次)
        /// </summary>
        public int TotalForeignTourCnt { get; set; }

        /// <summary>
        /// 13.所有跟進戶口當月新開戶口數量
        /// </summary>
        public int CurrentMonthNewAgentCnt { get; set; }

        /// <summary>
        /// 14.所有跟進戶口有批額的戶口總轉碼數除以總批額數
        /// </summary>
        public decimal tmpRollingMultiple { get; set; }

        /// <summary>
        /// 15.所有跟進戶口本月總轉碼 (A數+B數+營運+海外團) (HKD)
        /// </summary>
        public decimal TotalAchieve { get; set; }

        /// <summary>
        /// 16.所有跟進戶口場面入場(客人)入場次數
        /// </summary>
        public int PlaceInAgentCustCnt { get; set; }

        /// <summary>BookingAgentRatio
        /// 17.所有跟進戶口場面入場獨立戶口數量
        /// </summary>
        public int PlaceInAgentCnt { get; set; }

        /// <summary>
        /// 18.所有跟進戶口場面入場獨立戶口數量除以所有跟進戶口%
        /// </summary>
        public int PlaceInRate { get; set; }

        /// <summary>
        /// 19.所有跟進戶口CRM 接觸記錄 (包括入場接獨, 約見, 應酬, 致電, 飯局, 數碼通訊) 次數
        /// </summary>
        public int tmpCRMContactCnt { get; set; }

        /// <summary>
        /// 20.所大跟進戶口本月未進行CRM接觸的獨立戶口數量
        /// </summary>
        public int tmpCRMUnContactAgentCnt { get; set; }

        /// <summary>
        /// 21.所有跟進戶口CRM未處理的需求個案
        /// </summary>
        public int tmpCRMUnHanderDemandCnt { get; set; }

        /// <summary>
        /// 22.所有跟進戶口CRM未處理的投訴個案
        /// </summary>
        public int tmpCRMUnHanderComplaintCnt { get; set; }

        /// <summary>
        /// 23.所有跟進戶口總M大數 (HKD)
        /// </summary>
        public decimal tmpTotalAgentMarker { get; set; }

        /// <summary>
        /// 24.所有跟進戶口總過期M大數 (HKD)
        /// </summary>
        public decimal tmpTotalAgentMarkerExpired { get; set; }

        /// <summary>
        /// 25.所有跟進戶口總M大數除以總批額%
        /// </summary>
        public decimal tmpTotalAgentMarkerRate { get; set; }

        /// <summary>
        /// 26.總批額
        /// </summary>
        public decimal TotalCreditAmtHKD { get; set; }

        /// <summary>
        /// 27.目標已回M轉碼/總轉碼, M+現
        /// </summary>
        public decimal TargetRollingMarker { get; set; }

        /// <summary>
        /// 28.目標現金轉碼
        /// </summary>
        public decimal TargetRollingCash { get; set; }

        /// <summary>
        /// 29.目標營運轉碼
        /// </summary>
        public decimal TargetRollingOperate { get; set; }

        /// <summary>
        /// 30.目標人民幣轉碼
        /// </summary>
        public decimal TargetRollingCNY { get; set; }

        /// <summary>
        /// 31.身份
        /// </summary>
        public string Role { get; set; }

        /// <summary>
        /// 32.新開戶轉碼(億)
        /// </summary>
        public decimal CurrentMonthNewAgentRolling { get; set; }

        /// <summary>
        /// 33.新批M戶口
        /// </summary>
        public int CurrentMonthNewMarkerAgentCnt { get; set; }

        /// <summary>
        /// 34.回頭率
        /// </summary>
        public int RetentionRatio { get; set; }

        /// <summary>
        /// 35.預約戶比例
        /// </summary>
        public int BookingAgentRatio { get; set; }

        /// <summary>
        /// 36.目標轉碼倍數
        /// </summary>
        public decimal TargetRollingMultiple { get; set; }

        /// <summary>
        /// 37.目標海外廳轉碼
        /// </summary>
        public decimal TargetTotalOverseaRolling { get; set; }

        /// <summary>
        /// 38.目標海外點團次
        /// </summary>
        public int TargetTotalForeignTourCnt { get; set; }

        /// <summary>
        /// 39.目標新開戶
        /// </summary>
        public int TargetCurrentMonthNewAgentCnt { get; set; }

        /// <summary>
        /// 40.目標新開戶轉碼
        /// </summary>
        public decimal TargetCurrentMonthNewAgentRolling { get; set; }

        /// <summary>
        /// 41.目標新批M戶口
        /// </summary>
        public int TargetCurrentMonthNewMarkerAgentCnt { get; set; }

        /// <summary>
        /// 42.目標回頭率
        /// </summary>
        public int TargetRetentionRatio { get; set; }

        /// <summary>
        /// 43.目標預約戶比例
        /// </summary>
        public int TargetBookingAgentRatio { get; set; }

        /// <summary>
        /// 44.集團總轉碼
        /// </summary>
        public decimal GroupTotalRolling { get; set; }

        /// <summary>
        /// 45.總批M戶口
        /// </summary>
        public int TotalMarkerAgentCnt { get; set; }

        /// <summary>
        /// 46.A+B數戶口
        /// </summary>
        public int TotalRolling_AandBAgentCnt { get; set; }

        /// <summary>
        /// 47.好e投戶口
        /// </summary>
        public int TotalRolling_TelebetCnt { get; set; }

        /// <summary>
        /// 48.集團總轉碼戶口
        /// </summary>
        public int GroupTotalRollingCnt { get; set; }

        /// <summary>
        /// 48.營運轉碼戶口
        /// </summary>
        public int TotalRollingOperateCnt { get; set; }

        /// <summary>
        /// 49.人民幣轉碼戶口
        /// </summary>
        public int TotalRollingCNYCnt { get; set; }

        /// <summary>
        /// 50.好e投轉碼
        /// </summary>
        public decimal TotalRolling_Telebet { get; set; }

        /// <summary>
        /// 51.電投戶口
        /// </summary>
        public int Product_Rolling_TelCnt { get; set; }

        /// <summary>
        /// 52.電投轉碼
        /// </summary>
        public decimal Product_Rolling_Tel { get; set; }
        /// <summary>
        /// 53.澳門
        /// </summary>
        public int Area_MacauCnt { get; set; }
        /// <summary>
        /// 54.韓國
        /// </summary>
        public int Area_KoreaCnt { get; set; }
        /// <summary>
        /// 55.澳洲
        /// </summary>
        public int Area_AustraliaCnt { get; set; }
        /// <summary>
        /// 56.菲律賓
        /// </summary>
        public int Area_PhilippinesCnt { get; set; }
        /// <summary>
        /// 57.越南
        /// </summary>
        public int Area_VietnamCnt { get; set; }
        /// <summary>
        /// 58.目標集團總轉碼數戶口
        /// </summary>
        public int TargetRollingAgentCnt { get; set; }
        /// <summary>
        /// 59.目標總批M戶口
        /// </summary>
        public int TargetMarkerAgentCnt { get; set; }
        /// <summary>
        /// 60.目標營運戶口
        /// </summary>
        public int TargetOperateAgentCnt { get; set; }
        /// <summary>
        /// 61.目標人民幣戶口
        /// </summary>
        public int TargetCNYAgentCnt { get; set; }
        /// <summary>
        /// 62.目標A+B數戶口
        /// </summary>
        public int TargetAandBAgentCnt { get; set; }
        /// <summary>
        /// 63.目標電投戶口
        /// </summary>
        public int TargetTotalRollingTelAgentCnt { get; set; }
        /// <summary>
        /// 64.目標好e投戶口
        /// </summary>
        public int TargetTotalTelebetAgentCnt { get; set; }
        /// <summary>
        /// 65.目標集團總轉碼
        /// </summary>
        public decimal TargetTotalRolling { get; set; }
        /// <summary>
        /// 66.目標電投轉碼
        /// </summary>
        public decimal TargetTotalRollingTel { get; set; }
        /// <summary>
        /// 67.目標好e投轉碼
        /// </summary>
        public decimal TargetTotalRollingTelebet { get; set; }
        /// <summary>
        /// 68.目標澳門
        /// </summary>
        public int TargetAreaMacau { get; set; }
        /// <summary>
        /// 69.目標菲律賓
        /// </summary>
        public int TargetAreaPhilippines { get; set; }
        /// <summary>
        /// 70.目標韓國
        /// </summary>
        public int TargetAreaKorea { get; set; }
        /// <summary>
        /// 71.目標越南
        /// </summary>
        public int TargetAreaVietnam { get; set; }
        /// <summary>
        /// 72.目標澳洲
        /// </summary>
        public int TargetAreaAustralia { get; set; }
    }
}