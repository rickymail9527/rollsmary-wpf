using System.Runtime.Serialization;
namespace RollsMary.Data.DataContext.WebApiOperateDbContext {
    public partial class GetRptOperateWinLossCompResult {
        [DataMember]
        public string wAgentCode_Display { get; set; }
        [DataMember]
        public string wAgentCName { get; set; }

        [DataMember]
        public string wGameSiteName { get; set; }
        [DataMember]
        public string wCapitalCurrCName { get; set; }

        [DataMember]
        public string wSettleCurrCName { get; set; }

        [DataMember]
        public string wIntroducerCode_Display { get; set; }
        [DataMember]
        public string wIntroducerCName { get; set; }


    }
}
