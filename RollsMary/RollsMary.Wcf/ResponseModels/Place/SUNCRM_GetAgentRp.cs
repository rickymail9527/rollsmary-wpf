using System;
using RollsMary.Data.DataContext.Place_CRMContext;
using System.Data.Linq;
using System.Collections.Generic;
using System.Runtime.Serialization;

namespace RollsMary.Wcf.ResponseModels.Place {

    [DataContract]
    public class SUNCRM_GetAgentRp :BaseRp {

        [DataMember]
        public SUNCRM_GetAgentResult agent { get; set; }
    }

    /// <summary>
    /// 對原始數據進行封裝，只返回CRM_TopBar所需要的數據
    /// </summary>
    [DataContract]
    public class SUNCRM_AgentRp :BaseRp {

        #region public attribute
        /// <summary>
        /// 頭像
        /// </summary>
        [DataMember]
        public List<byte[]> HeadImage { get; set; }
        /// <summary>
        /// 常住地區
        /// </summary>
        [DataMember]
        public string Nationality { get; set; }
        /// <summary>
        /// 語言
        /// </summary>
        [DataMember]
        public string Language { get; set; }
        /// <summary>
        /// 戶口
        /// </summary>
        [DataMember]
        public string AgentCode_Display { get; set; }
        /// <summary>
        /// 姓名
        /// </summary>
        [DataMember]
        public string Name { get; set; }
        /// <summary>
        /// 身份
        /// </summary>
        [DataMember]
        public string Agent_identity { get; set; }
        /// <summary>
        /// 戶口類型
        /// </summary>
        [DataMember]
        public string AccountType { get; set; }
        /// <summary>
        /// 生日
        /// </summary>
        [DataMember]
        public DateTime? Birthday { get; set; }
        /// <summary>
        /// 最近交易時間
        /// </summary>
        [DataMember]
        public DateTime? LastTranDt { get; set; }
        /// <summary>
        /// 最近交易類型
        /// </summary>
        [DataMember]
        public string LastTranAction_Title { get; set; }
        /// <summary>
        /// 最近交易標籤文字顏色
        /// </summary>
        [DataMember]
        public string LastTranAction_TextColor { get; set; }
        /// <summary>
        /// 最近交易標籤背景顏色
        /// </summary>
        [DataMember]
        public string LastTranAction_BGColor { get; set; }
        /// <summary>
        /// 開戶日期
        /// </summary>
        [DataMember]
        public DateTime? CreateDate { get; set; }
        /// <summary>
        /// 玩家/代理
        /// </summary>
        [DataMember]
        public string Agent_identity_dtl { get; set; }
        /// <summary>
        /// 跟進組別
        /// </summary>
        [DataMember]
        public List<SUNCRM_GetAgentFollowResult> Follow { get; set; }
        /// <summary>
        /// 類型
        /// </summary>
        [DataMember]
        public List<SUNCRM_GetAgentType_tagsResult> Type_tags { get; set; }
        /// <summary>
        /// 信貸
        /// </summary>
        [DataMember]
        public List<SUNCRM_GetAgentCredit_tagsResult> Credit_tags { get; set; }
        /// <summary>
        /// 批額
        /// </summary>
        [DataMember]
        public string HasCredit { get; set; }
        /// <summary>
        /// 是否大額批額
        /// </summary>
        [DataMember]
        public string IsHighDepositCredit { get; set; }
        /// <summary>
        /// 是否資深戶口
        /// </summary>
        [DataMember]
        public string IsSeniorAc { get; set; }
        /// <summary>
        /// 是否特批戶口
        /// </summary>
        [DataMember]
        public string IsSPappCredit { get; set; }
        /// <summary>
        /// 近12個月Rolling數
        /// </summary>
        [DataMember]
        public List<SUNCRM_GetAgentPerformance_RollingResult> MonthlyRollingList { get; set; }
        /// <summary>
        /// 賭博產品，裡面包含A、B、營、電、CYN和殺數欄對應的地區
        /// </summary>
        [DataMember]
        public List<SUNCRM_GetAgentGamingProductsResult> GamingProducts { get; set; }
        /// <summary>
        /// 殺數率
        /// </summary>
        [DataMember]
        public List<SUNCRM_GetAgentWinLossDtlResult> WinLossDtl { get; set; }
        
        /// <summary>
        /// 週期
        /// </summary>
        [DataMember]
        public List<SUNCRM_GetAgentCheckIn_tagsResult> CheckIn_tags { get; set; }
        /// <summary>
        /// 平局入場金額
        /// </summary>
        [DataMember]
        public decimal? AvgCheckinAmountHKD { get; set; }
        /// <summary>
        /// 累積入場次數
        /// </summary>
        [DataMember]
        public int? CheckinCnt { get; set; }
        /// <summary>
        /// 平均每天入場週期
        /// </summary>
        [DataMember]
        public int? ActivePeriodInDays { get; set; }
        /// <summary>
        /// 平均逗留天數
        /// </summary>
        [DataMember]
        public int? AvgCheckinStayInDays { get; set; }
        /// <summary>
        /// 最近入場日期
        /// </summary>
        [DataMember]
        public DateTime? LastCheckinDt { get; set; }
        /// <summary>
        /// 最近入場金額
        /// </summary>
        [DataMember]
        public decimal? LastCheckinAmtHKD { get; set; }
        #endregion


        public SUNCRM_AgentRp(SUNCRM_GetAgentRp model) {
            this.msg = model.msg;
            if(model.agent != null) {
                SUNCRM_GetAgentResult agent = model.agent;

                this.Type_tags = agent.Type_tags;
                this.Credit_tags = agent.Credit_tags;
                this.CheckIn_tags = agent.CheckIn_tags;
                this.MonthlyRollingList = agent.Performance_Rolling;
                this.GamingProducts = agent.GamingProducts;
                this.Follow = agent.Follow;
                this.WinLossDtl = agent.WinLossDtl;

                if(agent.Credit.Count > 0) {
                    if(agent.Credit[0].wTtlRealOutStanding > 0) {
                        this.HasCredit = "Y";
                    } else {
                        this.HasCredit = "N";
                    }
                }
                if(agent.Image.Count > 0) {
                    this.HeadImage = new System.Collections.Generic.List<byte[]>();
                    this.HeadImage.Add(agent.Image[0].wFileData.ToArray());
                }
                if(agent.LastActivity.Count > 0) {
                    this.LastTranDt = agent.LastActivity[0].wLastTranDt;
                    this.LastTranAction_Title = agent.LastActivity[0].wLastTranAction_Title;
                    this.LastTranAction_TextColor = agent.LastActivity[0].wLastTranAction_TextColor;
                    this.LastTranAction_BGColor = agent.LastActivity[0].wLastTranAction_BGColor;
                    this.LastCheckinDt = agent.LastActivity[0].wLastCheckinDt;
                    this.LastCheckinAmtHKD = agent.LastActivity[0].wLastCheckinAmtHKD;
                }
                //if(agent.Profile.Count > 0) {
                //    this.Nationality = agent.Profile[0].wNationality;
                //    this.Language = agent.Profile[0].wLang1;
                //    this.AgentCode_Display = agent.Profile[0].wAgentCode_Display;
                //    this.Name = agent.Profile[0].wCName;
                //    this.Agent_identity = agent.Profile[0].wAgent_identity;
                //    this.AccountType = agent.Profile[0].wAccountType;
                //    this.Birthday = agent.Profile[0].wBirthDate;
                //    this.CreateDate = agent.Profile[0].wCreateDate;
                //    this.Agent_identity_dtl = agent.Profile[0].wAgent_identity_dtl;
                //}
                if(agent.Performance.Count > 0) {
                    this.IsHighDepositCredit = agent.Performance[0].wIsHighDepositCredit.ToString();
                    this.IsSeniorAc = agent.Performance[0].wIsSeniorAc.ToString();
                    this.IsSPappCredit = agent.Performance[0].wIsSPappCredit.ToString();
                }
                if(agent.CheckIn.Count > 0) {
                    this.ActivePeriodInDays = agent.CheckIn[0].wActivePeriodInDays;
                    this.AvgCheckinAmountHKD = agent.CheckIn[0].wAvgCheckinAmountHKD;
                    this.CheckinCnt = agent.CheckIn[0].wCheckinCnt;
                    this.AvgCheckinStayInDays = agent.CheckIn[0].wAvgCheckinStayInDays;
                    
                }
            }
        }
    }
}