using System.Runtime.Serialization;
// 	1.8  Get Agent B/F Point Detail Summary  累計積分狀況明細 
namespace RollsMary.Data.RequestModels.WebApi {
    [DataContract]
    public class UO_AgentBFSummaryRt {
        [DataMember]
        public string agent_codein { get; set; }
        [DataMember]
        public string item_type { get; set; }
        [DataMember]
        public string currency_code { get; set; }
        [DataMember]
        public string expiry_type { get; set; }
        [DataMember]
        public int points_type { get; set; }
        [DataMember]
        public string yearmth { get; set; }

        //把欠前消費拆開前累欠費和前累卡欠費顯示 BFCardExp:卡消費,BFExp:消費 . API(OP#11788) 積分消費分拆卡消費和加入八折邏輯顯示 20180223
        [DataMember]
        public string exp_type { get; set; }

    }
}
