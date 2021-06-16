using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Runtime.Serialization;

namespace RollsMary.WebAPI.SUN.Models.RequestModels
{
    [DataContract]
    public class SUN_AgentBFSummaryRt
    {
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