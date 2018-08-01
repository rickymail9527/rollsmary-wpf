using System.Runtime.Serialization;

namespace CRM.Data.DataContext.MarketingDataContext {
    public partial class GetContactTranResult {
        //擴展這個 用於將日期裝換成string類型 解決時區問題
        [DataMember]
        public string wFromDt { get; set; }
        [DataMember]
        public string wToDt { get; set; }
        [DataMember]
        public string wAssistantDate { get; set; }
        [DataMember]
        public string wApproverDate { get; set; }

    }
}
