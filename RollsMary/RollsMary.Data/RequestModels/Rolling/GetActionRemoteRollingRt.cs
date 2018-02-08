using RollsMary.Share.Models;
using System.Runtime.Serialization;

namespace RollsMary.Data.RequestModels.Rolling {

    [DataContract]
    public class GetActionRemoteRollingRt : BaseRt {

        [DataMember]
        public long wRowID { get; set; }

        [DataMember]
        public bool wIsPending { get; set; }

        [DataMember]
        public string wAgentCodeIn { get; set; }

        [DataMember]
        public string wActionUser { get; set; }

        [DataMember]
        public int wCompNo { get; set; }

        [DataMember]
        public bool wIsAddCaptial { get; set; }

        [DataMember]
        public decimal wRollAmt { get; set; }

        [DataMember]
        public decimal wMarkerAmt { get; set; }

        [DataMember]
        public decimal wStoreMarkerAmt { get; set; }

        [DataMember]
        public decimal wChipAmt { get; set; }

        [DataMember]
        public decimal wCashAmt { get; set; }

        [DataMember]
        public decimal wCapitalAmt { get; set; }

        [DataMember]
        public decimal wIOUAmt { get; set; }

        [DataMember]
        public decimal wCIOUAmt { get; set; }

        [DataMember]
        public string wIOURefNo { get; set; }

        [DataMember]
        public bool wIsIVR { get; set; }

        [DataMember]
        public bool wIsCustomer { get; set; }

        [DataMember]
        public string wCardCode { get; set; }

        [DataMember]
        public string wChipAgentCode { get; set; }

        [DataMember]
        public string wTableCodeIn { get; set; }

        [DataMember]
        public string wAgentCode { get; set; }

        [DataMember]
        public long wUpdateUserRid { get; set; }
    }
}