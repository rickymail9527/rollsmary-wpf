using RollsMary.Share.Models;
using System;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.PitPad {
    public class GetCustInfo_PlaceRt : BaseRt {
        [DataMember]
        public string pAgentCodeIn { get; set; }
        [DataMember]
        public string pRollTranNo { get; set; }
        [DataMember]
        public string pRecType { get; set; }
        [DataMember]
        public DateTime? pDate { get; set; }
        [DataMember]
        public int? pCompNo { get; set; }
        [DataMember]
        public string pCageCodeIn { get; set; }
        [DataMember]
        public string pTableCodeIn { get; set; }
    }
}
